# BATCH KY — FOXGLOVE, THE FOURTH CONJUNCTION: POISON + MOCKED, AND THE VENOM BUILDS (the designer's *Venom builds*, the design
# pass of 3 December; HU's re-cut of HS §4's Contagion, whose Bleed is a meter).
#
# What this gate asserts, section by section (`docs/reports/KY.md` has the working):
#
#   §1  THE DATA: the table holds Rupture, Seize, Marrowfire and Foxglove, in that order; Foxglove is Poison and Mocked; its row
#       is its own (its chip `Fx`, no tag beside it, case set aside, every line inside the ceiling); it is an affliction; its half
#       adds one Poison stack a maker's turn (`TICK_GROW`) and nothing else; the glossary has it and the conjunctions entry names
#       four (five since KZ); Contagion's old id holds no row (its re-cut took Foxglove's name); nothing live writes
#       `slow_acting`, whose Poison is `sticky` and would wear Perfected Toxin's words after a stack.
#   §2  IT FORMS, in either order, at the status door: one chip, second degree, both ingredients present, the Poison one stack and
#       the taunt still naming its taunter — and the enemy still aims at him, and a Blood in the Water body's chip says its
#       warband ignores the taunt; the log and the readout say it formed; a Warrior's
#       Mocking Blow cast on a poisoned body makes it, and a Hunter's Snare Trap sprung on a mocked one (the designer's option
#       text names both); no script writes a Poison or a Mocked around the door.
#   §3  THE VENOM BUILDS: on the turn of the hero who made it the Poison gains a stack, then another, its clock standing as it
#       was each time (KY's reading: the stack only); another hero's turn adds nothing; the bearer's own pass adds nothing while its maker
#       stands, and its tick bites by every stack; the readout books each stack and the fight line carries them; the chip shows
#       the count; a permanent Poison stays permanent, worded at its count; the Hunter's Poison completing it makes the Hunter
#       its maker; a Poison consumed leaves the Mocked naming its taunter, and a Mocked run out leaves the Poison at its stacks.
#   §4  NO MAKER STANDING: a Foxglove no hero made grows on its bearer's own pass, after its Poison ticks — never on the pass its
#       fresh Poison skips — and one whose maker has fallen; no enemy lays a Mocked, so none stands on a hero.
#   §5  NOT HARD CONTROL: a boss and a Broken body gain a stack like any other.
#   §6  ONE INGREDIENT, ONE CONJUNCTION: a Foxglove stands beside a Rupture and beside a Marrowfire, each on one body, each its
#       own chip, and its maker's turn pays the Foxglove and the Marrowfire on one body each its own half; a Poison laid again
#       inside it stacks there and makes no second.
#   §7  THE DRAFT LABEL: Mocking Blow and Snare Trap name Foxglove's recipe, Explosive Shot (a Poison by its field) too; no other name the game
#       holds is Foxglove, and its near-misses are the set KY named (BR §1's sweep).
#   §8  THE RECORD: master.html, docs/design-rules.md's conjunction block and the state's Conjunctions bullet say Foxglove is
#       built; the rule's block, since KZ, that Reckoning is built too.
#   §9  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a Poison that grows while its body is held under a taunt
# is worth the two cards — the design's, and balancing waits until the core systems are in — or how often a party assembles one;
# the designer's play is the instrument (HS §4's rule). The Snare Trap's spring is driven through `_snare_spring`, the function
# KY moved it into from `_run_battle` (which cannot be driven headlessly), at the site the enemy's turn calls it from.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const PARTY := ["berserker", "pyromancer", "holy", "mystic"]
const SCRATCH_PROFILE := "user://ky_profile.json"
const SCRATCH_RELICS := "user://ky_relics.json"
# THE DESIGN's STACK, held here as the ruling (*the Poison gains one stack*): one stack a maker's turn.
const DESIGN_STACKS := 1
# Contagion's re-cut was built under Foxglove's name, so its old id is checked apart (`RETIRED_ID`): a row under it would be the
# re-cut built twice. BATCH KZ — Reckoning is built (Ruin + Stunned), so nothing stays designed and the list is empty.
const STILL_DESIGNED := []
const RETIRED_ID := "contagion"
const CEILING := 44
# §7 — the name's own rows, and the near-misses KY's sweep named (BR §1; `docs/reports/KY.md`).
const OWN_NAMES := ["glossary:Foxglove", "glossary id:status_foxglove", "status:Foxglove", "status id:foxglove"]
const NEAR_MISSES := []

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH KY — FOXGLOVE: POISON + MOCKED, AND THE VENOM BUILDS")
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
	await _s3_the_venom_builds()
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


# The top-level ids standing on a body, in order — one per chip.
func _ids(u: BattleUnit) -> Array:
	var out: Array = []
	for s in u.statuses:
		out.append(String(s.id))
	return out


# A clean body: no status, unbroken, no nature resist (so a tick reads as laid), too big to fall.
func _clean(u: BattleUnit) -> void:
	u.statuses = []
	u.broken = false
	u.broken_pending = false
	u.pressure = 0
	u.resists["nature"] = 0.0
	u.max_hp = maxi(u.max_hp, 100000)
	u.hp = u.max_hp
	u._refresh_chips()


