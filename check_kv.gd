# BATCH KV — THE DRAFT LABEL: A CARD SAYS WHICH CONJUNCTION IT FEEDS (the designer's *Yes, label next*; HS §3e's ruling,
# owed with the second conjunction).
#
# What this gate asserts, section by section (`docs/reports/KV.md` has the working):
#
#   §1  THE LINES, OFF THE DATA: a card feeding an ingredient gets one line for each conjunction it joins, the recipe in the
#       block's form, every name read off `battle.CONJUNCTIONS` and `STATUS_INFO`; a card feeding none gets none; the table names
#       cards, repeats no field, and no card feeds both halves of one conjunction; the label's code says no *tier*.
#   §2  THE CENSUS, EXACT: every card of the corpus cast on a clean board — at two grades, the Warrior in both guards — then,
#       where it laid nothing, on three primed boards, and struck back where it left its caster a status; a snare, a line and a
#       deadfall it set spring, a wound it opened drips, and a blade it anointed strikes, each before the count (KY, KZ); the Old
#       Gods' engine sits off the caster, so its mark is never a card's (KZ, §2d's two arms); the ingredients each lands are
#       `Classes.conj_feeds` (its field and the table), no more and no fewer.
#   §3  THE PLACE: the lines sit in the draft card's block above the gated tell, and the block is what the draft card, the Kit
#       panel's hover and the upgrade preview read.
#   §4  THE WIDTH: every label line inside the 258px card at font 11.
#   §5  THE RECORD: master.html's draft bullet shows the label and its conjunction block names it; docs/design-rules.md's
#       draft-label rule names the label's door.
#   §6  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a player reads the line in time to draft by it — the
# designer's play reads that; and what an engine, a rune or a talent lays later (KV's reading 3: the condition is the card's
# own).
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://kv_profile.json"
const SCRATCH_RELICS := "user://kv_relics.json"
const GRADES := ["good", "perfect"]
const SEEDS := [7]   # the dice out: the board is deterministic and no hero status rolls a chance (the blocks' reader's L2)
const GUARDS := ["defensive", "aggressive"]
const CARD_PX := 258.0   # check_ck_width's: DRAFT_COL_W (296) - 38
const FONT_SIZE := 11
const LINE := "Conjunction: %s (%s + %s)"

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH KV — THE DRAFT LABEL: A CARD SAYS WHICH CONJUNCTION IT FEEDS")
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
	_s1_lines()
	await _s2_census()
	_s3_place()
	_s4_width()
	_s5_record()
	Engine.time_scale = 1.0
	_s6_the_players_files()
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
	return (load("res://scripts/battle.gd") as Script).get_script_constant_map()


# Every ingredient the table names, and for each the conjunctions it joins with its partner — read off the data.
func _joins() -> Dictionary:
	var m := _consts()
	var table: Dictionary = m.get("CONJUNCTIONS", {})
	var out := {}
	for cid in table:
		var pair: Array = table[cid]
		for i in 2:
			var id := String(pair[i])
			if not out.has(id):
				out[id] = []
			(out[id] as Array).append([String(pair[1 - i]), String(cid)])
	return out


func _engine(id: String) -> Dictionary:
	var r: Dictionary = Runes.build(id)
	r["equipped"] = true
	return r


