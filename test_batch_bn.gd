# test_batch_bn.gd — THE CRASH, AND THE GATE. Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_bn.gd
#
# NO --quit-after: it kills a --script run mid-way and prints nothing (the AN
# gotcha). This suite SPAWNS LIVE BATTLES, so it parks on the first
# process_frame (autoloads are not in the tree during _initialize) and does NOT
# want --fixed-fps 12 — nothing here runs a battle to completion, every check
# drives the hold machinery by hand.
#
# WHAT IT PROTECTS. §1 is a re-entrancy guard against a DETERMINISTIC two-body
# cycle, and the guard is the only thing preventing it: `_hold_release` chills
# its own target back to four stacks (Honed Shards) while `_hold_freeze` evicts
# and releases past the limit, so at a limit of 1 two enemies ping-pong until
# the stack limit. THREE OF THE CHECKS BELOW WOULD PASS ON BROKEN CODE IF THEY
# WERE WRITTEN THE OBVIOUS WAY, which is why each is built as its own scene:
#   · "the release does not re-freeze" is trivially true if the release never
#     applied the stacks at all — so the stack COUNT is asserted beside it;
#   · "the guard fixed the crash" is trivially true if the guard also refuses
#     every legitimate freeze — so the RE-ARM case is driven (an enemy parked
#     at the cap must still be freezable by a later chill);
#   · "Cryoclasm is unaffected" is trivially true if Cryoclasm never worked —
#     so the moved hold is asserted to LAND, not merely to be un-refused.
extends SceneTree

# BATCH DD — THE ONE AUTHORED BATTLE FIXTURE FOR THE SUITES. `_spawn` stood in
# 37 suites as 36 bodies and `_kill` in 14 as one; both are authored once now.
# This suite keeps its own SIGNATURE and delegates, so not one call site moved.
const Fixture = preload("res://suite_fixture.gd")
const Gate = preload("res://gate_fixture.gd")   # IT §3b: the one window helper (`block`, `within`, `comment_above`)

# §2's shipped value, and the whole point of the sweep: the rung-1 multiplier
# was chosen by measuring untalented completion at four values, not by guess.
const RUNG1_MULT := 0.50
const RUNG2_MULT := 1.00
const RUNG3_MULT := 1.30

var checks := 0
var fails: Array = []


func _initialize() -> void:
	# Children added in _initialize never fire _ready (root not ready) — park
	# on the first process_frame, the CLAUDE.md gotcha.
	_run.call_deferred()


func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails.append(msg)


func _src(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return preload("res://battle_source.gd").get_file_as_string(path) if f != null else ""


func _run() -> void:
	await process_frame
	Profile.save_path = "user://profile_batch_bn_test.json"
	Profile.loaded = false
	Profile.data = {}

	_source_guard()
	_difficulty_table()
	await _live_release_no_refreeze()
	await _live_eviction_completes()
	await _live_ice_lance_no_retake()
	await _live_cryoclasm_unaffected()
	await _live_rearm()
	await _live_guard_clears()
	_docs()

	# Restore the player's save byte-for-byte — the live half calls new_run.
	var scratch := "user://profile_batch_bn_test.json"
	if FileAccess.file_exists(scratch):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch))

	print("\n=== BATCH BN ===")
	print("checks: %d   failures: %d" % [checks, fails.size()])
	for f in fails:
		print("  FAIL: %s" % f)
	quit()


# ---------- §1 SOURCE: the shape of the guard ----------

