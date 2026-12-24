# BATCH LU (feat/shared-mechanics) — THE EIGHT SHARED MECHANICS, CLASS ACCESS, AND BREAK's ESCALATION
# (design/draft-and-builds.md §4, the designer's, *decided 21 Dec*; LT's rulings 1–6 kept, item 7 declined).
#
# What this gate asserts, section by section (`docs/reports/LU.md` has the working):
#
#   §1  THE BUILDERS, MEASURED: every card of the corpus cast at Good and Perfect (the Warrior in both guards) on a clean board
#       whose Cleric wears the Devout's and the Holy's cores — Poison's builders are `conj_feeds`' (check_kv §2's census) and
#       Venom Coating, whose coated attack lays it; Ward's and Renewal's are exactly the cards that lay one of their statuses on
#       a hero (`Classes.MECHANIC_STATUSES`), each status proved by its effect (an absorb eats a struck blow, a renewal heals
#       at a turn's start); Retaliation's exactly the cards after whose cast a strike on the caster hurts the striker at once
#       (a plain blow, and for the Warrior a Blocked and a Parried one); Multi-hit's the cards striking twice or more by their
#       own figures and the four arms that strike again, each figure card landing two hits or more on one enemy; Crit's the
#       names the strike loop's crit block reads at an ordinary press (`CRIT_CARD_SITES`). Cards the board refuses are listed.
#   §2  THE FEEDERS at their read sites, the payoff runes' rows, the engines.
#   §3  ACCESS: the design's table (each class two leans, two dips; each mechanic one of each); `Classes.offerable`, every rune
#       roll, the party pick's draw and its answer withhold exactly what lies outside a class's access; Break is never out.
#   §4  A NEW PAYOFF RUNE IS GATED ON A BUILDER: Long Poison withheld while nobody here builds Poison, offered with one.
#   §5  BREAK ESCALATION: an enemy's meter grows by half its starting size each time it Breaks (100, 150, 200), on its bar; a
#       hero's does not; a new fight starts the enemy fresh.
#   §6  THE TRIM: no strike assembles a Broken target's crit chance — the three rolls' source, and a live arm (a Broken
#       target at zero crit chance takes no crit in 60 strikes).
#   §7  THE KEYWORDS: each of the six new families drawn in its colour; how many of each mechanic's builders say its word.
#   §8  THE BREAKER MARK ON THE PARTY PICKS SCREEN: a Breaker card offered in a party pick shows the mark; another does not.
#   §9  THE RECORD: docs/design-rules.md carries the eight's rule and Break's place outside the conjunctions.
#   §10 The player's files are as this gate found them.
#   §11 THE THREE NEW PAYOFF RUNES DRIVEN (Long Poison, Detonating Ward, Burning Ground — `check_gv`'s MECHANIC group names
#       this section as their driver): the roll and the seat withhold each with no builder and offer it with one; worn by its
#       class in a fight, its field is stamped; and every one of the 81 lineage seatings builds its mechanic from the kits
#       alone, so no real run reaches the bare arm (the day one does, this reds and the bare fight is owed).
#
# What it cannot assert: whether the design's table is the right split, and whether a player reads a colour in time — the
# designer's. And what a card does on a board this census does not build (a fallen hero, a full Faith bar): those cards are
# printed as refused and their rows are read, not measured.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")
const Keywords := preload("res://scripts/keywords.gd")

const SCRATCH_PROFILE := "user://lu_profile.json"
const SCRATCH_RELICS := "user://lu_relics.json"
# The design's table (*By class*), written here as the designer wrote it, so a change to `Classes.CLASS_ACCESS` reds.
const DESIGN := {
	"warrior": [["bleed", "retaliation"], ["multihit", "renewal"]],
	"mage": [["burn", "multihit"], ["crit", "ward"]],
	"cleric": [["ward", "renewal"], ["poison", "retaliation"]],
	"hunter": [["poison", "crit"], ["bleed", "burn"]],
}
# Multi-hit's arms that strike again (read; `docs/reports/LU.md` §1 says where): no figure says it.
const MULTI_ARMS := ["Precision Strike", "Berserk", "Kill Command", "Arcane Arrows"]
# The crit block's names that are a Perfect press's (`is_perfect and ab.display_name == …`) or a talent's, not the card's.
const CRIT_NOT_CARD := ["Execute", "Triple Shot", "Sweeping Strikes", "Overpower", "Detonation"]
# Cards this board refuses at every press, whose boon rows are read: Resurrection needs a fallen hero and a Mercy to Empower
# its Renewal; Spirit Bond needs a companion standing;
# Funeral Pyre needs a Burn standing to consume (its barrier is sized off it).
const BOON_READ := ["Resurrection", "Spirit Bond", "Funeral Pyre"]
# THE FEEDERS' READ SITES: [script, function ("" = anywhere), a needle].
const FEEDER_SITES := {
	"Crossfire": ["scripts/battle.gd", "", "attacker.has_status(\"crossfire\")"],
	"Arcane Echo": ["scripts/battle.gd", "", "has_status(\"arcane_echo\")"],
	"Aegis Reversal": ["scripts/battle.gd", "_special_aegis_reversal", "get_status(\"barrier\")"],
	"Bloom": ["scripts/battle.gd", "_special_bloom", "get_status(\"renewal\")"],  # LV
}
# THE DESIGNER, 23 DEC — no access means no payoffs: the out-of-access cards and cores that only BUILD stay in their class's
# pool and count toward no mechanic there (`draft-and-builds.md` §4). Pommel Strike is the Warrior's kit, so no offer.
const RULED_BACK := {
	"hunter": ["Aimed Volley", "Drumfire", "Triple Shot", "Kill Command", "Arcane Arrows", "Salve", "Spirit Bond", "Tripwire"],
	"warrior": ["Interpose"],
}
# (The Cleric's Anointing, ruled back too, reads no mechanic at all since the ruling: §2 holds it.)
const RUNE_SITES := {
	"long_poison": ["scripts/battle.gd", "", "rune_long_poison > 0"],
	"detonating_ward": ["scripts/battle.gd", "", "rune_detonating_ward"],
	"burning_ground": ["scripts/battle.gd", "", "rune_burning_ground"],
	# BATCH LV
	"hunt_by_firelight": ["scripts/battle.gd", "", "rune_hunt_by_firelight"],
	"overflowing_grace": ["scripts/battle.gd", "_overflowing_grace", "rune_overflowing_grace"],
	"sanctified_ward": ["scripts/battle.gd", "_sanctified_ward", "rune_sanctified_ward"],
}

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _consts_cache := {}
var _fn_cache := {}
var _hits := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_lu — the eight shared mechanics, class access, Break's escalation")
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
	await _s1_builders()
	_s2_feeders()
	_s3_access()
	_s4_payoff_gate()
	await _s5_escalation()
	await _s6_trim()
	_s7_keywords()
	await _s8_party_mark()
	_s9_record()
	await _s11_payoffs()
	_s12_labels()
	Engine.time_scale = 1.0
	_s10_the_players_files()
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