func _hero(scene: Node, key: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if String((h as BattleUnit).hero_key) == key and not (h as BattleUnit).is_companion:
			return h
	return null


# ── §1 — THE LINES, OFF THE DATA ─────────────────────────────────────────────

func _s1_lines() -> void:
	print("\n§1 — one line for each conjunction a card feeds, the recipe, every name off the data")
	var m := _consts()
	var info: Dictionary = m.get("STATUS_INFO", {})
	var table: Dictionary = m.get("CONJUNCTIONS", {})
	var bad: Array = []
	var lines_n := 0
	var fed := 0
	var both: Array = []
	for ab in Classes.ability_corpus():
		var feeds: Array = Classes.conj_feeds(ab)
		if feeds.is_empty():
			if not Classes.conjunction_lines(ab).is_empty():
				bad.append("%s feeds nothing and carries a label" % ab.display_name)
			continue
		fed += 1
		var want := PackedStringArray()
		for cid in table:
			var pair: Array = table[cid]
			if feeds.has(String(pair[0])) and feeds.has(String(pair[1])):
				both.append("%s feeds both halves of %s" % [ab.display_name, cid])
			if feeds.has(String(pair[0])) or feeds.has(String(pair[1])):
				want.append(LINE % [String(info[cid][0]), String(info[pair[0]][0]), String(info[pair[1]][0])])
		var got: PackedStringArray = Classes.conjunction_lines(ab)
		lines_n += got.size()
		if got != want:
			bad.append("%s: %s, want %s" % [ab.display_name, got, want])
	print("    %d cards feed a conjunction, %d lines" % [fed, lines_n])
	ok(fed > 0 and bad.is_empty(), "§1: a card's label is not its feeds' conjunctions, named off the data: %s" % [bad])
	ok(both.is_empty(), "§1: a card feeds both halves of one conjunction — its label would read as needing a partner: %s" % [both])
	# THE SHAPES, by name: a Chill reads Rupture's and Seize's, a Burn Rupture's and (since KX) Marrowfire's, a Cripple Seize's.
	ok(Array(Classes.conjunction_lines(Classes.pool_ability("Frostbolt"))) == ["Conjunction: Rupture (Burn + Chilled)", "Conjunction: Seize (Chilled + Cripple)"],
		"§1: Frostbolt (Chilled) does not read both recipes: %s" % [Classes.conjunction_lines(Classes.pool_ability("Frostbolt"))])
	ok(Array(Classes.conjunction_lines(Classes.pool_ability("Fireball"))) == ["Conjunction: Rupture (Burn + Chilled)", "Conjunction: Marrowfire (Sunder + Burn)",
			"Conjunction: Pitchfire (Tarred + Burn)"],  # LV — the sixth
		"§1: Fireball (Burn) does not read Rupture's recipe, Marrowfire's and Pitchfire's: %s" % [Classes.conjunction_lines(Classes.pool_ability("Fireball"))])
	ok(Array(Classes.conjunction_lines(Classes.pool_ability("Bola"))) == ["Conjunction: Seize (Chilled + Cripple)"],
		"§1: Bola (Cripple) does not read Seize's recipe: %s" % [Classes.conjunction_lines(Classes.pool_ability("Bola"))])
	ok(Classes.conjunction_lines(Classes.pool_ability("Ironclad")).is_empty(), "§1: Ironclad, feeding nothing, carries a label")
	# THE TABLE: every name a card; no row repeats its card's field (two copies of one fact, the blocks' reader's M2).
	var not_card: Array = []
	var twice: Array = []
	for nm in Classes.CONJ_FEEDS:
		var ab2: Ability = Classes.pool_ability(String(nm))
		if ab2 == null:
			not_card.append(nm)
			continue
		if (Classes.CONJ_FEEDS[nm] as Array).has(String(ab2.applies_status.get("id", ""))):
			twice.append(nm)
	ok(not_card.is_empty() and twice.is_empty(), "§1: the table names no card %s, or repeats a field %s" % [not_card, twice])
	# NO *tier* (check_ht §2's sweep reads unit.gd and battle.gd, not this code — the blocks' reader's L9).
	var src := Gate.fn_body("scripts/classes.gd", "conjunction_lines", {}) + Gate.fn_body("scripts/classes.gd", "conj_feeds", {})
	ok(src.length() > 100 and not src.to_lower().contains("tier"), "§1: the label's code names a tier")


# ── §2 — THE CENSUS, EXACT ───────────────────────────────────────────────────

func _s2_census() -> void:
	print("\n§2 — every card cast on a clean board: the ingredients it lands are its feeds")
	# check_hu §2b's board: the Mage holds both his fire and his ice engines, the Hunter the Survivalist's — and since KX the
	# Sharpshooter's too: Called Shot lays its Sunder only from a hero holding Lethal Aim (KX's pre-run found the census blind to it).
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "mystic"], {"deterministic": true,
		"party": {1: {"engines": [_engine("engine_pyromancer"), _engine("engine_cryomancer")]},
			3: {"engines": [_engine("engine_mystic"), _engine("engine_sharpshooter")]}}})
	Engine.time_scale = 100.0
	var by_class := {"warrior": _hero(s, "warrior"), "mage": _hero(s, "mage"), "cleric": _hero(s, "cleric"),
		"hunter": _hero(s, "hunter")}
	for ck in by_class:
		ok(by_class[ck] != null, "§2: the census board seats no %s" % ck)
	var owner := {}
	for ck2 in by_class:
		var names: Array = Classes.draft_pool(ck2) + Classes.class_kit_names(ck2)
		for sp in Classes.SPEC_IDS[ck2]:
			names += Classes.spec_pool(sp) + Classes.core_enablers(sp)
			for a in Classes.spec_abilities(sp):
				if a != null:
					names.append(a.display_name)
		for kab in Classes.kit(ck2):
			names.append(kab.display_name)   # the class basics: Strike, Magic Bolt, Smite (the new text's reader's H1)
		for nm in names:
			if not owner.has(nm):
				owner[nm] = ck2
	# A card a talent grants is the tree's, which every class buys into: the Warrior casts it (none is granted since FX).
	for tg in Classes.talent_granted_names():
		if not owner.has(tg):
			owner[tg] = "warrior"
	var ingredients: Array = _joins().keys()
	# THE BASELINE: every foe strikes every hero on a clean board with no card cast — what the seated engines alone lay on a
	# striker. It must be nothing, or the rider drive would credit a card with an engine's work.
	var base: Array = []
	for h0 in s.get("heroes"):
		var r0: Array = await _cast(s, h0, null, "", "good", 7, ingredients)
		for id0 in r0[1]:
			if not base.has(id0):
				base.append(id0)
	print("    the baseline strike, no card cast: %s" % [base])
	ok(base.is_empty(), "§2: a strike on a clean hero lays %s with no card cast — an engine would be credited to a card" % [base])
	var found := {}
	var casts := 0
	var cards := 0
	var primed := 0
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
		var landed := {}
		var usable := false
		for gd in guards:
			for grade in GRADES:
				for sd in SEEDS:
					var r: Array = await _cast(s, caster, ab, String(gd), String(grade), int(sd), ingredients)
					if r[0]:
						continue
					usable = true
					casts += 1
					for id in r[1]:
						landed[id] = true
		# A CARD REFUSED ON A CLEAN BOARD needs something there first (Firedraw a Burn to move, Rimebinding a body the
		# Cryomancer holds): it is driven again on three primed boards — the other foes carrying every ingredient, the target
		# carrying them, another foe held in the Cryomancer's ice — and an ingredient counts where it lands on a foe that lacked it.
		if landed.is_empty():
			for prime in ["others", "target", "held"]:
				for grade2 in GRADES:
					for sd2 in SEEDS:
						var r2: Array = await _cast(s, caster, ab, "", String(grade2), int(sd2), ingredients, String(prime))
						if r2[0]:
							continue
						usable = true
						casts += 1
						primed += 1
						for id2 in r2[1]:
							landed[id2] = true
		if not usable:
			never.append(nm2)
		if not landed.is_empty():
			var ids: Array = landed.keys()
			ids.sort()
			found[nm2] = ids
	s.queue_free()
	await process_frame
	await _s2b_barb()
	await _s2d_old_gods()
	var hunter_never: Array = never.filter(func(n): return String(owner.get(n, "")) == "hunter")
	var c2: Array = await _s2c_companions(hunter_never, ingredients)
	for nm6 in (c2[0] as Dictionary):
		found[nm6] = (c2[0] as Dictionary)[nm6]
	for nm7 in (c2[1] as Array):
		never.erase(nm7)
	casts += int(c2[2])
	var corpus_n := Classes.ability_corpus().size()
	print("    CHECKED %d of %d cards, %d casts (%d on a primed board); refused at every drive: %d %s" % [cards, corpus_n, casts,
		primed, never.size(), never])
	print("    the census: %s" % [found])
	ok(cards == corpus_n and casts >= 500, "§2: the census drove %d of the corpus's %d cards, %d casts" % [cards, corpus_n, casts])
	var feeds := {}
	for ab5 in Classes.ability_corpus():
		var fd: Array = Classes.conj_feeds(ab5)
		if not fd.is_empty():
			var fs: Array = fd.duplicate()
			fs.sort()
			feeds[ab5.display_name] = fs
	var missing: Array = []
	var extra: Array = []
	for nm3 in found:
		if feeds.get(nm3, []) != found[nm3]:
			missing.append("%s lands %s, the feeds say %s" % [nm3, found[nm3], feeds.get(nm3, [])])
	for nm4 in feeds:
		if not found.has(nm4):
			extra.append("%s (the feeds say %s, the census landed none)" % [nm4, feeds[nm4]])
	print("    the feeds: %d cards (%d by the table)" % [feeds.size(), Classes.CONJ_FEEDS.size()])
	ok(missing.is_empty(), "§2: a card lands an ingredient its feeds do not name: %s" % [missing])
	ok(extra.is_empty(), "§2: the feeds name a card that landed no ingredient: %s" % [extra])


