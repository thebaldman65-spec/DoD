# test_batch_bt.gd — TRANCHE 2, THE MAGE NINE.
# Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_bt.gd
#
# NO --quit-after: it kills a --script run mid-way and prints nothing (the AN
# gotcha). This suite SPAWNS LIVE BATTLES, so it parks on the first
# process_frame (autoloads are not in the tree during _initialize). It does NOT
# want --fixed-fps 12 — nothing here runs a battle to completion; every check
# drives its ability or its damage by hand.
#
# WHAT IT PROTECTS, and the shape of each check follows §6's own list of the
# clauses that could silently do nothing or the wrong thing. SEVEN OF THEM ARE
# BUILT SO A BROKEN IMPLEMENTATION STILL FAILS, because each would otherwise
# pass on code doing something adjacent and wrong:
#
# · SLOW BURN stops the tick-DOWN without stopping the tick DAMAGE. "The burn
#   is still there" is trivially true of an ability that does nothing at all,
#   so the check drives BOTH quantities across the same ticks: the turn count
#   must NOT fall while the victim's health MUST. A version that froze the
#   whole status would pass the first half and fail the second; a version that
#   did nothing would fail the first.
# · STOKE doubles REMAINING TURNS and does nothing to a non-Burning target.
#   "The burn got longer" is trivially true of an additive clause (Backdraft
#   already is one), so it is measured at TWO DIFFERENT DEPTHS — 3 turns and 7
#   — where doubling and any flat addition diverge by construction, plus the
#   empty case where a flat addition would still fire.
# · FUNERAL PYRE consumes ALL Burn, shields 150% of what that Burn was worth,
#   and pays Overburn's refund per turn consumed. "He got a shield" is
#   trivially true of any barrier, so the shield's SIZE is asserted against a
#   burn whose turns and tick are both known and DIFFERENT numbers (a
#   turns-only or tick-only implementation reads wrong), the burn is asserted
#   GONE, and the Mana delta is asserted separately.
# · FLASH FREEZE against a boss, EXACTLY as BATCH CR §1 rules it. "It froze" is
#   trivially true against a raider, so the same cast is driven at an UNBROKEN
#   boss (REFUSED), a BROKEN boss (held, and TIMED — one turn, not a lockdown)
#   and an unbroken boss on a "PERFECT" (still refused — the card runs no bar,
#   so the grade is inert and there is no exception left to buy). The
#   description is asserted to say the boss rule, because a card promising more
#   than it delivers is the failure §3 named.
# · KILLING FROST hits only CHILLED enemies and adds stacks to each. "Damage
#   happened" is trivially true of an AoE, so the field is built with a chilled
#   HALF and an unchilled half in the SAME battle and both are read.
# · ARCANE BOLT deals per-stack damage and halves AFTER, not before. "It did
#   damage" is trivially true, so the SAME cast is driven at two stack counts
#   and the damage asserted to scale with the meter he walked in with — which a
#   halve-first implementation fails by exactly a factor of two.
# · ARCANE ECHO repeats PER HIT and only against its marked target. "It echoed"
#   is trivially true of a per-cast implementation, so it is driven with a
#   MULTI-HIT ability and the echo count asserted as an exact identity against
#   a single-strike ability in the same check — which is what tells three per
#   VOLLEY from three per CAST (BR's Aimed Volley construction).
#
# Plus INNER ARCANE reading LIVING enemies and doubling under half health (both
# halves at once would be indistinguishable from either alone, so the count and
# the threshold are varied SEPARATELY), and HOARFROST ARMOR applying its stacks
# to the STRIKER rather than to the target of his own casts — driven by having
# him cast at an enemy and asserting that enemy gained NOTHING, then having an
# enemy strike him and asserting the striker did.
#
# HARNESS NOTE THAT WILL SAVE THE NEXT AUTHOR A BISECT: several checks compare
# ONE BLOW AGAINST ONE BLOW, and the first line of the strike block is
# `randf_range(0.9, 1.1)`. BQ killed the CRIT roll for this class of check and
# BS found the VARIANCE roll is the half that survived it — with a term
# disabled a second blow still read SMALLER than the first. Both are handled:
# `crit_bonus = -1.0` at spawn, and `_seeded()` immediately before each blow of
# a pair so the two draw the SAME variance. Forced determinism, never a retry
# (the AK/AL/AR discipline).
extends SceneTree

# BATCH DD — THE ONE AUTHORED BATTLE FIXTURE FOR THE SUITES. `_spawn` stood in
# 37 suites as 36 bodies and `_kill` in 14 as one; both are authored once now.
# This suite keeps its own SIGNATURE and delegates, so not one call site moved.
const Fixture = preload("res://suite_fixture.gd")
const Gate = preload("res://gate_fixture.gd")   # IT §3b: the one window helper (`block`, `within`, `comment_above`)


# Mirrored from battle.gd so each check states what it depends on rather than
# hiding it inside a magic number.
const HOARFROST_CUT_TEST := 0.25
const ARCANE_ECHO_SHARE_TEST := 0.30

var checks := 0
var fails: Array = []

# The nine, transcribed once: name -> [spec, cost, delay, cooldown, break].
# This table is the machine-checkable half of "the batch shipped what it said".
# BATCH DF RE-POINTED THE DELAY COLUMN FOR THE PURE BUFFS IN THIS TABLE.
# CY §1 capped a pure buff at half a swing (`Ability.BUFF_DELAY_CAP` = 1.0) and
# each name changed below is in `Ability.PURE_BUFFS` with `"delay":
# Ability.BUFF_DELAY_CAP` written into its own def — so the old number was a
# pre-CY one and the code was right. The column stays a LITERAL rather than
# reading the constant: a check that reads the number it is checking has
# stopped asking its question.
# Moved here: Hoarfrost Armor.
# BATCH DR §2 — **EIGHT NOW, AND THE CONST SAYS SO.** Flash Freeze was retired
# as a strict duplicate of Glacial Prison (DQ's Finding 1), so BT's nine are
# eight. The name moved with the population rather than a `NINE` holding eight,
# which is the shape this project's oldest recurring defect takes.
const BT_CARDS := {
	"Slow Burn":       ["pyromancer", 15, 1.5, 4, 0],
	"Stoke":           ["pyromancer", 20, 2.0, 3, 8],
	"Funeral Pyre":    ["pyromancer", 25, 2.5, 4, 0],
	"Killing Frost":   ["cryomancer", 20, 2.0, 3, 6],
	"Hoarfrost Armor": ["cryomancer", 20, 1.0, 4, 0],
	"Arcane Bolt":     ["arcanist", 30, 2.5, 4, 8],
	"Inner Arcane":    ["arcanist", 15, 1.0, 3, 0],
	"Arcane Echo":     ["arcanist", 25, 2.0, 4, 6],
}


func _initialize() -> void:
	# BATCH DO — THE FLATNESS ENDED AND THE FLOOR IS WHAT SURVIVES IT.
	# Twenty-two talent nodes GRANTED an ability; the charter forbids that now,
	# so all twenty-two cards moved into their spec's draft pool. Nine pools are
	# DEEPER than CI's flat eight and three still read exactly eight (the three
	# whose trees granted nothing). **NO POOL LOST ANYTHING**, so `== 8` becomes
	# `>= 8` — the FLOOR is the durable invariant and a pool that quietly empties
	# still trips it. The exact per-spec table lives in ONE place,
	# `test_batch_cd.PER_SPEC_DEPTH`; twelve copies of it would be this project's
	# oldest defect. The TOTAL is asserted here as well, so any depth change trips.
	_run.call_deferred()


func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails.append(msg)


