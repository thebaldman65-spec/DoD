# ══ feat/event-ridge-watch — THE SCOUTED ELITE (design: DoD/design/event-designs.md, Event 3) ═══════════════════════════
#
# Ridge Watch looks down on the elite fight that lies nearest ahead on the party's path and shows it in full: the elite and
# its escort, each body's first intent, and the opening turn order. What the party saw is what it meets: the scout PINS the
# opening on that elite's map node (`node["scout"]`), the first time the event opens, and the fight on that node reads the
# pin (`pin_for_fight`) — the opening turn order is laid out in the pinned order, and each body declares its pinned first
# move when it can make it. Everything the event does to the fight is a fight modifier laid on that node in data
# (`data/events.json`, `fight_mod` with `scope: "node"`); this file holds only what data cannot say.
#
# A PIN is {order: [token], intents: {token: move name}, slot, node}. A token names a body: "h:<party slot>" for a hero,
# "e:<enemy kind>#<n>" for the n-th body of that kind in the warband as the map composed it (an escort an event kept away
# is simply missing from the fight, and its token is passed over).
extends RefCounted

# How far ahead the watch looks: the rest of the zone (a node modifier dropped past its node goes, `FightMods.drop_passed`).
const WITHIN := 16
const NODE_TYPE := "elite"


# The nearest elite node ahead on the party's path ({slot, node, type}), or {} when none lies ahead. The same nearest-first
# reading `FightMods.make` uses for a node modifier, so the watch and every modifier it lays name one node.
static func elite_ahead(run: Node) -> Dictionary:
	for opt in run.upcoming_nodes(WITHIN):
		if String((opt as Dictionary).get("type", "")) == NODE_TYPE:
			return opt
	return {}


static func _node(run: Node, at: Dictionary) -> Dictionary:
	if at.is_empty():
		return {}
	var map: Array = run.get("map")
	var s := int(at["slot"])
	var n := int(at["node"])
	if s < 0 or s >= map.size() or n < 0 or n >= (map[s] as Array).size():
		return {}
	return map[s][n]


# A body is the elite when its kind carries the elite or boss role (the battle's own reading, `_fm_is_chief_kind`).
static func is_chief(kind: String) -> bool:
	var cfg: Dictionary = Enemies._load().get(String(Enemies.RETIRED.get(kind, kind)), {})
	var roles: Array = cfg.get("roles", [])
	return roles.has("elite") or roles.has("boss")


static func kind_name(kind: String) -> String:
	return String((Enemies._load().get(kind, {}) as Dictionary).get("unit_name", kind.capitalize()))


# Each body's token, in the warband's order.
static func tokens(kinds: Array) -> Array:
	var seen := {}
	var out: Array = []
	for k in kinds:
		var kind := String(k)
		seen[kind] = int(seen.get(kind, 0)) + 1
		out.append("e:%s#%d" % [kind, int(seen[kind])])
	return out


# THE PIN, made once: the first time the event opens with an elite ahead. Returns the pin ({} with none ahead).
static func scout(run: Node) -> Dictionary:
	var at := elite_ahead(run)
	var node := _node(run, at)
	if node.is_empty():
		return {}
	if node.get("scout") is Dictionary and not (node["scout"] as Dictionary).is_empty():
		return node["scout"]
	var kinds: Array = node.get("enemies", [])
	var toks := tokens(kinds)
	# The opening order: the battle's own roll (a body's opening clock is 100 / speed times a die), each hero at its class's
	# speed and its relics', and the Tracker first (a class passive outranks everything, IO §0.5).
	var clocks: Array = []
	var party: Array = run.get("party")
	for i in party.size():
		var key := String((party[i] as Dictionary).get("key", ""))
		var spd := float(Classes._class_config(key).get("speed", 100.0)) + float(run.hero_relic_add(i, "hero_speed_add"))
		var t := -1.0 if key == "hunter" else (100.0 / maxf(spd, 0.1)) * randf()
		clocks.append(["h:%d" % i, t])
	for j in kinds.size():
		var spd2 := float((Enemies._load().get(String(kinds[j]), {}) as Dictionary).get("speed", 100.0))
		clocks.append([toks[j], (100.0 / maxf(spd2, 0.1)) * randf()])
	clocks.sort_custom(func(a, b): return float(a[1]) < float(b[1]))
	var order: Array = clocks.map(func(c): return String(c[0]))
	# The first intents: the warband's own rule for an opening blow (`_choose_enemy_action`) — of the blows it can pay for
	# at the opening, a move that cools other than its basic first, at random among them; otherwise any, at random.
	var intents := {}
	for j in kinds.size():
		var move := opening_move(String(kinds[j]))
		if move != "":
			intents[toks[j]] = move
	node["scout"] = {"order": order, "intents": intents, "slot": int(at["slot"]), "node": int(at["node"])}
	return node["scout"]


