# feat/content-batch-1 — THE DESIGNER's ELEVEN DESIGNS OF 24 DECEMBER (`docs/reports/LV.md`), each driven in a real fight.
#
#   §1  THE FIGURES AND THE TABLES: every starting value of the design, read off the cards, the constants and the rune payloads;
#       the shelves, the conjunction's place, the mechanic rows.
#   §2  TAR PIT AND TARRED: the pit waits, springs on the next enemy to act and lays no Stun; a Burn laid on the body lasts
#       twice as long whoever lays it; the Hunter's attack lights it once, a companion's and another hero's do not.
#   §3  HUNT BY FIRELIGHT: a blow that cannot crit crits at the rune's share against a Burning body, whoever lit it.
#   §4  BRAND OF JUDGMENT: Ruin on each attack at a hero, once an attack, with no Old Gods holder here; a counter lays none.
#   §5  OVERFLOWING GRACE: a Renewal's overflow becomes a ward to the cap and no further, topped up; an ordinary heal feeds none.
#   §6  SANCTIFIED WARD: a ward an enemy's blow breaks is answered with half its full value; a tick that breaks one is not.
#   §7  BLOOM: a Renewal pays what it had left and half again and ends; a hero with none heals a tenth of the Cleric's maximum.
#   §8  BLOOD FOR RAGE AND HOLD THE BREACH: once a Break of his own; the redirect, and what is not redirected.
#   §9  BREAKING TIDE: every hero's wait cut by its share, the acting hero's when his next turn is set.
#   §10 PITCHFIRE: it forms after the five, removes neither ingredient, and its Burn is not resisted while a weakness is read.
#   §11 THE CHIP: every ingredient line of every conjunction states its effect.
#   §12 the player's files.
#
# What it cannot assert: whether the figures are right. They are the designer's starting values, and play reads them.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://lv_profile.json"
const SCRATCH_RELICS := "user://lv_relics.json"
# A party with no Old Gods holder and no Emberkeep, so Ruin and a Burn's turns are the designs' own.
const PARTY := ["warden", "arcanist", "inquisitor", "sharpshooter"]

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _consts_cache := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_lv — the eleven designs")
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
	await _s2_tar_pit()
	await _s3_firelight()
	await _s4_brand()
	await _s5_grace()
	await _s6_sanctified()
	await _s7_bloom()
	await _s8_warrior()
	await _s9_tide()
	await _s10_pitchfire()
	await _s11_chip()
	Engine.time_scale = 1.0
	_s12_the_players_files()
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


func _consts() -> Dictionary:
	if _consts_cache.is_empty():
		_consts_cache = (load("res://scripts/battle.gd") as Script).get_script_constant_map()
	return _consts_cache


func _worn(id: String) -> Dictionary:
	var r: Dictionary = Runes.build(id)
	r["equipped"] = true
	return r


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


# A fight with these cards carried and runes worn, every body too deep to die, every die still.
func _fight(cards: Dictionary = {}, runes: Dictionary = {}, crest: Array = []) -> Node:
	var over := {}
	for seat in 4:
		var d := {}
		if cards.has(seat):
			d["bm_abilities"] = cards[seat]
			d["bm_equipped"] = cards[seat]
		if runes.has(seat):
			d["runes"] = (runes[seat] as Array).map(func(r): return _worn(r))
		if not d.is_empty():
			over[seat] = d
	var s: Node = await Gate.spawn(self, PARTY, {"deterministic": true, "party": over,
		"party_runes": crest.map(func(r): return _worn(r))})
	Engine.time_scale = 100.0
	for u in s.get("enemies") + s.get("heroes"):
		(u as BattleUnit).max_hp = 100000
		(u as BattleUnit).hp = 100000
		(u as BattleUnit).resource = 99999 if (u as BattleUnit).hero_key != "warrior" else 0
		(u as BattleUnit).resists = {}
	return s


