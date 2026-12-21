#!/usr/bin/env python3
"""Generate The Ice-Locked Caravan (design: DoD/design/event-designs.md, Event 5) into data/events.json.

Usage: python3 gen_event_caravan.py . (from the repo root). Writes the event, or replaces it in place; touches no other event.
Codes: contents 1 gold, 2 health potions, 3 mana potions, 4 bombs, 5 field kit, 6 rune.
Clarity 0 opaque, 1 frosted, 2 clear. Crate state 0 sealed, 1 freed, 2 lost (smashed potions, the exploded bomb).
"""
import json, sys

ID = "ice_locked_caravan"
N = 5
GOLD, HEALTH, MANA, BOMB, KIT, RUNE = 1, 2, 3, 4, 5, 6
CONTENTS = [GOLD, HEALTH, MANA, BOMB, KIT, RUNE]
FRAGILE = {HEALTH, MANA}

# ── Figures the design does not give (NEEDS A RULING in the report) ──
GOLD_AMOUNT = 40
POTIONS = 2
BOMBS = 2

# Clarity text, honest at every level (design: Clear exact, Frosted the kind, Opaque size and shape only).
CLEAR = {GOLD: "a purse of gold (+%d gold)" % GOLD_AMOUNT,
         HEALTH: "%d Health Potions" % POTIONS,
         MANA: "%d Mana Potions" % POTIONS,
         BOMB: "%d Bombs" % BOMBS,
         KIT: "a field kit (treats one Lasting Wound)",
         RUNE: "a rune"}
# feat/event-ossuary — the clear-ice kit while a relic bars treatment (`treat_barred`).
KIT_BARRED = "a field kit (no use while the Silt Crown is held)"
FROSTED = {GOLD: "the glint of coin",
           HEALTH: "glass vials packed in straw",
           MANA: "glass vials packed in straw",
           BOMB: "something heavy and round, packed in straw",
           KIT: "rolled cloth and small tools",
           RUNE: "a carved stone with a faint light in it"}
OPAQUE = {GOLD: "a small crate, heavy for its size",
          HEALTH: "a long crate, light",
          MANA: "a long crate, light",
          BOMB: "a small crate, heavy for its size",
          KIT: "a flat crate, light",
          RUNE: "a small crate, almost weightless"}
LEVEL = {2: ("clear", CLEAR), 1: ("frosted", FROSTED), 0: ("opaque", OPAQUE)}
LEVEL_WORDS = {2: "Through clear ice", 1: "Through frosted ice", 0: "Through opaque ice"}

# The core runes the caravan reads, by engine id (the `core_worn` condition, shared with the Ash Market): the Cryomancer's
# Permafrost, the Pyromancer's Overburn, the Survivalist's Trapper.
CRYO, PYRO, SURV = ["permafrost"], ["overburn"], ["trapper"]


def k(i): return "crate%d_holds" % i
def v(i): return "crate%d_clarity" % i
def s(i): return "crate%d_state" % i


def eq(name, val): return {"counter_min": {name: val}, "counter_max": {name: val}}


def both(*reqs):
    out = {}
    for r in reqs:
        for key, val in r.items():
            if isinstance(val, dict) and isinstance(out.get(key), dict):
                out[key] = {**out[key], **val}
            else:
                out[key] = val
    return out


def thin(i): return both({"core_worn": CRYO}, eq("thin", i))


def grant(c):
    return {GOLD: [{"effect": "gold", "amount": GOLD_AMOUNT}],
            HEALTH: [{"effect": "item", "id": "health", "count": POTIONS}],
            MANA: [{"effect": "item", "id": "mana", "count": POTIONS}],
            BOMB: [{"effect": "item", "id": "bomb", "count": BOMBS}],
            KIT: [{"effect": "treat_wound", "target": "party"}],
            RUNE: [{"effect": "rune_grant", "amount": 1}]}[c]


