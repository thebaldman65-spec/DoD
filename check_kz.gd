# BATCH KZ — RECKONING, THE FIFTH CONJUNCTION: RUIN + STUNNED, AND THE BILL COMES DUE (the designer's *The bill comes due*, the
# design pass of 3 December; HU's re-cut of HS §4's Ruin + Broken, whose Broken is a meter).
#
# What this gate asserts, section by section (`docs/reports/KZ.md` has the working):
#
#   §1  THE DATA: the table holds Rupture, Seize, Marrowfire, Foxglove and Reckoning, in that order — HS §4's five, none left
#       designed; Reckoning is Ruin and Stunned; its row is its own (its chip `Rn`, no tag beside it, case set aside, every line
#       inside the ceiling); it is an affliction; its half is the primer as it forms (`FORM_PRIMES`) and nothing else, and every
#       `FORM_LAYS` row still lays a Stun; the primer has one writer (`_prime_ruin`), which the Ruin's gain and the forming call;
#       the glossary has it and the conjunctions entry names five.
#   §2  IT FORMS, in either order, at the status door: one chip, second degree, both ingredients present, the Ruin at its stacks;
#       the log and the readout say it formed; a Warrior's Pommel Strike cast on a marked body makes it, and a Hunter's Snare Trap
#       sprung on one (the designer's option text names both); no script writes a Ruin or a Stun around the door.
#   §3  THE BILL COMES DUE: as it forms its Ruin is primed, at one stack as at nine, the stacks untouched, and the chip, the log
#       and the readout say so; a body primed already takes no second; with no Occultist standing nothing is primed; a Ruin or a
#       Stun laid again inside a standing Reckoning primes nothing; an unbroken boss refuses the Stun and makes none, a Broken one
#       makes one, and a Perfect Pommel Strike makes one on an unbroken boss; a Seize forming on a lone Ruin lays its Stun and
#       makes a Reckoning too.
#   §4  THE BLAST: the turn start fires a primed Ruin above a snare's spring, and again below the springs and above the Stun's
#       branch (`_spring_primer_blast`: a trap's Reckoning blasts as it springs, since the lost turn would tick its one-turn primer
#       away — the source's order, read inside `_run_battle`, which cannot be driven headlessly); driven, the blast lands, the
#       primer goes and every stack stays; the Stun's branch then ends the Reckoning, and the Ruin stands alone at its stacks.
#       Suffering's drip sits above the first read, so a Reckoning its drip forms blasts at once too.
#   §5  THE DEPTH WRITER FINDS IT (FOUND AT HS): `set_ruin_stacks` sets a Ruin inside a Reckoning; Transference moves stacks onto
#       one, moves a Ruin out of one (the Stun stands alone), and onto a Stunned body makes one — primed, one rule.
#       The Shared Ruin's blast takes its share off the Ruin inside one, on a board of its own: the rune worn through the spawn,
#       never written onto the unit (`check_gw` §2's shape stands at its ceiling).
#   §6  THE RITE: a mender's rite takes a Reckoning whole, and its primer with it (FOUND AT HT).
#   §7  THE DRAFT LABEL: Pommel Strike (its field) and Snare Trap (its spring) name Reckoning's recipe; Covenant of Ash names it
#       (the census's other Ruin cards are `check_kv` §2's); no other name the game holds is Reckoning, and its near-misses are the set KZ named (BR §1's sweep).
#   §8  THE RECORD: master.html, docs/design-rules.md's conjunction blocks and the state's Conjunctions bullet say Reckoning is built.
#   §9  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a blast brought forward is worth a Stun — the design's,
# and balancing waits until the core systems are in — or how often a party assembles one; the designer's play is the instrument
# (HS §4's rule). The turn start is read in the source, and its two halves (the blast, the Stun's branch) are driven by the
# functions and the line it runs.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const PARTY := ["berserker", "pyromancer", "occultist", "mystic"]
const SCRATCH_PROFILE := "user://kz_profile.json"
const SCRATCH_RELICS := "user://kz_relics.json"
# HS §4's five, in the table's order: every one built (Contagion's re-cut as Foxglove, Reckoning's here).
const THE_FIVE := ["rupture", "seize", "marrowfire", "foxglove", "reckoning"]
const RETIRED_ID := "contagion"
const CEILING := 44
const LINE := "Conjunction: Reckoning (Ruin + Stunned)"
# §7 — the name's own rows, and the near-misses KZ's sweep named (BR §1; `docs/reports/KZ.md`).
const OWN_NAMES := ["glossary:Reckoning", "glossary id:status_reckoning", "status:Reckoning", "status id:reckoning"]
const NEAR_MISSES := []

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH KZ — RECKONING: RUIN + STUNNED, AND THE BILL COMES DUE")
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
	await _s3_the_bill()
	await _s4_the_blast()
	await _s5_the_depth()
	await _s5b_shared_ruin()
	await _s6_the_rite()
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


# How many primers stand on a body — one blast each.
func _primers(u: BattleUnit) -> int:
	return _ids(u).count("ruin_primed")


