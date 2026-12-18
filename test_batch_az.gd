# test_batch_az.gd — THE SHARPSHOOTER: PATIENCE. Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_az.gd
#
# NOTE: run it WITHOUT --quit-after. It spawns live battles, and --quit-after
# kills a --script run mid-way and prints nothing at all (the AN gotcha).
#
# What it pins:
#   §1 FOCUS HAS NO CEILING and its payoff CONVERTS at 100: past 100, 200 and
#      400 with the CHANCE stopping at the split and the MULTIPLIER taking over;
#      Deep Focus moving the split to 60; Spray of Arrows as the one node that
#      still hands the meter a number.
#   §1 COUP DE GRACE READS NO MORE THAN 200 FOCUS, however deep the meter runs,
#      and ONE SHOT fires at 200 and resets to 0.
#   §2 UNWAVERING CHANGED SIDES: the ramp rises by 10 to a cap of 50 and RESETS
#      on a switch — and no path halves Focus on a switch any more.
#   §3 THE TREE: 24 ids, 7/7/7 + 3 capstones, every final magnitude on the node
#      that owes it, every counter ADDITIVE at its read site.
#   §4 EXECUTIONER'S EYE <-> CONSISTENT AIM IS DISSOLVED (rows 4 and 5 of ONE
#      lane) and the two held together resolve to x2.0; TUNNEL VISION <-> SPRAY
#      OF ARROWS SURVIVES because row exclusivity enforces it.
#   §5 THE TROPHY-POOL COLLISION CANNOT ARISE: no Sharpshooter node grants an
#      ability, so he owes no AU §1 fallback in either direction.
#   §6 the four spec runes re-pointed onto live counters in the new units, the
#      three Hunter class-wide runes touching none of them, and Long Draw
#      resolved against Opening Volley's 150.
#   §7 THE BOT: it never switches while its mark lives, and Coup waits for the
#      reading cap.
#   NEGATIVE CONTROLS for the four that would fail silently: Focus past the
#      split still buying chance, Consistent Aim SETTING the multiplier instead
#      of subtracting, Unwavering surviving a target switch, and Coup reading
#      the whole meter.
# BATCH BM RE-POINTED THIS FILE IN PLACE, mechanically and in two ways only:
# the capstone SHELF moved from row 8 to row 9 (rows 1-8 are lane rows now),
# and the tree gained a ROW-8 NODE PER LANE, so 24 became 27. Every magnitude,
# every id and every question this file asks is otherwise untouched — the
# tables below are the batch's own record of its 24 nodes and stay that.
#
# BATCH FX REPAIRED THIS FILE IN PLACE, and every change is recorded AT ITS
# SITE (CQ §3: a stale assertion is repaired to intent, never deleted). FX
# deleted the twelve spec trees, and with them every node this file was written
# about: the Sharpshooter wears the ONE class tree now — twenty-seven nodes in
# three tiers of nine. What FX KEPT is every field those nodes wrote and every
# read site in `battle.gd` and `unit.gd`, and NINE of his nodes are precedents
# the one tree took whole (field AND magnitude). So:
#   * each LIVE section that learned a retired node wears that node's EXACT
#     payload (`RETIRED`, copied from the deleted tree) on his tree for that one
#     spawn, and every effect assertion is unchanged;
#   * §3's shape questions are asked of the one tree, and the 24 ids that used
#     to "survive" are asked what their survival was for — whether a SAVE
#     holding them still loads — which FX answers by dropping them;
#   * the nine precedents' magnitudes, and the tooltips of the eight that
#     carried a `scale`, are asked of the one-tree nodes that took them;
#   * every check whose subject was the deleted tree itself — a node's
#     magnitude, row, lane, capstone flag, text or tooltip scale — is DELETED
#     under DG §2's one exception, with the count at each site.
# FX DELETED 69 CHECKS HERE (519 -> 450): §3's shape 32, §3's magnitudes 33,
# and §4's pairs 4.
extends SceneTree

# BATCH DD — THE ONE AUTHORED BATTLE FIXTURE FOR THE SUITES. `_spawn` stood in
# 37 suites as 36 bodies and `_kill` in 14 as one; both are authored once now.
# This suite keeps its own SIGNATURE and delegates, so not one call site moved.
const Fixture = preload("res://suite_fixture.gd")
const Gate = preload("res://gate_fixture.gd")   # IT §3b: the one window helper (`subject`, `ends_inside`)


var checks := 0
var fails: Array = []
var _report: Array = []


func _initialize() -> void:
	# Children added in _initialize never fire _ready (root not ready) — park
	# on the first process_frame, the CLAUDE.md gotcha.
	_run.call_deferred()


func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails.append(msg)


func _run() -> void:
	await process_frame
	Profile.save_path = "user://profile_batch_az_test.json"
	Profile.loaded = false
	Profile.data = {}

	_tree_shape()
	_magnitudes()
	_additive_units()
	_conversion_math()
	_no_ability_grants()
	_rune_audit()
	_bot_policy_source()
	_exclusive_pairs()
	_docs()
	_negative_control_source()

	await _live_uncapped()
	await _live_conversion()
	await _live_deep_focus()
	await _live_crit_mult_pair()
	await _live_unwavering_ramp()
	await _live_overkill_keeps_focus()
	await _live_coup_cap()
	await _live_one_shot()
	await _live_opening_volley()
	await _live_spray_cap()

	if FileAccess.file_exists("user://profile_batch_az_test.json"):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path("user://profile_batch_az_test.json"))
	Profile.save_path = "user://profile.json"
	Profile.loaded = false
	Profile.data = {}

	for line in _report:
		print("  REPORT: %s" % line)
	print("test_batch_az: %d checks / %d failures" % [checks, fails.size()])
	for f in fails:
		print("  FAIL: %s" % f)
	quit(1 if fails.size() > 0 else 0)


# ---------- helpers ----------

func _tree() -> Array:
	return Talents.generate_tree("sharpshooter", "hunter")


func _node(id: String) -> Dictionary:
	return Talents.node_in_tree(_tree(), id)


func _payload(id: String) -> Dictionary:
	return _node(id).get("payload", {})


func _stat_of(id: String, field: String):
	return _payload(id).get("stat", {}).get(field, null)


func _hero(scene: Node, idx: int) -> BattleUnit:
	var hs: Array = scene.get("heroes")
	return hs[idx] if idx < hs.size() else null


# The Sharpshooter sits in the HUNTER slot (index 3).
#
# BATCH FX: a learned id the one tree no longer holds rides his `tree` as its
# retired payload (`_worn_tree`) — the fixture's `patch`, which is written after
# `sync_spec_hp` and before the battle reads the member.
#
# BATCH GS — AIMED SHOT AND HOLD BREATH LEFT HIS OPENING KIT FOR HIS SHELF: Lethal
# Aim runs on the Hunter's own Quick Shot, so the engine brings nothing. The live
# sections drive Aimed Shot's damage path (the crit multiplier, One Shot), so every
# spawn seats the lineage's cards as DRAFTED ones (`lineage_cards`) — the way a
# player now gets them — and each is found BY NAME, never by bar position.
func _spawn(learned: Dictionary, lineup := ["raider", "raider"]) -> Node:
	return await Fixture.spawn(self,
		["berserker", "pyromancer", "inquisitor", "sharpshooter"],
		{"enemies": lineup, "talents": {3: learned.duplicate()},
		"patch": {3: {"tree": _worn_tree(learned)}}, "deterministic": true,
		"lineage_cards": true})


