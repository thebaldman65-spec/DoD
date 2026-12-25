# BATCH KX — MARROWFIRE, THE THIRD CONJUNCTION: SUNDER + BURN, AND THE FIRE EATS THE ARMOR (the designer's *Fire eats armor*,
# the design pass of 2–3 December; HU's re-cut of HS §4's Breach).
#
# What this gate asserts, section by section (`docs/reports/KX.md` has the working):
#
#   §1  THE DATA: the table holds Rupture, Seize and Marrowfire, in that order; Marrowfire is Sunder and Burn; its row is its own
#       (its chip `Mf`, no tag beside it, case set aside, every line inside the ceiling); it is an affliction; its half deepens
#       one step of Sunder a maker's turn, to the depth that leaves no armor — read off `SUNDER_STEP`, never written; the
#       glossary has it and the conjunctions entry names it (three at KX, four since KY); the designed ones stay unbuilt.
#   §2  IT FORMS, in either order, at the status door: one chip, second degree, both ingredients present, and the armor still cut
#       by the Sunder inside it exactly as by a Sunder alone; the log and the readout say it formed; no script writes a Sunder
#       around the door.
#   §3  THE FIRE EATS THE ARMOR: on the turn of the hero who made it the Sunder deepens one step, then a second, then holds at no
#       armor and says so — the armor read through `effective_armor` each time; another hero's turn deepens nothing; the bearer's
#       own pass deepens nothing while its maker stands; the readout books each step and the fight line carries them; the chip
#       shows the cut; a Sunder laid again at no armor leaves it there, and Rending Blows never makes one shallower; the Mage's
#       Burn completing it makes the Mage its maker; a Burn consumed leaves the Sunder at its depth, and a Sunder run out leaves
#       the Burn.
#   §4  NO MAKER STANDING: a Marrowfire an enemy made (on a hero) deepens on the bearer's own pass, after its Burn ticks, and one
#       whose maker has fallen; one on a companion never deepens, and its chip and the log say so.
#   §5  NOT HARD CONTROL: a boss and a Broken body deepen like any other.
#   §6  ONE INGREDIENT, ONE CONJUNCTION: a Burn landing where a Chill and a Sunder stand alone makes a Rupture (the table's
#       order); a Sunder landing on a Rupture stands alone, and a Chill on a Marrowfire (the first to form keeps its ingredient).
#   §7  THE DRAFT LABEL: Crushing Blow names Marrowfire's recipe, Fireball both of its own, and Called Shot and Sever feed it;
#       no other name the game holds is Marrowfire, and its near-misses are the set KX named (BR §1's sweep).
#   §8  THE RECORD: master.html, docs/design-rules.md's conjunction block and the state's Conjunctions bullet say Marrowfire is built.
#   §9  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a body stripped of its armor is worth the two cards —
# the design's, and balancing waits until the core systems are in — or how often a party assembles one; the designer's play is
# the instrument (HS §4's rule).
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const PARTY := ["berserker", "pyromancer", "holy", "mystic"]
const SCRATCH_PROFILE := "user://kx_profile.json"
const SCRATCH_RELICS := "user://kx_relics.json"
# THE DESIGN's STEP, held here as the ruling (*the Sunder deepens one step*): one step a maker's turn.
const DESIGN_STEPS := 1
# BATCH KY — Contagion's re-cut was built as Foxglove, a name of its own: its old id still carries no row, so it stays listed.
# BATCH KZ — Reckoning is built (Ruin + Stunned), so its id carries a row and leaves the list; Contagion's old id stays.
const STILL_DESIGNED := ["contagion"]
const CEILING := 44
# §7 — the name's own rows, and the near-misses KX's sweep named (BR §1; `docs/reports/KX.md`): *fire* and *arrow* sit inside it.
const OWN_NAMES := ["glossary:Marrowfire", "glossary id:status_marrowfire", "status:Marrowfire", "status id:marrowfire"]
const NEAR_MISSES := ["enemy ability:Arrow Shot", "glossary id:dmg_fire", "glossary:Fire", "rune id:chain_fire", "rune:Chain Fire"]

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH KX — MARROWFIRE: SUNDER + BURN, AND THE FIRE EATS THE ARMOR")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH),
		"§0: this process would write the PLAYER's run save — stopping before a step is taken")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	_s1_data()
	await _s2_forms()
	await _s3_the_fire_eats_the_armor()
	await _s4_no_maker()
	await _s5_not_hard_control()
	await _s6_one_conjunction()
	_s7_the_label()
	_s8_record()
	_s9_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────────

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


func _board() -> Node:
	var scene: Node = await Gate.spawn(self, PARTY, {"deterministic": true})
	Engine.time_scale = 50.0
	return scene


func _done(scene: Node) -> void:
	scene.set("_readout", null)
	scene.queue_free()
	await process_frame


