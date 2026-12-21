# ══ feat/fight-modifiers — WHAT AN EVENT LAYS ON THE FIGHTS AHEAD ═════════════════════════════════════════════════════
#
# An event's `fight_mod` verb lays a modifier on the run (`Run.fight_mods`); the battle reads the ones that bind the fight
# it opens (`for_fight`), and a won or lost fight spends the ones that were for it alone (`spend`). Every figure comes from
# the event's data: this file decides no magnitude (the debug screen's samples are test figures, `DEBUG_SAMPLES`).
#
# A MODIFIER is {uid, mod, scope, amount, turns, count, target, place, types, zone, slot, node, source, tag}:
#   mod     one of KINDS below
#   scope   "run"  — every fight until an event removes it (`fight_mod_remove`) — the default for heal_after_win
#           "next" — the next fight, of the `types` it names (every fight kind when it names none) — the default
#           "node" — the fight on one map node: the nearest upcoming node of `node_type` (an elite by default) within
#                    `within` columns; with none ahead it is the next fight of that type instead. Passed by, it is gone.
#   amount  a fraction for a percentage (0.25 is 25%), a number of points for Resolve
#   turns   the turns a spend lock lasts; count — escorts removed, killing blows absorbed (default 1)
#           remove_escort's target may name the kind that stays away ("enemy:kind:<id>"); none: the last-listed escorts
#   target  heroes: "party" | "random" | "lowest_hp" | "class:<warrior|mage|cleric|hunter>";
#           enemies: "enemy:all" | "enemy:chief" | "enemy:first" | "enemy:random" | "enemy:kind:<id>"
#   place   "front" | "back" (turn_order)
#   tag     a name `fight_mod_remove {tag}` removes by; source — the event that laid it
#
# THE TRACKING (`Run.run_track`, `TRACK_KEYS`) is read by the `track_min` / `track_max` conditions ({key: n}).
#
# THE STRANGER'S THREAD added, every field optional:
#   name      the word the screens and the battle log say for this modifier instead of its kind's (the stranger's
#             "Burdened")
#   against   hero_damage only: "elite" — the bonus pays on blows at an enemy of the elite role, and on no other blow
#             (`_fm_against_mult`, battle.gd); without it the bonus is laid at the spawn on every blow, as before
#   fraction  resolve_start only: the Resolve the heroes start with as a share of its cap (0.25 is a quarter full),
#             rounded as malice_start rounds its share; without it `amount` is points
#   fight_gold (a kind): `amount` more gold from the fight it binds, beside the relics' gold_find_mult (`gold_bonus`)
class_name FightMods

# The kinds, each with its default target (when it takes one) and the words the screens say.
const KINDS := {
	"malice_start": {"name": "Malice primed", "target": ""},
	"resolve_start": {"name": "Resolve primed", "target": ""},
	"turn_order": {"name": "Turn order", "target": "random"},
	"cancel_intent": {"name": "First move cancelled", "target": "enemy:chief"},
	"remove_escort": {"name": "Escort removed", "target": ""},
	"hidden_hero": {"name": "Hidden", "target": "random"},
	"spend_lock": {"name": "Malice held", "target": "enemy:all"},
	"hero_damage": {"name": "Damage", "target": "party"},
	"hero_max_hp": {"name": "Maximum health", "target": "party"},
	"heal_after_win": {"name": "Heal after a win", "target": "party"},
	"free_strike": {"name": "Free strike", "target": "random"},
	"death_ward": {"name": "Killing blow absorbed", "target": ""},
	"fight_gold": {"name": "Gold from fights", "target": ""},
	# feat/event-ridge-watch — the Raid took the war chest: the fight pays none of its own spoils (its gold and what its
	# kind drops); a bargain taken at its node still pays its own reward.
	"no_reward": {"name": "No spoils", "target": ""},
}
const SCOPES := ["run", "next", "node"]
const FIGHT_TYPES := ["fight", "elite", "miniboss", "boss", "endboss"]
const TYPE_WORDS := {"fight": "fight", "elite": "elite fight", "miniboss": "mini-boss fight", "boss": "boss fight",
	"endboss": "final boss fight"}
# How far ahead a node modifier looks for its node when the event names no `within`.
const NODE_WITHIN := 4

# The counts an event can read, and what moves each (one writer: `Run.track_add`).
const TRACK_KEYS := ["fights", "fight_turns_last", "fight_turns_total", "fight_turns_longest", "hero_fell_last_fight",
	"fights_a_hero_fell", "heroes_fallen", "consumables_used", "intents_cancelled", "sloppy_presses",
	"enemies_bled_out", "peddler_purchases", "wounds_treated"]
