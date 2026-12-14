# BATCH LP — SHARED MECHANICS, BLEED FIRST (the designer's words, 13 December: *"i want them to synergize with clearly saying
# it. maybe more of sharing mechanics so that you could be a bleed synergy for example where a hero can cause bleed buildup and
# another benefits from the bleed stacks or a blood loss"*, then *"Build it, Bleed first"*).
#
# What this gate asserts, section by section (`docs/reports/LP.md` has the working):
#
#   §1  THE CENSUS: every card of the corpus cast by its class on a clean board (two grades, the Warrior in both guards), again
#       on three primed boards where it built nothing, and the Hunter's refused cards on a board holding each companion; the
#       cards whose cast raised a foe's Bleed meter or opened a bleedout are `Classes.MECHANIC_CARDS`' builders, no more and no
#       fewer; every card whose `bleed_build` field is set is one; a card that builds through a call (Summon Companion) is
#       refused at every drive and its call builds — Canis's blow raises the meter, Ursus's and Aguila's do not; the feeders'
#       handlers read the meter and no other card's handler does. AND every status a hero laid on a foe in the drive is in
#       `BattleUnit.DEBUFF_IDS` or `battle.DISPEL_NEVER` (the rules census's S4-176, its cheap gate).
#   §2  THE LINES: *Builds: Bleed* and *Feeds on: Bleed* on exactly the table's cards, Summon Companion's naming its call, in the
#       draft card's block after the conjunction lines and above the gated tell, each inside the 258px card; a core rune whose
#       engine builds says *Builds: Bleed*, a rune that feeds says *Feeds on: Bleed*, and no other rune says either — in
#       `Runes.mechanic_lines`, which no surface shows: a rune tells the player through the note (§3).
#   §3  THE NOTE: `Run.mechanic_note` names who here builds or feeds on a card's or a rune's mechanic, lit when someone does and
#       grey when nobody does; a core rune counts as a builder; no word of it says the group's other name.
#   §4  THE GATE AT EVERY DOOR: a rune that feeds on Bleed is not rolled, not answered and sits out with GX's sentence while no
#       one here builds Bleed, and is all three while someone does; the Slaughterhouse is a mechanic row, offered to a Warrior
#       without Blood Frenzy; every door of the game passes the party's builders; the fight's own builders equal the run's.
#   §5  BLOOD LOSS: its row, its tag, an affliction a cleanse lifts, in no conjunction; a bleedout lays it on a foe that
#       survives, for its turns, and not on a hero; a body suffering it deals its cut less; its glossary lines resolve.
#   §6  THE RUNES PAY, AND REFUSE: Red Sacrament mends every hero at a bleedout, Seared Veins' Burn ticks harder on a body with
#       Bleed on its meter, Pale Prey's crit rises against Blood Loss, the Slaughterhouse grants its action — each with a builder
#       here, and none without; and Red Sacrament shows and books what its heal lands, none on a hero who cannot be healed.
#   §7  THE TILE: the picks screen's draft tile of a builder carries the note's line in gold, and its hover the note's sentence.
#   §8  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a player reads the line in time to draft by it, and
# whether the figures are right — the designer's play reads both, and every figure here is provisional.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://lp_profile.json"
const SCRATCH_RELICS := "user://lp_relics.json"
const GRADES := ["good", "perfect"]
const GUARDS := ["defensive", "aggressive"]
const CARD_PX := 258.0   # check_ck_width's: DRAFT_COL_W (296) - 38
const FONT_SIZE := 11
const FEEDER_RUNES := ["slaughterhouse_rune", "red_sacrament", "seared_veins", "pale_prey"]
const FEEDER_SPECIALS := ["gut_rip", "battle_shout"]
# A party no card or core rune of builds Bleed: the Sharpshooter dismisses the companion, so no Summon Companion.
const BARE := ["warden", "pyromancer", "occultist", "sharpshooter"]
const BUILDER_TRY := ["Hack and Slash", "Rampage", "Wildstrikes", "Gut Rip"]

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _consts_cache := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_lp — shared mechanics, Bleed first")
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
	await _s1_census()
	_s2_lines()
	_s3_note()
	await _s4_doors()
	await _s5_blood_loss()
	await _s6_runes()
	await _s7_tile()
	Engine.time_scale = 1.0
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


func _engine(id: String) -> Dictionary:
	var r: Dictionary = Runes.build(id)
	r["equipped"] = true
	return r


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


func _table_builders() -> Array:
	var out: Array = []
	for nm in Classes.MECHANIC_CARDS:
		var row: Dictionary = Classes.MECHANIC_CARDS[nm]
		if (row.get("builds", []) as Array).has("bleed") and String(row.get("via", "")) == "":
			out.append(String(nm))
	out.sort()
	return out


func _via_cards() -> Array:
	var out: Array = []
	for nm in Classes.MECHANIC_CARDS:
		if String((Classes.MECHANIC_CARDS[nm] as Dictionary).get("via", "")) != "":
			out.append(String(nm))
	return out


# A run seated by lineage with no fight, as the map holds it: each hero his lineage's engine rune, nothing drafted, nothing worn.
func _seat(specs: Array) -> void:
	_run.sim_run = false
	_run.new_run(["warrior", "mage", "cleric", "hunter"], [], "standard")
	for i in _run.party.size():
		var m: Dictionary = _run.party[i]
		m["spec"] = specs[i]
		m["engines"] = Runes.engine_pouch_for_spec(String(specs[i]))
		m["awakened"] = true
		m["runes"] = []
		m["bm_abilities"] = []
		m["bm_equipped"] = []
	_run.specs_chosen = true
	_run.active = true


# The first of `BUILDER_TRY` the Warrior seats when it is drafted and carried: a card he can build Bleed with.
func _seat_builder() -> String:
	var w: Dictionary = _run.party[0]
	for nm in BUILDER_TRY:
		w["bm_abilities"] = [nm]
		w["bm_equipped"] = [nm]
		if _run.seated_ability_names(w).has(nm):
			return nm
	w["bm_abilities"] = []
	w["bm_equipped"] = []
	return ""


# ── §1 — THE CENSUS ──────────────────────────────────────────────────────────