func _source_guard() -> void:
	var src := _src("res://scripts/battle.gd")
	ok(src.contains("var _releasing := false"),
		"§1: the re-entrancy flag exists and is declared once")
	ok(src.count("var _releasing") == 1, "§1: ...exactly once")
	# ONE setter, ONE clearer. A second pair is how a flag starts leaking.
	ok(src.count("_releasing = true") == 1, "§1: exactly one site SETS the flag")
	ok(src.count("_releasing = false") == 1, "§1: exactly one site CLEARS it")
	# The wrapper is what makes the clear unconditional: GDScript has no
	# `finally` and the body carries an early return.
	ok(src.contains("_releasing = true\n\t_hold_release_body(target, reason)\n\t_releasing = false"),
		"§1: the flag brackets the body in ONE place, so no return path can leak it")
	ok(src.contains("func _hold_release_body("),
		"§1: ...and the body is its own function for that reason")
	# The early return is the FIRST thing _hold_freeze does. Below the dead /
	# already-frozen checks it would still be correct today, but it is above
	# them so no clause added later can slip in ahead of it.
	# RE-POINTED IN PLACE (Batch BT), AND THE QUESTION IS UNCHANGED: this check
	# exists to prove the re-entrancy guard is the FIRST thing `_hold_freeze`
	# does, so no clause added later can slip in ahead of it. BT gave the
	# function an optional `force` argument (defaulted off, threaded to
	# `_apply_status`) — a new PARAMETER, not a new clause — so the anchor moved
	# and the property it guards did not. The `force := false` in the signature
	# is asserted here rather than only in test_batch_ax, because a later batch
	# deleting the default would break every existing caller silently.
	var fz := src.find("func _hold_freeze(target: BattleUnit, src: BattleUnit, force := false) -> void:")
	ok(fz > 0, "§1: _hold_freeze is where it was (now carrying BT's defaulted `force`)")
	if fz > 0:
		var body := src.substr(fz, 700)
		var guard := body.find("if _releasing:")
		var dead := body.find("if target.dead or target.has_status(\"frozen\"):")
		ok(guard > 0 and dead > 0 and guard < dead,
			"§1: the guard is the FIRST gate in _hold_freeze")
	# THE RE-ARM IS A PROPERTY OF THE THRESHOLD CHECK AND IT WAS READ, NOT
	# ASSUMED (§1's first verification). It is `>= 4`, i.e. it reads BEING at
	# four rather than REACHING four, so an enemy parked at the cap with its
	# freeze refused is frozen by the very next chill. An `== 4` here would
	# make the guard leave enemies permanently unfreezable, which would be a
	# worse bug than the crash and a silent one.
	# BATCH IT §2 — RE-POINTED: the literal this read is a named constant now; the needle names it.
	ok(src.contains("if target.status_stacks(\"chilled\") >= BattleUnit.CHILLED_FREEZE_STACKS and not target.has_status(\"frozen\"):"),
		"§1: the flash-freeze threshold reads >= CHILLED_FREEZE_STACKS (AT the cap), not == (REACHING it)")
	# Cryoclasm moves a hold and is deliberately not a release. The guard can
	# only reach it if something in that branch sets the flag.
	# REFACTOR battle-resolve — RE-POINTED: Cryoclasm's arm is its own function now, `_special_cryoclasm`
	# (`battle_specials_mage.gd`), so the branch is anchored at its `func` line and its block is the function.
	var cc := src.find("func _special_cryoclasm(")
	ok(cc > 0, "§1: the Cryoclasm branch is where it was")
	if cc > 0:
		# BATCH IT §3b — RE-POINTED: 1800 characters ran 412 past the Cryoclasm arm into Stabilize's (the Vendetta shape), so
		# the absence of `_hold_release(` was asked of Stabilize's text too. The slice is the arm's own block, and says so.
		var cc_body := Gate.block(src, cc)
		ok(Gate.within(src, cc, cc_body), "§1: the Cryoclasm slice ends inside its own arm — it does not run into Stabilize's")
		ok(not cc_body.contains("_hold_release("),
			"§1: Cryoclasm still does NOT route through _hold_release")
		ok(cc_body.contains("_hold_freeze(target, attacker)"),
			"§1: ...and still ends in a freeze, which the guard must not refuse")
	# Both magnitudes the fix deliberately did NOT touch.
	ok(src.contains("const HOLD_RELEASE_STACKS := 1"),
		"§1: the release still comes back on 1 stack — no magnitude moved")
	# BATCH FX — ONE CHECK DELETED HERE (DG §2). It pinned Honed Shards' payload
	# (`honed_shards_ranks` 3) in `talents.gd`, as the second of the two
	# magnitudes BN's fix deliberately left alone. FX deleted the twelve spec
	# trees and the node with them, so that authored magnitude exists nowhere a
	# check can read it — no node of the one tree writes the field, and no rune
	# does. What survives of the question is asserted live: the release still
	# lands `HOLD_RELEASE_STACKS` plus the ranks, 1 + 3 = 4, with the retired
	# payload inlined (see RETIRED), and the first magnitude is pinned above.


# ---------- §2 THE LADDER ----------

