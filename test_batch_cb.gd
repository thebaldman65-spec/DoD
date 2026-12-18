# test_batch_cb.gd — TRANCHE 3, THE MAGE NINE.
# Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_cb.gd
#
# NO --quit-after: it kills a --script run mid-way and prints nothing (the AN
# gotcha). This suite SPAWNS LIVE BATTLES, so it parks on the first
# process_frame (autoloads are not in the tree during _initialize). It does NOT
# want --fixed-fps 12 — nothing here runs a battle to completion; every check
# drives its ability or its damage by hand.
#
# WHAT IT PROTECTS. §7 named eight clauses that could silently do nothing or the
# wrong thing, plus Threshold's refusal. EVERY ONE IS DRIVEN LIVE, and for most
# of them THE OBVIOUS ASSERTION IS NOT THE DISCRIMINATING ONE — a broken
# implementation would pass it while doing something adjacent and wrong:
#
# · FIREDRAW takes UP TO 4 from each OTHER enemy. "The target's Burn got
#   deeper" is trivially true of any transfer, and — the trap that cost this
#   suite its first draft — THE TRANSFER IS CONSERVATIVE, so a version that
#   wrongly drew from the target too lands on the SAME total and passes every
#   obvious check. The field is therefore built with a source holding LESS than
#   the cap (2) and one holding MORE (10), which tells "up to 4" from both "4 or
#   nothing" and "all of it"; and the target-exclusion is driven UNDER AN
#   EMBERKEEP WINDOW, where the doubling breaks the conservation and the two
#   readings diverge loudly (22 against 26).
# · PYRE WAKE produces one fire and one hit PER TURN CONSUMED. "It did damage"
#   is trivially true of a per-cast implementation, so it is driven on a
#   SINGLE-ENEMY field where every scattered fire lands back on the same body:
#   five turns consumed must leave exactly five turns of fresh Burn standing,
#   where a per-cast version leaves one.
# · EMBERKEEP doubles at APPLICATION. "The burn is longer" would be true of a
#   retroactive version too, so a fire is laid BEFORE the window and asserted
#   UNCHANGED in the same check as one laid inside it, and a SECOND applier's
#   fire is asserted undoubled — which is what tells "his Burn" from "all Burn".
# · DEEP WINTER reads HALF the held enemy's stacks. "Everyone got Chilled" is
#   trivially true of a copy-all version, so the hold is built at FOUR and the
#   field asserted at TWO, and the no-hold case is asserted to change nothing.
# · COLD IRON doubles against a Frozen target AND DOES NOT RELEASE THE HOLD.
#   The second half is the negative control that matters, and it is driven
#   beside ICE LANCE in the same battle — the Lance releases, this must not.
# · FROSTBIND mirrors at 40% WITHOUT THE MIRROR MIRRORING. "The partner took
#   damage" is trivially true of a recursing version, so the FIRST victim's own
#   loss is asserted EXACT: a mirror that mirrored back would add 16% to it.
#   The pair is also driven to the freeze threshold together, which is where
#   BN's guard has to hold.
# · RESONANT FIELD reads his bonus LIVE. "The ally hit harder" is trivially true
#   of a cast-time snapshot, so the SAME ally's blow is measured at two
#   different Arcanist stack counts with the field opened ONCE — a snapshot
#   returns the same number twice.
# · UNMAKING ignores resistance AND armor. Either alone would pass a check that
#   only gave the enemy one of them, so the discriminating case is an enemy
#   carrying BOTH, measured against a naked control taking the identical blow.
#
# HARNESS NOTE THAT WILL SAVE THE NEXT AUTHOR A BISECT: several checks compare
# ONE BLOW AGAINST ONE BLOW, and the first line of the strike block is
# `randf_range(0.9, 1.1)`. BQ killed the CRIT roll for this class of check and
# BS found the VARIANCE roll is the half that survived it. Both are handled:
# `crit_bonus = -1.0` at spawn, and `_seeded()` immediately before each blow of
# a pair so the two draw the SAME variance. Forced determinism, never a retry
# (the AK/AL/AR discipline).
extends SceneTree

# BATCH DD — THE ONE AUTHORED BATTLE FIXTURE FOR THE SUITES. `_spawn` stood in
# 37 suites as 36 bodies and `_kill` in 14 as one; both are authored once now.
# This suite keeps its own SIGNATURE and delegates, so not one call site moved.
const Fixture = preload("res://suite_fixture.gd")


# Mirrored from battle.gd so each check states what it depends on rather than
# hiding it inside a magic number.
const FROSTBIND_SHARE_TEST := 0.40
const THRESHOLD_STACKS_TEST := 15
const EMBERKEEP_MULT_TEST := 2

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
# Moved here: Emberkeep, Resonant Field.
const NINE := {
	"Firedraw":       ["pyromancer", 25, 2.5, 4, 0],
	"Pyre Wake":      ["pyromancer", 25, 2.5, 4, 0],
	"Emberkeep":      ["pyromancer", 20, 1.0, 4, 0],
	"Deep Winter":    ["cryomancer", 25, 2.5, 4, 0],
	"Cold Iron":      ["cryomancer", 20, 2.0, 3, 6],
	"Frostbind":      ["cryomancer", 25, 2.5, 4, 0],
	"Resonant Field": ["arcanist", 25, 1.0, 4, 0],
	"Threshold":      ["arcanist", 20, 1.5, 5, 0],
	"Unmaking":       ["arcanist", 30, 3.0, 5, 8],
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
	Profile.save_path = "user://profile_batch_cb_test.json"
	Profile.loaded = false
	Profile.data = {}

	_pools()
	_definitions()
	_synergy_rule()
	_names()
	_backdraft_collision()
	_status_lists()
	_one_refund_door()
	_two_bypass_doors()
	_docs()

	await _live_firedraw()
	await _live_pyre_wake()
	await _live_emberkeep()
	await _live_deep_winter()
	await _live_cold_iron()
	await _live_frostbind()
	await _live_resonant_field()
	await _live_threshold()
	await _live_unmaking()

	if FileAccess.file_exists("user://profile_batch_cb_test.json"):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path("user://profile_batch_cb_test.json"))
	Profile.save_path = "user://profile.json"
	Profile.loaded = false
	Profile.data = {}

	print("BATCH CB: %d checks, %d FAILED" % [checks, fails.size()])
	for f in fails:
		print("  FAIL: ", f)
	quit(1 if fails.size() > 0 else 0)


# ---------- the pools ----------

func _pools() -> void:
	# THE ASYMMETRY CAME BACK HERE AND POINTED THE OTHER WAY — CB paid tranche
	# 3's first third — and closed at CI, when all twelve drafted from eight.
	# **FOLDED BY BATCH HD §3.** Two loops stood here asking each lineage's SHELF
	# for at least eight, through seven inversions of one question, *did a pool
	# quietly empty*. The question is kept; what moved is what a pool IS. Since
	# GP a hero draws his class's one pool, so a shelf floor reds on a card moved
	# between two shelves of one class and says nothing when the gate thins what
	# a no-engine hero is offered. The helper the twelve suites share asks both
	# halves of each class's pool at the floors HD measured; it also takes the
	# class-wide shelves' floor of three from further down.
	for fl in Fixture.class_pool_floors("test_batch_cb pools"):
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
	ok(total >= 125, "the spec pools have FALLEN to %d, below the 125 that shipped"
		% total)
	var draft_total := total
	for cls in Classes.CLASS_DRAFT_POOLS:
		draft_total += Classes.class_draft_pool(cls).size()
	ok(draft_total >= 149, "the draft has FALLEN to %d, below the 149 that shipped"
		% draft_total)
	# CLASS_DRAFT_POOLS IS BYTE-UNTOUCHED — this batch adds no class card, and a
	# spec ability leaking into a class pool is the BQ/BR/BT negative control.
	# (The class-wide shelf's floor of three that stood beside it is FOLDED BY
	# BATCH HD §3 into the per-class floor at the top of this function.)
	# **RETIRED BY BATCH HH §2 — SUPERSEDED, KEPT AND SAID TO BE KEPT.** The loop
	# here asked, of every NINE card and every class, that the card is not on the
	# class-wide shelf. **GP made that shelf part of its class's one pool**, so a
	# shelf is where a card was written down: a card moved onto its own class's
	# class-wide shelf changes nothing a hero is offered. The defect this guarded — a
	# card on two shelves — is asked by `_names()` below ("is not in a spec pool as
	# well", over every class-wide card), which HG's control c2 turned red and HH
	# re-drove; a card moved into ANOTHER class's pool thins its own class's floor at
	# the top of this function. The loop is still walked and PRINTED as the record;
	# what is asserted is the fact that retired it, one pool a class, so the day the
	# shelves are split again this goes red and says the old question is live.
	var on_wide: Array = []
	for cls in Classes.CLASS_DRAFT_POOLS:
		for n in NINE:
			if Classes.class_draft_pool(cls).has(n):
				on_wide.append("%s/%s" % [cls, n])
	var gp := Fixture.one_pool_a_class("test_batch_cb, the BQ/BR/BT leak arm (a NINE card on a class-wide shelf)")
	ok(bool(gp[0]), String(gp[1]))
	print("  [record] the BQ/BR/BT leak arm, retired at HH §2 onto `_names()`: %d of %d NINE cards sit on a class-wide shelf %s" % [
		on_wide.size(), NINE.size(), str(on_wide)])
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
	for n in NINE:
		for spec in Classes.SPEC_POOLS:
			ok(not Classes.SPEC_POOLS[spec].has(n),
				"%s did not leak into the boss SPEC pool %s" % [n, spec])