def storm(n): return {"effect": "counter", "name": "storm", "amount": -n}
def setc(name, val): return {"effect": "counter_set", "name": name, "value": val}


def crate_label(i):
    variants = [{"requires": eq(s(i), 1), "text": "Crate %d — freed" % i},
                {"requires": eq(s(i), 2), "text": "Crate %d — broken, nothing left" % i}]
    for t in (True, False):
        for lvl in (2, 1, 0):
            for c in CONTENTS:
                req = both(eq(v(i), lvl), eq(k(i), c), thin(i) if t else {})
                word, table = LEVEL[lvl]
                text = "Crate %d — %s: %s" % (i, word, table[c])
                if t:
                    text += " (thin ice)"
                if lvl == 2 and c == KIT:
                    # feat/event-ossuary — under a relic that bars treatment (the Silt Crown), the kit says it is no use.
                    variants.append({"requires": both(req, {"treat_barred": True}),
                                     "text": text.replace(CLEAR[KIT], KIT_BARRED)})
                variants.append({"requires": req, "text": text})
    return variants


def crate_text(i):
    variants = []
    for t in (True, False):
        for lvl in (2, 1, 0):
            for c in CONTENTS:
                req = both(eq(v(i), lvl), eq(k(i), c), thin(i) if t else {})
                word, table = LEVEL[lvl]
                text = "Crate %d. %s: %s." % (i, LEVEL_WORDS[lvl], table[c][0].upper() + table[c][1:])
                if t:
                    text += "\nThe Cryomancer reads the ice: it is thin here, and will shatter clean."
                if lvl == 2 and c == KIT:
                    variants.append({"requires": both(req, {"treat_barred": True}),
                                     "text": text + "\nIt is no use while the Silt Crown is held: no wound can be treated."})
                variants.append({"requires": req, "text": text})
    return variants


def found(c):
    return {GOLD: "Inside: a purse of gold.", HEALTH: "Inside: Health Potions, whole.", MANA: "Inside: Mana Potions, whole.",
            BOMB: "Inside: bombs, packed in straw.", KIT: "Inside: a field kit.", RUNE: "Inside: a rune."}[c]