# ── BATCH FX — THE PAYLOADS THE RETIRED NODES CARRIED ───────────────────────
# FX deleted the twelve spec trees. EVERY FIELD these nodes wrote was kept, and
# so was every read site — a field no node writes any more is DORMANT, not
# deleted — so the questions this file asks of those fields still have true
# answers. Each entry is the EXACT payload the node carried, copied from the
# tree FX removed: the node is deleted, the field and its read site stand.
const RETIRED := {
	# Deep Focus — the conversion point drops 40 (100 -> 60).
	"ss_deep_focus": {"stat": {"deep_focus": 40}},
	# Executioner's Eye — +0.50 of critical multiplier (x2.5).
	"ss_exec_eye": {"stat": {"lethal_eye_ranks": 50}},
	# Consistent Aim — -0.50 of critical multiplier, for +60% critical chance.
	"ss_consistent": {"stat": {"consistent_aim": 50, "crit_bonus": 0.6}},
	# Unwavering — +10 Focus a consecutive turn on one mark.
	"ss_unwavering": {"stat": {"unwavering": 10}},
	# Overkill — the carry keeps his Focus whole.
	"ss_overkill": {"stat": {"overkill": 1}},
	# One Shot — the threshold is 200 Focus.
	"ss_one_shot": {"stat": {"one_shot": 200}},
	# Opening Volley — he opens the fight holding 150 Focus.
	"ss_volley": {"stat": {"opening_volley": 150}},
	# Spray of Arrows — two extra enemies, and Focus caps at 50.
	"ss_spray": {"stat": {"spray": 2}},
}

# THE SHARPSHOOTER'S COUNTERS — every stat field his retired tree wrote. The tree
# is deleted and each of these still stands on `BattleUnit` with its read site,
# so "his counters" are these fields now, not the fields of the one tree every
# Hunter wears (`test_batch_ba` has named its spec's counters this way since BA).
const SS_COUNTERS := ["crit_bonus", "perfect_form", "deep_focus",
	"lethal_eye_ranks", "consistent_aim", "unwavering", "tunnel_vision",
	"pierce_bonus", "sundering_shot", "bonecracker_ranks", "opp_aim_step",
	"exposed_nerve", "no_cover", "overkill", "speed", "snap_shot",
	"muscle_memory_ranks", "opening_volley", "follow_through", "second_nature",
	"spray", "continuous_aim", "sunder_shot", "metronome", "one_shot",
	"through_and_through", "rapid_fire"]

# The one cell the saved member in `_migrated_talents` also holds: any id the
# live tree carries would do.
const LIVE_CELL := "tn_crit"


# The tree he wears for ONE spawn: the live class tree, plus the retired payload
# of every learned id the live tree no longer holds. It rides his `tree`, so the
# spawn applies it through the one door every node takes (`apply_from_tree` ->
# `apply_payload`) rather than as a field poked onto the unit afterwards — which
# would skip what the spawn does with it (Opening Volley's opening Focus, for one).
func _worn_tree(learned: Dictionary) -> Array:
	var t := Talents.generate_tree("sharpshooter", "hunter")
	for id in learned:
		if RETIRED.has(id) and Talents.node_in_tree(t, id).is_empty():
			t.append({"id": id, "payload": (RETIRED[id] as Dictionary).duplicate(true)})
	return t


func _ids(tree: Array) -> Array:
	return tree.map(func(t): return String(t["id"]))


# THE LOAD PATH'S OWN MIGRATION, driven on a member saved under the twelve
# trees: it holds every id in `ids` plus `LIVE_CELL`. Returns the talents the
# member comes out wearing. `Run` is an autoload, so it is fetched at RUNTIME (a
# --script harness cannot name one), and its party is put back afterwards.
func _migrated_talents(ids: Array) -> Dictionary:
	var run: Node = root.get_node("/root/Run")
	var kept: Array = run.party
	var learned := {LIVE_CELL: 1}
	for id in ids:
		learned[id] = 1
	run.party = [{"spec": "sharpshooter", "key": "hunter", "tree": [],
		"talents": learned}]
	run.call("_migrate_trees")
	var out: Dictionary = (run.party[0]["talents"] as Dictionary).duplicate()
	run.party = kept
	return out


func _kill(scene: Node) -> void:
	await Fixture.kill(self, scene)


# ---------- §3 the tree's shape ----------

# BATCH FX: `IDS` is still THIS BATCH'S RECORD OF ITS OWN 24 NODES — and every
# one of them is RETIRED, because FX deleted the twelve spec trees. The table
# stays: §3's save arm below asks each of these ids its question.
const IDS := ["ss_steady", "ss_perfect_form", "ss_deep_focus", "ss_exec_eye",
	"ss_consistent", "ss_unwavering", "ss_tunnel",
	"ss_piercer", "ss_sundering", "ss_bonecracker", "ss_opp_aim",
	"ss_exposed_nerve", "ss_no_cover", "ss_overkill",
	"ss_fletcher", "ss_snap", "ss_muscle", "ss_volley", "ss_follow",
	"ss_second_nature", "ss_spray",
	"ss_one_shot", "ss_tnt", "ss_rapid"]


func _tree_shape() -> void:
	var tree := _tree()
	# BATCH FX RE-POINTED THIS SECTION TO THE ONE TREE. The Sharpshooter wears the
	# one class tree now — twenty-seven nodes in three tiers of nine — so every
	# question below is asked of the tree he wears: its size, its ids, the rank
	# each node is worn at, where each node sits, that nothing in it is
	# exclusive, and how its levels are filled. Three questions were about a
	# shape the one tree does not have, and are deleted where they stood.
	ok(tree.size() == 27 and _ids(tree) == _ids(Talents.tree()),
		"the Sharpshooter wears the one class tree — 27 nodes (got %d)" % tree.size())
	var seen := {}
	for t in tree:
		var id := String(t["id"])
		ok(not seen.has(id), "id %s appears once" % id)
		seen[id] = true
		# RE-POINTED (FX): a node carries no rank of its own any more. The ledger
		# is what wears it, and it wears every node at exactly one
		# (`Talents.worn_learned`, the door `Profile.worn_talents` goes through).
		ok(not t.has("ranks")
			and int(Talents.worn_learned(tree, {id: true}).get(id, 0)) == 1,
			"%s is worn at a single rank" % id)
		# RE-POINTED (FX): rows 1-9 are gone; the level a node sits at is its TIER.
		var tier := int(t.get("tier", 0))
		ok(tier >= 1 and tier <= Talents.TIERS,
			"%s sits in a real tier 1-%d (got %d)" % [id, Talents.TIERS, tier])
		# Batch AI's structure, and FX's: nothing in the one tree is exclusive,
		# so no node may carry a stale `exclusive_with` pointing anywhere.
		ok(not t.has("exclusive_with"),
			"%s carries no stale exclusive_with — nothing in the one tree is exclusive" % id)
	# DELETED AT FX — 4 CHECKS: "three capstones", and for each of the three
	# "capstone X is on the capstone shelf". The shelf was the capstone ROW of a
	# spec tree; FX deleted the spec trees, and the one tree has no rows and no
	# capstone, so neither question has anything left to read.
	# RE-POINTED (FX): "lane X holds 8 rows" asked how the tree's levels are
	# filled. The one tree's levels are its three TIERS, nine nodes to each.
	for tier_n in range(1, Talents.TIERS + 1):
		var in_tier := Talents.tier_nodes(tree, tier_n).size()
		ok(in_tier == Talents.NODES_PER_TIER,
			"tier %d holds %d nodes (got %d)" % [tier_n, Talents.NODES_PER_TIER, in_tier])
	# RE-POINTED AND INVERTED (FX) — THE 24 IDS DID NOT SURVIVE. AZ asserted that
	# every one of them survives and re-specs in place because that is what let a
	# SAVED tree load with no save version moving (§9's promise). FX deleted all
	# 24 and kept the promise the other way: `Run._migrate_trees` swaps a saved
	# member's tree for the live one and DROPS every id it no longer holds, so a
	# resumed run wears nothing the tree cannot price and still no save version
	# moves. So each id is asked the question its survival answered — does a
	# save holding it still load clean — and the answer is that it is dropped,
	# never carried as a dead node.
	var migrated := _migrated_talents(IDS)
	for id in IDS:
		ok(not migrated.has(id),
			"id %s is retired with its tree: a saved run holding it migrates with it DROPPED" % id)
	# RE-POINTED (FX): "the 24 survive and BM added exactly 3" was the exact-count
	# arm of the loop above, and it still is — exactly the 24 go and exactly the
	# live cell the same member held stays, so the drop is the TREE's doing and
	# not a wipe that would pass every line of the loop.
	ok(migrated.size() == 1 and migrated.has(LIVE_CELL),
		"the migration drops exactly the 24 and keeps the live cell %s (kept %s)" % [
			LIVE_CELL, str(migrated.keys())])
	# DELETED AT FX — 27 CHECKS: "one node in <lane>:<row>", once per node, which
	# kept the picker's "choose one" band honest. FX retired the band with its
	# premise — no lanes, no rows, nothing exclusive, and a cell bought is a cell
	# worn — so there is no band left for a second node to crowd.
	# DELETED AT FX — 1 CHECK: "the three lane names are Precision / Penetration
	# / Pace" (EL §1 renamed the third). It read three deleted nodes' lanes, and
	# no tree has lanes now; the one place the names still live is a retired
	# rune's `lane` tag, which §6 still checks.


