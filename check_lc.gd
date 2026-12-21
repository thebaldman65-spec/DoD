# BATCH LC — THE DECAY, ONE CLOCK FOR THE WHOLE RUN (the designer's *Spreading Decay*, 5 December: it rises with each step on
# the map and with fights that drag on; past its marks the road darkens — a twist on every ordinary fight, grimmer events — and
# the bosses, a paid ward and three event choices push it back; one clock from the first step to the end boss).
#
# What this gate asserts, section by section (`docs/reports/LC.md` has the working):
#
#   §1  THE FIGURES: the designer's figures on their constants; a new run opens at 0, unwarded; the marks counted at each
#       threshold; the one writer clamps at 0 and at the cap and returns how far the clock really moved; an event's
#       multiplier a quarter a mark.
#   §2  WHAT RAISES IT AND WHAT PUSHES IT BACK, DRIVEN: `advance` adds a step's worth, held at the cap; a won fight's long
#       term, a full ten turns at a time past the bar; the mini-boss's and a zone boss's push-back, held at 0, and the end
#       boss's none; the victory's line says what moved. Held at their lines: the battle's victory and the sim's each ask the
#       door after `claim_reward`, and the boss's screen carries the line.
#   §3  THE TWIST: each mark's pool is the deck inside its band, never severity 5 and never a burst opener, and widens a mark
#       at a time; it arms only on a twist node that offers no bargain, past a mark, with nothing pending — so never two at
#       once — and on a Ruin boss arms nothing; held at the map's and the sim's walk, after the fixed modifier's arm; and on a
#       live board the strip heads it *THE DECAY*, with *IMPOSED* and *BARGAIN* as before, the head's words inside its box.
#   §4  THE EVENTS: over the whole corpus at every mark, `Events.choice_now` grows every harm (a gold cost, a cut of the purse,
#       a blow) by the mark's multiplier, a gold requirement with it, and the label's own figure; leaves every gain, every
#       maximum-health loss and every other key alone; and below the first mark is the choice itself, the authored data never
#       written. The verb `decay` moves the clock through the one writer, never grown. Three events carry a choice that lowers
#       it, each before the walk-away. Held at its lines: the event screen draws and applies through the door.
#   §5  THE WARD: the door's price, its three refusals and its effect; the Peddler's button driven — lit, pressed, then dark
#       with its reason; dark at 0 and short of gold; its box inside the screen and clear of the title, the gold line and
#       every other button.
#   §6  THE METER: on the map, one meter, its count the clock's, its hover `Run.decay_words()`, every figure off its constant,
#       inside the hover ceiling and never *party*; its box clear of the widest zone name, the readout and the burger.
#   §7  THE SAVE: the two keys and the twist's name ride a save and come back; a save without them (a v17 save's shape) opens
#       at 0, unwarded; a clock past the cap is held to it; the version written is `SAVE_VERSION`'s, never a literal.
#   §8  THE BOT: the event policy driven on one event (at a mark the Decay's choice, at its grown price; below, the first open
#       choice); the merchant's ward driven (at a mark and above the reserve it wards once; below a mark, or short, it does
#       not); `_lowers_decay` over the corpus; DV43 a POLICY row of the census.
#   §9  THE DOCUMENTS: the state and the master document state the clock's figures off the constants.
#   §10 The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether any figure is right — the designer's, and balancing
# waits until the core systems are in; the sim counts what the Decay did and judges nothing. The map's node press is held at its
# line, not pressed: a press changes the scene to a fight.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SPECS := ["warden", "pyromancer", "occultist", "beastmaster"]
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const SCRATCH_PROFILE := "user://lc_profile.json"
const SCRATCH_RELICS := "user://lc_relics.json"
# THE DESIGNER's FIGURES (*"Steady"*, *"Every fight, growing"*, *"Costs and harms grow"*, *"Moderate"*, 5 December), pinned: a
# re-tune is the designer's, and moves these with the constants.
const RULED := {"DECAY_MAX": 100, "DECAY_PER_STEP": 2, "DECAY_LONG_FIGHT_TURNS": 60, "DECAY_LONG_FIGHT_STEP": 10,
	"DECAY_MINIBOSS_PUSH": 5, "DECAY_ZONE_BOSS_PUSH": 10, "DECAY_EVENT_GROWTH": 0.25, "DECAY_WARD": 10, "DECAY_WARD_PRICE": 40}
const RULED_MARKS := [25, 50, 75]
# The three events' choices, each lowering the clock by the designer's 10 (*"Three existing events gain a choice that lowers it by
# 10 at a cost"*), a figure the data holds.
const PUSH_EVENTS := ["withered_shrine", "blood_altar", "cursed_idol"]
const EVENT_PUSH := 10
const CEILING := 44
const STATE_HEAD := "The Decay"

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _docs := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LC — THE DECAY, ONE CLOCK FOR THE WHOLE RUN")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH), "§0: this process would write the PLAYER's run save — stopping before a step is taken")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	var built := _built()
	ok(built, "§1: the run holds no Decay — no `add_decay`, no `arm_decay_twist`, no `DECAY_MAX`")
	if built:
		_s1_figures()
		_s2_raises()
		await _s3_twist()
		_s4_events()
		await _s4_screen()
		await _s5_ward()
		await _s6_meter()
		_s7_save()
		_s8_bot()
		_s9_documents()
	Engine.time_scale = 1.0
	OS.set_environment("DOD_ENEMIES_OFF", "")
	_s10_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────

# A FILE READ ONCE, BY ITS FULL `res://` PATH — written at the call, so `build_pin_manifest.py` binds the holder.
func _doc(path: String) -> String:
	if not _docs.has(path):
		_docs[path] = preload("res://battle_source.gd").get_file_as_string(path)
	return _docs[path]


func _flat(s: String) -> String:
	var rx := RegEx.new()
	rx.compile("\\s+")
	return rx.sub(s, " ", true)


func _untagged(s: String) -> String:
	var rx := RegEx.new()
	rx.compile("<[^>]+>")
	return _flat(rx.sub(s, "", true))


# A state bullet by its bold label (`- **Label** — ...`), to the end of its line.
func _bullet(text: String, label: String) -> String:
	var at := text.find("\n- **" + label + "**")
	if at < 0:
		return ""
	var end := text.find("\n", at + 1)
	return text.substr(at, end - at) if end > at else text.substr(at)

# A function's body in a script's source, from its `func` line to the next top-level `func`.
func _body(path: String, name: String) -> String:
	var src := _doc(path)
	var at := src.find("\nfunc %s(" % name)
	if at < 0:
		at = src.find("\nstatic func %s(" % name)
	if at < 0:
		return ""
	var end := src.find("\nfunc ", at + 1)
	var end2 := src.find("\nstatic func ", at + 1)
	if end < 0 or (end2 >= 0 and end2 < end):
		end = end2
	return src.substr(at, (end if end >= 0 else src.length()) - at)