func _definitions() -> void:
	for n in NINE:
		var spec: String = NINE[n][0]
		ok(Classes.spec_draft_pool(spec).has(n),
			"%s is in the %s draft pool" % [n, spec])
		var ab: Ability = Classes.draft_ability(n)
		ok(ab != null, "%s has a definition" % n)
		if ab == null:
			continue
		ok(ab.cost == NINE[n][1], "%s costs %d (got %d)" % [n, NINE[n][1], ab.cost])
		ok(is_equal_approx(ab.delay, NINE[n][2]),
			"%s arrives at %s (got %s)" % [n, NINE[n][2], ab.delay])
		ok(ab.cooldown == NINE[n][3],
			"%s cools %d (got %d)" % [n, NINE[n][3], ab.cooldown])
		# BREAK DAMAGE ASSIGNED DELIBERATELY, NOT BY OMISSION — the standing rule
		# since BO. TWO of the nine are attacks and carry it; the other seven
		# land no blow, so Break would be Break from nowhere. PYRE WAKE is the
		# interesting one: it DOES deal damage and still carries none, because
		# its hit count is unbounded (a twelve-turn stack is twelve hits) and a
		# per-hit Break term on an uncapped count is the squaring trap.
		ok(ab.pressure == NINE[n][4],
			"%s carries %d Break (got %d)" % [n, NINE[n][4], ab.pressure])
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
		ok(Classes.pool_ability(n) != null,
			"%s resolves through pool_ability" % n)
	# THE TWO THAT ARE ORDINARY ATTACKS CARRY NO `special`, WHICH IS THE WHOLE
	# REASON THEY GET THE STRIKE PIPELINE (crit, variance, resists, armor, Break,
	# the parry roll and the compounding Resonance curve). ASSERTED BOTH WAYS,
	# because either half getting it wrong is silent (BV's rule).
	for n in ["Cold Iron", "Unmaking"]:
		ok(Classes.draft_ability(n).special == "",
			"%s is an ordinary attack, not a special" % n)
		ok(Classes.draft_ability(n).damage > 0, "%s deals damage" % n)
	for n in ["Firedraw", "Pyre Wake", "Emberkeep", "Deep Winter", "Frostbind",
			"Resonant Field", "Threshold"]:
		ok(Classes.draft_ability(n).special != "",
			"%s resolves through a special" % n)
	# FROSTBIND IS THE ONLY ONE THAT NAMES TWO ENEMIES, and it uses the EXISTING
	# picker rather than a new one — §3's conditional was false and this is the
	# assertion that records it.
	ok(Classes.draft_ability("Frostbind").choose_two,
		"Frostbind uses the existing two-target picker (choose_two)")
	for n in NINE:
		if n == "Frostbind":
			continue
		ok(not Classes.draft_ability(n).choose_two,
			"%s names at most one enemy" % n)
	# None of the nine is an area attack, so none auto-targets the field.
	for n in NINE:
		ok(not Classes.draft_ability(n).aoe, "%s is not an area attack" % n)


func _synergy_rule() -> void:
	# BT's STANDING RULE, MADE MECHANICAL AND STILL BINDING: every ability from
	# tranche 2 onward NAMES what it builds with. A card nobody plans around is
	# a card that fills a slot, and the cheapest way for that to creep back is
	# for the next author to skip the line.
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/classes.gd")
	var start := src.find("BATCH CB: TRANCHE 3, THE MAGE NINE")
	ok(start > 0, "the CB block is findable in classes.gd")
	if start < 0:
		return
	var block := src.substr(start, src.find("BATCH BU: TRANCHE 2", start) - start)
	ok(block.length() > 2000, "the CB block is a real region (%d chars)"
		% block.length())
	# ANCHORED PER ABILITY rather than per block: BW's entries are interleaved
	# with BP's and there is no single contiguous region to slice, so the habit
	# of anchoring on the CARD is the durable one.
	for n in NINE:
		var at := block.find('"%s":' % n)
		ok(at > 0, "%s's definition is inside the CB block" % n)
		if at <= 0:
			continue
		# The comment above it is the ability's own, bounded by the previous
		# definition — so a shared header cannot satisfy all nine at once.
		var prev := 0
		for m in NINE:
			if m == n:
				continue
			var pat := block.find('"%s":' % m)
			if pat >= 0 and pat < at and pat > prev:
				prev = pat
		var comment := block.substr(prev, at - prev)
		ok(comment.contains("AXIS"), "%s carries an AXIS line" % n)
		ok(comment.contains("SYNERGY"), "%s carries a SYNERGY line" % n)


func _names() -> void:
	# BR §1'S SWEEP, SHIPPED AS A TEST. An ABILITY-vs-ABILITY duplicate is a REAL
	# BREAK because `pool_ability` is keyed on `display_name`; everything else is
	# a label collision that ships flagged.
	var seen := {}
	for spec in Classes.SPEC_DRAFT_POOLS:
		for n in Classes.spec_draft_pool(spec):
			ok(not seen.has(n), "%s appears in exactly one spec draft pool" % n)
			seen[n] = spec
	# **BATCH HH §2 — THREE RETIRED ARMS STAND ON THIS ONE, TWO OF THEM IN OTHER
	# SUITES.** HG's control c2 put eight lineage cards on the Warrior class-wide shelf
	# beside their own, and this arm named all eight: so it is what this suite's leak
	# arm in `_pools()` was retired onto, and — with `test_batch_bt`'s and
	# `test_batch_ce`'s whole-draft sweeps — what `test_batch_bp` §5's tranche arm and
	# `test_batch_cp` §2's class-wide half stand on, having no such arm of their own.
	# Each names this sweep at its own site. Retiring or narrowing it narrows them.
	for cls in Classes.CLASS_DRAFT_POOLS:
		for n in Classes.class_draft_pool(cls):
			ok(not seen.has(n), "%s is not in a spec pool as well" % n)
			seen[n] = cls
	# Against every TALENT-GRANTED ability in the game, which is the half that
	# actually bit this batch — see `_backdraft_collision` below.
	#
	# **BATCH FX — RE-POINTED AT THE ONE TREE, AND IT HAD BEEN WALKING NOTHING.**
	# It read `Talents.LANE_TREES.get(spec, [])` over `Classes.SPEC_IDS`, whose
	# keys are the four CLASSES, while the twelve trees were keyed by SPEC — so
	# on the tree FX replaced every lookup missed and the loop walked zero nodes.
	# (It would have met no grant anyway: the last one left the trees at DO.)
	# FX deleted the twelve trees, and this walks every node of the one tree
	# that replaced them. It still meets no grant, because that tree grants
	# nothing — and `_backdraft_collision` below now ASSERTS that, over a walk it
	# proves is real, so this loop's silence is a stated rule, not a blind spot.
	for node in Talents.TREE:
		var payload: Dictionary = node.get("payload", {})
		for key in ["new_ability", "grant_ability"]:
			if not payload.has(key):
				continue
			var granted = payload[key]
			var gname: String = granted if granted is String \
				else String(granted.get("display_name", ""))
			if gname == "":
				continue
			for n in NINE:
				ok(gname != n,
					"%s does not collide with the one tree's talent grant '%s'" % [
						n, gname])
	# And against every RUNE name in the pool — the last third of BR §1's
	# sweep, read off the live data rather than from a transcription here.
	for rid in Runes.ids():
		var rname: String = String(Runes.config(rid).get("name", ""))
		for n in NINE:
			ok(rname != n, "%s is not also a rune name" % n)


