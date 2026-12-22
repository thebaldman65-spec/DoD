# Event nodes (Batch 38): every event lives in data/events.json — title,
# flavor text, selection weight, requirement conditions, and choices
# whose effects are verbs from the dispatch table below. Adding an event
# is a JSON edit; adding a VERB is one handler here. The run object is
# passed in explicitly (never read as an autoload) so headless tests can
# drive events against a bare run_state instance.
#
# BATCH BK §4 — EVENTS ARE RESOURCE CONVERSIONS NOW, in three kinds, and
# every entry carries its `kind`:
#   tradeoff (60%)  two or three conversions plus a DECLINE that is always
#                   available. Health for a rune, gold for maximum health,
#                   health for talent points — a rate offered, taken or not.
#   boon     (25%)  a straight benefit, no cost.
#   bane     (15%)  a straight detriment, and ONE choice: a bane the player
#                   could not have avoided is only fair if it costs a
#                   RESOURCE, never a run.
# THE THREE SHARE ONE ICON ON THE MAP AND ONE COLOUR. A node that announced
# itself as a bane would simply never be walked onto — it would be a wall
# with extra steps rather than a gamble. `kind` is read HERE, by the draw,
# and nowhere the player can see.
#
# NO BANE MAY REDUCE A HERO BELOW 1 HP, and that is a property of the verbs
# rather than of the authoring: `damage_pct` floors at 1 and `max_hp_pct`
# floors max HP at 10 and re-clamps HP into [1, max]. test_batch_bk drives
# every bane against a 1-HP party as the negative control.
#
# THE EFFECT VOCABULARY (the load-bearing part — 15 events is nothing,
# the schema is everything):
#   gold          {amount}                 +/- flat gold (floors at 0)
#   gold_pct      {amount}                 +/- fraction of current gold
#   heal_pct      {amount, target}         heal % of max HP (living only)
#   damage_pct    {amount, target}         lose % of max HP (never kills:
#                                          floors at 1 HP)
#   mana_pct      {amount, target}         +/- % of max Mana
#   max_hp_pct    {amount, target}         permanent-for-run max HP shift
#                                          (floors at 10; HP re-clamped)
#   attack_pct    {amount, target}         permanent-for-run Attack shift
#                                          (member event_attack_pct, read
#                                          at battle spawn)
#   item          {id, count}              grant/remove a consumable
#   random_item   {count}                  LOOT_POOL rolls
#   revive_pct    {amount}                 all fallen return at % max HP
#   relic_grant   {}                       random inactive relic joins the
#                                          run (slots full = 40g instead)
#   decay         {amount}                 the Decay moved by `amount`
#                                          (BATCH LC; never grown by it)
#   treat_wound   {target}                 one wound treated: the oldest of
#                                          the target's hero carrying the
#                                          most (BATCH LD, `Run.wound_to_treat`)
#
# TARGET SELECTORS: "party" (default) | "random" | "lowest_hp" | "fell"
#   | "class:<warrior|mage|cleric|hunter>" — living members only, except
#   revive_pct which exists for the dead. "fell" is a hero down when the
#   last won fight ended (`BattleUnit.FELL_LAST_FIGHT`).
#
# REQUIREMENT CONDITIONS (event-level gates selection, choice-level
# greys the button): min_gold, max_gold, zone_slot [slots], zone [zone ids],
# has_item {id}, spec_in_party [spec ids], fallen_hero (bool), fell_last_fight (bool),
# wounded (a target selector: a hero it selects carries a wound — BATCH LD).
#
# ══ THE EVENT ENGINE (feat/event-engine) — AN EVENT BUILT FROM DATA ALONE ════════════════════════════════════════════
# Every field below is optional, and an event that carries none of them reads exactly as it always did: one page of
# `text` and `choices`, and a choice that ends the event on its `outcome`.
#   steps        {step id: {text, choices}}   named pages. The top-level `text` and `choices` are the step "" — the
#   start        step id                      page an event opens on unless `start` names another.
#   choice.next  step id                      the page a choice leads to; a choice with no `next` ends the event.
#   counters     {name: {label, start, min, max, hidden}}   numbers held for the event's own duration, drawn under
#                                             its text, moved by the `counter` and `counter_set` verbs, and read by
#                                             the `counter_min` and `counter_max` conditions.
#   when         [{requires, next | end}]     checked after every choice, first match wins: a counter running out
#                                             sends the party to a page (or ends the event) whatever was chosen.
#   <field>_if   [{requires, text}]           `text_if`, `label_if`, `outcome_if`: the first variant whose requirement
#                                             holds replaces the field, so a clue can read partial or full.
#   test         true                         a TEST event: never drawn, never scheduled into a real run's chronicle;
#                                             it lives in `data/events_test.json` and the debug picker reaches it.
#   scheduled_only true                       never drawn; it appears only when a choice schedules it.
# The run's own state is on `Run`: `run_flags` (named flags that last the run), `scheduled_events` and `events_due`
# (returning events), `event_state` (the event in progress: its page, its counters, a pick of a node waiting). All four
# ride the save (v19).
# MORE VERBS: counter {name, amount} · counter_set {name, value} · flag {name} · unflag {name} ·
#   schedule {event, steps: N} | {event, at: "before_boss"} | {event, at: "choose", within: N} ·
#   fight {enemies: [kinds]} | {group: "fight" | "elite"} | {elite: kind}, + win_step, win_text, theme — the party fights
#   (`Run.begin_event_fight`); a win reopens the event on `win_step` (or ends it, with none); a loss is any lost fight.
# THE MINI-GAMES (feat/minigames): press_sequence {presses, sweep_times | sweep_start + sweep_factor, profile, on_perfect,
#   on_good, on_fail, end_if} — up to N presses of the timing bar, each grade's effects applied as it lands, the player
#   free to stop between presses · duel {champion, win_step, lose_step, decline_step} — one hero against a champion of
#   `data/duel.json`. Both hold the event until they end, then go on to a page; `scripts/minigames.gd` has the rules.
#   feat/event-duel: a duel's `essences` {champion: {name, kind, chance, words}} gives the winner that champion's Essence
#   for the run (`MiniGames.essence_grant`); the battle rolls it (`_essence_roll`, scripts/battle_cast.gd).
# MORE CONDITIONS: flags [names] (all set) · not_flags [names] (none set) · counter_min {name: n} ·
#   counter_max {name: n} · reason "text" (the greyed sentence for any of these four).
# ══ feat/fight-modifiers ══
# VERBS: fight_mod {mod, scope, amount, turns, count, target, place, types, node_type, within, tag} — a modifier laid on
#   the fights ahead (`FightMods`, scripts/fight_mods.gd, has every field and kind) · fight_mod_remove {mod | tag}.
# CONDITIONS: track_min {key: n} · track_max {key: n} — the run's tracking (`FightMods.TRACK_KEYS`); `reason` greys them too.
# ══ THE ICE-LOCKED CARAVAN (feat/event-caravan) — what its puzzle needed that the engine could not say ═══════════════
#   deal         [{counters, hands, unless}]  dealt once, when the event opens, in order: one of `hands` is drawn by its
#                                             `weight`, its `values` shuffled onto the entry's counters that no earlier
#                                             entry dealt (a short hand deals some of them, a long one a random few of its
#                                             values); `unless` [values] skips the entry when an earlier one dealt any.
#   choice.effects_if / choice.requires_if  [{requires, value}]   the first variant whose requirement holds replaces the
#                                             choice's `effects` or `requires`, so what a choice does can read the deal.
#   choice.hide_unmet true                    a choice whose requirement fails is not drawn at all (a core rune's own way).
#   choice.walk_away true                     Escape takes this choice though it does something (the Stranger's Walk on,
#                                             which ends the thread); unmarked, Escape takes the first that does nothing.
# MORE CONDITIONS: the caravan reads the Ash Market's core_worn and class_present (below).
#   mana_pct {of: "current"} takes its share of the Mana each hero has now, and passes over a Warrior's Rage.
# THE ASH MARKET (feat/event-ash-market): `auction` {rivals, lots, covered, readings, end_text} makes the event's page a
#   sealed-bid market, played by scripts/event_auction.gd ( the rivals' rules, the covered lot, the sale) and
#   drawn by scripts/auction_panel.gd. Its page's `choices` are kept (the market's are the walk-away), so the sim's bot leaves.
#   Verb: rune_pick {} — one hero is owed a pick of three runes, as the elite cache's (`Run.queue_rune_pick`).
#   Conditions: core_worn [engine ids] (a hero wears one: a core rune) · class_present [class keys].
# THE OSSUARY DESCENT (feat/event-ossuary; built from gen_event_ossuary.py) — what its rooms needed that the engine could not say:
#   wound {target}            one Lasting Wound of a random kind on each hero the selector picks, through the one writer
#                             (`Run.add_wound`); a hero at the limit takes none, and the line says so.
#   treat_wound {all}         every wound of every hero the selector picks, not one. Every treatment asks the one check
#                             first (`Run.treat_barred`: the Silt Crown) and treats nothing while it bars them, saying so;
#                             {ignores_bar: true} is the one treatment past it (the Sleeper's Hall's third reward).
#   relic_grant {id}          that relic, a unique one outside the three slots (the Silt Crown); without `id`, as before.
#   rune_pick {classes: "absent"}  the pick of three drawn from the runes of the classes no hero belongs to
#                             (`Run.absent_class_rune_ids`).
#   target "last"             the last living hero in the line-up.
#   Conditions: runes_beyond_heroes true (a rune is written for a class not in the party) · treat_barred true|false (the
#   one check bars treatment, or not: the Caravan's clear-ice kit says so); `wounded` greys with the one check's sentence.
# THE DEBT-TAKER (feat/event-debt-taker): verb `debt` {loan, price, effects} — opens a debt at `price` and applies the loan's
#   own `effects` (a fight modifier among them is tagged to the debt and lifted when it is settled); the ledger, the map's
#   settling and the reckoning before the final boss are `scripts/debts.gd`'s. A page with `ledger` ("settle" | "reckoning")
#   draws the debts to pay (`scripts/debt_panel.gd`). `treat_wound {all: true}` (the Ossuary's) treats Mercy's wounds,
#   through the one check (`Run.treat_barred`): while the Silt Crown is held Mercy is greyed and treats nothing.
#   Event field `once_per_zone` true: the draw offers it again after it was seen, but never twice in one zone. Event field
#   `terms`: the ledger's figures (interest a step, its cap, where payments double, the Decay's range), read by debts.gd.
# THE STRANGER'S THREAD (feat/event-stranger): three returning events, read from run flags. What it needed:
#   schedule {at: "next_zone", slot} (the next zone's column `slot`, its first by default) · {at: "before_end_boss"} (the
#   final zone's boss column: the event opens after that fight, with the end boss ahead) — `Run.schedule_event`.
#   Verb: relic_take {} — the run's most valuable relic is taken (a rare before a common; the first held of its tier), and
#   with it the hero who held it loses it. Condition: min_relics n (the run holds at least n relics).
#   fight_mod fields name, against: "elite", fraction, and the kind fight_gold (`FightMods`).
# RIDGE WATCH (feat/event-ridge-watch): `scout` true on the event pins the elite fight nearest ahead as the event opens
#   (scripts/ridge_watch.gd: its warband, first moves and opening order, read again by that fight); `scout` true on a page
#   draws the watch above its text. page.for_each_escort {choice} — one choice per escort kind of the scouted warband,
#   "{escort}" its name and "{escort_kind}" its id (`page_choices`). Condition: node_ahead {type, within} — a node of that
#   type lies ahead on the path. Verb fields: gold {purse: node type} pays that fight's purse (`Run.award_gold`) ·
#   random_item {relic_extra: hook} adds the relics' extra rolls · ability_draft {source} names the pick's door.
#   Verb: elite_hunts {} — the Raid: the scouted elite comes for the heroes (the designer's ruling on PR #22). Its fight is
#   fought at the next node they step onto, whichever path they take, and replaces what stood there; its camp becomes an
#   ordinary fight (`RidgeWatch.mark_hunt`, then `RidgeWatch.hunt_step` from `Run.advance`).
# THE FORGE-BELL (feat/event-forge-bell) — what tempering one hero's weapon needed that the engine could not say:
#   choice.each_hero true                     the choice is drawn once per living hero (`page_choices`), `{hero}` in its
#                                             label and outcome read as that hero's name, and choosing it picks the hero
#                                             (verb pick_hero, put first): the event holds the pick in `event_state.hero`.
#   effect.requires {requires}                any effect, in a choice or a press grade, is applied only while its
#                                             requirement holds, read when it is applied (a Warrior's first crack).
#   Target "picked" — the hero the event picked. Condition picked_class [class keys] — the picked hero is of one.
#   Verbs: pick_hero {index} · say {text} (a line, nothing else) · attack_pct {until: "zone"} — the shift lasts until the
#   zone ends (`event_attack_zone` on the hero, read only while the run stands in the zone that laid it).
# THE OATH-STONE (feat/event-oath-stone): verb oath {oath, from} — the party swears oath `oath` of event `from`'s `oath`
#   block (its oaths, their watches, its tiers and the break's curse: scripts/oaths.gd has the rules). One oath a run.
class_name Events