# Whether `needles` stand in `text` in that order, each after the one before.
func _in_order(text: String, needles: Array) -> bool:
	var at := 0
	for n in needles:
		var i := text.find(String(n), at)
		if i < 0:
			return false
		at = i + String(n).length()
	return true


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fresh_meta() -> void:
	Profile.save_path = SCRATCH_PROFILE
	_remove(SCRATCH_PROFILE)
	Profile.loaded = false
	Profile.set_flag("run_framing_seen")
	Profile.set_flag("skill_check_taught")
	Profile.set_flag("defensive_check_taught")
	Relics.save_path = SCRATCH_RELICS
	var f := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	f.store_string("[]")
	f.close()
	Relics.loaded = false
	Relics.unlocked = []
	Relics.load_data()


func _built() -> bool:
	for m in ["add_decay", "decay_mark", "decay_event_mult", "decay_long_fight_points", "decay_after_victory", "decay_twist_pool",
			"arms_decay_twist", "arm_decay_twist", "is_decay_twist", "decay_ward_price", "ward_refusal", "ward_the_road", "decay_words"]:
		if not _run.has_method(m):
			return false
	return preload("res://battle_source.gd").constant_map(_run.get_script()).has("DECAY_MAX") and Events.VERBS.has("decay")


func _k(name: String) -> Variant:
	return preload("res://battle_source.gd").constant_map(_run.get_script()).get(name)


func _ki(name: String) -> int:
	var v: Variant = _k(name)
	return int(v) if v != null else -1


func _kf(name: String) -> float:
	var v: Variant = _k(name)
	return float(v) if v != null else -1.0


func _marks() -> Array:
	var v: Variant = _k("DECAY_MARKS")
	return v as Array if v is Array else []


# A run as a player starts one, past class selection: four heroes, nothing owed, nothing pending.
func _new_run() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(String(ENG4[i])))
	_run.specs_chosen = true
	_run.active = true
	_run.rune_bag = []
	_run.pending_rune_drops = []
	_run.party_runes = []
	_run.pending_item_offers = []


func _same(a: Variant, b: Variant) -> bool:
	return JSON.stringify(a) == JSON.stringify(b)


# A text's drawn box on one line, centred across `width` from `x0` (a Label centred in a full-width box draws its text there).
func _centred(lbl: Label, text: String, x0: float, width: float) -> Rect2:
	var font: Font = lbl.get_theme_font("font")
	var size := lbl.get_theme_font_size("font_size")
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var h := font.get_height(size)
	return Rect2(Vector2(x0 + (width - w) / 2.0, lbl.position.y + (lbl.size.y - h) / 2.0), Vector2(w, h))