func _s1_census() -> void:
	print("\n§1 — the builders are the cards whose own cast builds Bleed; the feeders read it")
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "mystic"], {"deterministic": true,
		"party": {1: {"engines": [_engine("engine_pyromancer"), _engine("engine_cryomancer")]},
			3: {"engines": [_engine("engine_mystic"), _engine("engine_sharpshooter")]}}})
	Engine.time_scale = 100.0
	var by_class := {"warrior": _hero(s, "warrior"), "mage": _hero(s, "mage"), "cleric": _hero(s, "cleric"),
		"hunter": _hero(s, "hunter")}
	for ck in by_class:
		ok(by_class[ck] != null, "§1: the census board seats no %s" % ck)
	var owner := {}
	for ck2 in by_class:
		var names: Array = Classes.draft_pool(ck2) + Classes.class_kit_names(ck2)
		for sp in Classes.SPEC_IDS[ck2]:
			names += Classes.spec_pool(sp) + Classes.core_enablers(sp)
			for a in Classes.spec_abilities(sp):
				if a != null:
					names.append(a.display_name)
		for kab in Classes.kit(ck2):
			names.append(kab.display_name)
		for nm in names:
			if not owner.has(nm):
				owner[nm] = ck2
	for tg in Classes.talent_granted_names():
		if not owner.has(tg):
			owner[tg] = "warrior"
	# THE BASELINE: every foe strikes every hero with no card cast — what the seated engines alone build. It must be nothing,
	# or the drive would credit a card with an engine's work (the board holds no Volley).
	var base_bled := false
	for h0 in s.get("heroes"):
		var r0: Array = await _cast(s, h0, null, "", "good")
		base_bled = base_bled or bool(r0[1])
	ok(not base_bled, "§1: a strike on a clean hero builds Bleed with no card cast — an engine would be credited to a card")
	var built := {}
	var laid := {}
	var casts := 0
	var cards := 0
	var never: Array = []
	for cab in Classes.ability_corpus():
		var nm2: String = cab.display_name
		if not owner.has(nm2):
			continue
		var caster: BattleUnit = by_class[owner[nm2]]
		var ab: Ability = s._find_ability(caster, nm2)
		if ab == null:
			ab = Classes.pool_ability(nm2)
			if ab == null:
				ab = cab
			caster.abilities.append(ab)
		cards += 1
		var guards: Array = GUARDS if owner[nm2] == "warrior" else [""]
		var bled := false
		var usable := false
		for gd in guards:
			for grade in GRADES:
				var r: Array = await _cast(s, caster, ab, String(gd), String(grade))
				if r[0]:
					continue
				usable = true
				casts += 1
				bled = bled or bool(r[1])
				for sid in r[2]:
					if not laid.has(sid):
						laid[sid] = nm2
		if not bled:
			for prime in ["others", "target", "held"]:
				for grade2 in GRADES:
					var r2: Array = await _cast(s, caster, ab, "", String(grade2), String(prime))
					if r2[0]:
						continue
					usable = true
					casts += 1
					bled = bled or bool(r2[1])
					for sid2 in r2[2]:
						if not laid.has(sid2):
							laid[sid2] = nm2
		if not usable:
			never.append(nm2)
		if bled:
			built[nm2] = true
	s.queue_free()
	await process_frame
	var hunter_never: Array = never.filter(func(n): return String(owner.get(n, "")) == "hunter")
	var c2: Array = await _s1_companions(hunter_never)
	for nm6 in (c2[0] as Dictionary):
		built[nm6] = true
	for nm7 in (c2[1] as Array):
		never.erase(nm7)
	for sid3 in (c2[3] as Dictionary):
		if not laid.has(sid3):
			laid[sid3] = (c2[3] as Dictionary)[sid3]
	casts += int(c2[2])
	var corpus_n := Classes.ability_corpus().size()
	var found: Array = built.keys()
	found.sort()
	print("    CHECKED %d of %d cards, %d casts; refused at every drive: %d %s" % [cards, corpus_n, casts, never.size(), never])
	print("    the cards whose cast built Bleed: %d %s" % [found.size(), found])
	ok(cards == corpus_n and casts >= 500, "§1: the census drove %d of the corpus's %d cards, %d casts" % [cards, corpus_n, casts])
	var want := _table_builders()
	ok(found == want, "§1: the cards whose cast built Bleed are %s — the table's builders are %s" % [found, want])
	var field_not: Array = []
	for ab3 in Classes.ability_corpus():
		if ab3.bleed_build > 0 and not Classes.mechanic_builds(ab3.display_name).has("bleed"):
			field_not.append(ab3.display_name)
	ok(field_not.is_empty(), "§1: a card's `bleed_build` is set and the table does not name it a builder: %s" % [field_not])
	var via := _via_cards()
	for v in via:
		ok(never.has(v), "§1: %s builds through its call, and the drive cast it — its own cast is the census's question" % v)
		var vab := _corpus_ability(v)
		var via_call := String((Classes.MECHANIC_CARDS[v] as Dictionary)["via"])
		ok(vab != null and vab.description.contains(via_call), "§1: %s's text does not name %s, the call its line names" % [v, via_call])
	await _s1b_the_call()
	_s1c_feeders()
	# S4-176: every status a hero laid on a foe in the drive is in one of the two lists.
	var lists: Array = Array(BattleUnit.DEBUFF_IDS) + Array(_consts().get("DISPEL_NEVER", []))
	var stray: Array = []
	for sid4 in laid:
		if not lists.has(String(sid4)):
			stray.append("%s (%s)" % [sid4, laid[sid4]])
	var laid_ids: Array = laid.keys()
	laid_ids.sort()
	print("    CHECKED %d statuses a hero laid on a foe: %s" % [laid_ids.size(), laid_ids])
	ok(laid_ids.size() >= 20 and stray.is_empty(),
		"§1: a status a hero lays on a foe is in neither `DEBUFF_IDS` nor `DISPEL_NEVER` (S4-176): %s" % [stray])


func _s1_companions(names: Array) -> Array:
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "beastmaster"], {"deterministic": true})
	Engine.time_scale = 100.0
	var h: BattleUnit = _hero(s, "hunter")
	ok(h != null and h.has_engine("pack"), "§1: the companion board seats no Beastmaster holding the Pack engine")
	var found := {}
	var usable: Array = []
	var laid := {}
	var casts := 0
	if h == null:
		s.queue_free()
		await process_frame
		return [found, usable, casts, laid]
	var kinds: Array = [""]
	kinds.append_array(Classes.COMPANION_KINDS)
	kinds.append_array(Classes.RUNE_COMPANION_KINDS)
	for nm in names:
		var ab: Ability = s._find_ability(h, String(nm))
		if ab == null:
			ab = Classes.pool_ability(String(nm))
			if ab == null:
				continue
			h.abilities.append(ab)
		for kind in kinds:
			for grade in GRADES:
				for b in h.beasts.duplicate():
					s._free_beast(h, b)
				await process_frame
				if String(kind) != "":
					await s._do_summon(h, String(kind), h)
				var r: Array = await _cast(s, h, ab, "", String(grade))
				if r[0]:
					continue
				casts += 1
				if not usable.has(nm):
					usable.append(nm)
				if r[1]:
					found[nm] = true
				for sid in r[2]:
					if not laid.has(sid):
						laid[sid] = nm
	for b2 in h.beasts.duplicate():
		s._free_beast(h, b2)
	print("    the companion board: %d of %d cards cast, %d casts; built Bleed: %s" % [usable.size(), names.size(), casts,
		found.keys()])
	ok(usable.size() > 0 and casts > 0, "§1: the companion board cast none of the %d cards — the drive asks nothing" % names.size())
	s.queue_free()
	await process_frame
	return [found, usable, casts, laid]


