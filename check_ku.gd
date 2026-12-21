# BATCH KU — SEIZE, THE SECOND CONJUNCTION: CHILLED + CRIPPLE, AND THE TARGET LOSES ITS TURN (HS §4's design; the
# designer's *Yes, Seize next*).
#
# What this gate asserts, section by section (`docs/reports/KU.md` has the working):
#
#   §1  THE DATA: the table holds Rupture then Seize, first and second (Marrowfire third since KX); Seize's row is its own (its chip `Sz`, no
#       tag beside it, case set aside, every line inside the ceiling); it is an affliction and no tick; what it lays as it
#       forms is one Stun, its count the design's *its turn* (pinned here, the one place); the glossary has it, the
#       conjunctions entry names Seize (two at KU, three since KX), the Stun's names it; the designed conjunctions stay unbuilt.
#   §2  IT FORMS, in either order, at the status door: one chip, second degree, both ingredients present, and a Stun laid on
#       the body with the hero who completed it as its source; the chip's line, the log and the readout say what the Stun did;
#       no script adds a Cripple around the door.
#   §3  THE LOST TURN, in a running fight: the Seized body's next turn is lost, through the Stun's own branch.
#   §4  A BOSS: an unbroken boss is Seized and resists the Stun at the one check; a Broken boss loses its turn.
#   §5  ONCE, AS IT FORMS: an ingredient cast again inside a standing Seize costs no second turn; a Seize that ends and forms
#       again lays its Stun again; a Seized body a Cryomancer's fourth Chill holds carries the Stun and the hold both.
#   §6  DOWNWIND carries the Seize's Stun as it carries every Stun a hero lands; the ingredient, carried by a pick of its own,
#       forms a Seize where it lands if that body carries its partner.
#   §7  ONE INGREDIENT, ONE CONJUNCTION: a Chill meeting a Burn and a Cripple makes a Rupture (the table's order); a Burn
#       meeting a Seize stands alone; a Chill freed from a Rupture beside a Cripple joins it only at the next landing.
#   §8  A CLEANSE lifts it whole; on a hero it forms too and costs the turn, and Ironclad refuses the Stun — the chip says so;
#       on a companion it forms and lays no Stun (a companion takes no turn of its own), and the chip and the log say so.
#   §9  THE RECORD: master.html, docs/design-rules.md's conjunction block and the state's Conjunctions bullet say Seize is built.
#   §10 The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a lost turn is worth two cards — the design's, and
# balancing waits until the core systems are in — or how often a party assembles one; the sim's bot casts by its rotation, so
# the designer's play is the instrument (HS §4's rule).
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const PARTY := ["swordmaster", "cryomancer", "holy", "mystic"]
const SCRATCH_PROFILE := "user://ku_profile.json"
const SCRATCH_RELICS := "user://ku_relics.json"
const FRAME_CAP := 30000
# THE DESIGN's FIGURE, held here as the ruling (HS §4: *the target loses its turn*): one Stun.
const DESIGN_TURNS := 1
# BATCH KX — Marrowfire left the list: built at KX (the designer's *Fire eats armor*), a status row now.
# BATCH KZ — and Reckoning: built at KZ (the designer's *The bill comes due*). Contagion's old id stays: its re-cut is Foxglove.
const DESIGNED := ["contagion"]
const CEILING := 44

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH KU — SEIZE: CHILLED + CRIPPLE, AND THE TARGET LOSES ITS TURN")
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
	_s1_data()
	await _s2_forms()
	await _s3_lost_turn()
	await _s4_boss()
	await _s5_once()
	await _s6_downwind()
	await _s7_one_conjunction()
	await _s8_cleanse_and_hero()
	_s9_record()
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


func _board() -> Node:
	var scene: Node = await Gate.spawn(self, PARTY, {"deterministic": true})
	return scene


func _done(scene: Node) -> void:
	scene.queue_free()
	await process_frame


func _hero(scene: Node, spec_name: String) -> BattleUnit:
	for h in scene.get("heroes"):
		# LS: a hero is "Class · Core" now; the lineage's core is the name's last part.
		var un := String((h as BattleUnit).unit_name).to_lower()
		if un == spec_name.to_lower() or un.ends_with(" · " + spec_name.to_lower()):
			return h
	return null


