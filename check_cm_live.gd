# BATCH CM — the LIVE-PATH gate for §2, and it exists because the sims cannot
# reach this code. It spawns a real non-autoplay battle with a Warden, drives an
# enemy attack into him, and measures what the brace does to the blow.
#
# **BATCH LF — REPAIRED TO INTENT, ARM BY ARM (the battery audit's ruling 4 (a),
# taken on LF's reading of the designer's *Yes, start it*).** Under a gate nobody can press
# (`_nobody_can_press()` is true headless), so `_defensive_brace` takes the bot's
# roll on every attack and the bar never opens through one: from IE to LF four
# arms here were red on every run and a fifth, decided by the dice, was red on nearly every run. Each arm now asks
# its question where the question can be asked:
# - THE BAR is driven the way the brace calls it, `_run_skill_check(false,
#   "defensive", {})`, as `check_fh` §7 drives it — it appears, says INCOMING,
#   carries no Cancel and grades a centred press Perfect;
# - THE MITIGATION is read off the attack path itself: every attack on the
#   Warden is CLASSIFIED by its outcome — the `→ Braced` line the brace logs —
#   never hoped for, so a braced sample is one the brace really paid on;
# - THE BREAK HALF is exact per sample (it carries no roll), the damage half a
#   mean ratio (the strike's variance roll stands);
# - SLOPPY AND GOOD are the same blow because neither grade is Perfect and the
#   brace pays on Perfect alone — read off the bar and off that one line.
#
# It runs a SCENE-less --script SceneTree, so it parks on the first
# process_frame the way test_batch_ce does (autoloads are not in the tree during
# _initialize).
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_cm_live.gd
extends SceneTree

# BATCH DB — the battle fixture and the tally are authored ONCE, in
# `gate_fixture.gd`. This gate had its own copy of both until this batch.
const Gate = preload("res://gate_fixture.gd")

const SAMPLES := 40
# BATCH LF — THE ARITHMETIC BEFORE THE CHOICE (DE §4): which of the Warden's
# attacks the brace pays on is the bot's draw, `randf() < DEF_BOT_PERFECT`, one
# in five. Over WARDEN_ATTACKS = 160 the braced count is Binomial(160, 0.2),
# mean 32; the odds it falls under MIN_EACH = 10 are about 2.3e-7, and under the
# seed below the draw is fixed until the content moves the stream (HR §6). The
# damage half carries the strike's variance roll, so the ratio's standard error
# is computed off the samples and printed beside it: the 0.06 is read against it.
# The Break half carries no roll and is read exactly. Each property is ONE arm
# over every sample, so the count never follows the draw.
const WARDEN_ATTACKS := 160
const MIN_EACH := 10
const BRACED := "→ Braced"

var _g := Gate.new()


