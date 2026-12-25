# BATCH LT — BURN AND BREAK JOIN THE SHARED MECHANICS (design/draft-and-builds.md §4, the designer's, 20 December; *Decided
# 21 Dec*: Burn shared with the Hunter's and the Cleric's feeders, the Mage its engine; Break built by everyone, so never gated,
# its high-pressure cards marked Breakers; Burn and Break first-class partners in the conjunctions).
#
# What this gate asserts, section by section (`docs/reports/LT.md` has the working):
#
#   §1  BURN's TABLE: its builders are exactly the cards whose own cast lays Burn on an enemy — `Classes.conj_feeds`' answer,
#       which `check_kv` §2's driven census holds exact — and each of them, cast here at Good and Perfect on a clean board (or one where another
#       enemy, or only the target, burns, for the cards that move fire), lays Burn on an enemy that lacked it; its feeders are exactly the cards
#       whose effect reads a Burn already on an enemy, each at the read site the table's note names, and every card arm that
#       reads a foe's Burn before it lays any is one; the Pyromancer core is Burn's engine.
#   §2  WHO HERE BUILDS BURN: nobody in a group with no Burn card and no Pyromancer core; the core equipped alone; a Hunter
#       carrying Choking Smoke.
#   §3  LONG FUSE, BURN's PAYOFF RUNE, AT EVERY DOOR: a mechanic row, no engine row; withheld from the roll, the seat and a
#       cache's answer while nobody here builds Burn and offered with a builder; its stamp holds every enemy's Burn clock in a
#       fight with a builder and none without, whoever wears it.
#   §4  BREAK IS NEVER GATED: a family of `Classes.MECHANICS`, named in `MECHANIC_ALWAYS`, which `Runes.mechanic_ok` reads.
#   §5  THE BREAKER MARK: the set is the rule recomputed here off the corpus (printed per class, with each class's line); a
#       Breaker's block carries the mark and no other card's does; the picks screen's tile shows it drawn as Break's keyword
#       and its hover carries it.
#   §6  THE KEYWORDS: Burn's and Break's forms drawn bold in their colours — the Burn chip's orange and the Broken chip's
#       violet — and *breaks* and ids not drawn.
#   §7  THE CONJUNCTIONS: Burn is a half of a live row, an affliction a cleanse lifts, laid through the status door where a
#       conjunction is made; Broken is written by the Break meter straight onto the body, never through that door, and no row
#       names it (HU's rule — `docs/reports/LT.md` §7 says why and what would change it).
#   §8  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a player sees the colours or the mark in time to
# draft by them, and whether the Breaker line is in the right place — the designer's play reads both.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")
const Keywords := preload("res://scripts/keywords.gd")

const SCRATCH_PROFILE := "user://lt_profile.json"
const SCRATCH_RELICS := "user://lt_relics.json"
# A group no card or core rune of builds Burn: no Pyromancer, and a Sharpshooter (no Choking Smoke in his opening).
const NO_BURN := ["warden", "cryomancer", "occultist", "sharpshooter"]
# THE FEEDERS' READ SITES: [script, function, a needle of the read]. An arm's own function is `_special_<id>`.
const FEEDER_SITES := {
	"Cinderfall": ["scripts/battle.gd", "_special_cinderfall", "foe.get_status(\"burn\")"],
	"Firedraw": ["scripts/battle.gd", "_special_firedraw", "\"burn\""],
	"Pyre Wake": ["scripts/battle.gd", "_special_pyre_wake", "\"burn\""],
	"Funeral Pyre": ["scripts/battle.gd", "_special_funeral_pyre", "\"burn\""],
	"Wildfire": ["scripts/battle.gd", "_special_wildfire", "foe.has_status(\"burn\")"],
	"Backdraft": ["scripts/battle.gd", "_special_backdraft", "foe.has_status(\"burn\")"],
	"Pyroblast": ["scripts/battle.gd", "_resolve", "ab.display_name == \"Pyroblast\" and strike_target.has_status(\"burn\")"],
	"Detonation": ["scripts/battle.gd", "_resolve", "det_t.get_status(\"burn\")"],
	"Flamewave": ["scripts/battle.gd", "_resolve", "var fw := strike_target.get_status(\"burn\")"],
	"Stoke": ["scripts/battle.gd", "_resolve", "var sk_st: Dictionary = target.get_status(\"burn\")"],
	"Slow Burn": ["scripts/unit.gd", "", "slow_burn"],
	"Emberkeep": ["scripts/battle.gd", "_apply_status", "emberkeep"],
}

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _consts_cache := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_lt — Burn and Break join the shared mechanics")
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
	await _s1_burn_table()
	_s2_who_builds()
	await _s3_long_fuse()
	_s4_break()
	await _s5_breakers()
	_s6_keywords()
	_s7_conjunctions()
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


