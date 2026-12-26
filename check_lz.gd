# feat/mender-core — THE MENDER, THE CLERIC'S RENEWAL CORE RUNE (`docs/reports/LZ.md`), driven in real fights.
#
#   §1  THE CORE AND ITS TABLES: the rune, its words, its figures; dealt and shown beside the Cleric's others; it brings no card and
#       moves no stat; built on Renewal.
#   §2  HEAL LEAVES RENEWAL: on another hero and on himself, after the heal, at 5% of his maximum for 3 turns, the healer's terms on it;
#       it waits for a turn or a hit; Greater Heal leaves none, and a companion is no hero.
#   §3  IT NEVER TAKES A BETTER ONE, and replaces a lesser one whole.
#   §4  THE EARLY HEAL: once an attack for each hero it took health from, whatever the strikes and whoever laid the Renewal; its last turn
#       ends it; the riders of the ordinary heal answer.
#   §5  WHAT DOES NOT CALL IT: a Block, a parry, a ward, a miss, a tick, a strike back, a share of another's blow; and no blow is survived by it.
#   §6  THE CLERIC FALLS AND RISES, and the chip says which rule stands.
#   §7  BLOOM AND OVERFLOWING GRACE.
#   §8  WITH NO MENDER, Heal and Renewal are as they were beside every other core the Cleric can hold; and the starting kit does it all.
#   §9  the player's files.
#
# What it cannot assert: whether the figures are right. They are the designer's starting values, and play reads them.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://lz_profile.json"
const SCRATCH_RELICS := "user://lz_relics.json"
# The Cleric's seat holds the Mender alone, so no other core's Mercy, Faith or bond is in the reading.
const PARTY := ["berserker", "arcanist", "", "beastmaster"]
const DEEP := 100000
const TICK := 5000  # 5% of it
const EARLY := " When an enemy's attack takes health from this hero, the next heal comes at once."

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_lz — the Mender")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH), "§0: this process would write the PLAYER's run save — stopping")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	_s1_tables()
	await _s2_heal_leaves_it()
	await _s3_the_better_stays()
	await _s4_the_early_heal()
	await _s5_what_does_not()
	await _s6_falls_and_rises()
	await _s7_bloom_and_grace()
	await _s8_no_mender()
	_s9_the_players_files()
	Engine.time_scale = 1.0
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


func _worn(id: String) -> Dictionary:
	var r: Dictionary = Runes.build(id)
	r["equipped"] = true
	return r


# A fight whose Cleric holds these cores, every body too deep to die, every die still.
func _fight(cores: Array = ["engine_mender"], seats: Dictionary = {}, more: Dictionary = {}) -> Node:
	var party := {2: {"engines": cores.map(func(c): return _worn(String(c)))}}
	for seat in seats:
		if not party.has(seat):
			party[seat] = {}
		(party[seat] as Dictionary).merge(seats[seat])
	var opts := {"deterministic": true, "party": party}
	opts.merge(more)
	var s: Node = await Gate.spawn(self, PARTY, opts)
	Engine.time_scale = 100.0
	for u in s.get("enemies") + s.get("heroes"):
		_deepen(u)
	for h in s.get("heroes"):
		h.healing_received_mult = 1.0  # the Cleric heals 15% more on himself, which is no part of this
	return s


func _deepen(u: BattleUnit) -> void:
	u.max_hp = DEEP
	u.hp = DEEP
	u.resists = {}


# One cast by the Cleric, paid for.
func _cast(s: Node, c: BattleUnit, ab: Ability, t: BattleUnit, grade := "good") -> void:
	c.resource = c.max_resource
	c.cooldowns.clear()
	await s._resolve(c, ab, t, grade)


func _held(u: BattleUnit, nm: String) -> Ability:
	for ab in u.abilities:
		if ab.display_name == nm:
			return ab
	return _corpus_ability(nm)


# A Renewal laid through the game's own door, on a hero with half his health.
func _lay(s: Node, h: BattleUnit, turns: int, tick := TICK, src: BattleUnit = null) -> void:
	h.remove_status("renewal")
	h.hp = h.max_hp / 2
	if turns != 0:
		s._apply_status(h, "renewal", turns, 0, tick, src if src != null else _hero(s, "cleric"))


func _turns(h: BattleUnit) -> int:
	return int(h.get_status("renewal").get("turns", 0))


