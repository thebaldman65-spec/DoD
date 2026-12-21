# THE MINI-GAMES AN EVENT CAN LAUNCH (feat/minigames): a timing-bar sequence and a duel. The glue between the event
# engine (`Events`, `scripts/event_screen.gd`) and the two games (`PressBar`, `Duel`, `DuelScreen`), kept here so the
# screen, the sim's bot and the gate meet one set of rules.
#
# Both start from a choice's effect, as a `fight` does, and both hold the event while they run: the event's state
# (`Run.event_state`) carries the game in progress, so it rides the save, and when the game ends the event goes on to
# the page the game's result names — the event's `when` list read first, as after any choice.
#
# ── press_sequence ────────────────────────────────────────────────────────────────────────────────────────────────────
#   {effect: "press_sequence", presses: N, sweep_times: [s, ...] | sweep_start: s, sweep_factor: f, profile: {...},
#    on_perfect: [effects], on_good: [effects], on_fail: [effects], end_if: {requires}, press_label, stop_label}
# Up to N presses of the press bar. Press k (from 0) sweeps in `sweep_times[k]` seconds (the last entry holds for any
# press past the list), or `sweep_start * sweep_factor^k`; with neither, the battle bar's own sweep. `profile` may
# override the battle bar's windows. After each press its grade's effects are applied (any event verb: `counter` is the
# usual one), the grade is kept in the event's state, and the run is saved. The sequence ends when N presses are made,
# when `end_if` holds (e.g. two cracks), or when the player stops between presses; the event then goes to the choice's
# `next`. The page draws the grades so far under the bar.
#
# ── duel ──────────────────────────────────────────────────────────────────────────────────────────────────────────────
#   {effect: "duel", champion: <id in data/duel.json> | "random", win_step, lose_step, decline_step, essences}
# The duel screen opens over the event: the champion and its whole pattern first, then the player sends one living
# hero (or walks away), then the duel. A win leaves the hero on the health they finished with; a loss leaves them at 1
# health with a Lasting Wound (`Run.add_wound`, a kind drawn as a fallen hero's is); a walk-away changes nothing. The
# event goes to `win_step`, `lose_step` or `decline_step` ("" or absent ends it), and the result is kept in the event's
# state under `duel_result` ({outcome, champion, hero}). A random champion is drawn once, when the duel opens, and kept.
# A duel quit before it ends is not saved: it opens again from the hero pick, as a quit fight restarts.
# `essences` (feat/event-duel, optional): the Essence each champion gives its winner for the run — the section below.
# Reached by `preload`, not a global class name: a game launched without the editor reads a class list cached
# before this script existed.

const Duel := preload("res://scripts/duel.gd")
const PressBar := preload("res://scripts/press_bar.gd")


static func _st(run: Node) -> Dictionary:
	return run.get("event_state")


# ── the timing-bar sequence ──────────────────────────────────────────────────────────────────────────────────────────

static func press_open(run: Node, fx: Dictionary) -> void:
	_st(run)["press"] = {"cfg": fx.duplicate(true), "done": 0, "grades": []}


static func press(run: Node) -> Dictionary:
	return _st(run).get("press", {})


static func press_total(run: Node) -> int:
	return maxi(int((press(run).get("cfg", {}) as Dictionary).get("presses", 1)), 1)


# The sweep time of press `k` (0 first), in seconds for one end-to-end pass.
static func sweep_time(cfg: Dictionary, k: int) -> float:
	var times: Array = cfg.get("sweep_times", [])
	if not times.is_empty():
		return float(times[mini(k, times.size() - 1)])
	if cfg.has("sweep_start"):
		return float(cfg["sweep_start"]) * pow(float(cfg.get("sweep_factor", 1.0)), k)
	return float(PressBar.battle_profile()["sweep_time"])


# The profile the bar runs for the next press: the event's windows and this press's sweep.
static func next_profile(run: Node) -> Dictionary:
	var p: Dictionary = press(run)
	var cfg: Dictionary = p.get("cfg", {})
	var prof: Dictionary = (cfg.get("profile", {}) as Dictionary).duplicate()
	prof["sweep_time"] = sweep_time(cfg, int(p.get("done", 0)))
	return prof


