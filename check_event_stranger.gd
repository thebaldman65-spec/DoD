# THE STRANGER'S THREAD (feat/event-stranger): Event 8 of `DoD/design/event-designs.md`, three returning events built on the
# event engine from `data/events.json` (`stranger_meeting`, `stranger_hunters`, `stranger_reckoning`), with the fight
# modifiers laying Burdened and the three outcomes.
#
# What this gate asserts, section by section:
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE EVENTS AS AUTHORED: the Meeting is drawn, only in the run's first or second zone and never once met; the two
#       later parts are never drawn; the design's figures stand on the choices (rob +40, pay 80, hand over +100; the
#       passives +10% against elites, 5% heal after each fight, +15% fight gold; Burdened last in the turn order; the free
#       strike and Resolve 25% full; the ward of one killing blow; Malice 25% full and half the gold or the best relic).
#   §2  THE IDENTITY: dealt hidden, once a Meeting, each of the three over 300 Meetings; each reads its own hint.
#   §3  THE MEETING ON THE SCREEN: Rescue sets the identity's flag and lays its passive, then asks who carries the stranger
#       and lays Burdened on that hero alone, for every fight, and schedules the hunters into the next zone's first
#       column; Rob pays 40 and ends the thread; Walk on ends the thread too, does nothing else, and is what Escape takes.
#   §4  THE TIMING: the hunters come due on the first step into the next zone; the Reckoning on the final zone's boss
#       column, and the map arms it.
#   §5  THE PAST CATCHES UP: each of the four choices ends Burdened, sets its outcome and schedules the Reckoning; paying
#       greys below 80 gold; the fight is drawn from the zone and a win reopens the event; handing over pays 100 and ends
#       the passive.
#   §6  THE RECKONING: Savior, Sacrifice and Traitor (with a relic and without) lay what the design says on the final boss
#       fight; Escape applies it as the button does.
#   §7  IN A FIGHT: Burdened's hero acts last; the Deserter pays on blows at an elite and on no other; the Heretic heals
#       after a won fight; the Cutthroat raises a fight's gold; the final boss opens with Resolve or Malice a quarter full.
#   §8  THE BOT plays each part to its end (`RunSim._play_event`).
#   §9  THE DEBUG ITEMS: the map's Test a node menu starts each part directly, set up as the earlier parts would leave it.
#   §10 THE FRAME: every page of the Thread fits the 1536 x 864 frame.
#   §11 The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: how the Thread reads to a player, and whether its
# figures are right (they are the designer's, read here as the design states them).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const NO_SPECS := ["", "", "", ""]
const MEET := "stranger_meeting"
const HUNT := "stranger_hunters"
const RECK := "stranger_reckoning"
const SCRATCH_PROFILE := "user://event_stranger_profile.json"
const SCRATCH_RELICS := "user://event_stranger_relics.json"
const ELITE := {"type": "elite", "theme": "Warband", "enemies": ["chief", "raider", "raider", "archer"]}
const WHO := ["", "deserter", "heretic", "cutthroat"]

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _lowest := 0.0
var _widest := 0.0


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_event_stranger — the Stranger's Thread")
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
	_s1_authored()
	_s2_identity()
	await _s3_meeting()
	_s4_timing()
	await _s5_hunters()
	await _s6_reckoning()
	await _s7_fight()
	_s8_bot()
	await _s9_debug()
	_s10_frame()
	_s11_the_players_files()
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


func _std() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(Classes.engine_of_spec(String(["berserker", "arcanist", "holy", "beastmaster"][i]))))
	_run.specs_chosen = true
	_run.active = true
	_run.pending_event = ""
	_run.event_state = {}


func _open(id: String) -> Node:
	_run.pending_event = id
	_run.event_state = {}
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	_measure(current_scene)
	return current_scene


# The page's panel and its buttons, for §10.
func _measure(scene: Node) -> void:
	for c in scene.get_children():
		if c is PanelContainer:
			var r: Rect2 = (c as PanelContainer).get_global_rect()
			_widest = maxf(_widest, maxf(r.end.x, 1536.0 - r.position.x) if r.position.x < 0.0 else r.end.x)
			_lowest = maxf(_lowest, r.end.y)