# An enemy's blow at a hero, and what came of it: health at the end, and the damage dealt on the way there.
func _blow(s: Node, f: BattleUnit, ab: Ability, h: BattleUnit, counter := false) -> Dictionary:
	h.pressure = 0
	var hp0 := h.hp
	h.momentum_taken = 0
	await s._resolve(f, ab, h, "good", counter)
	return {"took": h.momentum_taken, "healed": h.hp - hp0 + h.momentum_taken}


func _flat(words: String) -> String:
	return " ".join(words.split("\n"))


# The Renewal chip as the plate draws it: its whole hover.
func _tip(h: BattleUnit) -> String:
	for c in (h.get("_chips_root") as Node).get_children():
		if c is ColorRect and not c.is_queued_for_deletion() and String((c as ColorRect).tooltip_text).contains("Renewal (") :
			return _flat(String((c as ColorRect).tooltip_text))
	return ""


# ── the sections ─────────────────────────────────────────────────────────────

func _s1_tables() -> void:
	print("\n§1 — the core and its tables")
	var rune := Runes.build("engine_mender")
	ok(String(rune.get("name", "")) == "Rune of the Mender (core)" and String(rune.get("engine", "")) == "mender"
		and String(Runes.config("engine_mender")["scope"]) == "class:cleric", "§1: the rune is %s" % [rune])
	ok(Runes.is_engine_rune("engine_mender") and Runes.engine_rune_id("mender") == "engine_mender", "§1: it is no core rune")
	ok(Classes.MENDER_RENEWAL_TURNS == 3 and Classes.MENDER_RENEWAL_PCT == 5,
		"§1: the figures are %d turns and %d%%, the design's starting values are 3 and 5" % [Classes.MENDER_RENEWAL_TURNS, Classes.MENDER_RENEWAL_PCT])
	ok(_flat(Classes.engine_desc("mender")) == "Mender: the Cleric's Heal also leaves Renewal on that hero for 3 turns, healing 5% of the Cleric's maximum health a turn. When an enemy's attack takes health from a hero with Renewal, that hero's next Renewal heal happens at once and uses up one of its turns, once per attack.",
		"§1: the core's words are not the design's: %s" % _flat(Classes.engine_desc("mender")))
	var m := {"key": "cleric", "class_core": "mender", "engines": [_worn("engine_mender")], "spec": ""}
	ok(Classes.engine_title("mender") == "Mender" and Classes.member_title(m) == "Cleric · Mender", "§1: a holder is titled %s" % Classes.member_title(m))
	for ck in ["warrior", "mage", "cleric", "hunter"]:
		ok(Classes.class_engines(ck).has("mender") == (ck == "cleric"), "§1: the %s's cores are %s" % [ck, Classes.class_engines(ck)])
	ok(Classes.class_engines("cleric").size() == 7, "§1: the Cleric has %d cores, not seven" % Classes.class_engines("cleric").size())
	var dealt := 0
	for sd in 60:
		seed(sd)
		var deal: Array = _run.deal_engines({"key": "cleric"})
		ok(deal.size() == 3, "§1: a Cleric was dealt %d cores" % deal.size())
		dealt += int(deal.has("engine_mender"))
	print("    dealt in %d of 60 hands of three" % dealt)
	ok(dealt > 0 and dealt < 60, "§1: the Mender was in %d of 60 hands" % dealt)
	ok(Classes.engine_enablers("mender").is_empty() and Classes.engine_spec("mender") == ""
		and (Runes.config("engine_mender")["payload"] as Dictionary).is_empty() and not Classes.CORE_STATS.has("mender"),
		"§1: the core brings a card or a stat")
	ok(Classes.engine_builds("mender") == ["renewal"] and Classes.builds_of([], ["mender"]) == ["renewal"]
		and (Classes.CLASS_ACCESS["cleric"]["lean"] as Array).has("renewal"), "§1: the core does not build Renewal for the Cleric")
	# EVERY CLASS HAS A CORE FOR BOTH ITS LEANS now, which is what the design asked of the cores.
	for ck2 in Classes.CLASS_ACCESS:
		for lean in Classes.CLASS_ACCESS[ck2]["lean"]:
			var on_it: Array = Classes.class_engines(String(ck2)).filter(func(p): return (Classes.engine_builds(String(p)) + (Classes.MECHANIC_ENGINE_FEEDS.get(p, []) as Array)).has(lean))
			ok(not on_it.is_empty(), "§1: the %s has no core on %s" % [ck2, lean])