# A clean body: no status, unbroken, not a boss, no shadow resist (so a blast reads as laid), too big to fall.
func _clean(u: BattleUnit) -> void:
	u.statuses = []
	u.broken = false
	u.broken_pending = false
	u.is_boss = false
	u.pressure = 0
	u.resists["shadow"] = 0.0
	u.max_hp = maxi(u.max_hp, 100000)
	u.hp = u.max_hp
	u._refresh_chips()


# A Ruin through its one door (`_gain_ruin`, the Wrath's and every card's); a Stun through the status door, as a Pommel Strike
# lays one.
func _ruin(scene: Node, target: BattleUnit, n: int) -> void:
	scene.call("_gain_ruin", target, n)


func _stun(scene: Node, target: BattleUnit, src: BattleUnit) -> void:
	scene.call("_apply_status", target, "stunned", 1, 0, 0, src)


func _log_text(scene: Node) -> String:
	return String((scene.get("history") as RichTextLabel).get_parsed_text())


func _readout(scene: Node) -> RefCounted:
	var ro: RefCounted = load("res://scripts/readout.gd").new()
	ro.call("begin", _run, scene, scene.get("heroes"), false)
	scene.set("_readout", ro)
	return ro


func _rows(ro: RefCounted) -> Array:
	return (ro.get("_conj") as Array).filter(func(r): return String(r.get("id", "")) == "reckoning")


# ── §1 — THE DATA ────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the table, the row, the chip, the half, the primer's one writer, the glossary")
	var consts: Dictionary = (load("res://scripts/battle.gd") as Script).get_script_constant_map()
	var conj: Dictionary = consts.get("CONJUNCTIONS", {})
	var info: Dictionary = consts.get("STATUS_INFO", {})
	print("    the table: %s" % [conj])
	# BATCH LV — Pitchfire is the sixth row, after Reckoning: the five are still first to fifth, in that order.
	ok(conj.keys().slice(0, 5) == THE_FIVE, "§1: the table is not HS §4's five first, Reckoning fifth: %s" % [conj.keys()])
	var rk: Array = conj.get("reckoning", [])
	ok(rk.size() == 2 and rk.has("ruin") and rk.has("stunned"), "§1: Reckoning is not Ruin and Stunned: %s" % [rk])
	var row: Array = info.get("reckoning", [])
	ok(row.size() >= 4 and String(row[0]) == "Reckoning" and String(row[1]) == "Rn",
		"§1: Reckoning's row is not its name and its chip Rn: %s" % [row.slice(0, 2)])
	# NO OTHER STATUS WEARS ITS TAG, case set aside (HV §1) — its own tag, whatever it is: Black Rot wears `Rk`.
	var tag := String(row[1]).to_lower() if row.size() >= 2 else "rn"
	var same: Array = []
	for sid in info:
		if String(info[sid][1]).to_lower() == tag and String(sid) != "reckoning":
			same.append(sid)
	ok(same.is_empty(), "§1: another status wears Reckoning's tag, case set aside: %s" % [same])
	var long: Array = []
	for ln in String(row[3] if row.size() >= 4 else "").split("\n"):
		if String(ln).length() > CEILING:
			long.append(ln)
	ok(row.size() >= 4 and long.is_empty(), "§1: a line of Reckoning's row runs past %d: %s" % [CEILING, long])
	ok((BattleUnit.DEBUFF_IDS as Array).has("reckoning"), "§1: Reckoning is not an affliction (`DEBUFF_IDS`)")
	ok(consts.get("FORM_PRIMES", []) == ["reckoning"], "§1: the primer's table is not Reckoning alone: %s" % [consts.get("FORM_PRIMES", [])])
	var also: Array = []
	for tname in ["TICK_BREAK", "TICK_DEEPEN", "TICK_GROW", "FORM_LAYS"]:
		if (consts.get(tname, {}) as Dictionary).has("reckoning"):
			also.append(tname)
	ok(also.is_empty(), "§1: Reckoning also deals Break, deepens, grows or lays a status as it forms: %s" % [also])
	var lays: Dictionary = consts.get("FORM_LAYS", {})
	ok(not lays.is_empty() and lays.values().all(func(v): return String((v as Array)[0]) == "stunned"),
		"§1: a `FORM_LAYS` row lays something other than a Stun: %s" % [lays])
	# THE PRIMER's ONE WRITER: the one line that lays it is `_prime_ruin`'s, and the Ruin's gain and the forming both call it.
	var bat := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var lay_line := "_apply_status(target, \"ruin_primed\", 1)"
	var at := bat.find(lay_line)
	var owner := bat.rfind("\nfunc ", at)
	var owner_name := bat.substr(owner + 6, bat.find("(", owner) - owner - 6) if owner >= 0 else ""
	print("    the primer's lay: %d line(s), in `%s`" % [bat.count(lay_line), owner_name])
	ok(bat.count(lay_line) == 1 and owner_name == "_prime_ruin",
		"§1: the primer is laid in %d place(s), the first in `%s` — not `_prime_ruin` alone" % [bat.count(lay_line), owner_name])
	ok(bat.contains("_prime_ruin(target, st)") and bat.contains("_prime_ruin(target, target.status_stacks(\"ruin\"))"),
		"§1: the Ruin's gain or the forming does not lay the primer through its one writer")
	ok(Glossary.entry("status_reckoning").size() > 0 and String(Glossary.entry("status_reckoning").get("term", "")) == "Reckoning",
		"§1: the glossary has no Reckoning at the id its chip reads")
	var cj := String(Glossary.entry("conjunctions").get("long", ""))
	ok(cj.contains("SIX ARE KNOWN SO FAR") and cj.contains("Reckoning, Ruin and Stunned"),
		"§1: the conjunctions entry does not name six, Reckoning among them")
	ok(not info.has(RETIRED_ID) and not conj.has(RETIRED_ID),
		"§1: Contagion's old id carries a row — its re-cut is built as Foxglove, so that is the re-cut built twice")