func _run() -> void:
	await process_frame
	Profile.save_path = "user://profile_batch_bt_test.json"
	Profile.loaded = false
	Profile.data = {}

	_pools()
	_definitions()
	_synergy_rule()
	_names()
	_no_new_unit_fields()
	_one_shield_door()
	_docs()
	await _live_slow_burn()
	await _live_stoke()
	await _live_funeral_pyre()
	await _live_killing_frost()
	await _live_hoarfrost()
	await _live_arcane_bolt()
	await _live_inner_arcane()
	await _live_arcane_echo()
	await _live_gates()

	if FileAccess.file_exists("user://profile_batch_bt_test.json"):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path("user://profile_batch_bt_test.json"))
	Profile.save_path = "user://profile.json"
	Profile.loaded = false
	Profile.data = {}

	print("BATCH BT: %d checks, %d FAILED" % [checks, fails.size()])
	for f in fails:
		print("  FAIL: ", f)
	quit(1 if fails.size() > 0 else 0)


# ---------- the pools ----------

func _pools() -> void:
	# **FOLDED BY BATCH HD §3.** Four loops stood here asking each lineage's
	# SHELF for at least eight — the Mage three this suite was written for, then
	# the Cleric, the Warrior and the Hunter three — through seven inversions of
	# one question, *did a pool quietly empty*, that closed when CI paid the last
	# third. The question is kept; what moved is what a pool IS. Since GP a hero
	# draws his class's one pool, so a shelf floor reds on a card moved between
	# two shelves of one class and says nothing when the gate thins what a
	# no-engine hero is offered. The helper the twelve suites share asks both
	# halves of each class's pool at the floors HD measured; it also takes the
	# class-wide shelves' floor of three from further down.
	for fl in Fixture.class_pool_floors("test_batch_bt pools"):
		ok(bool(fl[0]), String(fl[1]))
	var total := 0
	for spec in Classes.SPEC_DRAFT_POOLS:
		total += Classes.spec_draft_pool(spec).size()
	# BATCH DX §1 — A FLOOR, NOT AN EQUALITY. The draft is a collection that
	# GROWS — DO added twenty-two, DR a net +1, DS six — and each time, this
	# line had to be hand-bumped in a dozen files at once. An equality here reds
	# on the next batch that authors a card, and that failure reads exactly like
	# a regression. THE FLOOR IS THE HALF THIS SUITE OWNS: a pool quietly
	# EMPTYING still trips it. The ONE surviving equality is `test_batch_cd`'s,
	# beside `PER_SPEC_DEPTH` — the authoritative table a new card must move.
	ok(total >= 125,
		"the spec pools have FALLEN to %d, below the 125 that shipped"
			% total)
	# CLASS_DRAFT_POOLS IS BYTE-UNTOUCHED — this batch adds no class card, and a
	# spec ability leaking into a class pool is the BQ/BR negative control. (The
	# class-wide shelf's floor of three that stood beside it is FOLDED BY BATCH
	# HD §3 into the per-class floor at the top of this function.)
	# **RETIRED BY BATCH HH §2 — SUPERSEDED, KEPT AND SAID TO BE KEPT.** The loop
	# here asked, of every BT card and every class, that the card is not on the
	# class-wide shelf. **GP made that shelf part of its class's one pool**, so a
	# shelf is where a card was written down: a BT card moved onto its own class's
	# class-wide shelf changes nothing a hero is offered. The defect this guarded — a
	# card on two shelves — is asked by `_names()` below, the whole-draft uniqueness
	# sweep, which HG's control c2 turned red on eight duplicated cards and HH
	# re-drove; a card moved into ANOTHER class's pool thins its own class's floor at
	# the top of this function. The loop is still walked and PRINTED as the record;
	# what is asserted is the fact that retired it, one pool a class, so the day the
	# shelves are split again this goes red and says the old question is live.
	var on_wide: Array = []
	for cls in Classes.CLASS_DRAFT_POOLS:
		for n in BT_CARDS:
			if Classes.class_draft_pool(cls).has(n):
				on_wide.append("%s/%s" % [cls, n])
	var gp := Fixture.one_pool_a_class("test_batch_bt, the BQ/BR leak arm (a BT card on a class-wide shelf)")
	ok(bool(gp[0]), String(gp[1]))
	print("  [record] the BQ/BR leak arm, retired at HH §2 onto `_names()`: %d of %d BT cards sit on a class-wide shelf %s" % [
		on_wide.size(), BT_CARDS.size(), str(on_wide)])
	# **DY §3 — THE `CLASS_POOLS` BYTE-FREEZE PIN IS REPLACED BY THE ABSENCE OF
	# THE CONTAINER.** A frozen collection is not a growing one, so DX left this
	# pin standing correctly; DY deletes the collection, so the strongest thing
	# that can be said about it is that it is gone. Read off the SOURCE, in the
	# shape `test_batch_an` uses for `roll_ability_offer`.
	ok(not preload("res://battle_source.gd").get_file_as_string("res://scripts/classes.gd").contains(
			"const CLASS_POOLS"),
		"CLASS_POOLS is DELETED (DY §3) — the class-wide BOSS pool is gone, not zeroed")
	# **BATCH DY §3 — `CLASS_POOLS` IS DELETED AND THE LEAK LOOP OVER IT GOES
	# WITH IT.** It was the CLASS-WIDE half of the zone-boss pick, dead since
	# AN §4 re-pointed the award at `SPEC_POOLS` alone, and DY retired it after
	# re-homing the seven abilities it alone listed. **THE CLAIM THIS SUITE
	# OWNS IS INTACT AND IS ASSERTED TWICE OVER**: these cards are not in the
	# class-wide DRAFT pool (the loop just above) and not in any spec BOSS pool
	# (the loop just below). What is gone is a third loop against a structure
	# that no longer exists — which would have passed for no reason, and this
	# project holds a vacuous pass to be worse than a red.
	for n in BT_CARDS:
		for spec in Classes.SPEC_POOLS:
			ok(not Classes.SPEC_POOLS[spec].has(n),
				"%s did not leak into the boss SPEC pool %s" % [n, spec])


func _definitions() -> void:
	for n in BT_CARDS:
		var spec: String = BT_CARDS[n][0]
		ok(Classes.spec_draft_pool(spec).has(n),
			"%s is in the %s draft pool" % [n, spec])
		var ab: Ability = Classes.draft_ability(n)
		ok(ab != null, "%s has a definition" % n)
		if ab == null:
			continue
		ok(ab.cost == BT_CARDS[n][1], "%s costs %d (got %d)" % [n, BT_CARDS[n][1], ab.cost])
		ok(is_equal_approx(ab.delay, BT_CARDS[n][2]),
			"%s arrives at %s (got %s)" % [n, BT_CARDS[n][2], ab.delay])
		ok(ab.cooldown == BT_CARDS[n][3],
			"%s cools %d (got %d)" % [n, BT_CARDS[n][3], ab.cooldown])
		# BREAK DAMAGE ASSIGNED DELIBERATELY, NOT BY OMISSION — the BO/BP/BQ/BR
		# rule. The four attacks carry it; the five that never strike carry
		# none, because Break from an ability that lands no blow is Break from
		# nowhere.
		ok(ab.pressure == BT_CARDS[n][4],
			"%s carries %d Break (got %d)" % [n, BT_CARDS[n][4], ab.pressure])
		ok(ab.description != "", "%s has a description" % n)
		# RE-POINTED BY BATCH CN §2. This asserted that EVERY draft entry states a
		# perfect. As of CN that is false by design: 113 of the 211 abilities run no
		# skill check at all, and §3 CLEARED their `perfect_text` precisely so the
		# draft card cannot advertise a bonus nothing can fire. The durable question
		# is the BICONDITIONAL — a card states a perfect exactly when it runs a check
		# — which is strictly stronger than what was here and cannot rot as the
		# criterion catches more cards.
		ok(ab.perfect_text != "" if ab.runs_skill_check() else ab.perfect_text == "",
			"...and states a perfect exactly when it runs a check (%s)" % n)
		# And it RESOLVES through the one door every earned ability uses, or a
		# drafted card would land in `bm_abilities` and never spawn.
		ok(Classes.pool_ability(n) != null,
			"%s resolves through pool_ability" % n)
	# THE THREE THAT ARE ORDINARY ATTACKS CARRY NO `special` — that is the whole
	# reason they get the strike pipeline (crit, variance, resists, armor,
	# Overburn, the Resonance curve) instead of re-implementing it.
	for n in ["Stoke", "Arcane Bolt", "Arcane Echo"]:
		ok(Classes.draft_ability(n).special == "",
			"%s is an ordinary attack, not a special" % n)
		ok(Classes.draft_ability(n).damage > 0, "%s deals damage" % n)
	for n in ["Slow Burn", "Funeral Pyre", "Killing Frost",
			"Hoarfrost Armor", "Inner Arcane"]:
		ok(Classes.draft_ability(n).special != "",
			"%s resolves through a special" % n)
	# Killing Frost is field-wide, which is what makes it a self-targeting cast
	# rather than a click (it falls through to the aoe branch).
	ok(Classes.draft_ability("Killing Frost").aoe,
		"Killing Frost is an area attack")
	ok(not Classes.draft_ability("Stoke").aoe, "Stoke names ONE enemy")


