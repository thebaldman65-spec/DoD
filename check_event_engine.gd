# THE EVENT ENGINE (feat/event-engine): events built from data alone — pages, counters, run flags, returning events, text a
# condition reveals, and a fight a choice starts — and the test event that uses every one of them.
#
# What this gate asserts, section by section (`scripts/events.gd`'s header is the data's reference):
#
#   §0  This process writes the harness save, never the player's.
#   §1  EVERY AUTHORED EVENT NOT BUILT ON THE ENGINE READS AS IT DID: its first page is the event, it opens with no counters and draws no counters line,
#       its text and every choice are its own (a choice is the same dictionary, never a copy), and no choice turns a page.
#   §2  A TEST EVENT IS NEVER DRAWN: the test events resolve, are marked test, are not in `Events.ids()`, and 400 draws find
#       neither.
#   §3  THE DEMO ON THE SCREEN: the counters line, the clue a Beastmaster reveals, a choice that flags and stays on its page,
#       the outcome drawn above the page, a choice a flag greys with its reason, a page turn, the full text a flag reveals,
#       and the node pick — up alone, it schedules the event on the node picked, then the event ends.
#   §4  THE SAVE: the save is written at `Run.SAVE_VERSION` and brings back the flags, the returning events, the ones due, the
#       event in progress (its page and counters) and the event a fight interrupted, and the resume reopens the event; a
#       save from before the engine loads with none of them.
#   §5  RETURNING EVENTS: after N map steps, at the last column before the boss, an event's own requirement checked when it
#       comes due, `unflag`, and a picked node on a branch the party left is dropped.
#   §6  COUNTERS: a counter running out turns the page whatever was chosen, a page with no way out of the event cannot end
#       it, min and max hold, and a counter condition says why it fails.
#   §7  A FIGHT FROM A CHOICE: a named elite is the encounter, the event waits and the run resumes into the fight (no
#       bargain), the event comes back only after the win, on its page with its counters; the zone's group through the
#       screen leaves the event for the fight; a new run carries no interrupted event.
#   §8  THE BOT plays the demo page by page through `RunSim._play_event` and ends the event or hands it to a fight.
#   §9  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: how the pages read to a player, and the map screen's own
# arrival hook (the map calls `Run.arm_due_event`, which §5 and §7 drive; the scene is not opened here).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const SEATS := ["warrior", "mage", "cleric", "hunter"]
# One engine a seat; the Hunter's is the Beastmaster's, whose clue §3 reads.
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const DEMO := "test_engine_demo"
const BACK := "test_engine_demo_return"
const SCRATCH_PROFILE := "user://event_engine_profile.json"
const SCRATCH_RELICS := "user://event_engine_relics.json"

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_event_engine — events built from data alone")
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
	_s1_legacy()
	_s2_never_drawn()
	await _s3_screen()
	_s4_save()
	_s5_returning()
	_s6_counters()
	await _s7_fight()
	_s8_bot()
	_s9_the_players_files()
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


func _walk_to(slot: int) -> void:
	while _run.slot_idx < slot:
		var reach: Array = _run.reachable()
		_run.advance(int(reach[0]))


func _press(scene: Node, method: String, prefix: String) -> bool:
	for b in Gate.bound_buttons(scene, method):
		if (b as Button).text.begins_with(prefix) and not (b as Button).disabled:
			(b as Button).pressed.emit()
			return true
	return false


func _shows(scene: Node, text: String) -> bool:
	return Gate.texts(scene).has(text)


