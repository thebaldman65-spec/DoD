# feat/butcher-core — THE BUTCHER, THE WARRIOR'S BLEED CORE RUNE (`docs/reports/LY.md`), driven in real fights.
#
#   §1  THE CORE AND ITS TABLES: the rune, its words, its figures; dealt, dropped and shown beside the Warrior's others; it brings
#       no card and moves no stat; built on Bleed; the glossary's sentence.
#   §2  WHAT ADDS BLEED: every damaging hit of his abilities — his basic attack, each strike of several, each body of an area, a card with
#       its own handler, a free recast — on top of the card's own; and what does not: a counter, a miss, a hero's blow that is not his.
#   §3  THE WOUND HOLDS, whoever fills it, to 200; a hero's own does not.
#   §4  THE BASIC ATTACK OPENS IT: 20% from 100, 40% and the next turn at 200, a boss's turn only once Broken; the blow that fills
#       a wound does not open it; a counter opens none; one opening is one bleedout to everything that reads one.
#   §5  GUT RIP bleeds its target at once at any Bleed, and pays the full result at 200.
#   §6  THE WARRIOR FALLS AND RISES.
#   §7  WITH NO BUTCHER, Bleed is as it was, beside every other core the Warrior can hold.
#   §8  THE STARTING KIT fills a wound and opens it.
#   §9  THE CHIP: its words at each stage, and what the plate draws.
#   §10 THE BOT opens a wound with the basic attack.
#   §11 the player's files.
#
# What it cannot assert: whether the figures are right. They are the designer's starting values, and play reads them.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://ly_profile.json"
const SCRATCH_RELICS := "user://ly_relics.json"
# The Warrior's seat holds the Butcher alone, so no other core's Block, stance or meter is in the reading.
const PARTY := ["", "arcanist", "inquisitor", "sharpshooter"]
const DEEP := 100000

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_ly — the Butcher")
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
	await _s2_what_adds()
	await _s3_holds()
	await _s4_opens()
	await _s5_gut_rip()
	await _s6_falls_and_rises()
	await _s7_no_butcher()
	await _s8_starting_kit()
	await _s9_the_chip()
	await _s10_the_bot()
	_s11_the_players_files()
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


# A fight whose Warrior holds these cores, every body too deep to die, every die still.
func _fight(cores: Array = ["engine_butcher"], seats: Dictionary = {}, more: Dictionary = {}) -> Node:
	var party := {0: {"engines": cores.map(func(c): return _worn(String(c)))}}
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
	return s


func _deepen(u: BattleUnit) -> void:
	u.max_hp = DEEP
	u.hp = DEEP
	u.resists = {}


# One cast by the Warrior, paid for, on a rested enemy that this blow cannot Break.
func _cast(s: Node, w: BattleUnit, ab: Ability, f: BattleUnit, counter := false) -> void:
	w.resource = w.max_resource
	w.cooldowns.clear()
	for e in _foes(s):
		if not (e as BattleUnit).broken:
			(e as BattleUnit).pressure = 0
	await s._resolve(w, ab, f, "good", counter)


func _basic(s: Node, w: BattleUnit, f: BattleUnit, counter := false) -> void:
	await _cast(s, w, w.abilities[0], f, counter)


# An enemy with its wound laid by the game's own door, whole and unmarked.
func _wound(s: Node, f: BattleUnit, n: int) -> void:
	f.spend_wound()
	for id in ["blood_loss", "stunned"]:
		f.remove_status(id)
	f.hp = f.max_hp
	if n > 0:
		s._add_bleed_with_burst(f, n)


func _flat(words: String) -> String:
	return " ".join(words.split("\n"))


func _bled(s: Node) -> int:
	return _hero(s, "warrior").bleedouts_this_battle


# ── the sections ─────────────────────────────────────────────────────────────