# ── §2 — IT FORMS ────────────────────────────────────────────────────────────

func _s2_forms() -> void:
	print("\n§2 — Ruin and Stunned meeting on one body make a Reckoning")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var hunt := _hero_key(scene, "hunter")
	var occ := _hero_key(scene, "cleric")
	ok(war != null and hunt != null and occ != null and foes.size() >= 3 and occ.has_engine("old_gods"),
		"§2: the board has no Warrior, Hunter and Occultist holding the Old Gods, and three foes")
	if war == null or hunt == null or occ == null or foes.size() < 3:
		await _done(scene)
		return
	var ro := _readout(scene)
	var rname := String(scene.STATUS_INFO["reckoning"][0])
	for order in [["ruin", "stunned"], ["stunned", "ruin"]]:
		var e: BattleUnit = foes[0] if order[0] == "ruin" else foes[1]
		_clean(e)
		var from := _log_text(scene).length()
		if order[0] == "ruin":
			_ruin(scene, e, 3)
		else:
			_stun(scene, e, war)
		ok(e.composition_of(String(order[0])).is_empty(), "§2 (%s first): one ingredient alone made something" % order[0])
		if order[1] == "ruin":
			_ruin(scene, e, 3)
		else:
			_stun(scene, e, war)
		var comp: Dictionary = e.composition_of("ruin")
		print("    %s then %s on %s: %s; Ruin x%d" % [order[0], order[1], e.unit_name, _ids(e), e.status_stacks("ruin")])
		ok(String(comp.get("id", "")) == "reckoning" and _ids(e).count("reckoning") == 1 and not _ids(e).has("ruin")
			and not _ids(e).has("stunned"), "§2 (%s first): the two did not become one Reckoning chip: %s" % [order[0], _ids(e)])
		ok(BattleUnit.tier_of(comp) == 2 and e.has_status("ruin") and e.has_status("stunned") and e.status_stacks("ruin") == 3,
			"§2 (%s first): the Reckoning is not second degree with both ingredients present, the Ruin at its three stacks" % order[0])
		ok(_log_text(scene).substr(from).contains("%s forms on %s" % [rname, e.unit_name]),
			"§2 (%s first): the log does not say the Reckoning formed" % order[0])
	ok(_rows(ro).size() == 2, "§2: the readout did not book both Reckonings: %s" % [_rows(ro)])
	var rider := String(scene.call("_conjunction_rider", "reckoning"))
	ok(rider.contains("primes its Ruin") and rider.contains("turn begins"), "§2: the chip's line does not say the half: %s" % rider)
	# THE CARDS THE DESIGN NAMED: a Warrior's Pommel Strike, cast on a marked body, makes it — its maker the Warrior.
	var e3: BattleUnit = foes[2]
	_clean(e3)
	_ruin(scene, e3, 2)
	var ps: Ability = scene.call("_find_ability", war, "Pommel Strike")
	ok(ps != null, "§2: the Warrior holds no Pommel Strike")
	if ps != null:
		war.resource = 9999
		war.cooldowns.clear()
		await scene._resolve(war, ps, e3, "good")
		Engine.time_scale = 50.0
		var c3: Dictionary = e3.composition_of("ruin")
		print("    Pommel Strike on a marked %s: %s, its maker %s" % [e3.unit_name, _ids(e3), c3.get("src_name", "")])
		ok(String(c3.get("id", "")) == "reckoning" and String(c3.get("src_name", "")) == war.unit_name and _primers(e3) == 1,
			"§2: Pommel Strike cast on a marked body did not make a primed Reckoning, its maker the Warrior: %s" % [_ids(e3)])
	# AND every Hunter's Snare Trap: its spring, at the body's next turn start, lays the Stun (`battle._snare_spring`).
	var e4: BattleUnit = foes[0]
	_clean(e4)
	_ruin(scene, e4, 2)
	var st: Ability = scene.call("_find_ability", hunt, "Snare Trap")
	ok(st != null, "§2: the Hunter holds no Snare Trap")
	if st != null:
		hunt.resource = 9999
		hunt.cooldowns.clear()
		await scene._resolve(hunt, st, e4, "good")
		Engine.time_scale = 50.0
		var set_ok := e4.has_status("snared") and e4.composition_of("ruin").is_empty()
		scene.call("_snare_spring", e4)
		var c4: Dictionary = e4.composition_of("ruin")
		print("    Snare Trap on a marked %s, sprung: %s, its maker %s" % [e4.unit_name, _ids(e4), c4.get("src_name", "")])
		ok(set_ok, "§2: Snare Trap set no snare on the marked body, or made something before it sprang: %s" % [_ids(e4)])
		ok(String(c4.get("id", "")) == "reckoning" and String(c4.get("src_name", "")) == hunt.unit_name and _primers(e4) == 1,
			"§2: a Snare Trap sprung on a marked body did not make a primed Reckoning, its maker the Hunter: %s" % [_ids(e4)])
		# AND IT BLASTS IN THE TURN START ITS SPRING FIRED (`_spring_primer_blast`, below the springs, above the Stun's branch):
		# the Stun's branch ticks the one-turn primer away, so a primer left for the next turn start would never be read.
		var hp4 := e4.hp
		var fell4: bool = scene.call("_spring_primer_blast", e4)
		var after4 := _ids(e4)
		e4.remove_status("stunned")
		e4.tick_statuses()
		print("    the spring's turn start: %d → %d health, %s; past the Stun's branch: %s, Ruin x%d" % [hp4, e4.hp, after4, _ids(e4),
			e4.status_stacks("ruin")])
		ok(not fell4 and e4.hp < hp4 and not after4.has("ruin_primed") and after4.has("reckoning")
			and e4.composition_of("ruin").is_empty() and e4.status_stacks("ruin") == 2,
			"§2: a Snare Trap's Reckoning did not blast in the turn start its spring fired, before the Stun's branch: %s" % [after4])
	# EVERY ROUTE A RUIN OR A STUN TAKES HOLD BY GOES THROUGH THE DOOR (the other ingredients' rule, widened at KZ): no script
	# writes either with `add_status` by name, or builds its entry by hand.
	var around: Array = []
	var read_n := 0
	for f in DirAccess.get_files_at("res://scripts"):
		if not String(f).ends_with(".gd"):
			continue
		read_n += 1
		for ln2 in preload("res://battle_source.gd").get_file_as_string("res://scripts/" + f).split("\n"):
			var code := String(ln2).split("#")[0]
			for sid in ["ruin", "stunned"]:
				if code.contains("add_status(\"%s\"" % sid) or code.contains("add_status('%s'" % sid) \
						or code.contains("\"id\": \"%s\", \"label\"" % sid):
					around.append("%s: %s" % [f, code.strip_edges()])
	print("    CHECKED %d scripts for a Ruin or a Stun written around the door: %d found" % [read_n, around.size()])
	ok(read_n >= 10 and around.is_empty(), "§2: a Ruin or a Stun is written around the status door: %s" % [around])
	await _done(scene)


