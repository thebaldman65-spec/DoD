# test_batch_bg.gd — APOSTLE MOVES OFF THE FREQUENCY AXIS. Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_bg.gd
#
# NOTE: run it WITHOUT --quit-after. It spawns live battles, and --quit-after
# kills a --script run mid-way and prints nothing at all (the AN gotcha).
#
# ONE NODE, RE-SPECCED. The capstone used to park an ally at five Faith so
# every further gain re-triggered the release; BF measured that at −8 points
# one-hero and −2 all four AFTER the Communion repair — taking the capstone
# LOWERED the engine it sits on. It now doubles what a HELD stack is worth
# instead: 6% mitigation and +4% damage dealt per stack, against 3% and +2%.
#
# THE TWO NEGATIVE CONTROLS THIS SUITE EXISTS FOR, both of which would fail
# silently — the sim would print a plausible row either way:
#   · APOSTLE STILL PRESERVING STACKS ON RELEASE. If the old branch survives
#     anywhere, the batch has ADDED a lever to the frequency axis rather than
#     moved off it, and the row would climb for the wrong reason.
#   · THE DOUBLED VALUES READING THE DEVOUT'S OWN STACKS rather than the
#     carrier's. The obvious mis-write is `devout.faith_stacks`, and it would
#     leave allies at their undoubled 3%/+2% while every source-level check
#     below still passed.
#
# The two per-stack rates are MEASURED end to end — total damage landed at four
# stacks against total damage landed at zero — not read off the expression. A
# test that re-derives the formula it checks proves nothing. Damage carries a
# uniform ±10% roll, so every rate is a SUM over `HITS` casts (CLAUDE.md's
# standing trap: even with crit suppressed, one cast passes a wrong curve).
#
# BATCH FX DELETED THE TWELVE SPEC TREES, AND APOSTLE WITH THEM. The `apostle`
# field and its one read site were kept, so both rates and both negative
# controls are still measured: the Devout learns the retired node's EXACT
# payload through the real spawn (FX_RETIRED, `_fx_tree`). What went is what
# only the node could answer — its desc, its shelf and its payload key — six
# checks, deleted where they stood.
extends SceneTree

# BATCH DD — THE ONE AUTHORED BATTLE FIXTURE FOR THE SUITES. `_spawn` stood in
# 37 suites as 36 bodies and `_kill` in 14 as one; both are authored once now.
# This suite keeps its own SIGNATURE and delegates, so not one call site moved.
const Fixture = preload("res://suite_fixture.gd")
const Gate = preload("res://gate_fixture.gd")   # IT §3b: the one window helper (`block`, `within`, `comment_above`)


# §2's design numbers, in one place.
# BATCH BI §1 RE-POINTED THE TWO MAGNITUDES AND EVERY CHECK BELOW THAT READS
# THEM. They fell 3 -> 2 and 2 -> +1.5 because the held value now reads the
# battle's PEAK Faith rather than the current count, and a peak that ratchets to
# five and stays there pays roughly double what a low average count paid. The
# QUESTIONS this suite asks are unchanged — the capstone doubles the held half,
# the doubling follows the carrier, the release still consumes — so the suite is
# re-pointed in place rather than replaced. Floats, because +1.5% is not an int.
const BASE_MITIGATION := 2.0    # % per stack (Batch BI §1: was 3)
const BASE_DAMAGE := 1.5        # % per stack (Batch BI §1: was 2)
const APOSTLE_MULT := 2
# BATCH DC: `battle.FAITH_RELEASE`, ruled at CZ §2, mirrored ONCE per suite.
const RELEASE := 8   # BATCH HL §3 — ruled at eight (3 from CZ §2 to HL)
const HELD_MAX := RELEASE - 1   # the deepest an ally can CARRY; at RELEASE he releases
# STACKS IS A DIRECT-WRITE PROBE DEPTH, NOT A REACHABLE CARRY CEILING. It used
# to be both — the comment said "the deepest an ally can CARRY" and CZ §2's
# threshold made that false. The arithmetic checks below write `faith_stacks`
# and `faith_peak` straight onto the unit, bypassing `_gain_faith`'s clamp, and
# they measure a PER-STACK rate against fixed percentage-point tolerances; a
# deeper probe is simply a better signal-to-noise ratio for that question.
# Anything that goes THROUGH `_gain_faith` uses HELD_MAX instead, because that
# is the only depth the game can actually produce.
const STACKS := 4               # probe depth for the per-stack arithmetic only
# Casts per measured rate. Damage rolls uniform ±10% (SD 5.8% of the mean), so
# a 400-cast sum has an SE of 0.29% and a ratio of two sums 0.41%. The bands
# asserted below are ±2 points, ~5 sigma — they cannot flap.
const HITS := 400
# ±3 points, which is ~5 sigma on the 0.6-point spread the four rates actually
# showed at this n (wider than the roll alone predicts, so it is taken from the
# measurement rather than from the arithmetic). It still cannot confuse the two
# arms: they are 8 points apart, and a 3%-became-4% slip would be 4 points.
const BAND := 0.03
# Communion's rate at four stacks, the BF figure this batch must not disturb.
# BATCH DC: the roll is (15 x stacks)%% and the top of the eligible band fell
# from four stacks to two with the threshold, so the peak rate is 30, not 60.
# BATCH HL §3: the threshold rose to eight, so the top of the band is seven and
# 15% a stack there is a certainty (dormant: `test_batch_be` §6). The arm below
# measures at TWO, the depth this 30% always named, and the name is kept.
const RATE_AT_PEAK := 0.30
const TRIALS := 600