func _s1_tables() -> void:
	print("\n§1 — the core and its tables")
	var rune := Runes.build("engine_butcher")
	ok(String(rune.get("name", "")) == "Rune of the Butcher (core)" and String(rune.get("engine", "")) == "butcher"
		and String(Runes.config("engine_butcher")["scope"]) == "class:warrior", "§1: the rune is %s" % [rune])
	ok(Runes.is_engine_rune("engine_butcher") and Runes.engine_rune_id("butcher") == "engine_butcher", "§1: it is no core rune")
	ok(Classes.BUTCHER_BLEED == 15 and Classes.WOUND_CAP == 200 and Classes.WOUND_CAP_PCT == 40,
		"§1: the figures are %d, %d and %d, the design's starting values are 15, 200 and 40" % [Classes.BUTCHER_BLEED,
			Classes.WOUND_CAP, Classes.WOUND_CAP_PCT])
	ok(_flat(Classes.engine_desc("butcher")) == "Butcher: each hit of the Warrior's abilities adds 15 Bleed. An enemy at 100 Bleed doesn't bleed out: its wounds hold, and climb to 200. The Warrior's basic attack opens them. At 200, the bleedout deals 40% of maximum health instead of 20%, and the enemy loses its next turn (a boss only once Broken).",
		"§1: the core's words are not the design's: %s" % _flat(Classes.engine_desc("butcher")))
	ok(Classes.resolve_figures(String(Glossary.entry("status_bleed").get("long", ""))).ends_with(
			" While a Warrior with the Butcher core stands, full wounds hold, climb to 200 and wait for his basic attack."),
		"§1: Bleed's glossary entry does not end on the Butcher's sentence")
	ok(Classes.engine_title("butcher") == "Butcher" and Classes.member_title({"key": "warrior", "class_core": "butcher",
		"engines": [_worn("engine_butcher")], "spec": ""}) == "Warrior · Butcher", "§1: a holder is titled %s" %
		Classes.member_title({"key": "warrior", "class_core": "butcher", "engines": [_worn("engine_butcher")], "spec": ""}))
	for ck in ["warrior", "mage", "cleric", "hunter"]:
		ok(Classes.class_engines(ck).has("butcher") == (ck == "warrior"), "§1: the %s's cores are %s" % [ck, Classes.class_engines(ck)])
	ok(Classes.class_engines("warrior").size() == 8, "§1: the Warrior has %d cores, not eight" % Classes.class_engines("warrior").size())
	var dealt := 0
	for sd in 60:
		seed(sd)
		var deal: Array = _run.deal_engines({"key": "warrior"})
		ok(deal.size() == 3, "§1: a Warrior was dealt %d cores" % deal.size())
		dealt += int(deal.has("engine_butcher"))
	print("    dealt in %d of 60 hands of three" % dealt)
	ok(dealt > 0 and dealt < 60, "§1: the Butcher was in %d of 60 hands" % dealt)
	ok(Classes.engine_enablers("butcher").is_empty() and Classes.engine_spec("butcher") == ""
		and (Runes.config("engine_butcher")["payload"] as Dictionary).is_empty() and not Classes.CORE_STATS.has("butcher"),
		"§1: the core brings a card or a stat")
	ok(Classes.engine_builds("butcher") == ["bleed"] and Classes.builds_of([], ["butcher"]) == ["bleed"]
		and (Classes.CLASS_ACCESS["warrior"]["lean"] as Array).has("bleed"), "§1: the core does not build Bleed for the Warrior")