# THE CALL: each companion Summon Companion offers, standing, strikes a clean foe once — Canis's blow raises the meter and the
# others' do not, so the card builds only through the call its line names.
func _s1b_the_call() -> void:
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "beastmaster"], {"deterministic": true})
	Engine.time_scale = 100.0
	var h: BattleUnit = _hero(s, "hunter")
	var foes: Array = (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)
	if h == null or foes.is_empty():
		ok(false, "§1: the call's board seats no Hunter or no foe")
		s.queue_free()
		await process_frame
		return
	var bled := {}
	for kind in Classes.COMPANION_KINDS:
		for b in h.beasts.duplicate():
			s._free_beast(h, b)
		await process_frame
		await s._do_summon(h, String(kind), h)
		var f: BattleUnit = foes[0]
		f.max_hp = 999999
		f.hp = 999999
		f.bleed_buildup = 0
		f.statuses = []
		var comp: BattleUnit = null
		for c in h.beasts:
			if String((c as BattleUnit).companion_kind) == String(kind):
				comp = c
		if comp == null:
			bled[kind] = "no companion stood"
			continue
		seed(7)
		await s._companion_strike(comp, f, 1.0, false)
		bled[kind] = f.bleed_buildup > 0
	print("    the call: a clean foe's meter after each companion's blow — %s" % [bled])
	ok(bled.get("canis", false) == true and bled.get("ursus", true) == false and bled.get("aguila", true) == false,
		"§1: Canis's blow does not build Bleed, or another companion's does — %s" % [bled])
	for b2 in h.beasts.duplicate():
		s._free_beast(h, b2)
	s.queue_free()
	await process_frame


# THE FEEDERS: each feeding card's handler reads the meter (Blood Debt's mark pays at the bleedout), and no other card's arm
# of `_resolve_special` does.
func _s1c_feeders() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/battle.gd")
	var reading: Array = []
	var at := src.find("\n\t\t\"")
	var special_names := {}
	for ab in Classes.ability_corpus():
		if ab.special != "":
			if not special_names.has(ab.special):
				special_names[ab.special] = []
			(special_names[ab.special] as Array).append(ab.display_name)
	var rs := Gate.fn_body("scripts/battle.gd", "_resolve_special", {})
	ok(rs.length() > 10000, "§1: `_resolve_special` was not found to walk")
	var i := rs.find("\n\t\t\"")
	while i >= 0:
		var close := rs.find("\":", i + 4)
		var nl := rs.find("\n", i + 1)
		if close > 0 and close < nl:
			var id := rs.substr(i + 4, close - i - 4)
			var next := rs.find("\n\t\t\"", i + 4)
			var body := Gate.strip_comments(rs.substr(i, (next if next > 0 else rs.length()) - i))
			if body.contains("bleed_buildup") and special_names.has(id):
				reading.append(id)
		i = rs.find("\n\t\t\"", i + 4)
	reading.sort()
	var want: Array = FEEDER_SPECIALS.duplicate()
	want.sort()
	print("    the arms that read the meter: %s" % [reading])
	ok(reading == want, "§1: the card arms that read a foe's Bleed meter are %s, the feeders' are %s" % [reading, want])
	var fed: Array = []
	for sp in FEEDER_SPECIALS:
		for nm in special_names.get(sp, []):
			fed.append(String(nm))
	for nm2 in fed:
		ok(Classes.mechanic_feeds(nm2).has("bleed"), "§1: %s reads the meter and the table does not say it feeds on Bleed" % nm2)
	var burst := Gate.fn_body("scripts/battle.gd", "_add_bleed_with_burst", {})
	ok(burst.contains("debt_mark") and Classes.mechanic_feeds("Blood Debt").has("bleed"),
		"§1: Blood Debt's mark no longer pays at the bleedout, or the table does not say it feeds on Bleed")
	# AND THE OTHER WAY (a control found it open): every card the table says feeds on Bleed is one the census finds reading it — an
	# arm above that reads the meter, or Blood Debt's mark at the bleedout. Rampage was the draft's false feeder (FOUND AT LP).
	var census_fed: Array = fed.duplicate()
	if not census_fed.has("Blood Debt"):
		census_fed.append("Blood Debt")
	census_fed.sort()
	var table_fed: Array = []
	for nm3 in Classes.MECHANIC_CARDS:
		if Classes.mechanic_feeds(String(nm3)).has("bleed"):
			table_fed.append(String(nm3))
	table_fed.sort()
	ok(table_fed == census_fed,
		"§1: the table's feeders are %s, the census's %s — a card said to feed on Bleed reads no meter and no bleedout" % [table_fed, census_fed])
	ok(at > 0, "§1: battle.gd was not read")


