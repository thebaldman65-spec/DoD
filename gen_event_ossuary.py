#!/usr/bin/env python3
"""Generate The Ossuary Descent (design: DoD/design/event-designs.md, Event 4) into data/events.json.

Usage: python3 gen_event_ossuary.py . (from the repo root). Writes the event, or replaces it in place; touches no other event.

How the descent is held in data:
  rooms      3 or 4, dealt when the event opens (the design's "3-4 rooms"; even odds, the batch's).
  r1..r4     the room at each depth, dealt from the nine without repeats (codes below).
  depth      how far down the party stands (0 at the gate); every step down adds +3 Decay (the design's).
  moving     1 between a step down and the room it lands in: the event's `when` list sends the party to the room the deal
             put at that depth, or to the bottom chamber past the last; every room choice sets it back to 0.
  heard      1 once the Bone Choir was heard: the landing names whether a guardian waits in the room below.
Room codes: the three guardians are 7, 8 and 9, so "holds a guardian" is one range (counter_min 7).
"""
import json, sys

ID = "ossuary_descent"
REL, FONT, WALL, STAIR, CHOIR, LARDER, THANE, NEST, POOL = range(1, 10)
ROOMS = [REL, FONT, WALL, STAIR, CHOIR, LARDER, THANE, NEST, POOL]
GUARD_MIN = THANE
DEPTHS = 4

# ── The design's figures ──
STEP_DECAY = 3
DIVE_DMG = 0.20          # the Reliquary's dive
RELIQUARY_GOLD = 90      # "~90 gold or a consumable"
DRAIN_DECAY = 3
FONT_DECAY = 8
WALL_DMG = 0.25          # search blind
WALL_GOLD = 60           # "~60 gold and a potion"
STAIR_DMG = 0.20         # cross unbraced
CHOIR_MALICE = 0.25
LARDER_DECAY = 8
HALL_DECAY = -15

# ── Figures the design does not give (NEEDS A RULING in the report) ──
THANE_HOARD_GOLD = 90    # "then its hoard"
NEST_SCRAPS_GOLD = 30    # "for scraps"
POOL_COINS_GOLD = 90     # "coins glint at the bottom"
LARDER_ITEMS = 2         # "fight her for the larder"
WITCH_ITEM = "revive"    # "a strong item": the Revive Potion

# The core runes the rooms read, by engine id (the `core_worn` condition).
LEECH, SURVIVALIST, BASTION = ["siphon"], ["trapper"], ["redoubt"]
OCCULTIST, BEASTMASTER, PYROMANCER, SHARPSHOOTER = ["old_gods"], ["pack"], ["overburn"], ["lethal_aim"]
CLASSES = [("warrior", "Warrior"), ("mage", "Mage"), ("cleric", "Cleric"), ("hunter", "Hunter")]

LANDING, HALL = "landing", "hall"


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


def setc(name, val): return {"effect": "counter_set", "name": name, "value": val}
def addc(name, n): return {"effect": "counter", "name": name, "amount": n}
def decay(n): return {"effect": "decay", "amount": n}
def gold(n): return {"effect": "gold", "amount": n}
def hurt(pct, target): return {"effect": "damage_pct", "amount": pct, "target": target}


STAY = setc("moving", 0)


def step_down(depth_by=1):
    return [setc("moving", 1), addc("depth", depth_by), decay(STEP_DECAY)]


def choice(label, effects, outcome, nxt=None, **extra):
    c = {"label": label}
    c.update({k: v for k, v in extra.items() if k in ("requires", "hide_unmet")})
    c["effects"] = effects
    c["outcome"] = outcome
    if nxt:
        c["next"] = nxt
    for k, v in extra.items():
        if k not in ("requires", "hide_unmet"):
            c[k] = v
    return c


def go_on(label, outcome):
    return choice(label, [STAY], outcome, LANDING)


def fight(kind, win_step, win_text):
    return {"effect": "fight", "enemies": [kind], "win_step": win_step, "win_text": win_text}