func _foes(s: Node) -> Array:
	return (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)


func _done(s: Node) -> void:
	s.queue_free()
	await process_frame


# The same worn rune with nobody here building its mechanic: what it paid with a builder it must not pay.
func _fight_unbuilt(rune: String, seat: int) -> Node:
	var s := await _fight({}, {seat: [rune]})
	s.set("_mech_builds", [])
	return s


func _s1_tables() -> void:
	print("\n§1 — the figures and the tables")
	var m := _consts()
	for row in [["Tar Pit", 20, 3, "hunter"], ["Brand of Judgment", 25, 3, "cleric"], ["Bloom", 20, 3, "cleric"]]:
		var ab := _corpus_ability(row[0])
		ok(ab != null and ab.cost == row[1] and ab.cooldown == row[2], "§1: %s is not cost %d, cooldown %d" % [row[0], row[1], row[2]])
		ok((Classes.CLASS_DRAFT_POOLS[row[3]] as Array).has(row[0]), "§1: %s is not on the %s's class shelf" % [row[0], row[3]])
		ok(ab != null and not Classes.resolve_figures(ab.description).contains("{="), "§1: %s's text leaves a figure unresolved" % row[0])
	for c in [["TARRED_TURNS", 5], ["TARRED_BURN_MULT", 2], ["TARRED_BURN_TURNS", 1], ["JUDGMENT_BRAND_TURNS", 3],
			["JUDGMENT_BRAND_RUIN", 2], ["BLOOM_BONUS", 0.5], ["BLOOM_FLAT_PCT", 0.1], ["OVERFLOWING_GRACE_TURNS", 3]]:
		ok(is_equal_approx(float(m.get(c[0], -1)), float(c[1])), "§1: %s is %s, the design's is %s" % [c[0], m.get(c[0]), c[1]])
	for r in [["hunt_by_firelight", 15, "class:hunter"], ["overflowing_grace", 20, "class:cleric"], ["sanctified_ward", 50, "class:cleric"],
			["blood_for_rage", 25, "class:warrior"], ["hold_the_breach", 1, "class:warrior"], ["breaking_tide", 25, "party"]]:
		var cfg := Runes.config(r[0])
		ok(int((cfg["payload"]["stat"] as Dictionary)["rune_" + String(r[0])]) == r[1] and String(cfg["scope"]) == r[2],
			"§1: %s's payload or scope is not the design's (%s)" % [r[0], cfg])
	var conj: Dictionary = m["CONJUNCTIONS"]
	ok(conj.keys().size() == 6 and String(conj.keys()[5]) == "pitchfire" and conj["pitchfire"] == ["tarred", "burn"],
		"§1: Pitchfire is not the sixth row, Tarred and Burn (%s)" % [conj])
	ok(Classes.mechanic_builds("Tar Pit") == ["burn"] and Classes.mechanic_builds("Brand of Judgment") == ["retaliation"]
		and Runes.mechanic_read("sanctified_ward") == "ward" and Runes.mechanic_read("overflowing_grace") == "renewal"
		and Runes.mechanic_read("hunt_by_firelight") == "burn" and Runes.mechanic_read("blood_for_rage") == ""
		and Runes.mechanic_read("hold_the_breach") == "" and Runes.mechanic_read("breaking_tide") == "",
		"§1: a mechanic row does not hold what the design makes of its piece")
	# THE DOORS: each of the three that wait is rolled and seated with a builder here and neither without one.
	_run.sim_run = false
	_run.new_run(["warrior", "mage", "cleric", "hunter"], [], "standard")
	for d in [["hunt_by_firelight", 3, "burn"], ["overflowing_grace", 2, "renewal"], ["sanctified_ward", 2, "ward"]]:
		var mem: Dictionary = _run.party[d[1]]
		ok(Runes.eligible_ids(mem, [], [d[2]]).has(d[0]) and not Runes.eligible_ids(mem, [], []).has(d[0])
			and Runes.sits_out(d[0], [], [], []) and not Runes.sits_out(d[0], [], [], [d[2]]),
			"§1: %s does not wait on a %s builder at the roll and the seat" % [d[0], d[2]])
	ok(Runes.sits_out("sanctified_ward", [], ["vow_of_silence"], ["ward"]), "§1: Sanctified Ward does not sit out beside Vow of Silence")


