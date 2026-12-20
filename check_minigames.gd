# THE MINI-GAMES (feat/minigames): the timing-bar sequence and the duel an event can launch, and the duel's solver.
#
# What this gate asserts, section by section (`scripts/minigames.gd`'s header is the data's reference, `scripts/duel.gd`'s
# the duel's rules):
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE PRESS BAR GRADES AS THE BATTLE'S: `PressBar.grade` matches the battle's rule on the battle's numbers at every
#       thousandth of the bar; the control grades a press where it lands, grades nothing with no sweep running, and its
#       needle moves at the profile's speed.
#   §2  THE SEQUENCE'S RULES: each press sweeps faster than the last; a list of sweep times holds its last entry; each
#       grade's effects land as the grade does; the sequence ends at N presses or when `end_if` holds; it then goes to
#       the choice's page, or where the event's `when` list sends it. Neither test event is ever drawn.
#   §3  THE SEQUENCE ON THE SCREEN: the Forge demo puts the bar on the page; Stop is shut while the bar sweeps; a Perfect
#       raises Quality and is drawn; the press in progress rides the save; Stop goes to the next page; two Fails shatter.
#   §4  THE DUEL's RULES, one turn at a time: Strike, a Guard taking a Strike, Break and the doubled blow after it, Parry and
#       the Stagger that skips a step, a Parry failing on a Crushing Blow, Guard halving, a Wind-up doubling, Steady, a
#       move the hero cannot pay for, a champion falling before its blow lands, and a hero falling.
#   §5  THE SOLVER: every champion in `data/duel.json` is fair — good play wins from full health and repeating Strike loses
#       from full health; the winning line, replayed through the rules, wins for exactly its cost; a hero with less health
#       than the cost loses on it. Two synthetic champions are proved unfair (a weak one Strike beats; one too strong to
#       beat), so the proof can fail.
#   §6  THE DUEL ON THE SCREEN: the pattern is shown whole before a hero is sent; one button a living hero; the solver's
#       line, played through the screen's own moves, wins and comes back to the event's win page with the health left;
#       a loss leaves the hero at 1 health with one wound more and goes to the loss page; a walk-away changes nothing.
#   §6b A QUIT MID-DUEL IS A LOSS (the designer, 20 Dec): sending a hero saves it; a reload with the duel running leaves
#       that hero at 1 health with a Lasting Wound and goes to the loss page; a quit at the pick reopens the pick; a quit
#       at the end screen keeps the duel's result.
#   §7  THE BOT plays both demos through `RunSim._play_event` and leaves no event in progress.
#   §8  The player's files are as this gate found them.
#
# What it cannot assert: how the bar feels at speed under a real hand, and whether the patterns are fun (the designer's
# playtest).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
# Loaded at run time, never preloaded: the battle script and the two screens name autoloads, and a gate that named them
# at compile time would not compile.
const BATTLE_PATH := "res://scripts/battle.gd"
const BAR_PATH := "res://scripts/press_bar.gd"
const DUEL_SCREEN_PATH := "res://scripts/duel_screen.gd"
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const FORGE := "test_forge_demo"
const CAIRN := "test_duel_demo"
const Duel := preload("res://scripts/duel.gd")
const MiniGames := preload("res://scripts/minigames.gd")
const SCRATCH_PROFILE := "user://minigames_profile.json"
const SCRATCH_RELICS := "user://minigames_relics.json"

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _graded: Array = []


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_minigames — the timing-bar sequence, the duel and its solver")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH),
		"§0: this process would write the PLAYER's run save — stopping before anything is written")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	_s1_bar()
	_s2_sequence()
	await _s3_sequence_screen()
	_s4_duel_rules()
	_s5_solver()
	await _s6_duel_screen()
	await _s6b_duel_quit()
	_s7_bot()
	_s8_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ──────────────────────────────────────────────────────────────────

func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fresh_meta() -> void:
	Profile.save_path = SCRATCH_PROFILE
	_remove(SCRATCH_PROFILE)
	Profile.loaded = false
	Profile.set_flag("run_framing_seen")
	Relics.save_path = SCRATCH_RELICS
	var f := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	f.store_string("[]")
	f.close()
	Relics.loaded = false
	Relics.unlocked = []
	Relics.load_data()