func _hero(s: Node, key: String) -> BattleUnit:
	for h in s.get("heroes"):
		if String((h as BattleUnit).hero_key) == key and not (h as BattleUnit).is_companion:
			return h
	return null


func _table(m: String, half: String) -> Array:
	var out: Array = []
	for nm in Classes.MECHANIC_CARDS:
		if ((Classes.MECHANIC_CARDS[nm] as Dictionary).get(half, []) as Array).has(m):
			out.append(String(nm))
	out.sort()
	return out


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


func _count_hit(u: BattleUnit, amount: int) -> int:
	_hits[u] = int(_hits.get(u, 0)) + 1
	return amount


func _wipe(s: Node) -> void:
	for u in (s.get("heroes") as Array) + (s.get("enemies") as Array):
		var b: BattleUnit = u
		if b.dead:
			continue
		b.statuses = []
		b.broken = false
		b.broken_pending = false
		b.pressure = 0
		b._refresh_chips()
		b.cooldowns.clear()
		b.hp = b.max_hp
	(s.get("_holds") as Array).clear()
	for h in s.get("heroes"):
		(h as BattleUnit).deadfall_armed = 0
		(h as BattleUnit).tar_pit_armed = false
		(h as BattleUnit).deadfall_dormant = 0


# Every foe strikes `tgt` once (the barb's engine held out, as check_kv holds it); returns the most health any striker lost
# and the most Break any took.
func _strike_back(s: Node, foes: Array, tgt: BattleUnit) -> Array:
	var seat := tgt.engines.find("trapper")
	if seat >= 0:
		tgt.engines.remove_at(seat)
	var hp0 := {}
	var pr0 := {}
	for f in foes:
		hp0[f] = (f as BattleUnit).hp
		pr0[f] = (f as BattleUnit).pressure
	for f2 in foes:
		if (f2 as BattleUnit).dead or tgt.dead:
			continue
		(f2 as BattleUnit).resource = 99999
		await s._resolve(f2, (f2 as BattleUnit).abilities[0], tgt, "good")
		tgt.hp = tgt.max_hp
	if seat >= 0:
		tgt.engines.insert(seat, "trapper")
	var dmg := 0
	var brk := 0
	for f3 in foes:
		dmg = maxi(dmg, int(hp0[f3]) - (f3 as BattleUnit).hp)
		brk = maxi(brk, (f3 as BattleUnit).pressure - int(pr0[f3]))
	return [dmg, brk]


# ── §1 — THE BUILDERS, MEASURED ──────────────────────────────────────────────