# BATCH KY — THE HOLD's TWO ARMS, ON A BOARD OF THEIR OWN: the Survivalist wears Thin Blood — seated by the spawn as a run seats
# a worn rune, never written onto the unit (`check_gw` §2's shape) — so the barb is certain on every strike at him; struck with
# the engine in its seat, the strikers take a Poison (the arm that shows the barb is there to hold), and struck with it held out,
# none.
func _s2b_barb() -> void:
	var thin_r: Dictionary = Runes.build("thin_blood")
	thin_r["equipped"] = true
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "mystic"], {"deterministic": true,
		"party": {3: {"runes": [thin_r]}}})
	Engine.time_scale = 100.0
	var hunter: BattleUnit = _hero(s, "hunter")
	var foes: Array = (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)
	ok(hunter != null and hunter.has_engine("trapper") and hunter.rune_thin_blood > 0 and not foes.is_empty(),
		"§2b: the barb's board seats no Survivalist holding the Trapper engine and wearing Thin Blood")
	if hunter == null or foes.is_empty():
		s.queue_free()
		await process_frame
		return
	var seats_before: Array = hunter.engines.duplicate()
	var got := []
	for hold in [false, true]:
		for u in (s.get("heroes") as Array) + foes:
			if not (u as BattleUnit).dead:
				(u as BattleUnit).statuses = []
				(u as BattleUnit)._refresh_chips()
		for e in foes:
			(e as BattleUnit).max_hp = 999999
			(e as BattleUnit).hp = 999999
		Engine.time_scale = 100.0
		await _strike_back(s, foes, hunter, hold)
		got.append(foes.filter(func(e): return (e as BattleUnit).has_status("poison")).size())
	print("    the barb, certain: %d striker(s) Poisoned with the engine seated, %d with it held out" % [got[0], got[1]])
	ok(got[0] > 0, "§2b: with Thin Blood and the engine seated no striker took the barb's Poison — the hold proves nothing")
	ok(got[1] == 0, "§2b: with the engine held out %d striker(s) took a Poison — the hold does not hold the barb" % got[1])
	ok(hunter.engines == seats_before, "§2b: the strike-back did not give the Hunter his engines back in their seats: %s" % [hunter.engines])
	s.queue_free()
	await process_frame