func _controls(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Control and not c.is_queued_for_deletion() and (c as Control).visible:
			out.append(c)
		_controls(c, out)


# ── §1 — THE FIGURES ──────────────────────────────────────────────────────────

func _s1_figures() -> void:
	print("\n§1 — the figures, the opening, the marks, the one writer")
	var off: Array = []
	for k in RULED:
		var v: Variant = _k(k)
		if v == null or absf(float(v) - float(RULED[k])) > 0.0001:
			off.append("%s %s (the designer's %s)" % [k, str(v), str(RULED[k])])
	if not _same(_marks(), RULED_MARKS):
		off.append("DECAY_MARKS %s (the designer's %s)" % [str(_marks()), str(RULED_MARKS)])
	print("    CHECKED %d figures against the designer's" % (RULED.size() + 1))
	ok(off.is_empty(), "§1: a figure is not the designer's: %s" % [off])
	_new_run()
	ok(int(_run.decay) == 0 and int(_run.decay_ward_slot) == -1,
		"§1: a new run opens at %d, ward slot %d — want 0 and -1" % [int(_run.decay), int(_run.decay_ward_slot)])
	_run.decay = 63
	_run.decay_ward_slot = 9
	_new_run()
	ok(int(_run.decay) == 0 and int(_run.decay_ward_slot) == -1, "§1: a second new run kept the last run's clock (%d, slot %d)" % [
		int(_run.decay), int(_run.decay_ward_slot)])
	# The marks: below the first none, at each one more, at the cap all.
	var cases: Array = [[0, 0]]
	var m := 0
	for mk in _marks():
		cases.append([int(mk) - 1, m])
		m += 1
		cases.append([int(mk), m])
	cases.append([_ki("DECAY_MAX"), _marks().size()])
	var bad: Array = []
	for c in cases:
		_run.decay = int(c[0])
		if int(_run.decay_mark()) != int(c[1]):
			bad.append("%d → mark %d (want %d)" % [int(c[0]), int(_run.decay_mark()), int(c[1])])
		var want_mult := 1.0 + _kf("DECAY_EVENT_GROWTH") * float(c[1])
		if absf(float(_run.decay_event_mult()) - want_mult) > 0.0001:
			bad.append("%d → event multiplier %.3f (want %.3f)" % [int(c[0]), float(_run.decay_event_mult()), want_mult])
	print("    CHECKED %d clock readings for their mark and their multiplier" % cases.size())
	ok(bad.is_empty(), "§1: a mark or a multiplier is wrong: %s" % [bad])
	# The one writer: clamped at both ends, and it says how far it really moved.
	_run.decay = _ki("DECAY_MAX") - 2
	var up := int(_run.add_decay(5))
	ok(up == 2 and int(_run.decay) == _ki("DECAY_MAX"), "§1: +5 two short of the cap moved %d to %d — want +2 to the cap" % [up, int(_run.decay)])
	_run.decay = 3
	var down := int(_run.add_decay(-10))
	ok(down == -3 and int(_run.decay) == 0, "§1: -10 at 3 moved %d to %d — want -3 to 0" % [down, int(_run.decay)])
	_run.decay = 0


# ── §2 — WHAT RAISES IT AND WHAT PUSHES IT BACK ───────────────────────────────

func _s2_raises() -> void:
	print("\n§2 — the step, the long fight, the push-backs, driven; the victory's doors held at their lines")
	_new_run()
	ok((_run.map as Array).size() > 1, "§2: a new run holds no map to step on")
	if (_run.map as Array).size() > 1:
		var was := int(_run.decay)
		_run.advance(0)
		ok(int(_run.decay) == was + _ki("DECAY_PER_STEP"), "§2: a step moved the clock %d → %d — want +%d" % [was, int(_run.decay), _ki("DECAY_PER_STEP")])
		_run.decay = _ki("DECAY_MAX") - 1
		_run.advance(0)
		ok(int(_run.decay) == _ki("DECAY_MAX"), "§2: a step one short of the cap left %d — want the cap" % int(_run.decay))
	ok(_body("res://scripts/run_state.gd", "advance").contains("add_decay(DECAY_PER_STEP)"),
		"§2: `advance` does not add the step through the one writer")
	# The long fight: a full ten turns past the bar earns each point.
	var bar := _ki("DECAY_LONG_FIGHT_TURNS")
	var step := _ki("DECAY_LONG_FIGHT_STEP")
	var turns_cases := [[bar - 1, 0], [bar, 0], [bar + step - 1, 0], [bar + step, 1], [bar + 2 * step + 3, 2]]
	var bad: Array = []
	for c in turns_cases:
		if int(_run.decay_long_fight_points(int(c[0]))) != int(c[1]):
			bad.append("%d turns → %d (want %d)" % [int(c[0]), int(_run.decay_long_fight_points(int(c[0]))), int(c[1])])
	ok(bad.is_empty(), "§2: the long fight's term is wrong: %s" % [bad])
	# The victory's door, every node kind that can be won, short and long.
	var cases := [
		["fight", bar, 30, 30, false], ["fight", bar + step, 30, 31, true], ["elite", bar + 3 * step, 30, 33, true],
		["miniboss", 20, 30, 30 - _ki("DECAY_MINIBOSS_PUSH"), true], ["boss", 20, 30, 30 - _ki("DECAY_ZONE_BOSS_PUSH"), true],
		["boss", 20, 4, 0, true], ["endboss", bar + step, 30, 31, true], ["endboss", 20, 30, 30, false],
		["miniboss", bar + step, 30, 30 + 1 - _ki("DECAY_MINIBOSS_PUSH"), true], ["boss", 20, 0, 0, false],
		# The fight's cost first, then the boss's push: one short of the cap, three points fed hold at the cap, then the push.
		["boss", bar + 3 * step, _ki("DECAY_MAX") - 1, _ki("DECAY_MAX") - _ki("DECAY_ZONE_BOSS_PUSH"), true]]
	var wrong: Array = []
	for c in cases:
		_run.decay = int(c[2])
		var line := String(_run.decay_after_victory(String(c[0]), int(c[1])))
		if int(_run.decay) != int(c[3]) or (line != "") != bool(c[4]):
			wrong.append("%s, %d turns, at %d → %d, line '%s' (want %d, %s)" % [c[0], c[1], c[2], int(_run.decay), line, c[3],
				"a line" if c[4] else "none"])
		elif line != "" and not line.contains("%d of %d" % [int(c[3]), _ki("DECAY_MAX")]):
			wrong.append("%s: the line '%s' does not say where the clock stands" % [c[0], line])
	_run.decay = 4
	var held := String(_run.decay_after_victory("boss", 20))
	if not held.contains("(-4)"):
		wrong.append("a zone boss at 4 said '%s' — want the 4 it really pushed back" % held)
	print("    CHECKED %d victories" % (cases.size() + 1))
	ok(wrong.is_empty(), "§2: the victory's door is wrong: %s" % [wrong])
	_run.decay = 0
	var b_end := _doc("res://scripts/battle.gd")
	var vic := b_end.find("var bargain := Run.claim_reward()")
	ok(vic >= 0 and _in_order(b_end.substr(vic, 2500), ["_decay_line = Run.decay_after_victory(node_type, _turns_taken)", "_spoil_row(rows, _decay_line)"]),
		"§2: the battle's victory does not ask the Decay's door after `claim_reward`, or does not say its line")
	# BATCH LK §1 — the victory card is rows: the line is a THE DECAY row (`_spoil_row`) on every card, and the end boss's
	# closing screen (`boss_text`, its run summary) still carries it as text.
	ok(_body("res://scripts/battle.gd", "_resolve_boss").contains("boss_text += \"\\n\\n\" + _decay_line")
			and _body("res://scripts/battle.gd", "_resolve_boss").contains("_spoil_row(rows, _decay_line)"),
		"§2: the boss's screen does not carry the Decay's line")
	var sim_end := _body("res://scripts/run_sim.gd", "on_battle_end")
	ok(_in_order(sim_end, ["run.claim_reward()", "run.decay_after_victory(node_type, int(battle._turns_taken))"]),
		"§2: the sim's victory does not ask the Decay's door after `claim_reward`")


# ── §3 — THE TWIST ────────────────────────────────────────────────────────────

func _s3_twist() -> void:
	print("\n§3 — the twist's pools, its predicate, never two, the walk's arm, the strip's head on a live board")
	var mods: Dictionary = _run.MODIFIERS
	var bands: Array = _k("DECAY_TWIST_BANDS")
	ok(bands.size() == _marks().size(), "§3: %d bands for %d marks" % [bands.size(), _marks().size()])
	var bad: Array = []
	var last := 0
	for mk in range(1, _marks().size() + 1):
		var pool: Array = _run.decay_twist_pool(mk)
		var band: Array = bands[mk - 1]
		var want: Array = []
		for id in mods:
			var sev := int(_run.modifier_severity(String(id)))
			if not bool(mods[id].get("opening_burst", false)) and sev >= int(band[0]) and sev <= int(band[1]):
				want.append(String(id))
		want.sort()
		var got := pool.duplicate()
		got.sort()
		if not _same(got, want):
			bad.append("mark %d: %s (want %s)" % [mk, str(got), str(want)])
		for id in pool:
			if int(_run.modifier_severity(String(id))) >= 5 or bool(mods[String(id)].get("opening_burst", false)):
				bad.append("mark %d draws %s" % [mk, id])
		if pool.size() < last or pool.is_empty():
			bad.append("mark %d's pool holds %d, the mark before %d" % [mk, pool.size(), last])
		last = pool.size()
		print("    mark %d: %d modifiers, severities %d–%d" % [mk, pool.size(), int(band[0]), int(band[1])])
	ok((_run.decay_twist_pool(0) as Array).is_empty(), "§3: below the first mark the pool is not empty")
	ok(bad.is_empty(), "§3: a mark's pool is wrong: %s" % [bad])
	# The predicate, over every node kind, at each mark and below, at every rung.
	var kinds := ["fight", "elite", "miniboss", "boss", "endboss", "merchant", "event", "blacksmith"]
	var wrong: Array = []
	_new_run()
	for rung in ["wanderer", "warden", "ruin"]:
		_run.difficulty = rung
		for d in [0, int(_marks()[0])]:
			_run.decay = d
			for t in kinds:
				var want: bool = d >= int(_marks()[0]) and t in (_k("DECAY_TWIST_NODES") as Array) and not bool(_run.offers_bargain(t))
				if bool(_run.arms_decay_twist(t)) != want:
					wrong.append("%s, %s, at %d: %s (want %s)" % [rung, t, d, str(_run.arms_decay_twist(t)), str(want)])
				if t in ["elite", "miniboss", "boss", "endboss"] and bool(_run.arms_decay_twist(t)):
					wrong.append("%s, %s, at %d: a fight with a bargain or a boss takes a twist" % [rung, t, d])
	ok(wrong.is_empty(), "§3: the twist's predicate is wrong: %s" % [wrong])
	ok(bool(_run.arms_decay_twist("fight")) or int(_run.decay_mark()) == 0, "§3: an ordinary fight past a mark takes no twist")
	# The arm: one twist, named on the encounter; never two.
	_run.difficulty = "warden"
	_run.decay = int(_marks()[1])
	_run.pending_modifier = ""
	_run.pending_reward = {}
	_run.encounter = {"type": "fight", "theme": "Warband", "enemies": ["raider", "raider", "archer"]}
	var armed := String(_run.arm_decay_twist("fight"))
	ok(armed != "" and String(_run.pending_modifier) == armed and _same(_run.encounter.get("decay_twist"), true)
		and (_run.decay_twist_pool(2) as Array).has(armed) and (_run.pending_reward as Dictionary).is_empty(),
		"§3: the arm laid '%s' (pending '%s', the encounter's flag %s, reward %s)" % [armed, _run.pending_modifier,
			str(_run.encounter.get("decay_twist")), str(_run.pending_reward)])
	ok(bool(_run.is_decay_twist(armed)) and not bool(_run.is_decay_twist("")), "§3: the twist laid is not read as the Decay's")
	var other := ""
	for id in mods:
		if String(id) != armed:
			other = String(id)
			break
	# And the flag decides, not the id: the same pending modifier on an encounter the Decay did not flag is not its twist.
	_run.encounter.erase("decay_twist")
	var unflagged := bool(_run.is_decay_twist(armed))
	_run.encounter["decay_twist"] = true
	ok(not bool(_run.is_decay_twist(other)) and not unflagged,
		"§3: a modifier the Decay did not lay ('%s', or '%s' with no flag) is read as its twist" % [other, armed])
	var again := String(_run.arm_decay_twist("fight"))
	ok(again == "" and String(_run.pending_modifier) == armed, "§3: a second arm laid '%s' over '%s' — never two at once" % [again, armed])
	_run.pending_modifier = "brittle" if mods.has("brittle") else String(mods.keys()[0])
	_run.encounter.erase("decay_twist")
	var over := String(_run.arm_decay_twist("fight"))
	ok(over == "" and not _run.encounter.has("decay_twist"), "§3: a twist was laid over a modifier already pending")
	# Ruin's boss keeps its fixed modifier and takes no twist.
	_run.difficulty = "ruin"
	_run.pending_modifier = ""
	_run.encounter = {"type": "boss", "theme": "Warband", "enemies": []}
	_run.arm_fixed_modifier("boss")
	var fixed := String(_run.pending_modifier)
	ok(fixed != "" and String(_run.arm_decay_twist("boss")) == "" and String(_run.pending_modifier) == fixed
		and not _run.encounter.has("decay_twist"), "§3: a Ruin boss's fixed modifier did not stand alone ('%s' → '%s')" % [fixed, _run.pending_modifier])
	_run.difficulty = "warden"
	_run.pending_modifier = ""
	_run.decay = 0
	# The walk's arm, held at its line: after the encounter, after the fixed modifier's arm, before the save.
	var press := _body("res://scripts/map_screen.gd", "_on_node_pressed")
	ok(_in_order(press, ["Run.advance(j)", "Run.encounter = {", "Run.arm_fixed_modifier(ty)", "Run.arm_decay_twist(ty)", "Run.save_run()",
		"if Run.offers_bargain(ty):"]), "§3: the map's step does not arm the twist after the fixed modifier and before the save")
	ok(_doc("res://scripts/run_sim.gd").contains("run.arm_fixed_modifier(ty)  # BATCH BM §5: rung 3's second twist\n\t\tif run.arm_decay_twist(ty) != \"\":"),
		"§3: the sim's walk does not arm the twist beside the fixed modifier")
	# THE STRIP's HEAD, on a live board: the Decay's twist, an imposed one, a bargain.
	var s: Node = await Gate.spawn(self, SPECS, {"deterministic": true})
	var twist: String = String((_run.decay_twist_pool(1) as Array)[0])
	var heads := {}
	var tips := {}
	for arm in ["decay", "imposed", "bargain"]:
		_run.pending_modifier = twist
		_run.encounter["decay_twist"] = true
		_run.pending_reward = {}
		if arm == "imposed":
			_run.encounter.erase("decay_twist")
		elif arm == "bargain":
			_run.pending_reward = {"id": "gold_bonus", "text": "the gate's"}
		s.call("_draw_bargain_strip")
		await Gate.frames(self, 1)
		var strip: Node = s.get("_bargain_strip")
		heads[arm] = ""
		tips[arm] = ""
		if strip != null:
			for c in strip.get_children():
				if c is Label and String((c as Label).text) in ["BARGAIN", "IMPOSED", "THE DECAY"]:
					heads[arm] = (c as Label).text
					var font: Font = (c as Label).get_theme_font("font")
					var w := font.get_string_size((c as Label).text, HORIZONTAL_ALIGNMENT_LEFT, -1, (c as Label).get_theme_font_size("font_size")).x
					ok(w <= (c as Label).size.x, "§3: the strip's head '%s' draws %.0f px in a %.0f px box" % [(c as Label).text, w, (c as Label).size.x])
				if c is Panel and (c as Panel).has_meta("bargain_chip"):
					tips[arm] = (c as Panel).tooltip_text
	print("    the strip's head: %s" % str(heads))
	ok(String(heads["decay"]) == "THE DECAY" and String(tips["decay"]).contains("The Decay laid it"),
		"§3: the Decay's twist is headed '%s', its hover saying nothing of the Decay" % heads["decay"])
	ok(String(heads["imposed"]) == "IMPOSED" and not String(tips["imposed"]).contains("The Decay"), "§3: an imposed modifier is headed '%s'" % heads["imposed"])
	ok(String(heads["bargain"]) == "BARGAIN" and not String(tips["bargain"]).contains("The Decay"), "§3: a bargain is headed '%s'" % heads["bargain"])
	_run.pending_modifier = ""
	_run.pending_reward = {}
	s.queue_free()
	await Gate.frames(self, 2)
	OS.set_environment("DOD_ENEMIES_OFF", "")


# ── §4 — THE EVENTS ───────────────────────────────────────────────────────────

func _s4_events() -> void:
	print("\n§4 — every event choice as the Decay makes it, the verb, the three choices")
	_new_run()
	var ids: Array = Events.ids()
	var before := JSON.stringify(Events._load())
	var checked := 0
	var harms := 0
	var labels := 0
	var bad: Array = []
	for id in ids:
		for c in Events.config(String(id)).get("choices", []):
			var choice: Dictionary = c
			_run.decay = 0
			if not _same(Events.choice_now(_run, choice), choice):
				bad.append("%s '%s': changed below the first mark" % [id, choice.get("label", "")])
			for mk in range(1, _marks().size() + 1):
				_run.decay = int(_marks()[mk - 1])
				var mult: float = 1.0 + _kf("DECAY_EVENT_GROWTH") * mk
				var now: Dictionary = Events.choice_now(_run, choice)
				checked += 1
				var fx0: Array = choice.get("effects", [])
				var fx1: Array = now.get("effects", [])
				if fx0.size() != fx1.size():
					bad.append("%s: %d effects became %d" % [id, fx0.size(), fx1.size()])
					continue
				var label := String(choice.get("label", ""))
				var want_label := label
				for i in fx0.size():
					var a: Dictionary = fx0[i]
					var b: Dictionary = fx1[i]
					var verb := String(a.get("effect", ""))
					var amt := float(a.get("amount", 0.0))
					var rest_a: Dictionary = a.duplicate()
					var rest_b: Dictionary = b.duplicate()
					rest_a.erase("amount")
					rest_b.erase("amount")
					if not _same(rest_a, rest_b):
						bad.append("%s: an effect's other keys moved (%s → %s)" % [id, str(a), str(b)])
					var want_amt := amt
					if verb == "gold" and amt < 0.0:
						var was := int(round(-amt))
						want_amt = -float(int(round(was * mult)))
						want_label = want_label.replace("-%d gold" % was, "-%d gold" % int(-want_amt)).replace(" %d gold" % was, " %d gold" % int(-want_amt))
						harms += 1
					elif verb == "gold_pct" and amt < 0.0:
						want_amt = amt * mult
						harms += 1
					elif verb == "damage_pct":
						want_amt = amt * mult
						want_label = want_label.replace("-%d%% health" % int(round(amt * 100.0)), "-%d%% health" % int(round(amt * mult * 100.0)))
						harms += 1
					if absf(float(b.get("amount", 0.0)) - want_amt) > 0.0001:
						bad.append("%s '%s' at mark %d: %s %.4f (want %.4f)" % [id, label, mk, verb, float(b.get("amount", 0.0)), want_amt])
				if String(now.get("label", "")) != want_label:
					bad.append("%s at mark %d: label '%s' (want '%s')" % [id, mk, now.get("label", ""), want_label])
				elif want_label != label:
					labels += 1
				var r0: Dictionary = choice.get("requires", {})
				var r1: Dictionary = now.get("requires", {})
				for rk in r0:
					var want_r: Variant = r0[rk]
					if String(rk) == "min_gold":
						want_r = int(round(float(r0[rk]) * mult))
					if not _same(r1.get(rk), want_r):
						bad.append("%s at mark %d: requires %s %s (want %s)" % [id, mk, rk, str(r1.get(rk)), str(want_r)])
				for key in choice:
					if not (String(key) in ["effects", "label", "requires"]) and not _same(now.get(key), choice[key]):
						bad.append("%s: the choice's %s moved" % [id, key])
	_run.decay = 0
	print("    CHECKED %d choices at a mark, over %d events: %d harms grown, %d labels rewritten" % [checked, ids.size(), harms, labels])
	ok(checked > 0 and harms > 0 and labels > 0, "§4: the corpus walk grew nothing (%d choices, %d harms, %d labels)" % [checked, harms, labels])
	ok(bad.is_empty(), "§4: a choice is not as the Decay makes it: %s" % [bad.slice(0, 6)])
	ok(JSON.stringify(Events._load()) == before, "§4: `choice_now` wrote the authored data")
	# The verb, through the one writer, never grown.
	_run.decay = 30
	var said := String(Events.apply(_run, {"effect": "decay", "amount": -EVENT_PUSH}))
	ok(int(_run.decay) == 30 - EVENT_PUSH and said.contains("-%d" % EVENT_PUSH), "§4: the verb at 30 left %d, said '%s'" % [int(_run.decay), said])
	_run.decay = 4
	said = String(Events.apply(_run, {"effect": "decay", "amount": -EVENT_PUSH}))
	ok(int(_run.decay) == 0 and said.contains("-4"), "§4: the verb at 4 left %d, said '%s' — want 0 and the 4 it moved" % [int(_run.decay), said])
	_run.decay = _ki("DECAY_MAX")
	var pushed: Dictionary = Events.choice_now(_run, {"label": "x", "effects": [{"effect": "decay", "amount": -EVENT_PUSH}]})
	ok(is_equal_approx(float(pushed["effects"][0]["amount"]), -float(EVENT_PUSH)), "§4: the Decay grew its own verb")
	_run.decay = 0
	# The three choices that lower it, each before the walk-away; no other choice moves it.
	var found: Array = []
	for id in ids:
		var ch: Array = Events.config(String(id)).get("choices", [])
		for i in ch.size():
			for fx in (ch[i] as Dictionary).get("effects", []):
				if String(fx.get("effect", "")) == "decay":
					found.append(String(id))
					ok(int(fx.get("amount", 0)) == -EVENT_PUSH, "§4: %s's choice moves the Decay by %s — the designer's -%d" % [id, str(fx.get("amount")), EVENT_PUSH])
					ok(i == ch.size() - 2 and ((ch[ch.size() - 1] as Dictionary).get("effects", []) as Array).is_empty(),
						"§4: %s's Decay choice does not stand right before the walk-away" % id)
					ok(Events.kind(String(id)) == "tradeoff", "§4: %s is not a tradeoff" % id)
	found.sort()
	var want := PUSH_EVENTS.duplicate()
	want.sort()
	ok(_same(found, want), "§4: the choices that lower the Decay stand in %s — want %s" % [str(found), str(want)])
	# The screen draws, greys and applies through the door, held at its lines.
	var es := _doc("res://scripts/event_screen.gd")
	ok(es.contains("var now: Dictionary = Events.choice_now(Run, choice)") and es.contains("btn.text = String(now[\"label\"])")
		and es.contains("var req: Dictionary = now.get(\"requires\", {})"), "§4: the event screen does not draw a choice as the Decay makes it")
	ok(_body("res://scripts/event_screen.gd", "_choose").contains("Events.choice_now(Run, choice).get(\"effects\", [])"),
		"§4: the event screen does not apply a choice as the Decay makes it")


func _event_at(id: String) -> Node:
	_run.pending_event = id
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	return current_scene


# The gold one effect takes from a purse of `purse`, applied through the event's own door.
func _gold_taken(fx: Dictionary, purse: int) -> int:
	_run.gold = purse
	Events.apply(_run, fx)
	return purse - int(_run.gold)


func _s4_screen() -> void:
	print("\n§4 — the event screen, driven at the first mark: a button and Escape each charge the grown figure, once")
	_new_run()
	_run.decay = int(_marks()[0])
	var mult: float = 1.0 + _kf("DECAY_EVENT_GROWTH")
	# A button: the first event whose first choice costs gold by one effect and moves the purse by no other, pressed by the
	# label it shows.
	var gid := ""
	var gat := -1
	for id in Events.ids():
		var ch: Array = Events.config(String(id)).get("choices", [])
		if gid == "" and not ch.is_empty():
			var golds := 0
			var at := -1
			var fx0: Array = (ch[0] as Dictionary).get("effects", [])
			for i in fx0.size():
				var v := String(fx0[i].get("effect", ""))
				if v in ["gold", "gold_pct", "relic_grant"]:
					golds += 1
					if v == "gold" and float(fx0[i].get("amount", 0.0)) < 0.0:
						at = i
			if golds == 1 and at >= 0:
				gid = String(id)
				gat = at
	ok(gid != "", "§4: no event's first choice costs gold by one effect alone — the button drive has nothing to press")
	if gid != "":
		var raw: Dictionary = Events.config(gid)["choices"][0]
		var cost := int(round(-float(raw["effects"][gat]["amount"])))
		var grown := int(round(cost * mult))
		var twice := int(round(grown * mult))
		var label := String(Events.choice_now(_run, raw)["label"])
		_run.gold = 500
		var s: Node = await _event_at(gid)
		var hit := Gate.press(s, [label])
		await Gate.frames(self, 2)
		print("    the button: %s, '%s', took %d (authored %d, grown %d, grown twice %d)" % [gid, hit, 500 - int(_run.gold), cost, grown, twice])
		ok(hit == label and label != String(raw["label"]) and 500 - int(_run.gold) == grown,
			"§4: the button '%s' on %s took %d — want the grown %d once (authored %d, twice %d)" % [hit, gid, 500 - int(_run.gold), grown, cost, twice])
	# Escape: a bane with one choice and no walk-away, whose cost is a cut of the purse.
	var bid := ""
	for id in Events.ids():
		var ch: Array = Events.config(String(id)).get("choices", [])
		if bid == "" and ch.size() == 1:
			var fx1: Array = (ch[0] as Dictionary).get("effects", [])
			if fx1.size() == 1 and String(fx1[0].get("effect", "")) == "gold_pct" and float(fx1[0].get("amount", 0.0)) < 0.0:
				bid = String(id)
	ok(bid != "", "§4: no one-choice event cuts the purse — the Escape drive has nothing to take")
	if bid != "":
		var rawb: Dictionary = Events.config(bid)["choices"][0]
		var fx_raw: Dictionary = rawb["effects"][0]
		var fx_now: Dictionary = Events.choice_now(_run, rawb)["effects"][0]
		var fx_twice: Dictionary = fx_now.duplicate()
		fx_twice["amount"] = float(fx_now["amount"]) * mult
		var want_raw := _gold_taken(fx_raw, 400)
		var want := _gold_taken(fx_now, 400)
		var want_twice := _gold_taken(fx_twice, 400)
		ok(want != want_raw and want != want_twice, "§4: the Escape drive cannot tell once from never or twice (%d, %d, %d)" % [want_raw, want, want_twice])
		_run.gold = 400
		var s2: Node = await _event_at(bid)
		var esc := InputEventAction.new()
		esc.action = "ui_cancel"
		esc.pressed = true
		s2.call("_unhandled_input", esc)
		await Gate.frames(self, 3)
		print("    Escape: %s took %d (authored %d, grown %d, grown twice %d)" % [bid, 400 - int(_run.gold), want_raw, want, want_twice])
		ok(400 - int(_run.gold) == want and String(_run.pending_event) == "",
			"§4: Escape on %s took %d — want the grown %d once (authored %d, twice %d)" % [bid, 400 - int(_run.gold), want, want_raw, want_twice])
	_run.decay = 0
	_run.pending_event = ""
	_run.clear_save()
	change_scene_to_file("res://scenes/main_menu.tscn")
	await Gate.frames(self, 2)


# ── §5 — THE WARD ─────────────────────────────────────────────────────────────

func _ward_button(shop: Node) -> Button:
	var all: Array = []
	_controls(shop, all)
	for c in all:
		if c is Button and (c as Button).has_meta("ward_the_road"):
			return c
	return null


func _s5_ward() -> void:
	print("\n§5 — the ward's door and its refusals; the Peddler's button, driven")
	_new_run()
	ok(int(_run.decay_ward_price()) == _ki("DECAY_WARD_PRICE"), "§5: with no discount the ward costs %d — want %d" % [int(_run.decay_ward_price()), _ki("DECAY_WARD_PRICE")])
	_run.gold = 200
	_run.decay = 0
	ok(String(_run.ward_refusal()).contains("stands at 0") and not bool(_run.ward_the_road()), "§5: the ward was not refused at 0")
	_run.decay = 30
	_run.gold = _ki("DECAY_WARD_PRICE") - 1
	ok(String(_run.ward_refusal()).contains("Needs %d gold" % _ki("DECAY_WARD_PRICE")) and not bool(_run.ward_the_road()), "§5: the ward was not refused short of gold")
	_run.gold = 200
	var spent := int((_run.tally as Dictionary).get("gold_spent", 0))
	ok(bool(_run.ward_the_road()) and int(_run.decay) == 30 - _ki("DECAY_WARD") and int(_run.gold) == 200 - _ki("DECAY_WARD_PRICE")
		and int(_run.decay_ward_slot) == int(_run.run_slot_number())
		and int((_run.tally as Dictionary).get("gold_spent", 0)) == spent + _ki("DECAY_WARD_PRICE"),
		"§5: the ward left the clock %d, the purse %d, the slot %d — want %d, %d, %d" % [int(_run.decay), int(_run.gold), int(_run.decay_ward_slot),
			30 - _ki("DECAY_WARD"), 200 - _ki("DECAY_WARD_PRICE"), int(_run.run_slot_number())])
	ok(String(_run.ward_refusal()).contains("once a visit") and not bool(_run.ward_the_road()), "§5: a second ward at one visit was not refused")
	var z0 := int(_run.zone_idx)
	_run.zone_idx = z0 + 1
	ok(int(_run.run_slot_number()) != int(_run.decay_ward_slot) and String(_run.ward_refusal()) == "",
		"§5: the next zone's Peddler at the same column was refused as the same visit ('%s')" % _run.ward_refusal())
	_run.zone_idx = z0
	# The Peddler's button: lit, pressed through the door, then dark with its reason.
	_new_run()
	_run.gold = 200
	_run.decay = 30
	_run.save_run()
	change_scene_to_file("res://scenes/shop.tscn")
	await Gate.frames(self, 4)
	var shop: Node = current_scene
	var b := _ward_button(shop)
	ok(b != null, "§5: the Peddler shows no Ward the Road button")
	if b == null:
		return
	ok(not b.disabled and b.text.contains("%dg" % _ki("DECAY_WARD_PRICE")) and b.text.contains("-%d" % _ki("DECAY_WARD")),
		"§5: the button reads '%s', disabled %s" % [b.text, str(b.disabled)])
	# Its box: inside the screen, clear of the title's and the gold line's words, and of every other button.
	var box := Rect2(b.global_position, b.size)
	ok(Rect2(0, 0, 1536, 864).encloses(box), "§5: the button's box %s leaves the screen" % str(box))
	var hits: Array = []
	var all: Array = []
	_controls(shop, all)
	for c in all:
		if c == b:
			continue
		if c is Button and Rect2((c as Control).global_position, (c as Control).size).intersects(box):
			hits.append("%s '%s'" % [c.get_class(), (c as Button).text])
		if c is Label and (String((c as Label).text) == "The Wandering Peddler" or String((c as Label).text).begins_with("Gold: ")):
			var words := _centred(c, (c as Label).text, (c as Control).global_position.x, (c as Control).size.x)
			if words.intersects(box):
				hits.append("the words '%s' at %s" % [(c as Label).text, str(words)])
	print("    the ward's box %s, CHECKED against %d controls" % [str(box), all.size()])
	ok(hits.is_empty(), "§5: the button overlaps %s" % [hits])
	b.pressed.emit()
	await Gate.frames(self, 2)
	ok(int(_run.decay) == 30 - _ki("DECAY_WARD") and int(_run.gold) == 200 - _ki("DECAY_WARD_PRICE"),
		"§5: the press left the clock %d and the purse %d" % [int(_run.decay), int(_run.gold)])
	var b2 := _ward_button(shop)
	ok(b2 != null and b2.disabled and b2.tooltip_text.contains("once a visit"), "§5: after the press the button is not dark with its reason")
	_run.decay_ward_slot = -1
	_run.decay = 0
	shop.call("_draw_screen")
	await Gate.frames(self, 2)
	var b3 := _ward_button(shop)
	ok(b3 != null and b3.disabled and b3.tooltip_text.contains("nothing to ward against"), "§5: at 0 the button is not dark with its reason")
	_run.decay = 30
	_run.gold = 10
	shop.call("_draw_screen")
	await Gate.frames(self, 2)
	var b4 := _ward_button(shop)
	ok(b4 != null and b4.disabled and b4.tooltip_text.contains("Needs"), "§5: short of gold the button is not dark with its reason")
	ok(_doc("res://scripts/shop_screen.gd").contains("if not Run.ward_the_road():"), "§5: the button does not buy through the one door")
	_run.clear_save()


# ── §6 — THE METER ────────────────────────────────────────────────────────────

func _s6_meter() -> void:
	print("\n§6 — the meter on the map, its hover, its place")
	_new_run()
	_run.decay = int(_marks()[1]) + 3
	_run.map_reentry = false
	_run.save_run()
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 6)
	Engine.time_scale = 1.0
	var mp: Node = current_scene
	var all: Array = []
	_controls(mp, all)
	var meters: Array = all.filter(func(c): return (c as Control).has_meta("decay_meter"))
	ok(meters.size() == 1, "§6: the map shows %d Decay meters — want one" % meters.size())
	if meters.size() != 1:
		_run.clear_save()
		return
	var m: Label = meters[0]
	ok(m.text == "Decay %d / %d" % [int(_run.decay), _ki("DECAY_MAX")], "§6: the meter reads '%s'" % m.text)
	var words := String(_run.decay_words())
	ok(m.tooltip_text == words and m.mouse_filter == Control.MOUSE_FILTER_STOP, "§6: the meter's hover is not the rule's words")
	var marks := PackedStringArray()
	for mk in _marks():
		marks.append(str(int(mk)))
	var tops := PackedStringArray()
	for bd in (_k("DECAY_TWIST_BANDS") as Array):
		tops.append(str(int((bd as Array)[1])))
	var need := ["THE DECAY — %d of %d, past mark 2 of %d" % [int(_run.decay), _ki("DECAY_MAX"), _marks().size()],
		"Each step on the map adds %d." % _ki("DECAY_PER_STEP"),
		"A won fight adds 1 more for every %d turns it runs past %d (every turn counts)." % [_ki("DECAY_LONG_FIGHT_STEP"), _ki("DECAY_LONG_FIGHT_TURNS")],
		"Past each mark (%s): every ordinary fight carries a twist, no reward, of severity up to %s;" % [", ".join(marks), ", ".join(tops)],
		"an event's gold costs and damage grow by %d%% a mark." % int(round(_kf("DECAY_EVENT_GROWTH") * 100.0)),
		"Beating the mini-boss takes off %d, a zone boss %d." % [_ki("DECAY_MINIBOSS_PUSH"), _ki("DECAY_ZONE_BOSS_PUSH")],
		"Ward the Road at the Peddler takes off %d for %d gold, once a visit." % [_ki("DECAY_WARD"), int(_run.decay_ward_price())]]
	var flat := _flat(words)
	var missing: Array = need.filter(func(n): return not flat.contains(n))
	var long_lines: Array = Array(words.split("\n")).filter(func(l): return String(l).length() > CEILING)
	print("    the hover: %d lines, %d needles" % [words.split("\n").size(), need.size()])
	ok(missing.is_empty(), "§6: the hover does not state the rule off the constants: %s" % [missing])
	ok(long_lines.is_empty(), "§6: a hover line runs past %d characters: %s" % [CEILING, long_lines])
	ok(not flat.to_lower().contains("party"), "§6: the hover says *party*")
	# Its place: on the screen, clear of the widest zone name, the readout's words and the burger.
	var box := Rect2(m.global_position, m.size)
	ok(Rect2(0, 0, 1536, 864).encloses(box), "§6: the meter's box %s leaves the screen" % str(box))
	var hits: Array = []
	var title: Label = null
	var sub: Label = null
	for c in all:
		if c is Label and String((c as Label).text) == String(_run.zone_name):
			title = c
		elif c is Label and String((c as Label).text).begins_with("Zone %d of" % (int(_run.zone_idx) + 1)):
			sub = c
		elif c is MenuButton and String((c as MenuButton).text) == "☰":
			if Rect2((c as Control).global_position, (c as Control).size).intersects(box):
				hits.append("the burger")
	ok(title != null and sub != null, "§6: the map's title or readout was not found")
	if title != null:
		var widest := ""
		var defs: Dictionary = _run.ZONE_DEFS
		for z in defs:
			var nm := String(defs[z]["name"])
			if _centred(title, nm, 0.0, title.size.x).size.x > _centred(title, widest, 0.0, title.size.x).size.x:
				widest = nm
		var tw := _centred(title, widest, title.global_position.x, title.size.x)
		if tw.intersects(box):
			hits.append("the widest zone name '%s' at %s" % [widest, str(tw)])
		print("    the widest zone name '%s' ends at x %.0f; the meter starts at x %.0f" % [widest, tw.end.x, box.position.x])
	if sub != null:
		var sw := _centred(sub, sub.text, sub.global_position.x, sub.size.x)
		if sw.intersects(box):
			hits.append("the readout '%s' at %s" % [sub.text, str(sw)])
	ok(hits.is_empty(), "§6: the meter overlaps %s" % [hits])
	_run.clear_save()