func _s2_what_adds() -> void:
	print("\n§2 — what adds Bleed")
	var s := await _fight()
	var w := _hero(s, "warrior")
	var fs := _foes(s)
	var f: BattleUnit = fs[0]
	await _basic(s, w, f)
	ok(f.bleed_buildup == 15, "§2: his basic attack left %d Bleed" % f.bleed_buildup)
	# A CARD OF SEVERAL STRIKES, its own Bleed and the core's on each; the last strike of a card that rolls no Bleed.
	var ramp := _corpus_ability("Rampage")
	_wound(s, f, 0)
	await _cast(s, w, ramp, f)
	ok(ramp.multi_hits == 3 and f.bleed_buildup == 3 * (ramp.bleed_build + 15), "§2: Rampage left %d Bleed, its own %d a strike" % [
		f.bleed_buildup, ramp.bleed_build])
	# EVERY BODY OF AN AREA, and a chosen pair.
	var areas := 0
	for ab in Classes.ability_corpus():
		if areas > 0 or not ab.aoe or ab.damage <= 0 or ab.special != "" or ab.bleed_build > 0 \
				or not Classes.class_draft_pool("warrior").has(ab.display_name):
			continue
		areas += 1
		for e in fs:
			_wound(s, e, 0)
		await _cast(s, w, ab, f)
		print("    the area: %s, %s" % [ab.display_name, fs.map(func(e): return e.bleed_buildup)])
		ok(fs.all(func(e): return e.bleed_buildup == 15), "§2: %s left %s Bleed" % [ab.display_name,
			fs.map(func(e): return e.bleed_buildup)])
	if areas == 0:
		var sweep: Ability = w.abilities[0]
		sweep.aoe = true
		for e in fs:
			_wound(s, e, 0)
		await _basic(s, w, f)
		sweep.aoe = false
		print("    the area: no Warrior card strikes every enemy; his basic made one, %s" % [fs.map(func(e): return e.bleed_buildup)])
		ok(fs.size() == 3 and fs.all(func(e): return e.bleed_buildup == 15), "§2: an area left %s Bleed" % [fs.map(func(e): return e.bleed_buildup)])
	# A CARD WITH ITS OWN HANDLER is a hit too, and Guard Change's Break is none.
	var own := {"Shield Slam": 15, "Precision Strike": 30, "Feint": 15, "Guard Change": 0}  # two cuts from the Aggressive guard
	for nm in own:
		var sp := _corpus_ability(nm)
		w.stance = "aggressive"
		for e in fs:
			_wound(s, e, 0)
		await _cast(s, w, sp, f)
		var total: int = fs.reduce(func(a, e): return a + e.bleed_buildup, 0)
		ok(total == int(own[nm]), "§2: %s left %d Bleed" % [nm, total])
	# A FREE RECAST is his ability still: Rampage surging onward from a kill.
	for e in fs:
		_wound(s, e, 0)
	w.rampage_chains = 0
	f.hp = 1
	await _cast(s, w, ramp, f)
	var surged := _foes(s).filter(func(e): return e.bleed_buildup > 0)
	ok(f.dead and surged.size() == 1 and (surged[0] as BattleUnit).bleed_buildup == 3 * (ramp.bleed_build + 15),
		"§2: Rampage's recast left %s" % [_foes(s).map(func(e): return e.bleed_buildup)])
	await _done(s)
	# WHAT ADDS NONE: a counter, a miss, and every blow that is not the Warrior's own.
	s = await _fight()
	w = _hero(s, "warrior")
	f = _foes(s)[0]
	w.add_status("retaliate", "Retaliate", "Re", Color.WHITE, 3)
	var hp0 := f.hp
	await s._resolve(f, f.abilities[0], w, "good")
	ok(f.hp < hp0 and f.bleed_buildup == 0, "§2: his counter left %d Bleed (%d dealt)" % [f.bleed_buildup, hp0 - f.hp])
	w.remove_status("retaliate")
	w.no_cover = 0
	for m in [["blind", 3], ["dazed", 3], ["burn", 3]]:
		w.add_status(m[0], m[0], m[0], Color.WHITE, m[1])
	f.add_status("elusive", "Elusive", "El", Color.WHITE, 3)
	f.heat_haze = 50
	hp0 = f.hp
	await _basic(s, w, f)
	ok(f.hp == hp0 and f.bleed_buildup == 0, "§2: a miss left %d Bleed (%d dealt)" % [f.bleed_buildup, hp0 - f.hp])
	f.heat_haze = 0
	f.remove_status("elusive")
	for ck in ["mage", "cleric", "hunter"]:
		var h := _hero(s, ck)
		hp0 = f.hp
		h.resource = h.max_resource
		await s._resolve(h, h.abilities[0], f, "good")
		ok(f.hp < hp0 and f.bleed_buildup == 0, "§2: the %s's blow left %d Bleed (%d dealt)" % [ck, f.bleed_buildup, hp0 - f.hp])
	await _done(s)