# A Poison through the door every hero's Poison takes (`_apply_poison`, the Snare Trap's spring among them), or an enemy's
# through the status door with a tick of its own; a Mocked as Mocking Blow lays one — the taunter's seat its power.
func _poison(scene: Node, target: BattleUnit, src: BattleUnit, turns := 5) -> void:
	if src != null and src.is_hero:
		scene.call("_apply_poison", src, target, turns)
	else:
		scene.call("_apply_status", target, "poison", turns, 0, int(scene.call("_dot_tick", "poison", src)) if src != null else 3, src)


func _mock(scene: Node, target: BattleUnit, war: BattleUnit, turns := 4) -> void:
	scene.call("_apply_status", target, "mocked", turns, (scene.get("heroes") as Array).find(war), 0, war)


func _log_text(scene: Node) -> String:
	return String((scene.get("history") as RichTextLabel).get_parsed_text())


func _readout(scene: Node) -> RefCounted:
	var ro: RefCounted = load("res://scripts/readout.gd").new()
	ro.call("begin", _run, scene, scene.get("heroes"), false)
	scene.set("_readout", ro)
	return ro


func _pturns(u: BattleUnit) -> int:
	return int(u.get_status("poison").get("turns", 0))


# ── §1 — THE DATA ────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the table, the row, the chip, the half, the glossary")
	var consts: Dictionary = (load("res://scripts/battle.gd") as Script).get_script_constant_map()
	var conj: Dictionary = consts.get("CONJUNCTIONS", {})
	var info: Dictionary = consts.get("STATUS_INFO", {})
	print("    the table: %s" % [conj])
	# BATCH KZ — Reckoning is the fifth row, after Foxglove: the four are still first to fourth, in that order.
	ok(conj.keys().slice(0, 4) == ["rupture", "seize", "marrowfire", "foxglove"],
		"§1: the table is not Rupture, Seize, Marrowfire, then Foxglove: %s" % [conj.keys()])
	var fx: Array = conj.get("foxglove", [])
	ok(fx.size() == 2 and fx.has("poison") and fx.has("mocked"), "§1: Foxglove is not Poison and Mocked: %s" % [fx])
	var row: Array = info.get("foxglove", [])
	ok(row.size() >= 4 and String(row[0]) == "Foxglove" and String(row[1]) == "Fx",
		"§1: Foxglove's row is not its name and its chip Fx: %s" % [row.slice(0, 2)])
	var same: Array = []
	for sid in info:
		if String(info[sid][1]).to_lower() == "fx" and String(sid) != "foxglove":
			same.append(sid)
	ok(same.is_empty(), "§1: another status wears Foxglove's tag, case set aside: %s" % [same])
	var long: Array = []
	for ln in String(row[3] if row.size() >= 4 else "").split("\n"):
		if String(ln).length() > CEILING:
			long.append(ln)
	ok(row.size() >= 4 and long.is_empty(), "§1: a line of Foxglove's row runs past %d: %s" % [CEILING, long])
	ok((BattleUnit.DEBUFF_IDS as Array).has("foxglove"), "§1: Foxglove is not an affliction (`DEBUFF_IDS`)")
	var grow: Dictionary = consts.get("TICK_GROW", {})
	ok(grow == {"foxglove": DESIGN_STACKS}, "§1: Foxglove's half is not %d stack a maker's turn: %s" % [DESIGN_STACKS, grow])
	ok(not (consts.get("TICK_BREAK", {}) as Dictionary).has("foxglove") and not (consts.get("TICK_DEEPEN", {}) as Dictionary).has("foxglove")
		and not (consts.get("FORM_LAYS", {}) as Dictionary).has("foxglove"),
		"§1: Foxglove also deals Break, deepens a Sunder or lays a status as it forms")
	var bat := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var unit := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	ok(bat.contains("if TICK_GROW.has(String(comp.id)):") and bat.contains("_dot_tick_rider(body, u, \"poison\")")
		and bat.contains("_dot_tick_rider(u, null, \"poison\")"),
		"§1: Foxglove's half has no dealer in `_dot_tick_rider`, or the maker's walk or the bearer's pass passes it by")
	# ONE WRITER OF A POISON's ORDINARY WORDS: the door's re-application and Foxglove's stack both call it.
	ok(unit.count("s.short = \"P%d\"") == 1 and unit.count("_poison_words(s)") == 1 and unit.count("_poison_words(s, not bool(s.get(\"sticky\", false)))") == 1,
		"§1: a Poison's ordinary words are written in more than one place in unit.gd")
	# NOTHING LIVE WRITES `slow_acting`, AND THIS SAYS SO UNTIL SOMETHING DOES. A Slow Acting Poison is `sticky` too, and
	# `poison_grow` and the rider read `sticky` as Perfected Toxin's words: a Slow Acting Poison with a clock would wear them after
	# a stack. A latent defect that needs a writer reds when the writer appears, and the first writer owes those two reads the
	# clock (`turns < 0`, as the rise's own caller asks). The gates that set the field on a fixture are not live, and not read.
	var sa_seen: Array = []
	for f in DirAccess.get_files_at("res://scripts"):
		if not String(f).ends_with(".gd"):
			continue
		var at := 0
		for l in preload("res://battle_source.gd").get_file_as_string("res://scripts/" + f).split("\n"):
			at += 1
			var cut := String(l).split("#")[0]
			if cut.contains("slow_acting") and not cut.begins_with("var slow_acting") and not cut.contains("if src.slow_acting > 0:"):
				sa_seen.append("%s %d" % [f, at])
	for f in DirAccess.get_files_at("res://data"):
		if preload("res://battle_source.gd").get_file_as_string("res://data/" + f).contains("slow_acting"):
			sa_seen.append("data/" + f)
	print("    `slow_acting` beyond its declaration and the Poison door's two reads: %s" % [sa_seen])
	ok(sa_seen.is_empty(), "§1: something live names `slow_acting` beyond its declaration and the Poison door's two reads — a Slow Acting Poison is `sticky`, and `poison_grow` and the rider word a sticky one as Perfected Toxin's: %s" % [sa_seen])
	ok(Glossary.entry("status_foxglove").size() > 0 and String(Glossary.entry("status_foxglove").get("term", "")) == "Foxglove",
		"§1: the glossary has no Foxglove at the id its chip reads")
	var cj := String(Glossary.entry("conjunctions").get("long", ""))
	# BATCH KZ — the entry names five since Reckoning; it still names Foxglove.
	ok(cj.contains("ARE KNOWN SO FAR") and cj.contains("Foxglove, Poison and Mocked"),
		"§1: the conjunctions entry does not name Foxglove among those known")
	var built: Array = []
	for cid in STILL_DESIGNED:
		if info.has(cid) or conj.has(cid):
			built.append(cid)
	print("    the still designed: %s, unbuilt; the retired id %s: %s" % [STILL_DESIGNED, RETIRED_ID,
		"a row" if (info.has(RETIRED_ID) or conj.has(RETIRED_ID)) else "no row"])
	ok(built.is_empty(), "§1: a conjunction still designed carries a row: %s" % [built])
	ok(not info.has(RETIRED_ID) and not conj.has(RETIRED_ID),
		"§1: Contagion's old id carries a row — its re-cut is built as Foxglove, so that is the re-cut built twice")