func _rune(id: String) -> Dictionary:
	var r: Dictionary = Runes.build(id)
	r["equipped"] = true
	return r


func _hero(scene: Node, key: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if String((h as BattleUnit).hero_key) == key and not (h as BattleUnit).is_companion:
			return h
	return null


func _table(mech: String, kind: String) -> Array:
	var out: Array = []
	for nm in Classes.MECHANIC_CARDS:
		if ((Classes.MECHANIC_CARDS[nm] as Dictionary).get(kind, []) as Array).has(mech):
			out.append(String(nm))
	out.sort()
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


# ── §1 — BURN's TABLE ────────────────────────────────────────────────────────

func _s1_burn_table() -> void:
	print("\n§1 — Burn's builders lay it, its feeders read it, the Pyromancer core is its engine")
	var census: Array = []
	for ab in Classes.ability_corpus():
		if Classes.conj_feeds(ab).has("burn"):
			census.append((ab as Ability).display_name)
	census.sort()
	# BATCH LV — Tar Pit builds Burn through the Hunter's later attacks on the body it tars (its row's `via`), so no cast of its
	# own lays one: held out of this census by that field, and driven in `check_lv` §2.
	var builders := _table("burn", "builds").filter(func(n): return n != "Tar Pit")
	ok(String((Classes.MECHANIC_CARDS["Tar Pit"] as Dictionary).get("via", "")) != "", "§1: Tar Pit's Burn row names no `via`")
	print("    the cards whose own cast lays Burn (check_kv §2's census): %d %s" % [census.size(), census])
	ok(builders == census, "§1: the table's Burn builders are %s — the census's are %s" % [builders, census])
	ok(census.size() >= 10, "§1: the census found %d Burn builders — the corpus was not read" % census.size())
	# THE DRIVE: each builder cast by its class, on a clean board, then where another enemy already burns.
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "holy", "beastmaster"], {"deterministic": true})
	Engine.time_scale = 100.0
	var laid: Array = []
	var refused: Array = []
	for nm in builders:
		var ck := Classes.card_class(String(nm))
		var caster: BattleUnit = _hero(s, ck)
		if caster == null:
			refused.append("%s (no %s)" % [nm, ck])
			continue
		var ab2: Ability = s._find_ability(caster, String(nm))
		if ab2 == null:
			ab2 = Classes.pool_ability(String(nm))
			caster.abilities.append(ab2)
		var lit := false
		var usable := false
		for prime in ["", "others", "target"]:
			for grade in ["good", "perfect"]:
				if lit:
					break
				var r: Array = await _cast(s, caster, ab2, String(prime), String(grade))
				if bool(r[0]):
					continue
				usable = true
				lit = lit or bool(r[1])
		if not usable:
			refused.append(String(nm))
		elif lit:
			laid.append(String(nm))
	s.queue_free()
	await process_frame
	laid.sort()
	print("    CHECKED %d of %d builders cast: laid Burn %s; refused %s" % [laid.size(), builders.size(), laid, refused])
	ok(laid == builders and refused.is_empty(), "§1: of the table's Burn builders, these cast and laid it: %s (refused %s)" % [laid, refused])
	# THE FEEDERS: each at its read site, and the table's feeders are exactly the sites'.
	var cache := {}
	var missing: Array = []
	for nm2 in FEEDER_SITES:
		var site: Array = FEEDER_SITES[nm2]
		var body := ""
		if String(site[1]) == "":
			body = Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + String(site[0])))
		else:
			body = Gate.fn_body(String(site[0]), String(site[1]), cache)
		if not body.contains(String(site[2])):
			missing.append("%s (%s in %s)" % [nm2, site[2], site[1]])
	ok(missing.is_empty(), "§1: a feeder's read site is not where the table's note says: %s" % [missing])
	var sites: Array = FEEDER_SITES.keys()
	sites.sort()
	var feeders := _table("burn", "feeds")
	ok(feeders == sites, "§1: the table's Burn feeders are %s — the read sites name %s" % [feeders, sites])
	# EVERY ARM THAT READS A FOE's BURN BEFORE IT LAYS ONE IS A FEEDER (a Burn it read after laying it is its own landing:
	# Choking Smoke counts the bodies it lit).
	var arms: Dictionary = _consts()["SPECIAL_ARMS"]
	var by_special := {}
	for ab3 in Classes.ability_corpus():
		if (ab3 as Ability).special != "":
			if not by_special.has((ab3 as Ability).special):
				by_special[(ab3 as Ability).special] = []
			(by_special[(ab3 as Ability).special] as Array).append((ab3 as Ability).display_name)
	var reading: Array = []
	var rx := RegEx.new()
	rx.compile("(?:has_status|get_status|remove_status|update_status)\\(\"burn\"")
	for id in arms:
		var ab_body := Gate.fn_body("scripts/battle.gd", String(arms[id]), cache)
		var m := rx.search(ab_body)
		if m == null:
			continue
		var lay := ab_body.find("\"burn\", ")
		var lay_at := ab_body.find("_apply_status(")
		var first_lay := -1
		var k := lay_at
		while k >= 0:
			var close := ab_body.find("\n", k)
			if ab_body.substr(k, (close if close > 0 else ab_body.length()) - k + 80).contains("\"burn\""):
				first_lay = k
				break
			k = ab_body.find("_apply_status(", k + 1)
		if lay < 0 or first_lay < 0 or m.get_start() < first_lay:
			for nm3 in by_special.get(String(id), []):
				reading.append(String(nm3))
	var stray: Array = reading.filter(func(n): return not feeders.has(String(n)))
	reading.sort()
	print("    the arms that read a foe's Burn before laying one: %s" % [reading])
	ok(reading.size() >= 5 and stray.is_empty(), "§1: an arm reads a foe's Burn and the table does not say it feeds on it: %s" % [stray])
	# THE ENGINE: the Pyromancer core builds Burn; its opening card lays it; its refund asks the engine.
	ok(Classes.engine_builds("overburn") == ["burn"] and Runes.mechanic_builds("engine_pyromancer") == ["burn"]
		and Classes.core_enablers("pyromancer").has("Flamewave") and builders.has("Flamewave"),
		"§1: the Pyromancer core does not build Burn, or its Flamewave is not a builder")
	ok(Gate.fn_body("scripts/battle.gd", "_overburn_refund", cache).contains("has_engine(\"overburn\")"),
		"§1: Overburn's refund no longer asks its engine")