func _new_run() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(String(ENG4[i])))
	_run.specs_chosen = true
	_run.active = true
	_run.slot_idx = 4
	_run.node_idx = 0


func _press(scene: Node, method: String, prefix: String) -> bool:
	for b in Gate.bound_buttons(scene, method):
		# The duel screen's buttons carry their words on a label over the button (`words` meta), the event's on the button.
		var said := (b as Button).text if (b as Button).text != "" else String((b as Button).get_meta("words", ""))
		if said.begins_with(prefix) and not (b as Button).disabled:
			(b as Button).pressed.emit()
			return true
	return false


func _button_of(scene: Node, method: String) -> Button:
	var found: Array = Gate.bound_buttons(scene, method)
	return found[0] if not found.is_empty() else null


func _open_event(id: String) -> Node:
	_run.pending_event = id
	_run.event_state = {}
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	return current_scene


func _wait_scene_settled() -> Node:
	await Gate.frames(self, 3)
	return current_scene


func _duel_screen(scene: Node) -> Control:
	for c in scene.get_children():
		if c.get_script() == load(DUEL_SCREEN_PATH) and not c.is_queued_for_deletion():
			return c
	return null


# The battle's own grade, written out from its five numbers (the rule `_grade_skill_check` applies).
func _battle_grade(at: float) -> String:
	var p: Dictionary = load(BATTLE_PATH).SC_PROFILE_DEFAULT
	var d := absf(at - float(p["centre"]))
	if d <= float(p["perfect_half"]):
		return "perfect"
	if d <= float(p["good_half"]):
		return "good"
	return "fail"


func _champ(pattern: Array, health := 80) -> Dictionary:
	return {"name": "Test", "health": health, "blow": 20, "crushing": 30, "windup_mult": 2, "pattern": pattern}