# ── §2 — IT FORMS ────────────────────────────────────────────────────────────

func _s2_forms() -> void:
	print("\n§2 — Poison and Mocked meeting on one body make a Foxglove, and the taunt inside still binds")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var hunt := _hero_key(scene, "hunter")
	ok(war != null and hunt != null and foes.size() >= 3, "§2: the board has no Warrior and Hunter and three foes")
	if war == null or hunt == null or foes.size() < 3:
		await _done(scene)
		return
	var ro := _readout(scene)
	var fname := String(scene.STATUS_INFO["foxglove"][0])
	var war_seat := (scene.get("heroes") as Array).find(war)
	for order in [["poison", "mocked"], ["mocked", "poison"]]:
		var e: BattleUnit = foes[0] if order[0] == "poison" else foes[1]
		_clean(e)
		var from := _log_text(scene).length()
		if order[0] == "poison":
			_poison(scene, e, hunt)
		else:
			_mock(scene, e, war)
		ok(e.composition_of(String(order[0])).is_empty(), "§2 (%s first): one ingredient alone made something" % order[0])
		if order[1] == "poison":
			_poison(scene, e, hunt)
		else:
			_mock(scene, e, war)
		var comp: Dictionary = e.composition_of("poison")
		var second: BattleUnit = war if order[1] == "mocked" else hunt
		print("    %s then %s on %s: %s; Poison x%d, Mocked on seat %d" % [order[0], order[1], e.unit_name, _ids(e),
			e.status_stacks("poison"), e.status_power("mocked")])
		ok(String(comp.get("id", "")) == "foxglove" and _ids(e).count("foxglove") == 1 and not _ids(e).has("poison")
			and not _ids(e).has("mocked"), "§2 (%s first): the two did not become one Foxglove chip: %s" % [order[0], _ids(e)])
		ok(BattleUnit.tier_of(comp) == 2 and e.has_status("poison") and e.has_status("mocked") and e.status_stacks("poison") == 1,
			"§2 (%s first): the Foxglove is not second degree with both ingredients present, the Poison one stack" % order[0])
		ok(e.status_power("mocked") == war_seat, "§2 (%s first): the taunt inside no longer names its taunter's seat (%d, want %d)" % [
			order[0], e.status_power("mocked"), war_seat])
		ok(String(comp.get("src_name", "")) == second.unit_name, "§2 (%s first): its maker is not %s, who completed it: %s" % [
			order[0], second.unit_name, comp.get("src_name", "")])
		ok(_log_text(scene).substr(from).contains("%s forms on %s" % [fname, e.unit_name]),
			"§2 (%s first): the log does not say the Foxglove formed" % order[0])
		# THE TAUNT STILL BINDS: the enemy's own choice, which reads the Mocked through the status lookup that finds a part.
		var act: Dictionary = scene.call("_choose_enemy_action", e)
		print("    %s's choice under its Foxglove: %s at %s" % [e.unit_name,
			(act.get("ability") as Ability).display_name if act.get("ability") != null else "nothing",
			(act.get("target") as BattleUnit).unit_name if act.get("target") is BattleUnit else "nobody"])
		ok(act.get("target") == war, "§2 (%s first): the taunted body does not aim at its taunter under its Foxglove" % order[0])
	var rows: Array = (ro.get("_conj") as Array).filter(func(r): return String(r.get("id", "")) == "foxglove")
	ok(rows.size() == 2, "§2: the readout did not book both Foxgloves: %s" % [rows])
	# A BLOOD IN THE WATER BODY (the Rage Company warband ignores taunts, KN): its Mocked's own words say so, and inside a
	# Foxglove its chip line does too — so the chip never promises a pull the combo refuses (the blocks' reader's M1).
	var combo_was = scene.get("_kj_combo")
	scene.set("_kj_combo", "Rage Company")
	var e5: BattleUnit = foes[2]
	_clean(e5)
	_poison(scene, e5, hunt)
	_mock(scene, e5, war)
	scene.set("_kj_combo", combo_was)
	var d5 := String(e5.composition_of("poison").get("desc", ""))
	print("    a Rage Company body's Foxglove chip: %s" % d5.replace("\n", " | "))
	ok(String(e5.composition_of("poison").get("id", "")) == "foxglove" and d5.contains("Mocked, ignored by its warband:"),
		"§2: a Blood in the Water body's Foxglove chip does not say its warband ignores the taunt: %s" % d5)
	_clean(e5)
	var rider := String(scene.call("_conjunction_rider", "foxglove"))
	ok(rider.contains("Adds a stack to its Poison") and rider.contains("hero who made it"),
		"§2: the chip's line does not say the half and its maker: %s" % rider)
	# THE CARD THE DESIGN NAMED: a Warrior's Mocking Blow, cast on a body the Hunter poisoned, makes it — its maker the Warrior.
	var e3: BattleUnit = foes[2]
	_clean(e3)
	_poison(scene, e3, hunt)
	var mb: Ability = scene.call("_find_ability", war, "Mocking Blow")
	ok(mb != null, "§2: the Warrior holds no Mocking Blow")
	if mb != null:
		war.resource = 9999
		war.cooldowns.clear()
		await scene._resolve(war, mb, e3, "good")
		Engine.time_scale = 50.0
		var c3: Dictionary = e3.composition_of("poison")
		print("    Mocking Blow on a poisoned %s: %s, its maker %s" % [e3.unit_name, _ids(e3), c3.get("src_name", "")])
		ok(String(c3.get("id", "")) == "foxglove" and String(c3.get("src_name", "")) == war.unit_name,
			"§2: Mocking Blow cast on a poisoned body did not make a Foxglove, its maker the Warrior: %s" % [_ids(e3)])
	# AND THE OTHER CARD IT NAMED: every Hunter's Snare Trap, cast on a body the Warrior mocked — its spring, at the body's next
	# turn start, lays the Poison (`battle._snare_spring`), so the Foxglove forms there with the Hunter its maker.
	var e4: BattleUnit = foes[0]
	_clean(e4)
	_mock(scene, e4, war)
	var st: Ability = scene.call("_find_ability", hunt, "Snare Trap")
	ok(st != null, "§2: the Hunter holds no Snare Trap")
	if st != null:
		hunt.resource = 9999
		hunt.cooldowns.clear()
		await scene._resolve(hunt, st, e4, "good")
		Engine.time_scale = 50.0
		var set_ok := e4.has_status("snared") and e4.composition_of("mocked").is_empty()
		scene.call("_snare_spring", e4)
		var c4: Dictionary = e4.composition_of("poison")
		print("    Snare Trap on a mocked %s, sprung: %s, its maker %s" % [e4.unit_name, _ids(e4), c4.get("src_name", "")])
		ok(set_ok, "§2: Snare Trap set no snare on the mocked body, or made something before it sprang: %s" % [_ids(e4)])
		ok(String(c4.get("id", "")) == "foxglove" and String(c4.get("src_name", "")) == hunt.unit_name and not e4.has_status("snared"),
			"§2: a Snare Trap sprung on a mocked body did not make a Foxglove, its maker the Hunter: %s" % [_ids(e4)])
	# EVERY ROUTE A POISON OR A MOCKED TAKES HOLD BY GOES THROUGH THE DOOR (the Burn's, the Chill's, the Cripple's and the
	# Sunder's rule, widened at KY): no script writes either with `add_status` by name, or builds its entry by hand.
	var around: Array = []
	var read_n := 0
	for f in DirAccess.get_files_at("res://scripts"):
		if not String(f).ends_with(".gd"):
			continue
		read_n += 1
		for ln2 in preload("res://battle_source.gd").get_file_as_string("res://scripts/" + f).split("\n"):
			var code := String(ln2).split("#")[0]
			for sid in ["poison", "mocked"]:
				if code.contains("add_status(\"%s\"" % sid) or code.contains("add_status('%s'" % sid) \
						or code.contains("\"id\": \"%s\", \"label\"" % sid):
					around.append("%s: %s" % [f, code.strip_edges()])
	print("    CHECKED %d scripts for a Poison or a Mocked written around the door: %d found" % [read_n, around.size()])
	ok(read_n >= 10 and around.is_empty(), "§2: a Poison or a Mocked is written around the status door: %s" % [around])
	await _done(scene)