func _s2_tar_pit() -> void:
	print("\n§2 — Tar Pit and Tarred")
	var s := await _fight({3: ["Tar Pit"]})
	var hn := _hero(s, "hunter")
	var mg := _hero(s, "mage")
	var f: BattleUnit = _foes(s)[0]
	var f2: BattleUnit = _foes(s)[1]
	await s._resolve(hn, _corpus_ability("Tar Pit"), hn, "good")
	ok(hn.tar_pit_armed and not f.has_status("tarred"), "§2: a cast pit is not lying in wait")
	ok(not s._ability_usable(hn, _corpus_ability("Tar Pit")), "§2: a second pit may be laid while one waits (one trap slot)")
	s._tar_pit_tick(f)
	ok(int(f.get_status("tarred").get("turns", 0)) == 5 and not f.has_status("stunned") and not hn.tar_pit_armed,
		"§2: the spring left %s" % [f.statuses.map(func(x): return [x.id, x.turns])])
	s._tar_pit_tick(f2)
	ok(not f2.has_status("tarred"), "§2: a spent pit sprang twice")
	s._apply_status(f2, "burn", 3, 0, 5, mg)
	f.remove_status("tarred")
	s._apply_status(f, "tarred", 5, 0, 0, hn)
	s._apply_status(f, "burn", 3, 0, 5, mg)
	ok(int(f2.get_status("burn").turns) == 3 and int(f.get_status("burn").turns) == 6, "§2: the Mage's Burn of 3 stands %s on a Tarred body and %s on a clean one" % [
		f.get_status("burn").get("turns"), f2.get_status("burn").get("turns")])
	# The Hunter's attack lights it once, whatever it strikes; the Mage's lays no such Burn; nothing on a clean body.
	f.remove_status("burn")
	f.remove_status("tarred")
	f2.remove_status("burn")
	s._apply_status(f, "tarred", 5, 0, 0, hn)
	var shot: Ability = hn.abilities[0]
	await s._resolve(hn, shot, f, "good")
	ok(int(f.get_status("burn").get("turns", 0)) == 2, "§2: %s on a Tarred body left a Burn of %s turns — want one, doubled" % [shot.display_name, f.get_status("burn").get("turns", 0)])
	var volley := _corpus_ability("Aimed Volley")
	f.remove_status("burn")
	await s._resolve(hn, volley, f, "good")
	ok(int(f.get_status("burn").get("turns", 0)) == 2, "§2: three strikes lit %s turns of Burn — once an attack" % f.get_status("burn").get("turns", 0))
	await s._resolve(hn, shot, f2, "good")
	ok(not f2.has_status("burn"), "§2: the Hunter's shot lit a clean body")
	f.remove_status("burn")
	await s._resolve(_hero(s, "warrior"), _hero(s, "warrior").abilities[0], f, "good")
	ok(not f.has_status("burn"), "§2: the Warrior's blow lit a Tarred body")
	await _done(s)