# The top-level ids standing on a body, in order — one per chip.
func _ids(u: BattleUnit) -> Array:
	var out: Array = []
	for s in u.statuses:
		out.append(String(s.id))
	return out


func _clear(u: BattleUnit) -> void:
	u.statuses = []
	u._refresh_chips()


func _lay(scene: Node, target: BattleUnit, id: String, src: BattleUnit, turns := 3) -> void:
	var tick := 0
	if id == "burn":
		tick = int(scene.call("_dot_tick", "burn", src))
	scene.call("_apply_status", target, id, turns, 0, tick, src)


func _log_text(scene: Node) -> String:
	return String((scene.get("history") as RichTextLabel).get_parsed_text())


# The fixture parks the first hero's turn awaiting a pick; it is answered by hand BEFORE the bot takes over (check_hs §5's
# shape) — his basic, at a foe that is not `spare`.
func _answer_parked(scene: Node, spare: BattleUnit) -> void:
	var parked: BattleUnit = scene.get("current_hero")
	if parked == null:
		return
	var answer: Ability = parked.abilities[0]
	parked.cooldowns.clear()
	parked.resource = parked.max_resource
	scene.emit_signal("_ability_picked", answer)
	await process_frame
	var aim: BattleUnit = null
	for f in scene.get("enemies"):
		if not (f as BattleUnit).dead and f != spare:
			aim = f
	scene.emit_signal("_target_picked", aim if aim != null else spare)
	await process_frame


# ── §1 — THE DATA ────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the table, the row, the chip, the pin, the glossary")
	var consts: Dictionary = (load("res://scripts/battle.gd") as Script).get_script_constant_map()
	var conj: Dictionary = consts.get("CONJUNCTIONS", {})
	var info: Dictionary = consts.get("STATUS_INFO", {})
	print("    the table: %s" % [conj])
	# BATCH KX — Marrowfire is the third row, after Seize: the two are still first and second, in that order.
	ok(conj.keys().slice(0, 2) == ["rupture", "seize"], "§1: the table is not Rupture then Seize, in that order: %s" % [conj.keys()])
	var sz: Array = conj.get("seize", [])
	ok(sz.size() == 2 and sz.has("chilled") and sz.has("cripple"), "§1: Seize is not Chilled and Cripple: %s" % [sz])
	var row: Array = info.get("seize", [])
	ok(row.size() >= 4 and String(row[0]) == "Seize" and String(row[1]) == "Sz",
		"§1: Seize's row is not its name and its chip Sz: %s" % [row.slice(0, 2)])
	var same := 0
	for sid in info:
		if String(info[sid][1]).to_lower() == "sz":
			same += 1
	ok(same == 1, "§1: %d status rows show the tag Sz, case set aside — a chip's tag is its own (HU §4, HV §1)" % same)
	var long_lines: Array = []
	for ln in String(row[3] if row.size() >= 4 else "").split("\n"):
		if ln.length() > CEILING:
			long_lines.append(ln)
	ok(long_lines.is_empty(), "§1: Seize's words run past %d characters: %s" % [CEILING, long_lines])
	ok(BattleUnit.DEBUFF_IDS.has("seize"), "§1: Seize is not an affliction (`DEBUFF_IDS`)")
	ok(not (consts.get("DOT_STATUSES", {}) as Dictionary).has("seize") and not (consts.get("TICK_BREAK", {}) as Dictionary).has("seize"),
		"§1: Seize ticks — it lays a Stun as it forms and nothing at a tick")
	var lays: Dictionary = consts.get("FORM_LAYS", {})
	print("    what a composition lays as it forms: %s; the Stun's count %s" % [lays, consts.get("SEIZE_STUN_TURNS")])
	ok(lays.keys() == ["seize"] and String((lays["seize"] as Array)[0]) == "stunned",
		"§1: what Seize lays as it forms is not one Stun: %s" % [lays])
	for k in lays:
		ok(String((lays[k] as Array)[0]) == "stunned", "§1: %s lays %s as it forms — the chip's line and the log say a lost turn" % [k, lays[k]])
	# THE PIN, IN ONE PLACE: the design's *its turn*, as written. It is no tuning handle — the Stun's branch takes a Stun whole
	# at its bearer's next turn whatever its count — so the pin holds the constant to the design's words, nothing more.
	ok(int(consts.get("SEIZE_STUN_TURNS", -1)) == DESIGN_TURNS and int((lays.get("seize", [0, -1]) as Array)[1]) == DESIGN_TURNS,
		"§1: the Stun Seize lays is not the design's one turn (SEIZE_STUN_TURNS %s)" % [consts.get("SEIZE_STUN_TURNS")])
	var built: Array = []
	for cid in DESIGNED:
		if info.has(cid) or conj.has(cid):
			built.append(cid)
	ok(built.is_empty(), "§1: a designed, unbuilt conjunction is in the game: %s — the next is the designer's" % [built])
	# THE GLOSSARY.
	var gz: Dictionary = Glossary.entry("status_seize")
	var gc: Dictionary = Glossary.entry("conjunctions")
	var gs: Dictionary = Glossary.entry("status_stunned")
	var glong := String(gz.get("long", ""))
	ok(not gz.is_empty() and String(gz.get("term", "")) == "Seize" and String(gz.get("category", "")) == "statuses",
		"§1: the glossary has no Seize among the statuses")
	ok(glong.contains("LOSES ITS NEXT TURN") and glong.contains("until it is Broken") and glong.contains("second-degree"),
		"§1: the glossary's Seize does not say the lost turn, the boss's Break and its degree")
	ok((gz.get("see_also", []) as Array).has("conjunctions") and (gc.get("see_also", []) as Array).has("status_seize"),
		"§1: Seize and the conjunctions entry do not point at each other")
	# BATCH KX — the entry names three since Marrowfire; it still names Seize.
	ok(String(gc.get("long", "")).contains("ARE KNOWN SO FAR") and String(gc.get("long", "")).contains("Seize, Chilled and Cripple")
		and not String(gc.get("long", "")).contains("ONE IS KNOWN"),
		"§1: the conjunctions entry does not name Seize among those in the game")
	ok(String(gs.get("long", "")).contains("a Seize as it forms"), "§1: the Stun's glossary entry does not name Seize among its sources")


