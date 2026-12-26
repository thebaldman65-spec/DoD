# feat/avenger-core — THE AVENGER, THE WARRIOR'S RETALIATION CORE RUNE (`docs/reports/LW.md`), driven in real fights.
#
#   §1  THE CORE AND ITS TABLES: the rune, its words, its figure; dealt, dropped and shown beside the Warrior's others; it brings
#       no card and moves no stat; built on Retaliation; the mark is no affliction and no Dispel takes it.
#   §2  WHAT MARKS: a plain hit, a Blocked, a Parried and an absorbed one, an area, a redirect (a taunt is §6).
#   §3  WHAT DOES NOT: a miss, a hit on another hero, a strike back, a move that deals no damage, a Warrior without the core.
#   §4  THE MARK: one at a time and refreshed; gone at the enemy's next turn, a lost turn's too; it outlasts its Warrior, and a
#       fallen Warrior lays none; no cleanse takes it.
#   §5  THE 20%: every hero's strike and a counter's, nobody else's, and the side blows Exposed does not raise are not raised.
#   §6  THE STARTING KIT: Mocking Blow and an enemy's own turn mark it, with nothing drafted.
#   §7  the player's files.
#
# What it cannot assert: whether the figure is right. It is the designer's starting value, and play reads it.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://lw_profile.json"
const SCRATCH_RELICS := "user://lw_relics.json"
# The Warrior's seat holds the Avenger alone, so no other core's Block, stance or meter is in the reading.
const PARTY := ["", "arcanist", "inquisitor", "sharpshooter"]

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_lw — the Avenger")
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
	_s1_tables()
	await _s2_what_marks()
	await _s3_what_does_not()
	await _s4_the_mark()
	await _s5_the_twenty()
	await _s6_starting_kit()
	Engine.time_scale = 1.0
	_s7_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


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