func _s3_firelight() -> void:
	print("\n§3 — Hunt by Firelight")
	for arm in [[["hunt_by_firelight"], true, true], [["hunt_by_firelight"], false, false], [[], true, false]]:
		var s := await _fight({3: ["Tar Pit"]}, {3: arm[0]})
		var hn := _hero(s, "hunter")
		var f: BattleUnit = _foes(s)[0]
		ok((s.get("_mech_builds") as Array).has("burn"), "§3: Tar Pit carried does not make Burn's builder")
		# Every other share of the chance taken off, so none is left but the rune's.
		hn.crit_bonus = -float(_consts()["CRIT_CHANCE"])
		var crits := 0
		if arm[1]:
			s._apply_status(f, "burn", 9, 0, 1, _hero(s, "mage"))
		for sd in 20:
			seed(sd)
			var h0 := f.hp
			await s._resolve(hn, hn.abilities[0], f, "good")
			crits += 1 if (h0 - f.hp) > 0 and _was_crit(s, sd, h0 - f.hp) else 0
		print("    rune %s, burning %s: %d of 20 blows half again the smallest" % [arm[0], arm[1], crits])
		_crit_rows.append(crits)
		await _done(s)
	var b := await _fight_unbuilt("hunt_by_firelight", 3)
	var bh := _hero(b, "hunter")
	var bf: BattleUnit = _foes(b)[0]
	bh.crit_bonus = -float(_consts()["CRIT_CHANCE"])
	b._apply_status(bf, "burn", 9, 0, 1, _hero(b, "mage"))
	var bare := 0
	for sd2 in 20:
		seed(sd2)
		var h1 := bf.hp
		await b._resolve(bh, bh.abilities[0], bf, "good")
		bare += int(h1 > bf.hp and _was_crit(b, sd2, h1 - bf.hp))
	ok(bare == _crit_rows[1], "§3: with no Burn builder here the rune paid (%d of 20 against %d)" % [bare, _crit_rows[1]])
	await _done(b)
	ok(_crit_rows[0] > _crit_rows[1] and _crit_rows[1] == _crit_rows[2], "§3: the big blows of 20 read %s — want more only with the rune and a Burning body" % [_crit_rows])


var _crit_rows: Array = []
var _plain_blow := {}


# A crit is a blow half again as large as the same seat's smallest over the run; read as a ratio, so no crit counter is assumed.
func _was_crit(_s: Node, _sd: int, dealt: int) -> bool:
	_plain_blow["min"] = mini(int(_plain_blow.get("min", dealt)), dealt)
	return dealt >= int(_plain_blow["min"] * 1.4)


func _s4_brand() -> void:
	print("\n§4 — Brand of Judgment")
	var s := await _fight({2: ["Brand of Judgment"]})
	var cl := _hero(s, "cleric")
	var mg := _hero(s, "mage")
	var f: BattleUnit = _foes(s)[0]
	ok(s._living_occultist() == null, "§4: this party holds an Old Gods holder, so the arm proves nothing")
	await s._resolve(cl, _corpus_ability("Brand of Judgment"), f, "good")
	ok(int(f.get_status("judgment_brand").get("turns", 0)) == 3 and s._living_occultist() == cl, "§4: the cast left %s" % [f.statuses])
	await s._resolve(f, f.abilities[0], mg, "good")
	ok(f.status_stacks("ruin") == 2, "§4: one attack laid %d Ruin — want 2" % f.status_stacks("ruin"))
	await s._resolve(f, f.abilities[0], mg, "good", true)
	ok(f.status_stacks("ruin") == 2, "§4: a counter laid Ruin (%d)" % f.status_stacks("ruin"))
	var sweep: Ability = f.abilities[0]
	sweep.aoe = true
	await s._resolve(f, sweep, mg, "good")
	sweep.aoe = false
	ok(f.status_stacks("ruin") == 4, "§4: an area attack on every hero laid %d in all — want 2 more" % f.status_stacks("ruin"))
	var f2: BattleUnit = _foes(s)[1]
	await s._resolve(f2, f2.abilities[0], mg, "good")
	ok(f2.status_stacks("ruin") == 0, "§4: an unbranded enemy took Ruin")
	f.get_status("judgment_brand")["turns"] = 1
	await s._resolve(cl, _corpus_ability("Brand of Judgment"), f, "good")
	ok(int(f.get_status("judgment_brand").turns) == 3 and f.statuses.filter(func(x): return x.id == "judgment_brand").size() == 1,
		"§4: a recast does not refresh the one brand to 3 turns")
	for _i in 3:
		await s._resolve(f, f.abilities[0], mg, "good")
	ok(f.status_stacks("ruin") == 10, "§4: five attacks laid %d" % f.status_stacks("ruin"))
	var hp0 := f.hp
	await s._detonate_ruin(f)
	ok(f.hp < hp0, "§4: the ten-stack blast dealt nothing with the branding Cleric standing")
	await _done(s)