func _difficulty_table() -> void:
	var run := root.get_node("/root/Run")
	ok(run != null, "§2: Run resolves")
	if run == null:
		return
	run.difficulty = "wanderer"
	ok(is_equal_approx(float(run.difficulty_mult()), RUNG1_MULT),
		"§2: rung 1 reads its NEW multiplier %.2f (got %.2f)" % [
			RUNG1_MULT, float(run.difficulty_mult())])
	ok(int(run.difficulty_rung()) == 1, "§2: ...and it is still rung 1")
	# RUNGS 2 AND 3 DO NOT MOVE, and this is asserted rather than assumed
	# because a batch that moved rung 1 is exactly where a later reader would
	# assume all three moved. Rung 2 IS the present balance byte for byte,
	# which is what keeps every BK-and-earlier row readable.
	run.difficulty = "warden"
	ok(is_equal_approx(float(run.difficulty_mult()), RUNG2_MULT),
		"§2: RUNG 2 IS UNTOUCHED at x1.00 — every pre-BN row still describes it")
	ok(int(run.difficulty_rung()) == 2, "§2: ...and is still rung 2")
	run.difficulty = "ruin"
	ok(is_equal_approx(float(run.difficulty_mult()), RUNG3_MULT),
		"§2: RUNG 3 IS UNTOUCHED at x1.30")
	ok(int(run.difficulty_rung()) == 3, "§2: ...and is still rung 3")
	# The two twists are not this batch's either.
	run.difficulty = "wanderer"
	# BATCH IM §1 RE-POINTED THESE THREE: the floor is two bands a rung (the safe slot's, the gambles'); rung 1's and
	# rung 2's are the floor's own split, so their twists are unchanged, and rung 3's safe slot is the one IM moved.
	ok(run.difficulty_def()["safe_band"] == [1, 2] and run.difficulty_def()["gamble_band"] == [3, 4]
			and not bool(run.difficulty_def()["fixed_modifier"]),
		"§2: rung 1's twists are unchanged (the floor's split at 2, no fixed modifier)")
	run.difficulty = "warden"
	ok(run.difficulty_def()["safe_band"] == [1, 3] and run.difficulty_def()["gamble_band"] == [4, 4]
			and not bool(run.difficulty_def()["fixed_modifier"]),
		"§2: rung 2's twists are unchanged (the floor's split at 3)")
	run.difficulty = "ruin"
	ok(int((run.difficulty_def()["safe_band"] as Array)[0]) >= 3
			and bool(run.difficulty_def()["fixed_modifier"]),
		"§2: rung 3's twists stand (its safe slot never mild since IM, fixed modifier on)")
	# DOD_SIM_DIFFICULTY still arms each rung — that is the env read, and it
	# goes through difficulty_id, which is also what makes Batch Y's ids resolve.
	ok(String(run.difficulty_id("wanderer")) == "wanderer"
			and String(run.difficulty_id("warden")) == "warden"
			and String(run.difficulty_id("ruin")) == "ruin",
		"§2: DOD_SIM_DIFFICULTY arms all three rungs by name")
	ok(String(run.difficulty_id("standard")) == "warden",
		"§2: ...and Batch Y's 'standard' still maps to rung 2")
	ok(String(run.difficulty_id("nonsense")) == "wanderer",
		"§2: an unknown id falls to rung 1 rather than crashing")
	var sim := _src("res://scripts/run_sim.gd")
	ok(sim.contains("run.difficulty_id(OS.get_environment(\"DOD_SIM_DIFFICULTY\"))"),
		"§2: RunSim still reads DOD_SIM_DIFFICULTY through the one resolver")
	# The multiplier reaches the game through exactly one door, and rung 1 is
	# the only one whose product moved.
	run.difficulty = "wanderer"
	var z1: float = float(run.zone_base_mult(1))
	ok(is_equal_approx(z1, float(run.ZONE_BASE_MULTS[0]) * RUNG1_MULT),
		"§2: zone_base_mult(1) carries the new rung-1 multiplier (got %.3f)" % z1)
	run.difficulty = "warden"
	ok(is_equal_approx(float(run.zone_base_mult(1)), float(run.ZONE_BASE_MULTS[0])),
		"§2: ...and rung 2 still multiplies the zone ladder by exactly 1")
	run.difficulty = "wanderer"


# ---------- live harness ----------