# One cast: every body wiped, the foes too big to fall, the caster paid in full; on the primed board every enemy but the target
# burns first, laid by the Mage. Returns [refused, whether an enemy that lacked Burn carries one after].
func _cast(s: Node, caster: BattleUnit, ab: Ability, prime: String, grade: String) -> Array:
	for u in (s.get("heroes") as Array) + (s.get("enemies") as Array):
		if not (u as BattleUnit).dead:
			(u as BattleUnit).statuses = []
			(u as BattleUnit).broken = false
			(u as BattleUnit).broken_pending = false
			(u as BattleUnit).pressure = 0
			(u as BattleUnit)._refresh_chips()
			(u as BattleUnit).cooldowns.clear()
	Engine.time_scale = 100.0
	for e in s.get("enemies"):
		(e as BattleUnit).max_hp = 999999
		(e as BattleUnit).hp = 999999
	caster.resource = 99999
	caster.second_resource = maxi(caster.second_resource, 5)
	var foes: Array = (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)
	if foes.is_empty():
		return [true, false]
	var tgt: BattleUnit = caster if ab.target != Ability.Target.ENEMY else foes[0]
	if prime != "":
		for e0 in foes:
			if (e0 != foes[0]) == (prime == "others"):
				s._apply_status(e0, "burn", 5, 0, 6, _hero(s, "mage"))
	if not bool(s._ability_usable(caster, ab)):
		return [true, false]
	var before := {}
	for e1 in foes:
		before[e1] = (e1 as BattleUnit).has_status("burn")
	var own_before: Array = caster.statuses.map(func(x): return String(x.id))
	seed(7)
	await s._resolve(caster, ab, tgt, grade)
	# A RIDER (Immolate) lays Burn on whoever strikes its caster: every foe strikes him back.
	var own_new := caster.statuses.filter(func(x): return not own_before.has(String(x.id)))
	if not own_new.is_empty():
		for f in foes:
			if not (f as BattleUnit).dead and not caster.dead:
				(f as BattleUnit).resource = 99999
				await s._resolve(f, (f as BattleUnit).abilities[0], caster, "good")
				caster.hp = caster.max_hp
	for e2 in foes:
		if not bool(before[e2]) and (e2 as BattleUnit).has_status("burn"):
			return [false, true]
	return [false, false]