def page(text, choices, text_if=None):
    p = {"text": text}
    if text_if:
        p["text_if"] = text_if
    p["choices"] = choices
    return p


def read(head, clue, who, reading, requires):
    """A room's clue: vague by default, the sharper reading when the named class or core rune is in the party."""
    return [{"requires": requires, "text": "%s\n\n%s\n%s reads it: %s" % (head, clue, who, reading)}]


def rooms():
    out = {}
    # 1 — The Sunken Reliquary (treasure).
    head = "THE SUNKEN RELIQUARY"
    clue = "Something gleams under the black water."
    dives = [choice("Dive: send the %s (-%d%% health)" % (name, round(DIVE_DMG * 100)),
                    [STAY, hurt(DIVE_DMG, "class:" + key)], "The %s goes under, and comes up gasping." % name,
                    "reliquary_prize", requires={"class_present": [key]}, hide_unmet=True)
             for key, name in CLASSES]
    out["room_%d" % REL] = page("%s\n\n%s" % (head, clue), dives + [
        choice("Drain the chamber (+%d Decay)" % DRAIN_DECAY, [STAY, decay(DRAIN_DECAY)],
               "The water sinks away through the floor, and something of the barrow goes with it.", "reliquary_prize"),
        go_on("Leave it", "Whatever it is, the water keeps it."),
    ], read(head, clue, "The Cleric", "Consecrated silver. No curse on it.", {"class_present": ["cleric"]}))
    out["reliquary_prize"] = page("Out of the silt: a reliquary of tarnished silver.", [
        choice("Take the coins inside (+%d gold)" % RELIQUARY_GOLD, [gold(RELIQUARY_GOLD)], "Old coin, still good.", LANDING),
        choice("Take the stoppered flask inside (a consumable)", [{"effect": "random_item", "count": 1}],
               "Whatever was sealed in it has kept.", LANDING),
    ])
    # 2 — The Weeping Font (treasure). The cost is hidden unless the Leech core reads it.
    head = "THE WEEPING FONT"
    clue = "A basin of clear water, still as glass."
    out["room_%d" % FONT] = page("%s\n\n%s" % (head, clue), [
        choice("Drink from the font (one Lasting Wound healed)",
               [STAY, {"effect": "treat_wound", "target": "party"}, decay(FONT_DECAY)],
               "The water closes an old hurt. Somewhere, the barrow drinks.", LANDING,
               requires={"wounded": "party"},
               label_if=[{"requires": {"core_worn": LEECH},
                          "text": "Drink from the font (one Lasting Wound healed, +%d Decay)" % FONT_DECAY}]),
        go_on("Leave it", "You leave the water as still as you found it."),
    ], read(head, clue, "The Leech core", "It drinks from whoever it gives to. (+%d Decay)" % FONT_DECAY,
            {"core_worn": LEECH}))
    # 3 — The Ossuary Wall (trap).
    head = "THE OSSUARY WALL"
    clue = "Skulls stacked floor to ceiling. Fresh scratches on the stones."
    prize = [gold(WALL_GOLD), {"effect": "item", "id": "health", "count": 1}]
    out["room_%d" % WALL] = page("%s\n\n%s" % (head, clue), [
        choice("Search with the reading (safe)", [STAY] + prize,
               "Third row, stepped over. Behind a loose skull: a purse and a potion.", LANDING,
               requires={"core_worn": SURVIVALIST}, hide_unmet=True),
        choice("Search blind (one hero, at random: -%d%% health)" % round(WALL_DMG * 100),
               [STAY, hurt(WALL_DMG, "random")] + prize,
               "A plate gives underfoot and bone bursts from the wall. Behind it: a purse and a potion.", LANDING),
        go_on("Bypass it", "You leave the dead their wall."),
    ], read(head, clue, "The Survivalist core", "Pressure plates, third row.", {"core_worn": SURVIVALIST}))
    # 4 — The Flooded Stair (trap / shortcut): it skips the next room (one step down, two rooms on).
    head = "THE FLOODED STAIR"
    clue = "A rotten stair, half under water. It cuts past the next room."
    out["room_%d" % STAIR] = page("%s\n\n%s" % (head, clue), [
        choice("Brace it and cross safely (+%d Decay)" % STEP_DECAY, step_down(2),
               "The Warrior takes the stair's weight on a shoulder, and the line crosses dry.",
               requires={"class_present": ["warrior"],
                         "reason": "Needs a Warrior, or the Bastion core, to brace it."}),
        choice("Cross unbraced (the last hero in line: -%d%% health; +%d Decay)" % (round(STAIR_DMG * 100), STEP_DECAY),
               step_down(2) + [hurt(STAIR_DMG, "last")], "The stair gives way under the last of you."),
        go_on("Take the long way", "You keep to the old steps."),
    ])
    # 5 — The Bone Choir (strange). Listening tells which rooms below hold guardians; the next fight pays for it.
    head = "THE BONE CHOIR"
    clue = "Skulls singing in the dark."
    listen = choice("Listen to the song",
                    [STAY, setc("heard", 1), {"effect": "fight_mod", "mod": "malice_start", "amount": CHOIR_MALICE,
                                              "scope": "next"}],
                    "The song goes on long after you stop listening.", LANDING,
                    label_if=[{"requires": {"core_worn": OCCULTIST},
                               "text": "Listen: learn where guardians wait (next fight: Malice %d%% full)"
                                       % round(CHOIR_MALICE * 100)}],
                    outcome_if=choir_readings())
    out["room_%d" % CHOIR] = page("%s\n\n%s" % (head, clue), [
        listen, go_on("Move on", "The singing follows you a while, then stops."),
    ], read(head, clue, "The Occultist core",
            "They sing of what waits below,\nand whoever hears them carries the song into the next fight.",
            {"core_worn": OCCULTIST}))
    # 6 — The Peat Witch's Larder (strange / trade).
    head = "THE PEAT WITCH'S LARDER"
    out["room_%d" % LARDER] = page("%s\n\nA Peat Witch among shelves of jars. She offers a trade: a Revive Potion, for a price." % head, [
        choice("Take the Revive Potion: one hero, at random, takes a Lasting Wound",
               [STAY, {"effect": "item", "id": WITCH_ITEM, "count": 1}, {"effect": "wound", "target": "random"}],
               "She takes her price with a thumbnail, and smiles.", LANDING),
        choice("Take the Revive Potion: +%d Decay" % LARDER_DECAY,
               [STAY, {"effect": "item", "id": WITCH_ITEM, "count": 1}, decay(LARDER_DECAY)],
               "She takes her price from the air itself.", LANDING),
        choice("Fight her for the larder", [STAY, fight("peat_witch", "larder_won",
                                                         "The witch is still. Her larder is yours.")],
               "She shrieks, and the jars rattle on their shelves."),
        go_on("Leave", "You decline. She goes back to her jars."),
    ])
    out["larder_won"] = page("Shelves of jars, and among them a few you trust.", [
        choice("Take what you trust (%d consumables)" % LARDER_ITEMS, [{"effect": "random_item", "count": LARDER_ITEMS}],
               "You leave the rest to the silt.", LANDING),
    ])
    # 7 — The Drowned Thane's Barrow (guardian).
    head = "THE DROWNED THANE'S BARROW"
    clue = "A seated figure, its crown rusted to its brow."
    out["room_%d" % THANE] = page("%s\n\n%s" % (head, clue), [
        choice("Wake it", [STAY, fight("drowned_thane", "thane_won", "The Thane sinks back into the silt.")],
               "Its eyes open."),
        go_on("Bow and pass", "You bow. It does not stir."),
    ], read(head, clue, "The Occultist core", "It is not dead. It is waiting.", {"core_worn": OCCULTIST}))
    out["thane_won"] = page("The Thane's hoard lies at the foot of its chair.", [
        choice("Take the hoard (+%d gold and a consumable)" % THANE_HOARD_GOLD,
               [gold(THANE_HOARD_GOLD), {"effect": "random_item", "count": 1}], "Grave-gold, and something sealed.", LANDING),
    ])
    # 8 — The Carrion Nest (guardian). Backing away leaves the descent: passing is the Pyromancer core's.
    head = "THE CARRION NEST"
    clue = "Scratching in the walls, many and small."
    out["room_%d" % NEST] = page("%s\n\n%s" % (head, clue), [
        choice("Fight the Carrion Pack for scraps", [STAY, fight("carrion_pack", "nest_won", "The scratching stops.")],
               "They pour out of the walls."),
        choice("Drive them off with fire, and pass free", [STAY], "Fire, and the walls go quiet.", LANDING,
               requires={"core_worn": PYROMANCER}, hide_unmet=True),
        choice("Back away, and climb out", [STAY], "You back up the stair the way you came, and keep what you found."),
    ], read(head, clue, "The Beastmaster core", "A whole pack, and hungry.", {"core_worn": BEASTMASTER}))
    out["nest_won"] = page("Among the bones of the nest: scraps worth taking.", [
        choice("Take the scraps (+%d gold)" % NEST_SCRAPS_GOLD, [gold(NEST_SCRAPS_GOLD)], "Picked clean, but coin is coin.",
               LANDING),
    ])
    # 9 — The Still Pool (a hidden guardian). It reads as treasure; the Sharpshooter core sees the Fen Lurker.
    head = "THE STILL POOL"
    clue = "Coins glint at the bottom."
    ambush = {"effect": "fight_mod", "mod": "turn_order", "target": "enemy:kind:fen_lurker", "place": "front",
              "scope": "next"}
    first = {"effect": "fight_mod", "mod": "turn_order", "target": "party", "place": "front", "scope": "next"}
    lurker = fight("fen_lurker", "pool_won", "The Lurker floats still in the pool.")
    sharp = {"core_worn": SHARPSHOOTER}
    out["room_%d" % POOL] = page("%s\n\n%s" % (head, clue), [
        choice("Wade in for the coins", [STAY, ambush, lurker], "The water heaves: a Fen Lurker, and it strikes first.",
               label_if=[{"requires": sharp, "text": "Strike first at the Fen Lurker"}],
               outcome_if=[{"requires": sharp, "text": "You strike before it rises."}],
               effects_if=[{"requires": sharp, "value": [STAY, first, lurker]}]),
        go_on("Leave the pool", "You leave the coins where they lie."),
    ], read(head, clue, "The Sharpshooter core", "Ripples against the current: a Fen Lurker waits below.", sharp))
    for c in out["room_%d" % POOL]["choices"][1:]:
        c["label_if"] = [{"requires": sharp, "text": "Avoid it, and go on"}]
    out["pool_won"] = page("The coins lie where the Lurker kept them.", [
        choice("Gather the coins (+%d gold)" % POOL_COINS_GOLD, [gold(POOL_COINS_GOLD)], "Wet, cold, and yours.", LANDING),
    ])
    return out