func _open_event(id: String) -> Node:
	_run.pending_event = id
	_run.event_state = {}
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	return current_scene


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_legacy() -> void:
	print("\n§1 — every authored event reads as it did")
	_new_run()
	var n := 0
	var engine_events := 0
	for id in Events.ids():
		var cfg := Events.config(String(id))
		# feat/event-caravan — an authored event built ON the engine (pages, counters or a deal: the Ice-Locked Caravan)
		# is not one that must read as it did; its own gate holds it (`check_event_caravan`).
		# THE STRANGER'S THREAD — and a returning event (`scheduled_only`), which reads the run's flags.
		if cfg.has("steps") or cfg.has("counters") or cfg.has("deal") or bool(cfg.get("scheduled_only", false)):
			engine_events += 1
			continue
		ok(Events.step_cfg(String(id), "") == cfg, "§1: %s's first page is not the event" % id)
		var st := Events.session(_run, String(id))
		ok(String(st["step"]) == "" and (st["counters"] as Dictionary).is_empty(),
			"§1: %s opens on a page or with counters" % id)
		ok(Events.counters_line(_run) == "", "§1: %s draws a counters line" % id)
		ok(Events.reveal(_run, cfg, "text") == String(cfg.get("text", "")), "§1: %s's text is not its own" % id)
		for c in cfg.get("choices", []):
			n += 1
			ok(is_same(Events.reveal_choice(_run, c), c), "§1: a choice of %s was copied" % id)
			ok(Events.next_step(_run, String(id), c) == "", "§1: a choice of %s turns a page" % id)
		_run.event_state = {}
	print("    CHECKED %d events, %d choices (%d authored on the engine, held by their own gate)" % [
		Events.ids().size() - engine_events, n, engine_events])
	ok(Events.ids().size() > 0 and n > 0, "§1: read no authored event — the sweep is matching nothing")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_never_drawn() -> void:
	print("\n§2 — a test event is never drawn")
	_new_run()
	ok(not Events.ids().has(DEMO) and not Events.ids().has(BACK), "§2: a test event is in Events.ids()")
	ok(Events.exists(DEMO) and Events.exists(BACK) and Events.is_test(DEMO) and Events.is_test(BACK),
		"§2: the test events do not resolve, or are not marked test")
	var drawn := {}
	for i in 400:
		drawn[Events.pick(_run)] = true
	ok(not drawn.has(DEMO) and not drawn.has(BACK), "§2: a test event was drawn")
	print("    400 draws, %d distinct ids" % drawn.size())
	ok(drawn.size() > 1, "§2: the draws found %d id — the draw is not drawing" % drawn.size())


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_screen() -> void:
	print("\n§3 — the demo on the screen: pages, counters, flags, revealed text, a node pick")
	_new_run()
	_run.slot_idx = 4
	_run.node_idx = 0
	var s := await _open_event(DEMO)
	ok(_shows(s, "Breath: 3   ·   Tide rises in: 4"), "§3: the counters line is not drawn (or a hidden counter shows)")
	var shore := Events.step_cfg(DEMO, "shore")
	ok(_shows(s, String(shore["text_if"][1]["text"])), "§3: the Beastmaster's clue is not the page's text")
	ok(_press(s, "_choose", "Read the carvings"), "§3: Read the carvings did not press")
	await Gate.frames(self, 3)
	s = current_scene
	ok(Events.run_flag(_run, "test_bell_read") and String(_run.event_state["step"]) == "shore"
		and Events.counter_value(_run, "tide") == 3, "§3: reading did not flag, stay on its page and move the tide")
	ok(_shows(s, "The carvings say the bell answers whoever rings it.\nTide rises in: 3"),
		"§3: the last outcome is not drawn above the page")
	var greyed := false
	var every: Array = []
	Gate.buttons(s, every)
	for b in every:
		if (b as Button).text.begins_with("Read the carvings"):
			greyed = (b as Button).disabled and (b as Button).tooltip_text == "The carvings are read."
	ok(greyed, "§3: a flag the choice excludes did not grey it with its reason")
	ok(_press(s, "_choose", "Dive toward the bell"), "§3: Dive did not press")
	await Gate.frames(self, 3)
	s = current_scene
	ok(String(_run.event_state["step"]) == "bell" and Events.counter_value(_run, "breath") == 2
		and Events.counter_value(_run, "dives") == 1, "§3: the dive did not reach the bell's page")
	ok(_shows(s, String(Events.step_cfg(DEMO, "bell")["text_if"][0]["text"])), "§3: the flag did not reveal the bell's full text")
	ok(_shows(s, "Breath: 2   ·   Tide rises in: 2"), "§3: the counters line did not move")
	ok(_press(s, "_choose", "Ring it and choose"), "§3: Ring-and-choose did not press")
	await Gate.frames(self, 3)
	s = current_scene
	var picks := Gate.bound_buttons(s, "_pick_node")
	ok(not picks.is_empty() and Gate.bound_buttons(s, "_choose").is_empty(),
		"§3: the node pick is not up alone (%d picks)" % picks.size())
	if picks.is_empty():
		return
	var args: Array = Gate.bound_args(picks[picks.size() - 1], "_pick_node")
	(picks[picks.size() - 1] as Button).pressed.emit()
	await Gate.frames(self, 3)
	var sched: Array = _run.scheduled_events
	ok(sched.size() == 1 and int(sched[0]["slot"]) == int(args[1]) and int(sched[0]["node"]) == int(args[2])
		and String(sched[0]["event"]) == BACK, "§3: the pick scheduled %s" % [sched])
	ok(_run.pending_event == "" and (_run.event_state as Dictionary).is_empty(), "§3: the event did not end after the pick")
	ok(Gate.bound_buttons(current_scene, "_leave").size() == 1, "§3: no way off the screen after the pick")


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_save() -> void:
	print("\n§4 — the save carries the flags, the returning events and the event in progress")
	_new_run()
	_run.pending_event = DEMO
	var st := Events.session(_run, DEMO)
	st["step"] = "bell"
	Events.apply(_run, {"effect": "counter", "name": "breath", "amount": -2})
	Events.apply(_run, {"effect": "flag", "name": "test_bell_read"})
	_run.schedule_event({"event": BACK, "steps": 3})
	_run.events_due = [BACK]
	_run.event_fight = {"id": DEMO, "step": "after_fight", "counters": {"breath": 1}}
	_run.save_run()
	var f := FileAccess.open(_run.save_path, FileAccess.READ)
	var data: Dictionary = f.get_var(true)
	f.close()
	ok(int(data.get("version", -1)) == int(_run.SAVE_VERSION), "§4: the save is not written at Run.SAVE_VERSION")
	_run.run_flags = {}
	_run.scheduled_events = []
	_run.events_due = []
	_run.event_state = {}
	_run.event_fight = {}
	_run.pending_event = ""
	ok(bool(_run.load_run()), "§4: the load failed")
	ok(Events.run_flag(_run, "test_bell_read"), "§4: the flag did not come back")
	ok(_run.scheduled_events.size() == 1 and String(_run.scheduled_events[0]["event"]) == BACK,
		"§4: the returning event came back as %s" % [_run.scheduled_events])
	ok(_run.events_due == [BACK], "§4: the due list came back as %s" % [_run.events_due])
	ok(String(_run.event_state.get("step", "")) == "bell" and Events.counter_value(_run, "breath") == 1,
		"§4: the event in progress came back as %s" % [_run.event_state])
	ok(String(_run.event_fight.get("step", "")) == "after_fight", "§4: the interrupted event came back as %s" % [_run.event_fight])
	ok(_run.resume_scene() == "res://scenes/event.tscn", "§4: the resume does not reopen the event")
	# A save from before the engine: none of the keys, one version down.
	for k in ["run_flags", "scheduled_events", "events_due", "event_state", "event_fight"]:
		data.erase(k)
	data["version"] = int(_run.SAVE_VERSION) - 1
	var w := FileAccess.open(_run.save_path, FileAccess.WRITE)
	w.store_var(data, true)
	w.close()
	ok(bool(_run.load_run()), "§4: a save from before the engine did not load")
	ok((_run.run_flags as Dictionary).is_empty() and _run.scheduled_events.is_empty() and _run.events_due.is_empty()
		and (_run.event_state as Dictionary).is_empty() and (_run.event_fight as Dictionary).is_empty(),
		"§4: a save from before the engine brought engine state")
	ok(_run.pending_event == DEMO, "§4: a save from before the engine lost its pending event")


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_returning() -> void:
	print("\n§5 — returning events: after steps, before the boss, and the event's own requirement")
	_new_run()
	_run.schedule_event({"event": BACK, "steps": 2})
	_walk_to(0)
	ok(_run.events_due.is_empty(), "§5: due after one step of two")
	_walk_to(1)
	ok(_run.events_due == [BACK], "§5: not due after two steps")
	ok(not bool(_run.arm_due_event()) and _run.events_due.is_empty(), "§5: armed without its flag, or kept after it failed")
	Events.apply(_run, {"effect": "flag", "name": "test_bell_rung"})
	_run.schedule_event({"event": BACK, "at": "before_boss"})
	var last: int = int(_run.BOSS_SLOT) - 1
	_walk_to(last - 1)
	ok(_run.events_due.is_empty() and _run.scheduled_events.size() == 1, "§5: the boss's eve came early")
	_walk_to(last)
	ok(_run.events_due == [BACK], "§5: not due on the last column before the boss")
	ok(bool(_run.arm_due_event()) and _run.pending_event == BACK, "§5: did not arm with its flag")
	Events.apply(_run, {"effect": "unflag", "name": "test_bell_rung"})
	ok(not Events.run_flag(_run, "test_bell_rung"), "§5: unflag did not clear the flag")
	_new_run()
	_walk_to(2)
	_run.schedule_at_node(BACK, 4, 99)
	_walk_to(5)
	ok(_run.scheduled_events.is_empty() and _run.events_due.is_empty(), "§5: a node the party left was kept or fired")


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_counters() -> void:
	print("\n§6 — counters: running out, bounds, and the reason a condition fails")
	_new_run()
	_run.pending_event = DEMO
	var st := Events.session(_run, DEMO)
	Events.apply(_run, {"effect": "counter_set", "name": "tide", "value": 1})
	var dive: Dictionary = Events.step_cfg(DEMO, "shore")["choices"][1]
	for fx in dive["effects"]:
		Events.apply(_run, fx)
	ok(Events.counter_value(_run, "tide") == 0 and Events.next_step(_run, DEMO, dive) == "swept",
		"§6: the tide running out did not turn the page")
	st["step"] = "swept"
	var crawl: Dictionary = Events.step_cfg(DEMO, "swept")["choices"][0]
	ok(Events.next_step(_run, DEMO, crawl) == "", "§6: the swept page's way out does not end the event")
	Events.apply(_run, {"effect": "counter", "name": "tide", "amount": -5})
	ok(Events.counter_value(_run, "tide") == 0, "§6: a counter went under its min")
	Events.apply(_run, {"effect": "counter", "name": "breath", "amount": 9})
	ok(Events.counter_value(_run, "breath") == 3, "§6: a counter went over its max")
	ok(Events.failed_reason(_run, {"counter_min": {"breath": 4}}) == "Needs Breath at 4 or more (it is 3).",
		"§6: a counter condition does not say why it fails")


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_fight() -> void:
	print("\n§7 — a choice starts a fight; a win reopens the event on its page")
	_new_run()
	_walk_to(5)
	var s := await _open_event(DEMO)
	ok(_press(s, "_choose", "Dive toward the bell"), "§7: Dive did not press")
	await Gate.frames(self, 3)
	_run.event_state["step"] = "shore"
	var st := Events.session(_run, DEMO)
	var named: Dictionary = Events.step_cfg(DEMO, "shore")["choices"][3]
	for fx in named["effects"]:
		Events.apply(_run, fx)
	var fd: Dictionary = st.get("fight", {})
	ok(String(fd.get("type", "")) == "elite" and (fd.get("enemies", []) as Array).has("drowned_thane"),
		"§7: the named elite's fight is %s" % [fd])
	ok(bool(_run.start_event_fight("x", [])), "§7: the fight did not start")
	ok(_run.pending_event == "" and String(_run.encounter.get("from_event", "")) == DEMO,
		"§7: the encounter does not come from the event: %s" % [_run.encounter])
	ok(String(_run.event_fight.get("step", "")) == "after_fight", "§7: the event waits on %s" % [_run.event_fight])
	ok(_run.resume_scene().get_file() == "battle.tscn", "§7: a quit before the win does not resume into the fight")
	ok(not bool(_run.arm_due_event()), "§7: the event came back before the win")
	_run.encounter["resolved"] = true
	ok(bool(_run.arm_due_event()) and _run.pending_event == DEMO and String(_run.event_state["step"]) == "after_fight",
		"§7: the win did not reopen the event on its page")
	ok(Events.counter_value(_run, "dives") == 1 and _run.event_fight.is_empty(), "§7: the event came back without its counters")
	# The zone's group, through the screen: the choice leaves the event for the fight.
	_new_run()
	_walk_to(5)
	s = await _open_event(DEMO)
	ok(_press(s, "_choose", "Fight the drowned watchers"), "§7: the watchers did not press")
	await Gate.frames(self, 2)
	ok(String(_run.encounter.get("type", "")) == "fight" and not (_run.encounter.get("enemies", []) as Array).is_empty(),
		"§7: the zone fight is %s" % [_run.encounter])
	ok(_run.pending_event == "" and String(_run.event_fight.get("id", "")) == DEMO, "§7: the event is not waiting on the zone fight")
	print("    the zone's group: %s (%s)" % [_run.encounter.get("enemies"), _run.encounter.get("theme")])
	change_scene_to_file("res://scenes/main_menu.tscn")
	await Gate.frames(self, 3)
	# A lost fight ends the run; the next run carries nothing of the event.
	_new_run()
	ok((_run.event_fight as Dictionary).is_empty() and (_run.run_flags as Dictionary).is_empty()
		and _run.scheduled_events.is_empty(), "§7: a new run carries an interrupted event, a flag or a returning event")


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_bot() -> void:
	print("\n§8 — the bot plays the demo page by page")
	_new_run()
	_run.sim_run = true
	_walk_to(3)
	var fought: bool = RunSim._play_event(_run, DEMO)
	print("    bot: fought=%s flags=%s scheduled=%s" % [fought, _run.run_flags, _run.scheduled_events])
	if fought:
		ok(String(_run.encounter.get("from_event", "")) == DEMO and String(_run.event_fight.get("id", "")) == DEMO,
			"§8: the bot's fight is not the event's")
	else:
		ok((_run.event_state as Dictionary).is_empty(), "§8: the bot left the event open: %s" % [_run.event_state])
	ok(not (_run.run_flags as Dictionary).is_empty() or not _run.scheduled_events.is_empty() or fought,
		"§8: the bot played the demo and nothing happened")
	_run.sim_run = false


# ── §9 ───────────────────────────────────────────────────────────────────────

func _s9_the_players_files() -> void:
	print("\n§9 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]),
			"§9: %s is not as this gate found it" % p)