# ---------- §3 the magnitudes, final ----------

func _magnitudes() -> void:
	# RE-POINTED (FX) — NINE OF HIS NODES ARE PRECEDENTS OF THE ONE TREE. FX took
	# each one's FIELD AND MAGNITUDE unchanged (`talents.gd` names the precedent
	# above each node), so for these nine "is the final magnitude on the node
	# that owes it" still has a live answer: the node that owes it now is the
	# one-tree node that took it, and it pays the same number.
	ok(abs(float(_stat_of("tn_crit", "crit_bonus")) - 0.15) < 0.001,
		"More Crit Chance, Steady Hands' precedent: +15% critical chance")
	ok(abs(float(_stat_of("tn_pierce", "pierce_bonus")) - 0.30) < 0.001,
		"Armor Penetration, Armor Piercer's precedent: 30% of armor ignored")
	ok(_stat_of("tn_crack_guards", "sundering_shot") == 45,
		"Your Crits Crack Guards, Sundering Shot's precedent: 45 Break damage on a crit")
	ok(_stat_of("tn_kill_down", "bonecracker_ranks") == 40,
		"Kill What Is Down, Bonecracker's precedent: +40% against Broken enemies")
	ok(_stat_of("tn_no_miss", "no_cover") == 1,
		"You Cannot Miss, No Cover's precedent, is a BYPASS — a flag, with nothing to reprice")
	ok(abs(float(_stat_of("tn_speed", "speed")) - 18.0) < 0.001,
		"More Speed, Fletcher's Speed's precedent: +18 Speed")
	ok(_stat_of("tn_free_casts", "snap_shot") == 2,
		"Your First Casts of a Fight Are Free, Snap Shot's precedent: the first TWO abilities are free")
	ok(_stat_of("tn_crit_cooldown", "follow_through") == 2,
		"A Cooldown Ticks on a Crit, Follow-Through's precedent: crits tick every cooldown by 2")
	ok(_stat_of("tn_skip_cooldown", "rapid_fire") == 50,
		"A Chance to Skip a Cooldown Entirely, Rapid Fire's precedent: 50% of casts skip their cooldown")
	# DELETED AT FX — 17 CHECKS: the magnitudes of the nodes that are NOT
	# precedents — Perfect Form's 40, Deep Focus's 40, Executioner's Eye's 50,
	# Consistent Aim's 50 and its +0.60, Unwavering's 10, Tunnel Vision's 100,
	# Opportunist's Aim's 4.0, Exposed Nerve's 15, Overkill's flag and its text
	# ("keeps your Focus in full"), Muscle Memory's 30, Opening Volley's 150,
	# Second Nature's 4, Spray of Arrows' 2, One Shot's 200 and Through and
	# Through's flag. Their SUBJECT was the node, and FX deleted the tree that
	# held it; no node of the one tree writes any of these fields. Every FIELD
	# still stands with its read site, and the live sections below drive the ones
	# AZ measured, at these magnitudes, off `RETIRED`.
	# DELETED AT FX — 3 CHECKS: "ss_one_shot / ss_tnt / ss_rapid is a capstone".
	# The flag lived on the nodes of a deleted tree; the one tree has no capstone.
	# NO NODE STILL DESCRIBES A CEILING §1 removed — RE-POINTED (FX) to the tree
	# he wears now, node for node.
	for t in _tree():
		var d := String(t.get("desc", "")).to_lower()
		ok(not d.contains("focus cap"),
			"%s does not describe a Focus cap" % t["id"])
		ok(not d.contains("at maximum focus"),
			"%s does not say 'at maximum Focus'" % t["id"])
	# Every rendered tooltip must show the design value, not a stale one.
	# RE-POINTED (FX) FOR THE EIGHT PRECEDENTS THAT CARRIED A `scale`: the design
	# value each one rendered is the number the one-tree node that took it states
	# in its own text, so the question is asked of that text.
	# DELETED AT FX — 11 CHECKS: the same "<id> renders its {v}" for the eleven
	# scaled nodes that are NOT precedents (Perfect Form, Deep Focus,
	# Executioner's Eye, Unwavering, Tunnel Vision, Exposed Nerve, Muscle Memory,
	# Opening Volley, Second Nature, Spray of Arrows, One Shot). Their subject was
	# a deleted node's tooltip scale, and no text carries it now.
	var shown := {"ss_steady": ["tn_crit", "+15% critical chance"],
		"ss_piercer": ["tn_pierce", "ignore 30% of the target's armor"],
		"ss_sundering": ["tn_crack_guards", "45 Break damage"],
		"ss_bonecracker": ["tn_kill_down", "+40% damage against Broken"],
		"ss_fletcher": ["tn_speed", "+18 Speed"],
		"ss_snap": ["tn_free_casts", "first 2 abilities"],
		"ss_follow": ["tn_crit_cooldown", "cooldowns by 2"],
		"ss_rapid": ["tn_skip_cooldown", "50% chance"]}
	for id in shown:
		var text := Talents.desc_for(_node(String(shown[id][0])), 1)
		ok(text.contains(String(shown[id][1])) and not text.contains("{v}"),
			"%s's number renders on %s, the node that took it (%s not in \"%s\")" % [
				id, shown[id][0], shown[id][1], text])
	# DELETED AT FX — 2 CHECKS: "Deep Focus's tooltip renders the conversion point
	# as 60" and "Executioner's Eye's tooltip renders x2.5". Both rendered a
	# deleted node's scale, and neither node was a precedent.


# ---------- §6 the counters are ADDITIVE at their read sites ----------