# ── §2 — WHO HERE BUILDS BURN ────────────────────────────────────────────────

func _s2_who_builds() -> void:
	print("\n§2 — who here builds Burn: not a group without a Burn card or the core; the core alone; Choking Smoke carried")
	_seat(NO_BURN)
	ok(not _run.party_builds().has("burn"), "§2: the group %s builds %s — none of it should build Burn" % [NO_BURN, _run.party_builds()])
	_seat(NO_BURN)
	_run.party[1]["engines"] = (_run.party[1]["engines"] as Array) + [_rune("engine_pyromancer")]
	ok(_run.party_builds().has("burn"), "§2: a Mage with the Pyromancer core equipped builds %s" % [_run.party_builds()])
	_seat(NO_BURN)
	var hn: Dictionary = _run.party[3]
	hn["bm_abilities"] = ["Choking Smoke"]
	hn["bm_equipped"] = ["Choking Smoke"]
	var seated: bool = _run.seated_ability_names(hn).has("Choking Smoke")
	ok(seated and _run.party_builds().has("burn"), "§2: a Hunter carrying Choking Smoke (seated %s) builds %s" % [seated, _run.party_builds()])
	print("    CHECKED 3 groups")


# ── §3 — LONG FUSE AT EVERY DOOR ─────────────────────────────────────────────

func _s3_long_fuse() -> void:
	print("\n§3 — Long Fuse is offered, seated and paid while someone here builds Burn")
	ok(Runes.mechanic_read("long_fuse") == "burn" and Runes.engine_read("long_fuse") == "" and not Runes.ENGINE_READ.has("long_fuse"),
		"§3: Long Fuse is not Burn's mechanic row, or still Overburn's engine row")
	_seat(NO_BURN)
	var mg: Dictionary = _run.party[1]
	var held: Array = _run.held_engines(mg)
	var owned: Array = Runes.owned_names(mg, _run.party_rune_names())
	ok(not held.has("overburn") and not Runes.eligible_ids(mg, owned, []).has("long_fuse")
		and Runes.eligible_ids(mg, owned, ["burn"]).has("long_fuse"),
		"§3: the roll does not withhold Long Fuse from a Cryomancer with no Burn builder and offer it with one")
	ok(Runes.sits_out("long_fuse", held, [], []) and not Runes.sits_out("long_fuse", held, [], ["burn"]),
		"§3: the seat does not sit Long Fuse out with no Burn builder and seat it with one")
	var trip: Array = [Runes.build("long_fuse")]
	ok((_run._engine_seated(mg, trip) as Array).is_empty(), "§3: a queued cache answers Long Fuse with no Burn builder here")
	var note := String(_run.rune_sits_out_note("long_fuse", held, ["long_fuse"]))
	ok(note.contains("builds Burn"), "§3: the sits-out sentence does not name Burn: %s" % note.replace("\n", " | "))
	_run.party[3]["bm_abilities"] = ["Choking Smoke"]
	_run.party[3]["bm_equipped"] = ["Choking Smoke"]
	ok(not (_run._engine_seated(mg, trip) as Array).is_empty(), "§3: with a Hunter's Choking Smoke carried, a cache does not answer Long Fuse")
	ok(Gate.fn_body("scripts/battle.gd", "_stamp_fk_enemy_runes", {}).contains("_mech_builds.has(\"burn\")"),
		"§3: Long Fuse's stamp does not ask whether someone here builds Burn")
	# THE FIGHT: a Cryomancer wears it; the Hunter carries Choking Smoke, or nothing.
	for arm in ["builder", "bare"]:
		var over := {1: {"runes": [_rune("long_fuse")]}}
		if arm == "builder":
			over[3] = {"bm_abilities": ["Choking Smoke"], "bm_equipped": ["Choking Smoke"]}
		var s: Node = await Gate.spawn(self, NO_BURN, {"deterministic": true, "party": over})
		var pays: bool = String(arm) == "builder"
		var builds: Array = s.get("_mech_builds")
		var held_n := 0
		var foes: Array = (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)
		for e in foes:
			if (e as BattleUnit).burn_clock_held:
				held_n += 1
		var m2: BattleUnit = _hero(s, "mage")
		print("    %s: builders %s, Long Fuse worn %s, %d of %d enemies' Burn clocks held" % [arm, builds, m2 != null and m2.rune_long_fuse > 0, held_n, foes.size()])
		ok(m2 != null and m2.rune_long_fuse > 0 and builds.has("burn") == pays and foes.size() > 0
			and held_n == (foes.size() if pays else 0),
			"§3: the %s fight holds %d of %d Burn clocks, builders %s" % [arm, held_n, foes.size(), builds])
		s.queue_free()
		await process_frame