# ── §7 — THE SAVE ─────────────────────────────────────────────────────────────

func _s7_save() -> void:
	print("\n§7 — the clock, its ward and the twist's flag ride the save")
	_new_run()
	_run.decay = 37
	_run.decay_ward_slot = 5
	var twist: String = String((_run.decay_twist_pool(1) as Array)[0])
	_run.pending_modifier = twist
	_run.encounter = {"type": "fight", "theme": "Warband", "enemies": ["raider", "raider", "archer"], "decay_twist": true}
	_run.save_run()
	var f := FileAccess.open(_run.save_path, FileAccess.READ)
	var data: Dictionary = f.get_var(true)
	f.close()
	ok(int(data.get("version", 0)) == int(_run.SAVE_VERSION) and int(data.get("decay", -1)) == 37 and int(data.get("decay_ward_slot", -9)) == 5,
		"§7: the save holds version %s, decay %s, slot %s" % [str(data.get("version")), str(data.get("decay")), str(data.get("decay_ward_slot"))])
	_run.decay = 0
	_run.decay_ward_slot = -1
	_run.pending_modifier = ""
	_run.encounter = {}
	ok(bool(_run.load_run()) and int(_run.decay) == 37 and int(_run.decay_ward_slot) == 5 and bool(_run.is_decay_twist(twist)),
		"§7: the load brought back %d, slot %d, the twist %s" % [int(_run.decay), int(_run.decay_ward_slot), str(_run.is_decay_twist(twist))])
	# A save without the two keys — a v17 save's shape — opens at 0, unwarded.
	data.erase("decay")
	data.erase("decay_ward_slot")
	var w := FileAccess.open(_run.save_path, FileAccess.WRITE)
	w.store_var(data, true)
	w.close()
	ok(bool(_run.load_run()) and int(_run.decay) == 0 and int(_run.decay_ward_slot) == -1,
		"§7: a save without the Decay's keys opened at %d, slot %d — want 0 and -1" % [int(_run.decay), int(_run.decay_ward_slot)])
	data["decay"] = _ki("DECAY_MAX") * 5
	w = FileAccess.open(_run.save_path, FileAccess.WRITE)
	w.store_var(data, true)
	w.close()
	ok(bool(_run.load_run()) and int(_run.decay) == _ki("DECAY_MAX"), "§7: a clock past the cap loaded as %d" % int(_run.decay))
	_run.clear_save()
	_run.pending_modifier = ""
	_run.decay = 0


