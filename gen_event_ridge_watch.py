#!/usr/bin/env python3
"""Generate Ridge Watch (design: DoD/design/event-designs.md, Event 3) into data/events.json.

Usage: python3 gen_event_ridge_watch.py . (from the repo root). Writes the event, or replaces it in place; touches no other event.
Every figure is the design's: each sabotage +3 Decay (Thin the escort +6); two sabotages safe, a third allowed and spotted
(Malice 25% full); Steal the war-horn holds the elite's Malice spend for its first 3 turns; the Raid pays the elite fight's
spoils now, and that fight starts with Malice 25% full, the elite at the front, and pays nothing. The raided elite comes
for the heroes (the designer's ruling on PR #22): its fight is fought at their next step, whichever path they take
(`elite_hunts`, scripts/ridge_watch.gd).
Everything the event does to the fight is a fight modifier laid on the elite's node (scope "node", the nearest elite ahead).
"""
import json, sys

ID = "ridge_watch"
WITHIN = 16          # the rest of the zone: the watch's own reach (scripts/ridge_watch.gd WITHIN)
DECAY = 3            # each sabotage
DECAY_THIN = 6       # Thin the escort
SPOTTED_MALICE = 0.25
HORN_TURNS = 3
RAID_MALICE = 0.25
MAX_SABOTAGES = 3    # two safe, a third allowed (spotted)


def mod(**fields):
    """A fight modifier laid on the elite ahead."""
    fx = {"effect": "fight_mod", "scope": "node", "node_type": "elite", "within": WITHIN, "tag": ID}
    fx.update(fields)
    return fx


SPOTTED = mod(mod="malice_start", amount=SPOTTED_MALICE)


def sabotage(key, label, decay, laid, outcome):
    """One sabotage: counted, paid in Decay, its modifier laid; the third also gets the party spotted."""
    base = [{"effect": "counter", "name": "sabotages", "amount": 1},
            {"effect": "counter", "name": key, "amount": 1},
            {"effect": "decay", "amount": decay},
            laid]
    return {
        "label": "%s (+%d Decay)" % (label, decay),
        "label_if": [
            {"requires": {"counter_min": {key: 1}}, "text": "%s — done" % label.split(":")[0]},
        ],
        "requires": {"counter_max": {key: 0, "sabotages": MAX_SABOTAGES - 1}},
        "requires_if": [
            {"requires": {"counter_min": {key: 1}}, "value": {"counter_max": {key: 0}, "reason": "Done already."}},
            {"requires": {"counter_min": {"sabotages": MAX_SABOTAGES}},
             "value": {"counter_max": {"sabotages": MAX_SABOTAGES - 1},
                       "reason": "Three sabotages are all the night allows."}},
        ],
        "effects": base,
        "effects_if": [{"requires": {"counter_min": {"sabotages": MAX_SABOTAGES - 1}}, "value": base + [SPOTTED]}],
        "outcome": outcome,
        "next": "sabotage",
    }