# A press graded: its effects applied, the grade kept. The lines its effects said.
static func press_record(run: Node, grade: String) -> PackedStringArray:
	var p: Dictionary = press(run)
	var lines := PackedStringArray()
	if p.is_empty() or not ["perfect", "good", "fail"].has(grade):
		return lines
	p["done"] = int(p.get("done", 0)) + 1
	(p["grades"] as Array).append(grade)
	for fx in (p["cfg"] as Dictionary).get("on_" + grade, []):
		var line := Events.apply(run, fx)
		if line != "":
			lines.append(line)
	return lines


# Whether the sequence is over without a stop: every press made, or `end_if` holds.
static func press_over(run: Node) -> bool:
	var p: Dictionary = press(run)
	if p.is_empty():
		return true
	if int(p.get("done", 0)) >= press_total(run):
		return true
	var req: Dictionary = (p["cfg"] as Dictionary).get("end_if", {})
	return not req.is_empty() and Events.failed_reason(run, req) == ""


# The sequence ends (over, or stopped): the page the event goes to.
static func press_finish(run: Node, id: String) -> String:
	var p: Dictionary = press(run)
	var then := String(p.get("then", ""))
	_st(run).erase("press")
	return Events.next_step(run, id, {"next": then})


static func grade_words(grades: Array) -> String:
	var said := PackedStringArray()
	for g in grades:
		said.append(String(g).capitalize())
	return ", ".join(said)


# ── the duel ─────────────────────────────────────────────────────────────────────────────────────────────────────────

static func duel_open(run: Node, fx: Dictionary) -> void:
	var cfg: Dictionary = fx.duplicate(true)
	var champ := String(cfg.get("champion", "random"))
	if champ == "random" or Duel.champion(champ).is_empty():
		var ids: Array = Duel.champion_ids()
		champ = String(ids.pick_random()) if not ids.is_empty() else ""
	cfg["champion"] = champ
	_st(run)["duel"] = cfg


static func duel(run: Node) -> Dictionary:
	return _st(run).get("duel", {})


# The heroes who can be sent: every living member, by line-up index.
static func duel_candidates(run: Node) -> Array:
	var out: Array = []
	var party: Array = run.get("party")
	for i in party.size():
		if int(party[i]["hp"]) > 0:
			out.append(i)
	return out


# A duel saves the hero the moment one is sent, and the result the moment the duel ends, so a quit can be answered:
# a quit after the duel ended keeps its result; a quit while it runs counts as a loss (the designer, 20 Dec) — the
# hero is left at 1 health with a Lasting Wound. A quit at the pick, before anyone is sent, reopens the pick.
static func duel_sent(run: Node, hero: int) -> void:
	duel(run)["hero"] = hero


static func duel_ended(run: Node, result: Dictionary) -> void:
	duel(run)["result"] = result.duplicate(true)


# What a duel the player quit comes back as: its saved result, a loss for a hero sent, or {} (back to the pick).
static func duel_quit_result(run: Node) -> Dictionary:
	var cfg: Dictionary = duel(run)
	if cfg.has("result"):
		return (cfg["result"] as Dictionary).duplicate(true)
	if cfg.has("hero"):
		return {"outcome": "lost", "hero": int(cfg["hero"]), "quit": true}
	return {}


# The duel's result written to the run: {outcome: "won" | "lost" | "declined", hero: line-up index, hp: health left}.
# Returns {next, lines}.
static func duel_finish(run: Node, id: String, result: Dictionary) -> Dictionary:
	var cfg: Dictionary = duel(run)
	var outcome := String(result.get("outcome", "declined"))
	var lines := PackedStringArray()
	var party: Array = run.get("party")
	var hero := int(result.get("hero", -1))
	if outcome != "declined" and hero >= 0 and hero < party.size():
		var m: Dictionary = party[hero]
		var who := String(run.nameplate(m))
		if outcome == "won":
			m["hp"] = clampi(int(ceil(float(result.get("hp", m["hp"])))), 1, int(m["max_hp"]))
			lines.append("%s wins the duel (%d / %d health)" % [who, int(m["hp"]), int(m["max_hp"])])
			var got := essence_grant(m, String(cfg.get("champion", "")), cfg.get("essences", {}))
			if got != "":
				lines.append("%s takes %s" % [who, got])
		else:
			outcome = "lost"
			m["hp"] = 1
			lines.append("%s left the duel mid-fight and yields at 1 health" % who if bool(result.get("quit", false))
				else "%s yields at 1 health" % who)
			var kind := String(run.WOUND_KINDS.pick_random())
			if run.add_wound(m, kind):
				lines.append("%s takes a %s (%s)" % [who, String(run.WOUND_INFO[kind][0]), run.wound_cut_words(kind, m)])
			else:
				lines.append("%s carries %d wounds already and takes no more" % [who, int(run.WOUND_LIMIT)])
	else:
		outcome = "declined"
	var st := _st(run)
	st["duel_result"] = {"outcome": outcome, "champion": String(cfg.get("champion", "")), "hero": hero}
	st.erase("duel")
	var step := String(cfg.get({"won": "win_step", "lost": "lose_step"}.get(outcome, "decline_step"), ""))
	return {"next": Events.next_step(run, id, {"next": step}), "lines": lines}