# BATCH KY — §2c, THE CARDS A COMPANION ANSWERS (the new text's reader's H1): a Hunter card refused at every drive on the census
# board — its Survivalist has no beast to call or to order — is driven again on a Beastmaster's board, with no beast standing and
# with each kind standing (the three every pet card offers, and the rune's), at both grades; what it lays on a foe that lacked it
# counts as on the first board. An Ursus's arrival roars a Mocked (Summon Ursus, Call the Wilds), and Bestial Wrath's bear drags
# three. Returns [what each card landed, the cards it could cast, its casts].
func _s2c_companions(names: Array, ingredients: Array) -> Array:
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "beastmaster"], {"deterministic": true})
	Engine.time_scale = 100.0
	var h: BattleUnit = _hero(s, "hunter")
	ok(h != null and h.has_engine("pack"), "§2c: the companion board seats no Beastmaster holding the Pack engine")
	var found := {}
	var usable: Array = []
	var casts := 0
	if h == null:
		s.queue_free()
		await process_frame
		return [found, usable, casts]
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
		var landed := {}
		for kind in kinds:
			for grade in GRADES:
				for sd in SEEDS:
					for b in h.beasts.duplicate():
						s._free_beast(h, b)
					await process_frame
					if String(kind) != "":
						await s._do_summon(h, String(kind), h)
					var r: Array = await _cast(s, h, ab, "", String(grade), int(sd), ingredients)
					if r[0]:
						continue
					casts += 1
					if not usable.has(nm):
						usable.append(nm)
					for id in r[1]:
						landed[id] = true
		if not landed.is_empty():
			var ids: Array = landed.keys()
			ids.sort()
			found[nm] = ids
	for b2 in h.beasts.duplicate():
		s._free_beast(h, b2)
	print("    the companion board: %d of %d cards cast, %d casts, beasts %s; landed %s" % [usable.size(), names.size(), casts,
		kinds, found])
	ok(usable.size() > 0 and casts > 0, "§2c: the companion board cast none of the %d cards — the drive asks nothing" % names.size())
	s.queue_free()
	await process_frame
	return [found, usable, casts]