func _btn(prefix: String) -> Button:
	var all: Array = []
	Gate.buttons(current_scene, all, false)
	for b in all:
		if not (b as Button).is_queued_for_deletion() and (b as Button).text.begins_with(prefix):
			return b
	return null


func _press(prefix: String) -> bool:
	var b := _btn(prefix)
	if b == null or b.disabled:
		return false
	b.pressed.emit()
	return true


func _turn() -> void:
	await Gate.frames(self, 2)
	_measure(current_scene)


func _step() -> String:
	return String((_run.event_state as Dictionary).get("step", ""))


func _flag(name: String) -> bool:
	return Events.run_flag(_run, name)


func _mods(tag: String) -> Array:
	return (_run.fight_mods as Array).filter(func(m): return String(m.get("tag", "")) == tag)


func _choice(id: String, step: String, prefix: String) -> Dictionary:
	for c in Events.step_cfg(id, step).get("choices", []):
		if String((c as Dictionary).get("label", "")).begins_with(prefix):
			return c
	return {}


func _fx(effects: Array, verb: String, mod := "") -> Dictionary:
	for fx in effects:
		if String(fx.get("effect", "")) == verb and (mod == "" or String(fx.get("mod", "")) == mod):
			return fx
	return {}


func _due(id: String) -> Array:
	return (_run.scheduled_events as Array).filter(func(e): return String((e as Dictionary).get("event", "")) == id)


# A rescued stranger of identity `who` (1-3), carried by the class `cls`, through the screen.
func _rescue(who: int, cls: String) -> void:
	await _open(MEET)
	Events.session(_run, MEET)["counters"]["identity"] = who
	current_scene._redraw()
	await _turn()
	_press("Rescue them")
	await _turn()
	_press("The %s carries them" % cls.capitalize())
	await _turn()