func _additive_units() -> void:
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	# The magnitude lives in the payload; the read site applies no step.
	var pairs := {
		# BATCH EM — the rune half is summed at the site. Still a magnitude, and
		# the per-rank step below is still pinned absent.
		"0.01 * (attacker.bonecracker_ranks": "Bonecracker",
		"0.01 * attacker.exposed_nerve": "Exposed Nerve",
		"0.01 * attacker.tunnel_vision": "Tunnel Vision",
		"0.01 * attacker.rapid_fire": "Rapid Fire",
		"POWERSHOT_PCT_PER_POINT + attacker.opp_aim_step": "Opportunist's Aim",   # BATCH IT §2 — RE-POINTED: the literal this read is a named constant now; the needle names it.
		"20 + attacker.muscle_memory_ranks": "Muscle Memory",
		"_gain_focus(attacker, attacker.perfect_form + attacker.rune_perfect_form)":
			"Perfect Form",
		"take_hit(0, attacker.sundering_shot)": "Sundering Shot",
		# RE-POINTED IN PLACE BY BATCH BQ, and the question is unchanged: does
		# Follow-Through's counter reach the read site as the MAGNITUDE, with
		# no step applied on the way? BQ extracted the four hand-written
		# cooldown walks into one `_tick_cooldowns(u, turns, skip)`, so the
		# counter is now the `turns` ARGUMENT rather than a subtraction spelled
		# out inline. A step would have to appear in this call to break it,
		# which is exactly what this fragment still refuses.
		"_tick_cooldowns(attacker, attacker.follow_through)": "Follow-Through",
		"u.snap_shot > u.snap_used": "Snap Shot",
		"for _sp_i in attacker.spray:": "Spray of Arrows",
		"attacker.second_resource >= attacker.one_shot": "One Shot",
	}
	for frag in pairs:
		ok(src.contains(frag),
			"%s reads its counter additively (`%s`)" % [pairs[frag], frag])
	# The old ranked/flag forms must be GONE, or a magnitude silently changes.
	var dead := {
		"0.12 * attacker.bonecracker_ranks": "Bonecracker's per-rank step",
		"20 + 10 * attacker.muscle_memory_ranks": "Muscle Memory's per-rank step",
		"2.0 + 0.1 * attacker.lethal_eye_ranks": "Executioner's Eye's per-rank step",
		"4.0 if attacker.opp_aim > 0": "Opportunist's Aim as a flag",
		"attacker.rapid_fire > 0 and ab.cooldown > 0 and randf() < 0.35":
			"Rapid Fire's hard-coded 35%",
		"_focus_cap(attacker)": "One Shot reading a cap that no longer exists",
		"2 if attacker.second_nature > 0": "Second Nature's hard-coded 2",
	}
	for frag in dead:
		ok(not src.contains(frag), "the old form of %s is gone (`%s`)" % [dead[frag], frag])
	# `opp_aim_step` is a FLOAT and must stay OUT of STAT_INT_KEYS, or a rune
	# writing 4.0 would round with nothing crashing (AT's `conduit_step`,
	# AY's `wild_communion_step`). The three int magnitudes must stay IN it.
	ok(not Runes.STAT_INT_KEYS.has("opp_aim_step"),
		"opp_aim_step is NOT coerced to int — it is a float")
	for f in ["deep_focus", "perfect_form", "opening_volley"]:
		ok(Runes.STAT_INT_KEYS.has(f),
			"%s stays in STAT_INT_KEYS — an int magnitude needs it as much as a flag did" % f)
	var u := BattleUnit.new()
	ok(typeof(u.get("opp_aim_step")) == TYPE_FLOAT,
		"opp_aim_step is declared a float")
	ok(u.get("opp_aim") == null,
		"the old `opp_aim` flag is deleted, not left unreachable")
	ok(typeof(u.get("snap_used")) == TYPE_INT,
		"snap_used counts rather than flags")
	ok(typeof(u.get("same_target_turns")) == TYPE_INT,
		"the Unwavering streak has its own counter")
	u.free()


# ---------- §1 the conversion, as pure math on BattleUnit ----------

func _conversion_math() -> void:
	var u := BattleUnit.new()
	u.second_resource_name = "Focus"
	ok(BattleUnit.FOCUS_CONVERT == 100, "the conversion point is a fixed 100")
	ok(abs(BattleUnit.FOCUS_STEP - 0.005) < 0.0001,
		"one point of Focus buys 0.5%, either side of the split")
	# THE TABLE §1 NAMES: chance stops at the split, the multiplier takes over.
	# BATCH HB §4 RE-POINTED EVERY MULTIPLIER UP BY THE SHARPSHOOTER'S +0.5 (the
	# designer's +50% crit multiplier, written as points on Lethal Aim's own x2,
	# the unit every term of `lethal_crit_mult` is in): x2.5 below the split, and
	# the split still adds 0.5% of multiplier a point past it. The chance column
	# did not move. The literals are the ruling's figures, never the constant.
	for row in [[0, 0.0, 2.5], [50, 0.25, 2.5], [100, 0.50, 2.5],
			[200, 0.50, 3.0], [300, 0.50, 3.5], [400, 0.50, 4.0]]:
		u.second_resource = int(row[0])
		ok(abs(u.focus_crit_chance() - float(row[1])) < 0.0001,
			"%d Focus buys +%.0f%% critical CHANCE" % [int(row[0]), float(row[1]) * 100.0])
		ok(abs(u.lethal_crit_mult() - float(row[2])) < 0.0001,
			"%d Focus reads a multiplier of x%.1f (got x%.2f)" % [
				int(row[0]), float(row[2]), u.lethal_crit_mult()])
	# DEEP FOCUS MOVES THE SPLIT TO 60 — and it is a DROP, so the rune adds.
	u.deep_focus = 40
	ok(u.focus_convert() == 60, "Deep Focus moves the conversion point to 60")
	u.second_resource = 100
	ok(abs(u.focus_crit_chance() - 0.30) < 0.0001,
		"...so 100 Focus buys only +30% chance under it")
	ok(abs(u.lethal_crit_mult() - 2.70) < 0.0001,
		"...and the other 40 points are already force (x2.7 — HB's x2.5 plus 0.2)")
	u.deep_focus = 48  # node 40 + the Rune of the Deep Sight's 8
	ok(u.focus_convert() == 52,
		"node and rune SUM: 40 + 8 drops the split to 52")
	u.deep_focus = 500
	ok(u.focus_convert() == 1,
		"the conversion point is floored at 1 — it can never reach zero")
	u.free()
	_report.append("CONVERSION: 100 Focus = +50% chance / x2.0; 200 = x2.5; 300 = x3.0; 400 = x3.5")


# ---------- §5 the trophy-pool collision cannot arise ----------

func _no_ability_grants() -> void:
	# AU §1's rule runs BOTH ways: a tree node granting an owned ability falls
	# back, and a boss offering a tree-granted one is filtered. HIS TREE GRANTS
	# NOTHING — Powershot is the Hunter kit's, Aimed Shot and Hold Breath are
	# drafted off his shelf (BATCH GS — they left his opening kit), and Quick
	# Draw / Triple Shot / Coup de Grace / Pinning Shot / Called Shot are all
	# boss-trophy pool. So the collision cannot arise, and this RECORDS it
	# rather than leaving a reader to wonder whether his shelf was skipped.
	for t in _tree():
		var p: Dictionary = t.get("payload", {})
		ok(not p.has("grant_ability"), "%s grants no ability" % t["id"])
		ok(not p.has("new_ability"), "%s introduces no new ability" % t["id"])
		ok(not p.has("upgrade"),
			"%s owes no authored fallback (it grants nothing to collide)" % t["id"])
	# The other half: every trophy the pool offers him is absent from the tree.
	var tree_names := Talents.ability_names({"spec": "sharpshooter",
		"key": "hunter", "tree": _tree(), "talents": _learn_all()})
	for trophy in Classes.SPEC_POOLS["sharpshooter"]:
		ok(not tree_names.has(trophy),
			"the trophy %s is not also a tree grant" % trophy)
	# ...and the tree ADDS nothing to the list the action bar builds: fully
	# learned, it names exactly what an unlearned one does.
	var bare := Talents.ability_names({"spec": "sharpshooter", "key": "hunter",
		"tree": _tree(), "talents": {}})
	ok(tree_names.size() == bare.size(),
		"a fully-learned tree adds NO ability to the bar (%d vs %d)" % [
			tree_names.size(), bare.size()])
	for n in tree_names:
		ok(bare.has(n), "%s comes from the kit, not from a node" % n)