# BATCH DB — the tally is the fixture's. This delegates rather than
# re-implements: FOUR gates' copies of this never counted a check at all.
func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	seed(20260817)
	# Determinism forced (the AK/AL/AR discipline) and NO Profile flags —
	# CQ §1 removed them from this copy first, and DB removed the other five.
	var scene: Node = await Gate.spawn(self,
		["warden", "pyromancer", "holy", "beastmaster"], {"deterministic": true})
	var warden: BattleUnit = null
	var other: BattleUnit = null
	for h in scene.get("heroes"):
		if h.is_companion:
			continue
		if h.has_engine("heavy_plating"):
			warden = h
		elif other == null:
			other = h
	var foe: BattleUnit = scene.get("enemies")[0]
	ok(warden != null, "the party has a Warden")
	ok(other != null, "the party has a hero who is not the Warden")
	if warden == null or other == null:
		_report()
		return

	# Who qualifies, decided by the one function that decides it.
	ok(scene._has_defensive_check(warden), "the Warden qualifies")
	ok(not scene._has_defensive_check(other), "a non-defensive hero does not")
	ok(not scene._has_defensive_check(foe), "an enemy does not")

	# BATCH LF — WHICH PATH EACH HALF ASKS. Nobody can press under a gate, so an
	# enemy's attack takes the bot's roll and the bar is driven below as the
	# brace calls it; the attacks after it are the bot's path, classified.
	ok(bool(scene._nobody_can_press()),
		"nobody can press under a gate — the attacks below would wait on a bar no device can press")

	# The bar appears, says the right thing, and carries NO Cancel button.
	var seen := await _bar(scene, 0.5)
	ok(bool(seen["bar"]), "the defensive bar appeared, called as the brace calls it")
	ok(String(seen["hint"]).contains("INCOMING"),
		"the bar's top line names the incoming blow (was: %s)" % seen["hint"])
	ok(bool(seen["no_cancel"]), "no Cancel button — a hero cannot decline to be attacked")
	ok(String(seen["grade"]) == "perfect",
		"a centred press on the defensive bar grades Perfect (was: %s)" % seen["grade"])

	# THE ATTACKS RUN AT GAME SPEED 50 (as `check_fx` §4(b) since LF): a blow's
	# arithmetic is read here, never a timed screen element, so the battle's waits
	# are only waiting. Re-asserted every frame, because a Break's hitstop writes
	# 1.0 back, and set back to 1.0 before the bar is pressed again below.
	var fast := func(): Engine.time_scale = 50.0
	process_frame.connect(fast)
	Engine.time_scale = 50.0
	# ...and it does NOT brace anybody else: the same attacks on another hero
	# log no brace at all, while the Warden's below log some.
	var other_braced := 0
	for _i in SAMPLES:
		if bool((await _attack(scene, foe, other))["braced"]):
			other_braced += 1
	ok(other_braced == 0,
		"no brace when the blow is aimed at another hero (%d of %d attacks braced)" % [other_braced, SAMPLES])

	# The measurement: the same attack on the Warden, every sample classified by
	# what the brace did to it. Heavy Plating's block climb is neutralised by the
	# fixture's deterministic dice, so the samples are comparable.
	var dmg_b := 0.0
	var dmg_p := 0.0
	var sq_b := 0.0
	var sq_p := 0.0
	var bd_b: Array = []
	var bd_p: Array = []
	for _i in WARDEN_ATTACKS:
		var r: Dictionary = await _attack(scene, foe, warden)
		if bool(r["braced"]):
			dmg_b += float(r["lost"])
			sq_b += float(r["lost"]) * float(r["lost"])
			bd_b.append(int(r["bd"]))
		else:
			dmg_p += float(r["lost"])
			sq_p += float(r["lost"]) * float(r["lost"])
			bd_p.append(int(r["bd"]))
	process_frame.disconnect(fast)
	Engine.time_scale = 1.0
	var nb := bd_b.size()
	var np := bd_p.size()
	print("  %d attacks on the Warden: %d braced, %d not; on the other hero %d of %d braced" % [
		WARDEN_ATTACKS, nb, np, other_braced, SAMPLES])
	ok(nb >= MIN_EACH and np >= MIN_EACH,
		"the Warden's attacks held %d braced and %d unbraced samples — each half needs %d" % [nb, np, MIN_EACH])
	if nb == 0 or np == 0:
		_report()
		return
	var mean_b := dmg_b / nb
	var mean_p := dmg_p / np
	var ratio: float = mean_b / maxf(mean_p, 1.0)
	# The ratio's standard error, off each half's own spread (delta method).
	var se_b := sqrt(maxf(sq_b / nb - mean_b * mean_b, 0.0) / nb) / maxf(mean_b, 1.0)
	var se_p := sqrt(maxf(sq_p / np - mean_p * mean_p, 0.0) / np) / maxf(mean_p, 1.0)
	var se := ratio * sqrt(se_b * se_b + se_p * se_p)
	print("  damage taken a blow: braced %.2f | unbraced %.2f | ratio %.3f ± %.3f (want ~%.2f within 0.06)" % [
		mean_b, mean_p, ratio, se, scene.DEF_PERFECT_DMG])
	ok(mean_b < mean_p, "a Perfect brace takes less damage than no brace")
	ok(absf(ratio - scene.DEF_PERFECT_DMG) < 0.06,
		"the brace lands near x%.2f" % scene.DEF_PERFECT_DMG)
	# The Break half. It carries no roll at all, so it is asserted EXACT, sample by
	# sample: every unbraced blow's Break is one figure, and every braced one is
	# that figure through the brace's own rounding.
	var plain_bd := int(bd_p[0])
	var want_bd := int(round(plain_bd * scene.DEF_PERFECT_BD))
	print("  Break taken a blow: unbraced %s | braced %s (want %d)" % [str(_uniq(bd_p)), str(_uniq(bd_b)), want_bd])
	ok(plain_bd > 0 and bd_p.all(func(x): return int(x) == plain_bd),
		"every unbraced blow's Break is one figure (%s)" % str(_uniq(bd_p)))
	ok(bd_b.all(func(x): return int(x) == want_bd),
		"the brace's Break half lands near x%.2f — every braced Break %d (read %s)" % [
			scene.DEF_PERFECT_BD, want_bd, str(_uniq(bd_b))])

	# §2's central promise: SLOPPY IS IDENTICAL TO GOOD. The brace pays on a
	# Perfect grade and on nothing else, so a Good press and a Sloppy one both
	# leave the blow whole — read off the bar's grades and off the one line.
	var sloppy := await _bar(scene, 0.99)
	var good := await _bar(scene, 0.6)
	var body := _func_body(preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"), "_defensive_brace")
	# The window ends inside its own function (IT §3b): it opens on the header,
	# returns a boolean, and its last line is the brace's own return — the window
	# closes on the first line after the header that is neither blank nor indented.
	var whole := body.begins_with("func _defensive_brace(") and body.contains(") -> bool:") \
		and body.strip_edges(false, true).ends_with("\n\treturn braced")
	ok(whole, "the window read for `_defensive_brace` is not that function, whole (%d chars)" % body.length())
	# Every assignment to `braced` in it, whole: the bot's roll and the grade's one line, and nothing else — a clause
	# added to the grade's line, or a second line that braces on another grade, reds here (LF's control C3).
	var sets: Array = []
	var set_re := RegEx.create_from_string("^braced\\s*[|&+]?=[^=]")
	for ln in body.split("\n"):
		if set_re.search(String(ln).strip_edges()) != null:
			sets.append(String(ln).strip_edges())
	# The `contains` keeps the grade's line a pin the manifest sees (`build_pin_manifest.py` reads no Array literal).
	var one_line := body.contains("braced = grade == \"perfect\"") \
		and sets == ["braced = randf() < DEF_BOT_PERFECT", "braced = grade == \"perfect\""]
	print("  Sloppy press graded %s, Good press graded %s; the brace's assignments: %s" % [
		sloppy["grade"], good["grade"], str(sets)])
	ok(not ["", "perfect"].has(String(sloppy["grade"])) and not ["", "perfect"].has(String(good["grade"])) and one_line,
		"Sloppy and Good take the same blow — the check can only ever help")
	_report()


# BATCH DB — one shape for every gate: `NAME: N checks / M failures`.
func _report() -> void:
	_g.report(self)


# BATCH LF — the defensive bar, called as `_defensive_brace` calls it and
# pressed at `pos` (0.5 dead centre; 0.6 inside the Good window, outside the
# Perfect one; 0.99 the far end).
func _bar(scene: Node, pos: float) -> Dictionary:
	var out := {"bar": false, "hint": "", "no_cancel": true, "grade": "", "done": false}
	var task := func():
		out["grade"] = String(await scene._run_skill_check(false, "defensive", {}))
		out["done"] = true
	task.call()
	for _i in 400:
		if bool(out["done"]):
			break
		if bool(scene.sc_active):
			out["bar"] = true
			out["hint"] = String(scene.sc_hint.text)
			out["no_cancel"] = scene.sc_cancel == null
			scene.sc_pos = pos
			scene._grade_skill_check()
		await process_frame
	return out


# One enemy attack on `victim`, reset first, and what it did: health lost, Break
# taken, and whether the brace paid on it (the log's line, counted before and after).
func _attack(scene: Node, foe: BattleUnit, victim: BattleUnit) -> Dictionary:
	var ab: Ability = foe.abilities[0]
	victim.hp = victim.max_hp
	victim.pressure = 0
	victim.broken = false
	victim.broken_pending = false
	victim.refresh_bars()
	var before := victim.hp
	var log_before := String(scene.history.get_parsed_text()).count(BRACED)
	var done := [false]
	var task := func():
		await scene._resolve(foe, ab, victim, "good")
		done[0] = true
	task.call()
	for _i in 400:
		if done[0]:
			break
		await process_frame
	return {"lost": before - victim.hp, "bd": victim.pressure,
		"braced": String(scene.history.get_parsed_text()).count(BRACED) > log_before}


func _uniq(a: Array) -> Array:
	var out: Array = []
	for x in a:
		if not out.has(x):
			out.append(x)
	return out


# The function `fname` in `src`, from its header to the newline before the first
# line after it that is neither blank nor indented (IT §3b): the function, whole,
# and nothing after it.
func _func_body(src: String, fname: String) -> String:
	var at := src.find("func %s(" % fname)
	if at < 0:
		return ""
	var i := src.find("\n", at)
	while i >= 0 and i + 1 < src.length():
		var c := src[i + 1]
		if c != "\t" and c != " " and c != "\n":
			return src.substr(at, i - at)
		i = src.find("\n", i + 1)
	return src.substr(at)