# The run as the Past leaves it, for outcome `pick` (a prefix of the Past's choice).
func _past(who: int, pick: String) -> void:
	_std()
	_run.gold = 200
	await _rescue(who, "warrior")
	await _open(HUNT)
	_press(pick)
	await _turn()


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_authored() -> void:
	print("\n§1 — the events as authored")
	var meet := Events.config(MEET)
	ok(Events.ids().has(MEET) and not Events.is_test(MEET) and not bool(meet.get("scheduled_only", false)),
		"§1: the Meeting is not an authored, drawn event")
	ok(meet["requires"]["zone_slot"] == [1.0, 2.0] and meet["requires"]["not_flags"] == ["stranger_met"],
		"§1: the Meeting is not held to zones 1-2, or can come twice")
	ok(bool(Events.config(HUNT).get("scheduled_only", false)) and bool(Events.config(RECK).get("scheduled_only", false)),
		"§1: a later part can be drawn")
	_std()
	_run.zone_idx = 0
	ok(Events.requires_met(_run, meet["requires"]), "§1: the Meeting is closed in the first zone")
	_run.zone_idx = 1
	ok(Events.requires_met(_run, meet["requires"]), "§1: the Meeting is closed in the second zone")
	_run.zone_idx = 2
	ok(not Events.requires_met(_run, meet["requires"]), "§1: the Meeting is open in the third zone")
	_run.zone_idx = 0
	_run.run_flags["stranger_met"] = true
	ok(not Events.requires_met(_run, meet["requires"]), "§1: the Meeting is open once met")
	_run.run_flags.erase("stranger_met")
	ok(not Events._eligible(_run, []).has(HUNT) and not Events._eligible(_run, []).has(RECK), "§1: a later part is in the draw")
	# The figures.
	var rob := _choice(MEET, "", "Rob them")
	ok(int(_fx(rob["effects"], "gold")["amount"]) == 40, "§1: robbing is not +40 gold")
	var rescue := _choice(MEET, "", "Rescue them")
	var pas := {}
	for v in rescue["effects_if"]:
		var who := int(v["requires"]["counter_min"]["identity"])
		pas[who] = _fx(v["value"], "fight_mod")
	ok(String(pas[1]["mod"]) == "hero_damage" and is_equal_approx(float(pas[1]["amount"]), 0.10) and String(pas[1]["against"]) == "elite"
		and String(pas[1]["scope"]) == "run", "§1: the Deserter's passive is not +10% damage against elites, every fight")
	ok(String(pas[2]["mod"]) == "heal_after_win" and is_equal_approx(float(pas[2]["amount"]), 0.05) and String(pas[2]["target"]) == "party",
		"§1: the Heretic's passive is not a 5% heal of the party after each fight")
	ok(String(pas[3]["mod"]) == "fight_gold" and is_equal_approx(float(pas[3]["amount"]), 0.15), "§1: the Cutthroat's passive is not +15% gold from fights")
	var carry: Array = Events.step_cfg(MEET, "carry").get("choices", [])
	var burdens := 0
	for c in carry:
		var b := _fx(c["effects"], "fight_mod", "turn_order")
		if String(b.get("place", "")) == "back" and String(b.get("scope", "")) == "run" and String(b.get("name", "")) == "Burdened":
			burdens += 1
	ok(carry.size() == 4 and burdens == 4, "§1: each of the four heroes can carry the stranger, Burdened at the back every fight (%d)" % burdens)
	var pay := _choice(HUNT, "", "Protect them: pay")
	ok(int(_fx(pay["effects"], "gold")["amount"]) == -80 and int(pay["requires"]["min_gold"]) == 80, "§1: protecting is not 80 gold")
	ok(int(_fx(_choice(HUNT, "", "Hand them over")["effects"], "gold")["amount"]) == 100, "§1: handing over is not +100 gold")
	ok(String(_fx(_choice(HUNT, "", "Protect them: fight")["effects"], "fight").get("group", "")) == "fight",
		"§1: the hunters are not a fight drawn from the zone")
	var out := {}
	for v2 in _choice(RECK, "", "Go on")["effects_if"]:
		out[String((v2["requires"]["flags"] as Array)[0]) + ("+relic" if v2["requires"].has("min_relics") else "")] = v2["value"]
	var strike := _fx(out["stranger_savior"], "fight_mod", "free_strike")
	var res := _fx(out["stranger_savior"], "fight_mod", "resolve_start")
	ok(not strike.is_empty() and is_equal_approx(float(res.get("fraction", 0.0)), 0.25) and strike["types"] == ["endboss"] and res["types"] == ["endboss"],
		"§1: Savior is not a free strike and Resolve 25% full in the final boss fight")
	var ward := _fx(out["stranger_sacrifice"], "fight_mod", "death_ward")
	ok(int(ward.get("count", 0)) == 1 and ward["types"] == ["endboss"], "§1: Sacrifice is not one killing blow taken in the final boss fight")
	var mal := _fx(out["stranger_traitor"], "fight_mod", "malice_start")
	ok(is_equal_approx(float(mal.get("amount", 0.0)), 0.25) and mal["types"] == ["endboss"]
		and is_equal_approx(float(_fx(out["stranger_traitor"], "gold_pct")["amount"]), -0.5)
		and not _fx(out["stranger_traitor+relic"], "relic_take").is_empty(),
		"§1: Traitor is not Malice 25% full and half the gold or the best relic")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_identity() -> void:
	print("\n§2 — the identity")
	_std()
	var seen := {}
	for i in 300:
		_run.event_state = {}
		var who := int(Events.session(_run, MEET)["counters"]["identity"])
		seen[who] = int(seen.get(who, 0)) + 1
	print("    identities over 300 Meetings: %s" % str(seen))
	ok(seen.size() == 3 and seen.has(1) and seen.has(2) and seen.has(3), "§2: the three identities are not each dealt (%s)" % str(seen))
	ok(int(Events.config(MEET)["counters"]["identity"].get("hidden", false)) == 1, "§2: the identity is shown")
	var hints := {}
	for who2 in [1, 2, 3]:
		_run.event_state = {}
		_run.pending_event = MEET
		Events.session(_run, MEET)["counters"]["identity"] = who2
		hints[who2] = Events.reveal(_run, Events.config(MEET), "text")
	ok(String(hints[1]).contains("warband") and String(hints[2]).contains("priest") and String(hints[3]).contains("coin")
		and hints[1] != hints[2] and hints[2] != hints[3], "§2: an identity does not read its own hint")
	_run.event_state = {}
	_run.pending_event = ""


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_meeting() -> void:
	print("\n§3 — the Meeting on the screen")
	_std()
	await _open(MEET)
	ok(Gate.texts(current_scene).filter(func(t): return String(t).begins_with("Identity")).is_empty(), "§3: the identity is drawn on the screen")
	Events.session(_run, MEET)["counters"]["identity"] = 3
	current_scene._redraw()
	await _turn()
	ok(_press("Rescue them") and _step() == "carry", "§3: Rescue does not ask who carries the stranger")
	await _turn()
	ok(_flag("stranger_met") and _flag("stranger_rescued") and _flag("stranger_cutthroat") and not _flag("stranger_deserter"),
		"§3: Rescue does not set the identity's flag")
	ok(_mods("stranger_passive").size() == 1 and String(_mods("stranger_passive")[0]["mod"]) == "fight_gold", "§3: the Cutthroat's passive is not laid")
	ok(_press("The Mage carries them") and String(_run.pending_event) == "", "§3: carrying does not end the Meeting")
	await _turn()
	var bur := _mods("stranger_burden")
	ok(bur.size() == 1 and String(bur[0]["target"]) == "class:mage" and String(bur[0]["place"]) == "back" and String(bur[0]["scope"]) == "run"
		and FightMods.title(bur[0]) == "Burdened", "§3: the Mage is not Burdened, at the back of every fight")
	var due := _due(HUNT)
	ok(due.size() == 1 and int(due[0]["zone"]) == int(_run.zone_idx) + 1 and int(due[0]["slot"]) == 0,
		"§3: the hunters are not scheduled into the next zone's first column (%s)" % str(due))
	ok(Gate.has_text(current_scene, "Burdened"), "§3: the outcome does not say Burdened")
	# Rob.
	_std()
	var gold := int(_run.gold)
	await _open(MEET)
	ok(_press("Rob them") and int(_run.gold) == gold + 40 and _flag("stranger_met") and _run.scheduled_events.is_empty()
		and _run.fight_mods.is_empty(), "§3: robbing does not pay 40 and end the thread")
	await _turn()
	# Walk on: it ends the thread as robbing does (the designer, 21 Dec: PR #20's call 7), nothing more, and it is Escape's.
	_std()
	gold = int(_run.gold)
	await _open(MEET)
	ok(String(current_scene._walk_away().get("label", "")) == "Walk on", "§3: Escape does not walk on")
	ok(_press("Walk on") and int(_run.gold) == gold and _run.run_flags.keys() == ["stranger_met"]
		and _run.scheduled_events.is_empty() and _run.fight_mods.is_empty(),
		"§3: walking on does not end the thread alone (flags %s)" % str(_run.run_flags.keys()))
	# Once walked past, the Meeting is never drawn again, in either of its zones, even with the pool run dry (nothing seen).
	var again := false
	for z in [0, 1]:
		_run.zone_idx = z
		again = again or Events._eligible(_run, []).has(MEET)
	ok(not again, "§3: the Meeting can be drawn again after walking on")
	await _turn()


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_timing() -> void:
	print("\n§4 — the timing")
	_std()
	_run.slot_idx = 5
	Events.apply(_run, {"effect": "schedule", "event": HUNT, "at": "next_zone"})
	_run.advance(0)
	ok(not _run.events_due.has(HUNT), "§4: the hunters came due in the zone of the Meeting")
	_run.advance_zone()
	_run.advance(0)
	ok(_run.events_due.has(HUNT) and _run.scheduled_events.is_empty(), "§4: the hunters are not due on the first step into the next zone")
	ok(_run.arm_due_event() and String(_run.pending_event) == HUNT, "§4: the map does not arm the hunters")
	_run.pending_event = ""
	# The Reckoning: the final zone's boss column, whichever zone schedules it.
	Events.apply(_run, {"effect": "schedule", "event": RECK, "at": "before_end_boss"})
	var r := _due(RECK)
	ok(r.size() == 1 and int(r[0]["zone"]) == int(_run.SLOT_COUNT) - 1 and int(r[0]["slot"]) == int(_run.BOSS_SLOT),
		"§4: the Reckoning is not scheduled on the final zone's boss column (%s)" % str(r))
	while _run.has_next_zone():
		_run.advance_zone()
	_run.slot_idx = int(_run.BOSS_SLOT) - 1
	_run.advance(0)
	ok(_run.events_due.has(RECK) and String(_run.current_node().get("type", "")) == "boss", "§4: the Reckoning is not due at the final zone's boss")
	ok(String(_run.map[int(_run.BOSS_SLOT) + 1][0].get("type", "")) == "endboss", "§4: the end boss does not follow the Reckoning")
	ok(_run.arm_due_event() and String(_run.pending_event) == RECK, "§4: the map does not arm the Reckoning")
	_run.pending_event = ""


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_hunters() -> void:
	print("\n§5 — the past catches up")
	# Each of the four ends Burdened, sets its outcome and schedules the Reckoning.
	var picks := [["Protect them: pay", "stranger_savior", -80, true], ["Let them choose", "stranger_sacrifice", 0, true],
		["Hand them over", "stranger_traitor", 100, false]]
	for p in picks:
		_std()
		_run.gold = 200
		await _rescue(1, "hunter")
		await _open(HUNT)
		ok(Gate.has_text(current_scene, "trackers"), "§5: the Deserter's hunters are not warband trackers")
		var gold := int(_run.gold)
		ok(_press(String(p[0])), "§5: %s cannot be chosen" % p[0])
		await _turn()
		ok(_mods("stranger_burden").is_empty(), "§5: %s leaves the stranger carried" % p[0])
		ok(_flag(String(p[1])) and int(_run.gold) == gold + int(p[2]), "§5: %s does not set %s and move the gold by %d" % [p[0], p[1], p[2]])
		ok(_mods("stranger_passive").is_empty() != bool(p[3]), "§5: %s is wrong about the passive" % p[0])
		ok(_due(RECK).size() == 1, "§5: %s does not schedule the Reckoning" % p[0])
	# The heretic's and cutthroat's hunters.
	_std()
	await _rescue(2, "warrior")
	await _open(HUNT)
	ok(Gate.has_text(current_scene, "Zealots"), "§5: the Heretic's hunters are not zealots")
	_std()
	await _rescue(3, "warrior")
	await _open(HUNT)
	ok(Gate.has_text(current_scene, "debt gang"), "§5: the Cutthroat's hunters are not a debt gang")
	# Paying greys below 80.
	_run.gold = 79
	current_scene._redraw()
	await _turn()
	var pay := _btn("Protect them: pay")
	ok(pay != null and pay.disabled and pay.tooltip_text.contains("80"), "§5: paying does not grey below 80 gold")
	# The fight: drawn from the zone, and a win reopens the event.
	ok(_press("Protect them: fight"), "§5: the fight cannot be chosen")
	await Gate.frames(self, 2)
	ok(String(_run.encounter.get("type", "")) == "fight" and String(_run.encounter.get("from_event", "")) == HUNT
		and not (_run.encounter.get("enemies", []) as Array).is_empty() and _flag("stranger_savior"),
		"§5: protecting by fighting does not start a fight of the zone's roster")
	ok(String(_run.pending_event) == "" and String(_run.event_fight.get("id", "")) == HUNT and String(_run.event_fight.get("step", "")) == "fought",
		"§5: the event is not waiting on the hunters' fight")
	change_scene_to_file("res://scenes/main_menu.tscn")
	await Gate.frames(self, 3)
	_run.encounter = {}
	ok(_run.arm_due_event() and String(_run.pending_event) == HUNT and _step() == "fought", "§5: the won fight does not reopen the event")
	change_scene_to_file("res://scenes/event.tscn")
	await _turn()
	ok(Gate.has_text(current_scene, "The hunters lie scattered"), "§5: the won fight is not told")
	ok(_press("Walk on together") and String(_run.pending_event) == "", "§5: the after-fight page does not end the event")
	await _turn()