func _turn(c: Dictionary, s: Dictionary, move: String) -> Dictionary:
	return Duel.resolve(c, s, move)


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_bar() -> void:
	print("\n§1 — the press bar grades as the battle's")
	var off := 0
	var seen := {}
	for i in 1001:
		var at := i / 1000.0
		var g: String = load(BAR_PATH).grade(at)
		seen[g] = true
		if g != _battle_grade(at):
			off += 1
	ok(off == 0, "§1: PressBar.grade differs from the battle's rule at %d of 1001 points" % off)
	ok(seen.size() == 3, "§1: the sweep met %d grades, not all three — the comparison is matching nothing" % seen.size())
	var bar: Control = load(BAR_PATH).new()
	root.add_child(bar)
	bar.graded.connect(func(g): _graded.append(g))
	bar.press_at(0.5)
	ok(_graded.is_empty(), "§1: the bar graded a press with no sweep running")
	bar.sweep({"sweep_time": 2.0})
	ok(bar.active and is_zero_approx(bar.pos), "§1: a sweep does not start at the left end")
	bar._process(0.5)
	ok(is_equal_approx(bar.pos, 0.25), "§1: a 2-second sweep stands at %s after half a second, not 0.25" % bar.pos)
	bar.press_at(float(load(BATTLE_PATH).SC_PROFILE_DEFAULT["centre"]))
	ok(_graded == ["perfect"] and not bar.active, "§1: a press at the centre graded %s" % [_graded])
	bar.sweep({})
	bar.press_at(0.0)
	ok(_graded == ["perfect", "fail"], "§1: a press at the end graded %s" % [_graded])
	bar.queue_free()


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_sequence() -> void:
	print("\n§2 — the sequence's rules")
	_new_run()
	ok(not Events.ids().has(FORGE) and not Events.ids().has(CAIRN) and Events.is_test(FORGE) and Events.is_test(CAIRN),
		"§2: a mini-game test event is drawable, or not marked test")
	var temper: Dictionary = Events.config(FORGE)["choices"][0]
	var fx: Dictionary = temper["effects"][0]
	var last := INF
	var faster := true
	for k in int(fx["presses"]):
		var t := MiniGames.sweep_time(fx, k)
		faster = faster and t < last
		last = t
	ok(faster, "§2: the Forge demo's presses do not each sweep faster than the last")
	ok(is_equal_approx(MiniGames.sweep_time({"sweep_times": [0.9, 0.6]}, 5), 0.6),
		"§2: a list of sweep times does not hold its last entry")
	ok(is_equal_approx(MiniGames.sweep_time({}, 3), float(load(BATTLE_PATH).SC_PROFILE_DEFAULT["sweep_time"])),
		"§2: a sequence with no speed does not sweep at the battle bar's")
	# Through the engine, against the run: the choice opens the sequence.
	_run.pending_event = FORGE
	_run.event_state = {}
	var st := Events.session(_run, FORGE)
	Events.apply(_run, fx)
	ok(st.has("press") and MiniGames.press_total(_run) == 5, "§2: the verb did not open a five-press sequence")
	st["press"]["then"] = "cooled"
	MiniGames.press_record(_run, "perfect")
	MiniGames.press_record(_run, "good")
	ok(Events.counter_value(_run, "quality") == 1 and Events.counter_value(_run, "cracks") == 0
		and MiniGames.press(_run)["grades"] == ["perfect", "good"], "§2: a Perfect and a Good did not land as authored")
	ok(is_equal_approx(float(MiniGames.next_profile(_run)["sweep_time"]), MiniGames.sweep_time(fx, 2)),
		"§2: the third press does not run the third press's speed")
	ok(not MiniGames.press_over(_run), "§2: the sequence is over after two presses and no crack")
	MiniGames.press_record(_run, "fail")
	ok(not MiniGames.press_over(_run), "§2: one crack ended the sequence")
	MiniGames.press_record(_run, "fail")
	ok(MiniGames.press_over(_run), "§2: two cracks did not end the sequence (`end_if`)")
	ok(MiniGames.press_finish(_run, FORGE) == "shattered" and not st.has("press"),
		"§2: two cracks did not send the event to its shattered page through `when`")
	# N presses end it, and the choice's page follows.
	_run.event_state = {}
	st = Events.session(_run, FORGE)
	Events.apply(_run, fx)
	st["press"]["then"] = "cooled"
	for i in 5:
		ok(not MiniGames.press_over(_run), "§2: the sequence ended before press %d" % (i + 1))
		MiniGames.press_record(_run, "perfect")
	ok(MiniGames.press_over(_run) and Events.counter_value(_run, "quality") == 5, "§2: five Perfects did not end at Quality 5")
	ok(MiniGames.press_finish(_run, FORGE) == "cooled", "§2: a whole sequence did not go to the choice's page")
	_run.event_state = {}


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_sequence_screen() -> void:
	print("\n§3 — the sequence on the screen")
	_new_run()
	var s := await _open_event(FORGE)
	ok(_press(s, "_choose", "Temper the blade"), "§3: Temper the blade did not press")
	s = await _wait_scene_settled()
	var go := _button_of(s, "_press_start")
	var stop := _button_of(s, "_press_stop")
	ok(go != null and stop != null and s.get("_bar") != null, "§3: the bar, Press and Stop are not on the page")
	ok(Gate.texts(s).has("Strike 1 of 5"), "§3: the page does not say which strike this is")
	if go == null or stop == null:
		return
	go.pressed.emit()
	var bar: Control = s.get("_bar")
	ok(bar.active and stop.disabled and go.disabled, "§3: the bar did not sweep, or Stop stayed open during the sweep")
	ok(is_equal_approx(float(bar.profile["sweep_time"]), MiniGames.sweep_time(MiniGames.press(_run)["cfg"], 0)),
		"§3: the first press does not sweep at the first press's speed")
	bar.press_at(0.5)
	s = await _wait_scene_settled()
	ok(Events.counter_value(_run, "quality") == 1, "§3: a Perfect on the screen did not raise Quality")
	ok(Gate.texts(s).has("So far: Perfect") and Gate.texts(s).has("Strike 2 of 5"),
		"§3: the grade so far and the next strike are not drawn")
	# The press in progress rides the save.
	var was: Dictionary = (_run.event_state as Dictionary).duplicate(true)
	_run.save_run()
	_run.event_state = {}
	ok(bool(_run.load_run()), "§3: the load failed")
	ok(int(MiniGames.press(_run).get("done", -1)) == 1 and String(MiniGames.press(_run).get("then", "")) == "cooled",
		"§3: the sequence in progress came back as %s (was %s)" % [_run.event_state, was])
	_run.pending_event = FORGE
	change_scene_to_file("res://scenes/event.tscn")
	s = await _wait_scene_settled()
	ok(_press(s, "_press_stop", "Stop"), "§3: Stop did not press between strikes")
	s = await _wait_scene_settled()
	ok(String(_run.event_state.get("step", "")) == "cooled" and not (_run.event_state as Dictionary).has("press"),
		"§3: Stop did not go to the next page")
	ok(Gate.texts(s).has(String(Events.step_cfg(FORGE, "cooled")["text"])), "§3: the next page is not drawn")
	# Two Fails shatter.
	_new_run()
	s = await _open_event(FORGE)
	_press(s, "_choose", "Temper the blade")
	s = await _wait_scene_settled()
	for i in 2:
		var g := _button_of(s, "_press_start")
		if g == null:
			break
		g.pressed.emit()
		s.get("_bar").press_at(0.0)
		s = await _wait_scene_settled()
	ok(String(_run.event_state.get("step", "")) == "shattered" and Events.counter_value(_run, "cracks") == 2,
		"§3: two Fails did not shatter the blade (step %s)" % _run.event_state.get("step", ""))
	_run.event_state = {}
	_run.pending_event = ""


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_duel_rules() -> void:
	print("\n§4 — the duel's rules, one turn at a time")
	var k := Duel.kit()
	var strike := int(k["strike_damage"])
	var c := _champ(["guard", "blow", "crushing", "windup", "blow"])
	var s := Duel.start(c, 100.0, 100.0)
	ok(int(s["stamina"]) == int(k["stamina_start"]) and int(s["champ"]) == 80, "§4: the duel does not open as the data says")
	# Strike into a Guard: nothing.
	var a := _turn(c, s, "strike")
	ok(int(a["champ"]) == 80 and int(a["idx"]) == 1, "§4: a Strike went through a Guard")
	# Break the Guard, then Strike for double into the Blow (which lands).
	var b := _turn(c, s, "break")
	ok(bool(b["vuln"]) and int(b["stamina"]) == int(k["stamina_start"]) - 1 + int(k["stamina_regen"]),
		"§4: Break did not shatter the Guard, or did not cost 1")
	var b2 := _turn(c, b, "strike")
	ok(int(b2["champ"]) == 80 - strike * int(k["break_mult"]) and is_equal_approx(float(b2["hero"]), 80.0)
		and not bool(b2["vuln"]), "§4: the turn after a Break was not double damage (or the Blow did not land)")
	# Parry the Blow: nothing lands, the Crushing Blow after it is skipped.
	var p := _turn(c, a, "parry")
	ok(is_equal_approx(float(p["hero"]), 100.0) and bool(p["stagger"]), "§4: Parry did not negate the Blow and Stagger")
	var p2 := _turn(c, p, "strike")
	ok(String(p2["log"]["step"]) == "none" and is_equal_approx(float(p2["hero"]), 100.0) and int(p2["idx"]) == 3
		and int(p2["champ"]) == 80 - strike, "§4: the Staggered champion acted, or its step was not skipped")
	# Parry fails on the Crushing Blow; Guard halves it.
	var c2 := _turn(c, a, "strike")
	var pf := _turn(c, c2, "parry")
	ok(is_equal_approx(float(pf["hero"]), 80.0 - 30.0) and not bool(pf["stagger"]), "§4: Parry did not fail on a Crushing Blow")
	var gd := _turn(c, c2, "guard")
	ok(is_equal_approx(float(gd["hero"]), 80.0 - 15.0), "§4: Guard did not halve the Crushing Blow")
	# Wind-up doubles the next blow.
	var w := _turn(c, gd, "strike")
	ok(bool(w["windup"]), "§4: the Wind-up was not held")
	var w2 := _turn(c, w, "steady")
	ok(is_equal_approx(float(w2["hero"]), float(w["hero"]) - 40.0) and not bool(w2["windup"]),
		"§4: the blow after a Wind-up was not doubled")
	# Steady gains its own figure; a move that cannot be paid changes nothing.
	var low := s.duplicate()
	low["stamina"] = 0
	var st := _turn(c, low, "steady")
	ok(int(st["stamina"]) == int(k["steady_regen"]), "§4: Steady did not gain %d Stamina" % int(k["steady_regen"]))
	var no := _turn(c, low, "parry")
	ok(bool(no["log"]["wasted"]) and int(no["turn"]) == 0 and int(no["stamina"]) == 0 and not Duel.legal(low).has("parry"),
		"§4: a Parry with no Stamina was played")
	# The champion falls before its blow lands; a hero at 0 has lost.
	var last := s.duplicate()
	last["champ"] = strike
	last["idx"] = 1
	var fall := _turn(c, last, "strike")
	ok(String(fall["over"]) == "won" and is_equal_approx(float(fall["hero"]), 100.0),
		"§4: the champion's blow landed on the turn it fell")
	var weak := s.duplicate()
	weak["hero"] = 20.0
	weak["idx"] = 1
	ok(String(_turn(c, weak, "strike")["over"]) == "lost", "§4: a hero brought to 0 did not lose")


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_solver() -> void:
	print("\n§5 — the solver: every champion is fair")
	var n := 0
	for id in Duel.champion_ids():
		var c := Duel.champion(String(id))
		var proof := Duel.prove(c)
		n += 1
		print("    %s: good play wins from more than %d%% health (%d moves); Strike alone needs %s%%" % [
			id, int(proof["win_cost"]), (proof["line"] as Array).size(), str(proof["strike_cost"])])
		ok(bool(proof["fair"]), "§5: %s is not fair: %s" % [id, proof["why"]])
		# The line, replayed through the rules from full health, wins for exactly its cost.
		var s := Duel.start(c, 100.0, 100.0)
		for m in proof["line"]:
			s = Duel.resolve(c, s, String(m))
		ok(String(s["over"]) == "won" and is_equal_approx(100.0 - float(s["hero"]), float(proof["win_cost"])),
			"§5: %s's winning line, replayed, ends %s with %s health" % [id, s["over"], s["hero"]])
		# A hero holding exactly the cost falls on that line.
		var thin := Duel.start(c, float(proof["win_cost"]), 100.0)
		for m in proof["line"]:
			if String(thin["over"]) != "":
				break
			thin = Duel.resolve(c, thin, String(m))
		ok(String(thin["over"]) == "lost", "§5: %s's line won with no health to spare — its cost is not what it says" % id)
		# Strike alone from full health loses.
		var spam := Duel.start(c, 100.0, 100.0)
		for _t in 200:
			if String(spam["over"]) != "":
				break
			spam = Duel.resolve(c, spam, "strike")
		ok(String(spam["over"]) == "lost", "§5: %s falls to Strike repeated from full health" % id)
	print("    CHECKED %d champions" % n)
	ok(n >= 3, "§5: proved %d champions — the data's three are not all read" % n)
	# The proof can fail.
	var soft := Duel.prove(_champ(["blow", "guard"], 30))
	ok(not bool(soft["fair"]) and String(soft["why"]).contains("repeating Strike"),
		"§5: a champion Strike beats was proved fair (%s)" % soft["why"])
	var wall := Duel.prove(_champ(["crushing", "crushing", "crushing"], 400))
	ok(not bool(wall["fair"]) and String(wall["why"]).contains("good play cannot win"),
		"§5: a champion no one can beat was proved fair (%s)" % wall["why"])
	var odd := Duel.prove(_champ(["blow", "fireball"]))
	ok(not bool(odd["fair"]) and String(odd["why"]).contains("fireball"), "§5: a pattern naming no champion move was proved fair")


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_duel_screen() -> void:
	print("\n§6 — the duel on the screen")
	_new_run()
	var s := await _open_event(CAIRN)
	ok(_press(s, "_choose", "Wake the Oakbound Knight"), "§6: Wake the Oakbound Knight did not press")
	s = await _wait_scene_settled()
	var ds := _duel_screen(s)
	ok(ds != null and ds.stage == "pick", "§6: the duel screen did not open on the pick")
	if ds == null:
		return
	var c := Duel.champion("oakbound_knight")
	var tiles := 0
	var stack: Array = [ds]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd.has_meta("duel_step"):
			tiles += 1
		stack.append_array(nd.get_children())
	ok(tiles == (c["pattern"] as Array).size(), "§6: the pick shows %d pattern steps, not the whole loop" % tiles)
	ok(Gate.bound_buttons(ds, "_pick").size() == MiniGames.duel_candidates(_run).size()
		and Gate.bound_buttons(ds, "_walk_away").size() == 1, "§6: the pick is not one button a living hero and a walk-away")
	# Send the first hero at full health and play the solver's line through the screen.
	var m: Dictionary = _run.party[0]
	m["hp"] = int(m["max_hp"])
	(Gate.bound_buttons(ds, "_pick")[0] as Button).pressed.emit()
	await Gate.frames(self, 2)
	ok(ds.stage == "duel" and ds.hero == 0, "§6: sending the first hero did not start the duel")
	ok(Gate.bound_buttons(ds, "choose").size() == 5, "§6: the duel does not show the five moves")
	var line: Array = Duel.cheapest_win(c, ds.state)["line"]
	for mv in line:
		ds.choose(String(mv))
	await Gate.frames(self, 2)
	ok(ds.stage == "end" and String(ds.state["over"]) == "won", "§6: the solver's line through the screen did not win")
	var left: int = int(ceil(float(ds.state["hero"])))
	ok(_press(ds, "_continue", "Continue"), "§6: Continue did not press")
	s = await _wait_scene_settled()
	ok(String(_run.event_state.get("step", "")) == "won" and int(m["hp"]) == left
		and String(_run.event_state["duel_result"]["outcome"]) == "won",
		"§6: the win did not come back to the win page with %d health (step %s, hp %d)" % [
			left, _run.event_state.get("step", ""), int(m["hp"])])
	ok(_duel_screen(s) == null, "§6: the duel screen stayed up after the duel")
	# A loss: the second hero sent low, Strike alone.
	_new_run()
	s = await _open_event(CAIRN)
	_press(s, "_choose", "Wake the Bloodied Worgen")
	s = await _wait_scene_settled()
	ds = _duel_screen(s)
	var h: Dictionary = _run.party[1]
	h["hp"] = maxi(int(int(h["max_hp"]) * 0.3), 1)
	var wounds: int = _run.wounds_of(h).size()
	(Gate.bound_buttons(ds, "_pick")[1] as Button).pressed.emit()
	await Gate.frames(self, 2)
	for _t in 100:
		if ds.stage != "duel":
			break
		ds.choose("strike")
	_press(ds, "_continue", "Continue")
	s = await _wait_scene_settled()
	ok(String(_run.event_state.get("step", "")) == "lost" and int(h["hp"]) == 1
		and _run.wounds_of(h).size() == wounds + 1, "§6: a loss did not leave the hero at 1 health with one wound more")
	# A walk-away changes nothing and ends the event (the demo names no decline page).
	_new_run()
	var hp0: Array = _run.party.map(func(x): return int(x["hp"]))
	s = await _open_event(CAIRN)
	_press(s, "_choose", "Wake whichever ghost answers")
	s = await _wait_scene_settled()
	ds = _duel_screen(s)
	ok(ds != null and Duel.champion_ids().has(ds.champ_id), "§6: a random champion was not drawn from the data")
	if ds != null:
		_press(ds, "_walk_away", "Walk away")
	s = await _wait_scene_settled()
	ok(String(_run.pending_event) == "" and _run.party.map(func(x): return int(x["hp"])) == hp0,
		"§6: walking away did not end the event untouched")
	_run.event_state = {}
	_run.pending_event = ""