# ── §2 — IT FORMS ────────────────────────────────────────────────────────────

func _s2_forms() -> void:
	print("\n§2 — Chilled and Cripple meeting on one body make a Seize, and lay its Stun")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var mage := _hero(scene, "Cryomancer")
	var hunt := _hero(scene, "Survivalist")
	ok(mage != null and hunt != null, "§2: the board has no Cryomancer and Survivalist to lay the two")
	if mage == null or hunt == null:
		await _done(scene)
		return
	var sname := String(scene.STATUS_INFO["seize"][0])
	# THE READOUT, attached to this board as the battle attaches its own (`Readout.begin`, not the player's): a fixture fight is
	# no player's game, so the battle made none, and a check that found none would read nothing. It writes no file until a fight
	# ends, and this one is freed unended, its readout detached first.
	var ro: RefCounted = load("res://scripts/readout.gd").new()
	ro.call("begin", _run, scene, scene.get("heroes"), false)
	scene.set("_readout", ro)
	for order in [["cripple", "chilled"], ["chilled", "cripple"]]:
		var e: BattleUnit = foes[0] if order[0] == "cripple" else foes[1]
		_clear(e)
		var from := _log_text(scene).length()
		var first: BattleUnit = hunt if order[0] == "cripple" else mage
		var second: BattleUnit = mage if order[0] == "cripple" else hunt
		_lay(scene, e, String(order[0]), first)
		ok(not e.has_status("stunned") and e.composition_of(String(order[0])).is_empty(),
			"§2 (%s first): one ingredient alone made something" % order[0])
		_lay(scene, e, String(order[1]), second)
		var comp: Dictionary = e.composition_of("chilled")
		var stun: Dictionary = e.get_status("stunned")
		var log_now := _log_text(scene).substr(from)
		print("    %s then %s on %s: %s; the Stun's source %s" % [order[0], order[1], e.unit_name, _ids(e), stun.get("src_name", "-")])
		ok(String(comp.get("id", "")) == "seize" and _ids(e).count("seize") == 1 and not _ids(e).has("chilled")
			and not _ids(e).has("cripple"), "§2 (%s first): the two did not become one Seize chip: %s" % [order[0], _ids(e)])
		ok(BattleUnit.tier_of(comp) == 2 and e.has_status("chilled") and e.has_status("cripple"),
			"§2 (%s first): the Seize is not second degree with both ingredients present" % order[0])
		ok(not stun.is_empty() and String(stun.get("src_name", "")) == second.unit_name,
			"§2 (%s first): no Stun from %s, who completed the Seize: %s" % [order[0], second.unit_name, stun])
		ok(log_now.contains("%s forms on %s" % [sname, e.unit_name])
			and log_now.contains("%s's %s: %s loses its next turn" % [e.unit_name, sname, e.unit_name]),
			"§2 (%s first): the log does not say the Seize formed and the turn is lost" % order[0])
		var rider := String(scene.call("_conjunction_rider", "seize"))
		ok(rider.contains("next") and rider.contains("Broken"), "§2: the chip's line before it forms does not say the turn and the boss: %s" % rider)
		ok(String(comp.get("desc", "")).contains("it Stunned its body: a\nturn lost to the Stun."),
			"§2 (%s first): the chip does not say what its Stun did on this body: %s" % [order[0], comp.get("desc", "")])
		var rows: Array = ro.get("_conj")
		var mine: Array = rows.filter(func(r): return String(r.get("id", "")) == "seize" and String(r.get("on", "")) == e.unit_name and bool(r.get("open", false)))
		print("    the readout's row: %s" % [mine[-1] if not mine.is_empty() else "none"])
		ok(not mine.is_empty() and String(mine[-1].get("lost_turn", "")) == "lost",
			"§2 (%s first): the readout's row does not say the turn was lost: %s" % [order[0], mine])
		for ln in String(comp.get("desc", "")).split("\n"):
			ok(String(ln).length() <= CEILING, "§2: a line of the chip runs past %d: %s" % [CEILING, ln])
	# EVERY ROUTE A CRIPPLE TAKES HOLD BY GOES THROUGH THE DOOR (the Burn's and the Chill's rule, HU §2, widened at KU): no
	# script writes it with `add_status` by name, so no Cripple lands where its Chill would not meet it.
	var around: Array = []
	for f in DirAccess.get_files_at("res://scripts"):
		if not String(f).ends_with(".gd"):
			continue
		for ln2 in preload("res://battle_source.gd").get_file_as_string("res://scripts/" + f).split("\n"):
			var code := String(ln2).split("#")[0]
			if code.contains("add_status(\"cripple\"") or code.contains("add_status('cripple'"):
				around.append("%s: %s" % [f, code.strip_edges()])
	print("    scripts read for a Cripple written around the door: %d found" % around.size())
	ok(around.is_empty(), "§2: a Cripple is written around the status door: %s" % [around])
	# AND THE ROW THE FILE CARRIES (positional reader A's find at KU): the fight's line, built as the readout writes it
	# (`_fight_line`), keeps each Seize's `lost_turn` — the in-memory row above is not what the file holds.
	var fl: Dictionary = ro.call("_fight_line", 1, false, false, "", [])
	var fl_conj: Array = (fl.get("conjunctions", []) as Array).filter(func(r): return String(r.get("name", "")) == sname)
	print("    the fight line's Seize rows: %d, lost_turn %s" % [fl_conj.size(), fl_conj.map(func(r): return r.get("lost_turn", "-"))])
	ok(fl_conj.size() == 2 and fl_conj.all(func(r): return String(r.get("lost_turn", "")) == "lost"),
		"§2: the readout's fight line does not carry each Seize's lost_turn: %s" % [fl_conj])
	scene.set("_readout", null)
	await _done(scene)