# One cast: every body wiped, the foes made too big to fall, the caster paid in full, the Warrior in `guard`; on a primed board
# (`prime`) the other foes, or the target, carry every ingredient first. Returns [refused, the ingredients that landed on a foe
# that lacked them].
func _cast(s: Node, caster: BattleUnit, ab: Ability, guard: String, grade: String, sd: int, ingredients: Array,
		prime := "", hold_gods := true) -> Array:
	# check_hu §2b's wipe: no status, no Break standing or pending, no pressure — a Break's hitstop puts the time scale back to
	# one (`battle._break_impact`), so the scale is set again before every cast.
	for u in (s.get("heroes") as Array) + (s.get("enemies") as Array):
		if not (u as BattleUnit).dead:
			(u as BattleUnit).statuses = []
			(u as BattleUnit).broken = false
			(u as BattleUnit).broken_pending = false
			(u as BattleUnit).pressure = 0
			(u as BattleUnit)._refresh_chips()
			(u as BattleUnit).cooldowns.clear()
	# BATCH KX — the caster's cooldowns clear even when it has fallen: the strike-backs fell the Warden and the wipe above skips
	# the fallen, so a card with a cooldown was cast at Good and refused at every cast after (Sever's Sunder is its Perfect's).
	caster.cooldowns.clear()
	Engine.time_scale = 100.0
	(s.get("_holds") as Array).clear()
	# BATCH KZ — THE OLD GODS' MARK IS THE ENGINE's, NOT A CARD's (KV's reading 3): Wrath of the Old Gods lays a Ruin wherever its
	# holder lands any affliction, so with the engine in the caster's seat every affliction he casts would be credited a Ruin. The
	# engine sits off the caster, on another standing hero, so an Occultist still stands for a Ruin a card's own handler lays
	# (`_gain_ruin` asks only that one stands — Covenant of Ash's two, Bewitch's mark), and `_s2d_old_gods` proves the hold with
	# both arms. A deadfall an earlier cast armed is disarmed: it is a hero's field, which the wipe above does not reach.
	_seat_old_gods(s, caster, not hold_gods)
	for dh in s.get("heroes"):
		(dh as BattleUnit).deadfall_armed = 0
		(dh as BattleUnit).tar_pit_armed = false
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
		return [true, []]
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
				# BATCH KX — a Sunder, the fourth ingredient, primed LAST: before the Burn it would make a Marrowfire and no Rupture,
				# and Firedraw's and Pyre Wake's boards need the Burn standing (the blocks' reader's L7).
				s._apply_status(e0, "sunder", 3, 0, 0, _hero(s, "warrior"))
				# BATCH KY — a Poison and a Mocked, the fifth and sixth ingredients (Foxglove's), primed after: they share no
				# conjunction with the four above, so the order decides nothing.
				s._apply_status(e0, "poison", 5, 0, 6, _hero(s, "hunter"))
				s._apply_status(e0, "mocked", 3, (s.get("heroes") as Array).find(_hero(s, "warrior")), 0, _hero(s, "warrior"))
				# BATCH KZ — a Ruin and a Stun, the seventh and eighth (Reckoning's), primed last: they share no conjunction with the six
				# above, and the Ruin's door needs an Occultist standing, which the hold keeps (Transference's board needs the mark).
				s._gain_ruin(e0, 2)
				s._apply_status(e0, "stunned", 1, 0, 0, _hero(s, "warrior"))
	var before := {}
	for e1 in foes:
		before[e1] = []
		for id0 in ingredients:
			if (e1 as BattleUnit).has_status(String(id0)):
				(before[e1] as Array).append(id0)
	if ab != null and not bool(s._ability_usable(caster, ab)):
		return [true, []]
	var own_before: Array = caster.statuses.map(func(x): return String(x.id))
	seed(sd)
	if ab != null:
		await s._resolve(caster, ab, tgt, grade)
	# A RIDER: a cast that lays a status on its caster whose strikers take an ingredient (Immolate, Hoarfrost Armor, Stalking
	# Horse's cycle — each handler lays its buff on the caster, whatever the card's target) — so when the caster carries a status
	# he did not, every foe strikes him (check_hu §2c's shape), and what they take counts. The baseline (no card) strikes too.
	var own_new := caster.statuses.filter(func(x): return not own_before.has(String(x.id)))
	if ab == null or not own_new.is_empty():
		await _strike_back(s, foes, caster)
	# BATCH KY — A SNARE SPRINGS BEFORE THE COUNT: a Snare Trap's Poison is its spring's, at the snared body's next turn start
	# (`battle._snare_spring`, its own function since KY), so every snared foe springs here, as its turn would spring it.
	for sn in foes:
		if (sn as BattleUnit).has_status("snared"):
			s._snare_spring(sn)
	# BATCH KZ — AND A LINE, A DEADFALL AND A WOUND PAY BEFORE THE COUNT, as the snare does: Snare Line's spring and Suffering's
	# drip come at the marked body's turn start (`_snare_line_tick`, `_suffering_tick`), and a deadfall the cast armed springs on
	# the first foe to stir (`_deadfall_tick`), so each is driven here as that turn would drive it. And a cast that anoints the
	# heroes' blades (Anointing: every hero's hits lay a Ruin) is struck forward — a standing anointed hero's first card at the
	# first foe, since the caster may have fallen on this board (the wipe skips the fallen, and the anointing skips them too).
	for sl in foes:
		if (sl as BattleUnit).has_status("snare_line"):
			s._snare_line_tick(sl)
		if (sl as BattleUnit).has_status("suffering"):
			s._suffering_tick(sl)
	if caster.deadfall_armed > 0 and not (foes[0] as BattleUnit).dead:
		s._deadfall_tick(foes[0])
	# BATCH LV — a Tar Pit springs on the first foe to stir, and a branded foe's own attack lays its Ruin: each is a write the cast
	# leaves to come, as the anointing's is.
	if caster.tar_pit_armed and not (foes[0] as BattleUnit).dead:
		s._tar_pit_tick(foes[0])
	if (foes[0] as BattleUnit).has_status("judgment_brand") and not (foes[0] as BattleUnit).dead:
		await _strike_back(s, [foes[0]], caster)
	if ab != null and not (foes[0] as BattleUnit).dead:
		for bh in s.get("heroes"):
			var bu: BattleUnit = bh
			if bu.dead or bu.is_companion or not bu.has_status("anointed"):
				continue
			bu.cooldowns.clear()
			bu.resource = 99999
			await s._resolve(bu, bu.abilities[0], foes[0], "good")
			break
	var out: Array = []
	for e2 in foes:
		for id in ingredients:
			if (e2 as BattleUnit).has_status(String(id)) and not (before[e2] as Array).has(id) and not out.has(id):
				out.append(id)
	return [false, out]