func _s5_grace() -> void:
	print("\n§5 — Overflowing Grace")
	var s := await _fight({2: ["Renewal", "Bloom"]}, {2: ["overflowing_grace"]})
	var cl := _hero(s, "cleric")
	var mg := _hero(s, "mage")
	ok((s.get("_mech_builds") as Array).has("renewal"), "§5: nobody here builds Renewal")
	mg.max_hp = 1000
	mg.hp = 950
	s._apply_status(mg, "renewal", 5, 0, 100, cl)
	s._renewal_tick(mg)
	var w1 := mg.status_power("barrier")
	ok(mg.hp == 1000 and w1 > 0 and w1 <= 200 and int(mg.get_status("barrier").turns) == 3, "§5: a tick past full left a ward of %d (%s)" % [w1, mg.get_status("barrier")])
	for _i in 5:
		s._renewal_tick(mg)
	ok(mg.status_power("barrier") == 200, "§5: the ward stands at %d — the cap is 20%% of 1000" % mg.status_power("barrier"))
	mg.remove_status("barrier")
	mg.remove_status("renewal")
	mg.heal_amount(500, true)
	s._renewal_tick(mg)
	ok(not mg.has_status("barrier"), "§5: an ordinary heal fed the ward")
	s._apply_status(mg, "barrier", 2, 350, 0, cl)
	s._apply_status(mg, "renewal", 5, 0, 100, cl)
	s._renewal_tick(mg)
	ok(mg.status_power("barrier") == 350, "§5: a larger ward was moved to %d" % mg.status_power("barrier"))
	mg.remove_status("barrier")
	await s._resolve(cl, _corpus_ability("Bloom"), cl, "good")
	ok(mg.status_power("barrier") == 200, "§5: Bloom's overflow left a ward of %d — want the cap, 200" % mg.status_power("barrier"))
	ok(not _hero(s, "hunter").has_status("barrier"), "§5: Bloom's plain heal made a ward")
	await _done(s)
	var b := await _fight_unbuilt("overflowing_grace", 2)
	var bm := _hero(b, "mage")
	b._apply_status(bm, "renewal", 5, 0, 100, _hero(b, "cleric"))
	b._renewal_tick(bm)
	ok(not bm.has_status("barrier"), "§5: with no Renewal builder here the rune paid")
	await _done(b)