func _s1_builders() -> void:
	print("\n§1 — every builder measured by casting the corpus")
	# POISON: conj_feeds' Poison is check_kv §2's census; the table holds it and Venom Coating.
	var pois: Array = []
	for ab in Classes.ability_corpus():
		if Classes.conj_feeds(ab).has("poison"):
			pois.append((ab as Ability).display_name)
	pois.append("Venom Coating")
	pois.sort()
	ok(_table("poison", "builds") == pois, "§1: Poison's builders %s — check_kv's census and Venom Coating read %s" % [_table("poison", "builds"), pois])
	print("    Poison: %s" % [pois])
	# THE CENSUS BOARD: the Mage wears his fire and ice cores, the Cleric the Devout's and the Holy's, the Hunter the Survivalist's.
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "mystic"], {"deterministic": true,
		"party": {1: {"engines": [_engine("engine_pyromancer"), _engine("engine_cryomancer")]},
			2: {"engines": [_engine("engine_inquisitor"), _engine("engine_holy")]},
			3: {"engines": [_engine("engine_mystic"), _engine("engine_sharpshooter")]}}})
	Engine.time_scale = 100.0
	var by := {"warrior": _hero(s, "warrior"), "mage": _hero(s, "mage"), "cleric": _hero(s, "cleric"), "hunter": _hero(s, "hunter")}
	for ck in by:
		ok(by[ck] != null, "§1: the census board seats no %s" % ck)
		if by[ck] == null:
			s.queue_free()
			return
	for e in s.get("enemies"):
		(e as BattleUnit).max_hp = 999999
		(e as BattleUnit).hp = 999999
		var old: Callable = (e as BattleUnit).deal_gate_cb
		(e as BattleUnit).deal_gate_cb = func(u, a): return old.call(u, _count_hit(u, a)) if old.is_valid() else _count_hit(u, a)
	# THE BASELINE: every foe strikes each hero with no card cast, in all three arms — nothing may hurt the striker.
	var warrior: BattleUnit = by["warrior"]
	var base := []
	for h0 in [warrior, by["cleric"]]:
		for arm in ["plain", "block", "parry"]:
			_wipe(s)
			_arm(h0, arm)
			base.append(await _strike_back(s, (s.get("enemies") as Array).filter(func(x): return not (x as BattleUnit).dead), h0))
			_arm(h0, "off")
	print("    the baseline strike-backs (health, Break lost by the striker): %s" % [base])
	ok(base.all(func(b): return int(b[0]) == 0 and int(b[1]) == 0), "§1: a strike on a hero hurts its striker with no card cast: %s" % [base])
	var boons := {"ward": [], "renewal": [], "retaliation": []}
	var lays := {}
	var refused: Array = []
	var multi_seen := {}
	var casts := 0
	for cab in Classes.ability_corpus():
		var nm: String = cab.display_name
		var ck2 := Classes.card_class(nm)
		var caster: BattleUnit = by.get(ck2 if ck2 != "" else "warrior")
		var ab: Ability = s._find_ability(caster, nm)
		if ab == null:
			ab = Classes.pool_ability(nm)
			if ab == null:
				ab = cab
			caster.abilities.append(ab)
		var used := false
		var hits := 0
		var hurt := false
		for gd in (["defensive", "aggressive"] if ck2 == "warrior" else [""]):
			for grade in ["good", "perfect"]:
				_wipe(s)
				if gd != "":
					caster.stance = gd
				caster.resource = 99999
				caster.second_resource = maxi(caster.second_resource, 5)
				var foes: Array = (s.get("enemies") as Array).filter(func(x): return not (x as BattleUnit).dead)
				if foes.is_empty() or not bool(s._ability_usable(caster, ab)):
					continue
				var tgt: BattleUnit = caster if ab.target != Ability.Target.ENEMY else foes[0]
				used = true
				casts += 1
				var had := {}
				for u0 in (s.get("heroes") as Array) + foes:
					had[u0] = (u0 as BattleUnit).statuses.map(func(x): return String(x.id))
				_hits.clear()
				seed(7)
				await s._resolve(caster, ab, tgt, grade)
				if grade == "good":
					for v in _hits.values():
						hits = maxi(hits, int(v))
				var any_new := false
				for h3 in s.get("heroes"):
					var hb: BattleUnit = h3
					if hb.dead:
						continue
					for st2 in hb.statuses:
						var sid := String(st2.id)
						if not (had.get(hb, []) as Array).has(sid):
							any_new = true
							for m in Classes.MECHANIC_STATUSES:
								if (Classes.MECHANIC_STATUSES[m] as Array).has(sid) and not (boons[m] as Array).has(nm):
									(boons[m] as Array).append(nm)
									lays[nm] = sid
				for e3 in foes:
					for st3 in (e3 as BattleUnit).statuses:
						if not (had.get(e3, []) as Array).has(String(st3.id)):
							any_new = true
				if any_new and not caster.dead:
					for arm2 in (["plain", "block", "parry"] if ck2 == "warrior" else ["plain"]):
						_arm(caster, arm2)
						var r: Array = await _strike_back(s, foes, caster)
						_arm(caster, "off")
						if int(r[0]) > 0 or int(r[1]) > 0:
							hurt = true
		if not used:
			refused.append(nm)
		if hurt and not (boons["retaliation"] as Array).has(nm):
			(boons["retaliation"] as Array).append(nm)
		multi_seen[nm] = hits
	s.queue_free()
	await process_frame
	print("    CHECKED %d cards, %d casts; refused at every press: %d %s" % [Classes.ability_corpus().size(), casts, refused.size(), refused])
	ok(casts >= 300, "§1: the census cast %d times" % casts)
	# A refused card's boon row is read, and the list of such reads is held.
	for m2 in ["ward", "renewal"]:
		var want: Array = (boons[m2] as Array).duplicate()
		for nm2 in _table(m2, "builds"):
			if BOON_READ.has(nm2) and refused.has(nm2) and not want.has(nm2):
				want.append(nm2)
		want.sort()
		print("    %s: the census %s" % [Classes.MECHANICS[m2], want])
		ok(_table(m2, "builds") == want, "§1: %s's builders %s — the census reads %s" % [Classes.MECHANICS[m2], _table(m2, "builds"), want])
	var ret: Array = (boons["retaliation"] as Array).duplicate()
	# BATCH LV — RULED, NOT MEASURED: the designer's design names Brand of Judgment the Cleric's Retaliation dip, and what an
	# enemy's attack brings back on it is Ruin, which the measure (health or Break at once) does not read. `check_lv` §4 drives it.
	if not ret.has("Brand of Judgment"):
		ret.append("Brand of Judgment")
	ret.sort()
	print("    Retaliation: the census %s" % [ret])
	ok(_table("retaliation", "builds") == ret, "§1: Retaliation's builders %s — the census reads %s" % [_table("retaliation", "builds"), ret])
	# THE STATUSES PROVED BY THEIR EFFECT: an absorb eats a blow, a renewal heals at a turn's start.
	await _s1b_status_effects(lays)
	# MULTI-HIT: the figures, and the arms.
	var mh: Array = MULTI_ARMS.duplicate()
	var short: Array = []
	for ab4 in Classes.ability_corpus():
		var a4: Ability = ab4
		if maxi(a4.multi_hits, a4.random_hits) >= 2:
			mh.append(a4.display_name)
			if int(multi_seen.get(a4.display_name, 0)) < 2 and not refused.has(a4.display_name):
				short.append("%s (%d)" % [a4.display_name, int(multi_seen.get(a4.display_name, 0))])
	mh.sort()
	ok(_table("multihit", "builds") == mh, "§1: Multi-hit's builders %s — the figures and the arms read %s" % [_table("multihit", "builds"), mh])
	print("    Multi-hit: %s" % [mh])
	# A figure card's Good press on the census board lands 2+ hits on one body, unless its strikes scatter (random over three).
	var scattered: Array = short.filter(func(x): return not String(x).begins_with("Arcane Explosion") and not String(x).begins_with("War Stomp"))
	ok(scattered.is_empty(), "§1: a card striking twice by its figures landed fewer than two hits on any body: %s" % [scattered])
	var prec := int(multi_seen.get("Precision Strike", 0))
	ok(prec >= 2, "§1: Precision Strike's aggressive arm struck %d times" % prec)
	# CRIT: the crit block's own names.
	var block := _crit_block()
	var names: Array = []
	var rx := RegEx.new()
	rx.compile("ab\\.display_name == \"([^\"]+)\"")
	for mt in rx.search_all(block):
		if not names.has(mt.get_string(1)):
			names.append(mt.get_string(1))
	var card_names: Array = names.filter(func(n): return not CRIT_NOT_CARD.has(n))
	var crit_want: Array = Classes.CRIT_CARD_SITES.keys()
	crit_want.sort()
	var crit_have := _table("crit", "builds")
	ok(crit_have == crit_want, "§1: Crit's builders %s — the crit sites name %s" % [crit_have, crit_want])
	for cn in card_names:
		ok(Classes.CRIT_CARD_SITES.has(cn), "§1: the crit block names %s, which is no Crit builder and no Perfect's or talent's" % cn)
	for cn2 in Classes.CRIT_CARD_SITES:
		var needle := String(Classes.CRIT_CARD_SITES[cn2])
		ok(block.contains(needle) or _src("scripts/battle.gd").contains(needle), "§1: %s's crit site is gone (%s)" % [cn2, needle])
	ok(lays.get("Hold Breath", "") == "" and (Classes.CRIT_CARD_SITES["Hold Breath"] as String).contains("held_breath"),
		"§1: Hold Breath's crit reads its status")
	print("    Crit: %s (the block's names %s)" % [crit_want, names])


func _arm(h: BattleUnit, arm: String) -> void:
	match arm:
		"block":
			h.block_chance = 10.0
		"parry":
			h.parry_chance = 1.0
		"off":
			h.block_chance = -10.0
			h.parry_chance = 0.0


func _crit_block() -> String:
	var body := Gate.fn_body("scripts/battle.gd", "_resolve_strike_loop", _fn_cache)
	var a := body.find("var crit_chance :=")
	var b := body.find("any_crit = any_crit or is_crit")
	return body.substr(a, b - a) if a >= 0 and b > a else ""


func _src(path: String) -> String:
	return Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + path))