# BATCH KY — THE TRAPPER's BARB IS HELD OUT OF A STRIKE-BACK: a Survivalist struck Poisons the striker one strike in four
# (`battle._resolve`, `strike_target.has_engine("trapper")`), the engine's work and a coin — and since Foxglove a Poison is an
# ingredient, so the barb would credit a card with it, or red the baseline. The struck hero holds no Trapper engine for the
# strikes and gets it back in its seat after; what a CARD laid on him (Stalking Horse's cycle) still pays out. `_s2b_barb`
# proves the hold with both arms.
func _strike_back(s: Node, foes: Array, tgt: BattleUnit, hold_barb := true) -> void:
	var seat := tgt.engines.find("trapper") if hold_barb else -1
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


# BATCH KZ — THE OLD GODS' ENGINE, SEATED FOR A CAST: on the caster (`on_caster`, §2d's seated arm), or else on another standing
# hero — moved there if the caster holds it — so an Occultist stands for every Ruin a card lays and none is the Wrath's on the
# caster's own landing. A board seating no holder is left as it is.
func _seat_old_gods(s: Node, caster: BattleUnit, on_caster: bool) -> void:
	var holder: BattleUnit = null
	for h in s.get("heroes"):
		if (h as BattleUnit).engines.has("old_gods"):
			holder = h
	if holder == null:
		return
	var to: BattleUnit = caster if on_caster else null
	if not on_caster:
		if holder != caster and not holder.dead:
			return
		for h2 in s.get("heroes"):
			if h2 != caster and not (h2 as BattleUnit).dead and not (h2 as BattleUnit).is_companion:
				to = h2
				break
	if to == null or to == holder:
		return
	holder.engines.erase("old_gods")
	to.engines.append("old_gods")