# ── §3 — THE BILL COMES DUE ──────────────────────────────────────────────────

func _s3_the_bill() -> void:
	print("\n§3 — as it forms its Ruin is primed, once, whatever its count")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var occ := _hero_key(scene, "cleric")
	var mage := _hero_key(scene, "mage")
	var ro := _readout(scene)
	var threshold: int = int(scene.call("_ruin_threshold"))
	# WHATEVER ITS COUNT: one stack, and one short of the threshold — neither primed by the gain — each primed as it forms.
	for n in [1, threshold - 1]:
		var e: BattleUnit = foes[0]
		# The last pass's Reckoning ends as a lost turn ends it (its Stun consumed), so the readout closes its row: a wipe by hand
		# leaves it open, and the next forming would be booked to it (the readout books the first open row of an id on a body).
		if e.has_status("stunned"):
			e.remove_status("stunned")
		_clean(e)
		_ruin(scene, e, n)
		var pre := _primers(e)
		var from := _log_text(scene).length()
		_stun(scene, e, war)
		var said := _log_text(scene).substr(from)
		var comp: Dictionary = e.composition_of("ruin")
		print("    Ruin x%d, then a Stun: %s, primers %d (before %d); the chip: %s" % [n, _ids(e), _primers(e), pre,
			String(comp.get("rider", "")).replace("\n", " ")])
		ok(pre == 0 and _primers(e) == 1 and e.status_stacks("ruin") == n,
			"§3 (x%d): the forming did not prime the Ruin once, its stacks untouched (primers %d, x%d)" % [n, _primers(e), e.status_stacks("ruin")])
		ok(said.contains("The Old Gods take notice") and said.contains("its Ruin is primed"),
			"§3 (x%d): the log does not say the Old Gods took notice as it formed" % n)
		ok(String(comp.get("rider", "")).contains("it primed its Ruin"), "§3 (x%d): the chip does not say it primed its Ruin" % n)
		var rows := _rows(ro)
		ok(not rows.is_empty() and String(rows[-1].get("primed", "")) == "primed",
			"§3 (x%d): the readout did not book the primer: %s" % [n, rows.slice(-1)])
	# ONE BLAST, NOT TWO: a Ruin primed by its gain at the threshold takes no second primer as a Reckoning forms on it.
	var a: BattleUnit = foes[1]
	_clean(a)
	_ruin(scene, a, threshold)
	var gain_primed := _primers(a)
	_stun(scene, a, war)
	print("    Ruin x%d (primed by its gain: %d), then a Stun: %s, primers %d" % [threshold, gain_primed, _ids(a), _primers(a)])
	ok(gain_primed == 1 and _primers(a) == 1 and String(a.composition_of("ruin").get("id", "")) == "reckoning",
		"§3: a Ruin primed by its gain took a second primer, or made no Reckoning (primers %d)" % _primers(a))
	ok(String(a.composition_of("ruin").get("rider", "")).contains("primed\nalready") and String(_rows(ro)[-1].get("primed", "")) == "already",
		"§3: the chip or the readout does not say it was primed already")
	# AND THE OTHER ORDER: a Reckoning primed as it formed, whose Ruin then reaches the threshold, takes no second primer
	# (`_gain_ruin`'s own test: a primer standing, no second — one blast).
	var a2: BattleUnit = foes[1]
	_clean(a2)
	_ruin(scene, a2, threshold - 1)
	_stun(scene, a2, war)
	var formed2 := _primers(a2)
	_ruin(scene, a2, 1)
	print("    Ruin x%d, a Stun, then the threshold's stack: %s, primers %d (as it formed %d), Ruin x%d" % [threshold - 1, _ids(a2),
		_primers(a2), formed2, a2.status_stacks("ruin")])
	ok(formed2 == 1 and _primers(a2) == 1 and a2.status_stacks("ruin") == threshold,
		"§3: a Reckoning primed as it formed took a second primer at the threshold (primers %d)" % _primers(a2))
	# NO OCCULTIST STANDING: the Ruin laid while he stood, he falls, and a Stun lands — a Reckoning, and nothing primed.
	var b: BattleUnit = foes[2]
	_clean(b)
	_ruin(scene, b, 3)
	occ.dead = true
	_stun(scene, b, war)
	occ.dead = false
	print("    the Occultist fallen, a Stun on Ruin x3: %s, primers %d; the chip: %s" % [_ids(b), _primers(b),
		String(b.composition_of("ruin").get("rider", "")).replace("\n", " ")])
	ok(String(b.composition_of("ruin").get("id", "")) == "reckoning" and _primers(b) == 0
		and String(b.composition_of("ruin").get("rider", "")).contains("no Occultist stood")
		and String(_rows(ro)[-1].get("primed", "")) == "none",
		"§3: with no Occultist standing a Reckoning primed its Ruin, or did not say it could not")
	# ONCE, AS IT FORMS: a Stun and a Ruin laid again inside a standing Reckoning prime nothing.
	var c: BattleUnit = foes[0]
	_clean(c)
	_ruin(scene, c, 2)
	_stun(scene, c, war)
	c.remove_status("ruin_primed")
	_stun(scene, c, war)
	_ruin(scene, c, 1)
	print("    a Reckoning's primer taken, then a Stun and a Ruin again inside: %s, primers %d, Ruin x%d" % [_ids(c), _primers(c),
		c.status_stacks("ruin")])
	ok(_ids(c) == ["reckoning"] and _primers(c) == 0 and c.status_stacks("ruin") == 3,
		"§3: a Stun or a Ruin laid again inside a standing Reckoning primed it, or made a second chip: %s" % [_ids(c)])
	# A BOSS TAKES A STUN ONLY ONCE BROKEN (CR §1's one check) — or from a Perfect Pommel Strike.
	var d: BattleUnit = foes[1]
	for kind in ["unbroken", "broken"]:
		_clean(d)
		d.is_boss = true
		d.broken = kind == "broken"
		_ruin(scene, d, 2)
		_stun(scene, d, war)
		print("    an %s boss, a Stun on Ruin x2: %s, primers %d" % [kind, _ids(d), _primers(d)])
		if kind == "unbroken":
			ok(_ids(d) == ["ruin"] and _primers(d) == 0, "§3: an unbroken boss took the Stun and made a Reckoning: %s" % [_ids(d)])
		else:
			ok(_ids(d).has("reckoning") and _primers(d) == 1, "§3: a Broken boss made no primed Reckoning: %s" % [_ids(d)])
	_clean(d)
	d.is_boss = true
	_ruin(scene, d, 2)
	var ps: Ability = scene.call("_find_ability", war, "Pommel Strike")
	if ps != null:
		war.resource = 9999
		war.cooldowns.clear()
		await scene._resolve(war, ps, d, "perfect")
		Engine.time_scale = 50.0
	print("    a Perfect Pommel Strike on an unbroken boss's Ruin x2: %s, primers %d" % [_ids(d), _primers(d)])
	ok(ps != null and _ids(d).has("reckoning") and _primers(d) == 1,
		"§3: a Perfect Pommel Strike on an unbroken boss made no primed Reckoning: %s" % [_ids(d)])
	_clean(d)
	# A SEIZE's STUN MEETS THE DOOR: Chilled and Cripple on a body wearing a lone Ruin make a Seize, whose Stun makes a Reckoning.
	var s: BattleUnit = foes[2]
	_clean(s)
	_ruin(scene, s, 2)
	scene.call("_apply_status", s, "chilled", 3, 0, 0, mage)
	scene.call("_apply_status", s, "cripple", 3, 0, 0, war)
	print("    Ruin x2, then a Chill and a Cripple: %s, primers %d" % [_ids(s), _primers(s)])
	ok(_ids(s).has("seize") and _ids(s).has("reckoning") and _primers(s) == 1 and s.has_status("stunned"),
		"§3: a Seize forming on a lone Ruin did not make a primed Reckoning with its Stun: %s" % [_ids(s)])
	await _done(scene)