# BATCH FX — THE PAYLOADS THE RETIRED NODES CARRIED. FX deleted the twelve spec
# trees, so the three Cryomancer ids this suite learns are in no tree a hero can
# buy, and a learned id the member's tree does not hold applies NOTHING at the
# spawn — which is why every Honed Shards check went red, and why several more
# went on passing for the wrong reason: "the release does not re-freeze" and "a
# move is not a release" are trivially true of a release that lays no stacks and
# a Shockwave that cannot fire, which is exactly the trap this suite's header
# warns about. The FIELDS those nodes wrote and their read sites stand (dormant,
# not deleted). Each payload is copied verbatim from the retired node and rides
# the Cryomancer's tree as a fixture cell, so it reaches the unit through the
# SAME spawn path learning the node did (`Talents.apply_from_tree`, then
# `BattleUnit.setup`) — which is why "Honed Shards is learned and pays 3" still
# asks something.
#   FX: the payload the retired cr_razor_hone (Honed Shards) carried — the node
#       is deleted, the field and its read site (`_hold_release_body`) stand.
#   FX: the payload the retired cr_icy_veins (Shockwave) carried — the node is
#       deleted, the field and its read site (`_hero_shattered_tempo`) stand.
#   FX: the payload the retired cr_lance_focus (Focused Lance) carried — the node
#       is deleted; its edit to Ice Lance rides `apply_payload`'s live `ability`
#       arm. Nothing here casts Ice Lance (the id was learned for the Cryoclasm
#       GRANT that DO removed), so it is carried only to keep the board as measured.
const RETIRED := {
	"cr_razor_hone": {"name": "Honed Shards",
		"payload": {"stat": {"honed_shards_ranks": 3}}},
	"cr_icy_veins": {"name": "Shockwave", "payload": {"stat": {"shattered_tempo": 2.0}}},
	"cr_lance_focus": {"name": "Focused Lance",
		"payload": {"ability": "Ice Lance", "add": {"damage": 15, "pressure": 15}}},
}


# The Cryomancer's tree for a spawn: the one class tree, plus one fixture cell
# for every RETIRED id in `learned`, carrying that node's payload and nothing else.
func _tree_with_retired(spec: String, learned: Dictionary) -> Array:
	var tree: Array = Talents.generate_tree(spec, "")
	for id in learned:
		if RETIRED.has(id):
			tree.append({"id": String(id), "name": String(RETIRED[id]["name"]),
				"payload": (RETIRED[id]["payload"] as Dictionary).duplicate(true)})
	return tree


# Same shape as test_batch_as's: a real battle scene with the enemies' turns
# off, determinism forced rather than retried (the AK/AL/AR discipline).
# BATCH DO added `earned`. Cryoclasm used to arrive from `cr_lance_focus`'s
# GRANT; a talent may not grant an ability any more, so the card is a draft
# entry and a suite that needs it on the bar has to say so — which is what a
# player now has to do too.
# BATCH GS added `lineage` — Ice Lance left the Cryomancer's opening kit for his
# shelf, so a check that drives it seats the lineage's cards as DRAFTED (the
# fixture's `lineage_cards`) and finds the card BY NAME, after the class kit.
func _spawn(learned: Dictionary, lineup: Array, ty := "fight",
		earned: Array = [], lineage := false) -> Node:
	var opts := {"difficulty": "wanderer", "enemies": lineup, "node_type": ty,
		"talents": {1: learned.duplicate()}, "deterministic": true,
		"patch": {1: {"tree": _tree_with_retired("cryomancer", learned)}}}
	if not earned.is_empty():
		opts["bm"] = {1: earned}
	if lineage:
		opts["lineage_cards"] = true
	return await Fixture.spawn(self,
		["berserker", "cryomancer", "inquisitor", "beastmaster"], opts)


func _cryo(scene: Node) -> BattleUnit:
	for h in scene.get("heroes"):
		if not h.is_companion and h.has_engine("permafrost"):
			return h
	return null


# Stacks through the NORMAL door, so the freeze cascade behaves as it does in
# play — driving set_chilled_stacks directly would skip the very branch that
# calls _hold_freeze.
func _chill(scene: Node, foe: BattleUnit, src: BattleUnit, n: int) -> void:
	for _i in n:
		scene.call("_apply_status", foe, "chilled", 3, 0, 0, src)


# ---------- §1 LIVE ----------