def event():
    counters = {"sabotages": {"label": "Sabotages", "start": 0, "min": 0, "max": MAX_SABOTAGES}}
    for key in ["cut_sleep", "foul_opening", "war_horn", "thin_escort", "ambush"]:
        counters[key] = {"start": 0, "min": 0, "max": 1, "hidden": True}
    thin = sabotage("thin_escort", "{escort}: stays away from the fight", DECAY_THIN,
                    mod(mod="remove_escort", target="enemy:kind:{escort_kind}", count=1),
                    "Before dawn, one of the escort wanders from the fire and does not come back.")
    raid = [
        {"effect": "gold", "purse": "elite"},
        {"effect": "random_item", "count": 1, "relic_extra": "loot_extra"},
        {"effect": "ability_draft", "target": "party", "source": "elite"},
        {"effect": "rune_pick"},
        mod(mod="no_reward"),
        mod(mod="malice_start", amount=RAID_MALICE),
        mod(mod="turn_order", target="enemy:chief", place="front"),
        {"effect": "elite_hunts"},
    ]
    steps = {
        "ridge": {
            "scout": True,
            "text": "From a ridge above the road the heroes look down on a warband's camp: the elite fight that waits\n"
                    "for them ahead. Its fires burn low, and nobody below has seen them yet.",
            "choices": [
                {"label": "Sabotage the camp: an easier fight, paid for in Decay", "next": "sabotage",
                 "outcome": "The heroes settle in to wait for the fires to die."},
                {"label": "Raid the camp: the elite's spoils now, and a harder fight that pays nothing",
                 "effects": raid,
                 "outcome": "The heroes empty the war chest while the warband is out. It will know who did it,\n"
                            "and it comes for them: the fight finds them at their next step, whichever way they go,\n"
                            "with its Malice %d%% full and the elite at the front of the turn order."
                            % round(RAID_MALICE * 100)},
                {"label": "Leave them be", "outcome": "The heroes slip back down the far side of the ridge."},
            ],
        },
        "sabotage": {
            "scout": True,
            "text": "Choose the sabotages; each one costs Decay, the time it takes. Two are safe. A third is allowed,\n"
                    "but it always gets the heroes spotted: the fight then starts with the warband's Malice %d%% full."
                    % round(SPOTTED_MALICE * 100),
            # Two laid: the page says, above the choices, what the third will cost.
            "text_if": [{"requires": {"counter_min": {"sabotages": MAX_SABOTAGES - 1}, "counter_max": {"sabotages": MAX_SABOTAGES - 1}},
                         "text": "Two sabotages are laid, and both are safe. A third is allowed, but it gets the heroes\n"
                                 "spotted: the fight will start with the warband's Malice %d%% full." % round(SPOTTED_MALICE * 100)},
                        {"requires": {"counter_min": {"sabotages": MAX_SABOTAGES}},
                         "text": "Three sabotages are laid, and the heroes were seen laying the last: the fight will\n"
                                 "start with the warband's Malice %d%% full." % round(SPOTTED_MALICE * 100)}],
            "choices": [
                sabotage("cut_sleep", "Cut their sleep: the elite starts at the back of the turn order", DECAY,
                         mod(mod="turn_order", target="enemy:chief", place="back"),
                         "The heroes keep the camp awake all night. The elite will be slow to rise."),
                sabotage("foul_opening", "Foul their opening: the elite's first intent is cancelled", DECAY,
                         mod(mod="cancel_intent", target="enemy:chief"),
                         "The heroes foul the elite's gear. Its first move will come to nothing."),
                sabotage("war_horn", "Steal the war-horn: the elite can't use its Malice spend for the first %d turns" % HORN_TURNS, DECAY,
                         mod(mod="spend_lock", target="enemy:chief", turns=HORN_TURNS),
                         "The war-horn is gone. The elite will have to fight without it for a while."),
                {"label": "Thin the escort: one escort enemy of your choice doesn't show up (+%d Decay)" % DECAY_THIN,
                 "label_if": [{"requires": {"counter_min": {"thin_escort": 1}}, "text": "Thin the escort — done"}],
                 "requires": {"counter_max": {"thin_escort": 0, "sabotages": MAX_SABOTAGES - 1}},
                 "requires_if": [
                     {"requires": {"counter_min": {"thin_escort": 1}},
                      "value": {"counter_max": {"thin_escort": 0}, "reason": "Done already."}},
                     {"requires": {"counter_min": {"sabotages": MAX_SABOTAGES}},
                      "value": {"counter_max": {"sabotages": MAX_SABOTAGES - 1},
                                "reason": "Three sabotages are all the night allows."}}],
                 "next": "thin", "outcome": "The heroes watch the escort's fires."},
                sabotage("ambush", "Lay an ambush: one hero starts hidden, untargetable in the first round", DECAY,
                         mod(mod="hidden_hero", target="random"),
                         "The heroes lay an ambush on the road to the camp. One of them will start the fight hidden."),
                {"label": "Back to the ridge", "requires": {"counter_max": {"sabotages": 0}}, "hide_unmet": True,
                 "next": "ridge", "outcome": ""},
                {"label": "Slip away before dawn",
                 "outcome": "The heroes slip away before dawn. What they did tonight waits for them at the camp."},
            ],
        },
        "thin": {
            "scout": True,
            "text": "Which of the escort is kept from the fight?",
            "for_each_escort": thin,
            "choices": [{"label": "None of them — back to the camp", "next": "sabotage", "outcome": ""}],
        },
    }
    return {
        "title": "Ridge Watch",
        "kind": "tradeoff",
        "weight": 10,
        "requires": {"node_ahead": {"type": "elite", "within": WITHIN},
                     "reason": "Only when an elite fight lies ahead on the heroes' path."},
        "scout": True,
        "start": "ridge",
        "counters": counters,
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