# ── §4 — BREAK IS NEVER GATED ────────────────────────────────────────────────

func _s4_break() -> void:
	print("\n§4 — Break is a family, and never gated")
	ok(Classes.MECHANICS.get("break", "") == "Break" and Classes.MECHANICS.get("burn", "") == "Burn"
		and Classes.MECHANIC_ALWAYS == ["break"], "§4: `Classes.MECHANICS` / `MECHANIC_ALWAYS` read %s / %s" % [Classes.MECHANICS, Classes.MECHANIC_ALWAYS])
	ok(Gate.fn_body("scripts/runes.gd", "mechanic_ok", {}).contains("Classes.MECHANIC_ALWAYS.has(m)"),
		"§4: `Runes.mechanic_ok` does not let a Break row through whatever the party builds")
	var rows := {}
	for id in Runes.MECHANIC_READ:
		rows[String(id)] = Runes.mechanic_read(String(id))
	print("    the mechanic rows: %s" % [rows])
	ok(not rows.values().has("break"), "§4: a rune feeds on Break through `MECHANIC_READ` — a row the brief said none would be")
	ok(not Classes.builds_of(Classes.MECHANIC_CARDS.keys(), Classes.MECHANIC_ENGINES.keys()).has("break"),
		"§4: a card or engine in the tables builds Break — it is everyone's, so none is named")


# ── §5 — THE BREAKER MARK ────────────────────────────────────────────────────