# The half of the cycle that lives in _hold_release: the stacks still land, the
# freeze no longer does. THE STACK COUNT IS ASSERTED BESIDE THE FREEZE because
# "it did not re-freeze" is trivially true of a release that applied nothing.
func _live_release_no_refreeze() -> void:
	var scene := await _spawn({"cr_razor_hone": 1}, ["raider", "raider"])
	var cryo := _cryo(scene)
	ok(cryo != null, "the Cryomancer spawned")
	if cryo == null:
		scene.queue_free()
		await process_frame
		return
	ok(int(cryo.honed_shards_ranks) == 3, "Honed Shards is learned and pays 3")
	var foe: BattleUnit = scene.get("enemies")[0]
	foe.max_hp = 9999
	foe.hp = 9999
	_chill(scene, foe, cryo, 4)
	ok(scene.call("_is_held", foe), "four stacks put the enemy in a prison")
	scene.call("_hold_release", foe, "the test")
	ok(foe.status_stacks("chilled") == 4,
		"HONED SHARDS STILL LANDS: 1 + 3 = 4 stacks (got %d)" % foe.status_stacks("chilled"))
	ok(not foe.has_status("frozen"),
		"§1: ...AND THE RELEASE NO LONGER RE-FREEZES ITS OWN TARGET")
	ok(not scene.call("_is_held", foe), "§1: ...so the release is a real release")
	ok(not is_inf(foe.next_time), "...and the thawed enemy is back on the timeline")
	ok(not bool(scene.get("_releasing")), "the guard is down again once the release ends")
	scene.queue_free()
	await process_frame


# THE SEQUENCE THAT REPRODUCED THE OVERFLOW, RUN TO COMPLETION. Hold limit 1,
# Honed Shards learned, two enemies: freezing the second evicts the first,
# whose release used to re-freeze it, which evicted the second, and so on to
# the stack limit. Reaching the assertions below at all is half the check.
func _live_eviction_completes() -> void:
	var scene := await _spawn({"cr_razor_hone": 1}, ["raider", "archer"])
	var cryo := _cryo(scene)
	if cryo == null:
		scene.queue_free()
		await process_frame
		return
	ok(int(scene.call("_hold_limit")) == 1, "the Thaw lane holds exactly ONE")
	var foes: Array = scene.get("enemies")
	for f in foes:
		f.max_hp = 9999
		f.hp = 9999
	_chill(scene, foes[0], cryo, 4)
	ok(scene.call("_is_held", foes[0]), "the first enemy is held")
	_chill(scene, foes[1], cryo, 4)
	ok(true, "§1: THE TWO-ENEMY EVICTION RETURNS — no infinite recursion")
	ok(scene.get("_holds").size() == 1,
		"...with exactly one prison standing (got %d)" % scene.get("_holds").size())
	ok(scene.call("_is_held", foes[1]), "...and it is the NEWEST freeze that holds")
	ok(not scene.call("_is_held", foes[0]), "...while the evicted one is out")
	ok(not foes[0].has_status("frozen"),
		"THE EVICTED ENEMY IS NOT RE-FROZEN BY ITS OWN RELEASE")
	ok(foes[0].status_stacks("chilled") == 4,
		"...but it does carry Honed Shards' four stacks (got %d)" % \
			foes[0].status_stacks("chilled"))
	ok(not bool(scene.get("_releasing")), "the guard is down after the eviction")
	# AND IT STAYS BOUNDED. The cycle alternated between two bodies, so one
	# alternation proves nothing — drive several and assert the ledger never
	# grows and the flag never sticks.
	var bounded := true
	for i in 6:
		var a: BattleUnit = foes[i % 2]
		scene.call("_apply_status", a, "chilled", 3, 0, 0, cryo)
		if scene.get("_holds").size() != 1 or bool(scene.get("_releasing")):
			bounded = false
	ok(bounded, "§1: SIX MORE ALTERNATIONS and the ledger still holds exactly one")
	scene.queue_free()
	await process_frame


# The milder version of the same fault, which was never a crash: Ice Lance
# released a hold and instantly re-took it, so the release read as a no-op.
# BATCH GS — the lineage's cards are seated: Ice Lance is drafted off his shelf
# now, and "holds Ice Lance" asks that the drafted copy reached his bar.
func _live_ice_lance_no_retake() -> void:
	var scene := await _spawn({"cr_razor_hone": 1}, ["raider", "raider"], "fight", [], true)
	var cryo := _cryo(scene)
	if cryo == null:
		scene.queue_free()
		await process_frame
		return
	var foe: BattleUnit = scene.get("enemies")[0]
	foe.max_hp = 9999
	foe.hp = 9999
	_chill(scene, foe, cryo, 4)
	ok(scene.call("_is_held", foe), "the enemy is held before the Lance")
	var lance: Ability = null
	for ab in cryo.abilities:
		if ab.display_name == "Ice Lance":
			lance = ab
	ok(lance != null, "the Cryomancer holds Ice Lance")
	if lance != null:
		await scene.call("_resolve", cryo, lance, foe, "good", true)
		ok(not scene.call("_is_held", foe),
			"§1: ICE LANCE'S RELEASE IS NOT INSTANTLY RE-TAKEN")
		ok(not foe.has_status("frozen"), "...the enemy really is thawed")
		ok(foe.status_stacks("chilled") == 4,
			"...and Honed Shards still leaves it deep in the cold")
	scene.queue_free()
	await process_frame