func _s2_heal_leaves_it() -> void:
	print("\n§2 — Heal leaves Renewal")
	var s := await _fight()
	var c := _hero(s, "cleric")
	var w := _hero(s, "warrior")
	var heal := _held(c, "Heal")
	for t in [w, c]:
		_lay(s, t, 0)
		await _cast(s, c, heal, t)
		var st: Dictionary = t.get_status("renewal")
		var got: int = t.hp - DEEP / 2
		print("    on the %s: healed %d, then %s" % [t.hero_key, got, [st.get("tick"), st.get("turns"), st.get("src_name")]])
		# THE HEAL LANDS FIRST AND ALONE: what he gained is Heal's own share, and the Renewal's three turns are whole.
		ok(absi(got - int(DEEP * s.HEAL_PCT)) <= 1, "§2: Heal on the %s healed %d, its own share is %d" % [t.hero_key, got, int(DEEP * s.HEAL_PCT)])
		ok(int(st.get("tick", 0)) == TICK and _turns(t) == 3 and String(st.get("src_name", "")) == c.unit_name
			and _flat(String(st.get("desc", ""))) == "Renewal: restores 5000 HP at the start of each turn (5% of the caster's max health).",
			"§2: Heal left the %s %s" % [t.hero_key, st])
	# IT IS THE REAL ONE: the turn's own tick heals by it, and the clock takes its turns.
	var hp0 := w.hp
	s._renewal_tick(w)
	w.tick_statuses()
	ok(w.hp - hp0 == TICK and _turns(w) == 2, "§2: at his turn it healed %d and left %d turns" % [w.hp - hp0, _turns(w)])
	# A PERFECT HEAL LEAVES THE SAME RENEWAL.
	_lay(s, w, 0)
	await _cast(s, c, heal, w, "perfect")
	ok(int(w.get_status("renewal").get("tick", 0)) == TICK and _turns(w) == 3, "§2: a perfect Heal left %s" % w.get_status("renewal"))
	# WHAT SCALES THE RENEWAL ABILITY SCALES IT: the healer's terms, and the riders the card stamps.
	c.triage_heal = 40
	c.on_mend_pct = 30
	c.vestments_pct = 20
	_lay(s, w, 0)
	await _cast(s, c, _corpus_ability("Renewal"), w)
	var card: Dictionary = w.get_status("renewal").duplicate()
	_lay(s, w, 0)
	await _cast(s, c, heal, w)
	var left: Dictionary = w.get_status("renewal")
	print("    with +40%% healing: the card's tick %d, the core's %d" % [int(card.tick), int(left.tick)])
	ok(int(card.tick) == int(round(DEEP * 0.15 * 1.4)) and int(left.tick) == int(round(TICK * 1.4)), "§2: +40%% healing makes the card's tick %d and the core's %d" % [int(card.tick), int(left.tick)])
	ok(int(left.get("mend", 0)) == 30 and int(left.get("ward", 0)) == 20 and int(card.get("mend", 0)) == 30 and int(card.get("ward", 0)) == 20,
		"§2: the riders on the core's Renewal are %s, on the card's %s" % [[left.get("mend"), left.get("ward")], [card.get("mend"), card.get("ward")]])
	c.triage_heal = 0
	c.on_mend_pct = 0
	c.vestments_pct = 0
	# HEAL ALONE LEAVES IT: Greater Heal does not, and a companion is no hero.
	_lay(s, w, 0)
	await _cast(s, c, _corpus_ability("Greater Heal"), w)
	ok(w.hp > DEEP / 2 and not w.has_status("renewal"), "§2: Greater Heal healed %d and left %s" % [w.hp - DEEP / 2, w.get_status("renewal")])
	var hn := _hero(s, "hunter")
	if hn.beasts.is_empty():
		s._do_summon(hn, "canis", null, true)
	var beast: BattleUnit = hn.beasts.back()
	beast.hp = 1
	await _cast(s, c, heal, beast)
	ok(beast.hp > 1 and not beast.has_status("renewal"), "§2: Heal on his companion took it to %d and left %s" % [beast.hp, beast.get_status("renewal")])
	await _done(s)
	# SANCTITY lengthens it, as it lengthens every status a Cleric lays.
	s = await _fight(["engine_mender", "engine_sanctity"])
	c = _hero(s, "cleric")
	w = _hero(s, "warrior")
	BattleUnit.sanctity_events = BattleUnit.SANCTITY_PER_STEP * 2
	ok(c.sanctity_turn_bonus() > 0, "§2: Sanctity's bonus is %d" % c.sanctity_turn_bonus())
	var want := 3 + c.sanctity_turn_bonus()
	_lay(s, w, 0)
	await _cast(s, c, _held(c, "Heal"), w)
	ok(_turns(w) == want, "§2: with Sanctity it stands %d turns, not %d" % [_turns(w), want])
	await _done(s)


