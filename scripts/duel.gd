# THE DUEL (feat/minigames) — the rules of a one-on-one duel, and the solver that proves a champion's pattern fair.
#
# The design is `DoD/design/event-designs.md`, "Event 2 — The Duel at the Cairn". Every figure lives in `data/duel.json`
# and every figure there is a placeholder for the designer to tune in play.
#
# THE KIT — every hero has the same five moves and a Stamina pool (max 3, +1 at the end of each turn):
#   strike  0  deal `strike_damage`; nothing against a Guard (unless the Guard was broken last turn)
#   guard   1  the blow this turn lands at `guard_keeps` of its size
#   parry   2  a Blow lands for nothing and Staggers the champion: it loses its next action (that step of the pattern
#              passes without effect). Fails against a Crushing Blow, which lands in full
#   break   1  only against the champion's Guard: the guard is shattered, and next turn the champion takes `break_mult`
#              times the damage and cannot guard
#   steady  0  no action; this turn's Stamina gain is `steady_regen` instead of `stamina_regen`
#
# THE CHAMPION plays its `pattern` in a loop, one step a turn, and the whole loop is shown from the start:
#   blow      `blow` per cent of the hero's maximum health
#   crushing  `crushing` per cent; a Parry fails against it
#   guard     the hero's Strike does nothing this turn
#   windup    nothing this turn; its next Blow or Crushing Blow is `windup_mult` times as big
#
# ONE TURN: the hero picks a move they can pay for, and pays; the champion's step is read (or skipped, if it is
# Staggered); the hero's Strike lands first, so a champion brought to 0 deals nothing that turn; then the champion's
# blow lands on the hero; then Stamina is gained. A hero at 0 health has lost the duel; the event writes them back at 1.
#
# THE HERO's HEALTH IS COUNTED IN THE HERO's OWN POINTS, and a champion's blows are a share of the hero's maximum
# health, so the duel is the same duel for every hero (the design's "identical for every hero") and the solver, run on
# a maximum of 100, is exact for any hero: every number scales together.
# Reached by `preload`, not a global class name: a game launched without the editor reads a class list cached
# before this script existed.

const DATA_PATH := "res://data/duel.json"
const MOVES := ["strike", "guard", "parry", "break", "steady"]
const CHAMPION_MOVES := ["blow", "crushing", "guard", "windup"]
const MOVE_NAMES := {"strike": "Strike", "guard": "Guard", "parry": "Parry", "break": "Break", "steady": "Steady"}
const CHAMPION_MOVE_NAMES := {"blow": "Blow", "crushing": "Crushing Blow", "guard": "Guard", "windup": "Wind-up",
	"none": "Staggered"}
# A Strike-only line that has not won in this many turns never will (a pattern of nothing but Guards).
const TURN_CAP := 1000

static var _data := {}