def crate_step(i):
    chip = {
        "label": "Chip it free carefully (2 storm)",
        "label_if": [{"requires": thin(i), "text": "Chip it free carefully (1 storm: thin ice)"}],
        "requires": {"counter_min": {"storm": 2}, "reason": "The blizzard is too close to chip it carefully."},
        "requires_if": [{"requires": thin(i), "value": {}}],
        "effects": [storm(2), setc(s(i), 1)],
        "effects_if": [{"requires": both(thin(i), eq(k(i), c)), "value": [storm(1), setc(s(i), 1)] + grant(c)}
                       for c in CONTENTS]
                      + [{"requires": eq(k(i), c), "value": [storm(2), setc(s(i), 1)] + grant(c)} for c in CONTENTS],
        "outcome": "The ice comes away piece by piece.",
        "outcome_if": [{"requires": eq(k(i), c), "text": "The ice comes away piece by piece. " + found(c)}
                       for c in CONTENTS],
        "next": "yard",
    }
    smash_fx = []
    smash_out = []
    for c in CONTENTS:
        if c == BOMB:
            fx = [storm(1), setc(s(i), 2), {"effect": "damage_pct", "amount": 0.15, "target": "party"}]
            out = "The crate bursts in fire and iron. It held bombs, and they are gone."
        elif c in FRAGILE:
            fx = [storm(1), setc(s(i), 2)]
            out = "The ice shatters, and the glass vials inside shatter with it."
        else:
            fx = [storm(1), setc(s(i), 1)] + grant(c)
            out = "The ice shatters. " + found(c)
        smash_fx.append({"requires": eq(k(i), c), "value": fx})
        smash_out.append({"requires": eq(k(i), c), "text": out})
    smash = {"label": "Smash it open (1 storm; fragile things break)",
             "effects": [storm(1), setc(s(i), 1)], "effects_if": smash_fx,
             "outcome": "The ice shatters.", "outcome_if": smash_out, "next": "yard"}
    inspect = {
        "label": "Inspect it (1 storm: the ice clears one level)",
        "label_if": [{"requires": both({"core_worn": SURV}, eq("free_inspect", 0)),
                      "text": "Inspect it (free: the Survivalist reads the ice once)"}],
        "requires": {"counter_max": {v(i): 1}, "reason": "The ice over it is already clear."},
        "effects": [storm(1), {"effect": "counter", "name": v(i), "amount": 1}],
        "effects_if": [{"requires": both({"core_worn": SURV}, eq("free_inspect", 0)),
                        "value": [setc("free_inspect", 1), {"effect": "counter", "name": v(i), "amount": 1}]}],
        "outcome": "The heroes scrape and breathe on the ice until it clears.",
        "next": "crate%d" % i,
    }
    thaw = {
        "label": "Thaw it (1 storm: the Pyromancer, once; nothing breaks)",
        "hide_unmet": True,
        "requires": both({"core_worn": PYRO}, eq("thaw_used", 0)),
        "effects": [storm(1), setc("thaw_used", 1), setc(s(i), 1)],
        "effects_if": [{"requires": eq(k(i), c), "value": [storm(1), setc("thaw_used", 1), setc(s(i), 1)] + grant(c)}
                       for c in CONTENTS],
        "outcome": "Fire runs over the ice, and it slumps away.",
        "outcome_if": [{"requires": eq(k(i), c), "text": "Fire runs over the ice, and it slumps away. " + found(c)}
                       for c in CONTENTS],
        "next": "yard",
    }
    back = {"label": "Back to the caravan", "effects": [], "outcome": "", "next": "yard"}
    return {"text": "Crate %d." % i, "text_if": crate_text(i), "choices": [chip, smash, inspect, thaw, back]}


def yard():
    choices = []
    for i in range(1, N + 1):
        choices.append({"label": "Crate %d" % i, "label_if": crate_label(i),
                        "requires": {"counter_max": {s(i): 0}, "reason": "Nothing more to do with this crate."},
                        "effects": [], "outcome": "", "next": "crate%d" % i})
    choices.append({
        "label": "Break the caravan master's strongbox free (2 storm; a Warrior's work)",
        "label_if": [{"requires": eq("strongbox", 1), "text": "The caravan master's strongbox — broken open"}],
        # A Warrior first, in its own sentence: `class_present` takes the requirement's `reason` when it has one, so the
        # storm's reason is laid only once a Warrior is among the heroes.
        "requires": {"class_present": ["warrior"]},
        "requires_if": [{"requires": eq("strongbox", 1),
                         "value": {"counter_max": {"strongbox": 0}, "reason": "It is already open."}},
                        {"requires": {"class_present": ["warrior"]},
                         "value": {"class_present": ["warrior"], "counter_min": {"storm": 2},
                                   "reason": "The blizzard is too close to break it free."}}],
        "effects": [storm(2), setc("strongbox", 1), {"effect": "relic_grant"}],
        "outcome": "The Warrior wrenches the strongbox out of the ice and breaks its lock. Inside: a relic.",
        "next": "yard",
    })
    choices.append({"label": "Leave with what was freed", "effects": [],
                    "outcome": "The heroes leave the caravan to the snow."})
    return {
        "text": "A merchant caravan stands frozen mid-road: five crates locked in the ice,\n"
                "and the caravan master's strongbox chained to the lead wagon.\n"
                "A blizzard is coming. What is not freed before it hits is lost.",
        "choices": choices,
    }