func _hero(scene: Node, key: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if String((h as BattleUnit).hero_key) == key and not (h as BattleUnit).is_companion:
			return h
	return null


func _corpus_ability(nm: String) -> Ability:
	for ab in Classes.ability_corpus():
		if ab.display_name == nm:
			return ab
	return null


func _foes(s: Node) -> Array:
	return (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)


func _done(s: Node) -> void:
	s.queue_free()
	await process_frame


func _core(id: String) -> Dictionary:
	var r: Dictionary = Runes.build(id)
	r["equipped"] = true
	return r


# A fight whose Warrior holds these cores, every body too deep to die, every die still.
func _fight(cores: Array = ["engine_avenger"], extra: Dictionary = {}) -> Node:
	var w := {"engines": cores.map(func(c): return _core(String(c)))}
	w.merge(extra)
	var s: Node = await Gate.spawn(self, PARTY, {"deterministic": true, "party": {0: w}})
	Engine.time_scale = 100.0
	for u in s.get("enemies") + s.get("heroes"):
		(u as BattleUnit).max_hp = 100000
		(u as BattleUnit).hp = 100000
		(u as BattleUnit).resists = {}
	return s


# One enemy's own basic blow, plain.
func _hit(s: Node, foe: BattleUnit, at: BattleUnit, counter := false) -> void:
	await s._resolve(foe, foe.abilities[0], at, "good", counter)


# Every hover drawn on a body's plate chips.
func _tips(u: BattleUnit, out: Array) -> void:
	for c in (u.get("_chips_root") as Node).get_children():
		if c is Control and not c.is_queued_for_deletion() and (c as Control).tooltip_text != "":
			out.append((c as Control).tooltip_text)


func _marked(u: BattleUnit) -> bool:
	return u.has_status("payback")


func _s1_tables() -> void:
	print("\n§1 — the core and its tables")
	var rune := Runes.build("engine_avenger")
	ok(String(rune.get("name", "")) == "Rune of the Avenger (core)" and String(rune.get("engine", "")) == "avenger"
		and String(Runes.config("engine_avenger")["scope"]) == "class:warrior", "§1: the rune is %s" % [rune])
	ok(Runes.is_engine_rune("engine_avenger") and Runes.engine_rune_id("avenger") == "engine_avenger", "§1: it is no core rune")
	ok(Classes.PAYBACK_PCT == 20, "§1: the figure is %d, the design's starting value is 20" % Classes.PAYBACK_PCT)
	var said := " ".join(Classes.engine_desc("avenger").split("\n"))
	ok(said == "Avenger: an enemy whose attack hits the Warrior, even if it is Blocked, Parried or absorbed, is marked for Payback until its next turn. Every hero's attacks deal 20% more damage to it.",
		"§1: the core's words are not the design's: %s" % said)
	var info: Array = (load("res://scripts/battle.gd") as Script).get_script_constant_map()["STATUS_INFO"]["payback"]
	var chip := "This enemy struck the Avenger. Every hero's attacks deal 20% more damage to it until its next turn."
	ok(" ".join(String(info[3]).split("\n")) == chip and String(info[0]) == "Payback", "§1: the chip reads %s" % [info])
	var ge: Dictionary = Glossary.entry("status_payback")
	ok("%s %s" % [ge.get("short", ""), ge.get("long", "")] == chip, "§1: the glossary's Payback, its short line and then its long, is not the chip's text")
	ok(Classes.engine_title("avenger") == "Avenger" and Classes.member_title({"key": "warrior", "class_core": "avenger",
		"engines": [_core("engine_avenger")], "spec": ""}).contains("Avenger"), "§1: a holder is not titled by it")
	# DEALT, OFFERED AND DROPPED WHERE HIS OTHERS ARE: in his class's list and in no other's, three dealt still.
	for ck in ["warrior", "mage", "cleric", "hunter"]:
		ok(Classes.class_engines(ck).has("avenger") == (ck == "warrior"), "§1: the %s's cores are %s" % [ck, Classes.class_engines(ck)])
	var dealt := 0
	for sd in 60:
		seed(sd)
		var deal: Array = _run.deal_engines({"key": "warrior"})
		ok(deal.size() == 3, "§1: a Warrior was dealt %d cores" % deal.size())
		dealt += int(deal.has("engine_avenger"))
	print("    dealt in %d of 60 hands of three" % dealt)
	ok(dealt > 0 and dealt < 60, "§1: the Avenger was in %d of 60 hands" % dealt)
	# IT BRINGS NO ABILITY AND MOVES NO STAT.
	ok(Classes.engine_enablers("avenger").is_empty() and Classes.engine_spec("avenger") == ""
		and (Runes.config("engine_avenger")["payload"] as Dictionary).is_empty() and not Classes.CORE_STATS.has("avenger"),
		"§1: the core brings a card or a stat")
	# BUILT ON RETALIATION, THE DESIGNER's READING (`docs/reports/LW.md`), a mechanic the Warrior leans on.
	ok(Classes.engine_builds("avenger") == ["retaliation"] and Classes.builds_of([], ["avenger"]) == ["retaliation"]
		and (Classes.CLASS_ACCESS["warrior"]["lean"] as Array).has("retaliation"), "§1: the core does not build Retaliation for the Warrior")
	# THE MARKS' CONVENTION, Common Foe's: the heroes' work, so no Dispel takes it and it is no affliction.
	var never: Array = (load("res://scripts/battle.gd") as Script).get_script_constant_map()["DISPEL_NEVER"]
	for sid in ["payback", "tracked"]:
		ok(never.has(sid) and not BattleUnit.DEBUFF_IDS.has(sid), "§1: %s is an affliction, or a Dispel may take it" % sid)


func _s2_what_marks() -> void:
	print("\n§2 — what marks")
	var s := await _fight()
	var w := _hero(s, "warrior")
	var mg := _hero(s, "mage")
	var f: BattleUnit = _foes(s)[0]
	var hp0 := w.hp
	await _hit(s, f, w)
	ok(w.hp < hp0 and _marked(f), "§2: a plain hit on the Warrior left no mark")
	ok(int(f.get_status("payback").get("turns", 0)) == 1 and String(f.get_status("payback").get("src_name", "")) == w.unit_name,
		"§2: the mark is %s" % [f.get_status("payback")])
	var tips: Array = []
	_tips(f, tips)
	var hover: Array = tips.filter(func(t): return String(t).begins_with("Payback"))
	ok(hover.size() == 1 and String(hover[0]).replace("\n", " ").contains(
			"This enemy struck the Avenger. Every hero's attacks deal 20% more damage to it until its next turn."),
		"§2: the plate's Payback chip does not hover the approved text: %s" % [hover])
	ok(_foes(s).filter(func(e): return _marked(e)).size() == 1, "§2: another enemy was marked with it")
	f.remove_status("payback")
	hp0 = w.hp
	w.block_chance = 10.0
	await _hit(s, f, w)
	w.block_chance = -10.0
	ok(w.hp == hp0 and _marked(f), "§2: a Blocked attack left no mark (%d lost)" % (hp0 - w.hp))
	f.remove_status("payback")
	hp0 = w.hp
	await _hit(s, f, w)
	var plain := hp0 - w.hp
	f.remove_status("payback")
	hp0 = w.hp
	w.parry_chance = 1.0
	await _hit(s, f, w)
	w.parry_chance = 0.0
	ok((hp0 - w.hp) * 2 < plain and _marked(f), "§2: a Parried attack left no mark (%d lost, %d plain)" % [hp0 - w.hp, plain])
	f.remove_status("payback")
	s._apply_status(w, "barrier", 3, 90000, 0, w)
	hp0 = w.hp
	await _hit(s, f, w)
	w.remove_status("barrier")
	ok(w.hp == hp0 and _marked(f), "§2: an absorbed attack left no mark (%d lost)" % (hp0 - w.hp))
	f.remove_status("payback")
	var sweep: Ability = f.abilities[0]
	sweep.aoe = true
	await s._resolve(f, sweep, mg, "good")
	sweep.aoe = false
	ok(_marked(f), "§2: an area attack aimed at the Mage that hit the Warrior left no mark")
	f.remove_status("payback")
	# REDIRECTED: Hold the Breach moves a blow aimed at the Mage onto him, and the blow is what marks.
	s._apply_status(w, "hold_breach", 1, 0, 0, w)
	await _hit(s, f, mg)
	w.remove_status("hold_breach")
	ok(_marked(f), "§2: a redirected attack left no mark")
	f.remove_status("payback")
	await _done(s)


func _s3_what_does_not() -> void:
	print("\n§3 — what does not")
	var s := await _fight()
	var w := _hero(s, "warrior")
	var f: BattleUnit = _foes(s)[0]
	f.no_cover = 0
	for m in [["blind", 3], ["dazed", 3], ["burn", 3]]:
		f.add_status(m[0], m[0], m[0], Color.WHITE, m[1])
	w.add_status("elusive", "Elusive", "El", Color.WHITE, 3)
	w.heat_haze = 50
	var hp0 := w.hp
	await _hit(s, f, w)
	ok(w.hp == hp0 and not _marked(f), "§3: a miss marked, or did not miss (%d lost)" % (hp0 - w.hp))
	f.no_cover = 1
	w.heat_haze = 0
	w.remove_status("elusive")
	for m2 in ["blind", "dazed", "burn"]:
		f.remove_status(m2)
	for ck in ["mage", "cleric", "hunter"]:
		var h := _hero(s, ck)
		hp0 = h.hp
		await _hit(s, f, h)
		ok(h.hp < hp0 and not _marked(f), "§3: a hit on the %s marked, or landed nothing" % ck)
	hp0 = w.hp
	await _hit(s, f, w, true)
	ok(w.hp < hp0 and not _marked(f), "§3: an enemy striking back marked, or landed nothing")
	var idle: Ability = Ability.make({"display_name": "LW Gesture", "damage": 0, "pressure": 5})
	await s._resolve(f, idle, w, "good")
	ok(not _marked(f), "§3: a move that deals no damage marked")
	await _hit(s, f, w)
	ok(_marked(f), "§3: the same enemy's plain attack then marks — the arms above proved nothing")
	await _done(s)
	# A WARRIOR WITHOUT THE CORE, plain and beside every other core he can hold.
	for id in Classes.class_engines("warrior"):
		if String(id) == "avenger":
			continue
		var b := await _fight([Runes.engine_rune_id(String(id))])
		var bw := _hero(b, "warrior")
		var bf: BattleUnit = _foes(b)[0]
		hp0 = bw.hp
		await _hit(b, bf, bw)
		ok(bw.hp < hp0 and not _marked(bf), "§3: a Warrior holding only %s marked" % id)
		await _done(b)


func _s4_the_mark() -> void:
	print("\n§4 — the mark")
	var s := await _fight()
	var w := _hero(s, "warrior")
	var mg := _hero(s, "mage")
	var f: BattleUnit = _foes(s)[0]
	await _hit(s, f, w)
	await _hit(s, f, w)
	ok(f.statuses.filter(func(x): return x.id == "payback").size() == 1 and int(f.get_status("payback").turns) == 1
		and f.status_stacks("payback") == 1, "§4: two hits left %s" % [f.statuses])
	ok(is_equal_approx(s._payback_mult(mg, f), 1.2), "§4: two hits pay %.2f" % s._payback_mult(mg, f))
	# NO CLEANSE TAKES IT, the enemy's own Rite or the heroes' Dispel (`DISPEL_NEVER`, not in `DEBUFF_IDS`).
	ok(f.dispel_one_debuff() == "" and _marked(f), "§4: a cleanse lifted the mark")
	# THE ENEMY'S NEXT TURN ENDS IT: the clock every turn runs, and the lost turns run it too.
	mg.tick_statuses()
	w.tick_statuses()
	ok(_marked(f), "§4: a hero's turn ended the mark")
	f.tick_statuses()
	ok(not _marked(f), "§4: the enemy's next turn left the mark standing")
	var loop := Gate.fn_body("scripts/battle.gd", "_run_battle", {})
	for lost in ["if u.has_status(\"stunned\"):\n\t\t\tu.remove_status(\"stunned\")", "if u.has_status(\"frozen\"):\n\t\t\tu.float_text"]:
		var at := loop.find(lost)
		var until := loop.find("continue", loop.find("u.next_time +=", at))
		ok(at > 0 and loop.substr(at, until - at).contains("u.tick_statuses()"), "§4: a turn lost at `%s` runs no clock" % lost.left(30))
	# THE WARRIOR FALLS: the mark stands and pays, and a blow at a fallen Warrior lays none.
	await _hit(s, f, w)
	w.hp = 0
	w._die()
	ok(w.dead and _marked(f) and is_equal_approx(s._payback_mult(mg, f), 1.2), "§4: the Warrior's fall ended the mark")
	var f2: BattleUnit = _foes(s)[1]
	var sweep: Ability = f2.abilities[0]
	sweep.aoe = true
	await s._resolve(f2, sweep, mg, "good")
	sweep.aoe = false
	ok(not _marked(f2), "§4: a fallen Warrior marked")
	f.tick_statuses()
	ok(not _marked(f), "§4: with the Warrior down the mark outlived the enemy's next turn")
	await _done(s)


# What one still strike by `h` takes off `f`.
func _strike(s: Node, h: BattleUnit, ab: Ability, f: BattleUnit) -> int:
	h.resource = h.max_resource
	h.second_resource = 0  # the Arcanist's Resonance climbs with every cast, and is not what is read here
	h.cooldowns.clear()
	f.pressure = 0
	f.hp = f.max_hp
	seed(11)
	await s._resolve(h, ab, f, "good")
	return f.max_hp - f.hp


func _s5_the_twenty() -> void:
	print("\n§5 — the 20%")
	var s := await _fight()
	var w := _hero(s, "warrior")
	var f: BattleUnit = _foes(s)[0]
	var f2: BattleUnit = _foes(s)[1]
	for ck in ["warrior", "mage", "cleric", "hunter"]:
		var h := _hero(s, ck)
		h.attack = 1000
		var bare := await _strike(s, h, h.abilities[0], f)
		s._apply_status(f, "payback", 1, 0, 0, w)
		var paid := await _strike(s, h, h.abilities[0], f)
		f.remove_status("payback")
		s._apply_status(f, "exposed", 1, 0, 0, w)
		var exposed := await _strike(s, h, h.abilities[0], f)
		f.remove_status("exposed")
		print("    the %s's basic: %d, marked %d, Exposed %d" % [ck, bare, paid, exposed])
		ok(bare > 100 and absf(paid - bare * 1.2) <= 3.0, "§5: the %s dealt %d marked against %d — want a fifth more" % [ck, paid, bare])
		ok(absf(exposed - bare * 1.15) <= 3.0, "§5: Exposed no longer raises the same strike by 15%% (%d of %d)" % [exposed, bare])
	# THE DOOR IS EXPOSED'S OWN, on the strike and on an ability's own blow, and is asked nowhere else.
	var door := Gate.fn_body("scripts/battle.gd", "_blow_ward", {})
	ok(door.contains("has_status(\"exposed\")") and door.contains("_payback_mult(attacker, strike_target)"), "§5: the two are not asked at one door")
	ok(Gate.count_whole(Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")), "_payback_mult(") == 2,
		"§5: Payback is asked at more than its one door")
	# NOT RAISED: an enemy's blow on a marked enemy, a hero's on an unmarked one, damage over time.
	s._apply_status(f, "payback", 1, 0, 0, w)
	ok(is_equal_approx(s._payback_mult(f2, f), 1.0) and is_equal_approx(s._payback_mult(w, f2), 1.0) and is_equal_approx(s._payback_mult(w, f), 1.2),
		"§5: Payback pays the wrong blow")
	s._apply_status(f, "poison", 3, 0, 50, _hero(s, "hunter"))
	f.get_status("poison").erase("fresh")
	f.hp = f.max_hp
	await s._dot_pass(f)
	var ticked := f.max_hp - f.hp
	f.remove_status("payback")
	f.hp = f.max_hp
	await s._dot_pass(f)
	ok(ticked > 0 and ticked == f.max_hp - f.hp, "§5: a tick dealt %d marked against %d" % [ticked, f.max_hp - f.hp])
	f.remove_status("poison")
	# HIS OWN COUNTER GETS IT: the parry that marks is answered by a blow on an enemy already marked.
	w.counter_attacks = true
	if s._find_ability(w, "Overpower") == null:
		w.abilities.append(_corpus_ability("Overpower"))
	var got: Array = []
	# The mark's own arrival spends dice before the counter rolls, so one seed is two different blows: the arms are read over many.
	for held in [true, false]:
		if not held:
			w.engines = []  # the counterfactual on the same body; the core itself is seated by the real spawn
		var sum := 0
		for sd in 24:
			f.remove_status("payback")
			f.pressure = 0
			f.hp = f.max_hp
			w.parry_chance = 1.0
			w.pressure = 0  # a Broken body cannot parry
			w.broken = false
			seed(sd)
			await _hit(s, f, w)
			w.parry_chance = 0.0
			sum += f.max_hp - f.hp
		got.append(sum / 24)
	print("    the counter to the parry that marked: %d, with no core %d" % got)
	ok(int(got[1]) > 100 and absf(int(got[0]) - int(got[1]) * 1.2) <= int(got[1]) * 0.05, "§5: the Warrior's own counter was not raised (%s)" % [got])
	await _done(s)


func _s6_starting_kit() -> void:
	print("\n§6 — the starting kit")
	var s := await _fight()
	var w := _hero(s, "warrior")
	var mock: Ability = s._find_ability(w, "Mocking Blow")
	ok(mock != null, "§6: a Warrior holding only the Avenger opens without Mocking Blow (%s)" % [w.abilities.map(func(a): return a.display_name)])
	if mock == null:
		await _done(s)
		return
	var f: BattleUnit = _foes(s)[0]
	await s._resolve(w, mock, f, "good")
	ok(f.has_status("mocked"), "§6: Mocking Blow mocked nobody")
	s.set("debug_enemies_off", false)
	# The enemy's own declared turn, aimed by its taunt.
	f.intent = {}
	f.cooldowns.clear()
	s._declare_intent(f)
	var hp0 := w.hp
	await s._enemy_turn(f)
	ok(w.hp < hp0 and _marked(f), "§6: the mocked enemy's own turn left no mark (%d lost; %s)" % [hp0 - w.hp, f.statuses.map(func(x): return x.id)])
	await _done(s)


func _s7_the_players_files() -> void:
	print("\n§7 — the player's files are as this gate found them")
	for p in _player:
		var was: Array = _player[p]
		var now_has := FileAccess.file_exists(p)
		ok(now_has == bool(was[0]), "§7: %s %s" % [p, "appeared" if now_has else "vanished"])
		# Asked of every file, present or not, so the count does not follow which files the lane's own user folder holds.
		ok(not (now_has and bool(was[0])) or FileAccess.get_file_as_bytes(p) == was[1], "§7: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