# ── §3 — THE LOST TURN ───────────────────────────────────────────────────────

func _s3_lost_turn() -> void:
	print("\n§3 — the Seized body's next turn is lost, in a running fight")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	# The mark is the body whose name no other body shares (two Orc Raiders stand on this board), so its lines are its own.
	var mark: BattleUnit = null
	for f in foes:
		if foes.filter(func(x): return (x as BattleUnit).unit_name == (f as BattleUnit).unit_name).size() == 1:
			mark = f
	ok(mark != null, "§3: no body on the board has a name of its own")
	if mark == null:
		await _done(scene)
		return
	mark.max_hp = 99999
	mark.hp = 99999
	_clear(mark)
	var from := _log_text(scene).length()
	_lay(scene, mark, "cripple", _hero(scene, "Survivalist"))
	_lay(scene, mark, "chilled", _hero(scene, "Cryomancer"))
	ok(mark.has_status("stunned"), "§3: the Seize laid no Stun")
	await _answer_parked(scene, mark)
	OS.set_environment("DOD_AUTOPLAY", "1")
	scene.set("autoplay", true)
	var frames := 0
	var want := "%s is stunned and loses their turn" % mark.unit_name
	while frames < FRAME_CAP and not _log_text(scene).substr(from).contains(want) and not bool(scene.get("battle_over")):
		await Gate.frames(self, 20)
		frames += 20
	OS.set_environment("DOD_AUTOPLAY", "")
	scene.set("autoplay", false)
	var after := _log_text(scene).substr(from)
	print("    %d frames; %s" % [frames, "the turn was lost" if after.contains(want) else "no lost turn"])
	ok(after.contains(want), "§3: %s's turn came and was not lost to the Seize's Stun" % mark.unit_name)
	ok(not after.contains("DEBUG: %s skips its turn" % mark.unit_name) or after.find(want) < after.find("DEBUG: %s skips its turn" % mark.unit_name),
		"§3: %s's first turn after the Seize was not the lost one" % mark.unit_name)
	ok(not mark.has_status("stunned"), "§3: the Stun outlived the turn it cost")
	await _done(scene)