func _s3_the_better_stays() -> void:
	print("\n§3 — the better Renewal stays")
	var s := await _fight()
	var c := _hero(s, "cleric")
	var w := _hero(s, "warrior")
	var heal := _held(c, "Heal")
	# [the tick and turns that stand, the tick and turns after]: 15,000 is what Heal's would heal in all.
	for want in [[15000, 5, 15000, 5], [4000, 4, 4000, 4], [15001, 1, 15001, 1],
			[15000, 1, TICK, 3], [1000, 9, TICK, 3], [2000, 3, TICK, 3], [TICK, 3, TICK, 3], [TICK, 1, TICK, 3]]:
		_lay(s, w, int(want[1]), int(want[0]))
		await _cast(s, c, heal, w)
		var st: Dictionary = w.get_status("renewal")
		ok(int(st.tick) == int(want[2]) and int(st.turns) == int(want[3]), "§3: over %d for %d turns, Heal left %d for %d" % [
			int(want[0]), int(want[1]), int(st.tick), int(st.turns)])
	# AND THE RENEWAL CARD OVER THE CORE'S lays its own, as it does today.
	_lay(s, w, 0)
	await _cast(s, c, heal, w)
	await _cast(s, c, _corpus_ability("Renewal"), w)
	ok(int(w.get_status("renewal").tick) == TICK * 3 and _turns(w) == 5, "§3: the Renewal card over the core's left %s" % w.get_status("renewal"))
	await _done(s)