# ── §4 — THE BLAST ───────────────────────────────────────────────────────────

func _s4_the_blast() -> void:
	print("\n§4 — the blast at its body's next turn start, above the Stun's branch; the stacks stay")
	var bat := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var rb := bat.find("\nfunc _run_battle(")
	var rb_end := bat.find("\nfunc ", rb + 10)
	var body := bat.substr(rb, rb_end - rb)
	var blast_at := body.find("if not u.is_hero and u.has_status(\"ruin_primed\"):")
	var spring_at := body.find("_snare_spring(u)")
	var stun_at := body.find("if u.has_status(\"stunned\"):\n\t\t\tu.remove_status(\"stunned\")")
	var fall_at := body.find("\t\t_deadfall_tick(u)")
	var late_at := body.find("if _spring_primer_blast(u):")
	var drip_at := body.find("_suffering_tick(u)")
	print("    in `_run_battle`: the blast at %d, the snare's spring at %d, the deadfall at %d, the blast again at %d, the Stun's branch at %d; Suffering's drip at %d"
		% [blast_at, spring_at, fall_at, late_at, stun_at, drip_at])
	ok(rb >= 0 and blast_at >= 0 and spring_at > blast_at and fall_at > spring_at and late_at > fall_at and stun_at > late_at
		and drip_at >= 0 and drip_at < blast_at,
		"§4: the turn start does not fire a primed Ruin above a snare's spring, and again below the springs above the Stun's branch"
		+ " (or Suffering's drip is not above the first read)")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var e: BattleUnit = foes[0]
	_clean(e)
	_ruin(scene, e, 4)
	_stun(scene, e, war)
	var hp0 := e.hp
	var from := _log_text(scene).length()
	scene.call("_detonate_ruin", e)
	print("    the blast: %d → %d health; %s, primers %d, Ruin x%d" % [hp0, e.hp, _ids(e), _primers(e), e.status_stacks("ruin")])
	ok(e.hp < hp0 and _primers(e) == 0 and e.status_stacks("ruin") == 4 and _ids(e) == ["reckoning"]
		and _log_text(scene).substr(from).contains("Ruin detonates on %s" % e.unit_name),
		"§4: the blast did not land with its primer spent and every stack kept, the Reckoning standing")
	# THE STUN's BRANCH, as the turn start runs it: the Stun goes, the Reckoning ends, and the Ruin stands alone at its stacks.
	e.remove_status("stunned")
	print("    the Stun's branch: %s, Ruin x%d" % [_ids(e), e.status_stacks("ruin")])
	ok(_ids(e) == ["ruin"] and e.status_stacks("ruin") == 4,
		"§4: the Stun's branch did not end the Reckoning with the Ruin standing alone at its stacks: %s" % [_ids(e)])
	await _done(scene)


