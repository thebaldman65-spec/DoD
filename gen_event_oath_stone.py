#!/usr/bin/env python3
"""feat/event-oath-stone — writes Event 9, The Oath-Stone, into data/events.json.

Usage: python3 gen_event_oath_stone.py <repo root>

Every figure is the design's (DoD/design/event-designs.md, Event 9): 3 oaths drawn of 8, swear one or none; tier I when
sworn (every fight starts with 30 Resolve), tier II at the first zone boss killed under oath (every hero +10% max health),
tier III at the second (every hero heals 15% of max health after each won fight); breaking: every tier bonus ends, +10
Decay per tier reached. The rules that read this data are in scripts/oaths.gd.
"""
import json
import sys

ID = "oath_stone"
TITLE = "The Oath-Stone"

# (id, name, promise, watch) in the design's order; the deal's value k (1..8) names the k-th.
# A watch reads one of the run's tracking counts (FightMods.TRACK_KEYS): see scripts/oaths.gd for the measures.
OATHS = [
    ("swift", "Oath of the Swift", "win every fight within 12 turns",
     {"track": "fight_turns_last", "measure": "value", "max": 12}),
    ("unbroken", "Oath of the Unbroken", "no hero falls in any fight",
     {"track": "hero_fell_last_fight", "measure": "value", "max": 0}),
    ("denial", "Oath of Denial", "cancel or deny at least one enemy intent every fight",
     {"track": "intents_cancelled", "measure": "fight", "min": 1}),
    ("true_hand", "Oath of the True Hand", "never get the worst grade on a press",
     {"track": "sloppy_presses", "measure": "sworn", "max": 0}),
    ("blood", "Oath of Blood", "every fight ends with at least one enemy bled out",
     {"track": "enemies_bled_out", "measure": "fight", "min": 1}),
    ("iron", "Oath of Iron", "use no consumables in fights",
     {"track": "consumables_used", "measure": "fight", "max": 0}),
    ("poverty", "Oath of Poverty", "never buy from the Peddler",
     {"track": "peddler_purchases", "measure": "sworn", "max": 0}),
    ("scarred", "Oath of the Scarred", "never treat a Lasting Wound",
     {"track": "wounds_treated", "measure": "sworn", "max": 0}),
]

TIERS = [
    {"name": "I", "reached": "When sworn", "bonus": "every fight starts with 30 Resolve",
     "effects": [{"effect": "fight_mod", "mod": "resolve_start", "scope": "run", "amount": 30}]},
    {"name": "II", "reached": "First zone boss killed under oath", "bonus": "every hero +10% max health",
     "effects": [{"effect": "fight_mod", "mod": "hero_max_hp", "scope": "run", "target": "party", "amount": 0.1}]},
    {"name": "III", "reached": "Second zone boss killed under oath",
     "bonus": "every hero heals 15% of max health after each won fight",
     "effects": [{"effect": "fight_mod", "mod": "heal_after_win", "scope": "run", "target": "party", "amount": 0.15}]},
]
BREAK_DECAY_PER_TIER = 10
OFFERS = 3


def is_k(counter, k):
    return {"counter_min": {counter: k}, "counter_max": {counter: k}}


def offer(slot):
    counter = "offer%d" % slot
    return {
        "label": "Swear an oath",
        # The base `effects` (replaced by `effects_if` as the deal stands) mark the choice as one that does something, so the
        # screen's walk-away (Escape) takes "Swear nothing" and never an oath.
        "effects": [{"effect": "flag", "name": "oath_sworn"}],
        "label_if": [{"requires": is_k(counter, k), "text": "Swear the %s: %s" % (name, promise)}
                     for k, (oid, name, promise, _w) in enumerate(OATHS, 1)],
        "effects_if": [{"requires": is_k(counter, k), "value": [
            {"effect": "oath", "oath": oid, "from": ID},
            {"effect": "flag", "name": "oath_sworn"}]}
            for k, (oid, _n, _p, _w) in enumerate(OATHS, 1)],
        "outcome": "The stone takes the oath.",
        "outcome_if": [{"requires": is_k(counter, k),
                        "text": "Your heroes lay their hands on the stone and swear the %s. The stone remembers." % name}
                       for k, (_o, name, _p, _w) in enumerate(OATHS, 1)],
    }


def event():
    tier_lines = ["Tier %s (%s): %s." % (t["name"], t["reached"].lower(), t["bonus"][0].upper() + t["bonus"][1:])
                  for t in TIERS]
    text = ("A weathered stone stands at the roadside, its face scored with the marks of soldiers\n"
            "who swore oaths here before battle. Swear one for the rest of the run, or none.\n\n"
            + "\n".join(tier_lines) + "\n"
            "Every zone boss killed under the oath raises it one tier; the bonuses stack.\n"
            "Break the oath and every tier bonus ends: the stone curses the oath-breaker, +%d Decay per tier reached."
            % BREAK_DECAY_PER_TIER)
    return {
        "title": TITLE,
        "kind": "tradeoff",
        "weight": 10,
        "requires": {"zone_slot": [1, 2], "not_flags": ["oath_sworn"]},
        "text": text,
        "counters": {"offer%d" % i: {"label": "Offer %d" % i, "start": 0, "hidden": True} for i in range(1, OFFERS + 1)},
        "deal": [{"counters": ["offer%d" % i for i in range(1, OFFERS + 1)],
                  "hands": [{"weight": 1, "values": list(range(1, len(OATHS) + 1))}]}],
        "oath": {
            "oaths": {oid: {"name": name, "promise": promise, "watch": w} for oid, name, promise, w in OATHS},
            "tiers": TIERS,
            "break_decay_per_tier": BREAK_DECAY_PER_TIER,
        },
        "choices": [offer(i) for i in range(1, OFFERS + 1)] + [
            {"label": "Swear nothing", "outcome": "You leave the stone unsworn."}],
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
