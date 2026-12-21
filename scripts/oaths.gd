# ══ feat/event-oath-stone — THE OATH THE PARTY SWORE (Event 9, The Oath-Stone) ═══════════════════════════════════════
#
# What data could not say, and only that. Everything an oath IS lives in its event's `oath` block (data/events.json):
#   oaths   {id: {name, promise, watch}}   what each oath binds the party to, and the count that watches it
#   tiers   [{name, reached, bonus, effects}]   tier I is laid when the oath is sworn, each later one when a zone boss dies
#                                            under the oath; `effects` are ordinary event verbs (here `fight_mod`, scope
#                                            "run"), laid with the tag `oath` so a broken oath lifts every one at once
#   break_decay_per_tier  n               the stone's curse: +n Decay for every tier the oath reached
# A WATCH reads one of the run's tracking counts (`FightMods.TRACK_KEYS`, one writer `Run.track_add`):
#   {track, measure, min | max}
#   measure "value" — the count itself, read when a fight ends (the last fight's length; whether a hero fell in it)
#           "fight" — what the fight added to the count, read when it ends (a cancelled intent, a bleedout, an item used)
#           "sworn" — what was added since the oath was sworn, read whenever the count moves (a Peddler purchase, a wound
#                     treated, a Sloppy press); inside a fight it is read when the fight ends, with the rest
# THE OATH ON THE RUN (`Run.oath`, saved since v23): {id, event, tier, broken, sworn_base, fight_base, news}.
#   sworn_base — every watched count as the oath was sworn; fight_base — the counts as the fight now open began (kept
#   across a quit and a resume, cleared when the fight ends); news — lines a screen has yet to say.
# The verb `oath {oath, from}` swears (Events.apply). The battle opens (`fight_open`) and closes (`fight_close`) the
# watch; `Run.track_add` reads the sworn watches out of a fight (`on_track`).
extends RefCounted

const TAG := "oath"


# The `oath` block of the event that defines `event_id`'s oaths; {} when it holds none.
static func block(event_id: String) -> Dictionary:
	var b: Variant = Events.config(event_id).get("oath", {})
	return b if b is Dictionary else {}


static func def(run: Node, id := "") -> Dictionary:
	var o: Dictionary = run.get("oath")
	if id == "":
		id = String(o.get("id", ""))
	var oaths: Variant = block(String(o.get("event", ""))).get("oaths", {})
	return ((oaths as Dictionary).get(id, {}) as Dictionary) if oaths is Dictionary else {}


static func sworn(run: Node) -> bool:
	return not (run.get("oath") as Dictionary).is_empty()


# Sworn and not broken: the oath still binds, and its tiers stand.
static func holding(run: Node) -> bool:
	var o: Dictionary = run.get("oath")
	return not o.is_empty() and not bool(o.get("broken", false))


static func tier(run: Node) -> int:
	return int((run.get("oath") as Dictionary).get("tier", 0))


static func max_tier(run: Node) -> int:
	return (block(String((run.get("oath") as Dictionary).get("event", ""))).get("tiers", []) as Array).size()


static func name_of(run: Node) -> String:
	return String(def(run).get("name", "the oath"))


# ── SWEARING ──────────────────────────────────────────────────────────────────────────────────────────────────────────

# The verb `oath`: the party swears oath `id` of event `from`'s block, at tier I. One oath a run: a second is refused.
# The line the event screen prints.
static func swear(run: Node, id: String, from: String) -> String:
	if sworn(run):
		return ""
	var b := block(from)
	if not (b.get("oaths", {}) as Dictionary).has(id):
		push_warning("Oaths: event '%s' holds no oath '%s' — nothing sworn" % [from, id])
		return ""
	var base := {}
	for k in FightMods.TRACK_KEYS:
		base[k] = int(run.call("track", k))
	run.set("oath", {"id": id, "event": from, "tier": 0, "broken": false, "sworn_base": base, "fight_base": {},
		"news": []})
	var said := PackedStringArray(["Sworn: %s — %s" % [name_of(run), String(def(run).get("promise", ""))]])
	var up := _raise(run)
	if up != "":
		said.append(up)
	return "\n".join(said)


# One tier up, its effects laid (tagged, so a break lifts them). The line, or "" at the top tier.
static func _raise(run: Node) -> String:
	var o: Dictionary = run.get("oath")
	var tiers: Array = block(String(o.get("event", ""))).get("tiers", [])
	var t := int(o.get("tier", 0))
	if t >= tiers.size():
		return ""
	var td: Dictionary = tiers[t]
	o["tier"] = t + 1
	var title := String(Events.config(String(o.get("event", ""))).get("title", "the stone"))
	for fx in td.get("effects", []):
		var laid: Dictionary = (fx as Dictionary).duplicate(true)
		laid["tag"] = TAG
		laid["source"] = title
		Events.apply(run, laid)
	return "OATH TIER %s: %s" % [String(td.get("name", str(t + 1))), String(td.get("bonus", ""))]


# ── WATCHING ──────────────────────────────────────────────────────────────────────────────────────────────────────────

# A fight opens: the counts as it begins, unless a fight already open holds them (a quit fight resumed keeps its own).
static func fight_open(run: Node) -> void:
	if not holding(run):
		return
	var o: Dictionary = run.get("oath")
	if not (o.get("fight_base", {}) as Dictionary).is_empty():
		return
	var base := {}
	for k in FightMods.TRACK_KEYS:
		base[k] = int(run.call("track", k))
	o["fight_base"] = base


# A fight ends (after `Run.track_fight`): every watch is read; then a won zone-boss fight under an oath still held raises
# it a tier. The line the victory says, or "".
static func fight_close(run: Node, won: bool, node_type: String) -> String:
	if not holding(run):
		return ""
	var o: Dictionary = run.get("oath")
	var said := ""
	if not keeps(run, true):
		said = _break(run)
	elif won and node_type == "boss":
		said = _raise(run)
	o["fight_base"] = {}
	return said