# Each boon status as a card lays it, on a fresh board: a Ward status eats a struck blow; a Renewal status heals at a turn's
# start (`_run_battle`'s turn-start pass, read at its site).
func _s1b_status_effects(lays: Dictionary) -> void:
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "mystic"], {"deterministic": true,
		"party": {2: {"engines": [_engine("engine_inquisitor"), _engine("engine_holy")]}}})
	Engine.time_scale = 100.0
	var proved := 0
	for nm in lays:
		var sid := String(lays[nm])
		_wipe(s)
		var ck := Classes.card_class(String(nm))
		var caster := _hero(s, ck if ck != "" else "warrior")
		var ab: Ability = s._find_ability(caster, nm)
		if ab == null:
			ab = Classes.pool_ability(String(nm))
			caster.abilities.append(ab)
		caster.resource = 99999
		var foes: Array = (s.get("enemies") as Array).filter(func(x): return not (x as BattleUnit).dead)
		if not bool(s._ability_usable(caster, ab)):
			continue
		seed(7)
		await s._resolve(caster, ab, caster if ab.target != Ability.Target.ENEMY else foes[0], "good")
		var bearer: BattleUnit = null
		for h in s.get("heroes"):
			if (h as BattleUnit).has_status(sid):
				bearer = h
				break
		ok(bearer != null, "§1: %s laid no %s to prove" % [nm, sid])
		if bearer == null:
			continue
		if sid == "shield_charges":
			# Interpose's charge Blocks a struck blow in the strike loop: a foe's strike takes nothing.
			bearer.hp = bearer.max_hp
			var f0: BattleUnit = foes[0]
			f0.resource = 99999
			await s._resolve(f0, f0.abilities[0], bearer, "good")
			ok(bearer.hp == bearer.max_hp, "§1: %s's %s Blocked nothing of a foe's strike (%d lost)" % [nm, sid, bearer.max_hp - bearer.hp])
		elif (Classes.MECHANIC_STATUSES["ward"] as Array).has(sid):
			# A barrier eats any blow; Vespers the blow that would cross the Mercy line (`unit.take_hit`).
			bearer.hp = int(ceil(bearer.max_hp * bearer.mercy_threshold)) + 5 if sid == "vespers" else bearer.max_hp
			var before := bearer.hp
			bearer.take_hit(40, 0)
			ok(before - bearer.hp < 40, "§1: %s's %s ate nothing of a 40 blow (%d lost)" % [nm, sid, before - bearer.hp])
		else:
			# A Renewal status heals in the turn loop's own pass (`_run_battle`), read there.
			var loop := Gate.fn_body("scripts/battle.gd", "_run_battle", _fn_cache)
			ok(loop.contains("has_status(\"%s\")" % sid) or loop.contains("_%s_tick(" % sid),
				"§1: %s's %s is healed nowhere in the turn loop" % [nm, sid])
		proved += 1
	print("    CHECKED %d of %d boon statuses by their effect" % [proved, lays.size()])
	ok(proved >= lays.size() - 1, "§1: proved %d of %d boon statuses" % [proved, lays.size()])
	s.queue_free()
	await process_frame


# ── §2 — THE FEEDERS, THE PAYOFF RUNES, THE ENGINES ──────────────────────────

func _s2_feeders() -> void:
	print("\n§2 — the feeders at their read sites, the payoff runes, the engines")
	var new_feeders: Array = []
	for nm in Classes.MECHANIC_CARDS:
		var f: Array = (Classes.MECHANIC_CARDS[nm] as Dictionary).get("feeds", [])
		for m in f:
			if not ["bleed", "burn"].has(String(m)):
				new_feeders.append(String(nm))
	new_feeders.sort()
	var sites: Array = FEEDER_SITES.keys()
	sites.sort()
	ok(new_feeders == sites, "§2: the new mechanics' feeders %s — the read sites name %s" % [new_feeders, sites])
	# Anointing counts hits to lay Ruin, a class tool: ruled ordinary (the designer, 23 Dec), so it feeds on nothing.
	ok(Classes.card_mechanics("Anointing").is_empty(), "§2: Anointing reads %s — ruled an ordinary card" % [Classes.card_mechanics("Anointing")])
	for nm2 in FEEDER_SITES:
		var row: Array = FEEDER_SITES[nm2]
		var body := Gate.fn_body(String(row[0]), String(row[1]), _fn_cache) if String(row[1]) != "" else _src(String(row[0]))
		ok(body.contains(String(row[2])), "§2: %s's read site holds no `%s`" % [nm2, row[2]])
	for id in RUNE_SITES:
		var r2: Array = RUNE_SITES[id]
		ok(_src(String(r2[0])).contains(String(r2[2])), "§2: %s's read site holds no `%s`" % [id, r2[2]])
		ok(Runes.mechanic_read(String(id)) != "" and Runes.engine_read(String(id)) == "",
			"§2: %s is no mechanic row, or an engine row as well" % id)
	# Every payoff row's mechanic is one of the eight, and every MECHANIC_RUNES id is a live rune.
	for id2 in Runes.MECHANIC_READ:
		ok(Classes.MECHANIC_KINDS.has(Runes.mechanic_read(String(id2))), "§2: %s feeds on no mechanic of the eight" % id2)
	for id3 in Runes.MECHANIC_RUNES:
		var cfg: Dictionary = Runes.config(String(id3))
		ok(not cfg.is_empty() and String(cfg.get("retired", "")) == "", "§2: MECHANIC_RUNES names %s, no live rune" % id3)
		ok(not Runes.rune_mechanics(String(id3)).is_empty(), "§2: %s reads no mechanic" % id3)
	# The engines: each row names a live engine and mechanics of the eight.
	var engines: Array = []
	for id4 in Runes.ids():
		var e := String(Runes.config(String(id4)).get("engine", ""))
		if e != "":
			engines.append(e)
	for t in [Classes.MECHANIC_ENGINES, Classes.MECHANIC_ENGINE_FEEDS]:
		for eng in t:
			ok(engines.has(String(eng)), "§2: an engine row names %s, no core rune's engine" % eng)
			for m3 in t[eng]:
				ok(Classes.MECHANIC_KINDS.has(String(m3)), "§2: %s's row names %s, none of the eight" % [eng, m3])
	print("    feeders %s; payoff runes %s; engines %s + %s" % [sites, RUNE_SITES.keys(), Classes.MECHANIC_ENGINES, Classes.MECHANIC_ENGINE_FEEDS])


# ── §3 — ACCESS ──────────────────────────────────────────────────────────────