# RE-POINTED (FX): learns every node of the tree he wears now. It learned the 24
# table ids, against a member carrying NO `tree` — and `ability_names` walks the
# member's tree, so the grant half never reached a node at all. With the tree on
# both members it asks what it always meant to: a fully-learned tree adds nothing.
func _learn_all() -> Dictionary:
	var all := {}
	for t in _tree():
		all[String(t["id"])] = 1
	return all


# ---------- §6 the rune audit ----------

func _rune_audit() -> void:
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var usrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	var pool := {}
	for rid in Runes.ids():
		pool[rid] = Runes.config(rid)
	var ss_runes := ["deep_sight", "narrow_gap", "long_draw", "level_aim"]
	for id in ss_runes:
		ok(pool.has(id), "the rune %s is still in the pool" % id)
		var stats: Dictionary = pool[id].get("payload", {}).get("stat", {})
		for f in stats:
			# Every counter a rune writes must have a LIVE read site, or a later
			# batch that retires a node has to say so out loud (the AW rule).
			ok(src.contains(f) or usrc.contains(f) or f == "speed",
				"the rune %s writes %s, which is still read" % [id, f])
	# THE DEEP SIGHT IS THE ONE THAT COULD NOT PAY WHAT IT PAID (the AY Deep
	# Bond / AX Hollow Chalice situation): "Focus climbs to 150" has no
	# equivalent value once there is no ceiling. RE-POINTED, NOT DELETED — it
	# keeps the RELATIONSHIP, at a fifth of the node, exactly AY's ratio.
	var deep: Dictionary = pool["deep_sight"]["payload"]["stat"]
	# BATCH EM RE-KEYED THE RUNE SIDE IN PLACE. The charter disconnects runes
	# from the talent trees, so each clause below writes `rune_X` instead of
	# the node's `X` and the read site sums the pair. **NOT ONE MAGNITUDE
	# MOVED** — the question these checks ask is the same one, of the field
	# the rune now owns.
	ok(int(deep["rune_deep_focus"]) == 8,
		"the Deep Sight drops the conversion point 8 — a fifth of Deep Focus's 40")
	ok(int(deep["rune_perfect_form"]) == 20,
		"...and its second clause is untouched: crits still grant +20 Focus")
	ok(not String(pool["deep_sight"]["desc"]).contains("150"),
		"...and its desc was rewritten to the new units rather than left lying")
	var narrow: Dictionary = pool["narrow_gap"]["payload"]["stat"]
	ok(abs(float(narrow["pierce_bonus"]) - 0.08) < 0.001,
		"the Narrow Gap still ignores 8% more armor")
	ok(int(narrow["rune_bonecracker_ranks"]) == 12,
		"...and still bites 12% deeper into Broken enemies (1 rank x 12 -> 12)")
	var draw: Dictionary = pool["long_draw"]["payload"]["stat"]
	ok(int(draw["rune_opening_volley"]) == 60,
		"the Long Draw still opens him on 60 Focus")
	ok(int(draw["rune_muscle_memory_ranks"]) == 10,
		"...and still gathers 10 more per attack (1 rank x 10 -> 10)")
	# BATCH ES §3 — THE LABEL WENT AND THE COST STAYED, so the flag half of this
	# assertion is replaced by the thing the flag was standing in for:
	# `Runes.is_cost` is what recognises a cost now, and it is what the sim's
	# power arm holds a negative term by. Reading it here is STRICTER than the
	# boolean was — a rune keeping its term but losing recognition would have
	# passed the old check and fails this one.
	ok(abs(float(draw["speed"]) + 10.0) < 0.001
			and Runes.is_cost("speed", float(draw["speed"])),
		"...and it still CHARGES — the -10 Speed survives and reads as a cost")
	var level: Dictionary = pool["level_aim"]["payload"]["stat"]
	ok(abs(float(level["pierce_bonus"]) - 0.04) < 0.001
		and int(level["rune_muscle_memory_ranks"]) == 10
		and int(level["rune_bonecracker_ranks"]) == 12,
		"the Level Aim still pays 4% armor, +10 Focus and +12% vs Broken")
	# THE THREE HUNTER CLASS-WIDE RUNES TOUCH NO SHARPSHOOTER COUNTER.
	# RE-POINTED (FX): his counters were his tree's fields. The tree is deleted
	# and the counters stand, so the walk is over `SS_COUNTERS` — not over the
	# one tree, which every Hunter wears by ruling and which is nobody's.
	var ss_fields := {}
	for f in SS_COUNTERS:
		ss_fields[f] = true
	# BATCH HC §1 — "CLASS-WIDE" MEANT WRITTEN FOR NO SPEC. Every Hunter rune is
	# `class:hunter` since HC, so read off the scope alone this walked the
	# Sharpshooter's own runes and asked whether they write his counters — which
	# is what they are for (three FAIL lines, HEAD's copy on HC's data: the Narrow
	# Gap, the Long Draw, the Level Aim). The class entries with no `written_for`
	# are the population this arm was written about.
	# **RETIRED BY BATCH HD §2, WITH ITS REASON — KEPT AND SAID TO BE KEPT.** That
	# population holds no LIVE ordinary rune: the three class-wide Hunter runes
	# were retired at ET §1 and the rest are the class's engine runes, which carry
	# no payload — so the walk below could not fail, and did not ask its question
	# of anything a Hunter can be offered. What it was FOR — a rune every Hunter
	# is offered must not pay only the Sharpshooter — is `Runes.ENGINE_READ`'s
	# since GV: a live rune that reads his engine is offered only with Lethal Aim
	# slotted, and `check_gv` §1 drives every one both ways. **What is asserted is
	# the fact that retired it**, so the day a live Hunter rune written for no
	# lineage exists, the question is live again and this goes red saying so.
	# **BATCH HF — AND THE QUESTION IS LIVE AGAIN, AS THE LINE ABOVE SAID IT WOULD
	# BE.** HF wrote two Hunter runes for the CLASS, reading no engine (Opportunist,
	# Tusk and Bristle), so AZ's question is ASKED of them rather than retired: a
	# rune every Hunter is offered writes no Sharpshooter counter — it would pay only
	# the Sharpshooter. The retired entries are still printed as the record; the
	# live ones are the population, and the population is asserted non-empty.
	var class_wide_live: Array = []
	var ss_writers: Array = []
	var walked := 0
	for id in pool:
		if String(pool[id].get("scope", "")) != "class:hunter" \
				or String(pool[id].get("written_for", "")) != "":
			continue
		walked += 1
		var live: bool = not Runes.is_retired(String(id)) and not Runes.is_engine_rune(String(id))
		if live:
			class_wide_live.append(String(id))
		for f in pool[id].get("payload", {}).get("stat", {}):
			if ss_fields.has(f):
				if live:
					ss_writers.append("%s: %s" % [id, f])
				else:
					print("  [record] the retired class-wide Hunter rune %s writes the Sharpshooter counter %s" % [id, f])
	ok(walked > 0 and not class_wide_live.is_empty(),
		"no LIVE Hunter rune is written for no lineage (%d walked) — HF's two are the population AZ's question asks about" % walked)
	ok(ss_writers.is_empty(),
		"a live Hunter rune written for no lineage writes a Sharpshooter counter (%s) — every Hunter is offered it, and it would pay only the Sharpshooter" % str(ss_writers))
	# No lane tag went stale: his lanes did not rename (the AS Honed Lance
	# lesson, checked even though nothing moved).
	# (FX: no tree has lanes now, and a rune's `lane` records HISTORY — CLAUDE.md,
	# EM. The tag must still be one of his three names and not a stale rename.)
	# **RETIRED BY BATCH HH §1 — ITS SUBJECT IS GONE, KEPT AND SAID TO BE KEPT.** The
	# arm here asked that each of his four runes carries one of his three lane names,
	# so a lane RENAMED in his tree could not leave a rune tagged with the old one —
	# the AS Honed Lance lesson. **FX deleted his tree and its lanes**: there is one
	# class tree and no node in it has a lane, and a rune's `lane` is history the
	# rune build copies and no screen or script reads (CLAUDE.md, the EM block). A lane
	# that cannot be renamed cannot go stale. The tags are still read and PRINTED as the
	# record; **what is asserted is the fact that retired it**: no node of the one tree
	# carries a lane, so the day a tree has lanes again, a rune's tag can go stale
	# again and this goes red saying so.
	var lanes := {"Precision": true, "Penetration": true, "Pace": true}
	var tags: Array = []
	var not_his: Array = []
	for id in ss_runes:
		var lane := String(pool[id].get("lane", ""))
		tags.append("%s=%s" % [id, lane])
		if lane != "" and not lanes.has(lane):
			not_his.append(String(id))
	var laned: Array = []
	var cells := 0
	for t in Talents.tree():
		cells += 1
		if t.has("lane"):
			laned.append(String(t.get("id", "?")))
	ok(cells > 0 and laned.is_empty(),
		"a node of the one tree carries a lane again (%s; %d cells walked) — AZ's lane-tag arm, retired at HH §1 (FX deleted the lanes), asks a live question again" % [
			", ".join(PackedStringArray(laned)), cells])
	print("  [record] AZ's lane-tag arm, retired at HH §1: %s — %d not one of his three old lane names" % [
		", ".join(PackedStringArray(tags)), not_his.size()])