# BATCH KZ — THE OLD GODS' HOLD's TWO ARMS, ON A BOARD OF THEIR OWN: Hex of Ruin lays its field's affliction, and the Ruin beside
# it is the Wrath's alone — cast with the engine in its caster's seat it lands a Ruin (the arm that shows the hold has something to
# hold), and with the engine held off him none; Covenant of Ash's own two land in both arms (a card's own Ruin is not held).
func _s2d_old_gods() -> void:
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "mystic"], {"deterministic": true})
	Engine.time_scale = 100.0
	var occ: BattleUnit = _hero(s, "cleric")
	ok(occ != null and occ.has_engine("old_gods"), "§2d: the hold's board seats no Occultist holding the Old Gods")
	if occ == null:
		s.queue_free()
		await process_frame
		return
	var ingredients: Array = _joins().keys()
	var got := {}
	for nm in ["Hex of Ruin", "Covenant of Ash"]:
		var ab: Ability = s._find_ability(occ, nm)
		if ab == null:
			ab = Classes.pool_ability(nm)
			occ.abilities.append(ab)
		for hold in [false, true]:
			var r: Array = await _cast(s, occ, ab, "", "good", 7, ingredients, "", hold)
			got["%s, %s" % [nm, "held off" if hold else "seated"]] = [] if r[0] else r[1]
	print("    the hold, what landed: %s" % [got])
	ok((got.get("Hex of Ruin, seated", []) as Array).has("ruin"),
		"§2d: Hex of Ruin cast with the engine in its seat laid no Ruin — the hold proves nothing")
	ok(not (got.get("Hex of Ruin, held off", []) as Array).has("ruin"),
		"§2d: Hex of Ruin cast with the engine held off its caster laid a Ruin — the hold does not hold")
	ok((got.get("Covenant of Ash, seated", []) as Array).has("ruin") and (got.get("Covenant of Ash, held off", []) as Array).has("ruin"),
		"§2d: Covenant of Ash's own Ruin did not land in both arms — the hold took a card's own Ruin")
	s.queue_free()
	await process_frame


# ── §3 — THE PLACE ───────────────────────────────────────────────────────────