# THE MINI-GAMES' glue (feat/minigames), reached by preload.
const MiniGames := preload("res://scripts/minigames.gd")
# THE DEBT-TAKER's ledger, reached by preload.
const Debts := preload("res://scripts/debts.gd")
# RIDGE WATCH's scout, reached by preload.
const RidgeWatch := preload("res://scripts/ridge_watch.gd")
# THE OATH-STONE's rules (feat/event-oath-stone), reached by preload.
const Oaths := preload("res://scripts/oaths.gd")

const DATA_PATH := "res://data/events.json"

const VERBS := ["gold", "gold_pct", "heal_pct", "damage_pct", "mana_pct",
	"max_hp_pct", "attack_pct", "item", "random_item",
	"revive_pct", "relic_grant", "rune_grant", "ability_draft", "decay", "treat_wound",
	"counter", "counter_set", "flag", "unflag", "schedule", "fight", "fight_mod", "fight_mod_remove", "press_sequence", "duel", "rune_pick", "wound", "debt", "relic_take", "elite_hunts",
	"pick_hero", "say", "oath"]

# The test events: their own file, so `ids()` — the draw, the chronicle's count and every gate that walks the authored
# events — never holds one. `config` reads both files.
const TEST_DATA_PATH := "res://data/events_test.json"
# How far ahead `schedule {at: "choose"}` offers nodes when the choice names no `within`.
const CHOOSE_WITHIN := 4

# §4's own worked example — "health for a rune" — needs a rune the event can
# hand over, and nothing in the vocabulary could hand one over. ONE new verb,
# routed through Run.grant_rune (the same door the elite cache and the rich
# arm already use), so an event rune is generated, priced and scoped exactly
# like every other rune. Equipped on arrival when a slot is free, pouched
# when it is not: an event must not be the one source that can overfill.
#
# NOT WRITTEN, and the reason is worth keeping: §4 also suggests "a held rune
# for two of lower rarity". That needs a rune to be SURRENDERED, and when this
# was written nothing removed a rune from a hero (the Peddler buys one since HK §3). Building the removal path for
# one event would put a second, untested writer next to the one careful one.
# **AND BATCH ES §1 REMOVED THE OTHER HALF OF IT: there are no rune tiers, so
# "of lower rarity" now names nothing.** The event would have to be re-specified
# before it could be built, on top of the surrender path it always needed.
# **RETIRED AT JZ (JY's ruling 11, the designer's): the Peddler already turns a rune into gold.**
const KIND_WEIGHTS := {"tradeoff": 60, "boon": 25, "bane": 15}