ORDINAL = {1: "the next room", 2: "the room after it", 3: "the third room down"}


def choir_readings():
    """What the song tells, by where the choir stands and what the deal put below it."""
    out = []
    for n in (3, 4):
        for d in range(1, n + 1):
            below = list(range(d + 1, n + 1))
            base = both(eq("depth", d), eq("rooms", n))
            if not below:
                out.append({"requires": base, "text": "The song is short: no room lies below, only the hall at the bottom."})
                continue
            for mask in range(1 << len(below)):
                req, said = dict(base), []
                for i, p in enumerate(below):
                    g = bool(mask >> i & 1)
                    req = both(req, {"counter_min": {"r%d" % p: GUARD_MIN}} if g else {"counter_max": {"r%d" % p: GUARD_MIN - 1}})
                    said.append("%s, %s" % (ORDINAL[i + 1], "a guardian" if g else "none"))
                out.append({"requires": req, "text": "The song counts the rooms below: %s." % "; ".join(said)})
    return out


def landing():
    var = []
    for n in (3, 4):
        var.append({"requires": both(eq("depth", n), eq("rooms", n)),
                    "text": "The stair ends below, at the bottom chamber. Above, the way out."})
        for d in range(1, n):
            base = both(eq("heard", 1), eq("depth", d), eq("rooms", n))
            var.append({"requires": both(base, {"counter_min": {"r%d" % (d + 1): GUARD_MIN}}),
                        "text": "The stair winds on into the dark. Above, the way out.\nThe choir sang of the room below: a guardian waits there."})
            var.append({"requires": both(base, {"counter_max": {"r%d" % (d + 1): GUARD_MIN - 1}}),
                        "text": "The stair winds on into the dark. Above, the way out.\nThe choir's song passed over the room below: no guardian."})
    down = choice("Descend deeper (+%d Decay)" % STEP_DECAY, step_down(), "You go down.", HALL,
                  label_if=[{"requires": both(eq("depth", n), eq("rooms", n)),
                             "text": "Descend to the bottom chamber (+%d Decay)" % STEP_DECAY} for n in (3, 4)])
    return page("The stair winds on into the dark. Above, the way out.", [
        down, choice("Climb out with what you found", [], "You climb back to the grey light, and keep what you found."),
    ], var)