func _s4_the_early_heal() -> void:
	print("\n§4 — the early heal")
	var s := await _fight(["engine_mender"], {2: {"runes": [_worn("overflowing_grace")]}})
	var c := _hero(s, "cleric")
	var w := _hero(s, "warrior")
	var mg := _hero(s, "mage")
	var hn := _hero(s, "hunter")
	var f: BattleUnit = _foes(s)[0]
	var basic: Ability = f.abilities[0]
	_lay(s, w, 3)
	var got := await _blow(s, f, basic, w)
	print("    a blow of %d: healed %d, %d turns left" % [got.took, got.healed, _turns(w)])
	ok(got.took > 0 and got.healed == TICK and _turns(w) == 2, "§4: a blow of %d healed %d and left %d turns" % [got.took, got.healed, _turns(w)])
	# ONCE AN ATTACK, however many strikes land; and again for the next attack.
	var flurry: Ability = Ability.make({"display_name": "Flurry", "damage": 20, "multi_hits": 4, "delay": 2.0})
	_lay(s, w, 3)
	got = await _blow(s, f, flurry, w)
	ok(got.took > 40 and got.healed == TICK and _turns(w) == 2, "§4: four strikes for %d healed %d and left %d turns" % [got.took, got.healed, _turns(w)])
	got = await _blow(s, f, basic, w)
	ok(got.healed == TICK and _turns(w) == 1, "§4: the next attack healed %d and left %d turns" % [got.healed, _turns(w)])
	# ITS LAST TURN ENDS IT, and a hero with none is healed nothing.
	got = await _blow(s, f, basic, w)
	ok(got.healed == TICK and not w.has_status("renewal"), "§4: the last turn healed %d and left %s" % [got.healed, w.get_status("renewal")])
	got = await _blow(s, f, basic, w)
	ok(got.took > 0 and got.healed == 0, "§4: with no Renewal a blow healed %d" % got.healed)
	# AN AREA CALLS IT ON EACH HERO IT HITS WHO HAS ONE.
	var sweep: Ability = Ability.make({"display_name": "Sweep", "damage": 20, "aoe": true, "delay": 2.0})
	for h in [w, mg, c]:
		_lay(s, h, 2)
	_lay(s, hn, 0)
	var before := {}
	for h in [w, mg, c, hn]:
		before[h] = h.hp
		h.momentum_taken = 0
	await s._resolve(f, sweep, w, "good")
	for h in [w, mg, c, hn]:
		var healed: int = h.hp - int(before[h]) + h.momentum_taken
		ok(h.momentum_taken > 0 and healed == (0 if h == hn else TICK) and _turns(h) == (0 if h == hn else 1),
			"§4: the area took %d from the %s, healed %d and left %d turns" % [h.momentum_taken, h.hero_key, healed, _turns(h)])
	# ANY RENEWAL, whoever laid it: the card's own, a Dark Pact's, and one no Mender laid.
	_lay(s, c, 0)
	await _cast(s, c, _corpus_ability("Dark Pact"), c)
	var pact := int(c.get_status("renewal").get("tick", 0))
	c.hp = DEEP / 2
	got = await _blow(s, f, basic, c)
	ok(pact == DEEP / 10 and got.healed == pact and _turns(c) == 2, "§4: under a Dark Pact a blow healed %d of %d and left %d turns" % [got.healed, pact, _turns(c)])
	_lay(s, w, 2, 777, mg)
	got = await _blow(s, f, basic, w)
	ok(got.healed == 777 and _turns(w) == 1, "§4: a Renewal of the Mage's laying healed %d" % got.healed)
	# THE ORDINARY HEAL'S OWN PATH: a hero nearly full overflows, and Overflowing Grace makes the rest a ward.
	_lay(s, w, 2)
	w.hp = w.max_hp
	got = await _blow(s, f, basic, w)
	var ward := w.status_power("barrier")
	print("    at full health: a blow of %d, healed %d, warded %d" % [got.took, got.healed, ward])
	ok(w.hp == w.max_hp and got.healed == got.took and ward == mini(TICK - got.took, int(round(DEEP * 0.01 * c.rune_overflowing_grace))),
		"§4: past full health the early heal warded %d (%d taken)" % [ward, got.took])
	w.remove_status("barrier")
	# AFTER THE ATTACK HAS WHOLLY LANDED: the heal is not there for a later strike of the same attack to take.
	_lay(s, w, 2)
	w.hp = 1000
	var first: Dictionary = {}
	w.vigil_cb = Callable()
	w.add_status("vigil", "Vigil", "V", Color.WHITE, 3)
	w.vigil_cb = func(_u, amount): first.merge({"healed": amount, "taken": w.momentum_taken})
	got = await _blow(s, f, flurry, w)
	ok(int(first.get("healed", 0)) == TICK and int(first.get("taken", -1)) == got.took, "§4: the heal came with %s of %d taken" % [first.get("taken"), got.took])
	await _done(s)