# ── §3 — THE VENOM BUILDS ────────────────────────────────────────────────────

func _s3_the_venom_builds() -> void:
	print("\n§3 — on its maker's turn the Poison gains a stack, its clock standing as it was")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var hunt := _hero_key(scene, "hunter")
	var ro := _readout(scene)
	var fname := String(scene.STATUS_INFO["foxglove"][0])
	var e: BattleUnit = foes[0]
	_clean(e)
	_poison(scene, e, hunt, 6)
	_mock(scene, e, war, 9)
	ok(String(e.composition_of("poison").get("id", "")) == "foxglove", "§3: the board made no Foxglove")
	var left := 2
	# Another hero's turn adds nothing: the Warrior made it (his Mocked completed it).
	scene.call("_conj_maker_tick", hunt)
	ok(e.status_stacks("poison") == 1, "§3: the turn of a hero who did not make it added a stack (x%d)" % e.status_stacks("poison"))
	# The bearer's own passes, its maker standing: the fresh Poison skips its first tick, then ticks; the half waits for the maker.
	await scene._dot_pass(e)
	await scene._dot_pass(e)
	ok(e.status_stacks("poison") == 1, "§3: the bearer's own pass added a stack while its maker stands (x%d)" % e.status_stacks("poison"))
	var seen: Array = []
	for step in 2:
		e.get_status("poison")["turns"] = left
		e._refresh_chips()
		var from := _log_text(scene).length()
		scene.call("_conj_maker_tick", war)
		var log_now := _log_text(scene).substr(from)
		var st := e.status_stacks("poison")
		seen.append([st, _pturns(e)])
		ok(st == 1 + DESIGN_STACKS * (step + 1) and _pturns(e) == left,
			"§3: the maker's turn %d did not add a stack and leave the clock where it stood, %d (x%d, %d turns)" % [step + 1, left, st, _pturns(e)])
		ok(log_now.contains("%s's %s — the Poison gains a stack: x%d → x%d, %s left (on %s's turn)" % [e.unit_name,
			fname, st - DESIGN_STACKS, st, BattleUnit.turns_words(left), war.unit_name]),
			"§3: the log does not say the Poison gained a stack on turn %d" % (step + 1))
	print("    stacks and clock after each of the maker's turns: %s (the clock set to %d before each)" % [seen, left])
	ok(String(e.composition_of("poison").get("id", "")) == "foxglove" and e.has_status("mocked"),
		"§3: the stack ended the Foxglove or its Mocked")
	var row: Array = (ro.get("_conj") as Array).filter(func(r): return String(r.get("id", "")) == "foxglove")
	ok(not row.is_empty() and int(row[-1].get("grew", -1)) == 2 and int(row[-1].get("ticks", -1)) == 2,
		"§3: the readout's row did not book two stacks over two ticks: %s" % [row])
	var fl: Dictionary = ro.call("_fight_line", 1, false, false, "", [])
	var fl_fx: Array = (fl.get("conjunctions", []) as Array).filter(func(r): return String(r.get("name", "")) == fname)
	ok(not fl_fx.is_empty() and int(fl_fx[-1].get("grew", -1)) == 2, "§3: the readout's fight line does not carry the stacks: %s" % [fl_fx])
	# THE CHIP SHOWS THE COUNT: the Poison's own counter and the Foxglove's line for it.
	var st3 := e.status_stacks("poison")
	var desc := String(e.composition_of("poison").get("desc", ""))
	# BATCH LV — the line says what the Poison does and then its turns, wrapped to the hover's width: read with its breaks closed.
	var flat3 := " ".join(desc.split("\n")).replace("   ", " ")
	ok(String(e.get_status("poison").get("short", "")) == "P%d" % st3
		and flat3.contains("Poison x%d: Takes %d nature damage" % [st3, st3 * int(e.get_status("poison").get("tick", 0))])
		and flat3.contains("refresh the timer, %s" % BattleUnit.turns_words(left)), "§3: the chip does not show the Poison at x%d: %s" % [st3, desc])
	# EVERY STACK BITES: the bearer's next tick is the snapshot times the stacks.
	var tick := int(e.get_status("poison").get("tick", 0))
	var hp0 := e.hp
	await scene._dot_pass(e)
	print("    the tick after the stacks: %d (a stack %d, x%d)" % [hp0 - e.hp, tick, st3])
	ok(tick > 0 and hp0 - e.hp == tick * st3, "§3: the bearer's tick did not bite by every stack (%d, want %d)" % [hp0 - e.hp, tick * st3])
	# A PERMANENT POISON STAYS PERMANENT: a stack on a battle-long Poison leaves it battle-long, and the log says so.
	var e2: BattleUnit = foes[1]
	_clean(e2)
	_poison(scene, e2, null, -1)
	_mock(scene, e2, war, 9)
	var from2 := _log_text(scene).length()
	scene.call("_conj_maker_tick", war)
	print("    a battle-long Poison after the maker's turn: x%d, %d turns" % [e2.status_stacks("poison"), _pturns(e2)])
	ok(e2.status_stacks("poison") == 1 + DESIGN_STACKS and _pturns(e2) < 0 and _log_text(scene).substr(from2).contains(", battle-long"),
		"§3: a stack on a battle-long Poison made it run out, or the log does not say battle-long (x%d, %d)" % [
			e2.status_stacks("poison"), _pturns(e2)])
	# ITS WORDS FOLLOW ITS COUNT (the new text's reader's M1): a battle-long Poison no Perfected Toxin owns is worded at its new
	# stacks, as the door's re-application words it; one Perfected Toxin owns (`sticky`) wears that writer's words at its new stacks.
	var ps2: Dictionary = e2.get_status("poison")
	var bite2 := int(ps2.get("tick", 0)) * e2.status_stacks("poison")
	ok(String(ps2.get("desc", "")).contains("Takes %d nature damage" % bite2),
		"§3: a battle-long Poison's words did not follow its count after a stack (want %d): %s" % [bite2, ps2.get("desc", "")])
	ps2["sticky"] = true
	scene.call("_conj_maker_tick", war)
	var bite3 := int(ps2.get("tick", 0)) * e2.status_stacks("poison")
	print("    a Perfected Toxin Poison after the maker's turn: x%d, its words: %s" % [e2.status_stacks("poison"),
		String(ps2.get("desc", "")).replace("\n", " ")])
	ok(e2.status_stacks("poison") == 1 + 2 * DESIGN_STACKS and String(ps2.get("desc", "")).begins_with("Perfected Toxin: %d nature" % bite3)
		and String(ps2.get("short", "")) == "P%d" % e2.status_stacks("poison"),
		"§3: a Perfected Toxin Poison's words did not follow its count after a stack (want %d): %s" % [bite3, ps2.get("desc", "")])
	# THE OTHER MAKER: the Hunter's Poison completing it makes the Hunter its maker — his turn adds, the Warrior's does not.
	var e3: BattleUnit = foes[2]
	_clean(e3)
	_mock(scene, e3, war, 9)
	_poison(scene, e3, hunt, 6)
	ok(String(e3.composition_of("poison").get("src_name", "")) == hunt.unit_name, "§3: the Hunter's Poison completing it did not make him its maker")
	scene.call("_conj_maker_tick", war)
	var after_war := e3.status_stacks("poison")
	scene.call("_conj_maker_tick", hunt)
	print("    the Hunter its maker: x%d after the Warrior's turn, x%d after his own" % [after_war, e3.status_stacks("poison")])
	ok(after_war == 1 and e3.status_stacks("poison") == 1 + DESIGN_STACKS,
		"§3: with the Hunter its maker, the Warrior's turn added or the Hunter's did not (x%d, then x%d)" % [after_war, e3.status_stacks("poison")])
	# A POISON CONSUMED leaves the Mocked alone, still naming its taunter.
	var war_seat := (scene.get("heroes") as Array).find(war)
	e3.remove_status("poison")
	print("    its Poison consumed: %s, Mocked on seat %d" % [_ids(e3), e3.status_power("mocked")])
	ok(_ids(e3) == ["mocked"] and e3.status_power("mocked") == war_seat,
		"§3: a consumed Poison did not leave the Mocked alone, naming its taunter: %s" % [_ids(e3)])
	# A MOCKED RUN OUT leaves the Poison alone at the stacks the venom built.
	var e4: BattleUnit = foes[1]
	_clean(e4)
	_poison(scene, e4, hunt, 6)
	_mock(scene, e4, war, 1)
	scene.call("_conj_maker_tick", war)
	var built := e4.status_stacks("poison")
	e4.tick_statuses()
	print("    its Mocked run out: %s, Poison x%d" % [_ids(e4), e4.status_stacks("poison")])
	ok(_ids(e4) == ["poison"] and e4.status_stacks("poison") == built and built == 1 + DESIGN_STACKS,
		"§3: a Mocked run out did not leave the Poison alone at its stacks: %s, x%d" % [_ids(e4), e4.status_stacks("poison")])
	await _done(scene)


