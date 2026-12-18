# BATCH LF — THE BATTERY FIXES: what LF built that no other gate holds.
#   §1 the Tollkeeper's Bell on an ORDINARY fight's card and in the run's tally, driven live: a fight won holding the
#      Bell, whose card's `+N gold` is the gold the purse took and the gold the summary books as earned (`check_gj` §4
#      holds the end boss's card);
#   §2 the floor's one-run clause, read where it lives (`docs/instrument-rules.md`, the Lane A floor and the recon rule);
#   §3 the runner's watchdog reading the clock (`run_battery.sh`'s `run_one`): a poll under a second, the bound in seconds;
#   §4 the five rows the battery audit found banded, exact in `baselines.json`, and the two carried reds gone — so a band
#      put back, or a red carried again, says so here.
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script check_lf.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SCRATCH_PROFILE := "user://lf_profile.json"
const SCRATCH_RELICS := "user://lf_relics.json"
const FRAME_CAP := 30000
const SEED := 20261206
const BELL := "tollbell"
# §4's rows: the four whose CHECK count was a band, and the three whose FAILURE count was carried above zero.
const EXACT_CHECKS := ["test_batch_an", "test_batch_bk", "check_hk", "check_iu"]
const NO_FAILS := ["test_rune_battle", "check_cm_live", "check_gj"]

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	seed(SEED)
	print("BATCH LF — THE BATTERY FIXES")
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
	await _s1_the_bell()
	_s2_the_floor()
	_s3_the_watchdog()
	_s4_the_rows()
	_s5_the_players_files()
	_g.report(self)


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fresh_meta() -> void:
	Profile.save_path = SCRATCH_PROFILE
	_remove(SCRATCH_PROFILE)
	Profile.loaded = false
	Relics.save_path = SCRATCH_RELICS
	var f := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	f.store_string("[]")
	f.close()
	Relics.loaded = false
	Relics.unlocked = []
	Relics.load_data()


func _is_battle(s: Node) -> bool:
	return s != null and s.get("battle_over") is bool


# ── §1 — THE BELL ON AN ORDINARY FIGHT'S CARD ─────────────────────────────────

func _s1_the_bell() -> void:
	print("\n§1 — the Bell: an ordinary fight's card says the gold that arrived, and the tally books it")
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		var key := String(_run.party[i]["key"])
		_run.awaken(i, Runes.engine_rune_id(String(Classes.class_engines(key)[0])))
	_run.specs_chosen = true
	_run.active = true
	if not (_run.active_relics as Array).has(BELL):
		_run.active_relics.append(BELL)
	var bell := int(_run.relic_add("victory_gold"))
	var hook := int(((Relics.POOL[BELL] as Dictionary).get("hooks", {}) as Dictionary).get("victory_gold", 0))
	ok(bell > 0 and bell == hook,
		"§1: the run holds the Bell and it pays %d a victory, not its own %d — the arms below would ask nothing" % [bell, hook])
	var gold_before := int(_run.gold)
	var earned_before := int((_run.tally as Dictionary).get("gold_earned", 0))
	# Through the fixture's door into the battle scene, with this run's own party; won on autoplay with the enemy's
	# attacks off (`check_hk` §1's switches).
	OS.set_environment("DOD_AUTOPLAY", "1")
	OS.set_environment("DOD_ENEMIES_OFF", "1")
	Gate.enter_battle(self, {"type": "fight", "enemies": _run.compose("fight")})
	await Gate.frames(self, 4)
	var s: Node = current_scene
	var guard := 0
	while _is_battle(s) and not bool(s.get("battle_over")) and guard < FRAME_CAP:
		Engine.time_scale = 100.0
		await process_frame
		guard += 1
	Engine.time_scale = 1.0
	await Gate.frames(self, 6)
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "")
	s = current_scene
	ok(_is_battle(s) and bool(s.get("battle_over")), "§1: the ordinary fight did not end (%d frames)" % guard)
	var body := "\n".join(Gate.texts(s)) if s != null else ""
	# BATCH LK §1 — the card's lead is one line under its title, *+N gold · the heroes recover N%.*, where the paragraph
	# read *+N gold. The heroes recover*: the figure is read off the same words.
	var gm := RegEx.create_from_string("\\+(\\d+) gold · the heroes recover").search(body)
	var paid := int(gm.get_string(1)) if gm != null else -1
	var moved := int(_run.gold) - gold_before
	var booked := int((_run.tally as Dictionary).get("gold_earned", 0)) - earned_before
	print("    the card said +%d gold; the purse moved %d; the tally booked %d earned; the Bell pays %d" % [paid, moved, booked, bell])
	ok(paid > bell and moved == paid,
		"§1: an ordinary fight's card says +%d gold and the purse moved %d — the Bell's coin is not on the card" % [paid, moved])
	ok(booked == moved,
		"§1: the tally booked %d gold earned and the purse took %d — the Bell's coin is not in the summary's earned line" % [booked, moved])