# A body's opening blow off its data: damaging, affordable with the resource it opens with, not withheld at full health.
static func opening_move(kind: String) -> String:
	var cfg: Dictionary = Enemies._load().get(kind, {})
	var start := int(cfg.get("resource", 0))
	var abilities: Array = cfg.get("abilities", [])
	var open: Array = []
	var ready: Array = []
	for i in abilities.size():
		var a: Variant = abilities[i]
		if not (a is Dictionary):
			continue
		var ab: Dictionary = a
		if int(ab.get("damage", 0)) <= 0 or int(ab.get("cost", 0)) > start \
				or String(ab.get("special", "")) == "corpse_explosion":
			continue
		open.append(String(ab.get("display_name", "")))
		if int(ab.get("cooldown", 0)) > 0 and i > 0:
			ready.append(String(ab.get("display_name", "")))
	if not ready.is_empty():
		return String(ready.pick_random())
	return "" if open.is_empty() else String(open.pick_random())


# The pin the fight the run stands in reads: the scouted node's own, for the fight fought on it (never a summoned one).
static func pin_for_fight(run: Node) -> Dictionary:
	if not bool(run.get("active")) or bool(run.get("debug_summon")):
		return {}
	var enc: Dictionary = run.get("encounter")
	var here: Dictionary = run.current_node()
	if here.is_empty() or String(enc.get("type", "")) != NODE_TYPE or String(here.get("type", "")) != NODE_TYPE:
		return {}
	var pin: Variant = here.get("scout", {})
	return pin if pin is Dictionary else {}


# ── WHAT THE PARTY SEES ──────────────────────────────────────────────────────────────────────────────────────────────

# The escort kinds of the scouted warband, one entry a kind: [{kind, name, count}], in the warband's order.
static func escorts(run: Node) -> Array:
	var node := _node(run, elite_ahead(run))
	var out: Array = []
	var at := {}
	for k in node.get("enemies", []):
		var kind := String(k)
		if is_chief(kind):
			continue
		if at.has(kind):
			out[int(at[kind])]["count"] = int(out[int(at[kind])]["count"]) + 1
			continue
		at[kind] = out.size()
		out.append({"kind": kind, "name": kind_name(kind), "count": 1})
	return out


# The watch, in lines: where the camp lies, each body and its first move, and the opening order.
static func watch_lines(run: Node) -> PackedStringArray:
	var lines := PackedStringArray()
	var at := elite_ahead(run)
	var node := _node(run, at)
	if node.is_empty():
		lines.append("No elite fight lies ahead on the heroes' path.")
		return lines
	var pin := scout(run)
	var kinds: Array = node.get("enemies", [])
	var toks := tokens(kinds)
	var steps := int(at["slot"]) - int(run.get("slot_idx"))
	lines.append("%s — %d step%s ahead" % [String(node.get("theme", "Warband")), steps, "" if steps == 1 else "s"])
	var intents: Dictionary = pin.get("intents", {})
	for j in kinds.size():
		var kind := String(kinds[j])
		var who := kind_name(kind) + (" (the elite)" if is_chief(kind) else "")
		var move := String(intents.get(toks[j], ""))
		lines.append("%s — opens with %s" % [who, move] if move != "" else "%s — no opening move" % who)
	var names := PackedStringArray()
	for tok in pin.get("order", []):
		names.append(token_name(run, String(tok)))
	lines.append("Turn order: " + ", ".join(names))
	return lines