# ── §4 — NO MAKER STANDING ───────────────────────────────────────────────────

func _s4_no_maker() -> void:
	print("\n§4 — a Foxglove no hero made grows on its bearer's own pass, after its Poison ticks")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var hunt := _hero_key(scene, "hunter")
	# NO SOURCE AT ALL: a Mocked and a Poison no hero laid — its maker is nobody, so the bearer's pass deals its half.
	var e: BattleUnit = foes[0]
	_clean(e)
	scene.call("_apply_status", e, "mocked", 9, (scene.get("heroes") as Array).find(war), 0, null)
	_poison(scene, e, null, 6)
	var comp: Dictionary = e.composition_of("poison")
	ok(String(comp.get("id", "")) == "foxglove" and scene.call("_conj_maker", comp) == null,
		"§4: a sourceless Mocked and Poison made no Foxglove, or it names a hero who made it: %s" % [_ids(e)])
	await scene._dot_pass(e)
	var fresh := e.status_stacks("poison")
	await scene._dot_pass(e)
	print("    no maker: x%d after the pass its fresh Poison skips, x%d after the next" % [fresh, e.status_stacks("poison")])
	ok(fresh == 1 and e.status_stacks("poison") == 1 + DESIGN_STACKS,
		"§4: the bearer's pass did not add its stack after the tick, or added one on the pass its fresh Poison skips (x%d, then x%d)" % [
			fresh, e.status_stacks("poison")])
	# ITS MAKER FALLEN: a Foxglove the Warrior made grows on its bearer's own pass once he no longer stands.
	var e2: BattleUnit = foes[1]
	_clean(e2)
	_poison(scene, e2, hunt, 6)
	_mock(scene, e2, war, 9)
	await scene._dot_pass(e2)
	await scene._dot_pass(e2)
	var standing := e2.status_stacks("poison")
	war.dead = true
	await scene._dot_pass(e2)
	var fallen := e2.status_stacks("poison")
	war.dead = false
	print("    its maker standing, the bearer's pass: x%d; fallen: x%d" % [standing, fallen])
	ok(standing == 1 and fallen == 1 + DESIGN_STACKS, "§4: with its maker fallen the bearer's pass did not add the stack (x%d, then x%d)" % [
		standing, fallen])
	# THE REACH TODAY (KY's reading): nothing lays a Mocked on a hero, so a Foxglove stands on enemies alone.
	var en: Dictionary = JSON.parse_string(preload("res://battle_source.gd").get_file_as_string("res://data/enemies.json"))
	var taunters: Array = []
	for kind in en:
		for fa in (en[kind] as Dictionary).get("abilities", []):
			if String(((fa as Dictionary).get("applies_status", {}) as Dictionary).get("id", "")) == "mocked":
				taunters.append(String((en[kind] as Dictionary).get("unit_name", kind)))
	print("    an enemy laying a Mocked: %s" % [taunters])
	ok(taunters.is_empty(), "§4: an enemy lays a Mocked, so a Foxglove can stand on a hero: %s" % [taunters])
	await _done(scene)