func _s3_holds() -> void:
	print("\n§3 — the wound holds")
	var s := await _fight(["engine_butcher"], {3: {"engines": [_worn("engine_volley")]}})
	var w := _hero(s, "warrior")
	var f: BattleUnit = _foes(s)[0]
	_wound(s, f, 90)
	await _basic(s, w, f)
	ok(f.bleed_buildup == 105 and _bled(s) == 0 and not f.has_status("blood_loss"),
		"§3: his own blow past 100 left %d Bleed and %d bleedouts" % [f.bleed_buildup, _bled(s)])
	# THE HUNTER'S ARROWS (Volley's share of Bleed) and his companion's bite, each past 100 and then past the cap.
	var hn := _hero(s, "hunter")
	var had := f.bleed_buildup
	hn.resource = hn.max_resource
	await s._resolve(hn, hn.abilities[0], f, "good")
	ok(f.bleed_buildup > had and _bled(s) == 0, "§3: an arrow took a held wound from %d to %d (%d bleedouts)" % [had, f.bleed_buildup, _bled(s)])
	s._do_summon(hn, "canis", null, true)
	had = f.bleed_buildup
	await s._companion_strike(hn.beasts.back(), f, 1.0, false)
	ok(f.bleed_buildup > had and _bled(s) == 0, "§3: the wolf took a held wound from %d to %d (%d bleedouts)" % [had, f.bleed_buildup, _bled(s)])
	for _i in 12:
		s._add_bleed_with_burst(f, 35)
	ok(f.bleed_buildup == 200 and f.hp > 0 and _bled(s) == 0, "§3: a wound filled on and on holds %d (%d bleedouts)" % [f.bleed_buildup, _bled(s)])
	# IT IS THE ENEMIES': a hero's own meter bursts at 100 as it always did.
	var mg := _hero(s, "mage")
	s._add_bleed_with_burst(mg, 100)
	ok(mg.bleed_buildup == 0 and mg.hp == DEEP - DEEP / 5, "§3: a hero's Bleed at 100 left %d and took %d" % [mg.bleed_buildup, DEEP - mg.hp])
	await _done(s)