# One cast: every body wiped, the foes made too big to fall, the caster paid in full, the Warrior in `guard`; on a primed board
# the other foes, or the target, carry a status first. Returns [refused, whether a foe's meter rose or a bleedout opened, the
# statuses that landed on a foe that lacked them].
func _cast(s: Node, caster: BattleUnit, ab: Ability, guard: String, grade: String, prime := "") -> Array:
	for u in (s.get("heroes") as Array) + (s.get("enemies") as Array):
		if not (u as BattleUnit).dead:
			(u as BattleUnit).statuses = []
			(u as BattleUnit).broken = false
			(u as BattleUnit).broken_pending = false
			(u as BattleUnit).pressure = 0
			(u as BattleUnit).bleed_buildup = 0
			(u as BattleUnit)._refresh_chips()
			(u as BattleUnit).cooldowns.clear()
	caster.cooldowns.clear()
	Engine.time_scale = 100.0
	(s.get("_holds") as Array).clear()
	for dh in s.get("heroes"):
		(dh as BattleUnit).deadfall_armed = 0
		(dh as BattleUnit).deadfall_dormant = 0
	for e in s.get("enemies"):
		(e as BattleUnit).max_hp = 999999
		(e as BattleUnit).hp = 999999
	if guard != "":
		caster.stance = guard
	caster.resource = 99999
	caster.second_resource = maxi(caster.second_resource, 5)
	var foes: Array = (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)
	if foes.is_empty():
		return [true, false, []]
	var tgt: BattleUnit = caster if ab == null or ab.target != Ability.Target.ENEMY else foes[0]
	var mage: BattleUnit = _hero(s, "mage")
	if prime == "held" and foes.size() > 1:
		for _i in 4:
			s._apply_status(foes[1], "chilled", 3, 0, 0, mage)
	elif prime != "":
		for e0 in foes:
			if (prime == "others") == (e0 != foes[0]):
				s._apply_status(e0, "burn", 5, 0, 6, mage)
				s._apply_status(e0, "chilled", 3, 0, 0, mage)
				s._apply_status(e0, "cripple", 3, 0, 0, mage)
				s._apply_status(e0, "sunder", 3, 0, 0, _hero(s, "warrior"))
	var before := {}
	for e1 in foes:
		before[e1] = (e1 as BattleUnit).statuses.map(func(x): return String(x.id))
	if ab != null and not bool(s._ability_usable(caster, ab)):
		return [true, false, []]
	var bo0 := 0
	for th in s.get("heroes"):
		bo0 = maxi(bo0, (th as BattleUnit).bleedouts_this_battle)
	var own_before: Array = caster.statuses.map(func(x): return String(x.id))
	seed(7)
	if ab != null:
		await s._resolve(caster, ab, tgt, grade)
	var own_new := caster.statuses.filter(func(x): return not own_before.has(String(x.id)))
	if ab == null or not own_new.is_empty():
		await _strike_back(s, foes, caster)
	for sn in foes:
		if (sn as BattleUnit).has_status("snared"):
			s._snare_spring(sn)
	for sl in foes:
		if (sl as BattleUnit).has_status("snare_line"):
			s._snare_line_tick(sl)
		if (sl as BattleUnit).has_status("suffering"):
			s._suffering_tick(sl)
	if caster.deadfall_armed > 0 and not (foes[0] as BattleUnit).dead:
		s._deadfall_tick(foes[0])
	var bo1 := 0
	for th2 in s.get("heroes"):
		bo1 = maxi(bo1, (th2 as BattleUnit).bleedouts_this_battle)
	var bled := bo1 > bo0
	var landed: Array = []
	for eb in foes:
		if (eb as BattleUnit).bleed_buildup > 0:
			bled = true
		for st in (eb as BattleUnit).statuses:
			var sid := String(st.id)
			if not (before[eb] as Array).has(sid) and not landed.has(sid):
				landed.append(sid)
	return [false, bled, landed]


# A struck Survivalist's barb is held out of the strike-back (check_kv's reason: the engine's coin, not a card's work).
func _strike_back(s: Node, foes: Array, tgt: BattleUnit) -> void:
	var seat := tgt.engines.find("trapper")
	if seat >= 0:
		tgt.engines.remove_at(seat)
	for f in foes:
		if (f as BattleUnit).dead or tgt.dead:
			continue
		(f as BattleUnit).resource = 99999
		await s._resolve(f, (f as BattleUnit).abilities[0], tgt, "good")
		tgt.hp = tgt.max_hp
	if seat >= 0:
		tgt.engines.insert(seat, "trapper")


# ── §2 — THE LINES ───────────────────────────────────────────────────────────