const TRACK_WORDS := {
	"fights": "fights fought",
	"fight_turns_last": "turns the last fight ran",
	"fight_turns_total": "turns fought this run",
	"fight_turns_longest": "turns the longest fight ran",
	"hero_fell_last_fight": "a hero fell in the last fight (1) or not (0)",
	"fights_a_hero_fell": "fights a hero fell in",
	"heroes_fallen": "hero falls",
	"consumables_used": "consumables used",
	"intents_cancelled": "enemy moves cancelled",
	"sloppy_presses": "Sloppy presses",
	"enemies_bled_out": "enemy bleedouts",
	"peddler_purchases": "Peddler purchases",
	"wounds_treated": "wounds treated",
}

# TEST FIGURES for the debug screen's arm buttons — never read by an event or a fight that the screen did not arm.
const DEBUG_SAMPLES := [
	{"mod": "malice_start", "amount": 0.5},
	{"mod": "resolve_start", "amount": 75},
	{"mod": "turn_order", "target": "random", "place": "front"},
	{"mod": "turn_order", "target": "enemy:chief", "place": "back"},
	{"mod": "cancel_intent", "target": "enemy:chief"},
	{"mod": "remove_escort", "count": 1},
	{"mod": "hidden_hero", "target": "random"},
	{"mod": "spend_lock", "target": "enemy:all", "turns": 2},
	{"mod": "hero_damage", "amount": 0.2},
	{"mod": "hero_max_hp", "amount": 0.2},
	{"mod": "heal_after_win", "amount": 0.1, "scope": "run"},
	{"mod": "free_strike", "target": "random"},
	{"mod": "death_ward", "count": 1},
	{"mod": "fight_gold", "amount": 0.2},
	{"mod": "no_reward"},
]


# ── LAYING AND REMOVING ──────────────────────────────────────────────────────────────────────────────────────────────

# The verb `fight_mod`: lays one modifier and returns the line the event screen prints ("" when nothing was laid).
static func add(run: Node, fx: Dictionary) -> String:
	var m := make(run, fx)
	if m.is_empty():
		return ""
	(run.get("fight_mods") as Array).append(m)
	if String(m.get("name", "")) != "":
		return "%s — %s: %s" % [String(m["name"]), scope_words(m), describe(m)]
	return "%s: %s" % [scope_words(m), describe(m)]


# The modifier a verb's fields describe, numbered and placed; {} for a kind this build does not hold.
static func make(run: Node, fx: Dictionary) -> Dictionary:
	var kind := String(fx.get("mod", ""))
	if not KINDS.has(kind):
		push_warning("FightMods: no modifier kind '%s' — nothing laid" % kind)
		return {}
	var scope := String(fx.get("scope", "run" if kind == "heal_after_win" else "next"))
	if not SCOPES.has(scope):
		scope = "next"
	run.set("fight_mod_seq", int(run.get("fight_mod_seq")) + 1)
	var fm := {"uid": int(run.get("fight_mod_seq")), "mod": kind, "scope": scope,
		"target": String(fx.get("target", KINDS[kind]["target"])), "source": String(fx.get("source", ""))}
	for key in ["amount", "turns", "count"]:
		if fx.has(key):
			fm[key] = float(fx[key]) if key == "amount" else int(fx[key])
	if fx.has("name"):
		fm["name"] = String(fx["name"])
	if kind == "hero_damage" and String(fx.get("against", "")) == "elite":
		fm["against"] = "elite"
	if kind == "resolve_start" and fx.has("fraction"):
		fm["fraction"] = float(fx["fraction"])
	if kind == "turn_order":
		fm["place"] = "back" if String(fx.get("place", "front")) == "back" else "front"
	if fx.has("tag"):
		fm["tag"] = String(fx["tag"])
	var types: Array = []
	for t in fx.get("types", []):
		if FIGHT_TYPES.has(String(t)):
			types.append(String(t))
	if scope == "node":
		var want := String(fx.get("node_type", "elite"))
		var picked := {}
		for opt in run.upcoming_nodes(int(fx.get("within", NODE_WITHIN))):
			var ty := String((opt as Dictionary).get("type", ""))
			if FIGHT_TYPES.has(ty) and (want == "" or ty == want):
				picked = opt
				break
		if picked.is_empty():
			fm["scope"] = "next"
			types = [want] if FIGHT_TYPES.has(want) else []
		else:
			fm["zone"] = int(run.get("zone_idx"))
			fm["slot"] = int(picked["slot"])
			fm["node"] = int(picked["node"])
			fm["node_type"] = String(picked["type"])
	fm["types"] = types
	return fm


# The verb `fight_mod_remove`: removes every modifier of the `mod` kind, or carrying the `tag`, or the one `uid`; the count.
static func remove(run: Node, fx: Dictionary) -> int:
	var all: Array = run.get("fight_mods")
	var keep: Array = []
	for m in all:
		var hit := (fx.has("uid") and int(m.get("uid", -1)) == int(fx["uid"])) \
			or (fx.has("tag") and String(m.get("tag", "")) == String(fx["tag"])) \
			or (fx.has("mod") and String(m.get("mod", "")) == String(fx["mod"]))
		if not hit:
			keep.append(m)
	run.set("fight_mods", keep)
	return all.size() - keep.size()