func _s4_opens() -> void:
	print("\n§4 — the basic attack opens it")
	var s := await _fight(["engine_butcher"], {0: {"runes": [_worn("slaughterhouse_rune")]}, 2: {"runes": [_worn("red_sacrament")]}})
	var w := _hero(s, "warrior")
	var cl := _hero(s, "cleric")
	var f: BattleUnit = _foes(s)[0]
	w.attack = 0  # what the bleedout takes is read clear of the blow
	# THE BLOW THAT FILLS IT DOES NOT OPEN IT.
	_wound(s, f, 85)
	await _basic(s, w, f)
	ok(f.bleed_buildup == 100 and _bled(s) == 0, "§4: the blow that filled the wound left %d Bleed and %d bleedouts" % [f.bleed_buildup, _bled(s)])
	# EACH STAGE, and nothing else his hand does.
	var n := 0
	for want in [[100, 20, false], [199, 20, false], [200, 40, true]]:
		_wound(s, f, int(want[0]))
		w.free_action_taken = false
		for h in s.get("heroes"):
			(h as BattleUnit).hp = DEEP / 2
		var debt: Ability = _corpus_ability("Blood Debt")
		s._apply_status(f, "blood_debt", -1, 25, 0, w)
		await _basic(s, w, f)
		n += 1
		var took := f.max_hp - f.hp
		print("    at %d: %d of %d, %s" % [int(want[0]), took, f.max_hp, f.statuses.map(func(x): return x.id)])
		ok(absi(took - f.max_hp * int(want[1]) / 100) <= 2, "§4: a wound at %d took %d of %d" % [int(want[0]), took, f.max_hp])
		ok(f.bleed_buildup == 0 and not f.has_status("bleed"), "§4: the opening at %d left %d Bleed" % [int(want[0]), f.bleed_buildup])
		ok(f.has_status("blood_loss") and f.has_status("stunned") == bool(want[2]) and f.status_stacks("stunned") <= 1,
			"§4: at %d the bleedout left %s" % [int(want[0]), f.statuses.map(func(x): return x.id)])
		ok(not bool(want[2]) or int(f.get_status("stunned").turns) == 1, "§4: the full wound takes %s turns" % f.get_status("stunned").get("turns", 0))
		# ONE OPENING IS ONE BLEEDOUT, to the tally, Slaughterhouse, Red Sacrament and Blood Debt.
		ok(_bled(s) == n, "§4: %d openings read as %d bleedouts" % [n, _bled(s)])
		ok(w.free_action_taken and debt != null, "§4: Slaughterhouse was not paid at %d" % int(want[0]))
		var mended := _hero(s, "mage").hp - DEEP / 2
		ok(cl.rune_red_sacrament > 0 and mended > 0 and mended <= DEEP * cl.rune_red_sacrament / 100 + 1,
			"§4: Red Sacrament mended the Mage %d at %d" % [mended, int(want[0])])
		ok(w.hp - DEEP / 2 >= DEEP / 4, "§4: Blood Debt and Red Sacrament gave the Warrior %d at %d" % [w.hp - DEEP / 2, int(want[0])])
	f.remove_status("blood_debt")
	# NO OTHER ABILITY OPENS ONE, and neither does a counter, which adds nothing either.
	_wound(s, f, 130)
	await _cast(s, w, _corpus_ability("Crushing Blow"), f)
	ok(f.bleed_buildup == 145 and _bled(s) == n, "§4: Crushing Blow on a held wound left %d Bleed and %d bleedouts" % [f.bleed_buildup, _bled(s) - n])
	w.add_status("retaliate", "Retaliate", "Re", Color.WHITE, 3)
	await s._resolve(f, f.abilities[0], w, "good")
	w.remove_status("retaliate")
	ok(f.bleed_buildup == 145 and _bled(s) == n, "§4: a counter on a held wound left %d Bleed and %d bleedouts" % [f.bleed_buildup, _bled(s) - n])
	# NOR A FREE COPY OF HIS BASIC, which nobody aimed; it is his ability's hit, and adds.
	await s._resolve(w, s._essence_copy(w.abilities[0]), f, "good", true)
	ok(f.bleed_buildup == 160 and _bled(s) == n, "§4: a free copy of his basic left %d Bleed and %d bleedouts" % [f.bleed_buildup, _bled(s) - n])
	await _done(s)
	# A BOSS: the 40% and the Blood Loss, and its turn only once it is Broken.
	s = await _fight(["engine_butcher"], {}, {"encounter": {"type": "boss", "theme": "Warband", "enemies": ["icewrought_titan", "raider"]}})
	w = _hero(s, "warrior")
	w.attack = 0
	var boss: BattleUnit = null
	for e in _foes(s):
		if (e as BattleUnit).is_boss:
			boss = e
	ok(boss != null, "§4: no boss was fielded")
	if boss == null:
		await _done(s)
		return
	for broken in [false, true]:
		if broken:
			boss.pressure = 0
			boss.take_hit(0, 100000)
		_wound(s, boss, 200)
		await _basic(s, w, boss)
		var took := boss.max_hp - boss.hp
		print("    a boss, Broken %s: %d of %d, %s" % [boss.broken, took, boss.max_hp, boss.statuses.map(func(x): return x.id)])
		ok(boss.broken == broken and absi(took - boss.max_hp * 40 / 100) <= 2 and boss.has_status("blood_loss") and boss.bleed_buildup == 0,
			"§4: a full wound on a boss (Broken %s) took %d of %d" % [boss.broken, took, boss.max_hp])
		ok(boss.has_status("stunned") == broken, "§4: a boss (Broken %s) lost its turn: %s" % [broken, boss.has_status("stunned")])
	await _done(s)


func _s5_gut_rip() -> void:
	print("\n§5 — Gut Rip")
	var rip := _corpus_ability("Gut Rip")
	for core in ["engine_butcher", "engine_avenger"]:
		var held: bool = core == "engine_butcher"
		var s := await _fight([core])
		var w := _hero(s, "warrior")
		var f: BattleUnit = _foes(s)[0]
		var got := {}
		for had in ([40, 150, 200] if held else [40, 90]):
			_wound(s, f, had)
			var n := _bled(s)
			await _cast(s, w, rip, f)
			var took := f.max_hp - f.hp
			var burst := f.max_hp * (40 if had == 200 else 20) / 100
			got[had] = took - burst
			print("    %s, Gut Rip at %d: %d, %d of it the bleedout's, %d Bleed after" % [core, had, took, burst, f.bleed_buildup])
			ok(_bled(s) == n + 1 and took > burst and f.has_status("blood_loss") and f.has_status("stunned") == (had == 200),
				"§5: Gut Rip at %d took %d, %d bleedouts, %s" % [had, took, _bled(s) - n, f.statuses.map(func(x): return x.id)])
			# ITS OWN DAMAGE IS A HIT: the core's Bleed starts the next wound, and without the core the meter is empty.
			ok(f.bleed_buildup == (15 if held else 0), "§5: Gut Rip at %d left %d Bleed" % [had, f.bleed_buildup])
		if held:
			# ITS DAMAGE COUNTS ALL THE BLEED CONSUMED: 200 against 40 is five times, within the damage roll.
			ok(absf(float(got[200]) / float(got[40]) - 5.0) < 1.2, "§5: Gut Rip's damage at 200 is %d against %d at 40" % [got[200], got[40]])
		await _done(s)