func _s6_sanctified() -> void:
	print("\n§6 — Sanctified Ward")
	var s := await _fight({}, {2: ["sanctified_ward"]})
	var mg := _hero(s, "mage")
	var hn := _hero(s, "hunter")
	var f: BattleUnit = _foes(s)[0]
	if not (s.get("_mech_builds") as Array).has("ward"):
		s.set("_mech_builds", (s.get("_mech_builds") as Array) + ["ward"])
	f.attack = 5000
	s._apply_status(mg, "barrier", 3, 100, 0, _hero(s, "cleric"))
	var h0 := f.hp
	await s._resolve(f, f.abilities[0], mg, "good")
	ok(not mg.has_status("barrier") and h0 - f.hp == 50, "§6: a ward of 100 broken by a blow answered with %d — want 50" % (h0 - f.hp))
	# Worn down first, it still answers with its full value.
	s._apply_status(mg, "barrier", 3, 100, 0, _hero(s, "cleric"))
	mg.get_status("barrier").power = 10
	h0 = f.hp
	await s._resolve(f, f.abilities[0], mg, "good")
	ok(h0 - f.hp == 50, "§6: a worn ward of 100 answered with %d — want its full value's half" % (h0 - f.hp))
	s._apply_status(mg, "barrier", 3, 100, 0, _hero(s, "cleric"))
	s._apply_status(hn, "barrier", 3, 60, 0, _hero(s, "cleric"))
	var sweep: Ability = f.abilities[0]
	sweep.aoe = true
	h0 = f.hp
	await s._resolve(f, sweep, mg, "good")
	sweep.aoe = false
	ok(h0 - f.hp == 80, "§6: an area blow through wards of 100 and 60 answered with %d — want 80" % (h0 - f.hp))
	s._apply_status(mg, "barrier", 3, 100, 0, _hero(s, "cleric"))
	h0 = f.hp
	mg.take_hit(500, 0)
	ok(not mg.has_status("barrier") and f.hp == h0, "§6: a ward broken outside an attack was answered")
	await _done(s)
	var b := await _fight_unbuilt("sanctified_ward", 2)
	var bm := _hero(b, "mage")
	var bf: BattleUnit = _foes(b)[0]
	bf.attack = 5000
	b._apply_status(bm, "barrier", 3, 100, 0, _hero(b, "cleric"))
	h0 = bf.hp
	await b._resolve(bf, bf.abilities[0], bm, "good")
	ok(not bm.has_status("barrier") and bf.hp == h0, "§6: with no Ward builder here the rune paid")
	await _done(b)


func _s7_bloom() -> void:
	print("\n§7 — Bloom")
	var s := await _fight({2: ["Bloom"]})
	var cl := _hero(s, "cleric")
	var mg := _hero(s, "mage")
	var hn := _hero(s, "hunter")
	cl.max_hp = 1000
	cl.hp = 1000
	for h in s.get("heroes"):
		(h as BattleUnit).hp = 500
	s._apply_status(mg, "renewal", 4, 0, 50, cl)
	# What each heal pays goes through the same door the card's does, so a healing-taken modifier is on both sides.
	var want_r := mg.heal_amount(300, true)
	var want_f := hn.heal_amount(int(round(100 * s._healing_done_mult(cl))), true)
	mg.hp = 500
	hn.hp = 500
	await s._resolve(cl, _corpus_ability("Bloom"), cl, "good")
	ok(not mg.has_status("renewal") and mg.hp - 500 == want_r, "§7: 4 ticks of 50 paid %d — want 300 through the door, %d" % [mg.hp - 500, want_r])
	ok(hn.hp - 500 == want_f, "§7: a hero with no Renewal healed %d — want %d" % [hn.hp - 500, want_f])
	await _done(s)