def hall():
    return page("THE SLEEPER'S HALL\n\nBefore the Hollow Crown's empty throne, three things wait in the silt.\nYou may take one.", [
        choice("The Silt Crown: +6% damage per Lasting Wound, but no wound can be treated",
               [{"effect": "relic_grant", "id": "silt_crown"}],
               "The Crown is cold, and heavier than it looks. Every hurt the heroes carry is a tithe paid to it."),
        choice("A rune from beyond the party's classes: one of three",
               [{"effect": "rune_pick", "classes": "absent"}],
               "Three stones lie in the silt, carved in a hand none of you know.",
               requires={"runes_beyond_party": True}),
        choice("Every Lasting Wound healed, and the Decay pushed back %d" % -HALL_DECAY,
               [{"effect": "treat_wound", "target": "party", "all": True, "ignores_bar": True}, decay(HALL_DECAY)],
               "The silt draws the hurt out of every hero, and the dark above thins."),
    ])


def when():
    out = []
    for n in (3, 4):
        out.append({"requires": both(eq("moving", 1), eq("rooms", n), {"counter_min": {"depth": n + 1}}), "next": HALL})
    for d in range(1, DEPTHS + 1):
        for c in ROOMS:
            req = both(eq("moving", 1), eq("depth", d), eq("r%d" % d, c))
            if d == DEPTHS:
                req = both(req, {"counter_min": {"rooms": DEPTHS}})
            out.append({"requires": req, "next": "room_%d" % c})
    return out


def event():
    counters = {"depth": {"label": "Depth", "start": 0, "min": 0}}
    for name in ["rooms", "r1", "r2", "r3", "r4", "moving", "heard"]:
        counters[name] = {"start": 0, "hidden": True}
    steps = {"gate": page(
        "A flooded crypt opens under the barrow, its stair going down into black water.\n"
        "Every step down costs more than the road above: +%d Decay a step.\n"
        "You may climb out at any point, and keep what you found." % STEP_DECAY, [
            choice("Descend (+%d Decay)" % STEP_DECAY, step_down(), "You go down into the water.", HALL),
            choice("Leave the crypt sealed", [], "Some doors are better left shut."),
        ]), LANDING: landing(), HALL: hall()}
    steps.update(rooms())
    return {
        "title": "The Ossuary Descent",
        "kind": "tradeoff",
        "weight": 10,
        "requires": {"zone": ["drowned_barrow"]},
        "start": "gate",
        "counters": counters,
        "deal": [
            {"counters": ["rooms"], "hands": [{"weight": 1, "values": [3]}, {"weight": 1, "values": [4]}]},
            {"counters": ["r1", "r2", "r3", "r4"], "hands": [{"weight": 1, "values": ROOMS}]},
        ],
        "when": when(),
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