func _s5_what_does_not() -> void:
	print("\n§5 — what does not call it")
	var s := await _fight()
	var c := _hero(s, "cleric")
	var w := _hero(s, "warrior")
	var mg := _hero(s, "mage")
	var f: BattleUnit = _foes(s)[0]
	var basic: Ability = f.abilities[0]
	# A BLOCK.
	_lay(s, w, 3)
	w.block_chance = 1.0
	var got := await _blow(s, f, basic, w)
	w.block_chance = -10.0
	ok(got.took == 0 and got.healed == 0 and _turns(w) == 3, "§5: a Block healed %d and left %d turns" % [got.healed, _turns(w)])
	# A WARD THAT TAKES THE WHOLE BLOW, and one that breaks under it.
	s._apply_status(w, "barrier", 3, DEEP, 0, c)
	got = await _blow(s, f, basic, w)
	w.remove_status("barrier")
	ok(got.took == 0 and got.healed == 0 and _turns(w) == 3, "§5: a whole ward healed %d and left %d turns" % [got.healed, _turns(w)])
	s._apply_status(w, "barrier", 3, 1, 0, c)
	got = await _blow(s, f, basic, w)
	ok(got.took > 0 and got.healed == TICK and _turns(w) == 2, "§5: a blow through a ward took %d and healed %d" % [got.took, got.healed])
	# A PARRY THAT TURNS THE WHOLE BLOW (Feint's).
	_lay(s, w, 3)
	w.feint_guards = 1
	got = await _blow(s, f, basic, w)
	print("    a Feint's parry took %d, healed %d, %d turns" % [got.took, got.healed, _turns(w)])
	ok(got.took == 0 and got.healed == 0 and _turns(w) == 3, "§5: a whole parry took %d, healed %d and left %d turns" % [got.took, got.healed, _turns(w)])
	ok(w.feint_guards == 0, "§5: the parry was not Feint's")
	# A MISS.
	f.no_cover = 0
	s._apply_status(w, "mirror", 3, 1, 0, w)
	got = await _blow(s, f, basic, w)
	f.no_cover = 1
	w.remove_status("mirror")
	ok(got.took == 0 and got.healed == 0 and _turns(w) == 3, "§5: a miss healed %d and left %d turns" % [got.healed, _turns(w)])
	# A TICK, a strike back, and a hero's own price.
	var hp0 := w.hp
	w.take_tick_damage(50, "Burn", Color.WHITE)
	ok(hp0 - w.hp == 50 and _turns(w) == 3, "§5: a tick of 50 took %d and left %d turns" % [hp0 - w.hp, _turns(w)])
	got = await _blow(s, f, basic, w, true)
	ok(got.took > 0 and got.healed == 0 and _turns(w) == 3, "§5: a strike back took %d, healed %d and left %d turns" % [got.took, got.healed, _turns(w)])
	# A SHARE OF ANOTHER'S BLOW is no hit on the hero who carries it: Sacred Resolve splits it, and only the struck one answers.
	for h in [w, mg]:
		_lay(s, h, 3)
		s._apply_status(h, "unity", 3, 0, 0, c)
	hp0 = mg.hp
	got = await _blow(s, f, basic, w)
	ok(got.healed == TICK and _turns(w) == 2 and mg.hp < hp0 and _turns(mg) == 3, "§5: the struck hero healed %d; the one who shared lost %d and holds %d turns" % [
		got.healed, hp0 - mg.hp, _turns(mg)])
	for h in [w, mg]:
		h.remove_status("unity")
	# CONSECRATION is no Renewal.
	_lay(s, w, 0)
	s._apply_status(w, "consecration", 3, 0, 0, c)
	got = await _blow(s, f, basic, w)
	ok(got.took > 0 and got.healed == 0 and int(w.get_status("consecration").turns) == 3, "§5: under Consecration a blow healed %d" % got.healed)
	# IT SAVES NOBODY from the blow that calls it.
	_lay(s, mg, 3)
	mg.hp = 1
	await s._resolve(f, basic, mg, "good")
	ok(mg.dead and mg.hp == 0, "§5: a killing blow left the Mage at %d" % mg.hp)
	await _done(s)


func _s6_falls_and_rises() -> void:
	print("\n§6 — he falls and rises, and the chip")
	var s := await _fight()
	var c := _hero(s, "cleric")
	var w := _hero(s, "warrior")
	var f: BattleUnit = _foes(s)[0]
	var basic: Ability = f.abilities[0]
	_lay(s, w, 0)
	await _cast(s, c, _held(c, "Heal"), w)
	var plain := "Renewal (%d turns left) Renewal: restores 5000 HP at the start of each turn (5%% of the caster's max health)."
	print("    the chip: %s" % _tip(w))
	ok(_tip(w).ends_with(plain % 3 + EARLY), "§6: while he stands the chip reads %s" % _tip(w))
	await _blow(s, f, basic, w)
	ok(_tip(w).ends_with(plain % 2 + EARLY), "§6: after an early heal the chip reads %s" % _tip(w))
	c.hp = 0
	c._die()
	ok(_tip(w).ends_with(plain % 2), "§6: with him down the chip reads %s" % _tip(w))
	var got := await _blow(s, f, basic, w)
	ok(got.took > 0 and got.healed == 0 and _turns(w) == 2, "§6: with him down a blow healed %d and left %d turns" % [got.healed, _turns(w)])
	c.revive(0.5)
	ok(_tip(w).ends_with(plain % 2 + EARLY), "§6: with him risen the chip reads %s" % _tip(w))
	got = await _blow(s, f, basic, w)
	ok(got.healed == TICK and _turns(w) == 1, "§6: with him risen a blow healed %d and left %d turns" % [got.healed, _turns(w)])
	# THE ATTACK THAT FELLS HIM calls nobody's.
	_lay(s, w, 3)
	c.hp = 1
	var hp0 := w.hp
	w.momentum_taken = 0
	await s._resolve(f, Ability.make({"display_name": "Sweep", "damage": 20, "aoe": true, "delay": 2.0}), w, "good")
	ok(c.dead and w.momentum_taken > 0 and w.hp == hp0 - w.momentum_taken and _turns(w) == 3, "§6: the area that felled him left the Warrior %d turns" % _turns(w))
	await _done(s)