func _s3_access() -> void:
	print("\n§3 — a class is never offered what lies outside its access")
	var leans := {}
	var dips := {}
	for ck in DESIGN:
		var a: Dictionary = Classes.CLASS_ACCESS.get(ck, {})
		ok(a.get("lean", []) == DESIGN[ck][0] and a.get("dip", []) == DESIGN[ck][1],
			"§3: %s's access %s is not the design's %s" % [ck, a, DESIGN[ck]])
		for m in DESIGN[ck][0]:
			leans[m] = int(leans.get(m, 0)) + 1
		for m2 in DESIGN[ck][1]:
			dips[m2] = int(dips.get(m2, 0)) + 1
	for m3 in Classes.MECHANIC_KINDS:
		ok(int(leans.get(m3, 0)) == 1 and int(dips.get(m3, 0)) == 1, "§3: %s has %d leaning and %d dipping classes" % [m3, leans.get(m3, 0), dips.get(m3, 0)])
	ok(Classes.MECHANIC_KINDS.size() == 8 and not Classes.MECHANIC_KINDS.has("break") and Classes.MECHANICS.has("break"),
		"§3: the eight are not eight, or Break is among them")
	# THE CARD DOOR (the designer, 23 Dec — no access means no payoffs): `offerable` withholds exactly the cards that FEED ON a
	# mechanic outside their class's access (none today: what the door guards is the next payoff authored), and offers the cards
	# that only build one, which count toward no mechanic for their class.
	var back_seen := 0
	for ck2 in DESIGN:
		var pool: Array = Classes.draft_pool(ck2) + Classes.boss_pool(ck2)
		var held: Array = []
		for id in Runes.ids():
			var e := String(Runes.config(String(id)).get("engine", ""))
			if e != "" and String(Runes.config(String(id)).get("scope", "")) == "class:" + ck2:
				held.append(e)
		var offered: Array = Classes.offerable(pool, held)
		for n in pool:
			var feeds_out: Array = Classes.out_of_access(Classes.card_class(String(n)), Classes.mechanic_feeds(String(n)))
			ok(offered.has(n) == feeds_out.is_empty() or Classes.engine_read(String(n)) != "" or Classes.pet_withholds(String(n), held),
				"§3: %s is %s to the %s (it feeds on %s outside access)" % [n, "offered" if offered.has(n) else "withheld", ck2, feeds_out])
		for n2 in RULED_BACK.get(ck2, []):
			var out: Array = Classes.out_of_access(ck2, Classes.card_mechanics(String(n2)))
			back_seen += int(pool.has(n2))
			ok(not out.is_empty() and Classes.access_ok(String(n2)) and Classes.class_mechanics(String(n2)).filter(func(m): return out.has(m)).is_empty(),
				"§3: %s is not a %s card outside access that is offered and counts toward nothing (out %s, counts %s)" % [
					n2, ck2, out, Classes.class_mechanics(String(n2))])
		print("    %s: %d of %d pool cards held back by access" % [ck2, pool.filter(func(n): return not Classes.access_ok(String(n))).size(), pool.size()])
	print("    the ruled-back cards in their class's pools: %d of 9" % back_seen)
	ok(back_seen >= 8, "§3: only %d of the ruled cards are in their class's pools" % back_seen)
	ok(Classes.access_ok("Pommel Strike") and Classes.class_mechanics("Pommel Strike").is_empty(),
		"§3: Pommel Strike is withheld, or counts toward Crit for the Warrior")
	# THE DOOR STILL BITES: a card feeding on a mechanic its class lacks would be withheld (Gut Rip, Bleed, read as a Mage's).
	ok(not Classes.out_of_access("mage", Classes.mechanic_feeds("Gut Rip")).is_empty(), "§3: the card door could withhold nothing")
	# A BUILD OUTSIDE ACCESS COUNTS TOWARD NOTHING: the Hunter's Drumfire and the Ambusher build no Multi-hit; a Mage's does.
	ok(Classes.builds_of(["Drumfire", "Salve", "Tripwire"]).is_empty() and Classes.builds_of([], ["ambusher"]).is_empty()
		and Classes.builds_of(["Magic Missiles"]) == ["multihit"] and Classes.builds_of(["Kill Command"]) == ["bleed"],
		"§3: a build outside access counts (Drumfire/Salve/Tripwire %s, Ambusher %s, Kill Command %s)" % [
			Classes.builds_of(["Drumfire", "Salve", "Tripwire"]), Classes.builds_of([], ["ambusher"]), Classes.builds_of(["Kill Command"])])
	# A Breaker is never held back for Break.
	ok(Classes.out_of_access("warrior", ["break"]).is_empty() and Classes.out_of_access("cleric", ["break"]).is_empty(),
		"§3: Break is out of a class's access")
	# THE RUNE DOOR: every roll, for every class, across the doors — no rune feeding outside access.
	_seat(["warden", "pyromancer", "holy", "sharpshooter"])
	var leaks: Array = []
	var checked := 0
	for i in _run.party.size():
		var m4: Dictionary = _run.party[i]
		var ids: Array = Runes.eligible_ids(m4, [], ["bleed", "burn", "poison", "crit", "multihit", "retaliation", "ward", "renewal"])
		ids += Runes.eligible_ids(m4, [], null)
		for id2 in ids:
			checked += 1
			var out2: Array = Classes.out_of_access(String(m4["key"]), Runes.rune_feeds(String(id2)))
			if not out2.is_empty() and not Runes.is_party_scope(String(Runes.config(String(id2)).get("scope", ""))):
				leaks.append("%s → %s (%s)" % [id2, m4["key"], out2])
	print("    CHECKED %d rune rolls" % checked)
	ok(checked > 40 and leaks.is_empty(), "§3: a rune roll offers outside access: %s" % [leaks])
	for pair in [["red_sacrament", "cleric"], ["seared_veins", "mage"]]:
		ok(not Runes.access_ok(String(pair[0]), String(pair[1])), "§3: %s passes the access gate for the %s" % pair)
	ok(Runes.access_ok("engine_ambusher", "hunter"), "§3: the Rune of the Ambusher is withheld from the Hunter — ruled back")
	# THE PARTY PICK: many draws, none feeding outside access; a planted entry is dropped at the answer.
	var drawn := 0
	var bad: Array = []
	seed(11)
	for _k in 60:
		for e2 in _run.roll_party_draft(false) + _run.roll_party_draft(true) + _run.roll_party_runes():
			var ent: Dictionary = e2
			drawn += 1
			var who := String(_run.party[int(ent["hero"])]["key"])
			if ent.has("name") and not Classes.access_ok(String(ent["name"])):
				bad.append(String(ent["name"]))
			elif ent.has("rune") and not Runes.access_ok(String((ent["rune"] as Dictionary).get("id", "")), who):
				bad.append(String((ent["rune"] as Dictionary).get("id", "")))
	print("    CHECKED %d party-pick entries" % drawn)
	ok(drawn > 300 and bad.is_empty(), "§3: a party pick drew outside access: %s" % [bad])
	_run.party_picks = []
	_run.queue_party_pick("rune", "elite", [{"hero": 2, "rune": Runes.build("red_sacrament")}, {"hero": 3, "rune": Runes.build("engine_ambusher"), "core": true}])
	var choice: Array = _run.party_pick_choice(int(_run.party_picks[0]["serial"]))
	ok(choice.size() == 1 and String(((choice[0] as Dictionary).get("rune", {}) as Dictionary).get("id", "")) == "engine_ambusher",
		"§3: the answer kept Red Sacrament for the Cleric, or dropped the Ambusher: %s" % [choice.map(func(c): return (c["rune"] as Dictionary).get("id", ""))])
	_run.party_picks = []


