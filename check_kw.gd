# BATCH KW — A COPIED FROSTBIND IS REFUSED, NOT ROUTED (the designer's ruling on HV §2c, answered in HX's brief; the
# designer's *Yes, Frostbind next*).
#
# What this gate asserts, section by section (`docs/reports/KW.md` has the working):
#
#   §1  THE REFUSAL, DRIVEN: Downwind standing, a Frostbind cast on two of three enemies — with the Carrion rune and
#       without, at a Good (Frostbind runs no bar: a debuff applier) — leaves the binding on the two it was laid on, each the
#       other's partner both ways, and on no third body; the log carries no copy of it.
#   §2  THE HOLD NEVER OUTLIVES THE LAYS: after the cast the carry is open again, and a Chill a hero lays on a bound body is
#       carried to the third.
#   §3  THE REFUSAL IS THE CARD's: the carry's own condition names no Frostbind (KW's reading 2). A Frostbind laid
#       through the door by anything but its card — nothing in the game lays one so — is carried, bound to nobody: printed,
#       never asserted, because that copy is the defect the ruling refused (`check_hv` §2a's population lays it so).
#   §4  THE WORDS: Downwind's card, its chip, its cast's line and master's row name the Frostbind beside the snare and the
#       lock; every line of the card inside the 44-character ceiling.
#   §5  THE RECORD: `CLAUDE.md`'s carrier bullet says the refusal is built and no longer that a copy is carried; the state's
#       RULED AND NOT BUILT says its last item is built, and holds no Frostbind item ruled and not built.
#   §6  THE SOURCE: Frostbind's two lays sit inside the held carry.
#   §9  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a player reads the third noun on the card — the
# designer's play reads that.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://kw_profile.json"
const SCRATCH_RELICS := "user://kw_relics.json"
# A Warden, a Cryomancer (Frostbind's lineage), an Occultist and a Survivalist (Downwind) — check_hv's board.
const PARTY := ["warden", "cryomancer", "occultist", "mystic"]
const GRADES := ["good"]   # Frostbind runs no bar (a pure debuff applier), so a Perfect cannot happen in play
const LINE_CEILING := 44

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH KW — A COPIED FROSTBIND IS REFUSED, NOT ROUTED")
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
	await _s1_the_refusal()
	await _s2_the_hold_ends()
	await _s3_the_positive_half()
	await _s4_the_words()
	_s5_the_record()
	_s6_the_source()
	Engine.time_scale = 1.0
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


func _board(opts: Dictionary = {}) -> Node:
	var o := {"deterministic": true}
	o.merge(opts, true)
	var scene: Node = await Gate.spawn(self, PARTY, o)
	Engine.time_scale = 50.0
	return scene


func _clear(scene: Node) -> void:
	if scene != null and is_instance_valid(scene):
		scene.queue_free()
	Engine.time_scale = 1.0
	await Gate.frames(self, 3)