# ── §8 — THE BOT ──────────────────────────────────────────────────────────────

func _s8_bot() -> void:
	print("\n§8 — the bot's policy (DV43), driven through the player's doors")
	var shrine := "withered_shrine"
	var ids: Array = Events.ids()
	var marks_cases := [[int(_marks()[0]) + 5, true], [int(_marks()[0]) - 5, false]]
	for c in marks_cases:
		_new_run()
		_run.gold = 200
		_run.decay = int(c[0])
		_run.seen_events = ids.filter(func(i): return String(i) != shrine)
		# feat/event-debt-taker — an event drawn once a zone (`once_per_zone`) is not held out by being seen; it is booked
		# against the zone instead, so the shrine is the one event left here too.
		for oz in ids:
			if String(oz) != shrine and bool(Events.config(String(oz)).get("once_per_zone", false)):
				_run.run_flags[Events.zone_seen_flag(_run, String(oz))] = true
		var mult: float = _run.decay_event_mult()
		RunSim._resolve_event(_run)
		var took := String((_run.seen_events as Array).back()) if not (_run.seen_events as Array).is_empty() else ""
		ok(took == shrine, "§8: the sim met '%s', not the Withered Shrine" % took)
		if bool(c[1]):
			ok(int(_run.decay) == int(c[0]) - EVENT_PUSH and int(_run.gold) == 200 - int(round(_ki("DECAY_WARD_PRICE") * mult)),
				"§8: past a mark the bot left the clock %d and the purse %d — want the Decay's choice at its grown price (%d, %d)" % [
					int(_run.decay), int(_run.gold), int(c[0]) - EVENT_PUSH, 200 - int(round(_ki("DECAY_WARD_PRICE") * mult))])
		else:
			ok(int(_run.decay) == int(c[0]) and int(_run.gold) == 170,
				"§8: below a mark the bot left the clock %d and the purse %d — want its first open choice (%d, 170)" % [int(_run.decay), int(_run.gold), int(c[0])])
	# The merchant: at a mark and above the reserve it wards once; below a mark, or short, it does not.
	var reserve := int(RunSim.GOLD_RESERVE)
	var shop_cases := [[int(_marks()[0]) + 5, 500, true], [int(_marks()[0]) - 5, 500, false],
		[int(_marks()[0]) + 5, reserve + _ki("DECAY_WARD_PRICE") - 1, false]]
	for c in shop_cases:
		_new_run()
		_run.gold = int(c[1])
		_run.decay = int(c[0])
		var wards := int(RunSim.decay_wards)
		RunSim._shop_visit(_run)
		var warded := int(RunSim.decay_wards) - wards
		ok(warded == (1 if bool(c[2]) else 0) and (int(_run.decay) == int(c[0]) - _ki("DECAY_WARD")) == bool(c[2]),
			"§8: a merchant at %d with %d gold: the bot warded %d times, the clock %d" % [int(c[0]), int(c[1]), warded, int(_run.decay)])
	# `_lowers_decay` over the corpus: the three choices, and no other.
	var lowers: Array = []
	for id in ids:
		for ch in Events.config(String(id)).get("choices", []):
			if bool(RunSim._lowers_decay(ch)):
				lowers.append(String(id))
	lowers.sort()
	var want := PUSH_EVENTS.duplicate()
	want.sort()
	ok(_same(lowers, want), "§8: the bot reads %s as lowering the Decay — want %s" % [str(lowers), str(want)])
	ok(_body("res://scripts/run_sim.gd", "_resolve_event").contains("choices.append(Events.choice_now(run, c))"),
		"§8: the bot does not read every choice through the screen's door")
	# The census of record: DV43, a POLICY.
	var tsv := _doc("res://docs/reports/IU-bot-divergence.tsv")
	var row := ""
	for line in tsv.split("\n"):
		if String(line).begins_with("DV43\t"):
			row = line
	ok(row != "" and row.split("\t").size() >= 6 and String(row.split("\t")[5]) == "POLICY", "§8: the bot census holds no POLICY row DV43")
	_run.decay = 0