# CRYOCLASM MUST BE UNAFFECTED. It MOVES a hold and is deliberately not routed
# through _hold_release, precisely so no release payoff fires — so the guard
# must never be up when its freeze runs. Asserting "not refused" alone would
# pass on an ability that does nothing, so the moved hold is asserted to LAND.
func _live_cryoclasm_unaffected() -> void:
	var scene := await _spawn({"cr_razor_hone": 1, "cr_lance_focus": 1, "cr_icy_veins": 1},
		["raider", "archer", "shaman"], "fight", ["Cryoclasm"])
	var cryo := _cryo(scene)
	if cryo == null:
		scene.queue_free()
		await process_frame
		return
	var foes: Array = scene.get("enemies")
	for f in foes:
		f.max_hp = 9999
		f.hp = 9999
	_chill(scene, foes[0], cryo, 4)
	ok(scene.call("_is_held", foes[0]), "the first prison stands")
	var clasp: Ability = null
	for ab in cryo.abilities:
		if ab.display_name == "Cryoclasm":
			clasp = ab
	ok(clasp != null, "Cryoclasm is in the kit")
	var untouched: float = foes[2].next_time
	if clasp != null:
		await scene.call("_resolve", cryo, clasp, foes[1], "good", true)
		ok(not scene.call("_is_held", foes[0]), "Cryoclasm empties the old prison")
		ok(scene.call("_is_held", foes[1]),
			"§1: THE GUARD DOES NOT TOUCH CRYOCLASM — the hold lands on the new target")
		ok(foes[1].status_stacks("chilled") == 4, "...carrying its stacks with it")
		ok(abs(foes[2].next_time - untouched) < 0.01,
			"A MOVE IS STILL NOT A RELEASE: Shockwave does not fire")
		ok(foes[0].status_stacks("chilled") == 1,
			"...and Honed Shards does not fire on a move either (got %d)" % \
				foes[0].status_stacks("chilled"))
	scene.queue_free()
	await process_frame


# THE VERIFICATION §1 ASKED FOR RATHER THAN ASSUMED, and the one whose failure
# would be silent and worse than the crash: an enemy parked at the chilled cap
# with its freeze refused must be freezable again by a later chill. It is,
# because the threshold reads `>= 4` — but a threshold is one edit away from
# `== 4`, so the behaviour is driven here rather than trusted.
func _live_rearm() -> void:
	var scene := await _spawn({"cr_razor_hone": 1}, ["raider", "archer"])
	var cryo := _cryo(scene)
	if cryo == null:
		scene.queue_free()
		await process_frame
		return
	var foes: Array = scene.get("enemies")
	for f in foes:
		f.max_hp = 9999
		f.hp = 9999
	_chill(scene, foes[0], cryo, 4)
	_chill(scene, foes[1], cryo, 4)      # evicts foes[0]; its re-freeze is refused
	ok(foes[0].status_stacks("chilled") == 4 and not foes[0].has_status("frozen"),
		"the evicted enemy is parked AT the cap with no freeze")
	# One more chill, well after the release has finished.
	scene.call("_apply_status", foes[0], "chilled", 3, 0, 0, cryo)
	ok(foes[0].has_status("frozen"),
		"§1: A PARKED ENEMY IS FREEZABLE AGAIN — the guard needs no re-arm")
	ok(scene.call("_is_held", foes[0]), "...and the new freeze is a real hold")
	ok(not scene.call("_is_held", foes[1]),
		"...which evicted the other prison, exactly as the limit says")
	scene.queue_free()
	await process_frame