# ── §4 — A BOSS ──────────────────────────────────────────────────────────────

func _s4_boss() -> void:
	print("\n§4 — an unbroken boss is Seized and resists the lost turn; a Broken one loses it")
	var scene: Node = await _board()
	var e: BattleUnit = (scene.get("enemies") as Array)[0]
	var mage := _hero(scene, "Cryomancer")
	var hunt := _hero(scene, "Survivalist")
	e.is_boss = true
	for broken in [false, true]:
		_clear(e)
		e.broken = broken
		var from := _log_text(scene).length()
		_lay(scene, e, "cripple", hunt)
		_lay(scene, e, "chilled", mage)
		var log_now := _log_text(scene).substr(from)
		print("    a boss %s: %s" % ["Broken" if broken else "unbroken", _ids(e)])
		ok(String(e.composition_of("chilled").get("id", "")) == "seize",
			"§4: the Seize did not form on a boss %s — it still slows and cripples" % ("Broken" if broken else "unbroken"))
		var cdesc := String(e.composition_of("chilled").get("desc", ""))
		if broken:
			ok(e.has_status("stunned") and log_now.contains("loses its next turn") and cdesc.contains("turn lost to the Stun"),
				"§4: a Broken boss kept its turn under a Seize")
		else:
			ok(not e.has_status("stunned") and log_now.contains("resists the Stunned (boss — Break them first)")
				and not log_now.contains("loses its next turn"),
				"§4: an unbroken boss lost its turn, or the refusal was not said at the one check (CR §1)")
			ok(cdesc.contains("the boss resisted its") and not cdesc.contains("turn lost"),
				"§4: the unbroken boss's chip promises a turn the door refused: %s" % cdesc)
	e.is_boss = false
	e.broken = false
	await _done(scene)


# ── §5 — ONCE, AS IT FORMS ───────────────────────────────────────────────────

func _s5_once() -> void:
	print("\n§5 — an ingredient cast again costs no second turn; a Seize formed again costs one")
	var scene: Node = await _board()
	var e: BattleUnit = (scene.get("enemies") as Array)[0]
	var mage := _hero(scene, "Cryomancer")
	var hunt := _hero(scene, "Survivalist")
	_clear(e)
	_lay(scene, e, "cripple", hunt)
	_lay(scene, e, "chilled", mage)
	ok(e.has_status("stunned"), "§5: the first Seize laid no Stun")
	e.remove_status("stunned")
	var from := _log_text(scene).length()
	_lay(scene, e, "chilled", mage)
	_lay(scene, e, "cripple", hunt)
	var log_now := _log_text(scene).substr(from)
	print("    cast again inside it: %s" % [_ids(e)])
	ok(String(e.composition_of("chilled").get("id", "")) == "seize" and not e.has_status("stunned")
		and log_now.contains("re-applied inside %s's Seize" % e.unit_name),
		"§5: an ingredient cast again inside the Seize laid a second Stun, or was not re-applied inside it")
	e.remove_status("cripple")
	ok(e.composition_of("chilled").is_empty() and _ids(e).has("chilled") and not e.has_status("cripple"),
		"§5: taking the Cripple away did not leave the Chill standing alone: %s" % [_ids(e)])
	_lay(scene, e, "cripple", hunt)
	print("    formed again: %s" % [_ids(e)])
	ok(String(e.composition_of("chilled").get("id", "")) == "seize" and e.has_status("stunned"),
		"§5: a Seize formed again laid no Stun")
	# §5b — A SEIZED BODY A CRYOMANCER's FOURTH CHILL HOLDS carries both (KU's reading 8): the chill inside the Seize runs its own
	# rule, the fourth stack holds as a bare pile's does, and the Stun waits for the turn the hold gives back. Ordinary ice (a
	# boss's, a hero's, any with no Cryomancer standing) is one turn and thaws on the turn the Stun takes — not driven here.
	var f2: BattleUnit = (scene.get("enemies") as Array)[1]
	_clear(f2)
	_lay(scene, f2, "cripple", hunt)
	for _i in BattleUnit.CHILLED_FREEZE_STACKS:
		_lay(scene, f2, "chilled", mage)
	print("    a Seize chilled to its freeze: %s" % [_ids(f2)])
	ok(f2.has_status("frozen") and f2.has_status("stunned") and String(f2.composition_of("chilled").get("id", "")) == "seize",
		"§5b: a Seized body a Cryomancer's fourth Chill holds does not carry the Stun and the hold both: %s" % [_ids(f2)])
	await _done(scene)