# ── §5 — THE DEPTH WRITER FINDS IT ──────────────────────────────────────────

func _s5_the_depth() -> void:
	print("\n§5 — the Ruin's depth is set where it stands, inside a Reckoning too; Transference in, out and onto a Stun")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var occ := _hero_key(scene, "cleric")
	for f0 in foes:
		_clean(f0)
	var a: BattleUnit = foes[0]
	_ruin(scene, a, 3)
	_stun(scene, a, war)
	a.set_ruin_stacks(7)
	print("    a Reckoning's Ruin set to 7: Ruin x%d, %s" % [a.status_stacks("ruin"), _ids(a)])
	ok(a.status_stacks("ruin") == 7 and _ids(a).has("reckoning"), "§5: `set_ruin_stacks` did not set the Ruin inside a Reckoning (x%d)" % a.status_stacks("ruin"))
	var tf: Ability = Classes.pool_ability("Transference")
	ok(tf != null, "§5: no Transference in the corpus")
	if tf == null:
		await _done(scene)
		return
	var bonus: int = int(scene.TRANSFERENCE_BONUS)
	# IN: four stacks from another foe onto the Reckoning's seven.
	var b: BattleUnit = foes[1]
	_ruin(scene, b, 4)
	occ.resource = 9999
	occ.cooldowns.clear()
	await scene._resolve(occ, tf, a, "good")
	Engine.time_scale = 50.0
	print("    Transference onto the Reckoning: Ruin x%d (want %d), %s; the other: %s" % [a.status_stacks("ruin"), 7 + 4 + bonus,
		_ids(a), _ids(b)])
	ok(a.status_stacks("ruin") == 7 + 4 + bonus and _ids(a).has("reckoning") and b.status_stacks("ruin") == 0,
		"§5: Transference onto a Reckoning did not join the stacks to the Ruin inside it")
	# OUT: the Reckoning's Ruin is the deepest mark, so it moves away, and its Stun stands alone.
	_clean(b)
	var c: BattleUnit = foes[2]
	_clean(c)
	occ.cooldowns.clear()
	await scene._resolve(occ, tf, c, "good")
	Engine.time_scale = 50.0
	print("    Transference out of the Reckoning: %s left; the target %s, Ruin x%d" % [_ids(a), _ids(c), c.status_stacks("ruin")])
	ok(a.has_status("stunned") and a.composition_of("stunned").is_empty() and not a.has_status("ruin")
		and c.status_stacks("ruin") >= 7 + 4 + bonus,
		"§5: Transference out of a Reckoning did not leave its Stun standing alone: %s" % [_ids(a)])
	# ONTO A STUN: a body Stunned alone takes the moved Ruin, and a Reckoning forms there, primed — one rule, not a case.
	_clean(c)
	_clean(a)
	_stun(scene, a, war)
	_ruin(scene, c, 4)
	occ.cooldowns.clear()
	await scene._resolve(occ, tf, a, "good")
	Engine.time_scale = 50.0
	print("    Transference onto a Stunned body: %s, primers %d, Ruin x%d" % [_ids(a), _primers(a), a.status_stacks("ruin")])
	ok(_ids(a).has("reckoning") and _primers(a) == 1 and a.status_stacks("ruin") >= 4 + bonus,
		"§5: Transference onto a Stunned body made no primed Reckoning: %s" % [_ids(a)])
	await _done(scene)

