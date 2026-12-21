# THE FORGE-BELL (feat/event-forge-bell): Event 1 of the event designs, on the event engine and the timing-bar sequence.
#
# What this gate asserts, section by section (`scripts/events.gd`'s header is the data's reference, `scripts/minigames.gd`
# the sequence's):
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE DATA IS THE DESIGN's: a real event (drawn, any zone, never a test), five strikes on the battle bar's own
#       windows, each strike faster than the last; a Perfect adds Quality, a Good does nothing, a Fail cracks; two cracks
#       end the sequence and shatter the blade; each Quality is +3% Attack for the run (the take-up choice, Quality 1 to
#       5, is +3% to +15%); the shatter is -5% Attack until the end of the zone; a walk-away is open.
#   §2  THE HERO PICK: the first page draws one temper button per living hero, by name, and none for a fallen hero;
#       taking one picks that hero, and the target "picked" and the condition picked_class read the pick.
#   §3  THE RULES, played through the sequence's own door (`MiniGames.press_record`): Quality earned and kept on a stop;
#       the reward on the picked hero alone; five Perfects for +15%; two Fails shatter (Quality lost, -5% until the zone
#       ends, the run's Attack untouched); a Warrior's first crack is ignored and said, his second and third shatter.
#   §4  THE SHIFTS IN THE FIGHT: a hero spawned with the zone-long shift carries it while the run stands in that zone and
#       not in the next; the run-long boon stacks with it.
#   §5  ON THE SCREEN, through the map's debug door (Test a node > The Forge-Bell): the hero buttons, the bar, a Perfect
#       drawn, the strike in progress through the save, Stop to the cooled page, the take-up button saying its figure,
#       and the Attack on the hero.
#   §6  THE BOT plays the event through `RunSim._play_event`: it leaves no event in progress and moves no Attack.
#   §7  The player's files are as this gate found them.
#
# What it cannot assert: how the heat feels under a real hand (the sweep times are the designer's to tune in play).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const MiniGames := preload("res://scripts/minigames.gd")
const PressBar := preload("res://scripts/press_bar.gd")
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const FORGE := "forge_bell"
const SCRATCH_PROFILE := "user://forge_bell_profile.json"
const SCRATCH_RELICS := "user://forge_bell_relics.json"

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_forge_bell — The Forge-Bell: the hero pick, five strikes, Quality, cracks and the shatter")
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
	_s1_data()
	_s2_pick()
	_s3_rules()
	await _s4_fight()
	await _s5_screen()
	_s6_bot()
	_s7_the_players_files()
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
	_run.pending_event = FORGE
	_run.event_state = {}


func _cfg() -> Dictionary:
	return Events.config(FORGE)


# The first page's choices as the party sees them, the temper buttons first.
func _choices() -> Array:
	Events.session(_run, FORGE)
	return Events.page_choices(_run, Events.step_cfg(FORGE, ""))


# Take the first page's temper choice for line-up seat `seat`, as the screen's `_choose` applies it. The lines it said.
func _temper(seat: int) -> PackedStringArray:
	var lines := PackedStringArray()
	for c in _choices():
		var fx: Array = (c as Dictionary).get("effects", [])
		if not fx.is_empty() and String(fx[0].get("effect", "")) == "pick_hero" and int(fx[0].get("index", -1)) == seat:
			for e in Events.choice_now(_run, c).get("effects", []):
				var ln := Events.apply(_run, e)
				if ln != "":
					lines.append(ln)
			var st := Events.session(_run, FORGE)
			if st.has("press"):
				st["press"]["then"] = Events.next_step(_run, FORGE, c)
			return lines
	return lines


func _strikes(grades: Array) -> PackedStringArray:
	var lines := PackedStringArray()
	for g in grades:
		if MiniGames.press_over(_run):
			break
		lines.append_array(MiniGames.press_record(_run, String(g)))
	return lines


# The sequence ends (over, or stopped); the page it goes to is the event's page now.
func _finish() -> String:
	var nxt := MiniGames.press_finish(_run, FORGE)
	Events.session(_run, FORGE)["step"] = nxt
	return nxt