# A count moved (`Run.track_add`): a sworn watch on it is read now — unless a fight is open, whose end reads it.
static func on_track(run: Node, key: String) -> void:
	if not holding(run):
		return
	var o: Dictionary = run.get("oath")
	if not (o.get("fight_base", {}) as Dictionary).is_empty():
		return
	var w: Dictionary = def(run).get("watch", {})
	if String(w.get("track", "")) != key or String(w.get("measure", "")) != "sworn":
		return
	if not keeps(run, false):
		(o["news"] as Array).append(_break(run))


# Whether the oath is kept as the counts stand. `at_fight_end` reads every measure; out of a fight only "sworn" is read.
static func keeps(run: Node, at_fight_end: bool) -> bool:
	var o: Dictionary = run.get("oath")
	var w: Dictionary = def(run).get("watch", {})
	var key := String(w.get("track", ""))
	if key == "":
		return true
	var now := int(run.call("track", key))
	var n := now
	match String(w.get("measure", "")):
		"value":
			if not at_fight_end:
				return true
		"fight":
			if not at_fight_end:
				return true
			n = now - int((o.get("fight_base", {}) as Dictionary).get(key, now))
		"sworn":
			n = now - int((o.get("sworn_base", {}) as Dictionary).get(key, 0))
		_:
			return true
	if w.has("min") and n < int(w["min"]):
		return false
	if w.has("max") and n > int(w["max"]):
		return false
	return true


# The oath broken: every tier bonus lifted at once, and the curse — +N Decay for every tier reached. The line.
static func _break(run: Node) -> String:
	var o: Dictionary = run.get("oath")
	o["broken"] = true
	o["fight_base"] = {}
	FightMods.remove(run, {"tag": TAG})
	var per := int(block(String(o.get("event", ""))).get("break_decay_per_tier", 0))
	var moved: int = run.call("add_decay", per * int(o.get("tier", 0)))
	return "OATH BROKEN: %s — every tier bonus ends; the stone's curse: %+d Decay (%d of %d)." % [name_of(run), moved,
		int(run.get("decay")), int(run.DECAY_MAX)]


# The lines a screen has yet to say, taken (so each is said once).
static func take_news(run: Node) -> String:
	var o: Dictionary = run.get("oath")
	if o.is_empty() or (o.get("news", []) as Array).is_empty():
		return ""
	var out := "\n".join(PackedStringArray(o["news"]))
	o["news"] = []
	return out


# ── WORDS ─────────────────────────────────────────────────────────────────────────────────────────────────────────────

# The map's line: the oath and its tier, or that it was broken. "" with none sworn.
static func status_line(run: Node) -> String:
	if not sworn(run):
		return ""
	if not holding(run):
		return "%s — broken" % name_of(run)
	var tiers: Array = block(String((run.get("oath") as Dictionary).get("event", ""))).get("tiers", [])
	var t := tier(run)
	return "%s — Tier %s" % [name_of(run), String((tiers[t - 1] as Dictionary).get("name", str(t))) if t > 0 else "0"]


# The hover: the promise, every tier and whether it stands, the curse.
static func status_tip(run: Node) -> String:
	if not sworn(run):
		return ""
	var o: Dictionary = run.get("oath")
	var b := block(String(o.get("event", "")))
	var lines := PackedStringArray(["%s: %s." % [name_of(run), String(def(run).get("promise", ""))]])
	var t := tier(run)
	var i := 0
	for td in b.get("tiers", []):
		i += 1
		var mark := "✓" if i <= t and holding(run) else ("✗" if i <= t else "·")
		lines.append("%s Tier %s (%s): %s" % [mark, String(td.get("name", "")), String(td.get("reached", "")).to_lower(),
			String(td.get("bonus", ""))])
	if holding(run):
		lines.append("Breaking it ends every tier bonus and costs +%d Decay per tier reached (now %+d)." % [
			int(b.get("break_decay_per_tier", 0)), int(b.get("break_decay_per_tier", 0)) * t])
	else:
		lines.append("The oath is broken: no tier bonus stands.")
	return "\n".join(lines)


# A screen's warning where an act would break the oath: "" unless an oath still held watches one of `keys` from the day
# it was sworn (the Peddler's purchases, a wound treated).
static func warning(run: Node, keys: Array) -> String:
	if not holding(run):
		return ""
	var w: Dictionary = def(run).get("watch", {})
	if String(w.get("measure", "")) != "sworn" or not keys.has(String(w.get("track", ""))):
		return ""
	var per := int(block(String((run.get("oath") as Dictionary).get("event", ""))).get("break_decay_per_tier", 0))
	return "Sworn: the %s (%s). Doing it here breaks the oath: every tier bonus ends, %+d Decay." % [name_of(run),
		String(def(run).get("promise", "")), per * tier(run)]


# ── DEBUG (the map's Test a node menu) ────────────────────────────────────────────────────────────────────────────────

# A zone boss killed under the oath, without the fight. The line.
static func debug_raise(run: Node) -> String:
	if not holding(run):
		return "no oath is held"
	var up := _raise(run)
	return up if up != "" else "the oath is at its top tier"


static func debug_break(run: Node) -> String:
	if not holding(run):
		return "no oath is held"
	return _break(run)


# The oath forgotten (its bonuses lifted, no curse), so the stone can be sworn again. Whether there was one.
static func debug_forget(run: Node) -> bool:
	var had := sworn(run)
	run.set("oath", {})
	FightMods.remove(run, {"tag": TAG})
	(run.get("run_flags") as Dictionary).erase("oath_sworn")
	return had