func _s8_warrior() -> void:
	print("\n§8 — Blood for Rage and Hold the Breach")
	var s := await _fight({}, {0: ["blood_for_rage", "hold_the_breach"]})
	var wr := _hero(s, "warrior")
	var mg := _hero(s, "mage")
	var f: BattleUnit = _foes(s)[0]
	var f2: BattleUnit = _foes(s)[1]
	wr.resource = 10
	await s._warrior_broke(wr, f)
	ok(wr.resource == 35, "§8: a Break left %d Rage of 10 — want 35" % wr.resource)
	ok(int(wr.get_status("hold_breach").get("turns", 0)) == 1, "§8: a Break did not lay the breach until his next turn")
	wr.remove_status("hold_breach")
	# A Break by his own blow, and one by the Mage's: only his pays.
	for who in [wr, mg]:
		var u: BattleUnit = who
		var foe: BattleUnit = f if u == wr else f2
		foe.pressure = foe.stability - 1
		wr.resource = 0
		var hit: Ability = u.abilities[0]
		hit.pressure = 40
		hit.cost = 0
		await s._resolve(u, hit, foe, "good")
		ok(foe.has_status("broken") or foe.broken_pending or foe.broken, "§8: %s's blow broke nothing, so the arm proves nothing" % u.unit_name)
		ok(wr.has_status("hold_breach") == (u == wr), "§8: %s's Break and the Warrior's breach do not agree" % u.unit_name)
		if u == wr:
			ok(wr.resource >= 25, "§8: his own Break left %d Rage" % wr.resource)
			wr.remove_status("hold_breach")
	s._apply_status(wr, "hold_breach", 1, 0, 0, wr)
	mg.hp = mg.max_hp
	wr.hp = wr.max_hp
	await s._resolve(f2, f2.abilities[0], mg, "good")
	ok(mg.hp == mg.max_hp and wr.hp < wr.max_hp, "§8: a single blow at the Mage did not land on the Warrior")
	# Raising a wind-up strikes nobody: it keeps the hero it was raised at, and the guard is asked as the blow lands.
	var heavy: Ability = Ability.make({"display_name": "LV Heavy", "damage": 40})
	heavy.special = "windup"
	await s._resolve(f2, heavy, mg, "good")
	ok(f2.intent.get("target") == mg, "§8: a wind-up raised at the Mage was moved to the Warrior before it struck")
	f2.remove_status("charging")
	var sweep: Ability = f2.abilities[0]
	sweep.aoe = true
	await s._resolve(f2, sweep, mg, "good")
	sweep.aoe = false
	ok(mg.hp < mg.max_hp, "§8: an area attack did not reach the Mage")
	wr.remove_status("hold_breach")
	mg.hp = mg.max_hp
	await s._resolve(f2, f2.abilities[0], mg, "good")
	ok(mg.hp < mg.max_hp, "§8: with no breach held the blow was still moved")
	await _done(s)


func _s9_tide() -> void:
	print("\n§9 — Breaking Tide")
	for worn in [true, false]:
		var s := await _fight({}, {}, ["breaking_tide"] if worn else [])
		var f: BattleUnit = _foes(s)[0]
		s.set("_clock", 10.0)
		var hs: Array = (s.get("heroes") as Array).filter(func(h): return not (h as BattleUnit).is_companion)
		for h in hs:
			(h as BattleUnit).next_time = 14.0
		s.set("active_unit", hs[0])
		(hs[0] as BattleUnit).next_time = 10.0
		f.next_time = 14.0
		s._on_unit_broke(f)
		var keep := 0.75 if worn else 1.0
		ok(hs.slice(1).all(func(h): return is_equal_approx((h as BattleUnit).next_time, 10.0 + 4.0 * keep)),
			"§9: worn %s, the heroes' next turns read %s" % [worn, hs.map(func(h): return (h as BattleUnit).next_time)])
		ok(is_equal_approx(f.next_time, 14.0), "§9: the enemy's turn moved")
		(hs[0] as BattleUnit).next_time = 18.0
		s._tide_settle()
		s._tide_settle()
		ok(is_equal_approx((hs[0] as BattleUnit).next_time, 10.0 + 8.0 * keep), "§9: worn %s, the acting hero's next turn reads %s" % [worn, (hs[0] as BattleUnit).next_time])
		s._on_unit_broke(hs[1])
		ok(is_equal_approx((hs[2] as BattleUnit).next_time, 10.0 + 4.0 * keep), "§9: a hero's Break moved the tide")
		await _done(s)