# ── §4 — A NEW PAYOFF RUNE IS GATED ON A BUILDER ─────────────────────────────

func _s4_payoff_gate() -> void:
	print("\n§4 — Long Poison waits for a Poison builder")
	_seat(["warden", "pyromancer", "holy", "sharpshooter"])
	var hunter: Dictionary = _run.party[3]
	# THE HUNTER's CLASS KIT HOLDS SNARE TRAP, so a run of the four classes always builds Poison: the door is driven with
	# the build list given, as `party_builds` hands it over.
	var builds: Array = _run.party_builds()
	print("    the seated party builds %s (Snare Trap is the Hunter's class kit)" % [builds])
	ok(builds.has("poison"), "§4: a Hunter's party builds no Poison: %s" % [builds])
	var without: Array = builds.filter(func(m): return m != "poison")
	ok(not Runes.eligible_ids(hunter, [], without).has("long_poison"), "§4: Long Poison is offered with no Poison builder (%s)" % [without])
	ok(Runes.eligible_ids(hunter, [], builds).has("long_poison"), "§4: Long Poison is not offered with a Poison builder (%s)" % [builds])


# ── §5 — BREAK ESCALATION ────────────────────────────────────────────────────

func _break(s: Node, u: BattleUnit) -> void:
	u.take_hit(0, u.stability * 4)


func _s5_escalation() -> void:
	print("\n§5 — each Break of the same enemy needs half its starting meter more")
	ok(is_equal_approx(BattleUnit.BREAK_ESCALATION, 0.5), "§5: the escalation is %s, not the designer's 50%%" % BattleUnit.BREAK_ESCALATION)
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "mystic"], {"deterministic": true})
	var e: BattleUnit = (s.get("enemies") as Array)[0]
	e.constitution = 100
	var start := e.stability
	var sizes: Array = [start]
	for _i in 3:
		_break(s, e)
		ok(e.broken, "§5: the Break did not land at a meter of %d" % e.stability)
		e.recover_from_break()
		sizes.append(e.stability)
		e.refresh_bars()
	var want: Array = [start, int(round(start * 1.5)), start * 2, int(round(start * 2.5))]
	print("    the enemy's meter, Break by Break: %s (want %s)" % [sizes, want])
	ok(sizes == want, "§5: the meter grew %s, the rule says %s" % [sizes, want])
	var bar := String(e.get("_pressure_text").text) if e.get("_pressure_text") != null else ""
	ok(bar.contains("/%d" % want[3]), "§5: the bar reads '%s', not the grown meter %d" % [bar, want[3]])
	# A meter one short of the new size does not Break; reaching it does.
	e.pressure = 0
	e.take_hit(0, want[3] - 1)
	ok(not e.broken, "§5: the enemy Broke one point short of its grown meter")
	e.take_hit(0, 1)
	ok(e.broken, "§5: the enemy did not Break at its grown meter")
	e.recover_from_break()
	# A hero's meter does not grow.
	var h: BattleUnit = _hero(s, "warrior")
	var hs := h.stability
	h.immovable = 0
	for _j in 2:
		_break(s, h)
		h.recover_from_break()
	ok(h.stability == hs and h.times_broken == 0, "§5: a hero's meter grew to %d (%d Breaks counted)" % [h.stability, h.times_broken])
	s.queue_free()
	await process_frame
	# A new fight: the same enemy kind starts at its own size.
	var s2: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "mystic"], {"deterministic": true})
	var e2: BattleUnit = (s2.get("enemies") as Array)[0]
	ok(e2.stability == start and e2.times_broken == 0, "§5: a new fight's enemy starts at %d, %d Breaks" % [e2.stability, e2.times_broken])
	s2.queue_free()
	await process_frame


# ── §6 — THE TRIM ────────────────────────────────────────────────────────────

func _s6_trim() -> void:
	print("\n§6 — a Broken target gives no crit chance")
	var all_src := _src("scripts/battle.gd")
	ok(not all_src.contains("0.25 if strike_target.broken") and not all_src.contains("0.25 if victim.broken"),
		"§6: a crit roll still adds a Broken target's 25%")
	var unit_src := _src("scripts/unit.gd")
	ok(not unit_src.contains("+25% crit chance against this unit"), "§6: Broken's chip still promises +25% crit")
	# THE LIVE ARM: a Warrior whose crit chance is exactly nothing strikes a Broken enemy sixty times; the hit's own log line
	# says CRIT on a crit (`_resolve_strike_loop`), and the battle log is counted.
	var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "occultist", "mystic"], {"deterministic": true})
	Engine.time_scale = 100.0
	var w := _hero(s, "warrior")
	var e: BattleUnit = (s.get("enemies") as Array)[0]
	e.max_hp = 999999
	w.crit_bonus = -float(_consts().get("CRIT_CHANCE", 0.1))
	var log0 := String(s.history.get_parsed_text()).count(" CRIT")
	var strikes := 0
	for _i in 60:
		e.hp = e.max_hp
		e.broken = true
		w.resource = 99999
		w.cooldowns.clear()
		await s._resolve(w, w.abilities[0], e, "good")
		strikes += 1
	var crits := String(s.history.get_parsed_text()).count(" CRIT") - log0
	var lines := String(s.history.get_parsed_text()).count("%s: %s on" % [w.unit_name, w.abilities[0].display_name])
	print("    %d strikes on a Broken body at zero crit chance: %d hit lines, %d crits" % [strikes, lines, crits])
	ok(strikes == 60 and lines >= 60 and crits == 0, "§6: %d crits in %d hit lines on a Broken body at zero crit chance" % [crits, lines])
	s.queue_free()
	await process_frame


# ── §7 — THE KEYWORDS ────────────────────────────────────────────────────────