func _hero(scene: Node, key: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if not (h as BattleUnit).is_companion and String((h as BattleUnit).hero_key) == key:
			return h
	return null


func _foes(scene: Node) -> Array:
	return (scene.get("enemies") as Array).filter(func(e): return not e.dead)


func _log_text(scene: Node) -> String:
	return String(scene.get("history").get_parsed_text())


func _engine(id: String) -> Dictionary:
	var r: Dictionary = Runes.build(id)
	r["equipped"] = true
	return r


# A clean body: no status, full health, an unbroken meter.
func _wipe(u: BattleUnit) -> void:
	u.statuses = []
	u.broken = false
	u.broken_pending = false
	u.pressure = 0
	u.max_hp = maxi(u.max_hp, 100000)
	u.hp = u.max_hp
	u._refresh_chips()


func _wipe_all(s: Node) -> void:
	for u in (s.get("heroes") as Array) + (s.get("enemies") as Array):
		if not u.dead:
			_wipe(u)
	(s.get("_holds") as Array).clear()


# Three bodies, the bound pair named apart: `_frostbind_partner` finds a partner by NAME, and the board seats two of one
# kind, so the pair is the first foe and the first foe whose name differs from it; the third is the one left, and shares
# the first's name — so the partner read from the second resolves to the first only because it stands first in the array,
# which §1 asserts both ways rather than assumes.
func _three(s: Node) -> Array:
	var f: Array = _foes(s)
	if f.size() < 3:
		return []
	var a: BattleUnit = f[0]
	var b: BattleUnit = null
	for e in f:
		if e != a and String(e.unit_name) != String(a.unit_name):
			b = e
			break
	if b == null:
		return []
	var c: BattleUnit = null
	for e2 in f:
		if e2 != a and e2 != b:
			c = e2
			break
	return [a, b, c]


# A Frostbind cast on `a` and `b` by the Cryomancer, with the Survivalist's Downwind standing.
func _bind(s: Node, a: BattleUnit, b: BattleUnit, grade: String) -> void:
	var mage: BattleUnit = _hero(s, "mage")
	var hunter: BattleUnit = _hero(s, "hunter")
	s._apply_status(hunter, "downwind", 4)
	var fb: Ability = Classes.pool_ability("Frostbind")
	s.set("second_target", b)
	mage.resource = 99999
	await s._resolve(mage, fb, a, grade)
	s.set("second_target", null)


# ── §1 — THE REFUSAL, DRIVEN ───────────────────────────────────────────────

func _s1_the_refusal() -> void:
	print("\n§1 — Downwind standing, a Frostbind binds its two and is copied onto no third")
	var drives := 0
	var unbound: Array = []
	var copied: Array = []
	var logged: Array = []
	var held: Array = []
	for carrion in [false, true]:
		var over := {}
		if carrion:
			over = {3: {"runes": [_engine("carrion")]}}
		var s: Node = await _board({"party": over})
		var hunter: BattleUnit = _hero(s, "hunter")
		ok(not carrion or int(hunter.rune_carrion) > 0, "§1: the Carrion board seats no Carrion rune")
		for grade in GRADES:
			_wipe_all(s)
			var abc: Array = _three(s)
			if abc.is_empty():
				continue
			var a: BattleUnit = abc[0]
			var b: BattleUnit = abc[1]
			var c: BattleUnit = abc[2]
			var lw := _log_text(s).length()
			await _bind(s, a, b, String(grade))
			drives += 1
			var tag := "%s, %s" % ["Carrion" if carrion else "plain", grade]
			if not (a.has_status("frostbind") and b.has_status("frostbind") and s._frostbind_partner(a) == b \
					and s._frostbind_partner(b) == a):
				unbound.append(tag)
			if c.has_status("frostbind"):
				copied.append("%s: %s carries one, partner '%s'" % [tag, c.unit_name,
					String(c.get_status("frostbind").get("partner", ""))])
			if _log_text(s).substr(lw).contains("Downwind: Frostbind carries"):
				logged.append(tag)
			if bool(s.get("_carry_withheld")):
				held.append(tag)
		await _clear(s)
	print("    CHECKED %d of %d drives (two boards, the Carrion rune and none): unbound %s, copied %s" % [drives, 2, unbound, copied])
	ok(drives == 2 and unbound.is_empty(), "§1: a Frostbind cast did not bind its two to each other: %s (%d of 2 drives)" % [unbound, drives])
	ok(copied.is_empty(), "§1: Downwind copied a Frostbind onto a third body: %s" % [copied])
	ok(logged.is_empty(), "§1: the log says Downwind carried a Frostbind: %s" % [logged])
	ok(held.is_empty(), "§1: the carry is still held after the cast: %s" % [held])


# ── §2 — THE HOLD NEVER OUTLIVES THE LAYS ──────────────────────────────────

func _s2_the_hold_ends() -> void:
	print("\n§2 — after the cast the carry is open: a Chill on a bound body reaches the third")
	var s: Node = await _board()
	_wipe_all(s)
	var abc: Array = _three(s)
	ok(not abc.is_empty(), "§2: the board holds no three bodies named apart")
	if abc.is_empty():
		await _clear(s)
		return
	var a: BattleUnit = abc[0]
	var c: BattleUnit = abc[2]
	await _bind(s, a, abc[1], "good")
	s._apply_status(a, "chilled", 3, 0, 0, _hero(s, "warrior"))
	print("    the third body after a Chill on a bound one: chilled %s, frostbind %s" % [c.has_status("chilled"), c.has_status("frostbind")])
	ok(c.has_status("chilled") and not c.has_status("frostbind"),
		"§2: a Chill laid after the cast was not carried to the third body — the carry stayed held — or that body carries a Frostbind")
	await _clear(s)


# ── §3 — THE POSITIVE HALF KEPT ────────────────────────────────────────────

func _s3_the_positive_half() -> void:
	print("\n§3 — the refusal is the card's: the carry's condition names no Frostbind")
	var s: Node = await _board()
	_wipe_all(s)
	var a: BattleUnit = _foes(s)[0]
	s._apply_status(_hero(s, "hunter"), "downwind", 4)
	s._apply_status(a, "frostbind", 3, 0, 0, _hero(s, "mage"))
	var others: Array = _foes(s).filter(func(f): return f != a and f.has_status("frostbind"))
	print("    [record] a Frostbind laid through the door by no card: %d copies, bound to %s — the defect the ruling refused, which no card makes" % [
		others.size(), str(others.map(func(f): return String(f.get_status("frostbind").get("partner", ""))))])
	await _clear(s)
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var at := src.find("if not _downwind_spreading and not _carry_withheld")
	var cond := src.substr(at, src.find(":\n", at) - at) if at >= 0 else ""
	ok(cond.length() > 40 and not cond.contains("frostbind"),
		"§3: the carry's condition names the Frostbind (%d chars read)" % cond.length())


# ── §4 — THE WORDS ─────────────────────────────────────────────────────────

func _s4_the_words() -> void:
	print("\n§4 — the card, the chip, the cast's line and master's row name the Frostbind")
	var dw: Ability = Classes.pool_ability("Downwind")
	var desc := String(dw.description) if dw != null else ""
	ok(desc.contains("A snare, Vendetta's lock and a Frostbind"), "§4: Downwind's card does not name the Frostbind beside the snare and the lock")
	var long: Array = []
	for ln in desc.split("\n"):
		if ln.length() > LINE_CEILING:
			long.append("%s (%d)" % [ln, ln.length()])
	print("    CHECKED %d lines of the card" % desc.split("\n").size())
	ok(desc != "" and long.is_empty(), "§4: a line of Downwind's card runs past %d characters: %s" % [LINE_CEILING, long])
	var s: Node = await _board()
	ok(String(s.STATUS_INFO["downwind"][3]).contains("Vendetta's lock and a Frostbind"),
		"§4: Downwind's chip does not name the Frostbind")
	var hunter: BattleUnit = _hero(s, "hunter")
	var lw := _log_text(s).length()
	hunter.resource = 99999
	await s._resolve(hunter, dw, hunter, "good")
	ok(_log_text(s).substr(lw).contains("nor Vendetta's lock, nor a Frostbind"),
		"§4: the cast's line does not name the Frostbind")
	await _clear(s)
	var master := _flat(preload("res://battle_source.gd").get_file_as_string("res://docs/master.html"))
	ok(master.contains("and a Frostbind chains only the two enemies it was laid on"),
		"§4: master.html's Downwind row does not name the Frostbind")


# ── §5 — THE RECORD ─────────────────────────────────────────────────────────

func _flat(t: String) -> String:
	var rx := RegEx.new()
	rx.compile("\\s+")
	return rx.sub(t, " ", true)


func _s5_the_record() -> void:
	print("\n§5 — the rule files say the refusal is built")
	var cm := _flat(preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md"))
	ok(cm.contains("its binding is laid with the carry held off") and not cm.contains("a copied Frostbind is still carried as a chip with no partner"),
		"§5: CLAUDE.md's carrier bullet does not say the Frostbind's refusal is built, or still says a copy is carried")
	var st := _flat(preload("res://battle_source.gd").get_file_as_string("res://docs/state.md"))
	ok(st.contains("its last item, the copied Frostbind's refusal, is built") and not st.contains("A COPIED FROSTBIND IS REFUSED, NOT ROUTED — RULED, NOT BUILT"),
		"§5: docs/state.md still holds the Frostbind's refusal ruled and not built, or does not say it is built")


# ── §6 — THE SOURCE ─────────────────────────────────────────────────────────

func _s6_the_source() -> void:
	print("\n§6 — Frostbind's two lays sit inside the held carry")
	# REFACTOR battle-resolve — THE ARM IS A FUNCTION NOW, `_special_frostbind` (`battle_specials_mage.gd`), read whole
	# through the door. It was the text from its case label in `_resolve_special` to the next arm's (`resonant_field`).
	var body := preload("res://battle_source.gd").function_text("_special_frostbind")
	var hold := body.find("_carry_withheld = true")
	var lay1 := body.find("_apply_status(fb_first, \"frostbind\"")
	var lay2 := body.find("_apply_status(fb_second, \"frostbind\"")
	var free := body.find("_carry_withheld = false")
	print("    the arm: %d chars; hold %d, lays %d and %d, release %d" % [body.length(), hold, lay1, lay2, free])
	ok(body != "" and hold >= 0 and hold < lay1 and lay1 < lay2 and lay2 < free,
		"§6: Frostbind's two lays are not inside the held carry")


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