func _hero_key(scene: Node, key: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if not (h as BattleUnit).is_companion and String((h as BattleUnit).hero_key) == key:
			return h
	return null


func _hero_by_name(scene: Node, spec_name: String) -> BattleUnit:
	for h in scene.get("heroes"):
		# LS: a hero is "Class · Core" now; the lineage's core is the name's last part.
		var un := String((h as BattleUnit).unit_name).to_lower()
		if un == spec_name.to_lower() or un.ends_with(" · " + spec_name.to_lower()):
			return h
	return null


# A hero's own statuses cleared, so a pass run on an enemy board reads only the body under test.
func _clean_hero_marrowfire(h: BattleUnit) -> void:
	h.statuses = []
	h._refresh_chips()


# The top-level ids standing on a body, in order — one per chip.
func _ids(u: BattleUnit) -> Array:
	var out: Array = []
	for s in u.statuses:
		out.append(String(s.id))
	return out


# A clean body with an armor to cut: no status, unbroken, its armor set so a step shows.
func _clean(u: BattleUnit) -> void:
	u.statuses = []
	u.broken = false
	u.broken_pending = false
	u.pressure = 0
	u.armor = 0.5
	u.max_hp = maxi(u.max_hp, 100000)
	u.hp = u.max_hp
	u._refresh_chips()


func _lay(scene: Node, target: BattleUnit, id: String, src: BattleUnit, turns := 3) -> void:
	var tick := 0
	if id == "burn":
		tick = int(scene.call("_dot_tick", "burn", src))
	scene.call("_apply_status", target, id, turns, 0, tick, src)


func _log_text(scene: Node) -> String:
	return String((scene.get("history") as RichTextLabel).get_parsed_text())


func _readout(scene: Node) -> RefCounted:
	var ro: RefCounted = load("res://scripts/readout.gd").new()
	ro.call("begin", _run, scene, scene.get("heroes"), false)
	scene.set("_readout", ro)
	return ro


# The armor a body would read under a Sunder this deep, from its own armor with no Sunder (`base`, read off `effective_armor`
# on the clean body, so every other term it carries is in it) and the figure the code holds — never retyped.
func _want_armor(base: float, depth: int) -> float:
	return base * maxf(1.0 - BattleUnit.SUNDER_STEP * depth, 0.0)


# ── §1 — THE DATA ────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the table, the row, the chip, the half, the glossary")
	var consts: Dictionary = (load("res://scripts/battle.gd") as Script).get_script_constant_map()
	var conj: Dictionary = consts.get("CONJUNCTIONS", {})
	var info: Dictionary = consts.get("STATUS_INFO", {})
	print("    the table: %s" % [conj])
	# BATCH KY — Foxglove is the fourth row, after Marrowfire: the three are still first, second and third, in that order.
	ok(conj.keys().slice(0, 3) == ["rupture", "seize", "marrowfire"], "§1: the table is not Rupture, Seize, then Marrowfire: %s" % [conj.keys()])
	var mf: Array = conj.get("marrowfire", [])
	ok(mf.size() == 2 and mf.has("sunder") and mf.has("burn"), "§1: Marrowfire is not Sunder and Burn: %s" % [mf])
	var row: Array = info.get("marrowfire", [])
	ok(row.size() >= 4 and String(row[0]) == "Marrowfire" and String(row[1]) == "Mf",
		"§1: Marrowfire's row is not its name and its chip Mf: %s" % [row.slice(0, 2)])
	var same: Array = []
	for sid in info:
		if String(info[sid][1]).to_lower() == "mf" and String(sid) != "marrowfire":
			same.append(sid)
	ok(same.is_empty(), "§1: another status wears Marrowfire's tag, case set aside: %s" % [same])
	var long: Array = []
	for ln in String(row[3] if row.size() >= 4 else "").split("\n"):
		if String(ln).length() > CEILING:
			long.append(ln)
	ok(row.size() >= 4 and long.is_empty(), "§1: a line of Marrowfire's row runs past %d: %s" % [CEILING, long])
	ok((BattleUnit.DEBUFF_IDS as Array).has("marrowfire"), "§1: Marrowfire is not an affliction (`DEBUFF_IDS`)")
	var deepen: Dictionary = consts.get("TICK_DEEPEN", {})
	ok(deepen == {"marrowfire": DESIGN_STEPS}, "§1: Marrowfire's half is not %d step a maker's turn: %s" % [DESIGN_STEPS, deepen])
	ok(not (consts.get("TICK_BREAK", {}) as Dictionary).has("marrowfire") and not (consts.get("FORM_LAYS", {}) as Dictionary).has("marrowfire"),
		"§1: Marrowfire also deals Break or lays a status as it forms")
	var fl := BattleUnit.sunder_floor_depth()
	print("    the floor: %d deep (%d%% a step)" % [fl, int(round(BattleUnit.SUNDER_STEP * 100))])
	ok(fl >= 1 and BattleUnit.SUNDER_STEP * fl >= 1.0 and BattleUnit.SUNDER_STEP * (fl - 1) < 1.0,
		"§1: the floor (%d) is not the first depth that leaves no armor" % fl)
	var bat := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var unit := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	ok(unit.contains("return ceili(1.0 / SUNDER_STEP)"), "§1: the floor is not read off Sunder's own figure")
	ok(Glossary.entry("status_marrowfire").size() > 0 and String(Glossary.entry("status_marrowfire").get("term", "")) == "Marrowfire",
		"§1: the glossary has no Marrowfire at the id its chip reads")
	var cj := String(Glossary.entry("conjunctions").get("long", ""))
	# BATCH KY — the entry names four since Foxglove; it still names Marrowfire.
	ok(cj.contains("ARE KNOWN SO FAR") and cj.contains("Marrowfire, Sunder and Burn"),
		"§1: the conjunctions entry does not name Marrowfire among those known")
	var built: Array = []
	for cid in STILL_DESIGNED:
		if info.has(cid) or conj.has(cid):
			built.append(cid)
	ok(built.is_empty(), "§1: a conjunction still designed carries a row: %s" % [built])
	ok(bat.contains("if TICK_DEEPEN.has(String(comp.id)):") and bat.contains("not (TICK_BREAK.has(String(comp.id)) or TICK_DEEPEN.has(String(comp.id)))"),
		"§1: Marrowfire's half has no dealer in `_dot_tick_rider`, or its maker's walk passes it by")


# ── §2 — IT FORMS ────────────────────────────────────────────────────────────

func _s2_forms() -> void:
	print("\n§2 — Sunder and Burn meeting on one body make a Marrowfire, and the Sunder inside still cuts")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var mage := _hero_key(scene, "mage")
	ok(war != null and mage != null and foes.size() >= 3, "§2: the board has no Warrior and Mage and three foes")
	if war == null or mage == null or foes.size() < 3:
		await _done(scene)
		return
	var ro := _readout(scene)
	var mname := String(scene.STATUS_INFO["marrowfire"][0])
	var ref: BattleUnit = foes[2]
	_clean(ref)
	_lay(scene, ref, "sunder", war)
	var one_alone: float = ref.effective_armor()
	for order in [["sunder", "burn"], ["burn", "sunder"]]:
		var e: BattleUnit = foes[0] if order[0] == "sunder" else foes[1]
		_clean(e)
		var base_e: float = e.effective_armor()
		var from := _log_text(scene).length()
		var first: BattleUnit = war if order[0] == "sunder" else mage
		var second: BattleUnit = mage if order[0] == "sunder" else war
		_lay(scene, e, String(order[0]), first)
		ok(e.composition_of(String(order[0])).is_empty(), "§2 (%s first): one ingredient alone made something" % order[0])
		_lay(scene, e, String(order[1]), second)
		var comp: Dictionary = e.composition_of("sunder")
		print("    %s then %s on %s: %s; armor %.3f (a Sunder alone %.3f)" % [order[0], order[1], e.unit_name, _ids(e), e.effective_armor(), one_alone])
		ok(String(comp.get("id", "")) == "marrowfire" and _ids(e).count("marrowfire") == 1 and not _ids(e).has("sunder")
			and not _ids(e).has("burn"), "§2 (%s first): the two did not become one Marrowfire chip: %s" % [order[0], _ids(e)])
		ok(BattleUnit.tier_of(comp) == 2 and e.has_status("sunder") and e.has_status("burn") and e.sunder_depth() == 1,
			"§2 (%s first): the Marrowfire is not second degree with both ingredients present, one deep" % order[0])
		ok(is_equal_approx(e.effective_armor(), one_alone) and is_equal_approx(e.effective_armor(), _want_armor(base_e, 1)),
			"§2 (%s first): the Sunder inside cuts %.3f where a Sunder alone cuts to %.3f" % [order[0], e.effective_armor(), one_alone])
		ok(String(comp.get("src_name", "")) == second.unit_name, "§2 (%s first): its maker is not %s, who completed it: %s" % [
			order[0], second.unit_name, comp.get("src_name", "")])
		ok(_log_text(scene).substr(from).contains("%s forms on %s" % [mname, e.unit_name]),
			"§2 (%s first): the log does not say the Marrowfire formed" % order[0])
	var rows: Array = (ro.get("_conj") as Array).filter(func(r): return String(r.get("id", "")) == "marrowfire")
	ok(rows.size() == 2, "§2: the readout did not book both Marrowfires: %s" % [rows])
	var rider := String(scene.call("_conjunction_rider", "marrowfire"))
	ok(rider.contains("Deepens the Sunder") and rider.contains("hero who made it"), "§2: the chip's line does not say the half and its maker: %s" % rider)
	# EVERY ROUTE A SUNDER TAKES HOLD BY GOES THROUGH THE DOOR (the Burn's, the Chill's and the Cripple's rule, widened at KX): no
	# script writes it with `add_status` by name, so no Sunder lands where its Burn would not meet it.
	var around: Array = []
	var read_n := 0
	for f in DirAccess.get_files_at("res://scripts"):
		if not String(f).ends_with(".gd"):
			continue
		read_n += 1
		for ln2 in preload("res://battle_source.gd").get_file_as_string("res://scripts/" + f).split("\n"):
			var code := String(ln2).split("#")[0]
			if code.contains("add_status(\"sunder\"") or code.contains("add_status('sunder'"):
				around.append("%s: %s" % [f, code.strip_edges()])
	print("    CHECKED %d scripts for a Sunder written around the door: %d found" % [read_n, around.size()])
	ok(read_n >= 10 and around.is_empty(), "§2: a Sunder is written around the status door: %s" % [around])
	await _done(scene)


# ── §3 — THE FIRE EATS THE ARMOR ─────────────────────────────────────────────

func _s3_the_fire_eats_the_armor() -> void:
	print("\n§3 — on its maker's turn the Sunder deepens a step, then a second, then holds at no armor")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var mage := _hero_key(scene, "mage")
	var ro := _readout(scene)
	var e: BattleUnit = foes[0]
	_clean(e)
	var base_e: float = e.effective_armor()
	_lay(scene, e, "burn", mage, 9)
	_lay(scene, e, "sunder", war, 9)
	var mname := String(scene.STATUS_INFO["marrowfire"][0])
	ok(String(e.composition_of("sunder").get("id", "")) == "marrowfire", "§3: the board made no Marrowfire")
	# Another hero's turn deepens nothing: the Warrior made it (his Sunder completed it).
	scene.call("_conj_maker_tick", mage)
	ok(e.sunder_depth() == 1, "§3: the turn of a hero who did not make it deepened the Sunder (%d)" % e.sunder_depth())
	# The bearer's own pass, its maker standing: the Burn ticks, the half waits for the maker.
	await scene._dot_pass(e)
	ok(e.sunder_depth() == 1, "§3: the bearer's own pass deepened the Sunder while its maker stands (%d)" % e.sunder_depth())
	var seen: Array = []
	for step in 3:
		var from := _log_text(scene).length()
		scene.call("_conj_maker_tick", war)
		var log_now := _log_text(scene).substr(from)
		seen.append([e.sunder_depth(), snappedf(e.effective_armor(), 0.001)])
		if step < 2:
			ok(e.sunder_depth() == 1 + DESIGN_STEPS * (step + 1) and is_equal_approx(e.effective_armor(), _want_armor(base_e, e.sunder_depth())),
				"§3: the maker's turn %d did not deepen the Sunder a step (%d deep, armor %.3f)" % [step + 1, e.sunder_depth(), e.effective_armor()])
			ok(log_now.contains("%s's %s burns — the Sunder deepens to %d" % [e.unit_name, mname, e.sunder_depth()]),
				"§3: the log does not say the Sunder deepened on turn %d" % (step + 1))
		else:
			ok(e.sunder_depth() == BattleUnit.sunder_floor_depth() and is_zero_approx(e.effective_armor()),
				"§3: past the floor the Sunder moved, or armor is left (%d deep, %.3f)" % [e.sunder_depth(), e.effective_armor()])
			ok(log_now.contains("no armor left to take"), "§3: at the floor the log does not say nothing is left to take")
	print("    depth and armor after each of the maker's turns: %s" % [seen])
	ok(String(e.composition_of("sunder").get("id", "")) == "marrowfire" and e.has_status("burn"),
		"§3: the deepening ended the Marrowfire or its Burn")
	var row: Array = (ro.get("_conj") as Array).filter(func(r): return String(r.get("id", "")) == "marrowfire")
	ok(not row.is_empty() and int(row[-1].get("deepened", -1)) == 2 and int(row[-1].get("ticks", -1)) == 3,
		"§3: the readout's row did not book two steps over three ticks: %s" % [row])
	var fl: Dictionary = ro.call("_fight_line", 1, false, false, "", [])
	var fl_mf: Array = (fl.get("conjunctions", []) as Array).filter(func(r): return String(r.get("name", "")) == mname)
	ok(not fl_mf.is_empty() and int(fl_mf[-1].get("deepened", -1)) == 2, "§3: the readout's fight line does not carry the steps: %s" % [fl_mf])
	# THE CHIP SHOWS THE CUT (the blocks' reader's H4): the Sunder's line inside the Marrowfire says what it takes now.
	var cut := mini(int(round(BattleUnit.SUNDER_STEP * 100.0)) * e.sunder_depth(), 100)
	var desc := String(e.composition_of("sunder").get("desc", ""))
	ok(desc.contains("Sunder -%d%% armor" % cut), "§3: the chip does not show the Sunder's cut (-%d%%): %s" % [cut, desc])
	# NEVER SHALLOWER: a Sunder laid again at no armor (a second Crushing Blow) leaves it at the floor, one chip; and Rending
	# Blows deepens only where its depth would rise.
	_lay(scene, e, "sunder", war, 9)
	ok(e.sunder_depth() == BattleUnit.sunder_floor_depth() and _ids(e).count("marrowfire") == 1 and is_zero_approx(e.effective_armor()),
		"§3: a Sunder laid again made the Marrowfire's shallower, or a second chip (%d deep, %s)" % [e.sunder_depth(), _ids(e)])
	var bat := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(bat.contains("if rb_to > rb_depth:"), "§3: Rending Blows no longer deepens only where the depth would rise")
	# THE OTHER MAKER: the Mage's Burn completing it makes the Mage its maker — his turn deepens it, the Warrior's does not.
	var e2: BattleUnit = foes[1]
	_clean(e2)
	var base_e2: float = e2.effective_armor()
	_lay(scene, e2, "sunder", war, 9)
	_lay(scene, e2, "burn", mage, 9)
	ok(String(e2.composition_of("sunder").get("src_name", "")) == mage.unit_name, "§3: the Mage's Burn completing it did not make him its maker")
	scene.call("_conj_maker_tick", war)
	var after_war := e2.sunder_depth()
	scene.call("_conj_maker_tick", mage)
	print("    the Mage its maker: %d deep after the Warrior's turn, %d after his own" % [after_war, e2.sunder_depth()])
	ok(after_war == 1 and e2.sunder_depth() == 1 + DESIGN_STEPS and is_equal_approx(e2.effective_armor(), _want_armor(base_e2, e2.sunder_depth())),
		"§3: with the Mage its maker, the Warrior's turn deepened it or the Mage's did not (%d, then %d)" % [after_war, e2.sunder_depth()])
	# A BURN CONSUMED leaves the Sunder alone at the depth the fire burned it to, cutting as deep.
	var d2 := e2.sunder_depth()
	e2.remove_status("burn")
	print("    its Burn consumed: %s, %d deep" % [_ids(e2), e2.sunder_depth()])
	ok(_ids(e2).has("sunder") and not _ids(e2).has("marrowfire") and not e2.has_status("burn") and e2.sunder_depth() == d2
		and is_equal_approx(e2.effective_armor(), _want_armor(base_e2, d2)),
		"§3: a consumed Burn did not leave the Sunder alone at its depth: %s, %d deep" % [_ids(e2), e2.sunder_depth()])
	# A SUNDER RUN OUT leaves the Burn alone, its own clock still running.
	var e3: BattleUnit = foes[2]
	_clean(e3)
	_lay(scene, e3, "burn", mage, 9)
	_lay(scene, e3, "sunder", war, 1)
	ok(String(e3.composition_of("burn").get("id", "")) == "marrowfire", "§3: the board made no Marrowfire to run out")
	e3.tick_statuses()
	print("    its Sunder run out: %s" % [_ids(e3)])
	ok(_ids(e3) == ["burn"] and not e3.has_status("sunder") and int(e3.get_status("burn").get("turns", 0)) > 0,
		"§3: a Sunder run out did not leave the Burn alone: %s" % [_ids(e3)])
	await _done(scene)


# ── §4 — NO MAKER STANDING ───────────────────────────────────────────────────

func _s4_no_maker() -> void:
	print("\n§4 — a Marrowfire no hero made deepens on its bearer's own pass, after its Burn ticks")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var enemy_src: BattleUnit = foes[1]
	_clean(war)
	war.armor = 0.5
	_lay(scene, war, "sunder", enemy_src, 9)
	_lay(scene, war, "burn", enemy_src, 9)
	var comp: Dictionary = war.composition_of("sunder")
	ok(String(comp.get("id", "")) == "marrowfire", "§4: an enemy's Sunder and Burn on a hero made no Marrowfire: %s" % [_ids(war)])
	ok(scene.call("_conj_maker", comp) == null, "§4: the hero's Marrowfire names a hero who made it")
	await scene._dot_pass(war)
	print("    the hero's Sunder after its own pass: %d deep" % war.sunder_depth())
	ok(war.sunder_depth() == 1 + DESIGN_STEPS, "§4: the bearer's own pass did not deepen the Sunder with no maker standing (%d)" % war.sunder_depth())
	# ITS MAKER FALLEN: a Marrowfire the Warrior made deepens on its bearer's own pass once he no longer stands.
	var mage := _hero_key(scene, "mage")
	var e: BattleUnit = foes[0]
	_clean(e)
	_lay(scene, e, "burn", mage, 9)
	_lay(scene, e, "sunder", war, 9)
	_clean_hero_marrowfire(war)
	await scene._dot_pass(e)
	var standing := e.sunder_depth()
	war.dead = true
	await scene._dot_pass(e)
	var fallen := e.sunder_depth()
	war.dead = false
	print("    its maker standing, the bearer's pass: %d deep; fallen: %d deep" % [standing, fallen])
	ok(standing == 1 and fallen == 1 + DESIGN_STEPS, "§4: with its maker fallen the bearer's pass did not take the step (%d, then %d)" % [standing, fallen])
	# THE REACH ON HEROES TODAY (the blocks' reader's H3; KX's reading 3, TO WATCH IN PLAY): which enemies lay each half on a hero.
	var en: Dictionary = JSON.parse_string(preload("res://battle_source.gd").get_file_as_string("res://data/enemies.json"))
	var both: Array = []
	for kind in en:
		var lays := {}
		for fa in (en[kind] as Dictionary).get("abilities", []):
			var sid := String(((fa as Dictionary).get("applies_status", {}) as Dictionary).get("id", ""))
			if sid in ["sunder", "burn"] and String((fa as Dictionary).get("target", "")) != "ally":
				lays[sid] = true
		if lays.size() == 2:
			both.append(String((en[kind] as Dictionary).get("unit_name", kind)))
	print("    an enemy laying both halves on heroes: %s" % [both])
	await _done(scene)
	# ON A COMPANION (the blocks' reader's M4; KU's Seize is the twin): a beast has no pass of its own, so a Marrowfire no standing
	# hero made never deepens — it forms, and its chip and the log say so; no hero's turn deepens it.
	var b2: Node = await Gate.spawn(self, ["swordmaster", "cryomancer", "holy", "beastmaster"], {"deterministic": true})
	Engine.time_scale = 50.0
	var bm := _hero_by_name(b2, "Beastmaster")
	ok(bm != null, "§4: the companion board fields no Beastmaster")
	if bm == null:
		await _done(b2)
		return
	await b2._do_summon(bm, "aguila")
	var comps: Array = b2.get("companions")
	ok(comps.size() > 0, "§4: the summon put no companion on the field")
	if comps.is_empty():
		await _done(b2)
		return
	var beast: BattleUnit = comps[0]
	var bfoe: BattleUnit = (b2.get("enemies") as Array)[0]
	_clean(beast)
	var bfrom := _log_text(b2).length()
	_lay(b2, beast, "sunder", bfoe, 9)
	_lay(b2, beast, "burn", bfoe, 9)
	var bcomp: Dictionary = beast.composition_of("sunder")
	for h in b2.get("heroes"):
		b2.call("_conj_maker_tick", h)
	print("    on %s (a companion): %s, %d deep after every hero's turn" % [beast.unit_name, _ids(beast), beast.sunder_depth()])
	ok(String(bcomp.get("id", "")) == "marrowfire" and beast.sunder_depth() == 1
		and String(bcomp.get("desc", "")).contains("A companion takes no turn of its own")
		and _log_text(b2).substr(bfrom).contains("a companion takes no turn of its own, so its Sunder never deepens"),
		"§4: a companion's Marrowfire deepened, or its chip and log do not say it never will: %s" % [_ids(beast)])
	await _done(b2)


# ── §5 — NOT HARD CONTROL ────────────────────────────────────────────────────

func _s5_not_hard_control() -> void:
	print("\n§5 — a boss and a Broken body deepen like any other")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var mage := _hero_key(scene, "mage")
	for kind in ["broken", "boss"]:
		var e: BattleUnit = foes[0] if kind == "broken" else foes[1]
		_clean(e)
		if kind == "boss":
			e.is_boss = true
		_lay(scene, e, "burn", mage, 9)
		_lay(scene, e, "sunder", war, 9)
		if kind == "broken":
			e.broken = true
		scene.call("_conj_maker_tick", war)
		ok(e.sunder_depth() == 1 + DESIGN_STEPS, "§5: a %s body's Sunder did not deepen (%d)" % [kind, e.sunder_depth()])
		if kind == "boss":
			e.is_boss = false
	await _done(scene)


# ── §6 — ONE INGREDIENT, ONE CONJUNCTION ─────────────────────────────────────

func _s6_one_conjunction() -> void:
	print("\n§6 — a Burn on a Chill and a Sunder makes a Rupture; a Sunder on a Rupture stands alone")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var mage := _hero_key(scene, "mage")
	var a: BattleUnit = foes[0]
	_clean(a)
	_lay(scene, a, "chilled", mage)
	_lay(scene, a, "sunder", war)
	_lay(scene, a, "burn", mage)
	print("    a Chill and a Sunder, then a Burn: %s" % [_ids(a)])
	ok(String(a.composition_of("burn").get("id", "")) == "rupture" and _ids(a).has("sunder") and not _ids(a).has("marrowfire"),
		"§6: the table's order did not make a Rupture and leave the Sunder alone: %s" % [_ids(a)])
	var b: BattleUnit = foes[1]
	_clean(b)
	_lay(scene, b, "burn", mage)
	_lay(scene, b, "chilled", mage)
	_lay(scene, b, "sunder", war)
	print("    a Rupture, then a Sunder: %s" % [_ids(b)])
	ok(_ids(b).has("rupture") and _ids(b).has("sunder") and not _ids(b).has("marrowfire"),
		"§6: a Sunder joined a Burn already inside a Rupture: %s" % [_ids(b)])
	# THE FIRST TO FORM KEEPS ITS INGREDIENT (KX's reading 2; the blocks' reader's H2): a Chill on a Marrowfire stands alone.
	var c: BattleUnit = foes[2]
	_clean(c)
	_lay(scene, c, "burn", mage)
	_lay(scene, c, "sunder", war)
	_lay(scene, c, "chilled", mage)
	print("    a Marrowfire, then a Chill: %s" % [_ids(c)])
	ok(_ids(c).has("marrowfire") and _ids(c).has("chilled") and not _ids(c).has("rupture"),
		"§6: a Chill took the Burn out of a Marrowfire: %s" % [_ids(c)])
	await _done(scene)


# ── §7 — THE DRAFT LABEL ─────────────────────────────────────────────────────

func _s7_the_label() -> void:
	print("\n§7 — the draft label names Marrowfire's recipe")
	var want := "Conjunction: Marrowfire (Sunder + Burn)"
	var cb := Array(Classes.conjunction_lines(Classes.pool_ability("Crushing Blow")))
	var fb := Array(Classes.conjunction_lines(Classes.pool_ability("Fireball")))
	print("    Crushing Blow: %s; Fireball: %s" % [cb, fb])
	ok(cb == [want], "§7: Crushing Blow does not read Marrowfire's recipe: %s" % [cb])
	ok(fb == ["Conjunction: Rupture (Burn + Chilled)", want, "Conjunction: Pitchfire (Tarred + Burn)"], "§7: Fireball (Burn) does not read its three recipes (LV: Pitchfire is the third): %s" % [fb])
	for nm in ["Called Shot", "Sever"]:
		ok(Classes.conj_feeds(Classes.pool_ability(nm)).has("sunder"), "§7: %s, which lays a Sunder in its own cast, is not named" % nm)
	# THE NAME, SWEPT AGAINST EVERY NAME THE GAME HOLDS (BR §1; `check_hp` §2f's populations and its reading of a near-miss, the
	# blocks' reader's M2): its own rows are the status's and the glossary's; every other exact name reds, and the near-misses
	# are held to the set KX named, so a new one reds until it is named (*Marrowfire* ships beside them, HP's *Dead Air* precedent).
	var pop: Array = []
	for rid in Runes.ids():
		pop.append(["rune", Runes.display_name(Runes.config(String(rid)))])
		pop.append(["rune id", String(rid)])
	for t in Runes.TEMPLATES:
		pop.append(["template", "Rune of %s" % String(t["noun"])])
	for ab in Classes.ability_corpus():
		pop.append(["ability", (ab as Ability).display_name])
	for n in Talents.tree():
		pop.append(["node", String((n as Dictionary).get("name", ""))])
	var foes: Dictionary = JSON.parse_string(preload("res://battle_source.gd").get_file_as_string("res://data/enemies.json"))
	for kind in foes:
		pop.append(["enemy", String((foes[kind] as Dictionary).get("unit_name", ""))])
		for fa in (foes[kind] as Dictionary).get("abilities", []):
			var fan := String((fa as Dictionary).get("display_name", ""))
			if not pop.has(["enemy ability", fan]):
				pop.append(["enemy ability", fan])
	for ge in Glossary.entries():
		pop.append(["glossary", String((ge as Dictionary).get("term", ""))])
		pop.append(["glossary id", String((ge as Dictionary).get("id", ""))])
	for item_id in _run.ITEM_INFO:
		pop.append(["item", String((_run.ITEM_INFO[item_id] as Array)[0])])
	for relic_id in Relics.POOL:
		pop.append(["relic", String((Relics.POOL[relic_id] as Dictionary).get("name", ""))])
		pop.append(["relic id", String(relic_id)])
	var sinfo: Dictionary = (load("res://scripts/battle.gd") as Script).get_script_constant_map().get("STATUS_INFO", {})
	for sid in sinfo:
		pop.append(["status", String((sinfo[sid] as Array)[0])])
		pop.append(["status id", String(sid)])
	for tag in Classes.TAG_ORDER:
		pop.append(["tag", String(tag)])
	var kinds := {}
	for row0 in pop:
		kinds[String(row0[0])] = int(kinds.get(String(row0[0]), 0)) + 1
	var exact: Array = []
	var near: Array = []
	for row in pop:
		var tag_row := "%s:%s" % [row[0], row[1]]
		if OWN_NAMES.has(tag_row):
			continue
		var nl := String(row[1]).to_lower()
		if nl == "marrowfire" and not String(row[0]).ends_with(" id"):
			exact.append(tag_row)
		elif nl == "marrowfire" or _near_name("marrowfire", nl.replace("_", " ")):
			if not near.has(tag_row):
				near.append(tag_row)
	near.sort()
	var own_found := OWN_NAMES.filter(func(o): return pop.any(func(r): return "%s:%s" % [r[0], r[1]] == o))
	print("    CHECKED %d names in %d populations: %s" % [pop.size(), kinds.size(), kinds])
	print("    Marrowfire: its own %s; exact elsewhere %s; near %s" % [own_found, exact, near])
	ok(pop.size() > 1300 and kinds.size() == 15 and kinds.values().all(func(c): return int(c) > 0),
		"§7: the sweep read %d names in %d populations (%s) — not the game's" % [pop.size(), kinds.size(), kinds])
	ok(own_found == OWN_NAMES and exact.is_empty(), "§7: the name Marrowfire is not the status's own: own %s, elsewhere %s" % [own_found, exact])
	ok(near == NEAR_MISSES, "§7: Marrowfire near-misses %s — the named set is %s" % [near, NEAR_MISSES])


# A NEAR-MISS, WORD BY WORD — `check_ho` §5e's reading, as `check_hp` §2f holds it (BR §1): two names are near when a word of four
# letters or more in one is a word of the other, sits inside it, or shares its stem.
func _near_name(a: String, b: String) -> bool:
	for wa in _words(a):
		for wb in _words(b):
			if wa == wb or wa.contains(wb) or wb.contains(wa):
				return true
			var n := 0
			while n < mini(wa.length(), wb.length()) and wa[n] == wb[n]:
				n += 1
			if n >= maxi(4, mini(wa.length(), wb.length()) - 1) or n >= 5:
				return true
	return false


func _words(text: String) -> Array:
	var out: Array = []
	var cur := ""
	for ch in text + " ":
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			cur += ch
		else:
			if cur.length() >= 4:
				out.append(cur)
			cur = ""
	return out


# ── §8 — THE RECORD ──────────────────────────────────────────────────────────

func _flat(t: String) -> String:
	var rx := RegEx.new()
	rx.compile("\\s+")
	return rx.sub(t, " ", true)


func _s8_record() -> void:
	print("\n§8 — the documents say Marrowfire is built, and the designed ones are not")
	var master := _flat(preload("res://battle_source.gd").get_file_as_string("res://docs/master.html"))
	# BATCH KY — four are in the game since Foxglove; the row is still Marrowfire's.
	ok(master.contains("<tr><td>Marrowfire</td>") and master.contains("are in the game"),
		"§8: master.html has no Marrowfire row, or its conjunction block does not say which are in the game")
	var rules := preload("res://battle_source.gd").get_file_as_string("res://docs/design-rules.md")
	var c_at := rules.find("### Conjunctions: two afflictions on one body make a third [")
	var cblk := _flat(rules.substr(c_at, rules.find("\n### ", c_at + 10) - c_at)) if c_at >= 0 else ""
	# BATCH KY — Contagion's re-cut is built as Foxglove, so the one still designed is Reckoning.
	# BATCH KZ — Reckoning is the fifth, built: the block says so where it said *designed*.
	# DOCS CLEANUP — the rule moved to docs/design-rules.md; the block names the five that ship.
	ok(cblk.contains("Marrowfire (Sunder + Burn)") and cblk.contains("Reckoning (Ruin + Stunned)"),
		"§8: docs/design-rules.md's conjunction block does not say Marrowfire is built, or that Reckoning is")
	var state := preload("res://battle_source.gd").get_file_as_string("res://docs/state.md")
	var st_at := state.find("\n- **Conjunctions** — ")
	var st_bullet := state.substr(st_at, state.find("\n", st_at + 1) - st_at) if st_at >= 0 else ""
	ok(st_bullet.contains("Marrowfire (Sunder+Burn: Sunder deepens a step each maker turn"),
		"§8: docs/state.md's conjunction block does not say Marrowfire is built, or still holds it pending")


# ── §9 — THE PLAYER's FILES ─────────────────────────────────────────────────

func _s9_the_players_files() -> void:
	print("\n§9 — the player's files are as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var bytes: PackedByteArray = _player[p][1]
		if had:
			ok(FileAccess.file_exists(p) and FileAccess.get_file_as_bytes(p) == bytes, "§9: %s was rewritten" % p)
		else:
			ok(not FileAccess.file_exists(p), "§9: %s was created" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