static var _data := {}
static var _test_data := {}


static func _load() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open(DATA_PATH, FileAccess.READ)
		_data = JSON.parse_string(f.get_as_text())
	return _data


static func _load_test() -> Dictionary:
	if _test_data.is_empty():
		var f := FileAccess.open(TEST_DATA_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_test_data = parsed
	return _test_data


static func ids() -> Array:
	return _load().keys()


# The test events' ids, for the debug picker. Never part of `ids()`.
static func test_ids() -> Array:
	return _load_test().keys()


static func exists(id: String) -> bool:
	return _load().has(id) or _load_test().has(id)


static func is_test(id: String) -> bool:
	return _load_test().has(id) or bool(config(id).get("test", false))


static func config(id: String) -> Dictionary:
	if _load().has(id):
		return _load()[id]
	return _load_test().get(id, {})


# Weighted, requirement-filtered, non-repeating draw. Every event seen
# this run is excluded until nothing is left, then the seen filter is
# dropped (a 20-entry pool against ~5 events a run makes that rare).
#
# BATCH BK §4: the KIND is drawn first, at 60/25/15, and the weight inside
# `kind` decides which entry of that kind. Drawing the kind first is what
# makes the ratio a property of the design rather than of how many events
# happen to be authored — adding a ninth boon must not make boons commoner.
# A kind with nothing eligible left falls through to the whole pool rather
# than returning nothing: a spent bane pool should not close the node.
static func pick(run: Node) -> String:
	var seen: Array = run.get("seen_events")
	var fresh := _eligible(run, seen)
	if fresh.is_empty():
		fresh = _eligible(run, [])
	if fresh.is_empty():
		return ""
	var want := _draw_kind()
	var of_kind: Array = fresh.filter(
		func(id): return String(config(String(id)).get("kind", "boon")) == want)
	var drawn := _weighted(of_kind if not of_kind.is_empty() else fresh)
	# THE DEBT-TAKER — an event drawn once a zone is booked against the zone it was drawn in.
	if drawn != "" and bool(config(drawn).get("once_per_zone", false)):
		(run.get("run_flags") as Dictionary)[zone_seen_flag(run, drawn)] = true
	return drawn


# The run flag that books a `once_per_zone` event against the zone the party stands in.
static func zone_seen_flag(run: Node, id: String) -> String:
	return "drawn_in_zone:%s:%d" % [id, int(run.get("zone_idx"))]


static func _draw_kind() -> String:
	var total := 0
	for k in KIND_WEIGHTS:
		total += int(KIND_WEIGHTS[k])
	var roll := randi_range(1, total)
	for k in KIND_WEIGHTS:
		roll -= int(KIND_WEIGHTS[k])
		if roll <= 0:
			return String(k)
	return "tradeoff"


static func _weighted(ids: Array) -> String:
	if ids.is_empty():
		return ""
	var total := 0
	for id in ids:
		total += int(config(String(id)).get("weight", 10))
	var roll := randi_range(1, total)
	for id in ids:
		roll -= int(config(String(id)).get("weight", 10))
		if roll <= 0:
			return String(id)
	return String(ids.back())


static func kind(id: String) -> String:
	return String(config(id).get("kind", "boon"))


static func _eligible(run: Node, seen: Array) -> Array:
	var out: Array = []
	for id in _load():
		var cfg := config(id)
		if bool(cfg.get("test", false)) or bool(cfg.get("scheduled_only", false)):
			continue
		# THE DEBT-TAKER — a `once_per_zone` event is offered again in a later zone, never twice in one.
		if bool(cfg.get("once_per_zone", false)):
			if run_flag(run, zone_seen_flag(run, String(id))):
				continue
		elif seen.has(id):
			continue
		if requires_met(run, cfg.get("requires", {})):
			out.append(id)
	return out


static func requires_met(run: Node, req: Dictionary) -> bool:
	return failed_reason(run, req) == ""


# The single implementation of the requirement check (Batch AC): returns
# "" when the requirement is met, otherwise a human sentence naming the
# FIRST condition that failed. requires_met above is this function read as
# a boolean, so the greyed-out choice tooltip on the event screen and the
# pass/fail column in the debug event picker can never disagree with the
# gate that actually filters the draw.
static func failed_reason(run: Node, req: Dictionary) -> String:
	if req.is_empty():
		return ""
	if req.has("min_gold") and int(run.get("gold")) < int(req["min_gold"]):
		return "Needs %d gold (the heroes have %d)." % [int(req["min_gold"]),
			int(run.get("gold"))]
	if req.has("max_gold") and int(run.get("gold")) > int(req["max_gold"]):
		return "Needs %d gold or less (the heroes have %d)." % [int(req["max_gold"]),
			int(run.get("gold"))]
	if req.has("zone_slot") and not _slot_listed(req["zone_slot"],
			int(run.get("zone_idx")) + 1):
		var slots := PackedStringArray()
		for slot in req["zone_slot"]:
			slots.append(str(int(slot)))
		return "Only in zone %s (the heroes are in zone %d)." % [
			"/".join(slots), int(run.get("zone_idx")) + 1]
	# BATCH JS §1 — A SLOT IS NO LONGER A ZONE: since JX §1 any zone stands at any stage (JS put two at slots 1 and 3), so an
	# event written for a zone names it (`zone`, zone ids), read off the run's own draw (`zone_draw`).
	# The run's own draw is read, never re-drawn: a run with none drawn yet meets no zone requirement.
	var drawn: Array = run.get("zone_draw")
	var here := "" if drawn.is_empty() else String(drawn[clampi(int(run.get("zone_idx")), 0, drawn.size() - 1)])
	if req.has("zone") and not (req["zone"] as Array).has(here):
		var zones := PackedStringArray()
		for z in req["zone"]:
			zones.append("the " + String((run.ZONE_DEFS as Dictionary).get(String(z), {}).get("name", String(z))).trim_prefix("The "))
		return "Only in %s (the heroes are in the %s)." % [" or ".join(zones), String(run.get("zone_name")).trim_prefix("The ")]
	if req.has("has_item"):
		var items: Dictionary = run.get("items")
		if int(items.get(String(req["has_item"]), 0)) <= 0:
			return "Needs a %s." % run.ITEM_INFO[String(req["has_item"])][0]
	if req.has("spec_in_party"):
		var found := false
		var names := PackedStringArray()
		for spec in req["spec_in_party"]:
			names.append(String(Classes.SPEC_INFO.get(String(spec), {}).get(
				"name", spec)))
		for member in run.get("party"):
			if req["spec_in_party"].has(String(member.get("spec", ""))):
				found = true
		if not found:
			return "Needs one of: %s, among the heroes." % ", ".join(names)
	if req.has("fallen_hero"):
		var any_fallen := false
		for member in run.get("party"):
			if int(member["hp"]) <= 0:
				any_fallen = true
		if bool(req["fallen_hero"]) != any_fallen:
			return "Needs a fallen hero." if bool(req["fallen_hero"]) \
				else "Needs every hero standing."
	# BATCH JD §4 — THE CAIRN'S REQUIREMENT (JD §0.2, the designer's): no hero stands at 0 between fights and none ever
	# will, so `fallen_hero` above can never be met; this reads who the last won fight left down.
	if req.has("fell_last_fight"):
		var any_fell := false
		for member in run.get("party"):
			if member.get(BattleUnit.FELL_LAST_FIGHT, false):
				any_fell = true
		if bool(req["fell_last_fight"]) != any_fell:
			return "Needs a hero left down by the last fight." if bool(req["fell_last_fight"]) \
				else "Needs every hero standing when the last fight ended."
	# BATCH LD — A TREATMENT GREYS UNTIL IT HAS A WOUND TO TREAT: the value is the choice's own target selector, so a
	# choice that treats a hero who fell asks whether a hero who fell carries one.
	# feat/event-ossuary — and through the one check first: while the Silt Crown is held the treatment greys, naming it.
	if req.has("wounded") and String(run.treat_barred()) != "":
		return String(run.treat_barred())
	if req.has("wounded") and run.wound_to_treat(_targets(run, {"target": String(req["wounded"])})).is_empty():
		return "Needs a hero carrying a wound." if String(req["wounded"]) != "fell" \
			else "Needs a hero left down by the last fight who carries a wound."
	# THE ASH MARKET — a core rune worn by a hero (`Runes.held_engines`: the worn engines), or a class among the heroes.
	if req.has("core_worn"):
		var cores := PackedStringArray()
		var worn := false
		for eng in req["core_worn"]:
			cores.append(Classes.engine_title(String(eng)))
		for member in run.get("party"):
			for eng2 in Runes.held_engines(member):
				if (req["core_worn"] as Array).has(eng2):
					worn = true
		if not worn:
			return String(req.get("reason", "Needs a hero wearing the %s core rune." % " or ".join(cores)))
	# feat/event-ossuary — whether the one check bars treatment now (a text variant's own condition: the Caravan's kit).
	if req.has("treat_barred") and bool(req["treat_barred"]) != (String(run.treat_barred()) != ""):
		return String(req.get("reason", "A wound can be treated." if bool(req["treat_barred"]) else String(run.treat_barred())))
	# feat/event-ossuary — a rune written for a class no hero belongs to (the Sleeper's Hall's out-of-class pick).
	if req.has("runes_beyond_heroes") and bool(req["runes_beyond_heroes"]) \
			and (run.absent_class_rune_ids() as Array).is_empty():
		return String(req.get("reason", "Every class is among the heroes: no rune lies outside them."))
	# THE STRANGER'S THREAD — the run holds at least this many relics.
	if req.has("min_relics") and (run.get("active_relics") as Array).size() < int(req["min_relics"]):
		return String(req.get("reason", "Needs a relic."))
	if req.has("class_present"):
		var here_class := false
		for member in run.get("party"):
			if (req["class_present"] as Array).has(String(member.get("key", ""))):
				here_class = true
		if not here_class:
			var classes := PackedStringArray()
			for ck in req["class_present"]:
				classes.append(String(ck).capitalize())
			return String(req.get("reason", "Needs a %s among the heroes." % " or ".join(classes)))
	# THE EVENT ENGINE — the run's flags and the event's own counters. A flag is hidden state, so its sentence is the
	# requirement's own `reason` when it carries one, and a plain one when it does not.
	if req.has("flags"):
		for fl in req["flags"]:
			if not run_flag(run, String(fl)):
				return String(req.get("reason", "The way is not open yet."))
	if req.has("not_flags"):
		for fl in req["not_flags"]:
			if run_flag(run, String(fl)):
				return String(req.get("reason", "That way is closed now."))
	if req.has("counter_min"):
		for cn in req["counter_min"]:
			var have := counter_value(run, String(cn))
			if have < int(req["counter_min"][cn]):
				return String(req.get("reason", "Needs %s at %d or more (it is %d)." % [
					counter_label(run, String(cn)), int(req["counter_min"][cn]), have]))
	# feat/fight-modifiers — the run's tracking, read by name (`Run.track`).
	if req.has("track_min"):
		for tk in req["track_min"]:
			var have := int((run.get("run_track") as Dictionary).get(String(tk), 0))
			if have < int(req["track_min"][tk]):
				return String(req.get("reason", "Needs %s at %d or more (it is %d)." % [
					String(FightMods.TRACK_WORDS.get(String(tk), tk)), int(req["track_min"][tk]), have]))
	if req.has("track_max"):
		for tk in req["track_max"]:
			var have := int((run.get("run_track") as Dictionary).get(String(tk), 0))
			if have > int(req["track_max"][tk]):
				return String(req.get("reason", "Needs %s at %d or less (it is %d)." % [
					String(FightMods.TRACK_WORDS.get(String(tk), tk)), int(req["track_max"][tk]), have]))
	# RIDGE WATCH — a node of a type ahead on the path, within `within` columns (the rest of the zone by default).
	if req.has("node_ahead"):
		var na: Dictionary = req["node_ahead"]
		var want := String(na.get("type", ""))
		var found_node := false
		for opt in run.upcoming_nodes(int(na.get("within", RidgeWatch.WITHIN))):
			if String((opt as Dictionary).get("type", "")) == want:
				found_node = true
				break
		if not found_node:
			return String(req.get("reason", "Needs a %s ahead on the heroes' path." % String(
				FightMods.TYPE_WORDS.get(want, want))))
	# THE FORGE-BELL — the class of the hero the event picked (`event_state.hero`); none picked meets nothing.
	if req.has("picked_class"):
		var picked := picked_hero(run)
		if picked.is_empty() or not (req["picked_class"] as Array).has(String(picked.get("key", ""))):
			var pcs := PackedStringArray()
			for ck in req["picked_class"]:
				pcs.append(String(ck).capitalize())
			return String(req.get("reason", "Needs the hero chosen here to be a %s." % " or ".join(pcs)))
	if req.has("counter_max"):
		for cn in req["counter_max"]:
			var have := counter_value(run, String(cn))
			if have > int(req["counter_max"][cn]):
				return String(req.get("reason", "Needs %s at %d or less (it is %d)." % [
					counter_label(run, String(cn)), int(req["counter_max"][cn]), have]))
	return ""


# ══ THE EVENT ENGINE — THE EVENT IN PROGRESS ═════════════════════════════════════════════════════════════════════════
# `run.event_state` is the event being played: {id, step, counters, prev, choose, then}. It is opened for an id the
# first time the screen (or the sim) asks, and kept while that id is the one in progress, so a resumed save goes back
# to the page and the counters it left. An event with no steps and no counters opens a state that changes nothing.
static func session(run: Node, id: String) -> Dictionary:
	var st: Dictionary = run.get("event_state")
	if String(st.get("id", "")) != id:
		st.clear()
		st["id"] = id
		st["step"] = String(config(id).get("start", ""))
		var counters := {}
		var defs: Dictionary = config(id).get("counters", {})
		for cn in defs:
			counters[String(cn)] = int((defs[cn] as Dictionary).get("start", 0))
		st["counters"] = counters
		_deal(config(id).get("deal", []), counters)
		# RIDGE WATCH — the elite ahead is scouted, and its opening pinned, as the event opens.
		if bool(config(id).get("scout", false)):
			RidgeWatch.scout(run)
	return st


# A page's choices: its `choices`, after one for each escort of the scouted warband when it carries `for_each_escort`.
# The event screen, its Escape and the sim's bot read a page's choices here.
static func page_choices(run: Node, page: Dictionary) -> Array:
	var out: Array = []
	if page.get("for_each_escort") is Dictionary:
		out.append_array(RidgeWatch.expand_escorts(run, page["for_each_escort"]))
	out.append_array(_each_hero_choices(run, page.get("choices", [])))
	return out


# THE ICE-LOCKED CARAVAN — the event's `deal`, onto its counters, once, as the event opens (see the header).
static func _deal(entries: Array, counters: Dictionary) -> void:
	var dealt := {}
	for e in entries:
		if not (e is Dictionary):
			continue
		var entry: Dictionary = e
		var skip := false
		for cn in dealt:
			if (entry.get("unless", []) as Array).has(counters[cn]) \
					or (entry.get("unless", []) as Array).has(float(counters[cn])):
				skip = true
		if skip:
			continue
		var open: Array = []
		for cn in entry.get("counters", []):
			if not dealt.has(String(cn)):
				open.append(String(cn))
		var hands: Array = entry.get("hands", [])
		if open.is_empty() or hands.is_empty():
			continue
		var total := 0
		for h in hands:
			total += int((h as Dictionary).get("weight", 1))
		var roll := randi_range(1, maxi(total, 1))
		var hand: Dictionary = hands.back()
		for h in hands:
			roll -= int((h as Dictionary).get("weight", 1))
			if roll <= 0:
				hand = h
				break
		var values: Array = (hand.get("values", []) as Array).duplicate()
		values.shuffle()
		open.shuffle()
		for i in mini(values.size(), open.size()):
			counters[open[i]] = int(values[i])
			dealt[open[i]] = true


# The page `step` of event `id`: the event itself for the step "", an entry of its `steps` otherwise.
static func step_cfg(id: String, step: String) -> Dictionary:
	var cfg := config(id)
	if step == "":
		return cfg
	return (cfg.get("steps", {}) as Dictionary).get(step, {})


static func run_flag(run: Node, name: String) -> bool:
	var flags: Variant = run.get("run_flags")
	return flags is Dictionary and (flags as Dictionary).has(name)


static func counter_value(run: Node, name: String) -> int:
	var st: Variant = run.get("event_state")
	if not (st is Dictionary):
		return 0
	return int(((st as Dictionary).get("counters", {}) as Dictionary).get(name, 0))


static func _counter_def(run: Node, name: String) -> Dictionary:
	var st: Dictionary = run.get("event_state")
	return ((config(String(st.get("id", ""))).get("counters", {}) as Dictionary).get(name, {}) as Dictionary)


static func counter_label(run: Node, name: String) -> String:
	return String(_counter_def(run, name).get("label", name.capitalize()))


# The counters line the screen draws under the text: every counter not marked hidden, in authored order. "" for none.
static func counters_line(run: Node) -> String:
	var st: Dictionary = run.get("event_state")
	var defs: Dictionary = config(String(st.get("id", ""))).get("counters", {})
	var parts := PackedStringArray()
	for cn in defs:
		if not bool((defs[cn] as Dictionary).get("hidden", false)):
			parts.append("%s: %d" % [counter_label(run, String(cn)), counter_value(run, String(cn))])
	return "   ·   ".join(parts)


static func _set_counter(run: Node, name: String, value: int) -> String:
	var st: Dictionary = run.get("event_state")
	var def := _counter_def(run, name)
	if def.has("min"):
		value = maxi(value, int(def["min"]))
	if def.has("max"):
		value = mini(value, int(def["max"]))
	if not (st.get("counters") is Dictionary):
		st["counters"] = {}
	st["counters"][name] = value
	if bool(def.get("hidden", false)):
		return ""
	return "%s: %d" % [counter_label(run, name), value]


# A text field as the party reads it: the first of its `<field>_if` variants whose requirement holds, or the field.
static func reveal(run: Node, entry: Dictionary, field: String) -> String:
	for v in entry.get(field + "_if", []):
		if v is Dictionary and failed_reason(run, (v as Dictionary).get("requires", {})) == "":
			return String((v as Dictionary).get("text", ""))
	return String(entry.get(field, ""))


# A choice with its label and outcome revealed. A choice with no variants is returned as it is, not a copy.
static func reveal_choice(run: Node, choice: Dictionary) -> Dictionary:
	if not (choice.has("label_if") or choice.has("outcome_if") or choice.has("effects_if") or choice.has("requires_if")):
		return choice
	var out: Dictionary = choice.duplicate(true)
	out["label"] = reveal(run, choice, "label")
	out["outcome"] = reveal(run, choice, "outcome")
	# THE ICE-LOCKED CARAVAN — what the choice does, and what it needs, as the deal and the counters stand.
	for field in ["effects", "requires"]:
		for v in choice.get(field + "_if", []):
			if v is Dictionary and failed_reason(run, (v as Dictionary).get("requires", {})) == "":
				var val: Variant = (v as Dictionary).get("value", [] if field == "effects" else {})
				out[field] = val.duplicate(true) if (val is Array or val is Dictionary) else val
				break
	return out


# Where the event goes after `choice` was applied: a step id, or "" to end. The event's `when` list is read first, so a
# counter that has run out decides the page whatever was chosen; a `when` that would send the party to the page it
# stands on is skipped, so a page a trigger opened can be answered.
static func next_step(run: Node, id: String, choice: Dictionary) -> String:
	var here := String(session(run, id).get("step", ""))
	for w in config(id).get("when", []):
		if not (w is Dictionary) or failed_reason(run, (w as Dictionary).get("requires", {})) != "":
			continue
		if bool((w as Dictionary).get("end", false)):
			return ""
		var to := String((w as Dictionary).get("next", ""))
		if to != "" and to != here:
			return to
	var nxt := String(choice.get("next", ""))
	if nxt != "" and step_cfg(id, nxt).is_empty():
		push_warning("Events: %s names a step '%s' it does not hold — the event ends" % [id, nxt])
		return ""
	return nxt


# JSON arrays hold floats; slots are ints — compare loosely.
static func _slot_listed(slots: Array, slot: int) -> bool:
	return slots.has(slot) or slots.has(float(slot))


# ══ BATCH LC — THE CHOICE AS THE DECAY MAKES IT (the designer's: past each mark an event's gold costs and the damage it
# deals grow by a quarter; its good outcomes stay the same) ══════════════════════════════════════════════════════════════
# One door: the event screen draws, greys and applies a choice through it, and the sim's bot reads through it, so the
# player and the bot meet one price. A HARM is a `gold` or `gold_pct` loss or a `damage_pct`; each is multiplied by
# `Run.decay_event_mult()`, a `min_gold` grows with its cost, and the figure the label states is rewritten to the grown
# one. A gain never grows, nor a `max_hp_pct` or an item taken (neither is a gold cost or damage dealt), nor the `decay`
# verb. Called on a choice as authored, never on one it already grew. Below the first mark it returns the choice itself.
# (BATCH LD: nor the `treat_wound` verb, which is no gold cost and deals no damage.)
static func choice_now(run: Node, choice: Dictionary) -> Dictionary:
	var mult: float = run.decay_event_mult()
	if mult <= 1.0:
		return choice
	var out: Dictionary = choice.duplicate(true)
	var label := String(out.get("label", ""))
	for fx in out.get("effects", []):
		var amount := float(fx.get("amount", 0.0))
		match String(fx.get("effect", "")):
			"gold":
				if amount < 0.0:
					var was := int(round(-amount))
					var now := int(round(was * mult))
					fx["amount"] = -now
					label = label.replace("-%d gold" % was, "-%d gold" % now).replace(" %d gold" % was, " %d gold" % now)
			"gold_pct":
				if amount < 0.0:
					fx["amount"] = amount * mult
			"damage_pct":
				var was_pct := int(round(amount * 100.0))
				fx["amount"] = amount * mult
				label = label.replace("-%d%% health" % was_pct, "-%d%% health" % int(round(amount * mult * 100.0)))
	var req: Dictionary = out.get("requires", {})
	if req.has("min_gold"):
		req["min_gold"] = int(round(float(req["min_gold"]) * mult))
	out["label"] = label
	return out


# ---------- the dispatch table ----------

# Applies one effect to the run; returns the human summary line the
# event screen prints ("" = silent no-op).
static func apply(run: Node, fx: Dictionary) -> String:
	# THE FORGE-BELL — an effect with its own requirement is skipped, silently, while the requirement fails.
	if fx.has("requires") and failed_reason(run, fx["requires"]) != "":
		return ""
	var amount := float(fx.get("amount", 0.0))
	match String(fx.get("effect", "")):
		"gold":
			# RIDGE WATCH — `purse`: the purse that fight pays, through the battle's own door (relics read as there).
			if fx.has("purse"):
				return "%+d gold" % int(run.award_gold(String(fx["purse"])))
			run.set("gold", maxi(int(run.get("gold")) + int(amount), 0))
			return "%+d gold" % int(amount)
		"gold_pct":
			var delta := int(round(int(run.get("gold")) * amount))
			run.set("gold", maxi(int(run.get("gold")) + delta, 0))
			return "%+d gold" % delta
		"heal_pct":
			var healed := PackedStringArray()
			for m in _targets(run, fx):
				var gain := int(round(int(m["max_hp"]) * amount))
				m["hp"] = mini(int(m["hp"]) + gain, int(m["max_hp"]))
				healed.append(_who(m))
			return "%s heal%s %d%%" % [", ".join(healed),
				"s" if healed.size() == 1 else "", int(round(amount * 100))]
		"damage_pct":
			var hurt := PackedStringArray()
			for m in _targets(run, fx):
				m["hp"] = maxi(int(m["hp"])
					- int(round(int(m["max_hp"]) * amount)), 1)
				hurt.append(_who(m))
			return "%s lose%s %d%% health" % [", ".join(hurt),
				"s" if hurt.size() == 1 else "", int(round(amount * 100))]
		"mana_pct":
			# THE ICE-LOCKED CARAVAN — `of: "current"`: a share of the Mana each hero holds now, and never the Warrior's
			# Rage (it opens every fight at zero and is not carried between them).
			if String(fx.get("of", "")) == "current":
				for m in _targets(run, fx):
					if int((run.HERO_BASE.get(String(m.get("key", "")), {}) as Dictionary).get("mana", 0)) > 0:
						m["mana"] = clampi(int(m["mana"]) + int(round(int(m["mana"]) * amount)), 0, int(m["max_mana"]))
				return "%+d%% of the Mana each hero held" % int(round(amount * 100))
			for m in _targets(run, fx):
				m["mana"] = clampi(int(m["mana"])
					+ int(round(int(m["max_mana"]) * amount)), 0, int(m["max_mana"]))
			return "%+d%% Mana" % int(round(amount * 100))
		"max_hp_pct":
			for m in _targets(run, fx):
				m["max_hp"] = maxi(int(round(int(m["max_hp"]) * (1.0 + amount))), 10)
				m["hp"] = clampi(int(m["hp"]), 1, int(m["max_hp"]))
			return "%+d%% max health" % int(round(amount * 100))
		"attack_pct":
			var blessed := PackedStringArray()
			# THE FORGE-BELL — `until: "zone"`: the shift lasts until this zone ends, then reads as nothing (`zone_attack_pct`).
			var zone_only := String(fx.get("until", "")) == "zone"
			for m in _targets(run, fx):
				if zone_only:
					m["event_attack_zone"] = {"zone": int(run.get("zone_idx")), "pct": zone_attack_pct(run, m) + amount}
				else:
					m["event_attack_pct"] = float(m.get("event_attack_pct", 0.0)) + amount
				blessed.append(_who(m))
			return "%s: %+d%% Attack %s" % [", ".join(blessed),
				int(round(amount * 100)), "until the end of the zone" if zone_only else "for the run"]
		"item":
			# BATCH CT §7 — BOTH ITEM VERBS GO THROUGH `Run` NOW. They wrote
			# `items[id]` directly before this batch, which meant an event grant
			# ignored the per-type stack cap entirely — Batch AN's six was already
			# reachable past by "The Cache" and its kin, silently. With a SLOT cap
			# on top of that, a direct write would also have conjured a whole new
			# slot out of nothing, so the leak is closed rather than widened.
			#
			# A NEGATIVE COUNT IS A TAKE, and it still writes directly: Spoiled
			# Stores removes a potion, no cap applies to a removal, and — the part
			# that matters — it MUST NOT free the slot. A stack falling to zero
			# keeps its slot (§1); only a discard or a sale releases one.
			var items: Dictionary = run.get("items")
			var id := String(fx.get("id", "health"))
			var count := int(fx.get("count", 1))
			if count < 0:
				if not items.has(id):
					return ""
				var was := int(items.get(id, 0))
				items[id] = maxi(was + count, 0)
				return "%+d %s" % [items[id] - was, run.ITEM_INFO[id][0]]
			if run.offer_item(id):
				return "%s — no room in the pouch; choose on the map" % run.ITEM_INFO[id][0]
			var landed: int = run.add_item(id, count)
			if landed < 1:
				return "%s — the heroes can carry no more" % run.ITEM_INFO[id][0]
			return "%+d %s" % [landed, run.ITEM_INFO[id][0]]
		"random_item":
			var got := PackedStringArray()
			# RIDGE WATCH — `relic_extra`: the relics' extra rolls on that hook (the Gravelight Lantern's at an elite's spoils).
			var rolls := int(fx.get("count", 1))
			if fx.has("relic_extra"):
				rolls += int(run.relic_add(String(fx["relic_extra"])))
			for i in rolls:
				var id: String = run.random_loot()
				if run.offer_item(id):
					got.append("%s (no room — choose on the map)" % run.ITEM_INFO[id][0])
					continue
				if run.add_item(id) < 1:
					got.append("%s (already at the cap)" % run.ITEM_INFO[id][0])
					continue
				got.append(run.ITEM_INFO[id][0])
			return "found: %s" % ", ".join(got)
		"revive_pct":
			var raised := PackedStringArray()
			for m in run.get("party"):
				if int(m["hp"]) <= 0:
					m["hp"] = maxi(int(round(int(m["max_hp"]) * amount)), 1)
					raised.append(_who(m))
			if raised.is_empty():
				return ""
			return "%s return%s at %d%% health" % [", ".join(raised),
				"s" if raised.size() == 1 else "", int(round(amount * 100))]
		"rune_grant":
			# Onto a hero with a free slot first — a rune that arrives worn is
			# a rune that does something. Everyone full: it goes in the pouch,
			# where the map screen's slot buttons can still reach it.
			#
			# ══ BATCH FM §2 — THE POOL IS FILTERED TO HEROES WHO CAN BE PAID,
			#    AND AN EVENT THAT PAYS NOTHING SAYS SO ═══════════════════════
			#
			# **THE SLOT PREFERENCE WAS THE ONLY AXIS AND IT IS NOT THE ONE
			# THAT CAN NOW COME BACK EMPTY.** A free slot says where a rune can
			# be WORN; FM §1 makes "is there a rune left for this hero at all" a
			# separate question a real run answers no to. Picking at random and
			# then discovering the taker is spent threw the grant away — and
			# with `amount > 1` the `break` threw away every LATER grant too,
			# including ones another hero could have taken. The eligibility
			# filter runs FIRST and the slot preference runs inside it, so the
			# two orderings compose rather than fight.
			#
			# **`break` STAYS AS THE RUNES-OFF GUARD** and is exact again: with
			# the pool filtered, `grant_rune` can only return `{}` when the rune
			# layer is switched off entirely.
			var granted := PackedStringArray()
			var any_payable := false
			for i in int(fx.get("amount", 1)):
				var payable: Array = []
				# BATCH HK §2 — against what the PARTY holds (the bag included),
				# the same list the grant's own roll excludes.
				var held_names: Array = run.party_rune_names()
				for m in run.get("party"):
					if not Runes.pool_empty_for(m, held_names, run.party_builds()):
						payable.append(m)
				if payable.is_empty():
					break
				any_payable = true
				var open_slot: Array = []
				for m in payable:
					var worn := 0
					for r in m.get("runes", []):
						if r.get("equipped", false):
							worn += 1
					if worn < run.rune_slots():
						open_slot.append(m)
				var pool: Array = open_slot if not open_slot.is_empty() \
					else payable
				if pool.is_empty():
					break
				var taker: Dictionary = pool.pick_random()
				var rune: Dictionary = run.grant_rune(taker)
				if rune.is_empty():
					break  # runes off — say nothing rather than lie
				# BATCH IA §2 — A CORE RUNE IS NOT ASKED FOR, AS AT THE CACHE (HL §1). The
				# grant prefers an ordinary rune, and once his ordinary pool is spent its
				# fallback draws from the whole roll, core runes included; asked, that
				# rune slotted itself into a free core slot and its card joined the kit —
				# one choice handing over two things, the shape a third slot widens. It is
				# held unworn, and this line says so.
				rune["equipped"] = not open_slot.is_empty() \
					and String(rune.get("engine", "")) == ""
				# BATCH GK — through the one door, so an engine rune takes an engine slot.
				# BATCH HK §2 — what is not worn is held, and a full holding keeps it waiting
				# for the map (a row with no room, LK §2); the line says which. HR §1 — held on
				# the taker, unworn (a crest rune in the bag), and waiting when his holding is full.
				var landed: String = run.hold_rune(taker, rune)
				var where := ""
				if landed == "held":
					where = " — held, not worn"
				elif landed == "bag":
					where = " — into the bag"
				elif landed == "pending":
					where = " — the bag is full: choose on the map" if Runes.is_party_rune(rune) \
						else " — every place he holds is taken: choose on the map"
				# BATCH HO §1 — a crest rune is rolled against a hero and worn by all
				# four, so the line names the crest and not the hero it was rolled for.
				var for_whom: String = String(run.rune_for_label(rune)) \
					if Runes.is_party_rune(rune) else _who(taker)
				granted.append("%s (%s)%s" % [String(rune["name"]), for_whom, where])
			if granted.is_empty():
				# **AN EVENT IS A TRADE AND THE PLAYER HAS USUALLY PAID ALREADY**
				# (§4's own worked example is "health for a rune"), so a blank
				# line here is the same failure the bargain's was. Runes-off
				# keeps the silence: there is no rune layer to explain.
				if run.runes_mode() == "off" or any_payable:
					return ""
				return "RUNE: nothing answers — no rune is left that any hero can take."
			return "RUNE: %s" % ", ".join(granted)
		"ability_draft":
			# BATCH BO §3 — SOME EVENTS OFFER A DRAFT AS A TRADE, the fourth
			# pick source. It grants the OFFER, not a named ability: three
			# cards drawn now and resolved on the hero's card by the same
			# overlay every other owed pick uses.
			#
			# The selector picks who, so an event can hand it to the party's
			# weakest, to a class, or at random — but a hero with nothing left
			# in its pool is SKIPPED rather than paid a dead pick, which is the
			# rune verb's own "say nothing rather than lie" rule. A Warrior's
			# draft pool is empty until its tranche lands, so this branch is
			# reachable today and not a theoretical guard.
			#
			# **feat/party-picks — ONE PARTY PICK** (`draft-and-builds.md` §1): four cards from across the party's classes,
			# one taken, on the map. The selector still asks that someone stands to receive it; `source` (Ridge Watch's raid:
			# the elite's) names the pick's door.
			if _targets(run, fx).is_empty() or not run.award_party_draft(String(fx.get("source", "event"))):
				return ""
			return "THE DRAFT: the heroes may choose a new ability, on the map"
		"relic_grant":
			# Optional {"tier": "common"|"rare"} narrows the pool (Batch 39
			# tiering exists exactly so events can promise rarity).
			var active: Array = run.get("active_relics")
			# feat/event-ossuary — a relic named by id (a unique one) joins whatever the slots hold.
			var named := String(fx.get("id", ""))
			if named != "":
				if not Relics.POOL.has(named):
					push_warning("Events: relic_grant names no relic '%s'" % named)
					return ""
				if active.has(named):
					return ""
				active.append(named)
				if Relics.is_held(named):
					return "RELIC: %s — handed to one hero on the map" % String(Relics.POOL[named].get("name", named))
				return "RELIC: %s" % String(Relics.POOL[named].get("name", named))
			if active.size() >= 3:
				run.set("gold", int(run.get("gold")) + 40)
				return "relic slots full — +40 gold instead"
			var want_tier := String(fx.get("tier", ""))
			# BATCH IK §6: a suspended relic is never granted (`Relics.is_suspended`).
			var pool: Array = Relics.POOL.keys().filter(func(id): return not active.has(id) \
				and not Relics.is_suspended(String(id)) and not Relics.is_unique(String(id)) \
				and (want_tier == "" or String(Relics.POOL[id].get("tier", "common")) == want_tier))
			if pool.is_empty():
				run.set("gold", int(run.get("gold")) + 40)
				return "nothing left to unearth — +40 gold instead"
			var relic_id: String = pool.pick_random()
			active.append(relic_id)
			# BATCH KD — a held relic belongs to one hero: it is owed, and the map's hand-out gives it to one on arrival.
			if Relics.is_held(relic_id):
				return "RELIC: %s — handed to one hero on the map" % String(Relics.POOL[relic_id].get("name", relic_id))
			return "RELIC: %s" % String(Relics.POOL[relic_id].get("name", relic_id))
		"treat_wound":
			# BATCH LD — one wound treated, through the one remover (`Run.treat_one`), on the hero the one rule picks.
			# feat/event-ossuary — through the one check first (`Run.treat_barred`), unless the choice ignores it.
			var barred := String(run.treat_barred())
			if barred != "" and not bool(fx.get("ignores_bar", false)):
				return "No wound is treated: %s" % barred
			if bool(fx.get("all", false)):
				var closed := 0
				for m in _targets(run, fx):
					while String(run.treat_one(m)) != "":
						closed += 1
				if closed == 0:
					return ""
				return "%d Lasting Wound%s treated" % [closed, "" if closed == 1 else "s"]
			var patient: Dictionary = run.wound_to_treat(_targets(run, fx))
			if patient.is_empty():
				return ""
			var healed: String = run.treat_one(patient)
			return "%s: the %s is treated" % [_who(patient), String(run.WOUND_INFO[healed][0])]
		"decay":
			# BATCH LC — the Decay moved by the choice's own figure, through the one writer (`Run.add_decay`).
			var moved: int = run.add_decay(int(amount))
			return "%+d Decay (%d of %d)" % [moved, int(run.get("decay")), int(run.DECAY_MAX)]
		# THE EVENT ENGINE — the event's counters, the run's flags and a returning event. A flag is hidden state and says
		# nothing; a schedule says nothing either, and the choice's own outcome is what tells the player.
		"counter":
			var cname := String(fx.get("name", ""))
			return _set_counter(run, cname, counter_value(run, cname) + int(amount))
		"counter_set":
			return _set_counter(run, String(fx.get("name", "")), int(fx.get("value", 0)))
		"flag":
			(run.get("run_flags") as Dictionary)[String(fx.get("name", ""))] = true
			return ""
		"unflag":
			(run.get("run_flags") as Dictionary).erase(String(fx.get("name", "")))
			return ""
		"schedule":
			run.schedule_event(fx)
			return ""
		"fight":
			run.begin_event_fight(fx)
			return ""
		# feat/fight-modifiers — a modifier laid on the fights ahead, named for the event that laid it; and taken off.
		"fight_mod":
			var fm := fx.duplicate()
			if not fm.has("source"):
				fm["source"] = String(config(String(run.get("pending_event"))).get("title", run.get("pending_event")))
			return FightMods.add(run, fm)
		# THE OATH-STONE — the party swears; the oath's tier I is laid with it.
		"oath":
			return Oaths.swear(run, String(fx.get("oath", "")), String(fx.get("from", run.get("pending_event"))))
		"fight_mod_remove":
			var gone := FightMods.remove(run, fx)
			return "" if gone == 0 else "%d fight modifier%s lifted" % [gone, "" if gone == 1 else "s"]
		# THE MINI-GAMES — the game opens on the screen after the choice; the choice's outcome is what tells the player.
		"press_sequence":
			MiniGames.press_open(run, fx)
			return ""
		"duel":
			MiniGames.duel_open(run, fx)
			return ""
		"wound":
			# feat/event-ossuary — a Lasting Wound of a random kind, through the one writer.
			var cut := PackedStringArray()
			for m in _targets(run, fx):
				var wk := String(run.WOUND_KINDS.pick_random())
				if bool(run.add_wound(m, wk)):
					cut.append("%s takes a %s" % [_who(m), String(run.WOUND_INFO[wk][0])])
				else:
					cut.append("%s carries %d wounds already and takes no more" % [_who(m), int(run.WOUND_LIMIT)])
			return "; ".join(cut)
		"relic_take":
			# THE STRANGER'S THREAD — the most valuable relic the run holds goes: a rare before a common, and among one tier
			# the first the run took. Its holder (a held relic's) is cleared with it.
			var held: Array = run.get("active_relics")
			var taken := ""
			for tier in ["rare", "common"]:
				for rid in held:
					if taken == "" and String((Relics.POOL.get(String(rid), {}) as Dictionary).get("tier", "common")) == tier:
						taken = String(rid)
			if taken == "" and not held.is_empty():
				taken = String(held[0])
			if taken == "":
				return ""
			held.erase(taken)
			(run.get("relic_holders") as Dictionary).erase(taken)
			return "RELIC LOST: %s" % String((Relics.POOL.get(taken, {}) as Dictionary).get("name", taken))
		"rune_pick":
			# THE ASH MARKET — a pick of three runes for one hero, the elite cache's: the taker is a hero something is left
			# for (the crest's runes excluded, as the cache's triple excludes them), the triple is rolled now, and it opens
			# on the map as every owed pick does.
			# feat/event-ossuary — `classes: "absent"`: three drawn from the runes of the classes no hero belongs to.
			if String(fx.get("classes", "")) == "absent":
				var ids: Array = (run.absent_class_rune_ids() as Array).duplicate()
				if ids.is_empty():
					return "RUNE: nothing to hand over — every class is among the heroes."
				ids.shuffle()
				var outside: Array = []
				for rid in ids.slice(0, 3):
					outside.append(run._apply_rune_power(Runes.build(String(rid))))
				var bearer: Dictionary = (run.get("party") as Array).pick_random()
				run.queue_rune_pick(bearer, outside)
				return "RUNE: the %s may choose one of %d, on the map." % [run.nameplate(bearer), outside.size()]
			# feat/party-picks — the cache is the party's now: four runes from across its classes, one taken.
			if not run.award_party_runes("market"):
				if run.runes_mode() == "off":
					return ""
				return "RUNE: nothing left to hand over — no rune is left that any hero can take."
			return "RUNE: the heroes may choose one of %d, on the map." % ((run.party_picks as Array).back() as Dictionary)["offer"].size()
		"elite_hunts":
			# RIDGE WATCH — the raided elite comes for the heroes at their next step (`RidgeWatch.mark_hunt`).
			RidgeWatch.mark_hunt(run)
			return ""
		"debt":
			# THE DEBT-TAKER — a loan: the debt opened and the loan's own effects applied (`Debts.take`).
			return "\n".join(PackedStringArray(Debts.take(run, fx)))
		# THE FORGE-BELL — the hero a choice drawn for each hero picked (put first by `page_choices`), and a plain line.
		"pick_hero":
			(run.get("event_state") as Dictionary)["hero"] = int(fx.get("index", -1))
			return ""
		"say":
			return String(fx.get("text", ""))
	push_warning("Events: unknown effect verb '%s'" % fx.get("effect", ""))
	return ""


# Living members matching the selector (revive_pct handles its own dead).
static func _targets(run: Node, fx: Dictionary) -> Array:
	var living: Array = []
	for m in run.get("party"):
		if int(m["hp"]) > 0:
			living.append(m)
	if living.is_empty():
		return []
	var sel := String(fx.get("target", "party"))
	if sel == "party":
		return living
	if sel == "fell":
		return living.filter(func(m): return m.get(BattleUnit.FELL_LAST_FIGHT, false))
	if sel == "random":
		return [living.pick_random()]
	if sel == "last":
		return [living.back()]
	if sel == "lowest_hp":
		var low: Dictionary = living[0]
		for m in living:
			if float(m["hp"]) / float(m["max_hp"]) \
					< float(low["hp"]) / float(low["max_hp"]):
				low = m
		return [low]
	if sel.begins_with("class:"):
		var key := sel.get_slice(":", 1)
		return living.filter(func(m): return String(m["key"]) == key)
	if sel == "picked":
		var picked := picked_hero(run)
		return [] if picked.is_empty() or int(picked["hp"]) <= 0 else [picked]
	push_warning("Events: unknown target selector '%s'" % sel)
	return living


static func _who(member: Dictionary) -> String:
	return Classes.member_title(member)


# ══ THE FORGE-BELL (feat/event-forge-bell) ═══════════════════════════════════════════════════════════════════════════

# The hero the event picked (`pick_hero`), or {} when none is.
static func picked_hero(run: Node) -> Dictionary:
	var st: Variant = run.get("event_state")
	if not (st is Dictionary) or not (st as Dictionary).has("hero"):
		return {}
	var party: Array = run.get("party")
	var i := int((st as Dictionary)["hero"])
	return party[i] if i >= 0 and i < party.size() else {}


# A page's authored choices as the heroes see them: a choice marked `each_hero` drawn once for each living hero, by line-up
# order, `{hero}` in its label and outcome that hero's name, its effects opened by the pick; any other choice as authored.
# `page_choices` (Ridge Watch's door, the one the screen, its Escape and the sim's bot read a page through) calls it.
static func _each_hero_choices(run: Node, raw: Array) -> Array:
	var out: Array = []
	for c in raw:
		if not (c is Dictionary) or not bool((c as Dictionary).get("each_hero", false)):
			out.append(c)
			continue
		var party: Array = run.get("party")
		for i in party.size():
			if int(party[i]["hp"]) <= 0:
				continue
			var one: Dictionary = (c as Dictionary).duplicate(true)
			one.erase("each_hero")
			var who := String(run.nameplate(party[i]))
			for field in ["label", "outcome"]:
				if one.has(field):
					one[field] = String(one[field]).replace("{hero}", who)
			var fx: Array = [{"effect": "pick_hero", "index": i}]
			fx.append_array(one.get("effects", []))
			one["effects"] = fx
			# A variant of the effects (`effects_if`) opens with the pick too.
			for v in one.get("effects_if", []):
				var vfx: Array = [{"effect": "pick_hero", "index": i}]
				vfx.append_array((v as Dictionary).get("value", []))
				v["value"] = vfx
			out.append(one)
	return out


# The zone-long Attack shift on a hero (`attack_pct {until: "zone"}`): its share while the run stands in the zone that laid
# it, nothing after. The battle's spawn reads it beside `event_attack_pct`.
static func zone_attack_pct(run: Node, member: Dictionary) -> float:
	var z: Variant = member.get("event_attack_zone", {})
	if not (z is Dictionary) or int((z as Dictionary).get("zone", -1)) != int(run.get("zone_idx")):
		return 0.0
	return float((z as Dictionary).get("pct", 0.0))