# ── §5 — NOT HARD CONTROL ────────────────────────────────────────────────────

func _s5_not_hard_control() -> void:
	print("\n§5 — a boss and a Broken body gain a stack like any other")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var hunt := _hero_key(scene, "hunter")
	for kind in ["broken", "boss"]:
		var e: BattleUnit = foes[0] if kind == "broken" else foes[1]
		_clean(e)
		if kind == "boss":
			e.is_boss = true
		_poison(scene, e, hunt, 6)
		_mock(scene, e, war, 9)
		if kind == "broken":
			e.broken = true
		ok(String(e.composition_of("poison").get("id", "")) == "foxglove", "§5: a %s body made no Foxglove: %s" % [kind, _ids(e)])
		scene.call("_conj_maker_tick", war)
		ok(e.status_stacks("poison") == 1 + DESIGN_STACKS, "§5: a %s body's Poison gained no stack (x%d)" % [kind, e.status_stacks("poison")])
		if kind == "boss":
			e.is_boss = false
	await _done(scene)


# ── §6 — ONE INGREDIENT, ONE CONJUNCTION ─────────────────────────────────────

func _s6_one_conjunction() -> void:
	print("\n§6 — a Foxglove beside a Rupture and beside a Marrowfire, each on one body, each its own half; a Poison again stacks inside")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var hunt := _hero_key(scene, "hunter")
	var mage := _hero_key(scene, "mage")
	var a: BattleUnit = foes[0]
	_clean(a)
	a.armor = 0.5
	_poison(scene, a, hunt, 6)
	_mock(scene, a, war, 9)
	scene.call("_apply_status", a, "sunder", 9, 0, 0, war)
	scene.call("_apply_status", a, "burn", 9, 0, int(scene.call("_dot_tick", "burn", war)), war)
	print("    a Foxglove, then a Sunder and a Burn, all the Warrior's: %s" % [_ids(a)])
	ok(_ids(a).has("foxglove") and _ids(a).has("marrowfire") and _ids(a).size() == 2,
		"§6: a Foxglove and a Marrowfire did not stand side by side: %s" % [_ids(a)])
	var depth := a.sunder_depth()
	scene.call("_conj_maker_tick", war)
	print("    after the Warrior's turn: Poison x%d, Sunder %d deep" % [a.status_stacks("poison"), a.sunder_depth()])
	ok(a.status_stacks("poison") == 1 + DESIGN_STACKS and a.sunder_depth() > depth,
		"§6: its maker's turn did not pay each its own half (x%d, %d deep from %d)" % [a.status_stacks("poison"), a.sunder_depth(), depth])
	var b: BattleUnit = foes[1]
	_clean(b)
	_poison(scene, b, hunt, 6)
	_mock(scene, b, war, 9)
	scene.call("_apply_status", b, "burn", 9, 0, int(scene.call("_dot_tick", "burn", mage)), mage)
	scene.call("_apply_status", b, "chilled", 3, 0, 0, mage)
	print("    a Foxglove, then a Burn and a Chill: %s" % [_ids(b)])
	ok(_ids(b).has("foxglove") and _ids(b).has("rupture") and _ids(b).size() == 2,
		"§6: a Foxglove and a Rupture did not stand side by side: %s" % [_ids(b)])
	# A POISON LAID AGAIN INSIDE IT runs its own rule there — a stack, its clock set — and makes no second Foxglove.
	var c: BattleUnit = foes[2]
	_clean(c)
	_poison(scene, c, hunt, 6)
	_mock(scene, c, war, 9)
	_poison(scene, c, hunt, 6)
	print("    a Foxglove, then a Poison again: %s, Poison x%d" % [_ids(c), c.status_stacks("poison")])
	ok(_ids(c) == ["foxglove"] and c.status_stacks("poison") == 2, "§6: a Poison laid again made a second chip, or did not stack inside: %s, x%d" % [
		_ids(c), c.status_stacks("poison")])
	await _done(scene)