# ── §2 — THE FLOOR'S ONE-RUN CLAUSE ───────────────────────────────────────────

func _s2_the_floor() -> void:
	print("\n§2 — the floor: a recon on the frozen tree that lands, holding every line, is the pre-run")
	var ir := preload("res://battle_source.gd").get_file_as_string("res://docs/instrument-rules.md")
	var a := ir.find("\n- **LANE A, STRUCTURAL")
	var b := ir.find("\n- **LANE B, ", a + 5)
	var lane_a := ir.substr(a, b - a) if a >= 0 and b > a else ""
	ok(lane_a.contains("holds every line IS the pre-run") and lane_a.contains("no second whole run"),
		"§2: the Lane A floor no longer says a recon on the frozen tree that lands, holding every line, is the pre-run")
	ok(lane_a.contains("the pre-run runs as before"),
		"§2: the Lane A floor no longer says when the pre-run still runs on its own")
	var r := ir.find("**A RECON IS OWED WHEN THE GAME")
	var r_end := ir.find("\n\n", r)
	var recon := ir.substr(r, r_end - r) if r >= 0 and r_end > r else ""
	ok(recon.contains("one whole run of the tree that lands"),
		"§2: the recon rule's parenthesis no longer says the pre-run may be the recon itself")


# ── §3 — THE WATCHDOG READS THE CLOCK ─────────────────────────────────────────

func _s3_the_watchdog() -> void:
	print("\n§3 — the watchdog: a poll under a second, the bound counted in seconds")
	var sh := preload("res://battle_source.gd").get_file_as_string("res://run_battery.sh")
	var a := sh.find("\nrun_one() {")
	var b := sh.find("\n}\n", a)
	var body := sh.substr(a, b - a) if a >= 0 and b > a else ""
	var code := ""
	for ln in body.split("\n"):
		if not String(ln).strip_edges().begins_with("#"):
			code += String(ln) + "\n"
	var sl := RegEx.create_from_string("\\bsleep ([0-9.]+)")
	var polls: Array = []
	for m in sl.search_all(code):
		polls.append(float(m.get_string(1)))
	print("    run_one's polls: %s" % str(polls))
	ok(not polls.is_empty() and polls.all(func(x): return float(x) < 1.0),
		"§3: run_one's watchdog sleeps %s between polls — a target is read up to that late" % str(polls))
	ok(code.contains("SECONDS - start > limit") and not code.contains("waited +="),
		"§3: run_one's bound is not read off the shell's clock — it counts turns of its loop")


# ── §4 — THE ROWS ─────────────────────────────────────────────────────────────

func _s4_the_rows() -> void:
	print("\n§4 — the rows: no band where the battery audit found one, no red carried")
	var j = JSON.parse_string(preload("res://battle_source.gd").get_file_as_string("res://baselines.json"))
	var rows: Dictionary = (j as Dictionary).get("targets", {}) if j is Dictionary else {}
	var banded: Array = []
	for t in EXACT_CHECKS:
		var c: Array = (rows.get(t, {}) as Dictionary).get("checks", [])
		if c.size() != 2 or int(c[0]) != int(c[1]):
			banded.append("%s %s" % [t, str(c)])
	ok(banded.is_empty(), "§4: a check count is a band again — %s" % ", ".join(banded))
	var carried: Array = []
	for t in NO_FAILS:
		var row: Dictionary = rows.get(t, {})
		var f: Array = row.get("fails", [])
		if f.size() != 2 or int(f[0]) != 0 or int(f[1]) != 0 or row.has("flake"):
			carried.append("%s %s%s" % [t, str(f), " (a flake allowance)" if row.has("flake") else ""])
	ok(carried.is_empty(), "§4: a failure is carried again — %s" % ", ".join(carried))
	print("    CHECKED %d rows exact and %d rows with no failure carried" % [EXACT_CHECKS.size() - banded.size(),
		NO_FAILS.size() - carried.size()])


# ── §5 — THE PLAYER'S FILES ───────────────────────────────────────────────────

func _s5_the_players_files() -> void:
	print("\n§5 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	var moved: Array = []
	for p in _player:
		var was: Array = _player[p]
		var had_now := FileAccess.file_exists(p)
		if had_now != bool(was[0]):
			moved.append("%s %s" % [p, "appeared" if had_now else "vanished"])
		elif had_now and FileAccess.get_file_as_bytes(p) != was[1]:
			moved.append("%s was rewritten" % p)
	ok(_player.size() == 3 and moved.is_empty(), "§5: %s" % ("; ".join(moved) if not moved.is_empty() else
		"%d of the player's three files were read" % _player.size()))