func _s7_bloom_and_grace() -> void:
	print("\n§7 — Bloom")
	var s := await _fight()
	var c := _hero(s, "cleric")
	var w := _hero(s, "warrior")
	var mg := _hero(s, "mage")
	var f: BattleUnit = _foes(s)[0]
	for h in [w, mg]:
		_lay(s, h, 0)
		await _cast(s, c, _held(c, "Heal"), h)
	await _blow(s, f, f.abilities[0], w)
	for h in [w, mg]:
		h.hp = DEEP / 2
	await _cast(s, c, _corpus_ability("Bloom"), c)
	var one := w.hp - DEEP / 2
	var other := mg.hp - DEEP / 2
	print("    harvested %d after an early heal, %d without" % [one, other])
	ok(one == int(TICK * 2 * 1.5) and other == int(TICK * 3 * 1.5), "§7: Bloom healed %d after an early heal and %d without one" % [one, other])
	ok(not w.has_status("renewal") and not mg.has_status("renewal"), "§7: Bloom left a Renewal standing")
	await _done(s)


func _s8_no_mender() -> void:
	print("\n§8 — with no Mender; and with the starting kit")
	var cores: Array = [""]
	cores.append_array(Classes.class_engines("cleric").filter(func(p): return p != "mender"))
	for id in cores:
		var s := await _fight([Runes.engine_rune_id(String(id))] if id != "" else [])
		var c := _hero(s, "cleric")
		var w := _hero(s, "warrior")
		var f: BattleUnit = _foes(s)[0]
		_lay(s, w, 0)
		await _cast(s, c, _held(c, "Heal"), w)
		var none := not w.has_status("renewal") and w.hp > DEEP / 2
		_lay(s, w, 0)
		await _cast(s, c, _corpus_ability("Renewal"), w)
		var turns := _turns(w)
		w.hp = DEEP / 2
		var tip := _tip(w)
		var got := await _blow(s, f, f.abilities[0], w)
		ok(none and got.took > 0 and got.healed == 0 and turns >= 5 and _turns(w) == turns and tip.ends_with("(15% of the caster's max health)."),
			"§8: holding %s, Heal left a Renewal (%s), a blow healed %d and left %d of %d turns, the chip read %s" % [
				id if id != "" else "no core", not none, got.healed, _turns(w), turns, tip])
		await _done(s)
	# THE STARTING KIT ALONE: nothing drafted, his own Heal, an enemy's own attack.
	var s2 := await _fight()
	var c2 := _hero(s2, "cleric")
	print("    he opens with %s" % [c2.abilities.map(func(a): return a.display_name)])
	var mine: Array = c2.abilities.filter(func(a): return a.display_name == "Heal")
	ok(mine.size() == 1, "§8: his starting abilities hold %d Heals" % mine.size())
	var w2 := _hero(s2, "warrior")
	w2.hp = DEEP / 2
	await _cast(s2, c2, mine[0], w2)
	var res := await _blow(s2, _foes(s2)[0], (_foes(s2)[0] as BattleUnit).abilities[0], w2)
	ok(res.healed == TICK and _turns(w2) == 2, "§8: with the starting kit a blow healed %d and left %d turns" % [res.healed, _turns(w2)])
	await _done(s2)


func _s9_the_players_files() -> void:
	print("\n§9 — the player's files are as this gate found them")
	for p in _player:
		var was: Array = _player[p]
		var now_has := FileAccess.file_exists(p)
		ok(now_has == bool(was[0]), "§9: %s %s" % [p, "appeared" if now_has else "vanished"])
		# Asked of every file, present or not, so the count does not follow which files the lane's own user folder holds.
		ok(not (now_has and bool(was[0])) or FileAccess.get_file_as_bytes(p) == was[1], "§9: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