func _s5_breakers() -> void:
	print("\n§5 — the Breaker mark: the top quarter of each class by the Break one cast lays")
	var by_class := {}
	for ab in Classes.ability_corpus():
		var ck := Classes.card_class((ab as Ability).display_name)
		var b: int = (ab as Ability).pressure * maxi(1, maxi((ab as Ability).multi_hits, (ab as Ability).random_hits))
		if ck == "" or b <= 0:
			continue
		if not by_class.has(ck):
			by_class[ck] = []
		(by_class[ck] as Array).append([(ab as Ability).display_name, b])
	var want: Array = []
	for ck2 in ["warrior", "mage", "cleric", "hunter"]:
		var rows: Array = by_class.get(ck2, [])
		var marked: Array = []
		var line := 999999
		for r in rows:
			var below := rows.filter(func(o): return int(o[1]) < int(r[1])).size()
			if float(below) >= 0.75 * rows.size():
				marked.append("%s %d" % [r[0], r[1]])
				want.append(String(r[0]))
				line = mini(line, int(r[1]))
		print("    %s: %d cards lay Break; %d Breakers at %d or more: %s" % [ck2, rows.size(), marked.size(), line, marked])
		ok(rows.size() >= 5 and marked.size() >= 1, "§5: the %s's cards were not read (%d lay Break, %d marked)" % [ck2, rows.size(), marked.size()])
	want.sort()
	var have: Array = Classes.breakers()
	have.sort()
	ok(have == want, "§5: `Classes.breakers` reads %s — the rule recomputed reads %s" % [have, want])
	ok(Classes.BREAKER_SHARE == 0.75 and Classes.BREAKER_MARK == "Breaker", "§5: the rule's share or the mark's word moved")
	var bad: Array = []
	for ab2 in Classes.ability_corpus():
		var lines: Array = Array(Classes.computed_block(ab2, 0, "Mana").split("\n"))
		if lines.has(Classes.BREAKER_MARK) != want.has((ab2 as Ability).display_name):
			bad.append((ab2 as Ability).display_name)
	ok(bad.is_empty(), "§5: these cards' blocks carry the mark and are no Breaker, or are and do not: %s" % [bad])
	# THE PICKS SCREEN: a Breaker's tile shows the mark drawn as Break's keyword, its hover carries it; another's shows none.
	_seat(["warden", "pyromancer", "holy", "sharpshooter"])
	_run.award_draft_pick(_run.party[0])
	var eng: Array = _run.held_engines(_run.party[0])
	var offer: Array = []
	var marked_n := 0
	for nm in Classes.draft_pool("warrior"):
		var n := String(nm)
		if Classes.offerable([n], eng).is_empty():
			continue
		var isb := Classes.is_breaker(n)
		if isb and marked_n == 0 or not isb and offer.size() - marked_n < 2:
			offer.append(n)
			marked_n += 1 if isb else 0
		if offer.size() == 3:
			break
	ok(offer.size() == 3 and marked_n == 1, "§5: the Warden's draft could not offer a Breaker and two others: %s" % [offer])
	_run.party[0]["draft_candidates"] = [offer]
	var screen: Node = load("res://scenes/map.tscn").instantiate()
	root.add_child(screen)
	var ov: Node = null
	for _i in 30:
		await Gate.frames(self, 1)
		ov = Gate.hero_draft(screen)
		if ov != null:
			break
	ok(ov != null, "§5: the arrival opened no picks screen with a draft owed")
	if ov != null:
		var violet: String = (Keywords.FAMILIES["break"]["color"] as Color).to_html(false)
		var tiles: Array = Gate.hero_buttons(ov, "_stage_draft", 0)
		var shown := 0
		for t in tiles:
			var nm2 := String(Gate.bound_args(t, "_stage_draft")[1])
			var marks: Array = (t as Node).find_children("*", "RichTextLabel", true, false).filter(
				func(r): return (r as Node).has_meta("breaker_mark"))
			var isb2 := Classes.is_breaker(nm2)
			var drawn: bool = marks.size() == 1 and (marks[0] as RichTextLabel).get_parsed_text() == Classes.BREAKER_MARK \
				and String((marks[0] as RichTextLabel).text).contains(violet)
			ok(drawn == isb2 and (isb2 or marks.is_empty()), "§5: %s's tile shows %d marks (a Breaker: %s)" % [nm2, marks.size(), isb2])
			(t as Button).emit_signal("mouse_entered")
			await Gate.frames(self, 1)
			var body: Variant = screen.get("_picks_detail_body")
			var bl: RichTextLabel = body as RichTextLabel if body is RichTextLabel and is_instance_valid(body) else null
			var says: bool = bl != null and Array(bl.get_parsed_text().split("\n")).has(Classes.BREAKER_MARK)
			ok(says == isb2, "§5: %s's hover says the mark: %s (a Breaker: %s)" % [nm2, says, isb2])
			shown += 1 if drawn and isb2 else 0
		print("    CHECKED %d tiles, %d showing the mark" % [tiles.size(), shown])
		ok(tiles.size() == 3 and shown == 1, "§5: the draft row drew %d tiles, %d marked — want three, one marked" % [tiles.size(), shown])
	screen.queue_free()
	await process_frame


# ── §6 — THE KEYWORDS ────────────────────────────────────────────────────────