# ── §6 — DOWNWIND ────────────────────────────────────────────────────────────

func _s6_downwind() -> void:
	print("\n§6 — Downwind carries the Seize's Stun, as every Stun, and the ingredient meets its own partner")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var mage := _hero(scene, "Cryomancer")
	var hunt := _hero(scene, "Survivalist")
	var a: BattleUnit = foes[0]
	for f in foes:
		_clear(f)
	_lay(scene, a, "chilled", mage)
	# The carrier: the Survivalist holds Downwind from here on (its passive is any hero's lay onto an enemy).
	scene.call("_apply_status", hunt, "downwind", 4, 0, 0, hunt)
	ok(hunt.has_status("downwind"), "§6: the Survivalist holds no Downwind to carry with")
	_lay(scene, a, "cripple", hunt)
	var carried := 0
	var stunned_others: Array = []
	for f in foes:
		if f == a:
			continue
		if (f as BattleUnit).has_status("cripple"):
			carried += 1
		if (f as BattleUnit).has_status("stunned"):
			stunned_others.append(f.unit_name)
	print("    on %s: %s; carried the Cripple to %d other; stunned others %s" % [a.unit_name, _ids(a), carried, stunned_others])
	ok(String(a.composition_of("chilled").get("id", "")) == "seize" and a.has_status("stunned"), "§6: the Seize did not form and stun its own body")
	ok(carried >= 1, "§6: Downwind carried nothing — the drive did not reach the carry")
	ok(stunned_others.size() == 1, "§6: Downwind did not carry the Seize's Stun to one other body, as it carries every Stun a hero lands: %s" % [stunned_others])
	# A second body that carries its own Chill meets the carried Cripple there and is Seized in its own right.
	for f2 in foes:
		_clear(f2)
		_lay(scene, f2, "chilled", mage)
	_lay(scene, a, "cripple", hunt)
	var seized: Array = []
	for f3 in foes:
		if f3 != a and String((f3 as BattleUnit).composition_of("chilled").get("id", "")) == "seize" and (f3 as BattleUnit).has_status("stunned"):
			seized.append(f3.unit_name)
	print("    every body chilled first: seized beside %s: %s" % [a.unit_name, seized])
	ok(seized.size() >= 1, "§6: the carried Cripple did not meet its own partner on the second body")
	hunt.remove_status("downwind")
	await _done(scene)


# ── §7 — ONE INGREDIENT, ONE CONJUNCTION ─────────────────────────────────────