func _backdraft_collision() -> void:
	# §1 ASKED FOR THE BACKDRAFT NAME TO BE CONFIRMED FREE AND IT WAS NOT.
	# **BATCH DO MADE IT FREE, AND THIS SECTION IS INVERTED RATHER THAN
	# DELETED.** `py_melt` (Pyromancer, Kindling row 4) both CARRIED the name
	# Backdraft and GRANTED an ability whose `display_name` was Backdraft; BS
	# renamed the INFERNO row-5 node to Backblast to dodge exactly this and left
	# the Kindling node standing. DO's charter ended the grant — a talent may not
	# hand out an ability — so the CARD moved into the Pyromancer's draft pool
	# and the CELL was re-authored as **Melt**. One name, one owner.
	#
	# WHAT THIS ASSERTS NOW IS THE ABSENCE OF THE COLLISION, IN BOTH HALVES:
	# the node must not carry the name and must not grant anything, and the
	# ability must be a real draft card. A batch that "restored" either half
	# would re-create the fault CB found.
	#
	# **BATCH FX — BOTH HALVES RE-POINTED AT THE ONE TREE, AND ONE CHECK DELETED
	# (DG §2).** FX deleted the twelve spec trees and `py_melt` with them, so the
	# two halves are asked of the tree a Pyromancer wears now: NO node of
	# `Talents.TREE` carries the name Backdraft, and NO node of it grants
	# anything at all — DO's charter, which FX's line keeps (a talent may not
	# touch an ability). THE THIRD CHECK IS DELETED, AND IT WAS ONE CHECK: "the
	# py_melt node still exists, with its id and its cell" asked that the cell DO
	# re-authored had kept its id, lane and row, so a saved allocation priced off
	# that row stayed right. Its subject is a cell of a deleted tree and nothing
	# in the one tree answers it — no node there is py_melt or re-authors it, and
	# the v3 fold drops every v2 cell. Pinning the id ABSENT instead would assert
	# a fact about FX rather than about this card, and would put a dead id back
	# into the code as a live-looking literal. **IT WAS ALSO THE GUARD THAT THE
	# TWO CHECKS BESIDE IT HAD RUN AT ALL** — with the node not found they
	# silently did not — and that half is live, because a walk over an empty
	# tree passes both. So each of the two now carries its own proof that the
	# walk read a real tree: the guard's question is kept without its subject.
	var walked := 0
	var named := 0
	var grants := 0
	for node in Talents.TREE:
		walked += 1
		if String(node.get("name", "")) == "Backdraft":
			named += 1
		if Talents.granted_name(node.get("payload", {})) != "":
			grants += 1
	ok(walked > 0 and named == 0,
		"no node of the one tree carries the card name Backdraft (%d of %d nodes do)"
			% [named, walked])
	ok(walked > 0 and grants == 0,
		"no node of the one tree grants anything — a talent may not (DO's charter, kept by FX's line; %d of %d nodes do)"
			% [grants, walked])
	# The name resolves to the DRAFT card now, and to nothing else.
	ok(Classes.draft_ability("Backdraft") != null,
		"Backdraft is a DRAFT card now")
	ok(Classes.pool_ability("Backdraft") != null,
		"...and the name still resolves, as it always has")
	var homes: Array = []
	for spec in Classes.SPEC_DRAFT_POOLS:
		if Classes.spec_draft_pool(spec).has("Backdraft"):
			homes.append(String(spec))
	ok(homes == ["pyromancer"],
		"Backdraft drafts from the Pyromancer and nowhere else (%s)" % str(homes))
	# Firedraw is the card that was renamed AROUND the collision at CB, and it
	# stays renamed: two distinct cards in one pool, which is the point.
	ok(Classes.spec_draft_pool("pyromancer").has("Firedraw"),
		"the card CB renamed still ships as Firedraw, beside Backdraft")


func _status_lists() -> void:
	# THE SPLIT BU's SUFFERING TRAP MADE NECESSARY. The two enemy-side statuses
	# must be in DEBUFF_IDS — not for the cleanse (that is a bonus) but because
	# `_dispellable_buffs` is DERIVED from the absence, so an unlisted affliction
	# on an enemy is something a Mage's own Dispel would strip FOR the enemy.
	for sid in ["frostbind", "unmade"]:
		ok(BattleUnit.DEBUFF_IDS.has(sid),
			"%s is a listed debuff, so Dispel cannot strip it for the enemy" % sid)
	# The three hero-side ones must NOT be listed: a debuff on a hero is
	# something an enemy mender's rite would take, and these are his own buffs.
	for sid in ["emberkeep", "resonant_field", "threshold_lock"]:
		ok(not BattleUnit.DEBUFF_IDS.has(sid),
			"%s sits on a HERO and is not a debuff" % sid)
	# Every one of the five is rendered, or its chip is a blank square.
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	for sid in ["emberkeep", "frostbind", "unmade", "resonant_field",
			"threshold_lock"]:
		ok(src.contains('"%s": [' % sid),
			"%s has a STATUS_INFO entry" % sid)


func _one_refund_door() -> void:
	# AR'S RULE, STILL WORKING: Overburn's refund has ONE implementation and a
	# new consumer inherits it. PYRE WAKE IS THE SIXTH — the pinned count goes
	# 5 -> 6, which is BO's reason for pinning a count rather than the count
	# decaying quietly.
	var src := _strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	var n := src.count("_overburn_refund(")
	# One declaration plus six call sites.
	ok(n == 7, "there is ONE refund door with SIX consumers (got %d mentions)" % n)
	ok(src.contains("func _overburn_refund("),
		"the one implementation is still a function")


func _two_bypass_doors() -> void:
	# §1 ASKED WHETHER A COMBINED RESISTANCE-AND-ARMOR BYPASS ALREADY EXISTED.
	# IT DOES NOT — there are TWO separate sites and Unmaking is the first thing
	# in the game to use both. Asserted at the source, because the failure a
	# later batch would introduce is deleting one of the two and leaving the
	# ability's description promising both.
	var src := _strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	ok(src.contains('if ab.display_name == "Unmaking":') \
			and src.contains("resist = 0.0"),
		"Unmaking zeroes RESISTANCE at the resist block")
	ok(src.contains('or ab.display_name == "Unmaking":') \
			and src.contains("effective_armor = 0.0"),
		"Unmaking joins the ARMOR bypass arm")
	# The armor arm is shared with the four that were already there — a second
	# copy of "armor is zero" is how the two would drift.
	# LI: the general bypasses are `_blow_armor`'s (the shared door's), so the strike block is `_resolve`'s body, and the
	# door piece holds exactly one zero of its own.
	# REFACTOR battle-resolve, part 2: `_resolve`'s body moved into stage functions it calls, so the window from its
	# `func` line to the next holds only the calls and would bound a count of nothing; the strike block is read as
	# `_resolve` and its stages (`battle_source.gd`'s `function_text`), comments stripped as `src` is.
	var cb_at := src.find("func _resolve(")
	var cb_rs := _strip_comments(preload("res://battle_source.gd").function_text("_resolve"))
	var cb_ba := src.find("func _blow_armor(")
	var cb_bz := src.find("\nfunc ", cb_ba + 1)
	ok(cb_at >= 0 and cb_ba >= 0 and cb_rs.count("effective_armor = 0.0") <= 2
			and src.substr(cb_ba, cb_bz - cb_ba).count("effective_armor = 0.0") == 1,
		"there is still ONE armor-bypass arm in the strike block")


func _strip_comments(src: String) -> String:
	# BS's RULE: this batch's own comments NAME the things being asserted (the
	# Backdraft collision, "resist = 0.0"), so a bare `contains` over raw source
	# would pass against a file that only TALKS about them.
	var out := ""
	for line in src.split("\n"):
		var t := line.strip_edges()
		if t.begins_with("#"):
			continue
		out += line + "\n"
	return out


# ---------- live harness ----------