static func _load() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open(DATA_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_data = parsed
	return _data


static func kit() -> Dictionary:
	return _load().get("kit", {})


static func champion_ids() -> Array:
	return (_load().get("champions", {}) as Dictionary).keys()


static func champion(id: String) -> Dictionary:
	return (_load().get("champions", {}) as Dictionary).get(id, {})


static func cost(move: String) -> int:
	match move:
		"guard", "break":
			return 1
		"parry":
			return 2
	return 0


# What a move does, in words, its figures read off the data.
static func move_text(move: String) -> String:
	var k := kit()
	match move:
		"strike":
			return "Deal %d damage. Nothing against a Guard." % int(k.get("strike_damage", 0))
		"guard":
			return "The blow this turn lands at half." if is_equal_approx(float(k.get("guard_keeps", 0.5)), 0.5) \
				else "The blow this turn lands at %d%%." % int(round(float(k.get("guard_keeps", 0.5)) * 100.0))
		"parry":
			return "Negate a Blow and Stagger the champion: it loses its next action. Fails against a Crushing Blow."
		"break":
			return "Only against a Guard: shatter it. Next turn the champion takes double damage." \
				if int(k.get("break_mult", 2)) == 2 else \
				"Only against a Guard: shatter it. Next turn the champion takes %d times the damage." % int(k.get("break_mult", 2))
		"steady":
			return "No action. Gain %d Stamina this turn instead of %d." % [int(k.get("steady_regen", 2)),
				int(k.get("stamina_regen", 1))]
	return ""


# A champion step's size against a hero of `hero_max`, before a Wind-up or a Guard. 0 for a step that deals nothing.
static func blow_size(champ: Dictionary, step: String, hero_max: float) -> float:
	match step:
		"blow":
			return float(champ.get("blow", 0)) * hero_max / 100.0
		"crushing":
			return float(champ.get("crushing", 0)) * hero_max / 100.0
	return 0.0


# The opening state of a duel: the hero at `hero_hp` of `hero_max`, the champion whole, the pattern at its first step.
static func start(champ: Dictionary, hero_hp: float, hero_max: float) -> Dictionary:
	var k := kit()
	return {"hero": hero_hp, "hero_max": hero_max, "champ": int(champ.get("health", 0)),
		"stamina": int(k.get("stamina_start", 3)), "idx": 0, "windup": false, "stagger": false, "vuln": false,
		"turn": 0, "over": ""}


# The moves the hero can pay for now.
static func legal(state: Dictionary) -> Array:
	return MOVES.filter(func(m): return cost(m) <= int(state["stamina"]))


# The champion's step this turn: "none" while Staggered, otherwise the pattern's step at `idx`.
static func champion_step(champ: Dictionary, state: Dictionary) -> String:
	if bool(state.get("stagger", false)):
		return "none"
	var pat: Array = champ.get("pattern", [])
	if pat.is_empty():
		return "none"
	return String(pat[int(state["idx"]) % pat.size()])


# One turn. Returns the new state (the old one is untouched) and, under "log", what happened:
# {move, step, dealt, taken, parried, staggered, broke, wasted}.
static func resolve(champ: Dictionary, state: Dictionary, move: String) -> Dictionary:
	var k := kit()
	var s: Dictionary = state.duplicate()
	var pat: Array = champ.get("pattern", [])
	var log := {"move": move, "step": "", "dealt": 0, "taken": 0.0, "parried": false, "staggered": false,
		"broke": false, "wasted": false}
	if String(s["over"]) != "" or not MOVES.has(move) or cost(move) > int(s["stamina"]):
		log["wasted"] = true
		s["log"] = log
		return s
	s["stamina"] = int(s["stamina"]) - cost(move)
	s["turn"] = int(s["turn"]) + 1
	var step := champion_step(champ, s)
	log["step"] = step
	s["stagger"] = false
	if not pat.is_empty():
		s["idx"] = (int(s["idx"]) + 1) % pat.size()
	var vuln := bool(s["vuln"])
	s["vuln"] = false
	# The hero's move against the champion.
	if move == "strike":
		var dmg := int(k.get("strike_damage", 0))
		if vuln:
			dmg *= int(k.get("break_mult", 2))
		elif step == "guard":
			dmg = 0
		log["dealt"] = dmg
		s["champ"] = int(s["champ"]) - dmg
	elif move == "break":
		if step == "guard":
			s["vuln"] = true
			log["broke"] = true
		else:
			log["wasted"] = true
	if int(s["champ"]) <= 0:
		s["champ"] = 0
		s["over"] = "won"
		s["log"] = log
		return s
	# The champion's step against the hero.
	var hit := blow_size(champ, step, float(s["hero_max"]))
	if hit > 0.0 and bool(s["windup"]):
		hit *= float(champ.get("windup_mult", 2))
		s["windup"] = false
	if step == "windup":
		s["windup"] = true
	if move == "guard":
		hit *= float(k.get("guard_keeps", 0.5))
		if step != "blow" and step != "crushing":
			log["wasted"] = true
	elif move == "parry":
		if step == "blow":
			hit = 0.0
			s["stagger"] = true
			log["parried"] = true
			log["staggered"] = true
		else:
			log["wasted"] = true
	log["taken"] = hit
	s["hero"] = float(s["hero"]) - hit
	if float(s["hero"]) <= 0.0:
		s["hero"] = 0.0
		s["over"] = "lost"
	var gain := int(k.get("steady_regen", 2)) if move == "steady" else int(k.get("stamina_regen", 1))
	s["stamina"] = mini(int(s["stamina"]) + gain, int(k.get("stamina_max", 3)))
	s["log"] = log
	return s


# ══ THE SOLVER ════════════════════════════════════════════════════════════════════════════════════════════════════════
# The fewest points of health a hero must lose to win from `state`, and the line that does it: a shortest path over
# every reachable duel position (champion health, Stamina, pattern step, Wind-up, Stagger, broken Guard), where a
# move's cost is the damage it lets through. The hero's own health is left out of the position on purpose: the
# cheapest win is the same whatever the hero holds, and a hero wins it exactly when their health is above its cost.
# Returns {cost, line, positions}; cost is INF and line [] when no line wins at all.
static func cheapest_win(champ: Dictionary, from: Dictionary = {}) -> Dictionary:
	var origin: Dictionary = from if not from.is_empty() else start(champ, 1.0e9, 100.0)
	origin = origin.duplicate()
	origin["hero"] = 1.0e9
	origin["over"] = ""
	var dist := {}
	var parent := {}
	var states := {}
	var open := {}
	var k0 := _key(origin)
	dist[k0] = 0.0
	states[k0] = origin
	open[k0] = true
	while not open.is_empty():
		var best_k: Variant = null
		for kk in open:
			if best_k == null or float(dist[kk]) < float(dist[best_k]):
				best_k = kk
		open.erase(best_k)
		var here: Dictionary = states[best_k]
		var d := float(dist[best_k])
		for m in legal(here):
			var nxt := resolve(champ, here, m)
			if String(nxt["over"]) == "won":
				var line: Array = [m]
				var back: Variant = best_k
				while parent.has(back):
					line.push_front(parent[back][1])
					back = parent[back][0]
				return {"cost": d, "line": line, "positions": dist.size()}
			var nd := d + float((nxt["log"] as Dictionary)["taken"])
			var nk := _key(nxt)
			if not dist.has(nk) or nd < float(dist[nk]) - 0.0001:
				dist[nk] = nd
				parent[nk] = [best_k, m]
				nxt.erase("log")
				states[nk] = nxt
				open[nk] = true
	return {"cost": INF, "line": [], "positions": dist.size()}


static func _key(s: Dictionary) -> String:
	return "%d|%d|%d|%d|%d|%d" % [int(s["champ"]), int(s["stamina"]), int(s["idx"]), int(bool(s["windup"])),
		int(bool(s["stagger"])), int(bool(s["vuln"]))]


# The damage a hero who only ever Strikes takes before the champion falls (INF if it never falls in TURN_CAP turns),
# on a maximum of 100: a Strike-only hero wins exactly when their health is above it.
static func strike_only_cost(champ: Dictionary) -> float:
	var s := start(champ, 1.0e9, 100.0)
	var taken := 0.0
	for _t in TURN_CAP:
		s = resolve(champ, s, "strike")
		if String(s["over"]) == "won":
			return taken
		taken += float((s["log"] as Dictionary)["taken"])
	return INF


# A pattern is fair when good play wins from full health and repeating Strike loses even from full health:
# cheapest_win < 100 <= strike_only_cost. Returns {fair, win_cost, strike_cost, line, why}.
static func prove(champ: Dictionary) -> Dictionary:
	var why := PackedStringArray()
	var pat: Array = champ.get("pattern", [])
	if pat.is_empty():
		why.append("the pattern is empty")
	for step in pat:
		if not CHAMPION_MOVES.has(String(step)):
			why.append("the pattern names '%s', which is no champion move" % String(step))
	var win := cheapest_win(champ)
	var strike := strike_only_cost(champ)
	if not (float(win["cost"]) < 100.0):
		why.append("good play cannot win from full health (it costs %s%%)" % str(win["cost"]))
	if strike < 100.0:
		why.append("repeating Strike wins from more than %d%% health" % int(floor(strike)))
	return {"fair": why.is_empty(), "win_cost": float(win["cost"]), "strike_cost": strike, "line": win["line"],
		"why": "; ".join(why)}


# The first move of the cheapest win from here (a whole search each call: a caller playing a duel out follows
# `cheapest_win`'s line instead). With no winning line left it Strikes.
static func best_move(champ: Dictionary, state: Dictionary) -> String:
	var win := cheapest_win(champ, state)
	var line: Array = win["line"]
	return String(line[0]) if not line.is_empty() else "strike"