func _s6_falls_and_rises() -> void:
	print("\n§6 — he falls and rises")
	var s := await _fight()
	var w := _hero(s, "warrior")
	var fs := _foes(s)
	var a: BattleUnit = fs[0]
	var b: BattleUnit = fs[1]
	for f in [a, b]:
		_wound(s, f, 200)
	w.hp = 0
	w._die()
	ok(w.dead and a.bleed_buildup == 200 and a.hp == a.max_hp and _bled(s) == 0, "§6: his fall moved a held wound to %d (%d bleedouts)" % [
		a.bleed_buildup, _bled(s)])
	ok(_flat(String(a.get_status("bleed").desc)) == "Bleed buildup: 200/100. At 100 the target bleeds out for 20% of max HP (ignores armor).",
		"§6: with him down the chip reads %s" % _flat(String(a.get_status("bleed").desc)))
	s._add_bleed_with_burst(a, 5)
	ok(a.max_hp - a.hp == a.max_hp / 5 and a.bleed_buildup == 0 and a.has_status("blood_loss") and not a.has_status("stunned") and _bled(s) == 1,
		"§6: with him down the next Bleed took %d, left %d Bleed and %s" % [a.max_hp - a.hp, a.bleed_buildup, a.statuses.map(func(x): return x.id)])
	# REVIVED FIRST, THE OTHER HOLDS AGAIN, and his hand opens it in full.
	w.revive(0.5)
	s._add_bleed_with_burst(b, 5)
	ok(b.bleed_buildup == 200 and _bled(s) == 1 and String(b.get_status("bleed").desc).begins_with("Bleed buildup: 200/200."),
		"§6: revived, the wound stands at %d after more Bleed (%d bleedouts)" % [b.bleed_buildup, _bled(s)])
	w.attack = 0
	await _basic(s, w, b)
	ok(absi(b.max_hp - b.hp - b.max_hp * 40 / 100) <= 2 and b.has_status("stunned"), "§6: revived, his basic took %d" % (b.max_hp - b.hp))
	await _done(s)


func _s7_no_butcher() -> void:
	print("\n§7 — with no Butcher")
	var cores: Array = [""]
	cores.append_array(Classes.class_engines("warrior").filter(func(c): return c != "butcher"))
	for id in cores:
		var s := await _fight([Runes.engine_rune_id(String(id))] if id != "" else [])
		var w := _hero(s, "warrior")
		var f: BattleUnit = _foes(s)[0]
		await _basic(s, w, f)
		var plain := f.bleed_buildup
		_wound(s, f, 99)
		var desc := _flat(String(f.get_status("bleed").desc))
		s._add_bleed_with_burst(f, 1)
		ok(plain == 0 and desc == "Bleed buildup: 99/100. At 100 the target bleeds out for 20% of max HP (ignores armor)."
				and f.bleed_buildup == 0 and f.max_hp - f.hp == f.max_hp / 5 and f.has_status("blood_loss")
				and not f.has_status("stunned") and _bled(s) == 1,
			"§7: holding %s, a blow left %d Bleed, the chip read %s, and 100 took %d with %s" % [id if id != "" else "no core", plain, desc,
				f.max_hp - f.hp, f.statuses.map(func(x): return x.id)])
		await _done(s)


func _s8_starting_kit() -> void:
	print("\n§8 — the starting kit")
	var s := await _fight()
	var w := _hero(s, "warrior")
	var f: BattleUnit = _foes(s)[0]
	print("    he opens with %s" % [w.abilities.map(func(a): return a.display_name)])
	var casts := 0
	while f.bleed_buildup < 100 and casts < 20:
		await _cast(s, w, w.abilities[casts % w.abilities.size()], f)
		casts += 1
	ok(f.bleed_buildup >= 100 and _bled(s) == 0, "§8: %d casts of his starting abilities left %d Bleed" % [casts, f.bleed_buildup])
	await _basic(s, w, f)
	print("    filled in %d casts, opened by his basic" % casts)
	ok(_bled(s) == 1 and f.bleed_buildup == 0, "§8: his basic left %d Bleed and %d bleedouts" % [f.bleed_buildup, _bled(s)])
	await _done(s)