# The flag must be down on EVERY exit path of the release, including the two
# early returns — a flag left standing refuses every freeze for the rest of the
# battle, which is a softer failure than the crash and just as fatal.
func _live_guard_clears() -> void:
	var scene := await _spawn({"cr_razor_hone": 1}, ["raider", "raider"])
	var cryo := _cryo(scene)
	if cryo == null:
		scene.queue_free()
		await process_frame
		return
	var foe: BattleUnit = scene.get("enemies")[0]
	var other: BattleUnit = scene.get("enemies")[1]
	ok(not bool(scene.get("_releasing")), "the flag starts down")
	# Path 1: releasing something that is not held returns before the flag.
	scene.call("_hold_release", foe, "not held at all")
	ok(not bool(scene.get("_releasing")),
		"a release of an unheld enemy leaves the flag down")
	# Path 2: the body's own early return — a DEAD target.
	foe.max_hp = 9999
	foe.hp = 9999
	_chill(scene, foe, cryo, 4)
	foe.dead = true
	scene.call("_hold_release", foe, "the test")
	ok(not bool(scene.get("_releasing")),
		"§1: the DEAD-target early return still clears the flag")
	ok(not scene.call("_is_held", foe), "...and the ledger is still trued up")
	# ...and a freeze still works afterwards, which is what a leak would break.
	other.max_hp = 9999
	other.hp = 9999
	_chill(scene, other, cryo, 4)
	ok(scene.call("_is_held", other),
		"§1: A FREEZE AFTER THAT RELEASE STILL WORKS — the flag did not stick")
	scene.queue_free()
	await process_frame


# ---------- DOCS ----------