static func token_name(run: Node, tok: String) -> String:
	if tok.begins_with("h:"):
		var party: Array = run.get("party")
		var i := int(tok.trim_prefix("h:"))
		return run.nameplate(party[i]) if i >= 0 and i < party.size() else tok
	return kind_name(tok.trim_prefix("e:").get_slice("#", 0))


# ── THE ESCORT PICK (Thin the escort) ────────────────────────────────────────────────────────────────────────────────

# A page's choices as the party reads them: its own `choices`, after one choice made from its `for_each_escort` template
# for each escort kind of the scouted warband ("{escort}" in its text is the kind's name, "{escort_kind}" its id). The
# event screen, its Escape and the sim's bot all read the page through `Events.page_choices`, which asks this.
static func expand_escorts(run: Node, template: Dictionary) -> Array:
	var out: Array = []
	var raw := JSON.stringify(template)
	for e in escorts(run):
		var name := String(e["name"])
		if int(e["count"]) > 1:
			name = "%s (one of %d)" % [name, int(e["count"])]
		var filled: Variant = JSON.parse_string(raw.replace("{escort_kind}", String(e["kind"])).replace("{escort}", name))
		if filled is Dictionary:
			out.append(filled)
	return out


# ══ THE RAID's HUNT (the designer's ruling on PR #22, 21 Dec) ═══════════════════════════════════════════════════════════
#
# A raided elite cannot be dodged: it comes for the heroes. Its fight is fought at the NEXT node they step onto, whichever
# path they take, and replaces whatever stood there (a shop, the forge, an event, a fight, a mini-boss); the camp it left
# (the scouted node) becomes an ordinary fight, composed for its column like any fight node. The raid's terms travel with
# it: every node modifier laid on the camp, and the scout's pin, move to the node the fight is fought on. Stepping onto
# the camp itself changes nothing. The mark is a key on the camp's map node, so it is saved with the map.
const HUNT_KEY := "hunt"


# The verb `elite_hunts`: marks the scouted elite ahead as hunting the heroes. False with no elite ahead.
static func mark_hunt(run: Node) -> bool:
	var node := _node(run, elite_ahead(run))
	if node.is_empty():
		return false
	node[HUNT_KEY] = true
	return true


# Each step (`Run.advance`, before `FightMods.drop_passed`): a hunting elite meets the heroes on the node they stand on.
static func hunt_step(run: Node) -> void:
	var map: Array = run.get("map")
	var s := int(run.get("slot_idx"))
	var n := int(run.get("node_idx"))
	if s < 0 or s >= map.size() or n < 0 or n >= (map[s] as Array).size():
		return
	for cs in map.size():
		for cn in (map[cs] as Array).size():
			var camp: Dictionary = map[cs][cn]
			if not bool(camp.get(HUNT_KEY, false)):
				continue
			camp.erase(HUNT_KEY)
			if cs == s and cn == n:
				continue
			var here: Dictionary = map[s][n]
			# BATCH MA — the camp left behind is an ordinary fight, so it carries the reward the fight here carried, or gold.
			camp["reward"] = run.fight_reward_of(here) if String(here.get("type", "")) == "fight" else "gold"
			here.erase("reward")
			here["type"] = NODE_TYPE
			here["enemies"] = (camp.get("enemies", []) as Array).duplicate()
			here["theme"] = String(camp.get("theme", "Warband"))
			if camp.get("scout") is Dictionary:
				var pin: Dictionary = (camp["scout"] as Dictionary).duplicate(true)
				pin["slot"] = s
				pin["node"] = n
				here["scout"] = pin
			camp.erase("scout")
			camp["type"] = "fight"
			camp["enemies"] = run.compose("fight", cs + 1)
			camp["theme"] = String(run.get("last_theme"))
			for fm in run.get("fight_mods"):
				if String(fm.get("scope", "")) == "node" and int(fm.get("zone", -1)) == int(run.get("zone_idx")) \
						and int(fm.get("slot", -1)) == cs and int(fm.get("node", -1)) == cn:
					fm["slot"] = s
					fm["node"] = n