# BATCH FX — THE NODES THIS SUITE LEARNED ARE DELETED; THEIR FIELDS ARE NOT. FX
# removed the twelve spec trees and kept every read site of every field they
# wrote (a field no node writes is dormant, not deleted). Each retired node a
# live check learned is carried here as the EXACT payload it carried, and
# `_fx_tree` hands the spawn the live tree PLUS those nodes, so the payload
# still goes through `Talents.apply_from_tree` at the real spawn — the path the
# old learn took. None of the three has a precedent-mapped `tn_*` node.
const FX_RETIRED := {
	# FX: the payload the retired dv_apostle (Apostle) carried — the node is deleted, the field and its read site stand.
	"dv_apostle": {"name": "Apostle", "payload": {"stat": {"apostle": 1}}},
	# FX: the payload the retired dv_communion (Communion) carried — the node is deleted, the field and its read site stand.
	"dv_communion": {"name": "Communion", "payload": {"stat": {"communion_ranks": 15}}},
	# FX: the payload the retired dv_oath (Binding Oath) carried — the node is deleted, the field and its read site stand.
	"dv_oath": {"name": "Binding Oath", "payload": {"stat": {"oath_faith": 1}}},
}

var checks := 0
var fails: Array = []
# A live check that THROWS mid-way aborts its own function while the suite
# still prints "0 failures" — the CLAUDE.md trap that fakes a clean pass. Every
# live function bumps this on its LAST line, and the count is asserted.
var _live_ran := 0
const LIVE_CHECKS := 6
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
	Profile.save_path = "user://profile_batch_bg_test.json"
	Profile.loaded = false
	Profile.data = {}

	# source-level: the shape of the re-spec
	# `_the_capstone_describes_the_held_half` (§2, six checks) was DELETED at
	# FX — see its record where it stood.
	_the_release_branch_no_longer_names_the_capstone()
	_one_multiplier_one_gate()
	_the_chip_and_the_passive_name_the_doubling()

	await _live_mitigation_doubles()
	await _live_damage_dealt_doubles()
	await _live_release_still_consumes()
	await _live_the_chip_states_the_doubled_numbers()
	await _live_communion_still_rolls_for_the_carrier()
	await _live_the_doubling_follows_the_carrier_not_the_devout()
	ok(_live_ran == LIVE_CHECKS,
		"all %d live checks ran to the end (%d did)" % [LIVE_CHECKS, _live_ran])

	if FileAccess.file_exists("user://profile_batch_bg_test.json"):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path("user://profile_batch_bg_test.json"))
	Profile.save_path = "user://profile.json"
	Profile.loaded = false
	Profile.data = {}

	for line in _report:
		print("  REPORT: %s" % line)
	print("test_batch_bg: %d checks / %d failures" % [checks, fails.size()])
	for f in fails:
		print("  FAIL: %s" % f)
	quit(1 if fails.size() > 0 else 0)


# ---------- helpers ----------