# ---------- §7 the bot's rules, at the source ----------

func _bot_policy_source() -> void:
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(src.contains("func _focus_mark"),
		"BOT: the marksman's target is decided in ONE place")
	ok(src.contains("target_foe = _focus_mark(u, target_foe)"),
		"BOT: ...and it is applied at the TOP of the hunter branch, so every pick inherits it")
	ok(src.contains("u.second_resource >= COUP_FOCUS_CAP"),
		"BOT: Coup waits for the reading cap, not for 80")
	ok(not src.contains("u.second_resource >= 80"),
		"BOT: the old 80-Focus threshold is gone")
	# The mark must be chosen BEFORE any pick that points at an enemy, or a
	# class-pool ability quietly switches him off the meter he is made of.
	# BATCH IT §3b — RE-POINTED: the first `"hunter":` in battle.gd is `_bot_class_kit_pick`'s, not the rotation's, so this
	# order was asked from the wrong branch's key (the later finds landed right only by being unique). The branch is taken
	# inside `_autoplay_pick_kit`, cut at its own end, and the pick names what it picked before the order is read in it.
	var kit_at := src.find("func _autoplay_pick_kit(")
	var hunter_at := src.find("\t\t\"hunter\":", kit_at) if kit_at >= 0 else -1
	var branch := Gate.subject(src, hunter_at, "\n\t\t\"")
	ok(kit_at >= 0 and hunter_at > kit_at and Gate.ends_inside(branch, "\n\t\t\"")
		and branch.contains("target_foe = _focus_mark(u, target_foe)"),
		"BOT: the branch read is not the rotation's hunter branch in `_autoplay_pick_kit`, whole and alone (at %d)" % hunter_at)
	var mark_at := branch.find("target_foe = _focus_mark(u, target_foe)")
	var first_pick := branch.find("var snare := _find_ability(u, \"Snare Trap\")")
	ok(mark_at > 0 and mark_at < first_pick,
		"BOT: the mark is decided before any enemy-pointed pick in the branch")


# ---------- §4 the exclusive pairs ----------

func _exclusive_pairs() -> void:
	# DELETED AT FX — 4 CHECKS: "Executioner's Eye sits in Precision row 4",
	# "Consistent Aim sits in Precision row 5 — a player can hold both", "Tunnel
	# Vision and Spray of Arrows share row 7 — the pair is enforced by the row"
	# and "...and they are in different lanes". Each read a deleted node's row
	# and lane; FX deleted the rows, the lanes and the nodes, and nothing in the
	# one tree is exclusive. That the dissolved pair COMPOSES to x2.0 is still
	# driven live (`_live_crit_mult_pair`).
	# ...and no prose list still claims the dissolved one.
	var claude := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	ok(not claude.contains("ss_exec_eye↔"),
		"CLAUDE.md's exclusive-pair prose no longer lists ss_exec_eye as a fork")


# ---------- §8 the documentation agrees with the code ----------

func _docs() -> void:
	var doc := preload("res://battle_source.gd").get_file_as_string("res://docs/master.html")
	ok(not doc.contains("cap rises from 100 to 150"),
		"master.html no longer documents the Focus cap Deep Focus used to raise")
	ok(not doc.contains("0&ndash;100 as Sharpshooter"),
		"master.html no longer calls Focus a 0-100 meter")
	var gloss := preload("res://battle_source.gd").get_file_as_string("res://data/glossary.json")
	ok(gloss.contains("no ceiling") or gloss.contains("NO ceiling"),
		"the glossary's Focus entry says the meter has no ceiling")
	ok(not gloss.contains("base cap 100"),
		"...and no longer names a base cap of 100")
	# The passive the player reads on the awakening screen and the hero sheet.
	var pd := String(Classes.SPEC_INFO["sharpshooter"]["passive_desc"])
	ok(pd.contains("NO CEILING"), "the in-game passive text says Focus has no ceiling")
	ok(pd.contains("CRITICAL MULTIPLIER"),
		"...and names the converted half by what it buys")


# ---------- NEGATIVE CONTROLS, at the source ----------

func _negative_control_source() -> void:
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var usrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	# (1) Focus past the split still buying CHANCE — the whole of §1 undone,
	# and it would look exactly like the old code working.
	ok(not bsrc.contains("crit_chance += attacker.second_resource * 0.005"),
		"NEGATIVE CONTROL: no path buys chance off the RAW Focus count")
	ok(bsrc.contains("crit_chance += attacker.focus_crit_chance()"),
		"NEGATIVE CONTROL: the chance half reads the SPLIT, in one place")
	# (2) Consistent Aim SETTING the multiplier instead of subtracting — it
	# reads identically alone and only diverges in the build §4 legalised.
	ok(not bsrc.contains("1.5 if attacker.consistent_aim > 0"),
		"NEGATIVE CONTROL: Consistent Aim no longer SETS the multiplier")
	# BATCH HB — the Sharpshooter's +0.5 sits between the base and the two nodes'
	# points, so the needle is the half that carries the SUBTRACTION.
	ok(usrc.contains("SHARPSHOOTER_CRIT_MULT + 0.01 * (lethal_eye_ranks - consistent_aim)"),
		"NEGATIVE CONTROL: it SUBTRACTS points, so the two nodes compose")
	# (3) Unwavering surviving a target switch — the node's old job, and the
	# one this batch exists to take away from it.
	ok(not bsrc.contains("if attacker.unwavering > 0 else 0"),
		"NEGATIVE CONTROL: nothing halves Focus on a switch any more")
	ok(bsrc.contains("attacker.same_target_turns += 1"),
		"NEGATIVE CONTROL: Unwavering counts consecutive turns instead")
	# (4) Coup reading the WHOLE meter.
	ok(bsrc.contains("var cdg := mini(cdg_held, COUP_FOCUS_CAP)"),
		"NEGATIVE CONTROL: Coup's reading is capped where the spend is not")
	# (5) The ceiling must be a SENTINEL, not a big number a batch can reach.
	ok(bsrc.contains("const FOCUS_UNCAPPED := -1"),
		"NEGATIVE CONTROL: 'no cap' is a sentinel, not a large ceiling")
	ok(bsrc.contains("if u.spray > 0:\n\t\treturn 50"),
		"NEGATIVE CONTROL: exactly one node still hands _focus_cap a number")