# THE SHARED RUIN, the depth writer's caller inside the blast: half a Reckoning's Ruin leaps to the deepest other mark, and the Ruin
# inside keeps the rest (a top-level walk set nothing there, so the share was a copy). Open Wound, its third caller, sits in
# `_run_battle`'s turn start, which no gate drives; it reads the same writer. On a board of its own, the Occultist wearing the rune
# seated by the spawn as a run seats a worn rune, never written onto the unit (`check_gw` §2's shape, at its ceiling).
func _s5b_shared_ruin() -> void:
	var sr_r: Dictionary = Runes.build("shared_ruin")
	sr_r["equipped"] = true
	var scene: Node = await Gate.spawn(self, PARTY, {"deterministic": true, "party": {2: {"runes": [sr_r]}}})
	Engine.time_scale = 50.0
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	var occ := _hero_key(scene, "cleric")
	for f0 in foes:
		_clean(f0)
	var a: BattleUnit = foes[0]
	var sh: BattleUnit = foes[1]
	_ruin(scene, a, 3)
	_stun(scene, a, war)
	a.set_ruin_stacks(7)
	_ruin(scene, sh, 2)
	ok(occ != null and occ.rune_shared_ruin > 0 and _ids(a).has("reckoning") and sh.status_stacks("ruin") == 2,
		"§5: the Shared Ruin's board seats no Occultist wearing it, or no Reckoning beside a second mark (rune %s, %s)" % [
			occ.rune_shared_ruin if occ != null else -1, _ids(a)])
	scene.call("_detonate_ruin", a)
	print("    the Shared Ruin out of a Reckoning's 7: Ruin x%d, the other x%d, %s" % [a.status_stacks("ruin"), sh.status_stacks("ruin"),
		_ids(a)])
	ok(a.status_stacks("ruin") == 4 and sh.status_stacks("ruin") == 5 and _ids(a).has("reckoning"),
		"§5: the Shared Ruin did not take its share off the Ruin inside a Reckoning (x%d, the other x%d)" % [a.status_stacks("ruin"),
			sh.status_stacks("ruin")])
	await _done(scene)


# ── §6 — THE RITE ────────────────────────────────────────────────────────────

# The enemy mender's rite, built off the data as the warband's own was (`check_ht`'s): no kind carries it since KJ, so the arm is
# driven with the Chanter's rite as the warband held it before KJ (`Gate.warband_before_kj()`), made an Ability as
# `Enemies.config` makes a kit's entry.
func _the_rite() -> Ability:
	var before: Dictionary = Gate.warband_before_kj().get("chanter", {})
	for ad in before.get("abilities", []):
		if String((ad as Dictionary).get("special", "")) != "cleanse_allies":
			continue
		var d: Dictionary = (ad as Dictionary).duplicate(true)
		d.erase("rung")
		for key in Enemies.AB_INT_KEYS:
			if d.has(key):
				d[key] = int(d[key])
		if String(d.get("target", "")) == "ally":
			d["target"] = Ability.Target.ALLY
		return Ability.make(d)
	return null


func _s6_the_rite() -> void:
	print("\n§6 — a mender's rite takes a Reckoning whole, and its primer with it")
	var scene: Node = await _board()
	var foes: Array = scene.get("enemies")
	var war := _hero_key(scene, "warrior")
	for f0 in foes:
		_clean(f0)
	var a: BattleUnit = foes[0]
	_ruin(scene, a, 3)
	_stun(scene, a, war)
	var rite := _the_rite()
	ok(rite != null, "§6: the Chanter's rite is not in the warband as it stood before KJ")
	if rite == null:
		await _done(scene)
		return
	var pre := _ids(a)
	var from := _log_text(scene).length()
	await scene.call("_resolve", foes[1], rite, foes[1], "good")
	Engine.time_scale = 50.0
	print("    before the rite: %s; after: %s" % [pre, _ids(a)])
	ok(pre.has("reckoning") and pre.has("ruin_primed") and _ids(a).is_empty()
		and _log_text(scene).substr(from).contains("Cleansing Rite strips"),
		"§6: the rite did not take the Reckoning whole and its primer with it: %s" % [_ids(a)])
	await _done(scene)