func _s7_keywords() -> void:
	print("\n§7 — the six new families drawn, and how many builders say their word")
	var info: Dictionary = _consts().get("STATUS_INFO", {})
	var forms := {"poison": ["Poison", "poisoned", "Poisoning"], "crit": ["crit", "critical", "CRITICAL", "crits"],
		"multihit": ["Three arrows", "Six bolts", "3 shockwaves", "Three brutal strikes", "strike TWICE", "6-8 bolts"],
		"retaliation": ["Retaliation", "retaliate", "reflects"], "ward": ["Ward", "barrier", "absorbs", "Divine Shield", "shield charge"],
		"renewal": ["Renewal", "renewal"]}
	var not_words := ["Shield Slam", "Mana Shield", "Shieldwall", "counter", "twice the Faith", "critter"]
	for fam in forms:
		ok(Keywords.FAMILIES.has(fam), "§7: no keyword family %s" % fam)
		if not Keywords.FAMILIES.has(fam):
			continue
		var tag := "[b][color=#%s]" % (Keywords.FAMILIES[fam]["color"] as Color).to_html(false)
		for w in forms[fam]:
			ok(Keywords.bbcode(String(w)).contains(tag + String(w)), "§7: '%s' is not drawn as %s" % [w, fam])
	for nw in not_words:
		var bb := String(Keywords.bbcode(String(nw)))
		ok(not bb.contains("[color="), "§7: '%s' is drawn as a keyword: %s" % [nw, bb])
	ok((Keywords.FAMILIES["poison"]["color"] as Color).is_equal_approx(info["poison"][2]), "§7: Poison's colour is not the Poison chip's")
	ok((Keywords.FAMILIES["ward"]["color"] as Color).is_equal_approx(info["barrier"][2]), "§7: Ward's colour is not the Barrier chip's")
	var cols := {}
	for f2 in Keywords.FAMILIES:
		cols[(Keywords.FAMILIES[f2]["color"] as Color).to_html(false)] = true
	ok(cols.size() == Keywords.FAMILIES.size(), "§7: two families share a colour")
	# HOW MANY BUILDERS SAY THEIR WORD — printed for the report (the words are the designer's).
	for m in Classes.MECHANIC_KINDS:
		var bs := _table(m, "builds")
		var said := 0
		for nm in bs:
			var ab := Classes.pool_ability(String(nm))
			if ab == null:
				for c in Classes.ability_corpus():
					if (c as Ability).display_name == nm:
						ab = c
			if ab != null:
				for f3 in Keywords.found(String(ab.description)):
					if String(f3[0]) == m:
						said += 1
						break
		print("    %s: %d of %d builders say its word" % [Classes.MECHANICS[m], said, bs.size()])


# ── §8 — THE BREAKER MARK ON THE PARTY PICKS SCREEN ──────────────────────────

func _s8_party_mark() -> void:
	print("\n§8 — a Breaker offered in a party pick shows the mark")
	_seat(["warden", "pyromancer", "holy", "sharpshooter"])
	_run.party_picks = []
	var marked := ""
	var plain := ""
	for nm in Classes.draft_pool("warrior"):
		var n := String(nm)
		if Classes.offerable([n], _run.held_engines(_run.party[0])).is_empty() or _run.owned_ability_names(_run.party[0]).has(n):
			continue
		if Classes.is_breaker(n) and marked == "":
			marked = n
		elif not Classes.is_breaker(n) and plain == "":
			plain = n
	ok(marked != "" and plain != "", "§8: the Warden's pool holds no Breaker and plain card to offer (%s, %s)" % [marked, plain])
	_run.queue_party_pick("draft", "elite", [{"hero": 0, "name": marked}, {"hero": 0, "name": plain}])
	var screen: Node = load("res://scenes/map.tscn").instantiate()
	root.add_child(screen)
	var tiles: Array = []
	for _i in 40:
		await Gate.frames(self, 1)
		tiles = screen.find_children("*", "Button", true, false).filter(func(b): return (b as Node).has_meta("pp_entry"))
		if tiles.size() >= 2:
			break
	if tiles.size() < 2 and screen.has_method("_party_pick_button"):
		screen.call("_party_pick_button")
		for _j in 20:
			await Gate.frames(self, 1)
			tiles = screen.find_children("*", "Button", true, false).filter(func(b): return (b as Node).has_meta("pp_entry"))
			if tiles.size() >= 2:
				break
	var shown := 0
	var violet: String = (Keywords.FAMILIES["break"]["color"] as Color).to_html(false)
	for t in tiles:
		var marks: Array = (t as Node).find_children("*", "RichTextLabel", true, false).filter(
			func(r): return (r as Node).has_meta("breaker_mark"))
		var who := String(marks[0].get_meta("breaker_mark")) if not marks.is_empty() else ""
		if who != "":
			ok(who == marked and String((marks[0] as RichTextLabel).text).contains(violet), "§8: the mark sits on %s, drawn %s" % [who, (marks[0] as RichTextLabel).text])
			shown += 1
	print("    CHECKED %d party-pick tiles; %d carry the mark (%s marked, %s plain)" % [tiles.size(), shown, marked, plain])
	ok(tiles.size() == 2 and shown == 1, "§8: the party pick drew %d tiles and %d marks — want two, one marked" % [tiles.size(), shown])
	screen.queue_free()
	await process_frame
	_run.party_picks = []


# ── §9 — THE RECORD ──────────────────────────────────────────────────────────

func _s9_record() -> void:
	print("\n§9 — the rules are written where a rule lives")
	var rules := FileAccess.get_file_as_string("res://docs/design-rules.md")
	ok(rules.contains("### Break stays out of conjunctions entirely") and rules.contains("nor a conjunction trigger"),
		"§9: design-rules.md does not say Break stays out of the conjunctions")
	var at := rules.find("### A meter state is not a conjunction half")
	var at2 := rules.find("### Break stays out of conjunctions entirely")
	ok(at >= 0 and at2 > at and at2 - at < 600, "§9: Break's conjunction rule is not beside the meter rule")
	ok(rules.contains("### The eight shared mechanics, and Break beside them") and rules.contains("`Classes.CLASS_ACCESS`")
		and rules.contains("BREAK_ESCALATION"), "§9: design-rules.md lacks the eight's standing rule")
	ok(rules.contains("**No access means no payoffs** [designer, 23 Dec]") and rules.contains("**A payoff with no builder here is labelled, not hidden**"),
		"§9: design-rules.md lacks the 23 Dec rulings (no access means no payoffs; a payoff labelled, not hidden)")


# ── §11 — THE THREE NEW PAYOFF RUNES, DRIVEN ─────────────────────────────────

const PAYOFFS := {"long_poison": ["poison", 3, "rune_long_poison"], "detonating_ward": ["ward", 1, "rune_detonating_ward"],
	"burning_ground": ["renewal", 2, "rune_burning_ground"]}