func _synergy_rule() -> void:
	# §1's STANDING RULE, MADE MECHANICAL: from this tranche on every ability
	# NAMES what it builds with. A card nobody plans around is a card that fills
	# a slot, and the cheapest way for that to creep back is for the next author
	# to skip the line. Each of the nine must carry a SYNERGY comment naming at
	# least one other thing in the game.
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/classes.gd")
	# REPAIRED AT LR §4 (IT's positional census, its STANDING row on this pick): the block ran to the end of the file, so a
	# card of the nine defined in any later tranche still sat "inside the BT block". It ends at the next tranche's header.
	var at_block := src.find("BATCH BT: TRANCHE 2, THE MAGE NINE")
	var end_block := src.find("BATCH CB: TRANCHE 3, THE MAGE NINE", at_block)
	ok(at_block > 0 and end_block > at_block, "the BT block ends at the next tranche's header")
	var block := src.substr(at_block, (end_block - at_block) if end_block > at_block else -1)
	ok(block.contains("SYNERGY RULE STARTS HERE AND IS STANDING"),
		"the synergy rule is recorded with the content it governs")
	for n in BT_CARDS:
		var at := block.find('"%s":' % n)
		ok(at > 0, "%s sits inside the BT block" % n)
		if at <= 0:
			continue
		# BATCH IT §3b — RE-POINTED: "the 1600 characters above the entry" started inside the PREVIOUS card's case or comment
		# for most of the tranche, so a card whose own comment lost its line would have passed on its neighbour's. The lead
		# is the entry's OWN comment — the comment lines directly above its key — and the window asserts it is nothing else.
		var lead := Gate.comment_above(block, at)
		ok(Gate.is_comment(lead), "%s: the lead read is the entry's own comment and nothing else (%d chars)" % [n, lead.length()])
		ok(lead.contains("SYNERGY:") or lead.contains("SYNERGY, "),
			"%s names what it combos with" % n)
		ok(lead.contains("AXIS:"), "%s names its axis" % n)


func _names() -> void:
	# BR §1's SWEEP, RUN AS A TEST RATHER THAN AS A ONE-OFF. An
	# ABILITY-vs-ABILITY duplicate is a REAL BREAK — `pool_ability` is keyed on
	# `display_name`, so two abilities sharing one make the resolver answer the
	# wrong question — and must be renamed. Everything else is a label
	# collision that ships flagged.
	var seen := {}
	var dupes: Array = []
	for spec in Classes.SPEC_DRAFT_POOLS:
		for n in Classes.spec_draft_pool(spec):
			if seen.has(n):
				dupes.append(n)
			seen[n] = true
	for cls in Classes.CLASS_DRAFT_POOLS:
		for n in Classes.class_draft_pool(cls):
			if seen.has(n):
				dupes.append(n)
			seen[n] = true
	# **BATCH HH §2 — THREE RETIRED ARMS STAND ON THIS ONE, TWO OF THEM IN OTHER
	# SUITES.** It is what `test_batch_bt`'s own leak arm (`_pools()`), `test_batch_bp`
	# §5's tranche arm (a BP card "not in the class-wide draft either") and
	# `test_batch_cp` §2's (a CP card "ABSENT from CLASS_DRAFT_POOLS") were retired
	# onto: HG's control c2 duplicated eight cards into the Warrior class-wide shelf,
	# and for `bp` and `cp`, which have no such arm of their own, what went red was
	# this sweep and the class-wide arms of `test_batch_cb`'s and `test_batch_ce`'s
	# `_names()`, each naming all eight. Each of the three names this sweep at its own
	# site. **Retiring or narrowing it narrows what stands behind all three** — so a
	# batch that does drives their defect first (HG §2a's rule).
	ok(dupes.is_empty(),
		"no ability name is used twice across the whole draft (%s)" % str(dupes))
	# THE ONE COLLISION THIS BATCH SHIPPED, PINNED BY NAME SO IT COULD NOT BE
	# "DISCOVERED" AGAIN: KILLING FROST was also a Cryomancer talent NODE
	# (`cr_freezing`, Thaw row 2). SAME SPEC — a Cryomancer holding the node could
	# draft the card — what BR called the Iron Will shape (BATCH CK §2 resolved
	# THAT one by renaming the card to Ironclad) rather than BP's Precision
	# Strike. It was a LABEL collision only: the node's counter and the card's
	# handler shared no field.
	#
	# **BATCH FX RESOLVED IT BY DELETION, SO THE PIN INVERTS — test_batch_br's
	# CK §2 shape.** FX deleted the twelve spec trees and `cr_freezing` with the
	# Cryomancer's; a Cryomancer now wears the ONE tree (`Talents.TREE`, handed
	# out by `generate_tree`), and no node of it is called Killing Frost. The
	# question is unchanged — does this card share its name with a talent node a
	# Cryomancer can hold? — and its answer moved to NO. A node that takes the
	# name back re-opens BT's same-spec collision and reds here. The size term
	# is what stops the absence passing on an empty tree.
	#
	# DG §2 — TWO CHECKS REMOVED HERE BY BATCH FX, AND THEIR SUBJECT IS GONE.
	# They asserted the colliding node's id (`cr_freezing`) and that its counter
	# was a stat field (`killing_frost`) — the two facts that made the collision
	# a LABEL one. No tree holds a colliding node any more, so neither has
	# anything to read. The CARD half they were weighed against is still
	# asserted on the next line but one.
	var cryo_tree: Array = Talents.generate_tree("cryomancer",
		Classes.class_of_spec("cryomancer"))
	var node_named := false
	for node in cryo_tree:
		if String(node.get("name", "")) == "Killing Frost":
			node_named = true
	ok(not cryo_tree.is_empty() and not node_named,
		"KILLING FROST collides with NO node of the one tree a Cryomancer wears (%d nodes read) — FX deleted cr_freezing with his tree" % cryo_tree.size())
	ok(Classes.draft_ability("Killing Frost").special == "killing_frost",
		"...and the CARD's half is a `special`, which nothing resolves as a name")
	# Hoarfrost Armor's adjacency: the modifier is `hoarfrost` and the STATUS
	# this card applies is `rimeguard`, precisely so two chips never read the
	# same word.
	var run := root.get_node("/root/Run")
	ok(run.MODIFIERS.has("hoarfrost"),
		"`hoarfrost` is a battle modifier — the adjacency this batch reports")
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(bsrc.contains('_apply_status(attacker, "rimeguard"'),
		"...and Hoarfrost Armor's status is `rimeguard`, not `hoarfrost`")
	# What must NOT exist is a STATUS registered under the modifier's word: the
	# card's special is `hoarfrost_armor` (a handler name, which nothing renders)
	# and its status is `rimeguard` (which is what a player reads on the chip).
	ok(not bsrc.contains('\n\t"hoarfrost": ['),
		"...and no STATUS is registered under the modifier's word")
	ok(not bsrc.contains('_apply_status(attacker, "hoarfrost"'),
		"...and nothing applies one")