# After a step: a modifier laid on a node the party is past (another node of its column, a later column, a later zone)
# goes, since that fight can no longer be fought.
static func drop_passed(run: Node) -> void:
	var z := int(run.get("zone_idx"))
	var s := int(run.get("slot_idx"))
	var n := int(run.get("node_idx"))
	run.set("fight_mods", (run.get("fight_mods") as Array).filter(func(m):
		if String(m.get("scope", "")) != "node":
			return true
		var mz := int(m.get("zone", -1))
		var ms := int(m.get("slot", -1))
		return mz > z or (mz == z and (ms > s or (ms == s and int(m.get("node", -1)) == n)))))


# ── THE FIGHT ─────────────────────────────────────────────────────────────────────────────────────────────────────────

# The modifiers that bind the fight the run stands in now: every run modifier, every next-fight modifier its types allow,
# and the one laid on this node. Read at the battle's spawn; a fight resumed after a quit reads the same list again.
static func for_fight(run: Node) -> Array:
	var enc: Dictionary = run.get("encounter")
	var ty := String(enc.get("type", ""))
	if not FIGHT_TYPES.has(ty):
		return []
	var out: Array = []
	for m in run.get("fight_mods"):
		var types: Array = m.get("types", [])
		match String(m.get("scope", "")):
			"run", "next":
				if types.is_empty() or types.has(ty):
					out.append(m)
			"node":
				if int(m.get("zone", -1)) == int(run.get("zone_idx")) and int(m.get("slot", -1)) == int(run.get("slot_idx")) \
						and int(m.get("node", -1)) == int(run.get("node_idx")):
					out.append(m)
	return out


# A fight's end: the next-fight and node modifiers it was fought under are spent; a run modifier stays.
static func spend(run: Node, used: Array) -> void:
	var gone := {}
	for m in used:
		if String(m.get("scope", "")) != "run":
			gone[int(m.get("uid", -1))] = true
	if gone.is_empty():
		return
	run.set("fight_mods", (run.get("fight_mods") as Array).filter(func(m): return not gone.has(int(m.get("uid", -1)))))


# fight_gold: the share more gold the fight the run stands in pays, summed over the modifiers that bind it.
static func gold_bonus(run: Node) -> float:
	var total := 0.0
	for m in for_fight(run):
		if String(m.get("mod", "")) == "fight_gold":
			total += float(m.get("amount", 0.0))
	return total


# The word a modifier goes by: its own `name`, else its kind's.
static func title(m: Dictionary) -> String:
	if String(m.get("name", "")) != "":
		return String(m["name"])
	return String((KINDS.get(String(m.get("mod", "")), {}) as Dictionary).get("name", m.get("mod", "")))


# The modifiers laid on one map node, for its hover.
static func on_node(run: Node, slot: int, node: int) -> Array:
	return (run.get("fight_mods") as Array).filter(func(m): return String(m.get("scope", "")) == "node" \
		and int(m.get("zone", -1)) == int(run.get("zone_idx")) and int(m.get("slot", -1)) == slot \
		and int(m.get("node", -1)) == node)


# After a won fight: every heal_after_win the fight was fought under heals its heroes (standing members, which after a won
# fight is all of them) by its share of maximum health. The victory card's line, or "".
static func heal_after_win(run: Node, used: Array) -> String:
	var parts := PackedStringArray()
	for m in used:
		if String(m.get("mod", "")) != "heal_after_win":
			continue
		var share := float(m.get("amount", 0.0))
		if share <= 0.0:
			continue
		var who := PackedStringArray()
		for mem in heroes_of(run, String(m.get("target", "party"))):
			mem["hp"] = mini(int(mem["hp"]) + int(round(int(mem["max_hp"]) * share)), int(mem["max_hp"]))
			who.append(Events._who(mem))
		if not who.is_empty():
			parts.append("%s heal%s %d%%" % [", ".join(who), "s" if who.size() == 1 else "", int(round(share * 100))])
	return "" if parts.is_empty() else "HEALED: " + "; ".join(parts)


# Party members a hero target names, standing only. "random" and "lowest_hp" name one.
static func heroes_of(run: Node, target: String) -> Array:
	var living: Array = (run.get("party") as Array).filter(func(mem): return int(mem.get("hp", 0)) > 0)
	if living.is_empty():
		return []
	if target.begins_with("class:"):
		return living.filter(func(mem): return String(mem.get("key", "")) == target.trim_prefix("class:"))
	if target == "random":
		return [living.pick_random()]
	if target == "lowest_hp":
		var low: Dictionary = living[0]
		for mem in living:
			if float(mem["hp"]) / maxf(float(mem["max_hp"]), 1.0) < float(low["hp"]) / maxf(float(low["max_hp"]), 1.0):
				low = mem
		return [low]
	return living