func _s6_keywords() -> void:
	print("\n§6 — Burn and Break drawn in their colours")
	var info: Dictionary = _consts().get("STATUS_INFO", {})
	var orange: Color = Keywords.FAMILIES["burn"]["color"]
	var violet: Color = Keywords.FAMILIES["break"]["color"]
	ok(orange.is_equal_approx(info["burn"][2]), "§6: Burn's colour %s is not the Burn chip's %s" % [orange, info["burn"][2]])
	var unit_src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd"))
	ok(unit_src.contains("add_status(\"broken\", \"BROKEN\", \"B\", Color(0.8, 0.4, 1.0)") and violet.is_equal_approx(Color(0.8, 0.4, 1.0)),
		"§6: Break's colour %s is not the Broken chip's" % violet)
	var forms := {"burn": ["Burn", "burn", "burns", "Burning", "burned", "BURN"],
		"break": ["Break", "break", "Broken", "BROKEN", "Breaking", "Breaker", "Breakers"]}
	var miss: Array = []
	for fam in forms:
		var tag := "[b][color=#%s]" % (Keywords.FAMILIES[fam]["color"] as Color).to_html(false)
		for w in forms[fam]:
			if Keywords.bbcode("x %s, y" % w) != "x %s%s[/color][/b], y" % [tag, w] or Keywords.family_of(String(w)) != fam:
				miss.append(w)
	ok(miss.is_empty(), "§6: the door does not draw %s in its family's colour" % [miss])
	var not_words := ["breaks", "Breaks", "burn_clock_held", "Burnished", "heartburn", "breakthrough", "broke", "outbreak", "burnt"]
	var caught: Array = []
	for w2 in not_words:
		if Keywords.bbcode(w2) != w2 or Keywords.family_of(w2) != "":
			caught.append(w2)
	ok(caught.is_empty(), "§6: the door draws what is not a keyword: %s" % [caught])
	var bleed: Color = Keywords.FAMILIES["bleed"]["color"]
	ok(not orange.is_equal_approx(bleed) and not violet.is_equal_approx(bleed) and not orange.is_equal_approx(violet),
		"§6: two families share a colour")
	print("    CHECKED %d forms drawn, %d words not" % [forms["burn"].size() + forms["break"].size(), not_words.size()])


# ── §7 — THE CONJUNCTIONS ────────────────────────────────────────────────────

func _s7_conjunctions() -> void:
	print("\n§7 — Burn is a conjunction half; Broken cannot be one as the door stands")
	var table: Dictionary = _consts().get("CONJUNCTIONS", {})
	var burn_rows: Array = []
	var broken_rows: Array = []
	for cid in table:
		if (table[cid] as Array).has("burn"):
			burn_rows.append(String(cid))
		if (table[cid] as Array).has("broken"):
			broken_rows.append(String(cid))
	print("    rows with a Burn half: %s" % [burn_rows])
	ok(burn_rows.size() >= 1 and BattleUnit.DEBUFF_IDS.has("burn") and not (_consts().get("DISPEL_NEVER", []) as Array).has("burn"),
		"§7: Burn is in no conjunction row, or is not an affliction a cleanse lifts")
	ok(Gate.fn_body("scripts/battle.gd", "_apply_status", {}).contains("_conjoin("), "§7: the status door no longer makes conjunctions")
	ok(broken_rows.is_empty(), "§7: a conjunction row names Broken: %s — HU's rule says a meter state is not a half" % [broken_rows])
	var battle_src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	var unit_src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd"))
	var through_door := RegEx.new()
	through_door.compile("_apply_status\\([^\\n]*\"broken\"")
	ok(through_door.search(battle_src) == null and unit_src.contains("add_status(\"broken\""),
		"§7: Broken is laid through the status door now — §7 of the report owes a re-read")


# ── §8 — THE PLAYER's FILES ──────────────────────────────────────────────────

func _s8_the_players_files() -> void:
	print("\n§8 — the player's files are as this gate found them")
	for p in _player:
		var was: Array = _player[p]
		var now_has := FileAccess.file_exists(p)
		ok(now_has == bool(was[0]), "§8: %s %s" % [p, "appeared" if now_has else "vanished"])
		ok(not (now_has and bool(was[0])) or FileAccess.get_file_as_bytes(p) == was[1], "§8: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