func _s7_one_conjunction() -> void:
	print("\n§7 — a Chill meeting a Burn and a Cripple; a Burn meeting a Seize; a Chill freed beside a Cripple")
	var scene: Node = await _board()
	var e: BattleUnit = (scene.get("enemies") as Array)[0]
	var mage := _hero(scene, "Cryomancer")
	var hunt := _hero(scene, "Survivalist")
	var pyro: BattleUnit = mage
	_clear(e)
	_lay(scene, e, "burn", pyro)
	_lay(scene, e, "cripple", hunt)
	_lay(scene, e, "chilled", mage)
	print("    Burn, Cripple, then Chill: %s" % [_ids(e)])
	ok(String(e.composition_of("chilled").get("id", "")) == "rupture" and _ids(e).has("cripple") and not _ids(e).has("seize")
		and not e.has_status("stunned"), "§7: a Chill meeting a Burn and a Cripple did not make the table's first row, a Rupture: %s" % [_ids(e)])
	# THE CHILL FREED: the Burn consumed, the Chill goes back alone beside the Cripple, and no Seize forms until a landing.
	e.remove_status("burn")
	print("    the Burn consumed: %s" % [_ids(e)])
	ok(_ids(e).has("chilled") and _ids(e).has("cripple") and not _ids(e).has("seize"),
		"§7: a Chill freed from a Rupture joined the standing Cripple on its own: %s" % [_ids(e)])
	_lay(scene, e, "cripple", hunt)
	ok(String(e.composition_of("chilled").get("id", "")) == "seize" and e.has_status("stunned"),
		"§7: the next landing did not join the freed Chill and the Cripple into a Seize")
	# A BURN MEETING A SEIZE stands alone: the Chill is joined already.
	_lay(scene, e, "burn", pyro)
	print("    a Burn on the Seize: %s" % [_ids(e)])
	ok(String(e.composition_of("chilled").get("id", "")) == "seize" and _ids(e).has("burn") and not _ids(e).has("rupture"),
		"§7: a Burn meeting a Seize joined its Chill: %s" % [_ids(e)])
	await _done(scene)


# ── §8 — A CLEANSE, AND A HERO ───────────────────────────────────────────────

func _s8_cleanse_and_hero() -> void:
	print("\n§8 — a cleanse lifts the Seize whole; a hero is Seized too, and Ironclad refuses the Stun")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var e: BattleUnit = foes[0]
	var mage := _hero(scene, "Cryomancer")
	var hunt := _hero(scene, "Survivalist")
	_clear(e)
	_lay(scene, e, "cripple", hunt)
	_lay(scene, e, "chilled", mage)
	e.remove_status("stunned")
	var lifted: Array = e.purge_debuffs_taken()
	print("    the purge took: %s; left %s" % [lifted.map(func(x): return String(x.id)), _ids(e)])
	ok(not e.has_status("chilled") and not e.has_status("cripple") and not _ids(e).has("seize"),
		"§8: a cleanse did not lift the Seize whole: %s" % [_ids(e)])
	# ON A HERO: an enemy's Cripple and Chill meet on the Swordmaster; he loses his turn.
	var war := _hero(scene, "Swordmaster")
	var foe: BattleUnit = foes[1]
	_clear(war)
	_lay(scene, war, "cripple", foe)
	_lay(scene, war, "chilled", foe)
	print("    on %s: %s" % [war.unit_name, _ids(war)])
	ok(String(war.composition_of("chilled").get("id", "")) == "seize" and war.has_status("stunned"),
		"§8: a hero carrying an enemy's Cripple and Chill was not Seized and stunned (one rule, one body)")
	# IRONCLAD refuses the Stun, as it refuses every Stun; the Seize still forms.
	_clear(war)
	scene.call("_apply_status", war, "ironclad", 3, 0, 0, war)
	var from := _log_text(scene).length()
	_lay(scene, war, "cripple", foe)
	_lay(scene, war, "chilled", foe)
	ok(String(war.composition_of("chilled").get("id", "")) == "seize" and not war.has_status("stunned")
		and _log_text(scene).substr(from).contains("refuses the Stunned (Ironclad)")
		and String(war.composition_of("chilled").get("desc", "")).contains("Ironclad refused its"),
		"§8: an Ironclad hero lost the turn, or the refusal was not said on the log and the chip")
	await _done(scene)
	# ON A COMPANION (the fresh reader's M9 at KU; KS's Entombed precedent): a beast takes no turn of its own, so a Seize on it
	# lays no Stun — the composition forms, the chip and the log say none is lost.
	var b2: Node = await Gate.spawn(self, ["swordmaster", "cryomancer", "holy", "beastmaster"], {"deterministic": true})
	var bm := _hero(b2, "Beastmaster")
	ok(bm != null, "§8: the companion board fields no Beastmaster")
	if bm == null:
		await _done(b2)
		return
	await b2._do_summon(bm, "aguila")
	var comps: Array = b2.get("companions")
	ok(comps.size() > 0, "§8: the summon put no companion on the field")
	if comps.is_empty():
		await _done(b2)
		return
	var beast: BattleUnit = comps[0]
	var bfoe: BattleUnit = (b2.get("enemies") as Array)[0]
	_clear(beast)
	var bfrom := _log_text(b2).length()
	_lay(b2, beast, "cripple", bfoe)
	_lay(b2, beast, "chilled", bfoe)
	var bcomp: Dictionary = beast.composition_of("chilled")
	print("    on %s (a companion): %s" % [beast.unit_name, _ids(beast)])
	ok(String(bcomp.get("id", "")) == "seize" and not beast.has_status("stunned")
		and String(bcomp.get("desc", "")).contains("companion takes none of its own")
		and _log_text(b2).substr(bfrom).contains("a companion takes no turn of its own, so none is lost"),
		"§8: a companion's Seize laid a Stun, or its chip and log do not say no turn is lost: %s" % [_ids(beast)])
	await _done(b2)