func _no_new_unit_fields() -> void:
	# NINE ABILITIES, ZERO NEW UNIT FIELDS (BQ's standard). Everything with a
	# duration is a STATUS — they expire by themselves and cannot leak past a
	# battle — and nothing here banks a count. A new field is where an effect
	# starts surviving a fight it was not meant to.
	var usrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	for f in ["var slow_burn", "var rimeguard", "var arcane_echo",
			"var funeral_pyre", "var stoke", "var inner_arcane"]:
		ok(not usrc.contains(f),
			"no unit field `%s` — the nine ride statuses alone" % f)
	# The three new statuses are REGISTERED, or `_apply_status` has no label,
	# colour or tooltip for them and the chip renders blank.
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	for id in ["slow_burn", "rimeguard", "arcane_echo"]:
		ok(bsrc.contains('"%s": [' % id), "STATUS_INFO registers `%s`" % id)
	# ARCANE ECHO IS A MARK AND IS DELIBERATELY NOT A DEBUFF — the
	# `quarry`/`snare_line`/`feinted` rule. A mender's Cleansing Rite takes the
	# LONGEST-remaining debuff, and a mark is not what that rule is for.
	ok(not BattleUnit.DEBUFF_IDS.has("arcane_echo"),
		"Arcane Echo is a MARK, so it is not in DEBUFF_IDS")
	# SLOW BURN *IS* a debuff — it makes the enemy's own fire last longer — so
	# it is cleansable, which is the counterplay rather than an oversight (the
	# Blight the Well precedent).
	ok(BattleUnit.DEBUFF_IDS.has("slow_burn"),
		"Slow Burn IS a debuff, so a mender can strip it — the counterplay")


func _one_shield_door() -> void:
	# §2'S EXPLICIT INSTRUCTION: use the existing shield door, do not write a
	# third. Magic Barrier and Divine Shield both go through the `barrier`
	# status, and so does Funeral Pyre.
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	# ANCHORED ON THE MATCH CASE AT ITS OWN INDENT, not on the bare name: the
	# bot's targeting refinement reads `ab.special == "funeral_pyre":` and would
	# otherwise start the slice hundreds of lines early, sweeping in every
	# Divine Shield in the file. A slice that quietly covers the wrong region is
	# a check that has stopped asking its question (BE's changelog-anchor
	# lesson, through a source-code door).
	# REFACTOR battle-resolve — THE CASE IS A FUNCTION NOW, `_special_funeral_pyre` (`battle_specials_mage.gd`), and the
	# slice is it, read whole through the door: from its `func` line to the next function's, which is the case body and
	# the comment heading the arm after it, which is what the case-to-case slice read (its end, DR §2's below, is that `func`).
	var pyre := preload("res://battle_source.gd").function_text("_special_funeral_pyre")
	# BATCH DR §2 — RE-POINTED, AND THE QUESTION IS UNCHANGED. The anchor was
	# the case that used to follow this one; DR retired that ability, so the
	# slice now ends at the case that follows it NOW. It would have failed
	# LOUDLY rather than silently — `find` returns -1 and the length assertion
	# below catches a slice that ran to the end of the file — which is what an
	# anchored slice is for.
	ok(pyre.length() > 200 and pyre.length() < 4000,
		"the Funeral Pyre slice is the case body and nothing else (%d chars)" % pyre.length())
	ok(pyre.contains('_apply_status(attacker, "barrier"'),
		"Funeral Pyre uses the EXISTING barrier door")
	# COMMENTS ARE STRIPPED FIRST, and it is not a convenience: this batch's own
	# comment in that case says "DELIBERATELY NOT `divine`" on purpose, so a bare
	# `contains` would fail against working code and invite a later author to
	# "fix" it by deleting the line that explains the decision (BS's lesson,
	# arriving through a different door). What is checked is CODE.
	var pyre_code := ""
	for line in pyre.split("\n"):
		if not line.strip_edges().begins_with("#"):
			pyre_code += line + "\n"
	# NOT DIVINE, for Magic Barrier's own reason: Faith is the Devout's engine
	# and a Mage's ward feeding Conviction would be a spec mechanic leaking out
	# through a Mage card. `divine` is what `_gain_faith` reads.
	ok(not pyre_code.contains('"divine"'),
		"...and it is NOT a divine shield — it feeds no Faith")
	# AND IT WRITES NO SECOND ABSORB. The barrier pipeline spends its power in
	# ONE place (`unit.take_hit`'s barrier block); a card that did its own
	# arithmetic on that number is how two implementations start disagreeing
	# about what a barrier is.
	ok(not pyre_code.contains('["power"] -') and not pyre_code.contains("power -="),
		"...and it spends nothing itself — the absorb stays in one place")


func _docs() -> void:
	var master := preload("res://battle_source.gd").get_file_as_string("res://docs/master.html")
	# RE-POINTED BY BATCH CK. THIS CHECK WAS ALREADY RED WHEN CK ARRIVED AND CK
	# DID NOT BREAK IT: it asserted a HARDCODED batch stamp, which has to be
	# hand-bumped every batch to keep passing. **FIVE SUITES CARRIED THE SAME
	# CHECK (bq, br, bt, bx, ce) AND BATCH CJ'S RE-STAMP TURNED ALL FIVE RED AT
	# ONCE** — the CD §1 fault in its other direction: not a check that can only
	# pass, but one that can only pass for one batch. It asks the durable version
	# of its own question now: the document carries a stamp, and that stamp is no
	# older than the batch this suite belongs to. No bump is ever owed again.
	# (Two-letter batch codes sort lexically; a three-letter code needs one line.)
	var _stamp_at := master.find("Last updated:")
	ok(_stamp_at >= 0, "§5: master.html carries a Last-updated stamp")
	var _stamp := master.substr(_stamp_at, 60)
	var _code_at := _stamp.find("(Batch ")
	var _stamped := _stamp.substr(_code_at + 7, 2) if _code_at >= 0 else ""
	ok(_stamped >= "BT",
		"§5: ...stamped no older than this suite's own batch (reads '%s')" % _stamped)
	for n in BT_CARDS:
		ok(master.contains(n), "master.html lists %s" % n)
	# §5: THE SYNERGY LINE IS THE INFORMATION THIS TRANCHE WAS AUTHORED FOR, so
	# the doc that a player reads has to carry it rather than only the numbers.
	ok(master.contains("Builds with"),
		"master.html's draft tables carry each card's synergy line")
	# RE-POINTED AT THE ARCHIVE BY BATCH CX. The live changelog passed CW's 400 KB
	# threshold, so CX cut it at the CN/CO boundary: Batch BT — with everything
	# from BP to CN — moved OUT OF THE REPO into `changelog-archive.html`. The old
	# `contains("Batch BT")` would have gone on PASSING against the live file,
	# because later entries name the batch in their own prose — A CHECK THAT PASSES
	# WITHOUT ITS SUBJECT BEING IN THE FILE AT ALL. That is BZ's failure in
	# test_batch_bb and CD's in test_batch_bo, repaired here before it could bite.
	#
	# CD's pattern: anchor on the `<h2>` HEADING, and read the archive's path out of
	# the LIVE changelog's own header rather than hardcoding it, so the NEXT cut
	# moves this with it. See test_batch_bn for the full reasoning and the one
	# consequence — this suite now depends on a file that is NOT IN VERSION CONTROL
	# and FAILS LOUDLY without it, which is correct.
	var live_log := preload("res://battle_source.gd").get_file_as_string("res://docs/changelog.html")
	var arch_mark := live_log.find("/changelog-archive.html</code>")
	ok(arch_mark > 0, "the live changelog names the archive's full path")
	var arch_open := live_log.rfind("<code>", arch_mark) + 6
	var arch_path := live_log.substr(arch_open,
		arch_mark + "/changelog-archive.html".length() - arch_open)
	var chlog := preload("res://battle_source.gd").get_file_as_string(arch_path)
	ok(chlog.length() > 100000,
		"the archive opens at %s (%d chars)" % [arch_path, chlog.length()])
	ok(not live_log.contains("<h2>2026-08-14 &mdash; Batch BT"),
		"CX moved this batch's entry OUT of the live changelog")
	ok(chlog.contains("<h2>2026-08-14 &mdash; Batch BT"),
		"...and the archive carries the Batch BT entry")
	for n in BT_CARDS:
		ok(chlog.contains(n), "the changelog names %s" % n)