# ── §9 — THE DOCUMENTS ────────────────────────────────────────────────────────

func _s9_documents() -> void:
	print("\n§9 — the state and the master document, off the constants")
	var sentence := ("The Decay holds %d, with marks at %d, %d and %d; every step on the map adds %d, a won fight adds 1 more for every %d "
		+ "turns it ran past %d, the mini-boss's fall takes off %d and a zone boss's %d, Ward the Road takes off %d for %d gold, and past "
		+ "each mark an event's gold costs and harms grow by %d%%.") % [_ki("DECAY_MAX"), int(_marks()[0]), int(_marks()[1]), int(_marks()[2]),
		_ki("DECAY_PER_STEP"), _ki("DECAY_LONG_FIGHT_STEP"), _ki("DECAY_LONG_FIGHT_TURNS"), _ki("DECAY_MINIBOSS_PUSH"),
		_ki("DECAY_ZONE_BOSS_PUSH"), _ki("DECAY_WARD"), _ki("DECAY_WARD_PRICE"), int(round(_kf("DECAY_EVENT_GROWTH") * 100.0))]
	var state_md := _doc("res://docs/state.md")
	var master := _doc("res://docs/master.html")
	var st_bullet := _bullet(state_md, STATE_HEAD)
	var st_need: Array = ["run clock 0–%d" % _ki("DECAY_MAX"), "marks %d/%d/%d" % [int(_marks()[0]), int(_marks()[1]), int(_marks()[2])],
		"+%d per map step" % _ki("DECAY_PER_STEP"),
		"+1 per %d turns a won fight ran past %d" % [_ki("DECAY_LONG_FIGHT_STEP"), _ki("DECAY_LONG_FIGHT_TURNS")],
		"−%d mini-boss, −%d zone boss" % [_ki("DECAY_MINIBOSS_PUSH"), _ki("DECAY_ZONE_BOSS_PUSH")],
		"Ward the Road −%d for %d gold" % [_ki("DECAY_WARD"), _ki("DECAY_WARD_PRICE")],
		"costs/harms +%d%%" % int(round(_kf("DECAY_EVENT_GROWTH") * 100.0))]
	var st_missing: Array = st_need.filter(func(n): return not st_bullet.contains(n))
	ok(st_missing.is_empty(), "§9: the state does not state the Decay's figures off the constants: '%s'" % [st_missing])
	ok(_untagged(master).contains(sentence), "§9: the master document does not state the Decay's figures off the constants: '%s'" % sentence)


# ── §10 — THE PLAYER's FILES ──────────────────────────────────────────────────

func _s10_the_players_files() -> void:
	print("\n§10 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§10: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