# ── §6 ───────────────────────────────────────────────────────────────────────

func _end_mods() -> Array:
	return _mods("stranger_reckoning")


func _s6_reckoning() -> void:
	print("\n§6 — the Reckoning")
	# Savior.
	await _past(1, "Protect them: pay")
	await _open(RECK)
	ok(Gate.has_text(current_scene, "waiting at the start of the last road"), "§6: Savior's page is not its own")
	ok(_press("Go on") and _flag("stranger_reckoned"), "§6: the Reckoning cannot be gone on from")
	await _turn()
	var kinds: Array = _end_mods().map(func(m): return String(m["mod"]))
	ok(kinds == ["free_strike", "resolve_start"] and _end_mods().all(func(m): return m["types"] == ["endboss"] and String(m["scope"]) == "next"),
		"§6: Savior does not lay the free strike and Resolve on the final boss fight (%s)" % str(kinds))
	ok(_mods("stranger_passive").size() == 1, "§6: the Savior's passive did not travel to the end")
	# Sacrifice.
	await _past(2, "Let them choose")
	await _open(RECK)
	_press("Go on")
	await _turn()
	kinds = _end_mods().map(func(m): return String(m["mod"]))
	ok(kinds == ["death_ward"] and int(_end_mods()[0]["count"]) == 1, "§6: Sacrifice does not lay one ward on the final boss fight (%s)" % str(kinds))
	# Traitor with relics: the rare goes, the common stays, and the holder loses it.
	await _past(3, "Hand them over")
	_run.active_relics = ["coin", "warhorn", "dragonbone"]
	_run.relic_holders = {"dragonbone": 1}
	var gold := int(_run.gold)
	await _open(RECK)
	ok(Gate.has_text(current_scene, "ransacked"), "§6: Traitor's page is not its own")
	_press("Go on")
	await _turn()
	ok(_run.active_relics == ["coin", "dragonbone"] and int(_run.gold) == gold, "§6: the traitor did not take the first rare relic and leave the gold (%s)" % str(_run.active_relics))
	_run.active_relics = ["coin", "dragonbone"]
	kinds = _end_mods().map(func(m): return String(m["mod"]))
	ok(kinds == ["malice_start"] and is_equal_approx(float(_end_mods()[0]["amount"]), 0.25), "§6: Traitor does not prime the final boss's Malice (%s)" % str(kinds))
	ok(Gate.has_text(current_scene, "RELIC LOST"), "§6: the theft is not said")
	# Traitor without a relic: half the gold.
	await _past(3, "Hand them over")
	_run.active_relics = []
	_run.gold = 151
	await _open(RECK)
	_press("Go on")
	await _turn()
	ok(int(_run.gold) == 151 - int(round(151 * 0.5)), "§6: the traitor did not take half the gold (%d)" % int(_run.gold))
	# Escape applies the Reckoning as the button does (`_walk_away` reveals the choice).
	await _past(2, "Let them choose")
	await _open(RECK)
	var esc: Dictionary = current_scene._walk_away()
	ok(not _fx(esc.get("effects", []), "fight_mod", "death_ward").is_empty(), "§6: Escape takes the Reckoning without its outcome")


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_fight() -> void:
	print("\n§7 — in a fight")
	change_scene_to_file("res://scenes/main_menu.tscn")
	await Gate.frames(self, 2)
	var burden: Dictionary = _fx(_choice(MEET, "carry", "The Cleric")["effects"], "fight_mod", "turn_order")
	var sc: Node = await Gate.spawn(self, NO_SPECS, {"fight_mods": [burden]})
	var cleric: BattleUnit = sc.heroes[2]
	var last := true
	for u in sc.heroes + sc.enemies:
		if u != cleric and not u.dead:
			last = last and u.next_time < cleric.next_time
	ok(String(cleric.hero_key) == "cleric" and last, "§7: Burdened's hero does not act after every other unit as the fight opens")
	sc.queue_free()
	await process_frame
	# The Deserter: on blows at an elite, and on no other.
	var des: Dictionary = _fx(_choice(MEET, "", "Rescue")["effects_if"][0]["value"], "fight_mod")
	sc = await Gate.spawn(self, NO_SPECS, {"encounter": ELITE, "fight_mods": [des]})
	var chief: BattleUnit = sc.enemies[0]
	var escort: BattleUnit = sc.enemies[1]
	ok(Enemies.roles(chief.enemy_kind).has("elite") and not Enemies.roles(escort.enemy_kind).has("elite"), "§7: the control's elite is not one")
	ok(is_equal_approx(sc._fm_against_mult(sc.heroes[0], chief), 1.10) and is_equal_approx(sc._fm_against_mult(sc.heroes[3], chief), 1.10),
		"§7: a hero's blow at the elite is not 10% more")
	ok(is_equal_approx(sc._fm_against_mult(sc.heroes[0], escort), 1.0), "§7: a blow at an escort pays the Deserter's share")
	var src := {}
	var door := Gate.strip_comments(Gate.fn_body("scripts/battle.gd", "_blow_guard", src))
	ok(door.contains("raw *= _fm_against_mult(attacker, strike_target)"), "§7: the strike's damage door does not ask for the Deserter's share")
	var ctl_bonus := 0.0
	for h in sc.heroes:
		ctl_bonus += float(h.dmg_bonus)
	sc.queue_free()
	await process_frame
	var plain: Node = await Gate.spawn(self, NO_SPECS, {"encounter": ELITE})
	var plain_bonus := 0.0
	for h2 in plain.heroes:
		plain_bonus += float(h2.dmg_bonus)
	ok(is_equal_approx(ctl_bonus, plain_bonus) and is_equal_approx(plain._fm_against_mult(plain.heroes[0], plain.enemies[0]), 1.0),
		"§7: the Deserter's share is laid on every blow, or paid with no stranger")
	plain.queue_free()
	await process_frame
	# The Heretic: after a won fight, the party heals 5%.
	var her: Dictionary = _fx(_choice(MEET, "", "Rescue")["effects_if"][1]["value"], "fight_mod")
	_std()
	FightMods.add(_run, her)
	_run.encounter = {"type": "fight", "enemies": ["raider"], "theme": "Warband"}
	for m in _run.party:
		m["hp"] = int(m["max_hp"]) / 2
	var line := FightMods.heal_after_win(_run, FightMods.for_fight(_run))
	var healed := true
	for m2 in _run.party:
		healed = healed and int(m2["hp"]) == int(m2["max_hp"]) / 2 + int(round(int(m2["max_hp"]) * 0.05))
	ok(healed and line.contains("5%"), "§7: the Heretic does not heal the party 5%% after a won fight (%s)" % line)
	# The Cutthroat: +15% gold from a fight.
	var cut: Dictionary = _fx(_choice(MEET, "", "Rescue")["effects_if"][2]["value"], "fight_mod")
	_std()
	_run.encounter = {"type": "fight", "enemies": ["raider"], "theme": "Warband"}
	seed(7)
	var base: int = _run.award_gold("fight")
	FightMods.add(_run, cut)
	seed(7)
	var more: int = _run.award_gold("fight")
	ok(is_equal_approx(FightMods.gold_bonus(_run), 0.15) and more == int(round(base * 1.15)), "§7: the Cutthroat's fight gold is not 15%% more (%d of %d)" % [more, base])
	_run.encounter = {"type": "endboss", "enemies": ["raider"], "theme": "Warband"}
	ok(is_equal_approx(FightMods.gold_bonus(_run), 0.15), "§7: the Cutthroat's gold does not reach every fight")
	# The final boss opens with Resolve or Malice a quarter full; a plain fight is not bound.
	var sav: Array = _choice(RECK, "", "Go on")["effects_if"][2]["value"]
	var fms: Array = [_fx(sav, "fight_mod", "resolve_start"), _fx(sav, "fight_mod", "free_strike")]
	var boss_enc := {"type": "endboss", "theme": "Warband", "enemies": ["raider", "raider", "archer"]}
	sc = await Gate.spawn(self, NO_SPECS, {"encounter": boss_enc, "fight_mods": fms})
	var struck := false
	for e in sc.enemies:
		struck = struck or int(e.hp) < int(e.max_hp)
	ok(int(sc.resolve) == int(round(sc.RESOLVE_CAP * 0.25)) and sc._fight_mods.size() == 2 and struck,
		"§7: the final boss does not open with Resolve 25%% full and the stranger's strike (%d)" % int(sc.resolve))
	sc.queue_free()
	await process_frame
	sc = await Gate.spawn(self, NO_SPECS, {"fight_mods": fms})
	ok(sc._fight_mods.is_empty() and int(sc.resolve) == 0, "§7: the Savior's opening binds a plain fight")
	sc.queue_free()
	await process_frame
	var betray: Dictionary = _fx(_choice(RECK, "", "Go on")["effects_if"][1]["value"], "fight_mod", "malice_start")
	sc = await Gate.spawn(self, NO_SPECS, {"encounter": boss_enc, "fight_mods": [betray]})
	ok(int(sc.malice) == int(round(sc.MALICE_CAP * 0.25)), "§7: the final boss does not open with Malice 25%% full (%d)" % int(sc.malice))
	sc.queue_free()
	await process_frame


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_bot() -> void:
	print("\n§8 — the bot")
	_std()
	_run.sim_run = true
	_run.gold = 200
	ok(not RunSim._play_event(_run, MEET) and _flag("stranger_rescued") and _due(HUNT).size() == 1 and (_run.event_state as Dictionary).is_empty(),
		"§8: the bot does not play the Meeting to its end")
	ok(not RunSim._play_event(_run, HUNT) and _flag("stranger_savior") and _due(RECK).size() == 1, "§8: the bot does not play the hunters")
	ok(not RunSim._play_event(_run, RECK) and _flag("stranger_reckoned"), "§8: the bot does not play the Reckoning")
	_run.sim_run = false