# ---------- the live harness ----------

func _spawn(spec: String, lineup: Array, learned := {}) -> Node:
	return await Fixture.spawn(self, ["berserker", spec, "inquisitor", "beastmaster"],
		{"enemies": lineup, "talents": {1: learned.duplicate()}, "deterministic": true,
		"crit": -1.0})


func _mage(scene: Node, passive: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if not h.is_companion and h.has_engine(passive):
			return h
	return null


func _live_foes(scene: Node) -> Array:
	return scene.get("enemies").filter(func(e): return not e.dead)


func _seeded() -> void:
	seed(20260814)


# The card, ready to cast: found by name so the check drives exactly what the
# draft would hand a player rather than a copy assembled here.
func _card(name: String) -> Ability:
	return Classes.draft_ability(name)


# ---------- §2 live: the Pyromancer three ----------

func _live_slow_burn() -> void:
	# §6'S FIRST CLAUSE, AND BOTH HALVES ARE DRIVEN IN THE SAME CHECK. "The
	# Burn is still there" is trivially true of an ability that does nothing,
	# and "the Burn stopped" would be true of one that froze the whole status —
	# so the TURN COUNT must not fall while HEALTH must.
	var scene := await _spawn("pyromancer", ["raider", "raider", "archer"])
	var py := _mage(scene, "overburn")
	ok(py != null, "the Pyromancer spawned")
	if py == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	var victim: BattleUnit = foes[0]
	scene.call("_apply_status", victim, "burn", 6, 0, 6, py)
	ok(int(victim.get_status("burn").get("turns", 0)) == 6,
		"the victim carries a 6-turn Burn")
	# CONTROL FIRST, IN THE SAME BATTLE: without the marker the clock falls.
	var hp_was: int = victim.hp
	victim.tick_statuses()
	ok(int(victim.get_status("burn").get("turns", 0)) == 5,
		"CONTROL: an unmarked Burn ticks 6 -> 5")
	# Now the card. It reaches EVERY living enemy, which is what "on every
	# enemy" means and what a single-target implementation would fail.
	await scene.call("_resolve", py, _card("Slow Burn"), py, "good")
	var marked := 0
	for f in _live_foes(scene):
		if f.has_status("slow_burn"):
			marked += 1
	ok(marked == _live_foes(scene).size(),
		"Slow Burn marks EVERY living enemy (%d of %d)" % [
			marked, _live_foes(scene).size()])
	# BATCH CQ §3 — FOUR SINCE CN §3'S FOLD, AND THE FOLD MADE IT PERMANENT.
	# Slow Burn's cooldown is 4 and the hold is now 4, so it can be recast the
	# turn it lapses and the Burn need never count down again. §2 flags this in
	# the class of folds that convert a timed effect into a standing one; the
	# magnitude is UNREVIEWED and is pinned here so it stays visible.
	ok(int(victim.get_status("slow_burn").get("turns", 0)) == 4,
		"...for four turns — which now MEETS its own 4-turn cooldown (got %d)" % \
			int(victim.get_status("slow_burn").get("turns", 0)))
	# THREE TICKS. The clock must not move, and the fire must still burn.
	var turns_was := int(victim.get_status("burn").get("turns", 0))
	hp_was = victim.hp
	for _i in 4:
		victim.tick_statuses()
	ok(int(victim.get_status("burn").get("turns", 0)) == turns_was,
		"four ticks under Slow Burn leave the Burn at %d (got %d)" % [
			turns_was, int(victim.get_status("burn").get("turns", 0))])
	ok(victim.has_status("burn"), "...and the Burn is still standing")
	# The DAMAGE half, driven through the same path the turn loop uses — a
	# frozen STATUS would leave the victim unharmed, which is the wrong fix.
	var tick: int = int(victim.get_status("burn").get("tick", 6))
	ok(tick > 0, "the Burn carries a real tick (%d)" % tick)
	victim.take_tick_damage(tick, "-%d" % tick, Color.RED)
	ok(victim.hp < hp_was,
		"...and it still BURNS: %d -> %d" % [hp_was, victim.hp])
	# THE MARKER'S OWN CLOCK RAN OUT, so the hold is three turns and not
	# forever — the failure that would read as working for a whole battle.
	ok(not victim.has_status("slow_burn"),
		"the marker itself expired after four turns — the hold is not permanent")
	victim.tick_statuses()
	ok(int(victim.get_status("burn").get("turns", 0)) == turns_was - 1,
		"...and the Burn resumes counting down afterwards")
	scene.queue_free()
	await process_frame


func _live_stoke() -> void:
	# §6'S SECOND CLAUSE. Measured at TWO DEPTHS, because doubling and any flat
	# addition agree at exactly one number and diverge everywhere else — a
	# check at a single depth cannot tell Stoke from Backdraft.
	var scene := await _spawn("pyromancer", ["raider", "raider"])
	var py := _mage(scene, "overburn")
	if py == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	var a: BattleUnit = foes[0]
	var b: BattleUnit = foes[1]
	scene.call("_apply_status", a, "burn", 3, 0, 6, py)
	scene.call("_apply_status", b, "burn", 7, 0, 6, py)
	a.hp = a.max_hp * 10          # nothing may die mid-check
	b.hp = b.max_hp * 10
	_seeded()
	await scene.call("_resolve", py, _card("Stoke"), a, "good")
	ok(int(a.get_status("burn").get("turns", 0)) == 6,
		"Stoke doubles 3 turns to 6 (got %d)" % int(a.get_status("burn").get("turns", 0)))
	_seeded()
	await scene.call("_resolve", py, _card("Stoke"), b, "good")
	ok(int(b.get_status("burn").get("turns", 0)) == 14,
		"...and 7 to 14, which no flat addition does (got %d)" % \
			int(b.get_status("burn").get("turns", 0)))
	# THE EMPTY CASE. RE-POINTED IN PLACE BY BATCH IE §3b, AND IT IS AN INVERSION: Stoke lit
	# nothing here until IE gave it its Burn (the Mage's fire was read by more cards than laid it,
	# the designer's finding). What told a multiplier from an adder is the two depths above —
	# 3 to 6 and 7 to 14 — and they stand; on a cold enemy it now LIGHTS, at its own figure.
	var c: BattleUnit = foes[0]
	c.remove_status("burn")
	_seeded()
	var hp_before: int = c.hp
	await scene.call("_resolve", py, _card("Stoke"), c, "good")
	var lit_turns := int(c.get_status("burn").get("turns", 0))
	ok(lit_turns == int(scene.get("STOKE_LIGHT_TURNS")) and lit_turns > 0,
		"Stoke sets an enemy that is not alight Burning for its own %d turns (got %d)" % [
			int(scene.get("STOKE_LIGHT_TURNS")), lit_turns])
	ok(c.hp < hp_before, "...and its 25% of Attack still lands")
	# THE PERFECT TRIPLES rather than doubling twice — on a bank of 4 laid fresh (the light above is cleared
	# first, since a Burn re-laid ADDS its turns).
	c.remove_status("burn")
	scene.call("_apply_status", c, "burn", 4, 0, 6, py)
	_seeded()
	await scene.call("_resolve", py, _card("Stoke"), c, "perfect")
	ok(int(c.get_status("burn").get("turns", 0)) == 12,
		"a PERFECT Stoke triples 4 to 12 (got %d)" % \
			int(c.get_status("burn").get("turns", 0)))
	scene.queue_free()
	await process_frame


func _live_funeral_pyre() -> void:
	# §6'S THIRD CLAUSE, ALL THREE HALVES. The shield's SIZE is asserted against
	# a burn whose TURNS and TICK are deliberately different numbers, so an
	# implementation reading only one of them lands on a different figure.
	var scene := await _spawn("pyromancer", ["raider", "raider"])
	var py := _mage(scene, "overburn")
	if py == null:
		scene.queue_free()
		return
	var victim: BattleUnit = _live_foes(scene)[0]
	victim.hp = victim.max_hp * 10
	# 5 turns at a tick of 8 = 40 points of fire still owed. 5 and 8 differ, so
	# a turns-only read gives 7 and a tick-only read gives 12 — neither is 60.
	scene.call("_apply_status", victim, "burn", 5, 0, 8, py)
	# `_resolve` DEDUCTS the ability's cost (battle.gd's spend block), so the
	# Mana delta below is cost-then-refund and the check states both halves
	# rather than pretending the refund is the only thing that moved.
	py.resource = 100
	py.remove_status("barrier")
	await scene.call("_resolve", py, _card("Funeral Pyre"), victim, "good")
	ok(not victim.has_status("burn"),
		"Funeral Pyre consumes ALL the Burn on its target")
	var shield: int = py.status_power("barrier")
	# BATCH CQ §3 — 200% SINCE CN §3'S FOLD (`PYRE_SHARE_PERFECT`).
	ok(shield == 80,
		"the shield is 200%% of the 40 that Burn still owed = 80 (got %d)" % shield)
	# THE REFUND, measured as a Mana delta rather than inferred: 5 turns
	# consumed is 5 Mana through the ONE door every other consumer shares.
	ok(py.resource == 80,
		"100 Mana, less the card's 25, plus Overburn's 5 for the 5 turns consumed = 80 (got %d)" % py.resource)
	# THE WARD IS REAL — a barrier with no absorb is a chip. Driven through
	# `take_hit`, the path an enemy blow takes.
	var hp_was: int = py.hp
	py.take_hit(20, 0)
	ok(py.hp == hp_was, "the shield actually absorbs (%d -> %d)" % [hp_was, py.hp])
	ok(py.status_power("barrier") == 60,
		"...and it is spent down by what it ate (got %d)" % py.status_power("barrier"))
	# NOT DIVINE: it must feed no Faith, or a Mage card would drive the Devout's
	# engine.
	ok(not bool(py.get_status("barrier").get("divine", false)),
		"the pyre's ward is NOT a Divine Shield")
	# THE PERFECT pays 200%.
	var other: BattleUnit = _live_foes(scene)[1]
	other.hp = other.max_hp * 10
	scene.call("_apply_status", other, "burn", 5, 0, 8, py)
	py.remove_status("barrier")
	await scene.call("_resolve", py, _card("Funeral Pyre"), other, "perfect")
	ok(py.status_power("barrier") == 80,
		"a PERFECT pyre shields 200%% of 40 = 80 (got %d)" % py.status_power("barrier"))
	# THE MISFIRE, which is a LEGAL cast rather than an impossible one: the gate
	# only asks that SOMETHING on the field is alight, so a player can aim this
	# at the wrong body. It must consume nothing, ward nothing and refund
	# nothing — and it must not overwrite the ward he is already wearing with a
	# smaller one, which is `add_status`'s max() doing the work rather than this
	# site. Driven with a second enemy still burning, so the ability is usable.
	var cold: BattleUnit = _live_foes(scene)[0]
	cold.remove_status("burn")
	scene.call("_apply_status", _live_foes(scene)[1], "burn", 3, 0, 6, py)
	var held_before: int = py.status_power("barrier")
	var mana_before: int = py.resource
	await scene.call("_resolve", py, _card("Funeral Pyre"), cold, "good")
	ok(py.status_power("barrier") == held_before,
		"a pyre aimed at an unlit enemy leaves his standing ward alone (%d)" % \
			py.status_power("barrier"))
	ok(py.resource == mana_before - 25,
		"...and pays the cost with NO refund, because it consumed nothing (got %d)" % py.resource)
	scene.queue_free()
	await process_frame


func _live_killing_frost() -> void:
	# §6'S FIFTH CLAUSE: only CHILLED enemies, and stacks on each. The field is
	# built with a chilled half and an unchilled half IN THE SAME BATTLE, so
	# "damage happened" cannot pass for "only the chilled were hit".
	var scene := await _spawn("cryomancer", ["raider", "raider", "archer", "archer"])
	var cryo := _mage(scene, "permafrost")
	if cryo == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	ok(foes.size() == 4, "four enemies stand")
	for f in foes:
		f.hp = f.max_hp * 10
	# Two chilled at one stack, two untouched.
	scene.call("_apply_status", foes[0], "chilled", 3, 0, 0, cryo)
	scene.call("_apply_status", foes[1], "chilled", 3, 0, 0, cryo)
	var hp_before: Array = []
	for f in foes:
		hp_before.append(f.hp)
	await scene.call("_resolve", cryo, _card("Killing Frost"), cryo, "good")
	ok(foes[0].hp < hp_before[0], "the first CHILLED enemy is struck")
	ok(foes[1].hp < hp_before[1], "the second CHILLED enemy is struck")
	ok(foes[2].hp == hp_before[2], "an UNCHILLED enemy is untouched")
	ok(foes[3].hp == hp_before[3], "...and so is the other one")
	ok(foes[0].status_stacks("chilled") == 3,
		"a struck enemy goes 1 stack -> 3 (got %d)" % foes[0].status_stacks("chilled"))
	ok(not foes[2].has_status("chilled"),
		"an unchilled enemy gains NO stacks — it was never touched")
	# FOUR STACKS STILL FREEZE. The stacks go through `_apply_status` one call
	# at a time precisely so this stays true; writing the pile directly would
	# skip the branch where four stacks flash-freeze and quietly make the card's
	# last line false.
	scene.call("_apply_status", foes[2], "chilled", 3, 0, 0, cryo)
	scene.call("_apply_status", foes[2], "chilled", 3, 0, 0, cryo)
	ok(foes[2].status_stacks("chilled") == 2, "the third enemy sits at 2 stacks")
	await scene.call("_resolve", cryo, _card("Killing Frost"), cryo, "good")
	ok(foes[2].has_status("frozen"),
		"driving it from 2 to 4 stacks FREEZES it — the branch is not skipped")
	scene.queue_free()
	await process_frame


func _live_hoarfrost() -> void:
	# §6'S EXTRA: the stacks land on the STRIKER, not on the target of his own
	# casts. A version that chilled his own targets would read as working from
	# any check that only looked for chilled enemies.
	var scene := await _spawn("cryomancer", ["raider", "raider"])
	var cryo := _mage(scene, "permafrost")
	if cryo == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	var striker: BattleUnit = foes[0]
	var bystander: BattleUnit = foes[1]
	for f in foes:
		f.hp = f.max_hp * 10
	cryo.hp = cryo.max_hp
	await scene.call("_resolve", cryo, _card("Hoarfrost Armor"), cryo, "good")
	ok(cryo.has_status("rimeguard"), "Hoarfrost Armor holds on him")
	# HE CASTS AT AN ENEMY: that enemy must gain NOTHING from the armour.
	var basic: Ability = cryo.abilities[0]
	await scene.call("_resolve", cryo, basic, bystander, "good")
	ok(bystander.status_stacks("chilled") <= 1,
		"the target of HIS OWN cast gains nothing from the armour")
	# AN ENEMY STRIKES HIM: the striker gains two.
	ok(not striker.has_status("chilled"), "the striker starts unchilled")
	var enemy_basic: Ability = striker.abilities[0]
	await scene.call("_resolve", striker, enemy_basic, cryo, "good")
	ok(striker.status_stacks("chilled") == 2,
		"striking him costs the STRIKER 2 stacks of Chilled (got %d)" % \
			striker.status_stacks("chilled"))
	# THE MITIGATION HALF, measured as a seeded pair so the ±10% variance roll
	# cannot pass for a 25% cut (BS's lesson: seeding alone is not enough
	# unless both blows draw the SAME variance).
	cryo.remove_status("rimeguard")
	cryo.hp = cryo.max_hp
	_seeded()
	await scene.call("_resolve", striker, enemy_basic, cryo, "good")
	var bare: int = cryo.max_hp - cryo.hp
	cryo.hp = cryo.max_hp
	scene.call("_apply_status", cryo, "rimeguard", 3)
	_seeded()
	await scene.call("_resolve", striker, enemy_basic, cryo, "good")
	var warded: int = cryo.max_hp - cryo.hp
	ok(bare > 0 and warded > 0, "both blows landed (%d bare, %d warded)" % [bare, warded])
	# A RATIO WITH OPEN GROUND BETWEEN SIGNAL AND NOISE, never a bare `<` — the
	# BS finding. A 25% cut lands near 0.75; noise alone cannot reach 0.90.
	ok(float(warded) / float(maxi(bare, 1)) < 0.90,
		"the armour cuts the blow to %.2f of bare (want ~%.2f)" % [
			float(warded) / float(maxi(bare, 1)), 1.0 - HOARFROST_CUT_TEST])
	scene.queue_free()
	await process_frame


# ---------- §4 live: the Arcanist three ----------

func _live_arcane_bolt() -> void:
	# §6'S SIXTH CLAUSE: per-stack damage, and the halving AFTER rather than
	# before. The SAME cast is driven at two stack counts, so the damage must
	# scale with the meter he WALKED IN WITH — which a halve-first
	# implementation fails by exactly a factor of two.
	var scene := await _spawn("arcanist", ["raider", "raider"])
	var arc := _mage(scene, "resonance")
	ok(arc != null, "the Arcanist spawned")
	if arc == null:
		scene.queue_free()
		return
	ok(arc.second_resource_name == "Resonance", "...holding Resonance")
	var foes := _live_foes(scene)
	for f in foes:
		f.hp = f.max_hp * 100
	# FOUR STACKS. The strike is paid on four; he lands on two.
	arc.second_resource = 4
	var hp_was: int = foes[0].hp
	_seeded()
	await scene.call("_resolve", arc, _card("Arcane Bolt"), foes[0], "good")
	var at4: int = hp_was - foes[0].hp
	# THE HALVING IS THE CARD'S; THE +1 THAT FOLLOWS IS THE PASSIVE'S. Every
	# damaging cast builds Resonance, and carving Arcane Bolt out of clause 1 of
	# the passive would be a far bigger change than the card asks for — so 4
	# halves to 2 and the cast's own build takes him to 3. Asserted as the
	# relationship, not as a bare number, so the reason travels with it.
	ok(arc.second_resource == 3,
		"4 Resonance halves to 2, then the cast's own build pays 1 = 3 (got %d)" % \
			arc.second_resource)
	# EIGHT STACKS, same seed, same target. Twice the meter is twice the blow —
	# and it is measured as a RATIO with open ground, because the Resonance
	# damage curve compounds on top and the two are not exactly 2.00x.
	arc.second_resource = 8
	hp_was = foes[0].hp
	_seeded()
	await scene.call("_resolve", arc, _card("Arcane Bolt"), foes[0], "good")
	var at8: int = hp_was - foes[0].hp
	ok(arc.second_resource == 5,
		"8 halves to 4, plus the build = 5 (got %d)" % arc.second_resource)
	ok(at4 > 0 and at8 > 0, "both bolts landed (%d at 4, %d at 8)" % [at4, at8])
	ok(float(at8) / float(maxi(at4, 1)) > 1.8,
		"8 stacks hit at least 1.8x as hard as 4 (got %.2f) — it is paid on the meter it read" % \
			(float(at8) / float(maxi(at4, 1))))
	# THE HALVE-FIRST IMPLEMENTATION IS WHAT THIS EXCLUDES: it would pay 4 and 2
	# against the true 8 and 4, i.e. the SAME ratio — so the ratio alone is not
	# enough and an absolute anchor is needed. At ONE stack the two disagree
	# outright: halving first floors to zero, so a halve-first build deals its
	# minimum of 1 while a halve-after build deals a real 15%-of-Attack blow.
	arc.second_resource = 1
	hp_was = foes[1].hp
	foes[1].hp = foes[1].max_hp * 100
	hp_was = foes[1].hp
	_seeded()
	await scene.call("_resolve", arc, _card("Arcane Bolt"), foes[1], "good")
	var at1: int = hp_was - foes[1].hp
	ok(at1 > 1,
		"at ONE stack it still lands a real blow (%d) — halving first would floor it" % at1)
	ok(arc.second_resource == 1,
		"one stack halves to zero, and the build puts him back on 1 (got %d)" % \
			arc.second_resource)
	# THE PERFECT moves the per-stack RATE rather than adding a lump.
	arc.second_resource = 6
	hp_was = foes[1].hp
	_seeded()
	await scene.call("_resolve", arc, _card("Arcane Bolt"), foes[1], "good")
	var good6: int = hp_was - foes[1].hp
	arc.second_resource = 6
	hp_was = foes[1].hp
	_seeded()
	await scene.call("_resolve", arc, _card("Arcane Bolt"), foes[1], "perfect")
	var perfect6: int = hp_was - foes[1].hp
	ok(perfect6 > good6,
		"a PERFECT bolt pays 20%% a stack against 15%% (%d vs %d)" % [perfect6, good6])
	scene.queue_free()
	await process_frame


func _live_inner_arcane() -> void:
	# §6'S EXTRA: LIVING enemies, and the doubling under half health. The two
	# halves are varied SEPARATELY, because a check that moved both at once
	# could not tell which one was doing the work.
	var scene := await _spawn("arcanist", ["raider", "raider", "archer"])
	var arc := _mage(scene, "resonance")
	if arc == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	ok(foes.size() == 3, "three enemies stand")
	arc.second_resource = 0
	arc.hp = arc.max_hp
	await scene.call("_resolve", arc, _card("Inner Arcane"), arc, "good")
	# BATCH CQ §3 — ONE MORE THAN THE COUNT SINCE CN §3'S FOLD (+1 flat).
	ok(arc.second_resource == 4,
		"three living enemies bank 3 + the folded 1 = 4 Resonance (got %d)" % \
			arc.second_resource)
	# THE COUNT HALF: kill one, and the card pays less. It reads the LIVING.
	foes[0].hp = 0
	foes[0].dead = true
	arc.second_resource = 0
	await scene.call("_resolve", arc, _card("Inner Arcane"), arc, "good")
	ok(arc.second_resource == 3,
		"a corpse pays nothing — two living enemies bank 2 + 1 = 3 (got %d)" % \
			arc.second_resource)
	# THE HEALTH HALF, with the count held fixed at two: below half it doubles.
	arc.hp = int(arc.max_hp * 0.4)
	arc.second_resource = 0
	await scene.call("_resolve", arc, _card("Inner Arcane"), arc, "good")
	ok(arc.second_resource == 5,
		"below half health the same two enemies bank 4 + 1 = 5 (got %d)" % \
			arc.second_resource)
	# THE BOUNDARY IS "AT OR BELOW HALF", asserted rather than left to a
	# rounding argument.
	arc.hp = int(arc.max_hp / 2)
	arc.second_resource = 0
	await scene.call("_resolve", arc, _card("Inner Arcane"), arc, "good")
	ok(arc.second_resource == 5, "exactly half counts as below (got %d)" % arc.second_resource)
	scene.queue_free()
	await process_frame


func _live_arcane_echo() -> void:
	# §6'S SEVENTH CLAUSE, AND THE HARDEST ONE TO TEST HONESTLY: PER HIT rather
	# than per cast, and only against its marked target. "It echoed" passes on a
	# per-cast implementation, so the check is built as BR built Aimed Volley's:
	# a MULTI-HIT ability and a SINGLE-STRIKE ability driven in the same battle,
	# with the echo counts compared as an identity.
	var scene := await _spawn("arcanist", ["raider", "raider"])
	var arc := _mage(scene, "resonance")
	if arc == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	var mark: BattleUnit = foes[0]
	var other: BattleUnit = foes[1]
	for f in foes:
		f.hp = f.max_hp * 200
	arc.second_resource = 0
	await scene.call("_resolve", arc, _card("Arcane Echo"), mark, "good")
	ok(mark.has_status("arcane_echo"), "Arcane Echo marks its target")
	ok(String(mark.get_status("arcane_echo").get("src_name", "")) == arc.unit_name,
		"...and the mark carries the CASTER's name — the echo is his")
	ok(not other.has_status("arcane_echo"), "...and only that one")
	# A SINGLE-STRIKE blow at the OTHER enemy: the mark takes exactly ONE echo.
	var single: Ability = Ability.make({"display_name": "BT Probe Single",
		"dmg_type": "arcane", "damage": 40, "delay": 2.0})
	var mark_was: int = mark.hp
	_seeded()
	await scene.call("_resolve", arc, single, other, "good")
	var one_hit: int = mark_was - mark.hp
	ok(one_hit > 0, "a hit elsewhere echoes onto the mark (%d)" % one_hit)
	# THE SAME ABILITY AS A THREE-HIT VOLLEY. Three hits must echo THREE times,
	# which is what tells per-HIT from per-CAST — and the identity is asserted
	# against the single-strike figure measured a line above rather than against
	# a number typed in here.
	var volley: Ability = Ability.make({"display_name": "BT Probe Volley",
		"dmg_type": "arcane", "damage": 40, "delay": 2.0, "multi_hits": 3,
		"perfect_extra_hit": false})
	mark_was = mark.hp
	_seeded()
	await scene.call("_resolve", arc, volley, other, "good")
	var three_hits: int = mark_was - mark.hp
	ok(three_hits > one_hit * 2,
		"a THREE-hit volley echoes three times, not once (%d against %d for one)" % [
			three_hits, one_hit])
	ok(three_hits < one_hit * 4,
		"...and three times rather than more (%d against %d)" % [three_hits, one_hit * 4])
	# ONLY THE MARKED TARGET ANSWERS. With the mark cleared, the same volley
	# must move nothing — otherwise the echo is a field-wide effect wearing a
	# mark's clothes.
	mark.remove_status("arcane_echo")
	mark_was = mark.hp
	_seeded()
	await scene.call("_resolve", arc, volley, other, "good")
	ok(mark.hp == mark_was,
		"with no mark standing, nothing echoes anywhere")
	# ONE MARK AT A TIME: marking a second enemy clears the first.
	await scene.call("_resolve", arc, _card("Arcane Echo"), mark, "good")
	await scene.call("_resolve", arc, _card("Arcane Echo"), other, "good")
	ok(other.has_status("arcane_echo"), "the second mark lands")
	ok(not mark.has_status("arcane_echo"),
		"...and it clears the first — one mark at a time")
	# THE ECHO IS THE CASTER'S. A different hero's hits must not spend it.
	var berserker: BattleUnit = null
	for h in scene.get("heroes"):
		if not h.is_companion and h != arc:
			berserker = h
			break
	ok(berserker != null, "another hero stands")
	if berserker != null:
		var other_was: int = other.hp
		_seeded()
		await scene.call("_resolve", berserker, single, mark, "good")
		ok(other.hp == other_was,
			"another hero's blow does NOT spend the Arcanist's mark")
	scene.queue_free()
	await process_frame


func _live_gates() -> void:
	# EVERY GATE REFUSES A CAST THAT COULD ONLY EVER DO NOTHING, and each is
	# driven in BOTH directions — a gate that is always shut proves as little as
	# one that is always open.
	var scene := await _spawn("pyromancer", ["raider", "raider"])
	var py := _mage(scene, "overburn")
	if py == null:
		scene.queue_free()
		return
	py.resource = py.max_resource
	var pyre: Ability = _card("Funeral Pyre")
	ok(not scene.call("_ability_usable", py, pyre),
		"Funeral Pyre is DARK with nothing burning")
	scene.call("_apply_status", _live_foes(scene)[0], "burn", 3, 0, 6, py)
	ok(scene.call("_ability_usable", py, pyre),
		"...and LIGHTS the moment something is alight")
	# SLOW BURN IS DELIBERATELY UNGATED — its marker rides enemies not yet
	# alight, so casting it before the fire is a real line of play. This is the
	# decision made visible, not an omission.
	_live_foes(scene)[0].remove_status("burn")
	ok(scene.call("_ability_usable", py, _card("Slow Burn")),
		"Slow Burn is usable on an UNLIT field — the setup half of its own combo")
	scene.queue_free()
	await process_frame

	var cscene := await _spawn("cryomancer", ["raider", "raider"])
	var cryo := _mage(cscene, "permafrost")
	if cryo == null:
		cscene.queue_free()
		return
	cryo.resource = cryo.max_resource
	var kf: Ability = _card("Killing Frost")
	ok(not cscene.call("_ability_usable", cryo, kf),
		"Killing Frost is DARK with nothing Chilled")
	cscene.call("_apply_status", _live_foes(cscene)[0], "chilled", 3, 0, 0, cryo)
	ok(cscene.call("_ability_usable", cryo, kf),
		"...and LIGHTS once something is")
	cscene.queue_free()
	await process_frame

	var ascene := await _spawn("arcanist", ["raider", "raider"])
	var arc := _mage(ascene, "resonance")
	if arc == null:
		ascene.queue_free()
		return
	arc.resource = arc.max_resource
	var bolt: Ability = _card("Arcane Bolt")
	arc.second_resource = 0
	ok(not ascene.call("_ability_usable", arc, bolt),
		"Arcane Bolt is DARK at zero Resonance — a 30-Mana cast for nothing")
	arc.second_resource = 1
	ok(ascene.call("_ability_usable", arc, bolt),
		"...and LIGHTS at one, because cashing a shallow meter is a real choice")
	ascene.queue_free()
	await process_frame