func _s11_payoffs() -> void:
	print("\n§11 — Long Poison, Detonating Ward and Burning Ground, driven")
	# Every lineage seating: which of the three mechanics its kits build.
	var unbuilt := {}
	var seatings := 0
	for a in Classes.SPEC_IDS["warrior"]:
		for b in Classes.SPEC_IDS["mage"]:
			for c in Classes.SPEC_IDS["cleric"]:
				for d in Classes.SPEC_IDS["hunter"]:
					_seat([a, b, c, d])
					seatings += 1
					var bl: Array = _run.party_builds()
					for id in PAYOFFS:
						if not bl.has(String(PAYOFFS[id][0])):
							unbuilt[id] = int(unbuilt.get(id, 0)) + 1
	print("    CHECKED %d lineage seatings; seatings missing each payoff's builder: %s" % [seatings, unbuilt])
	ok(seatings == 81, "§11: %d lineage seatings walked" % seatings)
	for id2 in PAYOFFS:
		var m := String(PAYOFFS[id2][0])
		var seat_i := int(PAYOFFS[id2][1])
		ok(Runes.mechanic_read(String(id2)) == m and Runes.engine_read(String(id2)) == "",
			"§11: %s is not %s's mechanic row, or an engine row too" % [id2, m])
		ok(int(unbuilt.get(id2, 0)) == 0,
			"§11: %d seatings build no %s from their kits — %s's bare fight is reachable and owed a drive" % [unbuilt.get(id2, 0), m, id2])
		# THE DOORS, the build list given (no seating lacks the builder).
		_seat(["warden", "pyromancer", "holy", "sharpshooter"])
		var mem: Dictionary = _run.party[seat_i]
		var held: Array = _run.held_engines(mem)
		var owned: Array = Runes.owned_names(mem, _run.party_rune_names())
		var kinds: Array = Classes.MECHANIC_KINDS.keys()
		var all_but: Array = kinds.filter(func(x): return x != m)
		ok(not Runes.eligible_ids(mem, owned, all_but).has(id2) and Runes.eligible_ids(mem, owned, kinds).has(id2),
			"§11: the roll does not withhold %s with no %s builder and offer it with one" % [id2, m])
		ok(Runes.sits_out(String(id2), held, [], all_but) and not Runes.sits_out(String(id2), held, [], kinds),
			"§11: the seat does not sit %s out with no %s builder and seat it with one" % [id2, m])
		# THE FIGHT: worn by its class, the field stamped.
		var r: Dictionary = Runes.build(String(id2))
		r["equipped"] = true
		var s: Node = await Gate.spawn(self, ["warden", "pyromancer", "holy", "sharpshooter"], {"deterministic": true,
			"party": {seat_i: {"runes": [r]}}})
		var key := String(["warrior", "mage", "cleric", "hunter"][seat_i])
		var h := _hero(s, key)
		var v: Variant = h.get(String(PAYOFFS[id2][2])) if h != null else null
		print("    %s worn by the %s: %s = %s" % [id2, key, PAYOFFS[id2][2], v])
		ok(h != null and v != null and float(v) > 0.0, "§11: %s worn by the %s stamps no %s in a fight" % [id2, key, PAYOFFS[id2][2]])
		s.queue_free()
		await process_frame


# ── §12 — A PAYOFF WITH NO BUILDER IS LABELLED, NOT HIDDEN ──────────────────────

func _s12_labels() -> void:
	print("\n§12 — a payoff nobody here builds for is offered labelled, as the one of four that waits")
	# A seating whose kits build no Bleed, so the Warrior's Slaughterhouse waits on a builder.
	var found := false
	for a in Classes.SPEC_IDS["warrior"]:
		for b in Classes.SPEC_IDS["mage"]:
			for c in Classes.SPEC_IDS["cleric"]:
				for d in Classes.SPEC_IDS["hunter"]:
					if found:
						continue
					_seat([a, b, c, d])
					found = not _run.party_builds().has("bleed")
	ok(found, "§12: every seating builds Bleed — the label has no case to drive")
	if not found:
		return
	print("    a seating with no Bleed builder: %s, builds %s" % [_run.party.map(func(m): return m["spec"]), _run.party_builds()])
	var w: Dictionary = _run.party[0]
	var owned: Array = Runes.owned_names(w, _run.party_rune_names())
	var builds: Array = _run.party_builds()
	ok(not Runes.eligible_ids(w, owned, builds).has("slaughterhouse_rune") and Runes.eligible_ids(w, owned, builds, true).has("slaughterhouse_rune"),
		"§12: the Slaughterhouse is not held out of the ready list and into the waiting one with no Bleed builder")
	ok(not Runes.eligible_ids(w, owned, builds, true).has("red_sacrament") and not Runes.eligible_ids(_run.party[2], [], builds, true).has("red_sacrament"),
		"§12: an out-of-access payoff is offered as waiting")
	var entry := {"hero": 0, "rune": Runes.build("slaughterhouse_rune")}
	ok(_run.party_pick_needs(entry) == "" and _run.party_pick_waits_on_mechanic(entry) == "bleed"
		and _run.party_pick_waits_label(entry) == "Needs: a Bleed builder",
		"§12: the entry's label reads '%s'" % _run.party_pick_waits_label(entry))
	_run.party_picks = []
	_run.queue_party_pick("rune", "elite", [entry])
	ok(_run.party_pick_choice(int(_run.party_picks[0]["serial"])).size() == 1, "§12: the labelled payoff cannot be taken")
	ok(Runes.sits_out("slaughterhouse_rune", _run.held_engines(w), [], builds), "§12: taken, the payoff does not sit out")
	_run.party_picks = []
	# THE ROLL: across many caches, at most one entry of four waits (a core or a builder), and a builder-waiting one comes.
	seed(5)
	var two := 0
	var mech_seen := 0
	for _r in 400:
		var waits := 0
		for e in _run.roll_party_runes():
			if _run.party_pick_waits_label(e) != "":
				waits += 1
			mech_seen += int(_run.party_pick_waits_on_mechanic(e) != "")
		two += int(waits > 1)
	print("    CHECKED 400 caches: %d with a builder-waiting payoff entry, %d with two waiting" % [mech_seen, two])
	ok(two == 0 and mech_seen > 0, "§12: caches with two waiting entries %d; with a builder-waiting payoff %d of 400" % [two, mech_seen])
	# A builder seated clears the label, read live.
	var lab_before: String = _run.party_pick_waits_label(entry)
	ok(lab_before != "" and _run.party_pick_waits_label({"hero": 0, "rune": Runes.build("long_poison")}) == "",
		"§12: a payoff whose mechanic is built here is labelled")


# ── §10 — THE PLAYER's FILES ─────────────────────────────────────────────────

func _s10_the_players_files() -> void:
	print("\n§10 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var now := FileAccess.file_exists(p)
		ok(now == bool(was[0]) and (not now or FileAccess.get_file_as_bytes(p) == was[1]),
			"§10: %s is not as this gate found it" % p)