# BATCH GS added `lineage` — a lineage's own cards (Ice Lance among them) left
# its opening kit for its shelf, so a check that needs one ON THE BAR seats the
# lineage's cards as DRAFTED (the fixture's `lineage_cards`) and finds it by name.
func _spawn(spec: String, lineup: Array, learned := {}, lineage := false) -> Node:
	var opts := {"enemies": lineup, "talents": {1: learned.duplicate()},
		"deterministic": true, "crit": -1.0}
	if lineage:
		opts["lineage_cards"] = true
	return await Fixture.spawn(self, ["berserker", spec, "inquisitor", "beastmaster"], opts)


func _mage(scene: Node, passive: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if not h.is_companion and h.has_engine(passive):
			return h
	return null


func _live_foes(scene: Node) -> Array:
	return scene.get("enemies").filter(func(e): return not e.dead)


func _seeded() -> void:
	seed(20260815)


func _card(name: String) -> Ability:
	return Classes.draft_ability(name)


func _burn_turns(u: BattleUnit) -> int:
	return maxi(int(u.get_status("burn").get("turns", 0)), 0)


# ---------- §2 live: the Pyromancer three ----------

func _live_firedraw() -> void:
	var scene := await _spawn("pyromancer", ["raider", "raider", "archer"])
	var py := _mage(scene, "overburn")
	ok(py != null, "the Pyromancer spawned")
	if py == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	ok(foes.size() == 3, "three enemies stand")
	var mark: BattleUnit = foes[0]
	var shallow: BattleUnit = foes[1]
	var deep: BattleUnit = foes[2]
	# THE CONSTRUCTION THAT DISCRIMINATES "UP TO 4". One source holds LESS than
	# the cap and one holds MORE, so a "4 or nothing" version and a "take it all"
	# version each land on a different, wrong number.
	scene.call("_apply_status", shallow, "burn", 2, 0, 6, py)
	scene.call("_apply_status", deep, "burn", 10, 0, 6, py)
	ok(_burn_turns(mark) == 0, "the target starts unlit")
	await scene.call("_resolve", py, _card("Firedraw"), mark, "good")
	ok(_burn_turns(shallow) == 0,
		"the shallow source gave its 2 and is out (got %d)" % _burn_turns(shallow))
	# BATCH CQ §3 — SIX SINCE CN §3'S FOLD (`FIREDRAW_TAKE_PERFECT`), so the
	# deep source is left holding four rather than six.
	ok(_burn_turns(deep) == 4,
		"the deep source gave exactly 6 of its 10 (got %d left)" % _burn_turns(deep))
	ok(_burn_turns(mark) == 8,
		"the target carries 2 + 6 = 8 (got %d)" % _burn_turns(mark))
	scene.queue_free()
	await process_frame

	# THE TARGET'S OWN BURN IS NEVER TOUCHED — and this is the half that needs a
	# construction, because THE TRANSFER IS CONSERVATIVE: a version that wrongly
	# drew from the target too would move MORE turns and give them all back, and
	# every obvious assertion would pass. Under an EMBERKEEP window the deposit
	# is DOUBLED, which breaks the conservation and separates the two readings.
	var s2 := await _spawn("pyromancer", ["raider", "raider", "archer"])
	var py2 := _mage(s2, "overburn")
	if py2 == null:
		s2.queue_free()
		return
	var f2 := _live_foes(s2)
	var mark2: BattleUnit = f2[0]
	s2.call("_apply_status", mark2, "burn", 6, 0, 6, py2)
	s2.call("_apply_status", f2[1], "burn", 4, 0, 6, py2)
	s2.call("_apply_status", f2[2], "burn", 4, 0, 6, py2)
	# Open the window WITHOUT re-applying anything (the marker only affects
	# arrivals), then draw.
	py2.add_status("emberkeep", "Emberkeep", "Ek", Color.WHITE, 3, "", 0, 0)
	ok(_burn_turns(mark2) == 6, "the target's own 6 is untouched by the window")
	await s2.call("_resolve", py2, _card("Firedraw"), mark2, "good")
	# CORRECT: 8 turns drawn from the other two, doubled to 16, onto its own 6.
	# A version that drew from the target too would move 12, leave it on 2, and
	# land on 26.
	ok(_burn_turns(mark2) == 22,
		"the target keeps its own 6 and gains a doubled 16 = 22 (got %d) — 26 would mean it drew from itself"
			% _burn_turns(mark2))
	s2.queue_free()
	await process_frame

	# WITH ONE ENEMY ON THE FIELD IT MOVES NOTHING.
	var s3 := await _spawn("pyromancer", ["raider"])
	var py3 := _mage(s3, "overburn")
	if py3 == null:
		s3.queue_free()
		return
	var lone: BattleUnit = _live_foes(s3)[0]
	s3.call("_apply_status", lone, "burn", 7, 0, 6, py3)
	await s3.call("_resolve", py3, _card("Firedraw"), lone, "good")
	ok(_burn_turns(lone) == 7,
		"with one enemy standing nothing moves (got %d)" % _burn_turns(lone))
	s3.queue_free()
	await process_frame


func _live_pyre_wake() -> void:
	# DRIVEN ON A SINGLE-ENEMY FIELD ON PURPOSE: every scattered fire lands back
	# on the same body, so "one fire PER TURN CONSUMED" becomes an exact,
	# readable number. A per-CAST implementation leaves ONE turn standing where
	# this must leave five.
	var scene := await _spawn("pyromancer", ["chief"])
	var py := _mage(scene, "overburn")
	ok(py != null, "the Pyromancer spawned for Pyre Wake")
	if py == null:
		scene.queue_free()
		return
	var mark: BattleUnit = _live_foes(scene)[0]
	mark.max_hp = 4000
	mark.hp = 4000
	# `_resolve` DEDUCTS the ability's cost (battle.gd's spend block), so the
	# Mana delta below is cost-THEN-refund and the check states both halves
	# rather than pretending the refund is the only thing that moved (BT's
	# Funeral Pyre note, one tranche later).
	py.max_resource = 100
	py.resource = 90
	scene.call("_apply_status", mark, "burn", 5, 0, 6, py)
	ok(_burn_turns(mark) == 5, "the target carries a 5-turn Burn")
	var mana_was: int = py.resource
	var hp_was: int = mark.hp
	await scene.call("_resolve", py, _card("Pyre Wake"), mark, "good")
	ok(_burn_turns(mark) == 5,
		"five turns consumed become five fresh 1-turn fires on the only body standing (got %d)"
			% _burn_turns(mark))
	ok(mark.hp < hp_was, "and every one of them landed a blow")
	# THE REFUND GOES THROUGH THE ONE DOOR: 1 Mana per turn consumed.
	var pw_cost: int = _card("Pyre Wake").cost
	ok(py.resource - mana_was == 5 - pw_cost,
		"Overburn refunds 1 Mana per turn consumed: %d spent, 5 back (want %d, got %d)"
			% [pw_cost, 5 - pw_cost, py.resource - mana_was])
	scene.queue_free()
	await process_frame

	# AND IT CONSUMES *ALL* OF IT, not a skim: a deep stack empties in one cast.
	var s2 := await _spawn("pyromancer", ["chief", "raider"])
	var py2 := _mage(s2, "overburn")
	if py2 == null:
		s2.queue_free()
		return
	var f2 := _live_foes(s2)
	var deep: BattleUnit = f2[0]
	deep.max_hp = 4000
	deep.hp = 4000
	f2[1].max_hp = 4000
	f2[1].hp = 4000
	# BATCH JA §5 — THE BANK IS READ AT OVERBURN's ONE DOOR, NEVER OFF WHERE THE FIRES FELL. The arm read `deep`'s
	# Burn after the scatter and asked it be under nine; every turn consumed lands a fresh fire on a body the dice pick,
	# so all nine landing back on `deep` (one cast in 512 on two bodies) read nine and red the arm on a correct card — FM
	# and IZ each saw it once. What the card consumed is what the refund pays: one Mana a turn, through
	# `_overburn_refund`, read off the bank before a fire is laid. Nine back is the bank emptied; a skim pays less.
	# Room is left on the bar so the refund is never clamped (it pays at most what the bar lacks).
	py2.max_resource = 100
	py2.resource = 40
	var mana2_was: int = py2.resource
	var pw2_cost: int = _card("Pyre Wake").cost
	s2.call("_apply_status", deep, "burn", 9, 0, 6, py2)
	await s2.call("_resolve", py2, _card("Pyre Wake"), deep, "good")
	ok(py2.resource - mana2_was == 9 - pw2_cost,
		"the bank is emptied rather than skimmed: all nine turns consumed, refunded a Mana each (want %d, got %d)"
			% [9 - pw2_cost, py2.resource - mana2_was])
	ok(_burn_turns(deep) + _burn_turns(f2[1]) == 9,
		"and all nine turns landed again as fresh fires (got %d)" % (
			_burn_turns(deep) + _burn_turns(f2[1])))
	s2.queue_free()
	await process_frame


func _live_emberkeep() -> void:
	var scene := await _spawn("pyromancer", ["raider", "raider"])
	var py := _mage(scene, "overburn")
	ok(py != null, "the Pyromancer spawned for Emberkeep")
	if py == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	var old_fire: BattleUnit = foes[0]
	var new_fire: BattleUnit = foes[1]
	# A FIRE LAID BEFORE THE WINDOW — the retroactive-implementation control.
	scene.call("_apply_status", old_fire, "burn", 3, 0, 6, py)
	ok(_burn_turns(old_fire) == 3, "a 3-turn fire stands before the cast")
	await scene.call("_resolve", py, _card("Emberkeep"), py, "good")
	ok(py.has_status("emberkeep"), "the window is open")
	# BATCH CQ §3 — FOUR SINCE CN §3'S FOLD, AND THE FOLD MADE IT PERMANENT.
	# Emberkeep's cooldown is 4 and the window is now 4, so it can be re-opened
	# the turn it closes and never has to lapse. §2 flags it in that class and
	# the magnitude is UNREVIEWED — the value is pinned here so the change is
	# visible rather than absorbed, not because the designer has blessed it.
	ok(int(py.get_status("emberkeep").get("turns", 0)) == 4,
		"...for four turns — which now MEETS its own 4-turn cooldown")
	ok(_burn_turns(old_fire) == 3,
		"FIRE ALREADY ON THE BOARD IS UNTOUCHED (got %d) — that is Stoke's job"
			% _burn_turns(old_fire))
	# A FIRE LAID INSIDE THE WINDOW LANDS DOUBLED.
	scene.call("_apply_status", new_fire, "burn", 3, 0, 6, py)
	ok(_burn_turns(new_fire) == 3 * EMBERKEEP_MULT_TEST,
		"Burn applied inside the window lands at DOUBLE duration (want %d, got %d)"
			% [3 * EMBERKEEP_MULT_TEST, _burn_turns(new_fire)])
	# BATCH DH §2 — INVERTED, AND THE INVERSION IS THE BATCH. This assertion
	# read "a SECOND applier's Burn is not doubled" from CB until DH: the keep
	# was scoped to the SRC, so a Burn any other hero applied burned at its own
	# length while the Pyromancer stood beside it holding the window open. DH
	# makes him the PARTY'S Burn amplifier — the whole point of the clause is
	# that an ally's fire now rides it — so the old assertion pinned exactly the
	# rule the batch changed. It is inverted rather than deleted: the question
	# ("whose fire does the window reach?") is still worth asking, and only the
	# answer moved.
	var other := _mage(scene, "")
	if other == null:
		for h in scene.get("heroes"):
			if not h.is_companion and h != py:
				other = h
				break
	if other != null:
		var third: BattleUnit = foes[0]
		third.remove_status("burn")
		scene.call("_apply_status", third, "burn", 3, 0, 6, other)
		ok(_burn_turns(third) == 3 * EMBERKEEP_MULT_TEST,
			"a SECOND HERO's Burn IS doubled now — the keep is the party's (want %d, got %d)"
				% [3 * EMBERKEEP_MULT_TEST, _burn_turns(third)])
	# AND THE GUARD THAT MAKES THAT SAFE: "anyone" MEANS ANYONE IN THE PARTY.
	# `_apply_status`'s clause reads `src.is_hero`, so an ENEMY's fire — an
	# Ashblade's, a rune's — still lands at its own length. Without this the
	# card would double the fire eating the heroes, and the old src-scoping hid
	# that question because only he could ever hold the status. NEW AT DH, and
	# it is the +1 on this suite.
	var e_src: BattleUnit = foes[1]
	var e_mark: BattleUnit = foes[0]
	e_mark.remove_status("burn")
	scene.call("_apply_status", e_mark, "burn", 3, 0, 6, e_src)
	ok(_burn_turns(e_mark) == 3,
		"an ENEMY's Burn is NOT doubled by the party's keep (want 3, got %d)"
			% _burn_turns(e_mark))
	# AND A BATTLE-LONG FIRE IS NOT TURNED INTO -2. A negative turn count is a
	# PERMANENCE FLAG rather than a duration (BV's `full_turns` lesson).
	var perm: BattleUnit = foes[1]
	perm.remove_status("burn")
	scene.call("_apply_status", perm, "burn", -1, 0, 6, py)
	ok(int(perm.get_status("burn").get("turns", 0)) == -1,
		"a battle-long Burn stays battle-long rather than becoming -2 (got %d)"
			% int(perm.get_status("burn").get("turns", 0)))
	scene.queue_free()
	await process_frame


# ---------- §3 live: the Cryomancer three ----------

func _live_deep_winter() -> void:
	var scene := await _spawn("cryomancer", ["raider", "raider", "archer"])
	var cr := _mage(scene, "permafrost")
	ok(cr != null, "the Cryomancer spawned")
	if cr == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	# NO HOLD: it must change nothing at all, cleanly.
	await scene.call("_resolve", cr, _card("Deep Winter"), cr, "good")
	var any_chill := 0
	for f in _live_foes(scene):
		any_chill += f.status_stacks("chilled")
	ok(any_chill == 0,
		"with no hold Deep Winter does nothing (got %d stacks on the field)"
			% any_chill)
	# BUILD A HOLD AT FOUR, then copy HALF of it.
	var prisoner: BattleUnit = foes[0]
	# A DIRECT `_hold_freeze` NEEDS THE CHILL FIRST, which is GLACIAL PRISON's
	# own idiom rather than a harness quirk (BATCH DR §2 re-pointed this off the
	# card it retired; the idiom is unchanged and both cards used it): the
	# ordinary road into a hold is
	# the Chilled-4 branch of `_apply_status`, so a unit arriving without a
	# chilled status has no pile for `set_chilled_stacks` to write to and the
	# prison reads EMPTY. Skipping this is why the first draft of this check
	# measured a four-deep prison at zero.
	scene.call("_apply_status", prisoner, "chilled", 3, 0, 0, cr)
	scene.call("_hold_freeze", prisoner, cr, true)
	ok(scene.call("_is_held", prisoner), "the prisoner is held")
	ok(prisoner.status_stacks("chilled") == 4,
		"a held enemy sits at four stacks (got %d)"
			% prisoner.status_stacks("chilled"))
	await scene.call("_resolve", cr, _card("Deep Winter"), cr, "good")
	for f in _live_foes(scene):
		if f == prisoner:
			continue
		ok(f.status_stacks("chilled") == 2,
			"%s gains HALF the prison's four = 2 (got %d) — 4 would mean it copied the whole pile"
				% [f.unit_name, f.status_stacks("chilled")])
	scene.queue_free()
	await process_frame


# BATCH GS — the lineage's cards are seated: the Ice Lance control below needs
# the card ON HIS BAR, and it is drafted off his shelf now.
func _live_cold_iron() -> void:
	var scene := await _spawn("cryomancer", ["raider", "raider"], {}, true)
	var cr := _mage(scene, "permafrost")
	ok(cr != null, "the Cryomancer spawned for Cold Iron")
	if cr == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	var frozen: BattleUnit = foes[0]
	var free_foe: BattleUnit = foes[1]
	for f in foes:
		f.max_hp = 4000
		f.hp = 4000
		f.armor = 0.0
	scene.call("_apply_status", frozen, "chilled", 3, 0, 0, cr)
	scene.call("_hold_freeze", frozen, cr, true)
	ok(frozen.has_status("frozen"), "one enemy is Frozen and held")
	# THE SAME BLOW, TWICE, WITH THE SAME VARIANCE DRAW. `_seeded()` before each
	# is what makes a x2 readable rather than a coin flip (BS's rule).
	_seeded()
	var free_before: int = free_foe.hp
	await scene.call("_resolve", cr, _card("Cold Iron"), free_foe, "good")
	var free_dmg: int = free_before - free_foe.hp
	_seeded()
	var frozen_before: int = frozen.hp
	await scene.call("_resolve", cr, _card("Cold Iron"), frozen, "good")
	var frozen_dmg: int = frozen_before - frozen.hp
	ok(free_dmg > 0 and frozen_dmg > 0, "both blows landed")
	# A RATIO WITH OPEN GROUND between signal (2.0) and noise (~1.0), never a
	# bare `>` — BS's twofold rule.
	ok(float(frozen_dmg) > float(free_dmg) * 1.6,
		"a Frozen target takes DOUBLE (%d against %d)" % [frozen_dmg, free_dmg])
	# THE NEGATIVE CONTROL THAT MATTERS: the hold SURVIVES the blow.
	ok(scene.call("_is_held", frozen),
		"COLD IRON DOES NOT RELEASE THE HOLD — the cell stays shut")
	ok(frozen.has_status("frozen"), "...and the target is still Frozen")
	# AND ICE LANCE, IN THE SAME BATTLE, STILL DOES — otherwise "it does not
	# release" would be trivially true of a battle where nothing releases.
	var lance: Ability = null
	for a in cr.abilities:
		if a.display_name == "Ice Lance":
			lance = a
	ok(lance != null, "the Cryomancer holds Ice Lance to compare against")
	if lance != null:
		await scene.call("_resolve", cr, lance, frozen, "good")
		ok(not scene.call("_is_held", frozen),
			"CONTROL: Ice Lance DOES release the hold")
	scene.queue_free()
	await process_frame


func _live_frostbind() -> void:
	var scene := await _spawn("cryomancer", ["raider", "raider", "archer"])
	var cr := _mage(scene, "permafrost")
	ok(cr != null, "the Cryomancer spawned for Frostbind")
	if cr == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	var a: BattleUnit = foes[0]
	var b: BattleUnit = foes[1]
	var loose: BattleUnit = foes[2]
	for f in foes:
		f.max_hp = 4000
		f.hp = 4000
	scene.set("second_target", b)
	await scene.call("_resolve", cr, _card("Frostbind"), a, "good")
	ok(a.has_status("frostbind") and b.has_status("frostbind"),
		"both chosen enemies are bound")
	ok(not loose.has_status("frostbind"),
		"the third enemy is not — a bond is a PAIR, not a field")
	ok(scene.call("_frostbind_partner", a) == b
			and scene.call("_frostbind_partner", b) == a,
		"the bond resolves from BOTH ends")
	# THE MIRROR, AND THE CLAUSE THAT MATTERS. 100 dealt to A must put 40 on B —
	# and A's OWN loss must be EXACTLY 100. A mirror that mirrored back would add
	# 40% of 40 = 16 to A, which is the recursion §3 forbids.
	var a_was: int = a.hp
	var b_was: int = b.hp
	a.take_tick_damage(100, "-100", Color.WHITE)
	var a_lost: int = a_was - a.hp
	var b_lost: int = b_was - b.hp
	ok(a_lost == 100,
		"THE MIRROR DOES NOT MIRROR BACK: the struck enemy lost exactly 100 (got %d)"
			% a_lost)
	ok(b_lost == int(round(100 * FROSTBIND_SHARE_TEST)),
		"the partner suffers with it at 40%% (want %d, got %d)" % [
			int(round(100 * FROSTBIND_SHARE_TEST)), b_lost])
	ok(loose.hp == 4000, "and nobody outside the pair felt it")
	# CHILLED LANDING ON EITHER LANDS ON BOTH.
	var a_chill := a.status_stacks("chilled")
	var b_chill := b.status_stacks("chilled")
	scene.call("_apply_status", a, "chilled", 3, 0, 0, cr)
	ok(a.status_stacks("chilled") == a_chill + 1,
		"the struck partner gains the stack")
	ok(b.status_stacks("chilled") == b_chill + 1,
		"AND SO DOES THE OTHER (got %d, was %d)" % [
			b.status_stacks("chilled"), b_chill])
	# A CLEANSE ON ONE END BREAKS THE BOND HONESTLY rather than leaving a
	# half-bond pointing at a body that is no longer bound.
	b.remove_status("frostbind")
	ok(scene.call("_frostbind_partner", a) == null,
		"stripping ONE end breaks the bond from both directions")
	scene.queue_free()
	await process_frame

	# THE PAIR FREEZES TOGETHER, AND BN'S GUARD HOLDS WHILE IT DOES. Driving both
	# to the threshold through the bond is the exact arrangement where a freeze
	# could begin inside another freeze's release.
	var s2 := await _spawn("cryomancer", ["raider", "raider"])
	var cr2 := _mage(s2, "permafrost")
	if cr2 == null:
		s2.queue_free()
		return
	var f2 := _live_foes(s2)
	s2.set("second_target", f2[1])
	await s2.call("_resolve", cr2, _card("Frostbind"), f2[0], "good")
	for _i in 4:
		s2.call("_apply_status", f2[0], "chilled", 3, 0, 0, cr2)
	ok(f2[0].has_status("frozen") and f2[1].has_status("frozen"),
		"driving ONE partner to four freezes THE PAIR")
	# The guard is what makes that safe to write — assert it is still there and
	# still cleared, so a later batch cannot delete it for looking redundant.
	ok(not s2.get("_releasing"),
		"BN's re-entrancy guard is clear afterwards, not stuck on")
	ok(not s2.get("_frostbinding"),
		"and so is Frostbind's own Chilled-copy guard")
	ok(not s2.get("_frostbind_mirroring"),
		"and so is its damage-mirror guard")
	s2.queue_free()
	await process_frame


# ---------- §4 live: the Arcanist three ----------

func _live_resonant_field() -> void:
	var scene := await _spawn("arcanist", ["raider", "raider"])
	var arc := _mage(scene, "resonance")
	if arc == null:
		for h in scene.get("heroes"):
			if not h.is_companion and h.second_resource_name == "Resonance":
				arc = h
	ok(arc != null, "the Arcanist spawned")
	if arc == null:
		scene.queue_free()
		return
	var ally: BattleUnit = null
	for h in scene.get("heroes"):
		if not h.is_companion and h != arc:
			ally = h
			break
	ok(ally != null, "an ally stands to be armed")
	if ally == null:
		scene.queue_free()
		return
	var foe: BattleUnit = _live_foes(scene)[0]
	foe.max_hp = 40000
	foe.hp = 40000
	foe.armor = 0.0
	arc.second_resource = 4
	await scene.call("_resolve", arc, _card("Resonant Field"), arc, "good")
	ok(ally.has_status("resonant_field"), "the ally is standing in the field")
	# ALLIES ONLY: he already deals the FULL bonus.
	ok(not arc.has_status("resonant_field"),
		"THE ARCANIST IS NOT IN HIS OWN FIELD — he already has the whole curve")
	# THE STATUS CARRIES NO NUMBER (Null Field's rule) — that is what makes the
	# live read possible at all.
	ok(int(ally.get_status("resonant_field").get("power", 0)) == 0,
		"the status carries NO stamped value")
	# THE DISCRIMINATING CHECK: the SAME ally's blow, measured at two Arcanist
	# stack counts, with the field opened ONCE. A cast-time snapshot returns the
	# same number twice.
	var basic: Ability = ally.abilities[0]
	_seeded()
	var hp0: int = foe.hp
	await scene.call("_resolve", ally, basic, foe, "good")
	var low_dmg: int = hp0 - foe.hp
	arc.second_resource = 14
	_seeded()
	var hp1: int = foe.hp
	await scene.call("_resolve", ally, basic, foe, "good")
	var high_dmg: int = hp1 - foe.hp
	ok(low_dmg > 0 and high_dmg > 0, "both ally blows landed")
	ok(float(high_dmg) > float(low_dmg) * 1.3,
		"IT READS HIS METER LIVE: the same blow grew with him (%d -> %d)" % [
			low_dmg, high_dmg])
	# A DEAD ARCANIST PAYS NOBODY.
	arc.hp = 0
	arc.dead = true
	_seeded()
	var hp2: int = foe.hp
	await scene.call("_resolve", ally, basic, foe, "good")
	var dead_dmg: int = hp2 - foe.hp
	ok(dead_dmg < high_dmg,
		"a dead Arcanist pays nobody (%d against %d)" % [dead_dmg, high_dmg])
	scene.queue_free()
	await process_frame


func _live_threshold() -> void:
	var scene := await _spawn("arcanist", ["raider"])
	var arc := _mage(scene, "resonance")
	if arc == null:
		for h in scene.get("heroes"):
			if not h.is_companion and h.second_resource_name == "Resonance":
				arc = h
	ok(arc != null, "the Arcanist spawned for Threshold")
	if arc == null:
		scene.queue_free()
		return
	# FROM BELOW: it is a huge jump.
	arc.second_resource = 3
	await scene.call("_resolve", arc, _card("Threshold"), arc, "good")
	ok(arc.second_resource == THRESHOLD_STACKS_TEST,
		"Threshold SETS the meter to exactly %d (got %d)" % [
			THRESHOLD_STACKS_TEST, arc.second_resource])
	ok(arc.has_status("threshold_lock"), "and the lockout is up")
	# BATCH CQ §3 — TWO SINCE CN §3'S FOLD, and this one folded DOWNWARD: the
	# perfect bought a SHORTER lockout (`THRESHOLD_LOCK_TURNS_PERFECT` = 2
	# against the base 3), so the fold is a buff expressed as a smaller number.
	ok(int(arc.get_status("threshold_lock").get("turns", 0)) == 2,
		"...for two turns — the folded, shorter lockout")
	# IT REFUSES ALL GAIN, AT THE ONE DOOR. Driven through the door itself AND
	# through two of the cards §7 names, because a gate written per-card would
	# pass the first and fail the others.
	scene.call("_gain_resonance", arc, 5)
	ok(arc.second_resource == THRESHOLD_STACKS_TEST,
		"the ONE door refuses a raw gain (got %d)" % arc.second_resource)
	await scene.call("_resolve", arc, _card("Inner Arcane"), arc, "good")
	ok(arc.second_resource == THRESHOLD_STACKS_TEST,
		"INNER ARCANE cannot raise it either (got %d)" % arc.second_resource)
	var km := _card("Kindled Mind")
	if km != null:
		await scene.call("_resolve", arc, km, _live_foes(scene)[0], "good")
		ok(arc.second_resource == THRESHOLD_STACKS_TEST,
			"NOR KINDLED MIND, nor the passive's own +1 a damaging cast (got %d)"
				% arc.second_resource)
	# AND IT LAPSES: the lockout is a window, not a permanent state.
	for _i in 4:
		arc.tick_statuses()
	ok(not arc.has_status("threshold_lock"), "the lockout expires")
	scene.call("_gain_resonance", arc, 5)
	ok(arc.second_resource > THRESHOLD_STACKS_TEST,
		"and he can build again afterwards (got %d)" % arc.second_resource)
	scene.queue_free()
	await process_frame

	# FROM ABOVE IT IS A COST, AND THE CARD SAYS SO. This is the half that makes
	# "an emergency, not an opener" true rather than merely written down.
	var s2 := await _spawn("arcanist", ["raider"])
	var arc2 := _mage(s2, "resonance")
	if arc2 == null:
		for h in s2.get("heroes"):
			if not h.is_companion and h.second_resource_name == "Resonance":
				arc2 = h
	if arc2 == null:
		s2.queue_free()
		return
	arc2.second_resource = 24
	await s2.call("_resolve", arc2, _card("Threshold"), arc2, "good")
	ok(arc2.second_resource == THRESHOLD_STACKS_TEST,
		"cast above 15 it TAKES STACKS AWAY (24 -> %d)" % arc2.second_resource)
	s2.queue_free()
	await process_frame


func _live_unmaking() -> void:
	var scene := await _spawn("arcanist", ["raider", "raider"])
	var arc := _mage(scene, "resonance")
	if arc == null:
		for h in scene.get("heroes"):
			if not h.is_companion and h.second_resource_name == "Resonance":
				arc = h
	ok(arc != null, "the Arcanist spawned for Unmaking")
	if arc == null:
		scene.queue_free()
		return
	var foes := _live_foes(scene)
	var naked: BattleUnit = foes[0]
	var warded: BattleUnit = foes[1]
	for f in foes:
		f.max_hp = 40000
		f.hp = 40000
	naked.armor = 0.0
	naked.resists = {}
	# THE DISCRIMINATING CASE: the other enemy carries BOTH a heavy armor value
	# AND a heavy arcane resistance, so an implementation that bypassed only one
	# of the two reads visibly short.
	warded.armor = 0.60
	warded.resists = {"arcane": 0.75}
	arc.second_resource = 10
	_seeded()
	var n0: int = naked.hp
	await scene.call("_resolve", arc, _card("Unmaking"), naked, "good")
	var naked_dmg: int = n0 - naked.hp
	_seeded()
	var w0: int = warded.hp
	await scene.call("_resolve", arc, _card("Unmaking"), warded, "good")
	var warded_dmg: int = w0 - warded.hp
	ok(naked_dmg > 0 and warded_dmg > 0, "both Unmakings landed")
	# A RATIO WITH OPEN GROUND, NOT AN EQUALITY. The two blows are separate
	# casts and the ±10% variance roll is not suppressible by any field (BS's
	# finding), so an exact match is a coin flip. WITHOUT the two bypasses the
	# warded body would take 0.25 x 0.40 = ONE TENTH of the naked one, so the
	# ground between signal (~1.0) and failure (~0.1) is enormous.
	ok(float(warded_dmg) > float(naked_dmg) * 0.75,
		"RESISTANCE *AND* ARMOR ARE BOTH IGNORED: 60%% armor + 75%% arcane resist barely moved it (%d against %d)"
			% [warded_dmg, naked_dmg])
	# THE CONTROL THAT PROVES THE ARMOUR AND THE RESIST WERE REAL: an ordinary
	# arcane blow into the same body is cut hard. Without it, "the two are equal"
	# is satisfied by a target whose defences were never applied at all.
	var bolt := _card("Arcane Bolt")
	if bolt != null:
		_seeded()
		var cn: int = naked.hp
		await scene.call("_resolve", arc, bolt, naked, "good")
		var control_naked: int = cn - naked.hp
		_seeded()
		var cw: int = warded.hp
		await scene.call("_resolve", arc, bolt, warded, "good")
		var control_warded: int = cw - warded.hp
		ok(control_warded * 3 < control_naked,
			"CONTROL: an ordinary arcane blow IS cut by those defences (%d against %d)"
				% [control_warded, control_naked])
	# THE HEAL LOCK.
	ok(naked.has_status("unmade"), "the target is unmade")
	ok(int(naked.get_status("unmade").get("turns", 0)) == 3,
		"...for three turns")
	naked.hp = 100
	var healed: int = naked.heal_amount(500, true)
	ok(healed == 0, "IT CANNOT BE HEALED AT ALL (got %d)" % healed)
	ok(naked.hp == 100, "and its health did not move")
	# AND THE LOCK LAPSES rather than being permanent.
	for _i in 4:
		naked.tick_statuses()
	ok(not naked.has_status("unmade"), "the lock expires")
	ok(naked.heal_amount(50, true) > 0, "and healing works again afterwards")
	# IT PAYS PER STACK: the same cast at two meters.
	var s2 := await _spawn("arcanist", ["raider"])
	var arc2 := _mage(s2, "resonance")
	if arc2 == null:
		for h in s2.get("heroes"):
			if not h.is_companion and h.second_resource_name == "Resonance":
				arc2 = h
	if arc2 == null:
		scene.queue_free()
		s2.queue_free()
		return
	var t2: BattleUnit = _live_foes(s2)[0]
	t2.max_hp = 40000
	t2.hp = 40000
	t2.armor = 0.0
	arc2.second_resource = 4
	_seeded()
	var l0: int = t2.hp
	await s2.call("_resolve", arc2, _card("Unmaking"), t2, "good")
	var low: int = l0 - t2.hp
	arc2.second_resource = 16
	_seeded()
	var h0: int = t2.hp
	await s2.call("_resolve", arc2, _card("Unmaking"), t2, "good")
	var high: int = h0 - t2.hp
	ok(high > low * 2, "it pays 10%% of Attack PER STACK (%d at 4, %d at 16)"
		% [low, high])
	scene.queue_free()
	s2.queue_free()
	await process_frame


func _docs() -> void:
	# THE CONTENT THIS BATCH IS RESPONSIBLE FOR, NOT THE STAMP. The master.html
	# stamp gate is already duplicated THIRTEEN times (ah, bb, bn, bo, bp, bq,
	# br, bs, bt, bu, bv, bw, bx) and every one of them moves whenever any batch
	# bumps the timestamp; adding a fourteenth would make the next batch's
	# housekeeping worse for no new information. What is NOT covered by those
	# thirteen is whether the nine actually reached the player-facing table, and
	# that is the question worth asking here.
	var master := preload("res://battle_source.gd").get_file_as_string("res://docs/master.html")
	ok(master.length() > 1000, "master.html is readable")
	for n in NINE:
		ok(master.contains(n), "master.html documents %s" % n)
	# The draft table's own count, and the claim this batch is built on.
	# RE-POINTED BY BATCH CE, and both re-points are the ordinary kind: CB's own
	# claims were true of CB and the doc has moved past them. The QUESTION is
	# unchanged — does master.html state the live count in words, and does it
	# record which classes are complete — so a doc that quietly stopped saying
	# either still trips.
	# RE-POINTED BY BATCH CI, AND THE SECOND HALF IS AN INVERSION. The count in
	# words moved with the draft; and there is no longer a SUBSET of classes to
	# record as complete, because all four are — so what master.html has to say
	# is that ALL TWELVE specs draft from eight. A doc that quietly went back to
	# naming a subset would be describing a debt that has been paid.
	# BATCH DO MOVED BOTH NEEDLES BECAUSE IT MOVED BOTH SENTENCES. The count in
	# words went from a hundred and twenty to a hundred and forty-two, and the
	# FLATNESS claim became a FLOOR claim — nine pools are deeper than eight
	# now, so "all twelve draft from eight" would be a doc describing a shape
	# the game no longer has.
	# BATCH FR MOVED BOTH AGAIN, FOR DO'S OWN REASON, AND THE COUNT NEEDLE NOW
	# NAMES THE DRAFT RATHER THAN THE TABLE. DS took the Hunter three to ten and
	# DY lifted the floor to ten and the draft to 154 — so "at least eight" had
	# gone from a floor to a true-but-dead statement, and "a hundred and
	# forty-two" named neither the draft (154) nor the table under that heading
	# (127). **THE PIN IS THE DRAFT'S OWN COUNT** because that is the number the
	# pools decide: a later batch that authors a card moves it, and this arm says
	# so. The table's own 127 is deliberately NOT pinned here — it is a fact about
	# how much of the draft §6b catalogues, and check_cb has never asserted that.
	# BATCH GN MOVED IT AGAIN, FOR THE SAME REASON: five class-wide cards went
	# into the class kits, so the draft reads a hundred and forty-nine.
	# BATCH GS MOVED THE DRAFT AGAIN (29 cards onto the shelves, 149 -> 178) AND
	# THE NEEDLE STOPS BEING A HAND-COPIED WORD. It is rendered from the live
	# draft — every class's `draft_pool`, summed — so the question is unchanged
	# (does master.html state the live count in words?) and a batch that moves
	# the pools moves this with them. A leading "one" is dropped, as the old
	# needle dropped its "a", because the document has said both.
	var draft := 0
	for cls in Classes.SPEC_IDS:
		draft += Classes.draft_pool(String(cls)).size()
	var said := _in_words(draft)
	if said.begins_with("one hundred"):
		said = said.trim_prefix("one ")
	ok(master.contains(said),
		"master.html states the draft count in words (%d, \"%s\")" % [draft, said])
	# **BATCH HI — RE-POINTED, AND THE SENTENCE IT PINS MOVED WITH IT (GZ's shape).**
	# It pinned *"All twelve specs draft from at least ten"* — true of the lineage
	# SHELVES, and false of what a hero draws since GP made a class's shelves one pool.
	# A pin a stale sentence keeps green is a check that has stopped asking, and a
	# re-point that leaves the document stale is not a repair, so the sentence was
	# rewritten to the live fact and the pin follows it: the depth a hero draws from,
	# per class, rendered from the live pools the way the draft count above is — a
	# batch that moves a pool moves this sentence with it.
	var per_class: Array = []
	for pck in ["warrior", "mage", "cleric", "hunter"]:
		per_class.append(_in_words(Classes.draft_pool(pck).size()))
	var depth_line := "Every hero draws from his class's one pool: %s cards for a Warrior, %s for a Mage, %s for a Cleric and %s for a Hunter" % per_class
	ok(master.contains(depth_line),
		"master.html records the pool a hero draws — his class's one pool — at its live depth (\"%s\")" % depth_line)
	# The pool summary rows moved with the pools, or a player reads five where
	# the game offers eight.
	# RE-POINTED BY DO: the table is regenerated from the live pools and the
	# BOLD now marks DO's arrivals rather than tranche 3's, so each row is
	# pinned by a plain-text run that the emphasis cannot move.
	ok(master.contains("Funeral Pyre, Firedraw, Pyre Wake, Emberkeep"),
		"the Pyromancer pool row lists its tranche-3 three")
	ok(master.contains("Hoarfrost Armor, Deep Winter, Cold Iron, Frostbind"),
		"the Cryomancer pool row does too")
	ok(master.contains("Arcane Echo, Resonant Field, Threshold, Unmaking"),
		"and so does the Arcanist's")
	# The changelog carries this batch's entry (BX's own idiom).
	# RE-POINTED AT THE ARCHIVE BY BATCH CX. The live changelog passed CW's 400 KB
	# threshold, so CX cut it at the CN/CO boundary: Batch CB — with everything
	# from BP to CN — moved OUT OF THE REPO into `changelog-archive.html`. The old
	# `contains("Batch CB")` would have gone on PASSING against the live file,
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
	ok(not live_log.contains("<h2>2026-08-15 &mdash; Batch CB"),
		"CX moved this batch's entry OUT of the live changelog")
	ok(chlog.contains("<h2>2026-08-15 &mdash; Batch CB"),
		"...and the archive carries the Batch CB entry")
	# AND THE GLOSSARY ENTRY THE BOND MADE NECESSARY — asserted through the
	# resolver rather than by grepping the JSON, so a malformed entry trips too.
	# BATCH IR §1e — RE-KEYED `status_bound` -> `status_frostbind`: a chip finds its glossary line at
	# `"status_" + its status id` (`Glossary.status_short`), and the bond's id is `frostbind`, so the Frostbind
	# chip never surfaced this entry. Same entry, same words; only the key moved to the door that reads it.
	var bond: Dictionary = Glossary.entry("status_frostbind")
	ok(not bond.is_empty(), "the glossary has an entry for the bond")
	if bond.is_empty():
		return
	ok(String(bond.get("category", "")) == "statuses",
		"...filed under statuses")
	ok(String(bond.get("short", "")) != "" and String(bond.get("long", "")) != "",
		"...and it says something")
	# It must name the two rules a player cannot learn anywhere else.
	var long_text: String = String(bond.get("long", ""))
	ok(long_text.contains("DOES NOT MIRROR BACK"),
		"...including that the mirror does not mirror back")
	ok(long_text.contains("ONE of his hold slots")
			or long_text.contains("ONE of his hold"),
		"...and that a bound pair costs ONE hold slot rather than two")
	var ids := {}
	for e in Glossary.entries():
		ids[String(e["id"])] = true
	for link in bond.get("see_also", []):
		ok(ids.has(String(link)), "the bond entry links to a real entry (%s)" % link)


# BATCH GS — A NUMBER IN WORDS, the way master.html writes a count (e.g. "two
# hundred and six"). `_docs` renders the draft's live size through this rather
# than pinning a hand-copied phrase that the next pool move leaves stale. It
# covers 0-999; a draft past that would need the thousands added here.
func _in_words(n: int) -> String:
	const ONES := ["zero", "one", "two", "three", "four", "five", "six", "seven",
		"eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen",
		"fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
	const TENS := ["", "", "twenty", "thirty", "forty", "fifty", "sixty",
		"seventy", "eighty", "ninety"]
	var out := ""
	var rest := n
	if rest >= 100:
		out = String(ONES[rest / 100]) + " hundred"
		rest = rest % 100
		if rest == 0:
			return out
		out += " and "
	if rest < 20:
		return out + String(ONES[rest])
	return out + String(TENS[rest / 10]) \
		+ ("" if rest % 10 == 0 else "-" + String(ONES[rest % 10]))