# ---------- §1 live: the meter has no ceiling ----------

func _live_uncapped() -> void:
	var scene := await _spawn({})
	var h := _hero(scene, 3)
	ok(h != null and h.has_engine("lethal_aim"), "the Sharpshooter spawned")
	ok(h.second_resource_name == "Focus", "...on Focus")
	ok(scene.call("_focus_cap", h) == scene.get("FOCUS_UNCAPPED"),
		"a plain Sharpshooter has NO Focus ceiling")
	ok(h.second_max < 0, "...and the nameplate is told so by the sentinel")
	for _i in 40:
		scene.call("_gain_focus", h, 20)
	ok(h.second_resource >= 800,
		"forty gains reach %d Focus — nothing capped it" % h.second_resource)
	# §0's new number is banked at the gain site.
	ok(int(scene.get("sim_stats").get("focus_deepest", 0)) >= 800,
		"the deepest-Focus instrument banked it (%d)" % \
			int(scene.get("sim_stats").get("focus_deepest", 0)))
	ok(float(scene.get("sim_stats").get("focus_deepest_mult", 0.0)) > 5.0,
		"...with the multiplier it was paying there (x%.2f)" % \
			float(scene.get("sim_stats").get("focus_deepest_mult", 0.0)))
	ok(String(scene.call("focus_report_line", scene.get("sim_stats"))).begins_with(
			"Focus: deepest reached"),
		"...and the shared report line prints it")
	ok(String(scene.call("focus_report_line", {})) == "",
		"...and prints NOTHING when no Sharpshooter stood")
	await _kill(scene)


# ---------- §1 live: the conversion, at the damage site ----------

func _live_conversion() -> void:
	var scene := await _spawn({})
	var h := _hero(scene, 3)
	var foe: BattleUnit = scene.get("enemies")[0]
	var aimed: Ability = scene.call("_find_ability", h, "Aimed Shot")
	# BATCH GS — "IN THE OPENING KIT" IS NO LONGER TRUE, AND WHERE THE CARD IS NOW
	# IS WHAT THIS ASKS: on his shelf, out of the kit the one builder opens him
	# with (his own engine held), and in his hand once drafted, as `_spawn` seats it.
	var ss_opening: Array = []
	for ab in Classes.opening_kit("hunter", "sharpshooter",
			[Classes.engine_of_spec("sharpshooter")]):
		ss_opening.append(ab.display_name)
	ok(aimed != null and Classes.spec_draft_pool("sharpshooter").has("Aimed Shot")
			and not ss_opening.has("Aimed Shot"),
		"Aimed Shot is a DRAFTED card — on his shelf, not in his opening kit %s — and drafted, it is in his hand"
			% str(ss_opening))
	# At 100 Focus the chance is +50% and the multiplier is still the base —
	# x2.5 since HB §4.
	h.second_resource = 100
	ok(abs(h.focus_crit_chance() - 0.50) < 0.0001
		and abs(h.lethal_crit_mult() - 2.5) < 0.0001,
		"LIVE: 100 Focus is +50% chance at x2.5")
	# Drive a real crit at 300 Focus and read the damage back. Crit is FORCED
	# through Hold Breath's guarantee rather than by hoping for the roll — the
	# AR discipline: force determinism, never retry until it passes.
	h.second_resource = 300
	ok(abs(h.lethal_crit_mult() - 3.5) < 0.0001,
		"LIVE: 300 Focus reads x3.5 at the same site the damage block uses")
	h.attack = 100.0
	foe.armor = 0.0
	foe.resists = {}
	foe.max_hp = 100000
	foe.hp = 100000
	var before := foe.hp
	scene.call("_apply_status", h, "held_breath", -1)
	h.update_status("held_breath", "HB1", "", 1)
	await scene._resolve(h, aimed, foe, "good")
	var dealt := before - foe.hp
	# 45% of 100 Attack, x3.5 (HB §4), with the 0.9-1.1 spread: 142-173. The
	# multiplier itself is pinned exactly one arm up; this arm proves it reaches the
	# damage, so its band covers the whole spread with the margin the x3.0 band had.
	ok(dealt >= 130 and dealt <= 185,
		"LIVE: a crit at 300 Focus lands %d — the x3.5 multiplier is real" % dealt)
	_report.append("LIVE CRIT at 300 Focus: %d damage off a 45%%-of-100 shot (x3.5)" % dealt)
	await _kill(scene)


# ---------- §3 live: Deep Focus moves the split ----------

func _live_deep_focus() -> void:
	var scene := await _spawn({"ss_deep_focus": 1})
	var h := _hero(scene, 3)
	ok(h.deep_focus == 40, "Deep Focus applied from the tree (got %d)" % h.deep_focus)
	ok(h.focus_convert() == 60, "LIVE: the conversion point is 60")
	h.second_resource = 60
	ok(abs(h.focus_crit_chance() - 0.30) < 0.0001,
		"LIVE: the chance half tops out at +30% under it")
	h.second_resource = 260
	ok(abs(h.lethal_crit_mult() - 3.5) < 0.0001,
		"LIVE: and 260 Focus already reads x3.5 — 40 sooner than without it")
	await _kill(scene)


# ---------- §4 live: the dissolved pair resolves to x2.0 ----------

func _live_crit_mult_pair() -> void:
	var scene := await _spawn({"ss_exec_eye": 1, "ss_consistent": 1})
	var h := _hero(scene, 3)
	ok(h.lethal_eye_ranks == 50 and h.consistent_aim == 50,
		"both halves of the dissolved fork applied")
	ok(abs(h.lethal_crit_mult() - 2.5) < 0.0001,
		"LIVE: Executioner's Eye + Consistent Aim resolve to x2.5 (got x%.2f)" % \
			h.lethal_crit_mult())
	ok(h.crit_bonus >= 0.59,
		"...and he keeps Consistent Aim's +60%% chance (got %.2f)" % h.crit_bonus)
	await _kill(scene)
	# Each alone, so the composition is proven rather than inferred.
	var s2 := await _spawn({"ss_consistent": 1})
	var h2 := _hero(s2, 3)
	ok(abs(h2.lethal_crit_mult() - 2.0) < 0.0001,
		"LIVE: Consistent Aim ALONE is x2.0 (got x%.2f)" % h2.lethal_crit_mult())
	await _kill(s2)
	var s3 := await _spawn({"ss_exec_eye": 1})
	var h3 := _hero(s3, 3)
	ok(abs(h3.lethal_crit_mult() - 3.0) < 0.0001,
		"LIVE: Executioner's Eye ALONE is x3.0 (got x%.2f)" % h3.lethal_crit_mult())
	await _kill(s3)