func _s3_place() -> void:
	print("\n§3 — the lines in the draft card's block, above the gated tell, on its three surfaces")
	var placed := 0
	var wrong: Array = []
	var fed_names: Array = []
	for ab0 in Classes.ability_corpus():
		if not Classes.conj_feeds(ab0).is_empty():
			fed_names.append(ab0.display_name)
	for nm in fed_names:
		var ab: Ability = Classes.pool_ability(String(nm))
		var block: PackedStringArray = Classes.computed_block(ab, 0, "Mana").split("\n")
		var lines: PackedStringArray = Classes.conjunction_lines(ab)
		var at := Array(block).find(lines[0]) if not lines.is_empty() else -1
		if at < 0:
			wrong.append("%s: not in the block" % nm)
			continue
		for i in lines.size():
			if at + i >= block.size() or block[at + i] != lines[i]:
				wrong.append("%s: its lines are not together in the block" % nm)
		if ab.gated and not Classes.computed_block(ab, 0, "Mana").ends_with(Classes.GATED_TELL):
			wrong.append("%s: the gated tell is not last" % nm)
		placed += 1
	print("    CHECKED %d of %d labelled blocks" % [placed, fed_names.size()])
	ok(placed == fed_names.size() and placed > 0 and wrong.is_empty(), "§3: a label is not in its card's block, together, above the tell: %s" % [wrong])
	# THE TELL STAYS LAST — no fed card is gated today, so the case is built (the blocks' reader's M4): Frostbolt made gated.
	var g: Ability = Classes.pool_ability("Frostbolt")
	g.gated = true
	var gbs: String = Classes.computed_block(g, 0, "Mana")
	var gl: PackedStringArray = Classes.conjunction_lines(g)
	print("    a gated feed's block ends: %s" % [gbs.right(120).replace("\n", " | ")])
	# The tell is one string of its own lines (`Classes.GATED_TELL`), so the block's END is read, never its last line.
	ok(gl.size() == 2 and gbs.ends_with("\n".join(gl) + "\n" + Classes.GATED_TELL),
		"§3: on a gated feed the label does not sit just above the tell, which stays last")
	# THE THREE SURFACES read the one block (CK §1): the draft card and the Kit panel's hover call it, and the upgrade preview
	# diffs it.
	var map_src := preload("res://battle_source.gd").get_file_as_string("res://scripts/map_screen.gd")
	var run_src := preload("res://battle_source.gd").get_file_as_string("res://scripts/run_state.gd")
	ok(map_src.contains("Classes.computed_block(ab, 0, res_name)") and run_src.contains("Classes.computed_block(ab, int(cfg.get(\"attack\", 100)),")
		and run_src.contains("Classes.computed_block(now, 0, res)"),
		"§3: the draft card, the Kit panel's hover or the upgrade preview no longer reads the block")
	var cb := Gate.fn_body("scripts/classes.gd", "computed_block", {})
	var call_at := cb.find("conjunction_lines(ab)")
	var tell_at := cb.find("if ab.gated:")
	ok(call_at > 0 and tell_at > call_at, "§3: the block does not add the label above the gated tell")


# ── §4 — THE WIDTH ───────────────────────────────────────────────────────────

func _s4_width() -> void:
	print("\n§4 — every label line inside the 258px card")
	var font := ThemeDB.fallback_font
	var widest := 0.0
	var over: Array = []
	for ab in Classes.ability_corpus():
		for ln in Classes.conjunction_lines(ab):
			var px := font.get_string_size(String(ln), HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
			widest = maxf(widest, px)
			if px > CARD_PX:
				over.append("%s: %s (%.0fpx)" % [ab.display_name, ln, px])
	print("    the widest label line: %.0fpx of %.0f" % [widest, CARD_PX])
	ok(widest > 0.0 and over.is_empty(), "§4: a label line runs past the card: %s" % [over])


# ── §5 — THE RECORD ──────────────────────────────────────────────────────────

func _s5_record() -> void:
	print("\n§5 — the documents say the label is built")
	var master := preload("res://battle_source.gd").get_file_as_string("res://docs/master.html")
	ok(master.contains("Conjunction: Rupture (Burn + Chilled)") and master.contains("Every draft card that feeds a conjunction names it"),
		"§5: master.html does not show the label's words")
	var rules := preload("res://battle_source.gd").get_file_as_string("res://docs/design-rules.md")
	var c_at := rules.find("### Draft label names a card's conjunction [")
	var cblk := rules.substr(c_at, rules.find("\n### ", c_at + 10) - c_at) if c_at >= 0 else ""
	ok(cblk.contains("Every draft card that feeds a conjunction shows its recipe (`Classes.conjunction_lines`)"),
		"§5: docs/design-rules.md's conjunction block still marks the draft label unbuilt")


# ── §6 — THE PLAYER's FILES ──────────────────────────────────────────────────

func _s6_the_players_files() -> void:
	print("\n§6 — the player's files are as this gate found them")
	for p in _player:
		var was: Array = _player[p]
		var now_has := FileAccess.file_exists(p)
		ok(now_has == bool(was[0]), "§6: %s %s" % [p, "appeared" if now_has else "vanished"])
		# BATTERY TIERS (19 Dec) — ALWAYS ASKED, SO THE COUNT IS THE SAME IN EVERY LANE. Asked only when the file was
		# there, this check made the gate's count follow how many player files the lane's own user folder held.
		ok(not (now_has and bool(was[0])) or FileAccess.get_file_as_bytes(p) == was[1], "§6: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