# The take-up choice on the cooled page, as the party reads it, and applied.
func _take_up() -> Dictionary:
	var c: Dictionary = Events.reveal_choice(_run, (Events.step_cfg(FORGE, "cooled")["choices"] as Array)[0])
	for e in Events.choice_now(_run, c).get("effects", []):
		Events.apply(_run, e)
	return c


func _atk(seat: int) -> float:
	return float(_run.party[seat].get("event_attack_pct", 0.0))


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the data is the design's")
	var cfg := _cfg()
	ok(Events.ids().has(FORGE) and not Events.is_test(FORGE) and not bool(cfg.get("scheduled_only", false)),
		"§1: The Forge-Bell is not a drawable event of data/events.json")
	ok((cfg.get("requires", {}) as Dictionary).is_empty(), "§1: the Forge-Bell is unlocked (any zone, any stage) but carries a requirement")
	var temper: Dictionary = {}
	var walk: Dictionary = {}
	for c in cfg.get("choices", []):
		if bool((c as Dictionary).get("each_hero", false)):
			temper = c
		elif (c as Dictionary).get("effects", []).is_empty() and not (c as Dictionary).has("next"):
			walk = c
	ok(not temper.is_empty() and not walk.is_empty(), "§1: the first page has no temper-per-hero choice, or no walk-away")
	var seq: Dictionary = {}
	for e in temper.get("effects", []):
		if String(e.get("effect", "")) == "press_sequence":
			seq = e
	ok(int(seq.get("presses", 0)) == 5, "§1: the sequence is not five strikes (%s)" % seq.get("presses", "none"))
	ok(not seq.has("profile"), "§1: the sequence overrides the battle bar's windows (the design: the existing timing bar)")
	var faster := true
	for k in range(1, 5):
		faster = faster and MiniGames.sweep_time(seq, k) < MiniGames.sweep_time(seq, k - 1)
	ok(faster, "§1: a strike does not sweep faster than the one before it (the heat)")
	ok(MiniGames.sweep_time(seq, 0) >= float(PressBar.battle_profile()["sweep_time"]) * 0.999,
		"§1: strike 1 sweeps faster than the battle's own bar — it is meant to be gentle")
	var perfect: Array = seq.get("on_perfect", [])
	ok(perfect.size() == 1 and String(perfect[0].get("name", "")) == "quality" and int(perfect[0].get("amount", 0)) == 1,
		"§1: a Perfect does not add one Quality")
	ok((seq.get("on_good", []) as Array).is_empty(), "§1: a Good does something — the design: no gain, no harm")
	ok(int(((seq.get("end_if", {}) as Dictionary).get("counter_min", {}) as Dictionary).get("cracks", 0)) == 2,
		"§1: the sequence does not end at two cracks")
	var shatter_when := false
	for w in cfg.get("when", []):
		if int(((w as Dictionary).get("requires", {}).get("counter_min", {}) as Dictionary).get("cracks", 0)) == 2 \
				and String((w as Dictionary).get("next", "")) == "shattered":
			shatter_when = true
	ok(shatter_when, "§1: two cracks do not send the event to the shattered page")
	var penalty: Dictionary = {}
	for e in seq.get("on_fail", []):
		if String(e.get("effect", "")) == "attack_pct":
			penalty = e
	ok(is_equal_approx(float(penalty.get("amount", 0.0)), -0.05) and String(penalty.get("until", "")) == "zone"
		and String(penalty.get("target", "")) == "picked",
		"§1: the shatter is not -5%% Attack on the picked hero until the end of the zone (%s)" % penalty)
	# The take-up choice, read at each Quality: +3% each, on the picked hero, for the run.
	var take: Dictionary = (Events.step_cfg(FORGE, "cooled").get("choices", []) as Array)[0]
	var by_q := {}
	for v in take.get("effects_if", []):
		var q := int(((v as Dictionary).get("requires", {}).get("counter_min", {}) as Dictionary).get("quality", 0))
		var val: Array = (v as Dictionary).get("value", [])
		if val.size() == 1 and String(val[0].get("effect", "")) == "attack_pct" and String(val[0].get("target", "")) == "picked" \
				and not (val[0] as Dictionary).has("until"):
			by_q[q] = float(val[0].get("amount", 0.0))
	var steps_right := by_q.size() == 5
	for q2 in range(1, 6):
		steps_right = steps_right and is_equal_approx(float(by_q.get(q2, 0.0)), 0.03 * q2)
	ok(steps_right, "§1: Quality 1 to 5 is not +3%% to +15%% Attack for the run (%s)" % by_q)
	ok((take.get("effects", []) as Array).is_empty(), "§1: the take-up choice gives something at Quality 0")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_pick() -> void:
	print("\n§2 — the hero pick")
	_new_run()
	var cs := _choices()
	var tempers: Array = cs.filter(func(c): return not (c as Dictionary).get("effects", []).is_empty())
	ok(tempers.size() == _run.party.size(), "§2: %d temper buttons for %d heroes" % [tempers.size(), _run.party.size()])
	var named := true
	for i in tempers.size():
		named = named and String(tempers[i]["label"]).contains(String(_run.nameplate(_run.party[i]))) \
			and not String(tempers[i]["label"]).contains("{hero}")
	ok(named, "§2: a temper button does not name its hero")
	ok(cs.size() == tempers.size() + 1, "§2: the walk-away is not drawn beside the temper buttons")
	_run.party[2]["hp"] = 0
	var cs2 := _choices()
	var seats: Array = []
	for c in cs2:
		var fx: Array = (c as Dictionary).get("effects", [])
		if not fx.is_empty():
			seats.append(int(fx[0].get("index", -1)))
	ok(seats == [0, 1, 3], "§2: a fallen hero is offered, or a standing one is not (seats %s)" % [seats])
	_run.party[2]["hp"] = _run.party[2]["max_hp"]
	_temper(1)
	ok(int(Events.session(_run, FORGE).get("hero", -1)) == 1 and Events.picked_hero(_run) == _run.party[1],
		"§2: taking the Mage's button did not pick the Mage")
	ok(Events._targets(_run, {"target": "picked"}) == [_run.party[1]], "§2: the target \"picked\" does not name the picked hero")
	ok(Events.failed_reason(_run, {"picked_class": ["mage"]}) == "" and Events.failed_reason(_run, {"picked_class": ["warrior"]}) != "",
		"§2: picked_class does not read the picked hero's class")
	ok(MiniGames.press(_run).size() > 0, "§2: taking a hero did not put the bar up")


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_rules() -> void:
	print("\n§3 — the rules")
	# Two Perfects and a Good, then a stop: Quality 2, kept; +6% on the Mage alone.
	_new_run()
	_temper(1)
	_strikes(["perfect", "good", "perfect"])
	ok(Events.counter_value(_run, "quality") == 2 and Events.counter_value(_run, "cracks") == 0,
		"§3: Perfect, Good, Perfect is not Quality 2 and no crack")
	ok(not MiniGames.press_over(_run), "§3: the sequence ended after three strikes")
	ok(_finish() == "cooled", "§3: a stop does not go to the cooled page")
	var c := _take_up()
	ok(String(c["label"]).contains("+6% Attack"), "§3: the take-up button does not say +6%% (%s)" % c["label"])
	ok(is_equal_approx(_atk(1), 0.06) and _atk(0) == 0.0 and _atk(2) == 0.0 and _atk(3) == 0.0,
		"§3: Quality 2 did not give the Mage alone +6%% Attack (%s)" % [[_atk(0), _atk(1), _atk(2), _atk(3)]])
	# Five Perfects: the sequence is over at five, +15%.
	_new_run()
	_temper(3)
	_strikes(["perfect", "perfect", "perfect", "perfect", "perfect", "perfect"])
	ok(int(MiniGames.press(_run).get("done", 0)) == 5 and MiniGames.press_over(_run), "§3: the sequence did not end at five strikes")
	ok(_finish() == "cooled", "§3: five strikes do not go to the cooled page")
	_take_up()
	ok(is_equal_approx(_atk(3), 0.15), "§3: five Perfects did not give +15%% Attack (%s)" % _atk(3))
	# Two Fails on the Mage: shattered, Quality lost, -5% until the zone ends, the run's Attack untouched.
	_new_run()
	_temper(1)
	_strikes(["perfect", "fail"])
	ok(not MiniGames.press_over(_run) and Events.counter_value(_run, "cracks") == 1, "§3: one Fail on a Mage did not crack the blade once")
	var lines := _strikes(["fail"])
	ok(MiniGames.press_over(_run), "§3: the second crack did not end the sequence")
	ok(_finish() == "shattered", "§3: two cracks did not go to the shattered page")
	ok(Events.counter_value(_run, "quality") == 0, "§3: the shatter did not lose the Quality")
	ok(is_equal_approx(Events.zone_attack_pct(_run, _run.party[1]), -0.05) and _atk(1) == 0.0,
		"§3: the shatter is not -5%% until the zone ends on the Mage (zone %s, run %s)" % [
			Events.zone_attack_pct(_run, _run.party[1]), _atk(1)])
	ok(Events.zone_attack_pct(_run, _run.party[0]) == 0.0, "§3: the shatter touched a hero not picked")
	ok("\n".join(lines).contains("until the end of the zone"), "§3: the shatter's line does not say how long it lasts")
	_run.zone_idx += 1
	ok(Events.zone_attack_pct(_run, _run.party[1]) == 0.0, "§3: the shatter outlived its zone")
	_run.zone_idx -= 1
	# A Warrior: his first crack is ignored and said; his second and third shatter.
	_new_run()
	_temper(0)
	var w1 := _strikes(["fail"])
	ok(Events.counter_value(_run, "cracks") == 0 and "\n".join(w1).contains("Warrior knows the steel"),
		"§3: a Warrior's first crack was not ignored, or not said (%s)" % "\n".join(w1))
	_strikes(["fail"])
	ok(Events.counter_value(_run, "cracks") == 1 and not MiniGames.press_over(_run), "§3: a Warrior's second Fail is not his first crack")
	_strikes(["fail"])
	ok(MiniGames.press_over(_run) and _finish() == "shattered", "§3: a Warrior's third Fail did not shatter")
	ok(is_equal_approx(Events.zone_attack_pct(_run, _run.party[0]), -0.05), "§3: the Warrior's shatter is not -5%")
	# A Warrior's ignored crack still leaves Quality to earn: Fail, then four Perfects, is +12%.
	_new_run()
	_temper(0)
	_strikes(["fail", "perfect", "perfect", "perfect", "perfect"])
	ok(_finish() == "cooled", "§3: a Warrior with one ignored crack did not reach the cooled page")
	_take_up()
	ok(is_equal_approx(_atk(0), 0.12), "§3: Fail then four Perfects on a Warrior is not +12%% (%s)" % _atk(0))
	_run.event_state = {}
	_run.pending_event = ""