# ── §7 — THE DRAFT LABEL ─────────────────────────────────────────────────────

func _s7_the_label() -> void:
	print("\n§7 — the draft label names Reckoning's recipe")
	var ps := Array(Classes.conjunction_lines(Classes.pool_ability("Pommel Strike")))
	var sn := Array(Classes.conjunction_lines(Classes.pool_ability("Snare Trap")))
	var ca := Array(Classes.conjunction_lines(Classes.pool_ability("Covenant of Ash")))
	print("    Pommel Strike: %s; Snare Trap: %s; Covenant of Ash: %s" % [ps, sn, ca])
	ok(ps == [LINE], "§7: Pommel Strike (a Stun by its field) does not read Reckoning's recipe: %s" % [ps])
	ok(sn.has(LINE) and sn.has("Conjunction: Foxglove (Poison + Mocked)") and sn.size() == 2,
		"§7: Snare Trap (its spring's Poison and Stun) does not read Foxglove's and Reckoning's recipes: %s" % [sn])
	ok(ca == [LINE], "§7: Covenant of Ash (two Ruin as it binds) does not read Reckoning's recipe: %s" % [ca])
	# THE NAME, SWEPT AGAINST EVERY NAME THE GAME HOLDS (BR §1; `check_hp` §2f's populations and its reading of a near-miss).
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
	var kinds_foes: Dictionary = JSON.parse_string(preload("res://battle_source.gd").get_file_as_string("res://data/enemies.json"))
	for kind in kinds_foes:
		pop.append(["enemy", String((kinds_foes[kind] as Dictionary).get("unit_name", ""))])
		for fa in (kinds_foes[kind] as Dictionary).get("abilities", []):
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
		if nl == "reckoning" and not String(row[0]).ends_with(" id"):
			exact.append(tag_row)
		elif nl == "reckoning" or _near_name("reckoning", nl.replace("_", " ")):
			if not near.has(tag_row):
				near.append(tag_row)
	near.sort()
	var own_found := OWN_NAMES.filter(func(o): return pop.any(func(r): return "%s:%s" % [r[0], r[1]] == o))
	print("    CHECKED %d names in %d populations: %s" % [pop.size(), kinds.size(), kinds])
	print("    Reckoning: its own %s; exact elsewhere %s; near %s" % [own_found, exact, near])
	ok(pop.size() > 1300 and kinds.size() == 15 and kinds.values().all(func(cnt): return int(cnt) > 0),
		"§7: the sweep read %d names in %d populations (%s) — not the game's" % [pop.size(), kinds.size(), kinds])
	ok(own_found == OWN_NAMES and exact.is_empty(), "§7: the name Reckoning is not the status's own: own %s, elsewhere %s" % [own_found, exact])
	ok(near == NEAR_MISSES, "§7: Reckoning near-misses %s — the named set is %s" % [near, NEAR_MISSES])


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
	print("\n§8 — the documents say Reckoning is built")
	var master := _flat(preload("res://battle_source.gd").get_file_as_string("res://docs/master.html"))
	ok(master.contains("<tr><td>Reckoning</td>") and master.contains("Six are in the game"),
		"§8: master.html has no Reckoning row, or its conjunction block does not say six are in the game (LV: Pitchfire is the sixth)")
	var rules := preload("res://battle_source.gd").get_file_as_string("res://docs/design-rules.md")
	var c_at := rules.find("### Conjunctions: two afflictions on one body make a third [")
	var cblk := _flat(rules.substr(c_at, rules.find("\n### ", c_at + 10) - c_at)) if c_at >= 0 else ""
	var f_at := rules.find("### What a conjunction does as it forms goes through the status door [")
	var fblk := _flat(rules.substr(f_at, rules.find("\n### ", f_at + 10) - f_at)) if f_at >= 0 else ""
	ok(cblk.contains("Six ship") and cblk.contains("Reckoning (Ruin + Stunned)"),
		"§8: docs/design-rules.md's conjunction block does not say Reckoning is built, or still carries the marker")
	ok(fblk.contains("A Reckoning's primer is the Ruin's own") and fblk.contains("A trap's Reckoning blasts as it springs"),
		"§8: docs/design-rules.md's conjunction block does not say a Reckoning's primer is sourceless, or that a trap's Reckoning blasts as it springs")
	var state := preload("res://battle_source.gd").get_file_as_string("res://docs/state.md")
	var st_at := state.find("\n- **Conjunctions** — ")
	var st_bullet := state.substr(st_at, state.find("\n", st_at + 1) - st_at) if st_at >= 0 else ""
	ok(st_bullet.contains("Reckoning (Ruin+Stunned: primes the Ruin"), "§8: docs/state.md's conjunction block does not say Reckoning is built")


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