# The Bleed chip as the plate draws it: its hover, its letters, its colour, and whether the meter's icon stands over them.
func _drawn(f: BattleUnit) -> Dictionary:
	var kids: Array = (f.get("_chips_root") as Node).get_children().filter(func(c): return not c.is_queued_for_deletion())
	for i in kids.size():
		if kids[i] is ColorRect and String((kids[i] as ColorRect).tooltip_text).begins_with("Bleed\n"):
			var icon := false
			for c in (kids[i] as Node).get_children():
				icon = icon or c is TextureRect
			var letters := ""
			for j in range(i + 1, kids.size()):
				if kids[j] is Label:
					letters = (kids[j] as Label).text
					break
			return {"tip": String((kids[i] as ColorRect).tooltip_text), "color": (kids[i] as ColorRect).color, "icon": icon, "letters": letters}
	return {}


func _s9_the_chip() -> void:
	print("\n§9 — the chip")
	var s := await _fight()
	var f: BattleUnit = _foes(s)[0]
	var seen: Array = []
	for want in [[60, "Bleed buildup: 60/200. At 100 the wounds hold until the Warrior's basic attack opens them."],
			[100, "Bleed buildup: 100/200. The Warrior's basic attack opens the wounds: 20% of maximum health."],
			[199, "Bleed buildup: 199/200. The Warrior's basic attack opens the wounds: 20% of maximum health."],
			[200, "Bleed buildup: 200/200. The Warrior's basic attack opens the wounds: 40% of maximum health, and the enemy loses its next turn (a boss only once Broken)."]]:
		_wound(s, f, int(want[0]))
		var d := _drawn(f)
		seen.append(d.get("color"))
		ok(_flat(String(d.get("tip", ""))) == "Bleed " + String(want[1]), "§9: at %d the plate hovers %s" % [int(want[0]), d])
		# A HELD WOUND IS READ AT A GLANCE: its number and its colour, where the meter's icon would hide both.
		ok(int(want[0]) < 100 or (not bool(d.get("icon", true)) and String(d.get("letters", "")) == "Bl%d" % int(want[0])),
			"§9: at %d the plate draws %s" % [int(want[0]), d])
	ok(seen[0] != seen[1] and seen[1] == seen[2] and seen[2] != seen[3], "§9: the stages are coloured %s" % [seen])
	await _done(s)


func _s10_the_bot() -> void:
	print("\n§10 — the bot")
	var s := await _fight()
	var w := _hero(s, "warrior")
	var fs := _foes(s)
	w.resource = w.max_resource
	_wound(s, fs[0], 99)
	var pick: Array = s._bot_butcher_pick(w)
	ok(pick.is_empty(), "§10: the bot opens a wound that is not full: %s" % [pick])
	_wound(s, fs[1], 120)
	_wound(s, fs[2], 160)
	pick = s._autoplay_pick(w)
	ok(pick.size() == 2 and pick[0] == w.abilities[0] and pick[1] == fs[2], "§10: with wounds at 99, 120 and 160 the bot picks %s" % [pick])
	for h in s.get("heroes"):
		if h != w:
			ok((s._bot_butcher_pick(h) as Array).is_empty(), "§10: the %s's bot opens the Butcher's wounds" % (h as BattleUnit).hero_key)
	await s._resolve(w, pick[0], pick[1], "good")
	pick = s._autoplay_pick(w)
	ok(_bled(s) == 1 and pick[1] == fs[1], "§10: after the first the bot picks %s (%d bleedouts)" % [pick, _bled(s)])
	await _done(s)


func _s11_the_players_files() -> void:
	print("\n§11 — the player's files are as this gate found them")
	for p in _player:
		var was: Array = _player[p]
		var now_has := FileAccess.file_exists(p)
		ok(now_has == bool(was[0]), "§11: %s %s" % [p, "appeared" if now_has else "vanished"])
		# Asked of every file, present or not, so the count does not follow which files the lane's own user folder holds.
		ok(not (now_has and bool(was[0])) or FileAccess.get_file_as_bytes(p) == was[1], "§11: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