# ── §9 ───────────────────────────────────────────────────────────────────────

func _s9_debug() -> void:
	print("\n§9 — the debug items")
	var want := {34: [MEET, "", []], 35: [HUNT, "stranger_deserter", []], 36: [HUNT, "stranger_heretic", []],
		37: [HUNT, "stranger_cutthroat", []], 38: [RECK, "stranger_savior", []], 39: [RECK, "stranger_sacrifice", []],
		40: [RECK, "stranger_traitor", []]}
	for id in want:
		_std()
		_run.run_flags["stranger_traitor"] = true
		change_scene_to_file("res://scenes/map.tscn")
		await Gate.frames(self, 4)
		var map := current_scene
		ok(String(map._debug_action_name(id)).begins_with("Test a node: The Stranger's Thread"), "§9: item %d is not named" % id)
		map._on_burger(id)
		await Gate.frames(self, 4)
		_measure(current_scene)
		var ev := String(want[id][0])
		ok(String(_run.pending_event) == ev and Gate.scene_name(self) == "Event", "§9: item %d does not start %s" % [id, ev])
		if ev == MEET:
			ok(_run.run_flags.is_empty() and _run.fight_mods.is_empty(), "§9: the Meeting's item leaves an earlier thread's state")
		else:
			ok(_flag(String(want[id][1])) and _flag("stranger_rescued"), "§9: item %d is not set up as %s" % [id, want[id][1]])
			ok(_mods("stranger_burden").size() == (1 if ev == HUNT else 0), "§9: item %d is wrong about Burdened" % id)
			ok(_mods("stranger_passive").size() == (0 if String(want[id][1]) == "stranger_traitor" else 1), "§9: item %d is wrong about the passive" % id)
			ok(id == 40 or not _flag("stranger_traitor"), "§9: item %d keeps an earlier thread's outcome" % id)
			ok(_run.scheduled_events.is_empty(), "§9: item %d schedules a part" % id)
		_run.pending_event = ""
		_run.event_state = {}


# ── §10 ──────────────────────────────────────────────────────────────────────

func _s10_frame() -> void:
	print("\n§10 — the frame")
	print("    the Thread's pages reach x %.0f of 1536 and y %.0f of 864" % [_widest, _lowest])
	ok(_widest > 0.0 and _widest <= 1536.0 and _lowest > 0.0 and _lowest <= 826.0, "§10: a page of the Thread runs past the frame")


# ── §11 ──────────────────────────────────────────────────────────────────────

func _s11_the_players_files() -> void:
	print("\n§11 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]),
			"§11: %s is not as this gate found it" % p)