func _s2_lines() -> void:
	print("\n§2 — the lines, on exactly the table's cards, in the block, inside the card")
	var bad: Array = []
	var carried := 0
	var font := ThemeDB.fallback_font
	var widest := 0.0
	var over: Array = []
	var placed := 0
	for ab in Classes.ability_corpus():
		var nm: String = ab.display_name
		var row: Dictionary = Classes.MECHANIC_CARDS.get(nm, {})
		var want := PackedStringArray()
		var via := String(row.get("via", ""))
		for m in row.get("builds", []):
			want.append("Builds: %s" % String(Classes.MECHANICS[m]) + (" (%s)" % via if via != "" else ""))
		for m2 in row.get("feeds", []):
			want.append("Feeds on: %s" % String(Classes.MECHANICS[m2]))
		var got: PackedStringArray = Classes.mechanic_lines(ab)
		if got != want:
			bad.append("%s: %s, want %s" % [nm, got, want])
		if got.is_empty():
			continue
		carried += 1
		for ln in got:
			var px := font.get_string_size(String(ln), HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
			widest = maxf(widest, px)
			if px > CARD_PX:
				over.append("%s (%.0fpx)" % [ln, px])
		var block: PackedStringArray = Classes.computed_block(ab, 0, "Mana").split("\n")
		var at := Array(block).find(got[0])
		var conj: PackedStringArray = Classes.conjunction_lines(ab)
		var conj_at := Array(block).find(conj[conj.size() - 1]) if not conj.is_empty() else -1
		if at < 0 or (conj_at >= 0 and conj_at > at):
			bad.append("%s: its lines are not in the block after the conjunction lines" % nm)
			continue
		for k in got.size():
			if at + k >= block.size() or block[at + k] != got[k]:
				bad.append("%s: its lines are not together in the block" % nm)
		placed += 1
	print("    CHECKED %d of %d table cards carry their lines (%d placed); the widest line %.0fpx of %.0f" % [carried,
		Classes.MECHANIC_CARDS.size(), placed, widest, CARD_PX])
	ok(carried == Classes.MECHANIC_CARDS.size() and placed == carried and bad.is_empty(),
		"§2: a card's lines are not its table row's, in its block: %s" % [bad])
	ok(widest > 0.0 and over.is_empty(), "§2: a line runs past the card: %s" % [over])
	var cb := Gate.fn_body("scripts/classes.gd", "computed_block", {})
	var conj_call := cb.find("conjunction_lines(ab)")
	var mech_call := cb.find("mechanic_lines(ab)")
	var tell_at := cb.find("if ab.gated:")
	ok(conj_call > 0 and mech_call > conj_call and tell_at > mech_call,
		"§2: the block does not add the lines after the conjunction lines and above the gated tell")
	# The runes: a core rune whose engine builds says so, a feeder says so, and no other rune says either.
	var rbad: Array = []
	var rcount := 0
	for id in Runes._load():
		var rid := String(id)
		var lines: PackedStringArray = Runes.mechanic_lines(rid)
		var rwant := PackedStringArray()
		var cfg: Dictionary = Runes._load()[rid]
		for b in Classes.engine_builds(String(cfg.get("engine", ""))):
			rwant.append("Builds: %s" % String(Classes.MECHANICS[b]))
		if FEEDER_RUNES.has(rid):
			rwant.append("Feeds on: Bleed")
		if lines != rwant:
			rbad.append("%s: %s, want %s" % [rid, lines, rwant])
		if not lines.is_empty():
			rcount += 1
	print("    CHECKED %d runes; %d carry a line" % [Runes._load().size(), rcount])
	ok(rcount == FEEDER_RUNES.size() + 1 and rbad.is_empty(), "§2: a rune's line is not its engine's or its feeding row's: %s" % [rbad])
	ok(Array(Runes.mechanic_lines("engine_volley")) == ["Builds: Bleed"], "§2: the Volley core rune does not say it builds Bleed")


# ── §3 — THE NOTE ────────────────────────────────────────────────────────────

func _s3_note() -> void:
	print("\n§3 — the note names who here builds or feeds on it")
	_seat(BARE)
	ok(_run.party_builds().is_empty(), "§3: the bare party (%s) builds %s — no card or core rune of it should" % [BARE,
		_run.party_builds()])
	var notes: Array = []
	var w_name := String(_run.nameplate(_run.party[0]))
	var m_name := String(_run.nameplate(_run.party[1]))
	var h_name := String(_run.nameplate(_run.party[3]))
	# Nobody builds, nobody feeds.
	var f0: Dictionary = _run.mechanic_note("", "seared_veins")
	notes.append(f0)
	ok(f0.get("tile") == "Feeds on Bleed · no one here builds it" and f0.get("tile_short") == "Feeds on Bleed · not built here"
		and f0.get("hover") == "Feeds on Bleed: no one here has a card or core rune equipped that builds it yet."
		and f0.get("lit") == false, "§3: a feeder with no builder here reads %s" % [f0])
	var card := _seat_builder()
	ok(card != "", "§3: the Warden seats none of %s when it is drafted and carried" % [BUILDER_TRY])
	var b0: Dictionary = _run.mechanic_note(card)
	notes.append(b0)
	ok(b0.get("tile") == "Builds Bleed" and b0.get("lit") == false and b0.get("hover") == "Builds Bleed: no one here feeds on it yet.",
		"§3: a builder with no feeder here reads %s" % [b0])
	ok(_run.party_builds() == ["bleed"], "§3: with %s carried the party builds %s" % [card, _run.party_builds()])
	# A builder here: the feeder is lit and names him.
	var f1: Dictionary = _run.mechanic_note("", "seared_veins")
	notes.append(f1)
	ok(f1.get("tile") == "Feeds on Bleed · the %s builds it" % w_name and f1.get("tile_short") == "Feeds on Bleed · built here"
		and f1.get("hover") == "Feeds on Bleed: the %s's %s builds it." % [w_name, card] and f1.get("lit") == true,
		"§3: a feeder with the %s's %s here reads %s" % [w_name, card, f1])
	# A feeder worn: the builder is lit and names him.
	_run.party[1]["runes"] = [_worn("seared_veins")]
	var b1: Dictionary = _run.mechanic_note(card)
	notes.append(b1)
	ok(b1.get("tile") == "Builds Bleed · the %s feeds on it" % m_name and b1.get("tile_short") == "Builds Bleed · used here"
		and b1.get("hover") == "Builds Bleed: the %s's Seared Veins feeds on it." % m_name and b1.get("lit") == true,
		"§3: a builder with the %s wearing Seared Veins reads %s" % [m_name, b1])
	var both: Dictionary = _run.mechanic_note("Gut Rip")
	notes.append(both)
	ok(String(both.get("tile", "")) == "Builds and feeds on Bleed", "§3: Gut Rip's note reads %s" % [both])
	ok(_run.mechanic_note("Ironclad").is_empty(), "§3: a card that shares nothing carries a note")
	# A core rune builds: no card, the Volley equipped on the Hunter.
	_seat(BARE)
	_run.party[3]["engines"] = (_run.party[3]["engines"] as Array) + [_engine("engine_volley")]
	ok(_run.party_builds() == ["bleed"], "§3: a Hunter with the Volley core rune equipped builds %s" % [_run.party_builds()])
	var f2: Dictionary = _run.mechanic_note("", "seared_veins")
	notes.append(f2)
	ok(f2.get("hover") == "Feeds on Bleed: the %s's Volley builds it." % h_name and f2.get("lit") == true,
		"§3: a feeder with the Volley here reads %s" % [f2])
	var e2: Dictionary = _run.mechanic_note("", "engine_volley")
	notes.append(e2)
	ok(String(e2.get("tile", "")).begins_with("Builds Bleed"), "§3: the Volley core rune's note reads %s" % [e2])
	var words: Array = []
	for n in notes:
		for k in ["tile", "tile_short", "hover"]:
			var t := String((n as Dictionary).get(k, "")).to_lower()
			if t.contains("party") or t.contains("beast"):
				words.append(t)
	ok(words.is_empty(), "§3: the note says the group's other name: %s" % [words])
	print("    CHECKED %d notes" % notes.size())


# ── §4 — THE GATE AT EVERY DOOR ──────────────────────────────────────────────

func _s4_doors() -> void:
	print("\n§4 — a rune that feeds on Bleed is rolled, answered and seated only while someone here builds it")
	_seat(BARE)
	var mg: Dictionary = _run.party[1]
	var wr: Dictionary = _run.party[0]
	var held: Array = _run.held_engines(mg)
	var owned: Array = Runes.owned_names(mg, _run.party_rune_names())
	ok(not Runes.eligible_ids(mg, owned, []).has("seared_veins") and Runes.eligible_ids(mg, owned, ["bleed"]).has("seared_veins")
		and Runes.eligible_ids(mg, owned).has("seared_veins"),
		"§4: the roll does not withhold Seared Veins with no builder and offer it with one (and a caller passing none is not asked)")
	var w_owned: Array = Runes.owned_names(wr, _run.party_rune_names())
	ok(not Runes.ENGINE_READ.has("slaughterhouse_rune") and Runes.mechanic_read("slaughterhouse_rune") == "bleed"
		and not _run.held_engines(wr).has("bloodrage")
		and Runes.eligible_ids(wr, w_owned, ["bleed"]).has("slaughterhouse_rune")
		and not Runes.eligible_ids(wr, w_owned, []).has("slaughterhouse_rune"),
		"§4: the Slaughterhouse is not a mechanic row offered to a Warrior without Blood Frenzy while someone here builds Bleed")
	ok(Runes.sits_out("seared_veins", held, [], []) and not Runes.sits_out("seared_veins", held, [], ["bleed"])
		and not Runes.sits_out("seared_veins", held, []),
		"§4: the seat does not sit Seared Veins out with no builder and seat it with one")
	ok(Runes.locked_by_mechanic(mg, [], []).has("seared_veins") and not Runes.locked_by_mechanic(mg, [], ["bleed"]).has("seared_veins"),
		"§4: the runes the mechanic gate withholds do not name Seared Veins with no builder, or name it with one")
	var clause := "wait on someone here equipping a card or core rune that builds Bleed"
	ok(Runes.empty_offer_reason(mg, [], []).contains(clause) and not Runes.empty_offer_reason(mg, [], ["bleed"]).contains(clause)
		and not Runes.empty_offer_reason(mg, []).contains(clause),
		"§4: the empty offer's sentence does not add the mechanic's clause exactly when the gate withholds")
	var trip: Array = [Runes.build("seared_veins")]
	ok((_run._engine_seated(mg, trip) as Array).is_empty(), "§4: a queued cache answers Seared Veins with no builder here")
	mg["runes"] = [_worn("seared_veins")]
	ok(_run.sitting_out_rune_names(mg).has("Seared Veins"), "§4: a worn Seared Veins with no builder here is not said to sit out")
	var note := String(_run.rune_sits_out_note("seared_veins", held, _run.worn_rune_ids(mg)))
	var want_note := "Sits out of every fight while no\none here has a card or core rune\nequipped that builds Bleed.\nStill worn: the slot stays filled.\nUnequipping the rune frees the slot."
	var long_lines: Array = Array(note.split("\n")).filter(func(l): return String(l).length() > 44)
	ok(note == want_note and long_lines.is_empty(), "§4: the sits-out sentence reads %s" % note.replace("\n", " | "))
	var card := _seat_builder()
	ok(card != "" and not (_run._engine_seated(mg, trip) as Array).is_empty() and not _run.sitting_out_rune_names(mg).has("Seared Veins"),
		"§4: with the Warden's %s carried, a cache does not answer Seared Veins or the worn one still sits out" % card)
	# Every door of the game passes the party's builders.
	var doors := ["Runes.eligible_ids(", "Runes.sits_out(", "Runes.empty_offer_reason(", "Runes.pool_empty_for(", "Runes.generate("]
	var missing: Array = []
	var calls := 0
	for f in ["scripts/run_state.gd", "scripts/battle.gd", "scripts/map_screen.gd", "scripts/shop_screen.gd", "scripts/events.gd"]:
		var txt := Gate.strip_comments(FileAccess.get_file_as_string("res://" + f))
		for d in doors:
			var i := txt.find(d)
			while i >= 0:
				var args := _call_text(txt, i + d.length() - 1)
				calls += 1
				if not args.contains("party_builds()"):
					missing.append("%s: %s%s)" % [f, d, args.left(60)])
				i = txt.find(d, i + 1)
	print("    CHECKED %d calls at the game's doors" % calls)
	ok(calls >= 10 and missing.is_empty(), "§4: a door of the game does not pass the party's builders: %s" % [missing])
	# The fight's builders equal the run's: a bare party and one carrying a builder.
	for arm in ["bare", "builder"]:
		var over := {}
		if arm == "builder":
			over = {0: {"bm_abilities": [card], "bm_equipped": [card]}}
		var s: Node = await Gate.spawn(self, BARE, {"deterministic": true, "party": over})
		var fight: Array = s.get("_mech_builds")
		var runs: Array = _run.party_builds()
		ok(fight == runs and (fight.is_empty() == (arm == "bare")),
			"§4: the %s fight's builders %s are not the run's %s" % [arm, fight, runs])
		s.queue_free()
		await process_frame


# The text between a call's parentheses, from the opening one at `open_at`.
func _call_text(txt: String, open_at: int) -> String:
	var depth := 0
	var j := open_at
	while j < txt.length():
		var ch := txt[j]
		if ch == "(":
			depth += 1
		elif ch == ")":
			depth -= 1
			if depth == 0:
				return txt.substr(open_at + 1, j - open_at - 1)
		j += 1
	return ""


# ── §5 — BLOOD LOSS ──────────────────────────────────────────────────────────

func _s5_blood_loss() -> void:
	print("\n§5 — Blood Loss: what a bleedout leaves on a body that survives it")
	var m := _consts()
	var info: Dictionary = m.get("STATUS_INFO", {})
	var row: Array = info.get("blood_loss", [])
	var cut: float = m.get("BLOOD_LOSS_CUT", 0.0)
	var turns: int = m.get("BLOOD_LOSS_TURNS", 0)
	ok(row.size() >= 4 and String(row[0]) == "Blood Loss" and String(row[1]) == "Lo", "§5: Blood Loss's row reads %s" % [row])
	var same: Array = []
	for sid in info:
		if String(sid) != "blood_loss" and String((info[sid] as Array)[1]).to_lower() == "lo":
			same.append(sid)
	ok(same.is_empty(), "§5: another status wears Blood Loss's tag, case set aside: %s" % [same])
	ok(row.size() >= 4 and String(row[3]).contains("-%d%% damage dealt" % int(round(cut * 100))) and cut > 0.0 and turns > 0,
		"§5: the chip does not state the cut its constant holds (%s)" % [row])
	ok(BattleUnit.DEBUFF_IDS.has("blood_loss") and not (m.get("DISPEL_NEVER", []) as Array).has("blood_loss"),
		"§5: Blood Loss is not an affliction a cleanse lifts")
	var in_conj: Array = []
	for cid in m.get("CONJUNCTIONS", {}):
		if (m["CONJUNCTIONS"][cid] as Array).has("blood_loss"):
			in_conj.append(cid)
	ok(in_conj.is_empty(), "§5: Blood Loss joins a conjunction: %s" % [in_conj])
	var gl: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/glossary.json"))
	var entry: Dictionary = {}
	var shared: Dictionary = {}
	for e in (gl as Array):
		if String((e as Dictionary).get("id", "")) == "status_blood_loss":
			entry = e
		if String((e as Dictionary).get("id", "")) == "shared_mechanics":
			shared = e
	var gs := Classes.resolve_figures(String(entry.get("short", "")))
	ok(String(entry.get("term", "")) == "Blood Loss" and gs.contains("%d%%" % int(round(cut * 100))) and not gs.contains("{="),
		"§5: the glossary's Blood Loss reads %s" % gs)
	ok(String(shared.get("term", "")) == "Shared Mechanics" and String(shared.get("long", "")).contains("Feeds on: Bleed"),
		"§5: the glossary has no Shared Mechanics line saying what the card's lines mean")
	# The drive: a bleedout on a foe that survives it lays Blood Loss for its turns; on a hero, none.
	var s: Node = await Gate.spawn(self, BARE, {"deterministic": true})
	Engine.time_scale = 100.0
	var foes: Array = (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)
	var f: BattleUnit = foes[0]
	f.max_hp = 999999
	f.hp = 999999
	await s._add_bleed_with_burst(f, 100)
	var st: Dictionary = f.get_status("blood_loss")
	ok(not st.is_empty() and int(st.get("turns", 0)) == turns, "§5: a bleedout left %s on the foe — want Blood Loss for %d turns" % [st, turns])
	var wr: BattleUnit = _hero(s, "warrior")
	wr.hp = wr.max_hp
	await s._add_bleed_with_burst(wr, 100)
	ok(not wr.has_status("blood_loss"), "§5: a hero's bleedout laid Blood Loss — it is the enemies'")
	wr.hp = wr.max_hp
	# The cut: the foe strikes the Mage with Blood Loss and without, on the same dice — the Mage, because the Warden's guard
	# caps a blow, and a capped blow is the same blow whatever cut it took first.
	wr = _hero(s, "mage")
	var plain := 0
	var lost := 0
	for sd in [7, 11, 13, 17, 19, 23]:
		wr.hp = wr.max_hp
		f.remove_status("blood_loss")
		seed(sd)
		await s._resolve(f, f.abilities[0], wr, "good")
		plain = wr.max_hp - wr.hp
		wr.hp = wr.max_hp
		s._apply_status(f, "blood_loss", turns)
		seed(sd)
		await s._resolve(f, f.abilities[0], wr, "good")
		lost = wr.max_hp - wr.hp
		wr.hp = wr.max_hp
		if plain > 0:
			break
	print("    the foe's blow: %d plain, %d in Blood Loss (cut %.2f)" % [plain, lost, cut])
	ok(plain > 0 and lost < plain and absi(lost - int(round(plain * (1.0 - cut)))) <= 2,
		"§5: a foe in Blood Loss dealt %d against %d — want its cut less" % [lost, plain])
	s.queue_free()
	await process_frame


# ── §6 — THE RUNES PAY, AND REFUSE ───────────────────────────────────────────

func _s6_runes() -> void:
	print("\n§6 — Bleed's runes pay with a builder here, and refuse without one")
	_seat(BARE)
	var card := _seat_builder()
	for arm in ["builder", "bare"]:
		var over := {0: {"runes": [_worn("slaughterhouse_rune")]}, 1: {"runes": [_worn("seared_veins")]},
			2: {"runes": [_worn("red_sacrament")]}, 3: {"runes": [_worn("pale_prey")]}}
		if arm == "builder":
			(over[0] as Dictionary)["bm_abilities"] = [card]
			(over[0] as Dictionary)["bm_equipped"] = [card]
		var s: Node = await Gate.spawn(self, BARE, {"deterministic": true, "party": over})
		Engine.time_scale = 100.0
		var pays: bool = String(arm) == "builder"
		ok((s.get("_mech_builds") as Array).has("bleed") == pays, "§6: the %s fight's builders are %s" % [arm, s.get("_mech_builds")])
		var wr: BattleUnit = _hero(s, "warrior")
		var mg: BattleUnit = _hero(s, "mage")
		var cl: BattleUnit = _hero(s, "cleric")
		var hn: BattleUnit = _hero(s, "hunter")
		var foes: Array = (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)
		var f: BattleUnit = foes[0]
		f.max_hp = 999999
		f.hp = 999999
		ok(cl.rune_red_sacrament > 0 and mg.rune_seared_veins > 0 and hn.rune_pale_prey > 0 and wr.rune_bleedout_action > 0,
			"§6: the spawn did not seat the four runes' fields")
		# RED SACRAMENT and THE SLAUGHTERHOUSE, at one bleedout.
		# The want is what the door the rune heals through pays (`heal_amount`, which a hero's own healing taken moves), read
		# on each hero at the same health before the bleedout.
		var before := {}
		var door := {}
		for h in s.get("heroes"):
			var hu: BattleUnit = h
			if not hu.dead and not hu.is_companion:
				hu.hp = int(hu.max_hp / 2)
				hu.heal_amount(maxi(int(round(hu.max_hp * 0.01 * cl.rune_red_sacrament)), 1))
				door[hu] = hu.hp - int(hu.max_hp / 2)
				hu.hp = int(hu.max_hp / 2)
				before[hu] = hu.hp
		wr.free_action_taken = false
		await s._add_bleed_with_burst(f, 100)
		var healed: Array = []
		var wrong: Array = []
		for hu2 in before:
			var want: int = int(door[hu2]) if pays else 0
			var got := (hu2 as BattleUnit).hp - int(before[hu2])
			healed.append(got)
			if got != want:
				wrong.append("%s +%d, want +%d" % [(hu2 as BattleUnit).unit_name, got, want])
		print("    %s: Red Sacrament healed %s" % [arm, healed])
		ok(wrong.is_empty() and (not pays or healed.reduce(func(a, b): return a + b, 0) > 0),
			"§6: Red Sacrament at a bleedout (%s): %s" % [arm, wrong])
		ok(wr.free_action_taken == pays, "§6: the Slaughterhouse's action at a bleedout (%s) — granted %s" % [arm, wr.free_action_taken])
		# A HERO WHO CANNOT BE HEALED is shown and booked nothing: what the bleedout lands is what the Cleric's ledger takes (the
		# readout and Reprisal's book ride `_stat_heal`), never what the rune asked for.
		if pays:
			var sealed := {}
			for h3 in before:
				(h3 as BattleUnit).hp = int((h3 as BattleUnit).max_hp / 2)
				(h3 as BattleUnit).last_overheal = 0
				sealed[h3] = (h3 as BattleUnit).hp
			hn.mod_no_heals = true
			cl.heal_by_turn.clear()
			await s._add_bleed_with_burst(f, 100)
			var landed := 0
			for h4 in sealed:
				landed += (h4 as BattleUnit).hp - int(sealed[h4])
			var booked := 0
			for v in cl.heal_by_turn.values():
				booked += int(v)
			print("    builder, the Hunter unhealable: Red Sacrament landed %d, booked %d" % [landed, booked])
			ok(hn.hp == int(sealed[hn]) and landed > 0 and booked == landed,
				"§6: Red Sacrament on a hero who cannot be healed — landed %d, booked %d (the Hunter +%d)" % [landed, booked,
					hn.hp - int(sealed[hn])])
			hn.mod_no_heals = false
		# SEARED VEINS: the answer, and the tick.
		f.remove_status("blood_loss")
		f.bleed_buildup = 30
		var with_bleed: int = s._seared_veins(f, mg.unit_name, 100)
		var other_src: int = s._seared_veins(f, cl.unit_name, 100)
		f.bleed_buildup = 0
		var no_bleed: int = s._seared_veins(f, mg.unit_name, 100)
		var up := int(round(100 * (1.0 + 0.01 * mg.rune_seared_veins)))
		ok(with_bleed == (up if pays else 100) and other_src == 100 and no_bleed == 100,
			"§6: Seared Veins (%s) — %d with Bleed, %d another's Burn, %d without; want %d, 100, 100" % [arm, with_bleed, other_src,
				no_bleed, up if pays else 100])
		var ticks := []
		for bl in [30, 0]:
			f.hp = 999999
			f.statuses = []
			f.bleed_buildup = bl
			s._apply_status(f, "burn", 3, 0, 20, mg)
			var hp0 := f.hp
			await s._dot_pass(f)
			ticks.append(hp0 - f.hp)
		f.statuses = []
		f.bleed_buildup = 0
		print("    %s: Seared Veins' Burn tick %s (Bleed on the meter, none)" % [arm, ticks])
		ok(int(ticks[1]) > 0 and (int(ticks[0]) > int(ticks[1])) == pays and absi(int(ticks[0]) - (int(round(int(ticks[1]) * (1.0 + 0.01 * mg.rune_seared_veins))) if pays else int(ticks[1]))) <= 1,
			"§6: Seared Veins' tick (%s): %s" % [arm, ticks])
		# PALE PREY: a crit certain before the rune, so its share over a certainty is the crit's size (EW), on the same dice.
		var dmg := []
		for with_bl in [true, false]:
			f.hp = 999999
			f.statuses = []
			if with_bl:
				s._apply_status(f, "blood_loss", 2)
			hn.crit_bonus = 1.0 - float(_consts().get("CRIT_CHANCE", 0.05))
			hn.crit_pity = 0
			hn.second_resource = 0
			hn.cooldowns.clear()
			hn.resource = 99999
			seed(7)
			await s._resolve(hn, hn.abilities[0], f, "good")
			dmg.append(999999 - f.hp)
		f.statuses = []
		print("    %s: Pale Prey's strike %s (in Blood Loss, not)" % [arm, dmg])
		ok(int(dmg[1]) > 0 and ((int(dmg[0]) > int(dmg[1])) if pays else (int(dmg[0]) == int(dmg[1]))),
			"§6: Pale Prey (%s): %s" % [arm, dmg])
		s.queue_free()
		await process_frame
	var src := Gate.fn_body("scripts/battle.gd", "_add_bleed_with_burst", {})
	ok(src.contains("butcher_rune != null and _mech_builds.has(\"bleed\")") and not src.contains("butcher_rune.has_engine("),
		"§6: the Slaughterhouse's read site does not ask whether someone here builds Bleed")


# ── §7 — THE TILE ────────────────────────────────────────────────────────────

func _s7_tile() -> void:
	print("\n§7 — the picks screen's draft tile of a builder carries the note")
	_seat(BARE)
	var card := _seat_builder()
	_run.party[0]["bm_abilities"] = []
	_run.party[0]["bm_equipped"] = []
	_run.party[1]["runes"] = [_worn("seared_veins")]
	_run.award_draft_pick(_run.party[0])
	var offer: Array = [card]
	for nm in Classes.draft_pool("warrior"):
		if offer.size() < 3 and Classes.mechanic_builds(String(nm)).is_empty() and Classes.mechanic_feeds(String(nm)).is_empty() \
				and not Classes.offerable([String(nm)], _run.held_engines(_run.party[0])).is_empty():
			offer.append(String(nm))
	_run.party[0]["draft_candidates"] = [offer]
	var screen: Node = load("res://scenes/map.tscn").instantiate()
	root.add_child(screen)
	var ov: Node = null
	for _i in 30:
		await Gate.frames(self, 1)
		ov = Gate.hero_draft(screen)
		if ov != null:
			break
	ok(ov != null, "§7: the arrival opened no picks screen with a draft owed")
	if ov == null:
		screen.queue_free()
		return
	var tiles: Array = Gate.hero_buttons(ov, "_stage_draft", 0)
	var lit_n := 0
	var plain_n := 0
	for t in tiles:
		var nm2 := String(Gate.bound_args(t, "_stage_draft")[1])
		var note: Dictionary = _run.mechanic_note(nm2)
		var sy: Variant = (t as Button).get_meta("tile_synergy") if (t as Button).has_meta("tile_synergy") else null
		if note.is_empty():
			ok(sy == null, "§7: %s shares nothing and its tile carries a line" % nm2)
			plain_n += 1
			continue
		var lbl: Label = sy as Label
		ok(lbl != null and (String(lbl.text) == String(note["tile"]) or String(lbl.text) == String(note["tile_short"]))
			and lbl.autowrap_mode == TextServer.AUTOWRAP_OFF,
			"§7: %s's tile line reads %s — the note's is %s" % [nm2, lbl.text if lbl != null else "nothing", note])
		var gold: Color = lbl.get_theme_color("font_color") if lbl != null else Color.BLACK
		ok(bool(note["lit"]) and gold.r > 0.9 and gold.g > 0.8 and gold.b < 0.6, "§7: %s's lit line is not in gold (%s)" % [nm2, gold])
		(t as Button).emit_signal("mouse_entered")
		await Gate.frames(self, 1)
		var body: Variant = screen.get("_picks_detail_body")
		var bl: Label = body as Label if body is Label and is_instance_valid(body) else null
		ok(bl != null and String(bl.text).contains(String(note["hover"])), "§7: %s's hover does not carry the note's sentence" % nm2)
		lit_n += 1
	print("    CHECKED %d tiles: %d lit, %d sharing nothing" % [tiles.size(), lit_n, plain_n])
	ok(lit_n == 1 and tiles.size() >= 2, "§7: the draft row drew %d tiles, %d lit — want one builder among them" % [tiles.size(), lit_n])
	screen.queue_free()
	await process_frame


# ── §8 — THE PLAYER's FILES ──────────────────────────────────────────────────

func _s8_the_players_files() -> void:
	print("\n§8 — the player's files are as this gate found them")
	for p in _player:
		var was: Array = _player[p]
		var now_has := FileAccess.file_exists(p)
		ok(now_has == bool(was[0]), "§8: %s %s" % [p, "appeared" if now_has else "vanished"])
		# Asked of every file, present or not, so the count does not follow which files the lane's own user folder holds.
		ok(not (now_has and bool(was[0])) or FileAccess.get_file_as_bytes(p) == was[1], "§8: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