func _s10_pitchfire() -> void:
	print("\n§10 — Pitchfire")
	var s := await _fight()
	var hn := _hero(s, "hunter")
	var mg := _hero(s, "mage")
	var ticks := {}
	for arm in [["plain", 0.5, false], ["pitch", 0.5, true], ["weak", -0.5, true], ["none", 0.0, true]]:
		var f: BattleUnit = _foes(s)[0]
		for id in ["pitchfire", "tarred", "burn", "chilled", "rupture"]:
			f.remove_status(id)
		f.resists = {"fire": arm[1]}
		if arm[2]:
			s._apply_status(f, "tarred", 5, 0, 0, hn)
		s._apply_status(f, "burn", 3, 0, 100, mg)
		ok((String(f.composition_of("burn").get("id", "")) == "pitchfire") == bool(arm[2]), "§10: %s: the Burn stands in %s" % [arm[0], f.composition_of("burn").get("id", "nothing")])
		var h0 := f.hp
		await s._dot_pass(f)
		ticks[arm[0]] = h0 - f.hp
		if arm[2]:
			ok(f.has_status("tarred") and f.has_status("burn") and String(f.composition_of("burn").get("short", "")).begins_with("Pf"),
				"§10: an ingredient left the Pitchfire")
	print("    a tick of 100: %s" % [ticks])
	ok(ticks["plain"] < ticks["none"] and ticks["pitch"] == ticks["none"] and ticks["weak"] > ticks["none"],
		"§10: the ticks read %s — resistance ignored, weakness kept" % [ticks])
	# A Burn a Rupture holds is not free.
	var r: BattleUnit = _foes(s)[1]
	s._apply_status(r, "chilled", 3, 0, 0, mg)
	s._apply_status(r, "burn", 3, 0, 10, mg)
	s._apply_status(r, "tarred", 5, 0, 0, hn)
	ok(String(r.composition_of("burn").get("id", "")) == "rupture" and String(r.composition_of("tarred").get("id", "")) == "", "§10: a Rupture's Burn joined a Pitchfire")
	await _done(s)


func _s11_chip() -> void:
	print("\n§11 — the conjunction chips")
	var s := await _fight()
	var by := {"burn": _hero(s, "mage"), "chilled": _hero(s, "mage"), "sunder": _hero(s, "warrior"), "cripple": _hero(s, "warrior")}
	var conj: Dictionary = _consts()["CONJUNCTIONS"]
	var seen := 0
	for cid in conj:
		var f: BattleUnit = _foes(s)[0]
		for st in f.statuses.duplicate():
			f.remove_status(String(st.id))
		f.is_boss = false
		for ing in conj[cid]:
			s._apply_status(f, ing, 3, 0, 12 if ing in ["burn", "poison"] else 0, by.get(ing, _hero(s, "hunter")))
		var comp: Dictionary = f.composition_of(String((conj[cid] as Array)[0]))
		ok(String(comp.get("id", "")) == String(cid), "§11: %s did not form (%s)" % [cid, f.statuses.map(func(x): return x.id)])
		if comp.is_empty():
			continue
		var text := String(comp.get("desc", ""))
		print("  ── %s\n%s" % [comp.label, text])
		for ing in conj[cid]:
			var label := String((_consts()["STATUS_INFO"] as Dictionary)[ing][0])
			var line := ""
			var flat := text.replace("\n  ", " ")
			for l in flat.split("\n"):
				if String(l).begins_with(label):
					line = String(l)
			ok(line != "" and line.length() > label.length() + 14, "§11: %s's line for %s states no effect: %s" % [cid, ing, line])
			seen += 1
		for l in text.split("\n"):
			ok(String(l).length() <= 46, "§11: a line of %s runs %d long: %s" % [cid, String(l).length(), l])
	print("    CHECKED %d ingredient lines" % seen)
	ok(seen == 12, "§11: read %d ingredient lines of 12" % seen)
	await _done(s)


func _s12_the_players_files() -> void:
	print("\n§12 — the player's files are as this gate found them")
	for p in _player:
		var was: Array = _player[p]
		var now_has := FileAccess.file_exists(p)
		ok(now_has == bool(was[0]), "§12: %s %s" % [p, "appeared" if now_has else "vanished"])
		# Asked of every file, present or not, so the count does not follow which files the lane's own user folder holds.
		ok(not (now_has and bool(was[0])) or FileAccess.get_file_as_bytes(p) == was[1], "§12: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