# ── §6b ──────────────────────────────────────────────────────────────────────

# Save, forget, load, and open the event again: what a closed window and a resume do.
func _quit_and_resume() -> Node:
	_run.save_run()
	_run.event_state = {}
	_run.pending_event = ""
	ok(bool(_run.load_run()), "§6b: the load failed")
	_run.pending_event = CAIRN
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	return await _wait_scene_settled()


func _s6b_duel_quit() -> void:
	print("\n§6b — a quit mid-duel is a loss")
	# A quit at the pick, before anyone is sent: the pick again, nobody hurt.
	_new_run()
	var s := await _open_event(CAIRN)
	_press(s, "_choose", "Wake the Oakbound Knight")
	s = await _wait_scene_settled()
	var hp0: Array = _run.party.map(func(x): return int(x["hp"]))
	s = await _quit_and_resume()
	var ds := _duel_screen(s)
	ok(ds != null and ds.stage == "pick" and _run.party.map(func(x): return int(x["hp"])) == hp0,
		"§6b: a quit at the pick did not reopen the pick untouched")
	if ds == null:
		return
	# A quit mid-duel, the hero at full health and a turn played: a loss.
	var m: Dictionary = _run.party[0]
	m["hp"] = int(m["max_hp"])
	var wounds: int = _run.wounds_of(m).size()
	(Gate.bound_buttons(ds, "_pick")[0] as Button).pressed.emit()
	await Gate.frames(self, 2)
	ds.choose("guard")
	ok(ds.stage == "duel" and int(MiniGames.duel(_run).get("hero", -1)) == 0,
		"§6b: sending the hero did not save who was sent (%s)" % [MiniGames.duel(_run)])
	s = await _quit_and_resume()
	var back: Dictionary = _run.party[0]
	ok(_duel_screen(s) == null, "§6b: the duel screen reopened after a quit mid-duel")
	ok(String(_run.event_state.get("step", "")) == "lost" and int(back["hp"]) == 1
		and _run.wounds_of(back).size() == wounds + 1
		and String((_run.event_state.get("duel_result", {}) as Dictionary).get("outcome", "")) == "lost",
		"§6b: a quit mid-duel did not leave the hero at 1 health with one wound more on the loss page (step %s, hp %d, wounds %d of %d)" % [
			_run.event_state.get("step", ""), int(back["hp"]), _run.wounds_of(back).size(), wounds + 1])
	ok(Gate.texts(s).any(func(t): return String(t).begins_with("The duel was left mid-fight, and is lost.\n")),
		"§6b: the loss page does not say the duel was left")
	# A quit at the end screen after a win keeps the win.
	_new_run()
	s = await _open_event(CAIRN)
	_press(s, "_choose", "Wake the Oakbound Knight")
	s = await _wait_scene_settled()
	ds = _duel_screen(s)
	m = _run.party[0]
	m["hp"] = int(m["max_hp"])
	(Gate.bound_buttons(ds, "_pick")[0] as Button).pressed.emit()
	await Gate.frames(self, 2)
	for mv in Duel.cheapest_win(Duel.champion("oakbound_knight"), ds.state)["line"]:
		ds.choose(String(mv))
	var left: int = int(ceil(float(ds.state["hero"])))
	ok(ds.stage == "end" and String(ds.state["over"]) == "won", "§6b: the solver's line did not reach the end screen")
	s = await _quit_and_resume()
	ok(String(_run.event_state.get("step", "")) == "won" and int(_run.party[0]["hp"]) == left,
		"§6b: a quit at the end screen did not keep the win (step %s, hp %d of %d)" % [
			_run.event_state.get("step", ""), int(_run.party[0]["hp"]), left])
	_run.event_state = {}
	_run.pending_event = ""


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_bot() -> void:
	print("\n§7 — the bot plays both demos")
	_new_run()
	RunSim._play_event(_run, FORGE)
	ok((_run.event_state as Dictionary).is_empty(), "§7: the bot left the Forge demo in progress")
	_new_run()
	RunSim._play_event(_run, CAIRN)
	ok((_run.event_state as Dictionary).is_empty(), "§7: the bot left the duel demo in progress")
	var hurt := false
	for m in _run.party:
		hurt = hurt or int(m["hp"]) < int(m["max_hp"]) or not _run.wounds_of(m).is_empty()
	ok(hurt, "§7: the bot's duel touched no hero — it did not play the duel")


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_the_players_files() -> void:
	print("\n§8 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]),
			"§8: %s is not as this gate found it" % p)