def blizzard():
    return {
        "text": "The blizzard hits. Snow buries the caravan, and the cold bites through to the bone.",
        "choices": [{
            "label": "Weather the blizzard (every hero loses 75% of their current Mana)",
            "effects": [{"effect": "mana_pct", "of": "current", "amount": -0.75, "target": "party"}],
            "outcome": "The heroes dig themselves out. The caravan is gone under the snow.",
        }],
    }


def event():
    counters = {"storm": {"label": "Actions before the blizzard", "start": 6, "min": 0}}
    for i in range(1, N + 1):
        counters[k(i)] = {"start": 0, "hidden": True}
        counters[v(i)] = {"start": 2 if i == 1 else (1 if i <= 3 else 0), "min": 0, "max": 2, "hidden": True}
        counters[s(i)] = {"start": 0, "hidden": True}
    for name in ("thin", "strongbox", "free_inspect", "thaw_used"):
        counters[name] = {"start": 0, "hidden": True}
    every = [k(i) for i in range(1, N + 1)]
    deal = [
        # The rune (rare, usually Opaque): in one of the two Opaque crates in 1 caravan of 4 ...
        {"counters": [k(4), k(5)], "hands": [{"weight": 1, "values": [RUNE]}, {"weight": 3, "values": []}]},
        # ... and, when it is not there, in a Clear or Frosted crate in 1 of 12 more.
        {"counters": [k(1), k(2), k(3)], "unless": [RUNE],
         "hands": [{"weight": 1, "values": [RUNE]}, {"weight": 11, "values": []}]},
        # The bomb crate: at most one, in half the caravans.
        {"counters": every, "hands": [{"weight": 1, "values": [BOMB]}, {"weight": 1, "values": []}]},
        # The rest from the pool.
        {"counters": every, "hands": [{"weight": 1, "values": [GOLD, GOLD, HEALTH, HEALTH, MANA, MANA, KIT]}]},
        # The Cryomancer's thin crate.
        {"counters": ["thin"], "hands": [{"weight": 1, "values": [1, 2, 3, 4, 5]}]},
    ]
    steps = {"yard": yard(), "blizzard": blizzard()}
    for i in range(1, N + 1):
        steps["crate%d" % i] = crate_step(i)
    return {
        "title": "The Ice-Locked Caravan",
        "kind": "tradeoff",
        "weight": 10,
        "requires": {"zone": ["frozen_plains"]},
        "start": "yard",
        "counters": counters,
        "deal": deal,
        "when": [{"requires": {"counter_max": {"storm": 0}}, "next": "blizzard"}],
        "steps": steps,
    }


def dump(o, depth):
    """Indented like the file (4 spaces), but any value that fits on one line of ~150 characters stays on one."""
    flat = json.dumps(o, ensure_ascii=False)
    if len(flat) + 4 * depth <= 150 or not isinstance(o, (dict, list)):
        return flat
    pad, inner = "    " * depth, "    " * (depth + 1)
    if isinstance(o, dict):
        rows = ["%s%s: %s" % (inner, json.dumps(key), dump(val, depth + 1)) for key, val in o.items()]
        return "{\n" + ",\n".join(rows) + "\n" + pad + "}"
    rows = [inner + dump(val, depth + 1) for val in o]
    return "[\n" + ",\n".join(rows) + "\n" + pad + "]"


def main():
    root = sys.argv[1]
    path = root + "/data/events.json"
    text = open(path).read()
    data = json.loads(text)
    body = dump(event(), 1)
    if ID in data:
        # Replace the event's own lines in place (from its key to the next line closing an event), nothing else.
        start = text.index('\n    "%s": {' % ID)
        stop = text.index("\n    }", start + 1) + len("\n    }")
        out = text[:start] + '\n    "%s": %s' % (ID, body) + text[stop:]
    else:
        end = text.rstrip().rfind("}")
        out = text[:end].rstrip() + ",\n    \"%s\": %s\n}\n" % (ID, body)
    json.loads(out)
    open(path, "w").write(out)


if __name__ == "__main__":
    main()