# ── §4 ───────────────────────────────────────────────────────────────────────

func _hero_attack(scene: Node, seat: int) -> int:
	return int((scene.get("heroes") as Array)[seat].attack)


func _s4_fight() -> void:
	print("\n§4 — the shifts in the fight")
	var specs := ["warden", "pyromancer", "holy", "beastmaster"]
	var plain: Node = await Gate.spawn(self, specs)
	var base := _hero_attack(plain, 1)
	plain.queue_free()
	await Gate.frames(self, 2)
	var shifted: Node = await Gate.spawn(self, specs, {"party": {1: {"event_attack_zone": {"zone": 0, "pct": -0.05}}}})
	ok(_hero_attack(shifted, 1) == int(round(base * 0.95)), "§4: a hero with the zone's -5%% spawned at %d, not %d" % [
		_hero_attack(shifted, 1), int(round(base * 0.95))])
	shifted.queue_free()
	await Gate.frames(self, 2)
	var gone: Node = await Gate.spawn(self, specs, {"party": {1: {"event_attack_zone": {"zone": 1, "pct": -0.05}}}})
	ok(_hero_attack(gone, 1) == base, "§4: a shift laid in another zone still bit (%d, not %d)" % [_hero_attack(gone, 1), base])
	gone.queue_free()
	await Gate.frames(self, 2)
	var both: Node = await Gate.spawn(self, specs, {"party": {1: {"event_attack_zone": {"zone": 0, "pct": -0.05},
		"event_attack_pct": 0.15}}})
	ok(_hero_attack(both, 1) == int(round(base * 1.10)), "§4: +15%% for the run and -5%% for the zone spawned at %d, not %d" % [
		_hero_attack(both, 1), int(round(base * 1.10))])
	both.queue_free()
	await Gate.frames(self, 2)