func _docs() -> void:
	var doc := _src("res://docs/master.html")
	# BATCH BO re-pointed this in place. It is the SAME gate test_batch_ah and
	# test_batch_bb carry — three copies of one assertion, and all three must
	# move together or the batch that bumps master.html trips two suites it did
	# not touch.
	# BATCH CP §1 — RE-POINTED, AND THE PATTERN IS THE FINDING RATHER THAN THE
	# BUMP. This was a LITERAL stamp, so it passed for exactly one batch and had
	# to be hand-bumped forever; CJ's re-stamp turned five such checks red at
	# once and CK repaired those five while leaving these three. It asks the
	# question the comment above always said it was asking — was the doc touched
	# AT ALL — as a comparison against this suite's OWN batch code, so no bump is
	# ever owed again. (Two-letter batch codes sort lexically; a three-letter
	# code needs one more line.)
	var _stamp_at := doc.find("Last updated:")
	ok(_stamp_at >= 0, "master.html carries a Last-updated stamp")
	var _stamp := doc.substr(_stamp_at, 60)
	var _code_at := _stamp.find("(Batch ")
	var _stamped := _stamp.substr(_code_at + 7, 2) if _code_at >= 0 else ""
	ok(_stamped >= "BN",
		"...stamped no older than this suite's own batch (reads '%s')" % _stamped)
	# The number AND the reason it was chosen travel together, or the next
	# reader sees a float with no argument behind it.
	ok(doc.contains("&times;0.50") or doc.contains("×0.50"),
		"master.html's difficulty table reads the new rung-1 multiplier")
	ok(doc.contains("&times;1.00") or doc.contains("×1.00"),
		"...and rung 2 still reads x1.00 in the same table")
	# RE-POINTED AT docs/cleanup: the ladder's standing reference moved from
	# CLAUDE.md to docs/design-rules.md ("### The difficulty ladder"), a table.
	var claude := _src("res://docs/design-rules.md")
	# **RE-POINTED AT BATCH EA §2, FROM A BATCH CODE TO THE RULE.** It read
	# `claude.contains("BATCH BN")` with the message "CLAUDE.md carries a Batch
	# BN block". THERE IS NO BATCH BN BLOCK — CW's split ended batch narratives
	# in that file and DZ's prune removed the last of them, so this passed off
	# the DIFFICULTY LADDER's attribution line two assertions below and its
	# message described a structure that no longer exists. **A pin on a batch
	# code tests WHEN something was written; a pin on a rule tests that the
	# rule is still there.** What BN §2 actually put in `CLAUDE.md` is a
	# STANDING REFERENCE, and that heading is what is asserted now.
	ok(claude.contains("### The difficulty ladder ["),
		"docs/design-rules.md still carries the difficulty ladder as a STANDING REFERENCE")
	# RE-POINTED AT BATCH DF. CLAUDE.md STILL SAYS THIS — in other words. CW §1
	# dropped the narrative that carried the phrase, but the difficulty ladder
	# survived as a STANDING REFERENCE and says the same thing twice over: rung 1
	# is attributed to BN §2 and named as the ONLY number on the ladder chosen by
	# measurement, and rung 2 is "the present balance BYTE FOR BYTE". Anchor on
	# the surviving wording rather than on a phrase that no longer exists.
	# **AND THE FIRST NEEDLE WAS RE-POINTED AT EA §2 FOR THE SAME REASON, ONE
	# SHAPE IN.** It read `"BATCH BN §2 — WAS x0.70"` — a rule pin whose LITERAL
	# still carried a batch code, so the day that attribution is edited out this
	# would go red for a reason that has nothing to do with the claim. **The
	# claim is the NUMBER**, so the number is what it reads now. The other two
	# needles are untouched and are what make this an AND rather than a bare
	# presence check.
	ok(claude.contains("| 1 | Wanderer | x0.50 |")
			and claude.contains("| 2 | Warden | x1.00 | present balance byte for byte"),
		"docs/design-rules.md still says rung 1 alone moved and rung 2 is untouched")
	# The mechanism is kept after the fix, because the guard is the only thing
	# preventing it and a later batch could remove it for looking redundant.
	# RE-POINTED AT BATCH DF, FROM THE DOCUMENT TO THE SITE, AND THE QUESTION IS
	# WHY IT MOVED. The point was never "CLAUDE.md contains a string" — it was
	# that a later batch MEETS the guard before deleting it for looking
	# redundant. CW §1 dropped this batch's narrative; `battle.gd` did not, and
	# the block above the field writes the cycle out in full. That is the copy
	# an editor is actually standing in front of when the temptation arrives.
	var bsrc2 := _src("res://scripts/battle.gd")
	ok(bsrc2.contains("var _releasing := false")
			and bsrc2.contains("THE CYCLE `_releasing` BREAKS"),
		"battle.gd names the guard AND writes out the cycle it breaks, so a later batch meets it")
	# RE-POINTED AT THE ARCHIVE BY BATCH CE §5, AND THE OLD CHECK IS THE REASON
	# THE PATTERN EXISTS. It read `changelog.contains("Batch BN")` against the
	# LIVE file — and BATCH BZ split the changelog at a batch boundary, moving
	# everything up to and including BO out of the repo. The check went on
	# passing anyway, because a LATER entry names Batch BN in its own prose, so
	# it PASSED WITHOUT ITS SUBJECT BEING IN THE FILE AT ALL: a check that has
	# stopped asking its question, arriving without a throw to announce it.
	# CD reported both this and test_batch_bo's copy and deliberately did not
	# repair them; this is that repair, on the pattern CD gave test_batch_bb.
	#
	# THE PATH IS READ OUT OF THE LIVE CHANGELOG'S OWN HEADER rather than
	# hardcoded: BZ made both halves carry the other's full path precisely so a
	# reader could follow it, so this follows the repo's own pointer and a later
	# split moves it for free. `/changelog-archive.html</code>` WITH THE LEADING
	# SLASH is the anchor — the header names the file twice and the bare
	# filename comes first.
	#
	# THE ANCHOR IS THE `<h2>` HEADING, not the phrase, for the same reason
	# BATCH BE had to repair test_batch_bb's: a bare phrase is something a later
	# entry's prose can reproduce, and a heading is not.
	#
	# ONE CONSEQUENCE, STATED RATHER THAN BURIED: this suite now depends on a
	# file that is NOT IN VERSION CONTROL. On a machine without the archive it
	# FAILS LOUDLY, which is correct — a check that passed quietly when its
	# subject was missing is the exact fault this repair exists to close.
	var live_log := _src("res://docs/changelog.html")
	var mark := live_log.find("/changelog-archive.html</code>")
	ok(mark > 0, "the live changelog names the archive's full path")
	var open_at := live_log.rfind("<code>", mark) + 6
	var archive_path := live_log.substr(open_at,
		mark + "/changelog-archive.html".length() - open_at)
	var log_doc := _src(archive_path)
	ok(log_doc.length() > 100000,
		"the archive opens at %s (%d chars)" % [archive_path, log_doc.length()])
	ok(not live_log.contains("<h2>2026-08-13 &mdash; Batch BN"),
		"BZ moved this batch's entry OUT of the live changelog")
	ok(log_doc.contains("<h2>2026-08-13 &mdash; Batch BN"),
		"...and the archive carries the Batch BN entry")
	var notes := _src("res://docs/design-notes.md")
	ok(notes.contains("Batch BN"), "design-notes.md carries a Batch BN entry")