# ---------- §2 live: Unwavering's ramp, and its reset ----------

func _live_unwavering_ramp() -> void:
	var scene := await _spawn({"ss_unwavering": 1}, ["raider", "raider"])
	var h := _hero(scene, 3)
	var foes: Array = scene.get("enemies")
	ok(h.unwavering == 10, "Unwavering applied (got %d)" % h.unwavering)
	# Turn 1 on a fresh mark: the engine only records the target, no gain.
	scene.call("_sharpshooter_focus", h, foes[0])
	ok(h.second_resource == 0, "the first shot at a new mark grants nothing")
	# Then the ramp: 20 + 10, 20 + 20, ... capped at 20 + 50.
	var expected := [30, 40, 50, 60, 70, 70, 70]
	var running := 0
	for i in expected.size():
		scene.call("_sharpshooter_focus", h, foes[0])
		running += int(expected[i])
		ok(h.second_resource == running,
			"consecutive turn %d grants %d (meter %d, expected %d)" % [
				i + 1, int(expected[i]), h.second_resource, running])
	ok(h.same_target_turns >= 5, "the streak counter reached its cap")
	# THE RESET: a switch clears the meter AND the ramp, so the next return to
	# a mark starts from +10 again.
	scene.call("_sharpshooter_focus", h, foes[1])
	ok(h.second_resource == 0, "switching CLEARS the meter — it is never halved")
	ok(h.same_target_turns == 0, "...and resets the ramp")
	scene.call("_sharpshooter_focus", h, foes[1])
	ok(h.second_resource == 30, "...so the ramp restarts at +10 (30 total)")
	_report.append("UNWAVERING: 30/40/50/60/70/70 on consecutive turns, reset by a switch")
	await _kill(scene)


# ---------- §3 live: Overkill's carry keeps the Focus whole ----------

func _live_overkill_keeps_focus() -> void:
	var scene := await _spawn({})
	var h := _hero(scene, 3)
	var foes: Array = scene.get("enemies")
	h.second_resource = 300
	foes[0].dead = true
	scene.call("_sharpshooter_focus", h, foes[0])
	ok(h.second_resource == 50,
		"WITHOUT Overkill a kill banks 50 of the meter (got %d)" % h.second_resource)
	await _kill(scene)
	var s2 := await _spawn({"ss_overkill": 1})
	var h2 := _hero(s2, 3)
	var f2: Array = s2.get("enemies")
	ok(h2.overkill == 1, "Overkill applied")
	h2.second_resource = 300
	f2[0].dead = true
	s2.call("_sharpshooter_focus", h2, f2[0])
	ok(h2.second_resource == 300,
		"WITH Overkill the chain keeps all 300 (got %d)" % h2.second_resource)
	await _kill(s2)


# ---------- §1 live: Coup reads at most 200 ----------

func _live_coup_cap() -> void:
	var scene := await _spawn({})
	var h := _hero(scene, 3)
	var foe: BattleUnit = scene.get("enemies")[0]
	var coup: Ability = Classes.spec_pool_ability("sharpshooter", "Coup de Grâce")
	ok(coup != null, "Coup de Grâce resolves out of the trophy pool")
	h.abilities = h.abilities + [coup]
	h.attack = 100.0
	h.resource = 100
	foe.armor = 0.0
	foe.resists = {}
	# The target must hold MORE than an uncapped read would deal, or take_hit
	# clamps the damage to its remaining health and the two readings look
	# identical — the check would pass whatever the code did. 100,000 missing
	# means 1% a point is 1,000 a point: a 200-point read is ~200,000 and an
	# uncapped 400-point one ~400,000, both under the 900,000 it is holding.
	foe.max_hp = 1000000
	foe.hp = 900000
	ok(scene.get("COUP_FOCUS_CAP") == 200, "the reading cap is 200")
	h.second_resource = 400
	var before := foe.hp
	await scene._resolve(h, coup, foe, "good")
	var dealt := before - foe.hp
	ok(h.second_resource == 0, "it still CONSUMES ALL FOCUS")
	ok(dealt < 300000,
		"LIVE: 400 Focus is read as 200 — %d damage, not the ~400,000 an uncapped read gives" % dealt)
	ok(dealt > 150000, "...and it really did read 200 of it (%d)" % dealt)
	_report.append("COUP AT 400 FOCUS: %d damage on 100,000 missing health — a 200-point reading, not 400" % dealt)
	await _kill(scene)


# ---------- §3 live: One Shot fires at 200 and resets ----------

func _live_one_shot() -> void:
	var scene := await _spawn({"ss_one_shot": 1})
	var h := _hero(scene, 3)
	var foe: BattleUnit = scene.get("enemies")[0]
	var aimed: Ability = scene.call("_find_ability", h, "Aimed Shot")
	ok(h.one_shot == 200, "One Shot's threshold applied as 200 (got %d)" % h.one_shot)
	h.attack = 100.0
	h.resource = 100
	foe.armor = 0.0
	foe.resists = {}
	foe.max_hp = 1000
	foe.hp = 900              # 90% — above the execute line, so it DOUBLES
	# Under the threshold: nothing happens, and the meter is not spent.
	h.second_resource = 199
	await scene._resolve(h, aimed, foe, "good")
	ok(h.second_resource == 199,
		"at 199 Focus One Shot does not fire and spends nothing")
	# At the threshold: it fires, and the meter resets either way.
	h.second_resource = 250
	foe.hp = 900
	var before := foe.hp
	await scene._resolve(h, aimed, foe, "good")
	# It resets to 0 INSIDE the damage block, and the Focus engine then runs
	# after the strike and pays the usual +20 for working the same mark — so
	# the honest post-condition is 20, not 0. Anything near 250 means the
	# capstone never fired.
	ok(h.second_resource == 20,
		"at 250 Focus it FIRES and resets the meter (20 is the engine's next gain, got %d)" % \
			h.second_resource)
	ok(before - foe.hp > 60,
		"...and the shot doubled (%d damage off a 45%%-of-100 base)" % (before - foe.hp))
	# The execute half, on a non-boss under 35%.
	h.second_resource = 200
	foe.hp = 200              # 20%
	await scene._resolve(h, aimed, foe, "good")
	ok(foe.dead or foe.hp <= 0, "LIVE: One Shot EXECUTES a non-boss under 35%")
	await _kill(scene)


# ---------- §3 live: Opening Volley opens past the split ----------

func _live_opening_volley() -> void:
	var scene := await _spawn({"ss_volley": 1})
	var h := _hero(scene, 3)
	ok(h.second_resource == 150,
		"Opening Volley opens the fight on 150 Focus (got %d)" % h.second_resource)
	ok(h.second_resource > h.focus_convert(),
		"...which is PAST the conversion point — he arrives already converting")
	ok(abs(h.lethal_crit_mult() - 2.75) < 0.0001,
		"...reading x2.75 on turn one (got x%.2f)" % h.lethal_crit_mult())
	await _kill(scene)


# ---------- §3 live: Spray of Arrows is the one remaining ceiling ----------

func _live_spray_cap() -> void:
	var scene := await _spawn({"ss_spray": 1})
	var h := _hero(scene, 3)
	ok(h.spray == 2, "Spray of Arrows applied as TWO extra enemies")
	ok(scene.call("_focus_cap", h) == 50,
		"LIVE: Spray of Arrows is the one node that still caps Focus, at 50")
	ok(h.second_max == 50, "...and the nameplate reads against that cap")
	scene.call("_gain_focus", h, 400)
	ok(h.second_resource == 50,
		"...and the meter really stops there (got %d)" % h.second_resource)
	await _kill(scene)