# ── §7 — THE DRAFT LABEL ─────────────────────────────────────────────────────

func _s7_the_label() -> void:
	print("\n§7 — the draft label names Foxglove's recipe")
	var want := "Conjunction: Foxglove (Poison + Mocked)"
	var mb := Array(Classes.conjunction_lines(Classes.pool_ability("Mocking Blow")))
	var es := Array(Classes.conjunction_lines(Classes.pool_ability("Explosive Shot")))
	var sn := Array(Classes.conjunction_lines(Classes.pool_ability("Snare Trap")))
	print("    Mocking Blow: %s; Snare Trap: %s; Explosive Shot: %s" % [mb, sn, es])
	ok(mb == [want], "§7: Mocking Blow does not read Foxglove's recipe: %s" % [mb])
	# BATCH KZ — its spring lays a Stun too, Reckoning's half, so it reads that recipe beside this one.
	ok(sn.has(want), "§7: Snare Trap (its spring's Poison) does not read Foxglove's recipe: %s" % [sn])
	ok(es == [want], "§7: Explosive Shot (a Poison by its field) does not read Foxglove's recipe: %s" % [es])
	# THE NAME, SWEPT AGAINST EVERY NAME THE GAME HOLDS (BR §1; `check_hp` §2f's populations and its reading of a near-miss):
	# its own rows are the status's and the glossary's; every other exact name reds, and the near-misses are held to the set
	# KY named, so a new one reds until it is named.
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
		if nl == "foxglove" and not String(row[0]).ends_with(" id"):
			exact.append(tag_row)
		elif nl == "foxglove" or _near_name("foxglove", nl.replace("_", " ")):
			if not near.has(tag_row):
				near.append(tag_row)
	near.sort()
	var own_found := OWN_NAMES.filter(func(o): return pop.any(func(r): return "%s:%s" % [r[0], r[1]] == o))
	print("    CHECKED %d names in %d populations: %s" % [pop.size(), kinds.size(), kinds])
	print("    Foxglove: its own %s; exact elsewhere %s; near %s" % [own_found, exact, near])
	ok(pop.size() > 1300 and kinds.size() == 15 and kinds.values().all(func(c): return int(c) > 0),
		"§7: the sweep read %d names in %d populations (%s) — not the game's" % [pop.size(), kinds.size(), kinds])
	ok(own_found == OWN_NAMES and exact.is_empty(), "§7: the name Foxglove is not the status's own: own %s, elsewhere %s" % [own_found, exact])
	ok(near == NEAR_MISSES, "§7: Foxglove near-misses %s — the named set is %s" % [near, NEAR_MISSES])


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
	print("\n§8 — the documents say Foxglove is built, and Reckoning since KZ")
	var master := _flat(preload("res://battle_source.gd").get_file_as_string("res://docs/master.html"))
	# BATCH KZ — five are in the game since Reckoning; the row is still Foxglove's.
	ok(master.contains("<tr><td>Foxglove</td>") and master.contains("are in the game"),
		"§8: master.html has no Foxglove row, or its conjunction block does not say which are in the game")
	var rules := preload("res://battle_source.gd").get_file_as_string("res://docs/design-rules.md")
	var c_at := rules.find("### Conjunctions: two afflictions on one body make a third [")
	var cblk := _flat(rules.substr(c_at, rules.find("\n### ", c_at + 10) - c_at)) if c_at >= 0 else ""
	# BATCH KZ — Reckoning is the fifth, built: the block says so where it said *designed*.
	# DOCS CLEANUP — the rule moved to docs/design-rules.md; the block names the five that ship.
	ok(cblk.contains("Foxglove (Poison + Mocked)") and cblk.contains("Reckoning (Ruin + Stunned)"),
		"§8: docs/design-rules.md's conjunction block does not say Foxglove is built, or that Reckoning is")
	var state := preload("res://battle_source.gd").get_file_as_string("res://docs/state.md")
	var st_at := state.find("\n- **Conjunctions** — ")
	var st_bullet := state.substr(st_at, state.find("\n", st_at + 1) - st_at) if st_at >= 0 else ""
	ok(st_bullet.contains("Foxglove (Poison+Mocked: Poison +1 stack each maker turn"),
		"§8: docs/state.md's conjunction block does not say Foxglove is built, or still holds Contagion designed")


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