# ── §5 ───────────────────────────────────────────────────────────────────────

func _press(scene: Node, method: String, prefix: String) -> bool:
	for b in Gate.bound_buttons(scene, method):
		if (b as Button).text.begins_with(prefix) and not (b as Button).disabled:
			(b as Button).pressed.emit()
			return true
	return false


func _button_of(scene: Node, method: String) -> Button:
	var found: Array = Gate.bound_buttons(scene, method)
	return found[0] if not found.is_empty() else null


func _settled() -> Node:
	await Gate.frames(self, 3)
	return current_scene


func _s5_screen() -> void:
	print("\n§5 — on the screen, through the debug door")
	_new_run()
	_run.pending_event = ""
	change_scene_to_file("res://scenes/map.tscn")
	var s := await _settled()
	ok(s != null and s.has_method("_on_burger"), "§5: the map did not open")
	if s == null or not s.has_method("_on_burger"):
		return
	ok(s.call("_debug_action_name", 30) == "Test a node: event The Forge-Bell", "§5: the debug menu's item 30 is not the Forge-Bell")
	s.call("_on_burger", 30)
	s = await _settled()
	ok(_run.pending_event == FORGE and Gate.scene_name(self) == "Event", "§5: Test a node > The Forge-Bell did not open the event")
	var who := String(_run.nameplate(_run.party[2]))
	var tempers := Gate.bound_buttons(s, "_choose").filter(func(b): return (b as Button).text.begins_with("Temper"))
	ok(tempers.size() == 4, "§5: %d temper buttons on the page, not 4" % tempers.size())
	ok(_press(s, "_choose", "Temper the %s" % who), "§5: the Cleric's temper button did not press")
	s = await _settled()
	var go := _button_of(s, "_press_start")
	ok(go != null and s.get("_bar") != null and Gate.texts(s).has("Strike 1 of 5"), "§5: the bar is not up on strike 1")
	if go == null:
		return
	go.pressed.emit()
	(s.get("_bar") as Control).press_at(0.5)
	s = await _settled()
	ok(Events.counter_value(_run, "quality") == 1 and Gate.texts(s).has("Strike 2 of 5"), "§5: a Perfect was not drawn")
	_run.save_run()
	_run.event_state = {}
	ok(bool(_run.load_run()) and int(MiniGames.press(_run).get("done", -1)) == 1 and int(_run.event_state.get("hero", -1)) == 2,
		"§5: the strike in progress, or the pick, did not ride the save (%s)" % _run.event_state)
	_run.pending_event = FORGE
	change_scene_to_file("res://scenes/event.tscn")
	s = await _settled()
	ok(_press(s, "_press_stop", "Stop"), "§5: Stop did not press between strikes")
	s = await _settled()
	ok(String(_run.event_state.get("step", "")) == "cooled", "§5: Stop did not go to the cooled page")
	ok(_press(s, "_choose", "Take up the blade (+3% Attack for the run)"), "§5: the take-up button does not say +3%")
	await _settled()
	ok(is_equal_approx(_atk(2), 0.03) and _run.pending_event == "", "§5: the Cleric did not leave with +3%% Attack (%s)" % _atk(2))
	_run.event_state = {}
	_run.pending_event = ""


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_bot() -> void:
	print("\n§6 — the bot")
	_new_run()
	RunSim._play_event(_run, FORGE)
	ok((_run.event_state as Dictionary).is_empty(), "§6: the bot left the Forge-Bell in progress")
	var moved := false
	for m in _run.party:
		moved = moved or float(m.get("event_attack_pct", 0.0)) != 0.0 or m.has("event_attack_zone")
	ok(not moved, "§6: the bot's Good strikes moved a hero's Attack")
	_run.pending_event = ""


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_the_players_files() -> void:
	print("\n§7 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]),
			"§7: %s is not as this gate found it" % p)