# ── §9 — THE RECORD ──────────────────────────────────────────────────────────

func _s9_record() -> void:
	print("\n§9 — the documents say Seize is built and the designed ones are not")
	var master := preload("res://battle_source.gd").get_file_as_string("res://docs/master.html")
	var row_at := master.find("<tr><td>Seize</td>")
	var row := master.substr(row_at, master.find("</tr>", row_at) - row_at) if row_at >= 0 else ""
	ok(row.contains("Chilled and Cripple, joined") and row.contains("second-degree") and row.contains("<b>Sz</b>")
		and row.contains("next turn") and row.contains("Broken"),
		"§9: master.html's status table has no Seize row saying its ingredients, degree, chip, the lost turn and the boss's Break")
	var blk_at := master.find("<p><b>CONJUNCTIONS")
	var blk := master.substr(blk_at, master.find("<h3>", blk_at) - blk_at) if blk_at >= 0 else ""
	# BATCH KX — three are in the game since Marrowfire; the block still names Seize.
	ok(blk.contains("are in the game") and blk.contains("Seize</b> (Chilled + Cripple") and not blk.contains("One is in the game"),
		"§9: master.html's conjunction block does not say Seize is in the game")
	var rules := preload("res://battle_source.gd").get_file_as_string("res://docs/design-rules.md")
	var c_at := rules.find("### Conjunctions: two afflictions on one body make a third [")
	var cblk := rules.substr(c_at, rules.find("\n### ", c_at + 10) - c_at) if c_at >= 0 else ""
	# BATCH KX — Marrowfire ships too (*the three that ship*), and the two still designed are Contagion and Reckoning.
	# BATCH KY — Foxglove ships too (Contagion's re-cut), so the one still designed is Reckoning.
	# BATCH KZ — Reckoning ships too, the fifth: none is left designed.
	# DOCS CLEANUP — the rule moved to docs/design-rules.md; the block names the five that ship.
	ok(cblk.contains("Seize (Chilled + Cripple)") and cblk.contains("Five ship")
		and cblk.contains("Reckoning (Ruin + Stunned)"),
		"§9: docs/design-rules.md's conjunction block does not say Seize ships and Reckoning is built")
	var state := preload("res://battle_source.gd").get_file_as_string("res://docs/state.md")
	var st_at := state.find("\n- **Conjunctions** — ")
	var st_bullet := state.substr(st_at, state.find("\n", st_at + 1) - st_at) if st_at >= 0 else ""
	ok(st_bullet.contains("Seize (Chill+Cripple: lose next turn"),
		"§9: docs/state.md's conjunction block does not say Seize is built, or still holds it designed")


# ── §10 — THE PLAYER's FILES ─────────────────────────────────────────────────

func _s10_the_players_files() -> void:
	print("\n§10 — the player's files are as this gate found them")
	for p in _player:
		var was: Array = _player[p]
		var now_has := FileAccess.file_exists(p)
		ok(now_has == bool(was[0]), "§10: %s %s" % [p, "appeared" if now_has else "vanished"])
		# BATTERY TIERS (19 Dec) — ALWAYS ASKED, SO THE COUNT IS THE SAME IN EVERY LANE. Asked only when the file was
		# there, this check made the gate's count follow how many player files the lane's own user folder held.
		ok(not (now_has and bool(was[0])) or FileAccess.get_file_as_bytes(p) == was[1], "§10: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