# ── WORDS ─────────────────────────────────────────────────────────────────────────────────────────────────────────────

# What a modifier does, in a line.
static func describe(m: Dictionary) -> String:
	var t := String(m.get("target", ""))
	if t == "":
		t = String((KINDS.get(String(m.get("mod", "")), {}) as Dictionary).get("target", ""))
	var pct := int(round(float(m.get("amount", 0.0)) * 100.0))
	match String(m.get("mod", "")):
		"malice_start":
			return "the warband's Malice starts at %d%%" % pct
		"resolve_start":
			if m.has("fraction"):
				return "the heroes' Resolve starts %d%% full" % int(round(float(m["fraction"]) * 100.0))
			return "the heroes' Resolve starts at %d" % int(m.get("amount", 0))
		"turn_order":
			return "%s acts %s" % [target_words(t), "last" if String(m.get("place", "front")) == "back" else "first"]
		"cancel_intent":
			return "%s loses its first move" % target_words(t)
		"remove_escort":
			var n := maxi(int(m.get("count", 1)), 1)
			if t.begins_with("enemy:kind:"):
				var kname := String((Enemies._load().get(t.trim_prefix("enemy:kind:"), {}) as Dictionary).get("unit_name",
					t.trim_prefix("enemy:kind:")))
				return "one %s stays away" % kname if n == 1 else "%d of the %s escort stay away" % [n, kname]
			return "one escort stays away" if n == 1 else "%d escorts stay away" % n
		"hidden_hero":
			return "%s is hidden for the first round: no enemy can aim at that hero" % target_words(t)
		"spend_lock":
			var turns := maxi(int(m.get("turns", 1)), 1)
			if t == "enemy:all":
				return "no enemy spends Malice in its first %d turn%s" % [turns, "" if turns == 1 else "s"]
			return "%s spends no Malice in its first %d turn%s" % [target_words(t), turns, "" if turns == 1 else "s"]
		"hero_damage":
			if String(m.get("against", "")) == "elite":
				return "%s deals %d%% more damage to elites" % [target_words(t), pct]
			return "%s deals %d%% more damage" % [target_words(t), pct]
		"hero_max_hp":
			return "%s: +%d%% maximum health" % [target_words(t), pct]
		"heal_after_win":
			return "after a won fight, %s heals %d%% of maximum health" % [target_words(t), pct]
		"free_strike":
			return "%s strikes once, free, as the fight opens" % target_words(t)
		"death_ward":
			var w := maxi(int(m.get("count", 1)), 1)
			return "once a fight, a killing blow on a hero leaves the hero at 1 health" if w == 1 \
				else "%d times a fight, a killing blow on a hero leaves the hero at 1 health" % w
		"fight_gold":
			return "the heroes take %d%% more gold from the fight" % pct
		"no_reward":
			return "the fight pays no spoils"
	return String(m.get("mod", ""))


static func target_words(t: String) -> String:
	if t.begins_with("class:"):
		return "the " + t.trim_prefix("class:").capitalize()
	if t.begins_with("enemy:kind:"):
		var kind := t.trim_prefix("enemy:kind:")
		return "every %s" % String((Enemies._load().get(kind, {}) as Dictionary).get("name", kind))
	match t:
		"party":
			return "every hero"
		"random":
			return "a hero"
		"lowest_hp":
			return "the most wounded hero"
		"enemy:all":
			return "every enemy"
		"enemy:chief":
			return "the warband's chief"
		"enemy:first":
			return "the first enemy"
		"enemy:random":
			return "an enemy"
	return t


# Which fights a modifier binds, in words.
static func scope_words(m: Dictionary) -> String:
	var types: Array = m.get("types", [])
	var kinds := PackedStringArray()
	for t in types:
		kinds.append(String(TYPE_WORDS.get(String(t), t)))
	match String(m.get("scope", "")):
		"run":
			return "Every %s this run" % ("fight" if kinds.is_empty() else " or ".join(kinds))
		"node":
			return "The %s in column %d" % [String(TYPE_WORDS.get(String(m.get("node_type", "")), "fight")),
				int(m.get("slot", 0)) + 1]
	return "The next %s" % ("fight" if kinds.is_empty() else " or ".join(kinds))


# The whole line a list shows: what it binds, and what it does.
static func line(m: Dictionary) -> String:
	var s := "%s: %s" % [scope_words(m), describe(m)]
	if String(m.get("name", "")) != "":
		s = "%s — %s" % [String(m["name"]), s]
	if String(m.get("source", "")) != "":
		s += "  (from %s)" % String(m.get("source", ""))
	return s