# ── the Essences (feat/event-duel) ───────────────────────────────────────────────────────────────────────────────────
# A duel effect may carry `essences` {champion id: {name, kind, chance, words}}: the winner of a duel against that champion
# keeps its Essence for the rest of the run, on the party member (`essences`, a list, which rides the save as the member
# does). The battle reads `kind` and `chance` (`BattleUnit.essence_of`); `words` follows the percentage: "5% chance to negate an attack".
# One Essence a champion: a hero who wins the same champion's Essence again holds it once.

# The Essence's words: "the Essence of the Oakbound Knight (5% chance to negate an attack)".
static func essence_words(e: Dictionary) -> String:
	return "the %s (%s)" % [String(e.get("name", "Essence")), essence_effect_words(e)]


static func essence_effect_words(e: Dictionary) -> String:
	return "%s%% %s" % [_pct(float(e.get("chance", 0.0))), String(e.get("words", ""))]


static func _pct(f: float) -> String:
	var p := f * 100.0
	return str(int(round(p))) if is_equal_approx(p, round(p)) else str(snappedf(p, 0.1))


# Gives member `m` the Essence of `champion` from `table`; its words, or "" when the table has none for it.
static func essence_grant(m: Dictionary, champion: String, table: Variant) -> String:
	if not (table is Dictionary) or not (table as Dictionary).has(champion):
		return ""
	var e: Dictionary = ((table as Dictionary)[champion] as Dictionary).duplicate(true)
	e["champion"] = champion
	var held: Array = m.get("essences", [])
	for h in held:
		if h is Dictionary and String(h.get("champion", "")) == champion:
			return essence_words(e) + ", which they already hold"
	held.append(e)
	m["essences"] = held
	return essence_words(e)


# The member's Essences in a line each, for a hover; "" with none.
static func essences_lines(m: Dictionary) -> String:
	var out := PackedStringArray()
	for e in m.get("essences", []):
		if e is Dictionary:
			out.append("%s: %s" % [String(e.get("name", "Essence")), essence_effect_words(e)])
	return "\n".join(out)


# ── the bot (the sim, and the gate's own player) ─────────────────────────────────────────────────────────────────────

# Presses every press at `grade` until the sequence is over. The page it ends on.
static func bot_press(run: Node, id: String, grade: String = "good") -> String:
	for _i in 64:
		if press_over(run):
			break
		press_record(run, grade)
	return press_finish(run, id)


# Sends the healthiest living hero and plays the solver's line (`Duel.best_move`) to the end. {next, lines}.
static func bot_duel(run: Node, id: String) -> Dictionary:
	var champ := Duel.champion(String(duel(run).get("champion", "")))
	var party: Array = run.get("party")
	var best := -1
	for i in duel_candidates(run):
		if best < 0 or int(party[i]["hp"]) > int(party[best]["hp"]):
			best = i
	if champ.is_empty() or best < 0:
		return duel_finish(run, id, {"outcome": "declined"})
	var s := Duel.start(champ, float(party[best]["hp"]), float(party[best]["max_hp"]))
	# The duel is deterministic, so the cheapest win found once is followed to the end; with none, the bot Strikes.
	var line: Array = Duel.cheapest_win(champ, s)["line"]
	for t in 400:
		if String(s["over"]) != "":
			break
		s = Duel.resolve(champ, s, String(line[t]) if t < line.size() else "strike")
	return duel_finish(run, id, {"outcome": "won" if String(s["over"]) == "won" else "lost", "hero": best,
		"hp": float(s["hero"])})