func _src(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return "" if f == null else preload("res://battle_source.gd").get_file_as_string(path)


# `_node(id)` read a node out of the Devout's tree; it went with the six checks
# FX deleted (their record is at the first source-level section below).


func _devout(scene: Node) -> BattleUnit:
	return scene.call("_living_devout")


# One spawn for every live check. `learned` lands on the Cleric slot, which is
# where the Devout stands. Every roll that could move a damage figure is armed
# off here: no_cover bypasses the miss roll outright, parry/block go to zero,
# and crit_bonus at −10 puts the crit chance below zero on both sides.
func _spawn(learned := {}) -> Node:
	# `_stat` only banks into `sim_stats` while `sim` is true.
	# BATCH FX: a learned node the one tree does not hold rides in on the
	# Devout's tree with its retired payload; the fixture writes `patch` after
	# the member is built, so the spawn applies it.
	var opts := {"enemies": ["raider"], "talents": {2: learned.duplicate()}, "slot_idx": 0,
		"deterministic": true, "crit": -10.0, "heal_mult": 1.0, "sim": true, "slices": true}
	if not learned.is_empty():
		opts["patch"] = {2: {"tree": _fx_tree(learned)}}
	return await Fixture.spawn(self,
		["berserker", "cryomancer", "inquisitor", "beastmaster"], opts)


# The live tree, plus every learned node it no longer holds, carried with the
# exact payload FX_RETIRED records. A learned id that is neither is a FAILURE
# rather than a silent no-op: it would learn nothing, and every check reading
# its field would read the field's zero as if the node had been measured.
func _fx_tree(learned: Dictionary) -> Array:
	var tree: Array = Talents.tree()
	for id in learned:
		var sid := String(id)
		if not Talents.node_in_tree(tree, sid).is_empty():
			continue
		if not FX_RETIRED.has(sid):
			checks += 1
			fails.append("FX: `%s` is neither a live node nor a carried retired payload" % sid)
			continue
		var r: Dictionary = FX_RETIRED[sid]
		tree.append({"id": sid, "name": String(r["name"]), "desc": "",
			"payload": (r["payload"] as Dictionary).duplicate(true)})
	return tree


func _kill(scene: Node) -> void:
	await Fixture.kill(self, scene)


func _stat_of(scene: Node, key: String) -> float:
	return float(scene.get("sim_stats").get(key, 0.0))


# Everything that could differ between the two arms of a ratio, reset to the
# same value before every single cast: hit points (the Berserker's own damage
# reads his missing health), the secondary meter (Resonance compounds), and
# every status either side might have picked up. Whatever constant factor is
# left applies to BOTH arms and cancels in the ratio, which is the whole reason
# the measurement does not need to know what it is.
func _neutral(scene: Node) -> void:
	for u in scene.get("heroes") + scene.get("enemies"):
		u.hp = u.max_hp
		u.second_resource = 0
		u.faith_stacks = 0
		# BATCH BI §1: the PEAK is what the two damage sites read now, and it
		# never falls on its own — so a measurement arm that did not clear it
		# would carry the previous arm's stacks into this one's control.
		u.faith_peak = 0
		u.remove_display_chip("faith")
		u.purge_debuffs()


# Total damage the carrier LANDS over HITS casts, holding `stacks` of Faith.
func _damage_dealt(scene: Node, carrier: BattleUnit, stacks: int) -> float:
	var foe: BattleUnit = scene.get("enemies")[0]
	foe.max_hp = 9_000_000
	var key := "dmg_hero_" + carrier.unit_name
	scene.get("sim_stats").clear()
	for _i in HITS:
		_neutral(scene)
		foe.hp = foe.max_hp
		carrier.faith_stacks = stacks
		carrier.faith_peak = stacks   # Batch BI §1: the read site reads the peak
		await scene.call("_resolve", carrier, carrier.abilities[0], foe, "good")
	return _stat_of(scene, key)


# Total damage the carrier TAKES over HITS enemy casts, holding `stacks`.
# Counted as health actually lost, because the enemy's output is not banked
# per-hero anywhere and health lost is what "takes 24% less damage" means.
func _damage_taken(scene: Node, carrier: BattleUnit, stacks: int) -> float:
	var foe: BattleUnit = scene.get("enemies")[0]
	var ab = scene.call("_cheapest_attack", foe)
	carrier.max_hp = 9_000_000
	var total := 0.0
	for _i in HITS:
		_neutral(scene)
		carrier.hp = carrier.max_hp
		carrier.faith_stacks = stacks
		carrier.faith_peak = stacks   # Batch BI §1: the read site reads the peak
		await scene.call("_resolve", foe, ab, carrier, "good")
		total += float(carrier.max_hp - carrier.hp)
	return total


# ---------- source-level: the shape of the re-spec ----------

# THE NODE'S OWN TEXT IS THE SPEC. A capstone whose description still promises
# the old behaviour is a bug report from every player who takes it.
#
# §2 — `_the_capstone_describes_the_held_half` — DELETED AT BATCH FX, SIX
# CHECKS, WITH ITS SUBJECT (DG §2). They read dv_apostle OUT OF THE DEVOUT'S
# TREE: that it was still there (1), that its desc stated the doubled
# mitigation (4%) and the doubled damage dealt (+3%) per stack (2) and no
# longer promised releases that consume nothing (1), that its lane and row
# were the Faith capstone shelf — which is what a save keyed on (1) — and that
# its payload still wrote `apostle` (1). FX deleted the twelve spec trees, the
# capstone shelf and Apostle, and folds a v2 profile by dropping its cells, so
# no save keys on the node either; no node of the one tree writes `apostle`,
# and there is no desc, lane, row or payload left for the six to read. THE
# DOUBLING IS STILL MEASURED WHERE IT PAYS: the field and its one read site
# stand (`_one_multiplier_one_gate` below), and every live check drives the
# retired payload through the real spawn.


# THE NEGATIVE CONTROL THAT MATTERS, at the source. The old behaviour lived in
# ONE branch of the release, and a re-spec that left it standing anywhere would
# have added a fourth frequency lever rather than moved off the axis.
func _the_release_branch_no_longer_names_the_capstone() -> void:
	var src := _src("res://scripts/battle.gd")
	# BATCH BH §2 RE-POINTED THIS IN PLACE. BG's question was "does the release
	# branch still read `apostle`", asked by slicing around the `keep` local.
	# BH deleted `keep` itself along with Binding Oath's remnant — the last
	# thing that ever wrote a non-zero one — so the slice has no anchor. The
	# question survives and is asked of the whole branch, which is strictly
	# stronger: NOTHING in the release reads the capstone, and nothing keeps a
	# remnant at all any more.
	# **BATCH EC — THE SENTENCE ABOVE WAS WRITTEN AND THE CHANGE WAS NOT MADE.**
	# BH recorded that the question is "asked of the whole branch", and left the
	# slice standing: `body.find("# The fifth stack:")` returned -1, Godot's
	# `substr` on a negative offset returns "", and both questions below were
	# then asked of an EMPTY string. A `not contains` on "" is true for every
	# needle there is, so two checks passed while reading nothing. Measured, not
	# reasoned: rel = -1 and the slice was 0 characters long. Both are asked of
	# `body` now, which is what the sentence above already claimed, and the
	# property still holds — `body` contains neither name.
	var i := src.find("func _gain_faith(")
	ok(i > 0, "§2: _gain_faith is findable")
	var body := src.substr(i, src.find("func _conviction_growth(") - i)
	ok(not body.contains(".apostle"),
		"§2: nothing in the release branch reads `apostle` — the park is gone")
	ok(not body.contains("oath_ranks") and not body.contains("var keep"),
		"§2: ...and Batch BH deleted the remnant, so a release always resets to zero")
	ok(body.contains("u.faith_stacks = 0"),
		"§2: ...which the branch says outright")
	# Belt and braces: `keep = 5` is what the old branch wrote.
	ok(not body.contains("keep = 5"),
		"§2: no branch of the release keeps all five stacks")


# ONE MULTIPLIER, ONE GATE, THREE CALLERS. A second read of `apostle` in an
# arithmetic site is how the chip and the damage drift apart — the tooltip
# would describe a number the code does not use, and nothing would crash.
func _one_multiplier_one_gate() -> void:
	var src := _src("res://scripts/battle.gd")
	ok(src.contains("func _faith_stack_mult("),
		"§2: the per-stack multiplier has one home")
	ok(src.count(".apostle") == 1,
		"§2: the `apostle` field is read in exactly ONE place (found %d)" % \
			src.count(".apostle"))
	ok(src.count("_faith_stack_mult(") == 4,
		"§2: one definition and three callers — two damage sites and the chip (found %d)" % \
			src.count("_faith_stack_mult("))
	# The base rates are constants, not literals scattered across the sites.
	# BATCH BI §1: both are FLOATS now (+1.5% is not an integer, and "%d" would
	# have shipped it as 1), so the literal is matched rather than "%d"-rendered.
	ok(src.contains("const FAITH_MITIGATION_PCT := 2.0")
			and src.contains("const FAITH_DAMAGE_PCT := 1.5"),
		"§2: the two base rates are named constants")
	ok(not src.contains("0.03 * strike_target.faith_stacks")
			and not src.contains("0.02 * attacker.faith_stacks"),
		"§2: ...and neither damage site still carries a hard-coded rate")


# The two places a player reads the per-stack pair OUTSIDE a live chip: the
# status glossary default and the spec screen's passive block. Both name the
# doubling for the same reason the Communion cliff had to be stated — a value
# that silently changes when a capstone is learned reads as a bug.
func _the_chip_and_the_passive_name_the_doubling() -> void:
	var bsrc := _src("res://scripts/battle.gd")
	var i := bsrc.find("\"faith\": [\"Faith\"")
	ok(i > 0, "§2: the Faith status default is findable")
	# BATCH BI §1 RE-POINTED BOTH HALVES. BG asked whether these two texts name
	# APOSTLE as the doubler; BI made the bigger statement about the resource
	# the one a player meets first — the value is paid on the PEAK, so a release
	# no longer takes it away — and the status default has 260 characters, not
	# room for both. The question BG was really asking is "does the player read
	# the same rule the arithmetic uses", so it is asked of the rule that
	# CHANGED. The capstone's own doubling is still named in the passive block
	# below, and is checked on `dv_apostle`'s own text further up.
	# BATCH IT §3b — RE-POINTED: 400 characters ran 128 into the `cons_ground` entry (this comment's own "260 characters"
	# is the entry), and the passive's 600 ran 47 into the Devout's `blurb`. Each slice is its entry's own block now.
	var chip := Gate.block(bsrc, i)
	ok(Gate.within(bsrc, i, chip), "§2: the Faith status slice ends inside its own entry")
	ok(chip.contains("HIGHEST count held this battle") \
			and chip.contains("the peak keeps paying"),
		"§2/BI: the Faith status default states the peak rule")
	var csrc := _src("res://scripts/classes.gd")
	var j := csrc.find("\"passive_desc\": \"Conviction:")
	ok(j > 0, "§2: the Devout's passive block is findable")
	# FX: Apostle (`dv_apostle`) and Fervor (`dv_fervor`) went with the twelve
	# trees, and `apostle` and `fervor` are dormant: their read sites stand and
	# nothing writes them. The question this asked, "does the player read the
	# rule the arithmetic uses", now has the answer "the passive names neither
	# share", so the block is asked not to promise one a player cannot buy.
	var passive := Gate.block(csrc, j)
	ok(Gate.within(csrc, j, passive) and passive.ends_with("\","), "§2: the passive slice is the Devout's `passive_desc` string, whole and alone")
	ok(not passive.contains("Apostle") and not passive.contains("Fervor"),
		"§2: ...and the passive block no longer names Apostle or Fervor, which FX deleted")
	# BATCH CQ §3 — FLATTENED BEFORE THE READ. CL's prose pass re-wrapped the
	# Devout's passive block and the line break now falls between "HELD" and
	# "THIS BATTLE", so a raw substring search misses a sentence that is still
	# there and still says exactly what this asserts. Not a fold consequence.
	ok(passive.replace("\\n", " ").contains("HIGHEST COUNT HELD THIS BATTLE"),
		"§2/BI: ...and the peak rule as well")


# ---------- live: the two rates, measured end to end ----------

# 24% LESS DAMAGE AT FOUR STACKS UNDER APOSTLE, 12% WITHOUT IT. Measured as
# health actually lost against the same party holding no Faith at all, so the
# figure is the one the node's text promises rather than a re-derivation of
# the expression that produces it.
func _live_mitigation_doubles() -> void:
	var scene := await _spawn()
	var ally: BattleUnit = scene.get("heroes")[0]
	ok(_devout(scene) != null, "§2: the Devout stands (the stacks do nothing if not)")
	var bare := await _damage_taken(scene, ally, 0)
	var plain := await _damage_taken(scene, ally, STACKS)
	await _kill(scene)

	scene = await _spawn({"dv_apostle": 1})
	var dv := _devout(scene)
	ok(dv != null and dv.apostle > 0, "§2: Apostle is learned")
	ally = scene.get("heroes")[0]
	var bare_ap := await _damage_taken(scene, ally, 0)
	var doubled := await _damage_taken(scene, ally, STACKS)
	await _kill(scene)

	var want_plain := 1.0 - 0.01 * BASE_MITIGATION * STACKS
	var want_ap := 1.0 - 0.01 * BASE_MITIGATION * APOSTLE_MULT * STACKS
	var got_plain := plain / maxf(bare, 1.0)
	var got_ap := doubled / maxf(bare_ap, 1.0)
	ok(absf(got_plain - want_plain) < BAND,
		"§2: four stacks WITHOUT Apostle take %.0f%% less damage (read %.1f%%)" % [
			100.0 * (1.0 - want_plain), 100.0 * (1.0 - got_plain)])
	ok(absf(got_ap - want_ap) < BAND,
		"§2: four stacks WITH Apostle take %.0f%% less (read %.1f%%)" % [
			100.0 * (1.0 - want_ap), 100.0 * (1.0 - got_ap)])
	_report.append("mitigation at 4 stacks over %d hits: plain %.1f%% less | Apostle %.1f%% less (want 8 / 16 at BI rates)" % [
		HITS, 100.0 * (1.0 - got_plain), 100.0 * (1.0 - got_ap)])
	_live_ran += 1


# +16% DAMAGE DEALT AT FOUR STACKS UNDER APOSTLE, +8% WITHOUT IT. The half of
# the capstone that lands on the ALLY and counts to the ALLY — which is why the
# Devout's own share can barely move while the node becomes worth taking.
func _live_damage_dealt_doubles() -> void:
	var scene := await _spawn()
	var ally: BattleUnit = scene.get("heroes")[0]
	var bare := await _damage_dealt(scene, ally, 0)
	var plain := await _damage_dealt(scene, ally, STACKS)
	await _kill(scene)

	scene = await _spawn({"dv_apostle": 1})
	ally = scene.get("heroes")[0]
	var bare_ap := await _damage_dealt(scene, ally, 0)
	var doubled := await _damage_dealt(scene, ally, STACKS)
	await _kill(scene)

	ok(bare > 0.0 and bare_ap > 0.0, "§2: the control arms landed damage to divide by")
	var want_plain := 1.0 + 0.01 * BASE_DAMAGE * STACKS
	var want_ap := 1.0 + 0.01 * BASE_DAMAGE * APOSTLE_MULT * STACKS
	var got_plain := plain / maxf(bare, 1.0)
	var got_ap := doubled / maxf(bare_ap, 1.0)
	ok(absf(got_plain - want_plain) < BAND,
		"§2: four stacks WITHOUT Apostle deal +%.0f%% (read +%.1f%%)" % [
			100.0 * (want_plain - 1.0), 100.0 * (got_plain - 1.0)])
	ok(absf(got_ap - want_ap) < BAND,
		"§2: four stacks WITH Apostle deal +%.0f%% (read +%.1f%%)" % [
			100.0 * (want_ap - 1.0), 100.0 * (got_ap - 1.0)])
	_report.append("damage dealt at 4 stacks over %d casts: plain +%.1f%% | Apostle +%.1f%% (want 6 / 12 at BI rates)" % [
		HITS, 100.0 * (got_plain - 1.0), 100.0 * (got_ap - 1.0)])
	_live_ran += 1


# ---------- live: the negative controls ----------

# THE OLD BEHAVIOUR MUST BE GONE. Under the previous capstone an ally reaching
# five STAYED at five and every further gain re-triggered the release; the row
# BF measured is the row that produced. A release under Apostle now consumes
# the stacks exactly as it does without it.
func _live_release_still_consumes() -> void:
	var scene := await _spawn({"dv_apostle": 1})
	var dv := _devout(scene)
	var ally: BattleUnit = scene.get("heroes")[0]
	ok(dv != null and dv.apostle > 0, "§2: Apostle is learned")
	ally.faith_stacks = 0
	ally.hp = maxi(ally.max_hp / 2, 1)
	scene.get("sim_stats").clear()
	# BATCH HL §3 — THE DRIVEN RELEASE IS A GAIN OF `RELEASE`, NOT THE LITERAL 5
	# the threshold was before CZ: at eight a gain of five releases nothing, and
	# every arm below would read a count left standing as a park.
	scene.call("_gain_faith", ally, RELEASE, "absorb")
	ok(ally.faith_stacks == 0,
		"§2: a release under Apostle RESETS the ally (left at %d)" % ally.faith_stacks)
	ok(ally.faith_stacks != RELEASE,
		"§2: NEGATIVE CONTROL — the ally is not parked at the threshold")
	# BATCH BI §1 INVERTED THIS CHECK RATHER THAN DELETING IT, which is the
	# honest treatment when a batch reverses a rule an older one guarded. BG
	# asked whether the chip goes with the stacks; the PEAK keeps paying after a
	# release now, so a chip that vanished would hide a live benefit — the
	# player would see nothing on the bar and still be taking 10% less damage.
	# The chip therefore STAYS, at zero stacks, stating the peak.
	ok(ally.has_display_chip("faith"),
		"§2/BI: ...and the chip STAYS, because the peak keeps paying")
	# BATCH HU §4 — RE-POINTED, THE QUESTION UNCHANGED: Faith's counter reads `Fa` before its
	# count now, because Burn's chip is `F` and a burning hero carrying Faith showed `F` beside
	# `F3` — the sweep the designer asked for past the two shared tags found it. The chip still
	# shows the count.
	ok(String(ally.display_chip("faith").get("short", "")) == "Fa0",
		"§2/BI: ...showing a count of zero (got \"%s\")" % \
			String(ally.display_chip("faith").get("short", "")))
	ok(_stat_of(scene, "faith_releases") == 1.0,
		"§2: one release banked, not a stream (%.0f)" % _stat_of(scene, "faith_releases"))
	# And the stream itself: under the old node, five further gains meant five
	# further releases. Now they rebuild from zero and pay once.
	# BATCH HL §3: RELEASE + 2 single gains — through the threshold once and two
	# past it — which is the "five" this arm drove when the threshold was three.
	scene.get("sim_stats").clear()
	for _i in RELEASE + 2:
		scene.call("_gain_faith", ally, 1, "absorb")
	ok(_stat_of(scene, "faith_releases") == 1.0,
		"§2: %d single gains from zero pay ONE release, not %d (%.0f)" % [
			RELEASE + 2, RELEASE + 2, _stat_of(scene, "faith_releases")])
	# BATCH BH §2 RE-POINTED THIS IN PLACE AND INVERTED IT. BG's check was
	# "Binding Oath still keeps its 3, capstone or no" — the remnant was the
	# only one left in the game and BG was guarding it. BH deleted it as the
	# lane's third frequency multiplier, so the question worth asking at this
	# exact setup is the opposite one, and it is the control that would catch
	# the remnant being restored.
	await _kill(scene)
	scene = await _spawn({"dv_apostle": 1, "dv_oath": 1})
	ally = scene.get("heroes")[0]
	ally.faith_stacks = 0
	scene.call("_gain_faith", ally, RELEASE, "absorb")
	ok(ally.faith_stacks == 0,
		"§2: a release resets to ZERO, Binding Oath or no (left at %d)" % ally.faith_stacks)
	_report.append("release under Apostle leaves %d stacks (was 5); with Binding Oath, also 0" % 0)
	await _kill(scene)
	_live_ran += 1


# THE CHIP MUST SAY WHAT THE ARITHMETIC DOES. A tooltip built from the base
# rates while the damage used the doubled ones would be invisible in every
# report and obvious to the first player who took the node.
# BATCH DC — DRIVEN AT HELD_MAX, NOT AT STACKS. This is the one chip check that
# goes THROUGH `_gain_faith`, so it is bound by the threshold: gaining STACKS
# (4) now clamps to 3, RELEASES on the spot and leaves the count at zero, and
# the chip rendered "Faith x0 (peak 3)" while the assertion asked for four
# stacks' worth of doubled rates. HELD_MAX is the deepest a chip can ever show.
func _live_the_chip_states_the_doubled_numbers() -> void:
	var scene := await _spawn({"dv_apostle": 1})
	var ally: BattleUnit = scene.get("heroes")[0]
	ally.faith_stacks = 0
	# BATCH BI §1: the chip prints what the PEAK pays, so the peak has to be
	# cleared with the count or a previous test's peak would be rendered here.
	ally.faith_peak = 0
	scene.call("_gain_faith", ally, HELD_MAX, "absorb")
	var s: Dictionary = ally.display_chip("faith")
	var desc := String(s.get("desc", ""))
	ok(desc.contains("%d%% damage mitigation" % (BASE_MITIGATION * APOSTLE_MULT * HELD_MAX)),
		"§2: the chip at two stacks reads its doubled mitigation (got \"%s\")" % desc)
	ok(desc.contains("+%d%%" % (BASE_DAMAGE * APOSTLE_MULT * HELD_MAX)),
		"§2: ...and its doubled damage dealt")
	# BATCH HU §4 — re-pointed as the arm above was: `Fa` and the count.
	ok(String(s.get("short", "")) == "Fa%d" % HELD_MAX,
		"§2: ...and the visible text is still the stack count")
	await _kill(scene)
	# The same chip without the capstone, which is the control.
	scene = await _spawn()
	ally = scene.get("heroes")[0]
	ally.faith_stacks = 0
	ally.faith_peak = 0
	scene.call("_gain_faith", ally, HELD_MAX, "absorb")
	desc = String(ally.display_chip("faith").get("desc", ""))
	ok(desc.contains("%d%% damage mitigation" % (BASE_MITIGATION * HELD_MAX)),
		"§2: without Apostle the same chip reads the undoubled rate (got \"%s\")" % desc)
	await _kill(scene)
	_live_ran += 1


# COMMUNION STILL ROLLS FOR THE CARRIER, and this is where the two nodes stop
# cancelling. BF's condition skips an ally already AT THE THRESHOLD; under the
# OLD capstone that was every ally, all the time. Now a release drops the
# carrier back into the eligible band that Communion pays for — both nodes want
# the same thing.
#
# BATCH DC: that band was 1-4 under a threshold of five and is 1-2 under CZ §2's
# three, so the driven depth and the expected rate both move.
func _live_communion_still_rolls_for_the_carrier() -> void:
	var scene := await _spawn({"dv_communion": 1, "dv_apostle": 1})
	var dv := _devout(scene)
	var heroes: Array = scene.get("heroes")
	var war: BattleUnit = heroes[0]
	var ally: BattleUnit = heroes[1]
	ok(dv != null and dv.apostle > 0 and dv.communion_ranks > 0,
		"§2: both nodes are learned")
	# THE DISCRIMINATING STEP: put the ally THROUGH a release and confirm he
	# comes out eligible. Under the old capstone he would sit at five and
	# Communion would skip him forever after.
	ally.faith_stacks = 0
	scene.call("_gain_faith", ally, RELEASE, "absorb")
	ok(ally.faith_stacks < RELEASE,
		"§2: an ally who has released is below the threshold again (at %d)" % ally.faith_stacks)
	# BATCH HL §3 — MEASURED AT TWO, BY STACK COUNT. At the threshold of eight
	# HELD_MAX is seven and 15% a stack there is a certainty on a node nothing
	# writes (`test_batch_be` §6 asserts the dormancy). Two is the depth the
	# assertion always named; an advance to three releases nothing at eight, so
	# the ally's own count is the witness, not the release counter (BF's rule
	# was for an advance that reaches the threshold).
	var fired := 0
	for _i in TRIALS:
		for h in heroes:
			h.faith_stacks = 0
			h.remove_display_chip("faith")
			h.hp = h.max_hp
		ally.faith_stacks = 2
		war.faith_stacks = 0
		scene.call("_gain_faith", war, RELEASE, "absorb")
		if ally.faith_stacks > 2:
			fired += 1
	var rate := float(fired) / float(TRIALS)
	ok(absf(rate - RATE_AT_PEAK) < 0.06,
		"§2: Communion still rolls %d%% for a carrier at two (read %.1f%%)" % [
			int(100.0 * RATE_AT_PEAK), 100.0 * rate])
	_report.append("Communion at 2 stacks WITH the new Apostle: %.1f%% over %d trials (BF read 58.8%% at four, under the old threshold)" % [
		100.0 * rate, TRIALS])
	await _kill(scene)
	_live_ran += 1


# THE SECOND NEGATIVE CONTROL. The obvious mis-write is to read the DEVOUT's
# own stacks instead of the carrier's — the capstone is his, after all. It
# would leave every ally on the undoubled rate while `_faith_stack_mult`, the
# constants and the chip all still looked right. Both directions are asserted:
# the ally is paid on HIS OWN stacks with the Devout empty, and paid NOTHING
# when the stacks are all on the Devout.
func _live_the_doubling_follows_the_carrier_not_the_devout() -> void:
	var scene := await _spawn({"dv_apostle": 1})
	var dv := _devout(scene)
	var ally: BattleUnit = scene.get("heroes")[0]
	ok(dv != null, "§2: the Devout stands")

	var bare := await _damage_dealt(scene, ally, 0)
	# Arm 1 — the ally carries four, the Devout carries none.
	var foe: BattleUnit = scene.get("enemies")[0]
	scene.get("sim_stats").clear()
	for _i in HITS:
		_neutral(scene)
		foe.hp = foe.max_hp
		ally.faith_stacks = STACKS
		ally.faith_peak = STACKS
		dv.faith_stacks = 0
		dv.faith_peak = 0
		await scene.call("_resolve", ally, ally.abilities[0], foe, "good")
	var carried := _stat_of(scene, "dmg_hero_" + ally.unit_name)
	# Arm 2 — the stacks are all on the Devout and the ally holds none.
	scene.get("sim_stats").clear()
	for _i in HITS:
		_neutral(scene)
		foe.hp = foe.max_hp
		ally.faith_stacks = 0
		ally.faith_peak = 0
		dv.faith_stacks = STACKS
		dv.faith_peak = STACKS
		await scene.call("_resolve", ally, ally.abilities[0], foe, "good")
	var lent := _stat_of(scene, "dmg_hero_" + ally.unit_name)

	var want := 1.0 + 0.01 * BASE_DAMAGE * APOSTLE_MULT * STACKS
	ok(absf(carried / maxf(bare, 1.0) - want) < BAND,
		"§2: the ally is paid on HIS OWN stacks with the Devout empty (+%.1f%%, want +12%%)" % \
			(100.0 * (carried / maxf(bare, 1.0) - 1.0)))
	ok(absf(lent / maxf(bare, 1.0) - 1.0) < BAND,
		"§2: NEGATIVE CONTROL — stacks on the DEVOUT pay the ally nothing (%.1f%%)" % \
			(100.0 * (lent / maxf(bare, 1.0) - 1.0)))
	_report.append("carrier-keyed check: ally +%.1f%% on his own four | +%.1f%% on the Devout's four (want 12 / 0)" % [
		100.0 * (carried / maxf(bare, 1.0) - 1.0),
		100.0 * (lent / maxf(bare, 1.0) - 1.0)])
	await _kill(scene)
	_live_ran += 1
