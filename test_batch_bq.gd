# test_batch_bq.gd — THE MAGE AND CLERIC CLASS POOLS. Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_bq.gd
#
# NO --quit-after: it kills a --script run mid-way and prints nothing (the AN
# gotcha). This suite SPAWNS LIVE BATTLES, so it parks on the first
# process_frame (autoloads are not in the tree during _initialize). It does NOT
# want --fixed-fps 12 — nothing here runs a battle to completion; every check
# drives its ability by hand.
#
# WHAT IT PROTECTS. §6 of the brief names FIVE clauses that could silently do
# nothing, plus two more it asks for by name, and every one is driven live and
# asserted against the state it is supposed to have changed:
#   · Mirror Image counting three SINGLE-TARGET attacks and not spending a
#     charge on an area attack;
#   · Mana Well doubling the figure the drip ACTUALLY uses rather than a base
#     it no longer reads;
#   · Dispel stripping beneficial effects from an enemy — and whether any
#     exist to strip;
#   · Blink reaching every cooldown INCLUDING an ability drafted this run;
#   · Undying Vigil firing on healing from ANY source and choosing a SECOND
#     ally on lower health rather than re-healing the warded one;
#   · Exhortation BANKING rather than expiring, confirmed with a slow hero who
#     acts long after any nominal window would have closed;
#   · `CLASS_POOLS` GONE from the source, asserted directly — DY §3 deleted
#     it, so the byte-freeze this line used to promise has nothing left to
#     freeze. §1's assertion is inverted in place and `CLASS_POOLS_AT_BQ`
#     below keeps the record of what it held. The control it replaces was
#     the one that mattered, because a boss offer quietly re-weighting is
#     exactly what the separate structure existed to prevent.
#
# FIVE OF THEM WOULD PASS ON BROKEN CODE IF WRITTEN THE OBVIOUS WAY, so each is
# built so a broken implementation still FAILS:
#   · "an AoE spends no image" is trivially true of charges that never move at
#     all — so the single-target SPEND is asserted in the same check, either
#     side of the area attack;
#   · "Mana Well doubles the regen" is trivially true of doubling a hardcoded
#     12 — so it is measured on a Mage carrying Evocation's +10, where the
#     right answer (44) and the stale-constant answer (24) differ;
#   · "Dispel strips beneficial effects" is trivially true of a function that
#     returns every status — so a party MARK is put on the same enemy and
#     asserted UNTOUCHED;
#   · "Blink ticks cooldowns" is trivially true of Follow-Through's old code —
#     so a DRAFTED ability's cooldown and Blink's OWN are asserted in opposite
#     directions by the same cast;
#   · "Undying Vigil forks a heal" is trivially true of an effect that heals
#     whoever is lowest — so an ally ABOVE the warded one is left standing at a
#     known health and asserted not to have been touched.
extends SceneTree

# BATCH DD — THE ONE AUTHORED BATTLE FIXTURE FOR THE SUITES. `_spawn` stood in
# 37 suites as 36 bodies and `_kill` in 14 as one; both are authored once now.
# This suite keeps its own SIGNATURE and delegates, so not one call site moved.
const Fixture = preload("res://suite_fixture.gd")


# The twelve, by pool. Held here as a literal so the live dict and this file
# have to agree — a name added to one and not the other trips.
#
# **BATCH GN MOVED FIVE OF THE TWELVE INTO THE CLASS KITS, BY RULING, AND RENAMED
# ONE.** Magic Barrier is NEXUS WARD; it and Magic Missiles open every Mage's
# kit, and Heal (Ministration until KB), Unburden and Consecration open every Cleric's. A card in
# a class kit leaves the class draw, so each of the twelve is now in its class
# pool OR its class kit, never both and never neither — which is what §1 asserts.
# The BQ changelog entry is history and names the card BQ shipped, so it is read
# through `SHIPPED_AS`.
const TRANCHE_3 := {
	"mage": ["Nexus Ward", "Mirror Image", "Magic Missiles", "Mana Well",
		"Dispel", "Blink"],
	"cleric": ["Heal", "Consecration", "Chastise", "Unburden",
		"Exhortation", "Undying Vigil"],
}

# **THE NEGATIVE CONTROL THAT MATTERED (§6), AND ITS SUBJECT IS DELETED.**
# `CLASS_POOLS` fed the CLASS-WIDE half of the zone-boss pick, and the whole
# reason `CLASS_DRAFT_POOLS` is a separate structure is that dropping twelve
# entries into that one would silently re-weight every boss offer in the game.
# The literal freeze below is what said so — asserted as a LITERAL rather than
# as a size, because a swap of two names keeps the count and changes every draw.
#
# **BATCH DY §3 DELETED `CLASS_POOLS`, SO THE FREEZE HAS NOTHING LEFT TO
# FREEZE.** The table is KEPT AS A RECORD OF WHAT IT HELD — the only place in
# the repo that still enumerates the 61 entries — and it is no longer compared
# against anything live. **THE CONTROL ITSELF IS NOT LOST**: what it protected
# was "this batch's twelve did not leak into the boss channel", and the boss
# channel is `SPEC_POOLS` alone now, which is what is asserted below.
const SHIPPED_AS := {"Nexus Ward": "Magic Barrier", "Heal": "Ministration"}

const CLASS_POOLS_AT_BQ := {
	"warrior": ["Bloodlust", "Wildstrikes", "Hack and Slash", "Blood Price",
		"Battle Shout", "Rampage", "Mocking Blow", "Crushing Blow", "War Stomp",
		"Shieldwall", "Interpose", "Hold the Line", "Overpower", "Pommel Strike",
		"Shatterpoint", "Sweeping Strikes", "Execute", "Rallying Shout"],
	"mage": ["Flamewave", "Firestorm", "Razor Ice", "Blizzard",
		"Ice Lance", "Rime", "Arcane Barrage", "Mana Shield", "Arcane Surge",
		"Reality Fracture", "Phoenix Rebirth", "Ashes of Al'ar"],
	"cleric": ["Heal", "Renewal", "Divine Shield", "Consecrated Ground",
		"Blessing of Zeal", "Sacred Resolve", "Bulwark of Fortitude", "Bewitch",
		"Dark Pact", "Mind Flay", "Mass Hysteria", "Dawnbreak", "Sanctuary",
		"Divine Wrath"],
	"hunter": ["Hunter's Instinct", "Mark of the Hunt", "Aimed Shot", "Powershot",
		"Hold Breath", "Quick Draw", "Triple Shot", "Pinning Shot", "Called Shot",
		"Tripwire", "Shrapnel Charge", "Snare Trap", "Explosive Shot",
		"Venom Coating", "Hamstring", "Deadfall", "Harvest"],
}

var checks := 0
var fails: Array = []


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


func _src(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return preload("res://battle_source.gd").get_file_as_string(path) if f != null else ""


func _run() -> void:
	await process_frame
	Profile.save_path = "user://profile_batch_bq_test.json"
	Profile.loaded = false
	Profile.data = {}

	_pools()
	_class_pools_deleted()
	_break_damage()
	_weaker_half()
	_draft_flow()
	_seam()
	await _live_barrier_and_mirror()
	await _live_mana_well_and_blink()
	await _live_dispel()
	await _live_cleric_heals()
	await _live_chastise_and_unburden()
	await _live_exhortation()
	await _live_undying_vigil()
	_docs()

	var scratch := "user://profile_batch_bq_test.json"
	if FileAccess.file_exists(scratch):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch))

	print("\n=== BATCH BQ ===")
	print("checks: %d   failures: %d" % [checks, fails.size()])
	for fl in fails:
		print("  FAIL: %s" % fl)
	quit()


# ---------- §1/§3/§4 THE TWO POOLS ----------

func _pools() -> void:
	ok(Classes.CLASS_DRAFT_POOLS.size() == 4,
		"§1: CLASS_DRAFT_POOLS still keys all four classes")
	var total := 0
	for cls in Classes.CLASS_DRAFT_POOLS:
		total += Classes.CLASS_DRAFT_POOLS[cls].size()
	# RE-POINTED IN PLACE BY BATCH BR, AND IT IS AN INVERSION: BQ shipped twelve
	# of a target twenty-four and this counted them. BR shipped the other twelve
	# — the HUNTER and WARRIOR six apiece — so the pool is FULL, and what a
	# later batch could break is no longer "did the remaining twelve arrive" but
	# "did any of the twenty-four quietly leave". BQ's own twelve are still
	# asserted by name below, so this batch's content is not measured by BR's.
	# BATCH DX §1 — A FLOOR, NOT AN EQUALITY. The draft is a collection that
	# GROWS — DO added twenty-two, DR a net +1, DS six — and each time, this
	# line had to be hand-bumped in a dozen files at once. An equality here reds
	# on the next batch that authors a card, and that failure reads exactly like
	# a regression. THE FLOOR IS THE HALF THIS SUITE OWNS: a pool quietly
	# EMPTYING still trips it. The ONE surviving equality is `test_batch_cd`'s,
	# beside `PER_SPEC_DEPTH` — the authoritative table a new card must move.
	# BATCH GN — TWENTY: five of BQ's twelve moved into the class kits, by ruling.
	ok(total >= 20,
		"§3/§4+BR: the class-wide half has FALLEN to %d, below the 20 GN left it at" % total)
	# **BATCH DY §1 — A FLOOR, NOT AN EQUALITY, AND DX'S OWN SWEEP MISSED THIS
	# SITE.** DX §1 converted thirty-five draft equalities to floors and left
	# exactly six, all in `test_batch_cd`. This was a seventh: the condition
	# reads `live`, a variable accumulated from `class_draft_pool()`, so a sweep
	# matching the accessor by name could not see it. **IT IS THE EXACT SITE THE
	# NEXT BATCH TO AUTHOR A CLASS-WIDE CARD WOULD TRIP**, and DY is that batch
	# — Mana Shield takes the Mage class pool to SEVEN. The floor is what this
	# suite owns; the authoritative per-class table is `test_batch_cd`'s.
	# A card is in the pool OR the class kit (GN): a kit card offered in a draft
	# is an offer nobody can take, and a card in neither is a card lost. **The
	# shelf's floor of three that stood beside this is FOLDED BY BATCH HD §3** —
	# below, with the two floors of six — into the class's one pool.
	for cls in TRANCHE_3:
		var live: Array = Classes.class_draft_pool(cls)
		for nm in TRANCHE_3[cls]:
			ok(live.has(nm) != Classes.class_kit_holds(cls, nm),
				"§3/§4: %s is in the %s class pool or its class kit, and in exactly one" % [nm, cls])
	# THE DEBT WAS STATED AS AN ASSERTION rather than as prose, so that it stayed
	# visible until it was paid; BATCH BR PAID IT and the check inverted into
	# *the Hunter and Warrior class-wide shelves emptied again*. **FOLDED BY
	# BATCH HD §3**, with the shelf floor of three above: a class-wide shelf is
	# where a card was authored since GP, and the question is asked of the
	# class's one pool, both halves, by the helper the twelve suites share. BQ's
	# twelve are still pinned by name above, so nothing this suite was written to
	# protect is lost.
	for fl in Fixture.class_pool_floors("test_batch_bq §0"):
		ok(bool(fl[0]), String(fl[1]))
	# EVERY ENTRY RESOLVES THROUGH THE ONE RESOLVER, which is what makes the
	# battle spawn, the hero sheet, the rune filter and the blacksmith pairing
	# all pick them up with no new plumbing.
	for cls2 in TRANCHE_3:
		for nm2 in TRANCHE_3[cls2]:
			var ab: Ability = Classes.pool_ability(nm2)
			ok(ab != null, "§1: %s resolves through Classes.pool_ability" % nm2)
			if ab == null:
				continue
			ok(ab.display_name == nm2, "§1: ...to itself (%s)" % nm2)
			ok(ab.description != "", "§1: ...carrying a description (%s)" % nm2)
			# RE-POINTED BY BATCH CN §2. This asserted that EVERY draft entry states a
			# perfect. As of CN that is false by design: 113 of the 211 abilities run no
			# skill check at all, and §3 CLEARED their `perfect_text` precisely so the
			# draft card cannot advertise a bonus nothing can fire. The durable question
			# is the BICONDITIONAL — a card states a perfect exactly when it runs a check
			# — which is strictly stronger than what was here and cannot rot as the
			# criterion catches more cards.
			ok(ab.perfect_text != "" if ab.runs_skill_check() else ab.perfect_text == "",
				"§1: ...and states a perfect exactly when it runs a check (%s)" % nm2)
	# AND EVERY SPEC OF THE CLASS CAN DRAW IT — §6's own wording: a Pyromancer,
	# a Cryomancer and an Arcanist must all be able to draw Magic Barrier.
	# **BATCH GN — THE TWO CARDS §6 NAMES ARE CLASS-KIT CARDS NOW**, so the
	# question "can every spec of the class get it" is answered by the opening
	# kit, with the lineage's engine held and with it dropped.
	for spec in ["pyromancer", "cryomancer", "arcanist"]:
		ok(Classes.class_of_spec(spec) == "mage",
			"§6: %s is a Mage, so the Mage class pool is his" % spec)
		ok(_opens_with("mage", spec, "Nexus Ward"),
			"§6: ...and %s opens holding Nexus Ward, engine or none" % spec)
	for spec2 in ["holy", "inquisitor", "occultist"]:
		ok(Classes.class_of_spec(spec2) == "cleric",
			"§6: %s is a Cleric, so the Cleric class pool is his" % spec2)
		ok(_opens_with("cleric", spec2, "Heal"),
			"§6: ...and %s opens holding Heal, engine or none" % spec2)
	# NOTHING IN THE CLASS POOL IS ALSO IN A SPEC POOL. The two sides of one
	# offer must not be able to hold the same card.
	for cls3 in Classes.CLASS_DRAFT_POOLS:
		for nm3 in Classes.CLASS_DRAFT_POOLS[cls3]:
			for spec3 in Classes.SPEC_DRAFT_POOLS:
				ok(not Classes.SPEC_DRAFT_POOLS[spec3].has(nm3),
					"§1: %s is class-wide only, never in %s's spec draft" % [nm3, spec3])
	ok(Classes.SPEC_DRAFT_POOLS.size() == 12,
		"§1: the spec draft still covers all twelve specs")
	var spec_total := 0
	for sp in Classes.SPEC_DRAFT_POOLS:
		spec_total += Classes.SPEC_DRAFT_POOLS[sp].size()
	# RE-POINTED 24 -> 33 (Batch BT). BQ pinned this to prove its own twelve
	# CLASS cards had not leaked into the SPEC pools, and that question is
	# unchanged and still answered by the loop above; the total is the second
	# half of it, so it moves when the spec pools legitimately grow. BT added
	# nine Mage SPEC cards and no class card at all — `CLASS_DRAFT_POOLS` is
	# asserted at 24 two lines up, which is the half that must NOT move.
	# RE-POINTED AGAIN BY BATCH BV on the same argument, and AGAIN BY BATCH BW,
	# which closes it: BW added nine WARRIOR spec cards and no class card, so the
	# spec side is 60 (twelve specs at five apiece, tranche 2 complete) and the
	# class side is still 24 — which is the half that must NOT move.
	# RE-POINTED BY BATCH CB: tranche 3's first third landed, so the spec side
	# is 60 plus the Mage nine. The question — is the count what the batches
	# claim they shipped — is unchanged; a pool quietly EMPTYING still trips,
	# which is what pinning a count is for.
	# The CLASS side staying at 24 is the half that must NOT move, and it is
	# asserted separately above — CB adds no class card.
	ok(spec_total >= 125,
		"§1: the spec half has FALLEN to %d, below the 125 that shipped"
			% spec_total)


func _class_pools_deleted() -> void:
	# §6's NAMED NEGATIVE CONTROL, RE-POINTED AT THE LIVE BOSS CHANNEL (DY §3).
	# `CLASS_POOLS` is deleted, so "byte-untouched" is replaced by "gone", read
	# off the source; `CLASS_POOLS_AT_BQ` above is kept as the record of what it
	# held and is compared against nothing.
	ok(not _src("res://scripts/classes.gd").contains("const CLASS_POOLS"),
		"§1+DY: CLASS_POOLS is DELETED — the class-wide BOSS pool is gone, not zeroed")
	ok(CLASS_POOLS_AT_BQ.size() == 4,
		"§1: ...and this suite still records all four of its classes")
	# And the twelve are NOT in the boss channel — the tidy-looking edit a later
	# batch would make is exactly the one this asserts against. That channel is
	# `SPEC_POOLS` alone now.
	for cls2 in TRANCHE_3:
		for nm in TRANCHE_3[cls2]:
			for spec in Classes.SPEC_POOLS:
				ok(not Classes.SPEC_POOLS[spec].has(nm),
					"§1: %s did NOT leak into the boss pool SPEC_POOLS[%s]" % [nm, spec])


# ---------- §2 BREAK DAMAGE, ASSIGNED RATHER THAN OMITTED ----------

func _break_damage() -> void:
	# TWO of the twelve are attacks. The other ten never strike, and Break from
	# an ability that never strikes is Break from nowhere.
	var want := {
		"Chastise": 20,          # the one figure the brief names
		"Magic Missiles": 5,     # PER BOLT (KA) — 15 across three, 24 on a perfect
		"Nexus Ward": 0, "Mirror Image": 0, "Mana Well": 0, "Dispel": 0,
		"Blink": 0, "Heal": 0, "Consecration": 0, "Unburden": 0,
		"Exhortation": 0, "Undying Vigil": 0,
	}
	for nm in want:
		var ab: Ability = Classes.pool_ability(nm)
		ok(ab != null and ab.pressure == int(want[nm]),
			"§2: %s carries %d Break damage" % [nm, int(want[nm])])
	# THE SIBLING COMPARISON THE ASSIGNMENT WAS MADE AGAINST, pinned so a later
	# reprice has to come and say so: Magic Missiles' 5 a bolt (KA) sits under
	# Razor Ice's 10 and above Arcane Barrage's 3 while throwing half as many.
	var razor: Ability = Classes.pool_ability("Razor Ice")
	var barrage: Ability = Classes.pool_ability("Arcane Barrage")
	var missiles: Ability = Classes.pool_ability("Magic Missiles")
	ok(razor != null and missiles != null and missiles.pressure < razor.pressure,
		"§2: Magic Missiles' per-bolt Break is BELOW Razor Ice's")
	ok(barrage != null and missiles != null and missiles.multi_hits < barrage.random_hits,
		"§2: ...and it throws fewer bolts than Arcane Barrage")


# ---------- §2 THE "WEAKER" HALF — RETIRED AT HD §1, KEPT AND SAID TO BE KEPT ----------
#
# **THE RULE THIS SECTION RE-VERIFIED IS RETIRED, BY THE DESIGNER'S RULING (HD §1).**
# Class-wide cards were written WEAKER than spec work because they were a fallback —
# the card a hero drew while his engine was not online — and a fallback at equal
# power is a safe default everyone takes. GP merged the pools and there is no
# fallback: a class-wide card is an ordinary card of its class's one pool. **So the
# section is RETIRED, NOT REPAIRED, on the Melted Armor contract**: every comparison
# it made is still computed and PRINTED below as the record of what the rule held
# them to (`_retired`), none of them is asserted, and what IS asserted is the
# ruling that retired it, where the rule lives — `CLAUDE.md` records the rule
# struck and says why. The cards are still authored weaker; the rebalance GP
# recorded as owed stays owed, and is the designer's.
#
# What is NOT the retired rule stays asserted: Mirror Image and Nexus Ward are not
# a strict upgrade of each other (§3's rule, one pool), and Smite is the Cleric's
# free core attack.
const WEAKER_RETIRED := "RETIRED at HD §1 — the class-wide 'weaker' rule; printed as the record, not asserted"


func _retired(held: bool, what: String) -> void:
	print("  [retired] %s — %s (%s)" % [what, "held" if held else "NO LONGER HOLDS",
		WEAKER_RETIRED])


func _weaker_half() -> void:
	# THE RULING, ASSERTED WHERE THE RULE LIVES — the struck rule is kept in
	# `CLAUDE.md` and said to be retired, and the live form of it is gone.
	var claude := _src("res://CLAUDE.md")
	ok(claude.contains("~~WEAKER THAN SPEC ABILITIES AND UNCONDITIONAL~~ — RETIRED AT HD §1"),
		"§2: CLAUDE.md does not record the class-wide 'weaker' rule as retired (HD §1)")
	ok(not claude.contains("**WEAKER THAN SPEC ABILITIES AND UNCONDITIONAL**"),
		"§2: CLAUDE.md still states the class-wide 'weaker' rule as a live rule")
	# THE KIT HEAL AGAINST HOLY'S. Greater Heal (Holy's Heal until KB) is 40% of the CLERIC's maximum; the kit's Heal
	# (Ministration until KB) read 35% of the TARGET's at KA and reads 20% of the CLERIC's since KB (the designer's), so
	# on any one Cleric it is the smaller of the two whatever the ally.
	var holy_max := int(Classes.SPEC_INFO["holy"].get("max_hp", 150))
	var heal_on_holy := int(round(holy_max * 0.40))
	var kit_heal_on_holy := int(round(holy_max * 0.20))
	_retired(kit_heal_on_holy < heal_on_holy,
		"§2: the kit's Heal from a Holy Cleric (%d) is LESS than her Greater Heal (%d)" % [
			kit_heal_on_holy, heal_on_holy])
	_retired(int(round(kit_heal_on_holy * 1.25)) < int(round(heal_on_holy * 1.25)),
		"§2: ...and still less at five Mercy, because one term scales both")
	# MAGIC MISSILES AGAINST THE MAGE FILLERS IT SITS BESIDE.
	var missiles: Ability = Classes.pool_ability("Magic Missiles")
	var razor: Ability = Classes.pool_ability("Razor Ice")
	var barrage: Ability = Classes.pool_ability("Arcane Barrage")
	_retired(missiles.damage * missiles.multi_hits < razor.damage * razor.multi_hits,
		"§2: Magic Missiles' total (%d%%) is under Razor Ice's (%d%%)" % [
			missiles.damage * missiles.multi_hits, razor.damage * razor.multi_hits])
	_retired(missiles.damage * missiles.multi_hits < barrage.damage * barrage.random_hits,
		"§2: ...and under Arcane Barrage's (%d%%)" % [
			barrage.damage * barrage.random_hits])
	# NEXUS WARD (MAGIC BARRIER UNTIL GN) AGAINST DIVINE SHIELD, the game's other
	# absorb. (Its first comparison was two literals, 0.20 against 0.30, and could
	# never have failed; it is printed with the rest — since KA two literals still, Nexus Ward's
	# 0.25 against Divine Shield's base 0.35.)
	var barrier: Ability = Classes.pool_ability("Nexus Ward")
	var shield: Ability = Classes.pool_ability("Divine Shield")
	_retired(0.25 < 0.35, "§2: Nexus Ward's 25% of maximum is under Divine Shield's 35%")
	_retired(barrier.cost > shield.cost and barrier.cooldown > shield.cooldown,
		"§2: ...for more Mana and a longer cooldown")
	# MIRROR IMAGE AND NEXUS WARD ARE NOT A STRICT UPGRADE OF EACH OTHER,
	# which was §3's rule applied inside one pool — and since GN one is the kit
	# card every Mage holds and the other a draft card he may add beside it, so
	# the rule matters more, not less. The structural proof is that
	# each answers something the other cannot: the images are spent only by
	# SINGLE-TARGET attacks, and the barrier eats a share of everything.
	# **NOT RETIRED**: this is §3's rule, not the "weaker" half.
	var battle_src := _src("res://scripts/battle.gd")
	ok(battle_src.contains("and (_mirror_dodge(attacker, target) \\"),
		"§3: Mirror Image is spent inside the single-target branch, so an AoE never touches it")
	# THE ONE CARD THAT FAILED §2 IN THE OTHER DIRECTION, PINNED AS A FINDING WHILE
	# THE RULE STOOD: Chastise is DOMINATED by the free core attack on damage for
	# all three Cleric specs. The floor it fell through was the retired rule's own
	# ("check it against the free core attack too"), so it is printed with the
	# rest; whether Chastise is repriced is the owed rebalance, the designer's.
	var chastise: Ability = Classes.pool_ability("Chastise")
	var smite: Ability = null
	for ab in Classes.cleric_kit():
		if ab.display_name == "Smite":
			smite = ab
	ok(smite != null, "§2: the Cleric's free core attack is Smite")
	if smite != null:
		_retired(chastise.damage < smite.damage,
			"§2 FINDING: Chastise's %d%% is UNDER the free Smite's %d%%" % [
				chastise.damage, smite.damage])
		_retired(chastise.cost > 0 and chastise.cooldown > 0 and smite.cost == 0,
			"§2 FINDING: ...while costing Mana and a cooldown Smite does not")
		_retired(chastise.pressure > smite.pressure,
			"§2 FINDING: ...and the ONLY thing it wins on is Break (%d vs %d)" % [
				chastise.pressure, smite.pressure])
	# Shadowrend was the other comparison and it read the same way. (BATCH GS —
	# every Cleric opens on Smite now and Shadowrend is a free DRAFT card on the
	# Occultist's shelf, defined once by `basic_override_ability`.)
	var shadowrend: Ability = Classes.basic_override_ability("Shadowrend")
	_retired(shadowrend.display_name == "Shadowrend" and chastise.damage <= shadowrend.damage,
		"§2 FINDING: ...and level with Shadowrend's %d%%, which is free and Cripples" % \
			shadowrend.damage)


# ---------- §1 THE DRAFT READS THE NEW POOL ----------

func _draft_flow() -> void:
	var run := root.get_node("/root/Run")
	run.sim_run = false
	run.new_run(["warrior", "mage", "cleric", "hunter"], [], "wanderer")
	var mage: Dictionary = run.party[1]
	mage["spec"] = "cryomancer"
	var cleric: Dictionary = run.party[2]
	cleric["spec"] = "occultist"
	var hunter: Dictionary = run.party[3]
	hunter["spec"] = "sharpshooter"
	# **BATCH GP — THERE IS NO "CLASS SIDE" ANY MORE.** `draft_pool_left` returned
	# two sides until the pool merge and returns one list now; the question these
	# three asked — is the class-wide half really reachable — is asked of the one
	# pool, by counting how many of a hero's class-wide shelf are still in it.
	for pair in [[mage, "mage", 3], [cleric, "cleric", 3], [hunter, "hunter", 6]]:
		var mem: Dictionary = pair[0]
		var ck := String(pair[1])
		mem["awakened"] = true
		var left: Array = run.draft_pool_left(mem)
		var wide := 0
		for n in Classes.class_draft_pool(ck):
			if left.has(String(n)):
				wide += 1
		ok(wide >= int(pair[2]),
			"§1: a %s can reach %d of his class-wide cards, below the %d expected" % [
				ck, wide, int(pair[2])])
	# The no-return ledger covers a class card exactly as it covers a spec one.
	# BATCH GN — THE CARD IS ONE STILL IN THE POOL. Magic Barrier left it for the
	# class kit, and a refusal of a card the pool no longer holds passes without
	# asking anything, so the check stands on Mirror Image, and asserts first that
	# the pool holds it.
	mage["draft_refused"] = ["Mirror Image"]
	var refused_left: Array = run.draft_pool_left(mage)
	ok(Classes.class_draft_pool("mage").has("Mirror Image")
			and not refused_left.has("Mirror Image"),
		"§1: a refused class card does not come back this run")
	mage["draft_refused"] = []
	# AND A REAL OFFER NOW HOLDS THEM. Rolled many times because the seam is a
	# per-card roll: one offer proves nothing about which side it drew from.
	var saw_class := false
	var saw_spec := false
	for _i in 200:
		var offer: Array = run.roll_draft_offer(mage)
		ok(offer.size() == 3, "§1: a Mage's offer fills THREE now")
		for nm in offer:
			if Classes.class_draft_pool("mage").has(nm):
				saw_class = true
			if Classes.spec_draft_pool("cryomancer").has(nm):
				saw_spec = true
	ok(saw_class, "§1: ...and real class cards appear in it")
	ok(saw_spec, "§1: ...beside real spec cards")
	# A HUNTER FILLED SHORT AT BQ, and that was the shape of the remaining debt.
	# INVERTED BY BATCH BR — his offer fills three now, from both sides — and
	# the FILL-SHORT rule itself is kept by wearing his pool down with the
	# no-return ledger instead, because that rule was never about which pool is
	# thin: it is about an offer never padding with repeats.
	var hunter_offer: Array = run.roll_draft_offer(hunter)
	ok(hunter_offer.size() == 3,
		"§0+BR: a Sharpshooter's offer fills THREE now (%d)" % hunter_offer.size())
	# BATCH GP — ONE POOL, his class's.
	for nm2 in hunter_offer:
		ok(Classes.draft_pool("hunter").has(nm2),
			"§0+BR: ...from the HUNTER pool (%s)" % nm2)
	# RE-POINTED BY BATCH BV: this refused the Hunter CLASS pool to leave a
	# Sharpshooter on his two spec cards, and BV took the three Hunter pools to
	# FIVE — so refusing the class pool now leaves five and the check stopped
	# biting. The refusal has to reach the spec pool too, which is the honest
	# version of the same construction: an offer never pads with repeats,
	# whatever wore the pool down.
	#
	# RE-POINTED AGAIN BY BATCH CH, AND THE HERO MOVED RATHER THAN THE
	# ARITHMETIC. CH took the three HUNTER pools 5 -> 8, so refusing three of a
	# Sharpshooter's own cards leaves FIVE standing and the offer comes up full —
	# the check would have gone on measuring something, and it would no longer
	# have been the fill-short rule. **THE WARRIOR IS THE ONLY CLASS STILL AT
	# FIVE**, so the construction stands on a BERSERKER now, which is exactly the
	# forced move test_batch_bo made at BW for the same reason and the honest
	# signal that the Hunter's third of tranche 3 is paid. WHEN THE WARRIOR THIRD
	# LANDS THERE WILL BE NO FIVE-DEEP POOL LEFT IN THE GAME and this has to move
	# a third time — onto a hero worn down by `draft_refused` alone, which is the
	# shape bo, br and bx already carry.
	var worn_hero := {"key": "warrior", "spec": "berserker", "bm_abilities": [],
		"draft_refused": []}
	#
	# REBUILT BY BATCH CI, AND THE ARITHMETIC MOVED WHERE THE HERO USED TO. CI
	# took the three WARRIOR pools 5 -> 8, so refusing three of a Berserker's own
	# cards leaves FIVE and the offer fills full. **THERE IS NOWHERE LEFT TO MOVE
	# IT TO** — every spec drafts eight and every class six, and the draft is 120
	# of 120 — so the construction is written RELATIVE TO THE LIVE POOL SIZE
	# instead: refuse the whole class pool and everything but two of his own.
	# That is test_batch_bx's shape, it is the only one that cannot go stale
	# again, and it states the rule as it actually is — an offer never pads with
	# repeats, whatever wore the pool down.
	# **BATCH GP — WORN RELATIVE TO THE ONE POOL.** The merge made a Berserker's
	# draw the whole WARRIOR pool, so refusing the class shelf and a lineage
	# shelf leaves two shelves standing and the offer fills full — the same
	# staleness CI's comment above rebuilt against, arriving through the merge.
	# Written against `Classes.draft_pool` it cannot go stale a third time.
	var wq_pool: Array = Classes.draft_pool("warrior")
	worn_hero["draft_refused"] = wq_pool.slice(0, wq_pool.size() - 2)
	var worn: Array = run.roll_draft_offer(worn_hero)
	ok(worn.size() == 2,
		"§1: a pool worn down to two still fills SHORT rather than padding (%d)" % worn.size())
	hunter["draft_refused"] = []


func _seam() -> void:
	# **§6 — THE SEAM IS GONE (BATCH GP), AND THIS SECTION ASKS WHAT REPLACED
	# IT.** BQ drove `Run.draft_card_is_class` four thousand times because a
	# shallow class shelf beside a deeper spec one needed a ratio to stay
	# reachable. The pool merge dissolved the shelves into one pool and the
	# class-wide cards became ordinary cards in it, so there is no ratio and no
	# function: what has to stay true is that a class-wide card still REACHES a
	# hero, and the only thing that could now hide one is the shuffle. So the
	# volume stays and the door moves — it is driven through `roll_draft_offer`,
	# which is what the game asks.
	var run := root.get_node("/root/Run")
	var m := {"key": "mage", "spec": "cryomancer", "bm_abilities": [],
		"bm_equipped": [], "draft_refused": [], "talents": {}, "tree": [],
		"awakened": true}
	var wide: Array = Classes.class_draft_pool("mage")
	var sib: Array = Classes.spec_draft_pool("pyromancer")
	var seen_wide := 0
	var seen_sib := 0
	var cards := 0
	var trials := 1000
	for _i in trials:
		var offer: Array = run.roll_draft_offer(m)
		for c in offer:
			cards += 1
			if wide.has(String(c)):
				seen_wide += 1
			if sib.has(String(c)):
				seen_sib += 1
	ok(cards >= trials * 2,
		"§6: %d offers showed only %d cards — the pool is not filling three" % [trials, cards])
	ok(seen_wide > 0,
		"§6: %d offers to a Cryomancer showed him NO class-wide Mage card" % trials)
	ok(seen_sib > 0,
		"§6: %d offers to a Cryomancer showed him NO Pyromancer card — the pools did not merge" % trials)
	# **THE SHARE IS NOW WHAT THE POOL'S SHAPE MAKES IT, AND IT IS PRINTED
	# RATHER THAN PINNED.** A number that falls out of the pool's proportions
	# moves every time a card is authored; pinning it would make ordinary
	# authoring red. The pool's own proportion is the prediction.
	var pool: Array = Classes.draft_pool("mage")
	print("    class-wide cards: %d of %d in the pool (%.3f), %d of %d offered (%.3f)" % [
		wide.size(), pool.size(), wide.size() / float(pool.size()),
		seen_wide, cards, seen_wide / float(cards)])


# ---------- LIVE: THE MAGE SIX ----------

func _live_barrier_and_mirror() -> void:
	# BATCH GN — NEXUS WARD IS NOT GRANTED: it is the Mage class kit's, so the
	# Pyromancer opens holding it, and only Mirror Image is earned.
	var scene := await _spawn(["berserker", "pyromancer", "holy", "beastmaster"],
		{"pyromancer": ["Mirror Image"]},
		["raider", "raider", "archer"])
	var mage := _hero(scene, "overburn")
	ok(mage != null, "the Pyromancer spawned")
	if mage == null:
		await _drop(scene)
		return
	var barrier: Ability = scene.call("_find_ability", mage, "Nexus Ward")
	var mirror: Ability = scene.call("_find_ability", mage, "Mirror Image")
	ok(barrier != null, "§3: Nexus Ward is on the unit, out of the Mage class kit")
	ok(mirror != null, "§3: ...and Mirror Image")
	if barrier == null or mirror == null:
		await _drop(scene)
		return
	var foes: Array = scene.get("enemies")
	var foe: BattleUnit = foes[0]
	mage.resource = mage.max_resource
	mage.hp = mage.max_hp
	# ---- NEXUS WARD ABSORBS 25% OF **MAXIMUM** HEALTH ----
	# BATCH CQ §3 — TWENTY SINCE CN §3'S FOLD (the perfect's 20% became the base);
	# TWENTY-FIVE SINCE KA (JZ's ruling 1, the designer's).
	await scene.call("_resolve", mage, barrier, mage, "good")
	var want_absorb := int(round(mage.max_hp * 0.25))
	ok(mage.has_status("barrier"), "§3: Nexus Ward lands a barrier")
	ok(mage.status_power("barrier") == want_absorb,
		"§3: ...worth 25%% of his MAXIMUM health (%d, wanted %d)" % [
			mage.status_power("barrier"), want_absorb])
	# It is NOT a Divine Shield: Faith is the Devout's engine and a Mage ward
	# feeding Conviction would be a spec mechanic leaking through a class card.
	ok(not bool(mage.get_status("barrier").get("divine", false)),
		"§3: ...and it is NOT divine, so it builds nobody's Faith")
	var hp_before := mage.hp
	mage.take_hit(want_absorb - 1, 0)
	ok(mage.hp == hp_before,
		"§3: ...and it really eats the damage (%d -> %d)" % [hp_before, mage.hp])
	mage.remove_status("barrier")
	# ---- MIRROR IMAGE: THREE SINGLE-TARGET ATTACKS, AND AN AoE SPENDS NONE ----
	# The enemies must be able to miss for the branch to be reachable at all,
	# so `no_cover` is left OFF on their side — see `_mirror_dodge`.
	mage.hp = mage.max_hp
	mage.armor = 0.0
	mage.resource = mage.max_resource
	await scene.call("_resolve", mage, mirror, mage, "good")
	# BATCH CQ §3 — FOUR IMAGES SINCE CN §3'S FOLD.
	ok(mage.status_power("mirror") == 4,
		"§3: Mirror Image stands up four images (%d)" % mage.status_power("mirror"))
	var strike: Ability = foe.abilities[0]
	var aoe: Ability = Ability.make({"display_name": "Test Sweep", "cost": 0,
		"damage": 20, "pressure": 0, "delay": 2.0, "aoe": true})
	# THE DISCRIMINATOR: an area attack in the MIDDLE of the count. If charges
	# never move, the single-target spends below fail; if the AoE spends one,
	# this does.
	await scene.call("_resolve", foe, strike, mage, "good")
	ok(mage.status_power("mirror") == 3,
		"§6: a single-target attack spends ONE image (%d left)" % \
			mage.status_power("mirror"))
	var hp_mid := mage.hp
	await scene.call("_resolve", foe, aoe, mage, "good")
	ok(mage.status_power("mirror") == 3,
		"§6: an AREA attack spends NONE (%d left)" % mage.status_power("mirror"))
	ok(mage.hp < hp_mid, "§6: ...because it landed instead — the images cannot see it")
	mage.hp = mage.max_hp
	# BATCH CQ §3 — ONE MORE STRIKE THAN BEFORE, because the fold banked a
	# fourth image. Three single-target blows are spent below to empty it.
	await scene.call("_resolve", foe, strike, mage, "good")
	await scene.call("_resolve", foe, strike, mage, "good")
	await scene.call("_resolve", foe, strike, mage, "good")
	# NOTE: `status_power` returns -1 for a status that is not there, not 0 —
	# so absence is asserted with `has_status`. Product code is written around
	# it (every read guards on `< 1` or `> 0`), but a check written the obvious
	# way reads -1 and fails against working code.
	ok(not mage.has_status("mirror"),
		"§6: the last single-target attack spends the last image and clears the chip")
	ok(mage.hp == mage.max_hp,
		"§6: ...and not one of those blows landed a point of damage")
	# WITH THE IMAGES GONE THE BLOW LANDS. Forced past the 5% miss so the
	# assertion is deterministic rather than usually true.
	foe.no_cover = 1
	await scene.call("_resolve", foe, strike, mage, "good")
	ok(mage.hp < mage.max_hp, "§6: ...and the fourth attack lands on him")
	await _drop(scene)


func _live_mana_well_and_blink() -> void:
	# BATCH GN — THE DRAFTED CARD BLINK IS MEASURED AGAINST IS MIRROR IMAGE:
	# Magic Missiles is the Mage class kit's now, so it is no longer drafted.
	var scene := await _spawn(["berserker", "arcanist", "holy", "beastmaster"],
		{"arcanist": ["Mana Well", "Blink", "Mirror Image"]},
		["raider", "raider", "archer"])
	var mage := _hero(scene, "resonance")
	if mage == null:
		# The Arcanist's passive id is authored in SPEC_INFO; find him by kit.
		for h in scene.get("heroes"):
			if not h.is_companion and scene.call("_find_ability", h, "Mana Well") != null:
				mage = h
	ok(mage != null, "the Arcanist spawned")
	if mage == null:
		await _drop(scene)
		return
	var well: Ability = scene.call("_find_ability", mage, "Mana Well")
	var blink: Ability = scene.call("_find_ability", mage, "Blink")
	var drafted: Ability = scene.call("_find_ability", mage, "Mirror Image")
	ok(well != null and blink != null and drafted != null,
		"§3: Mana Well, Blink and Mirror Image are all assembled onto the unit")
	if well == null or blink == null or drafted == null:
		await _drop(scene)
		return
	# ---- MANA WELL DOUBLES THE **LIVE** FIGURE, NOT A STALE CONSTANT ----
	# THE DISCRIMINATOR: a Mage carries Evocation's +10, so the honest answer
	# (44) and the doubling-a-hardcoded-12 answer (24) are different numbers.
	ok(mage.mana_regen_bonus > 0,
		"§6: the Mage carries Evocation's regen bonus (+%d) — the discriminator" % \
			mage.mana_regen_bonus)
	var base_regen: int = scene.call("_mana_regen", mage)
	ok(base_regen == 12 + mage.mana_regen_bonus,
		"§6: his ordinary drip is 12 + Evocation (%d)" % base_regen)
	mage.resource = mage.max_resource
	await scene.call("_resolve", mage, well, mage, "good")
	ok(mage.has_status("mana_well"), "§3: Mana Well lands")
	var doubled: int = scene.call("_mana_regen", mage)
	ok(doubled == base_regen * 2,
		"§6: ...and the drip DOUBLES to %d, not to a doubled 12 (%d)" % [
			doubled, 24])
	mage.remove_status("mana_well")
	ok(int(scene.call("_mana_regen", mage)) == base_regen,
		"§6: ...and falls back when it lapses")
	# ---- BLINK REACHES EVERY COOLDOWN, INCLUDING ONE DRAFTED THIS RUN ----
	mage.resource = mage.max_resource
	mage.cooldowns.clear()
	var foes: Array = scene.get("enemies")
	# A DRAFTED ability's cooldown (Mirror Image, earned this run) and a KIT
	# ability's, put there by real casts rather than written in by hand.
	# BATCH GS — THE KIT ABILITY WAS ARCANE CANNON, AND GS PUT IT ON THE ARCANIST'S
	# SHELF: a lineage opens with its enablers alone (the Arcanist's are none), so
	# his kit is Magic Bolt and the Mage class kit. The kit arm casts the first
	# class-kit card on his bar that strikes and cools, found off the kit, so the
	# two cooldowns Blink must reach still come from the two different sources.
	await scene.call("_resolve", mage, drafted, mage, "good")
	var kit_ab: Ability = null
	for kit_name in Classes.class_kit_names("mage"):
		var cand: Ability = scene.call("_find_ability", mage, String(kit_name))
		if kit_ab == null and cand != null and cand.cooldown > 0 and cand.damage > 0:
			kit_ab = cand
	var kit_ab_name := kit_ab.display_name if kit_ab != null else ""
	if kit_ab != null:
		mage.resource = mage.max_resource
		await scene.call("_resolve", mage, kit_ab, foes[0], "good")
	var missiles_cd := int(mage.cooldowns.get("Mirror Image", 0))
	var kit_cd := int(mage.cooldowns.get(kit_ab_name, 0))
	ok(missiles_cd > 0, "§6: the DRAFTED ability is on cooldown (%d)" % missiles_cd)
	ok(kit_cd > 0, "§6: ...and so is a kit ability (%s, %d)" % [kit_ab_name, kit_cd])
	mage.resource = mage.max_resource
	await scene.call("_resolve", mage, blink, mage, "good")
	# BATCH CQ §3 — TWO TURNS SINCE CN §3'S FOLD, not one.
	ok(int(mage.cooldowns.get("Mirror Image", 0)) == missiles_cd - 2,
		"§6: Blink takes TWO turns off the DRAFTED ability's cooldown")
	ok(int(mage.cooldowns.get(kit_ab_name, 0)) == kit_cd - 2,
		"§6: ...and off the kit ability's")
	# AND NOT OFF ITS OWN — the other half of the same cast, so a helper that
	# simply walked everything trips here.
	ok(int(mage.cooldowns.get("Blink", 0)) == blink.cooldown + 1,
		"§6: ...and NOT off its own (%d, the full %d)" % [
			int(mage.cooldowns.get("Blink", 0)), blink.cooldown + 1])
	# ONE IMPLEMENTATION, FOUR OLD CALLERS RE-POINTED AT IT.
	var battle_src := _src("res://scripts/battle.gd")
	ok(battle_src.contains("func _tick_cooldowns(u: BattleUnit, turns: int, skip := \"\") -> int:"),
		"§3: the cooldown hook is ONE function")
	ok(battle_src.count("_tick_cooldowns(") >= 6,
		"§3: ...with Blink and the four talents that predate it all calling it (%d sites)" % \
			battle_src.count("_tick_cooldowns("))
	await _drop(scene)


func _live_dispel() -> void:
	var scene := await _spawn(["berserker", "cryomancer", "holy", "beastmaster"],
		{"cryomancer": ["Dispel"]}, ["shieldmaster", "raider", "archer"])
	var mage := _hero(scene, "permafrost")
	ok(mage != null, "the Cryomancer spawned")
	if mage == null:
		await _drop(scene)
		return
	var dispel: Ability = scene.call("_find_ability", mage, "Dispel")
	ok(dispel != null, "§3: Dispel is assembled onto the unit")
	if dispel == null:
		await _drop(scene)
		return
	var foes: Array = scene.get("enemies")
	var foe: BattleUnit = foes[0]
	var ally: BattleUnit = null
	for h in scene.get("heroes"):
		if h != mage and not h.is_companion:
			ally = h
			break
	ok(ally != null, "§3: there is an ally to unpick")
	if ally == null:
		await _drop(scene)
		return
	# ---- THE ALLY HALF: TWO HARMFUL EFFECTS ----
	scene.call("_apply_status", ally, "exposed", 3)
	scene.call("_apply_status", ally, "cripple", 3)
	scene.call("_apply_status", ally, "sunder", 3)
	mage.resource = mage.max_resource
	await scene.call("_resolve", mage, dispel, ally, "good")
	var left := 0
	for id in ["exposed", "cripple", "sunder"]:
		if ally.has_status(id):
			left += 1
	# BATCH CQ §3 — THREE SINCE CN §3'S FOLD, so the ally is left clean and
	# the setup above (three afflictions) is exactly emptied.
	ok(left == 0, "§3: Dispel strips exactly THREE harmful effects from an ally (%d left)" % left)
	# ---- THE ENEMY HALF: DOES ANYTHING EXIST TO REMOVE? §3 ASKED, SO IT IS
	# MEASURED. `shielded` is the only beneficial status an enemy can carry.
	scene.call("_apply_status", foe, "shielded", 3)
	ok(foe.has_status("shielded"), "§3: an enemy really can carry a beneficial effect")
	# THE DISCRIMINATOR: a party MARK on the same body. A `_dispellable_buffs`
	# that returned everything-not-a-debuff would strip the party's own work,
	# which is the exact opposite of the ability.
	scene.call("_apply_status", foe, "quarry", -1, 0, 0, mage)
	scene.call("_apply_status", foe, "hunt_mark", -1, 0, 0, mage)
	var buffs: Array = scene.call("_dispellable_buffs", foe)
	ok(buffs.size() == 1,
		"§6: exactly ONE dispellable buff stands on that enemy (%d)" % buffs.size())
	ok(buffs.size() == 1 and String(buffs[0].id) == "shielded",
		"§6: ...and it is the ward, not the party's marks")
	mage.resource = mage.max_resource
	mage.cooldowns.clear()
	await scene.call("_resolve", mage, dispel, foe, "good")
	ok(not foe.has_status("shielded"), "§6: Dispel strips the enemy's ward")
	ok(foe.has_status("quarry") and foe.has_status("hunt_mark"),
		"§6: ...and leaves the party's own marks exactly where they were")
	# THE FINDING, PINNED: the enemy half reaches ONE status in the whole game.
	ok(BattleUnit.DEBUFF_IDS.has("ruin") and not BattleUnit.DEBUFF_IDS.has("ruin_primed"),
		"§3: `ruin_primed` is not a debuff, which is why it is named in DISPEL_NEVER")
	var battle_src := _src("res://scripts/battle.gd")
	ok(battle_src.contains("const DISPEL_NEVER := [\"covenant\", \"quarry\", \"snare_line\","),
		"§3: ...and the exclusion list names every mark that would otherwise read as a buff")
	# BATCH BW RE-POINTED THIS IN PLACE, and the re-point made it BETTER rather
	# than merely live again. It asserted the list's LAST FOUR ENTRIES, i.e. it
	# required `spec_passive` to be the final element — an accident of authoring
	# order rather than the question. BW appended `blood_debt` and `vendetta`
	# (the Warden's and the Berserker's marks, which sit on an ENEMY and would
	# otherwise read as that enemy's buffs), so the tail moved. The question is
	# unchanged: is `charging` still named, and is the list still the place the
	# party's marks are protected?
	ok(battle_src.contains("\"hunt_mark\", \"ruin_primed\", \"charging\", \"spec_passive\""),
		"§3: ...including `charging`, because cancelling a wind-up is what a BREAK is for")
	await _drop(scene)


# ---------- LIVE: THE CLERIC SIX ----------

func _live_cleric_heals() -> void:
	# BATCH GN — NOTHING IS GRANTED: Heal (Ministration until KB) and Consecration are the Cleric
	# class kit's, so the Occultist opens holding both.
	var scene := await _spawn(["berserker", "cryomancer", "occultist", "beastmaster"],
		{"occultist": []},
		["raider", "raider", "archer"])
	var cleric := _hero(scene, "old_gods")
	ok(cleric != null, "the Occultist spawned")
	if cleric == null:
		await _drop(scene)
		return
	var minist: Ability = scene.call("_find_ability", cleric, "Heal")
	var consec: Ability = scene.call("_find_ability", cleric, "Consecration")
	ok(minist != null and consec != null,
		"§4: Heal and Consecration are on the unit, out of the Cleric class kit")
	if minist == null or consec == null:
		await _drop(scene)
		return
	var ally: BattleUnit = null
	for h in scene.get("heroes"):
		if h != cleric and not h.is_companion:
			ally = h
			break
	if ally == null:
		await _drop(scene)
		return
	# ---- HEAL READS THE CASTER's MAXIMUM, NOT THE TARGET's (KB, the designer's; Ministration read the target's) ----
	# The two Clerics have very different maximums from the Berserker, so a
	# target-side reading would give a different number and this check knows it.
	ally.hp = 1
	cleric.resource = cleric.max_resource
	await scene.call("_resolve", cleric, minist, ally, "good")
	var want := int(round(cleric.max_hp * 0.20))
	ok(ally.hp == 1 + want,
		"§4: Heal heals 20%% of the CLERIC's maximum (%d, wanted %d)" % [
			ally.hp - 1, want])
	ok(want != int(round(ally.max_hp * 0.20)) or ally.max_hp == cleric.max_hp,
		"§4: ...which is a different number from 20%% of the ally's")
	# ---- CONSECRATION: THE WHOLE PARTY, AND ITS TICK IS ITS OWN FUNCTION ----
	cleric.resource = cleric.max_resource
	cleric.cooldowns.clear()
	await scene.call("_resolve", cleric, consec, cleric, "good")
	var blessed := 0
	for h2 in scene.get("heroes"):
		if h2.is_companion:
			continue
		if h2.has_status("consecration"):
			blessed += 1
	ok(blessed == 4, "§4: Consecration blesses the whole party (%d)" % blessed)
	ok(String(ally.get_status("consecration").get("src_name", "")) == cleric.unit_name,
		"§4: ...stamped with the Cleric who paid for it, so the drip books to him")
	ally.hp = 1
	scene.call("_consecration_tick", ally)
	var want_tick := maxi(int(round(ally.max_hp * 0.05)), 1)
	ok(ally.hp == 1 + want_tick,
		"§4: ...and the drip mends 5%% of his OWN maximum a turn (%d, wanted %d)" % [
			ally.hp - 1, want_tick])
	# The tick is reachable by a test at all only because it is its own
	# function — a clause inside `_run_battle` could only ever be grepped.
	var battle_src := _src("res://scripts/battle.gd")
	ok(battle_src.contains("func _consecration_tick(u: BattleUnit) -> void:"),
		"§4: the drip is its own function (the AR trap)")
	ok(battle_src.contains("\t\t_consecration_tick(u)"),
		"§4: ...called from the turn-start block")
	# A hero WITHOUT the blessing gains nothing from the same call.
	cleric.remove_status("consecration")
	var cleric_hp := cleric.hp
	scene.call("_consecration_tick", cleric)
	ok(cleric.hp == cleric_hp, "§4: ...and it does nothing to somebody unblessed")
	await _drop(scene)


func _live_chastise_and_unburden() -> void:
	# BATCH GN — ONLY CHASTISE IS GRANTED: Unburden is the Cleric class kit's.
	var scene := await _spawn(["berserker", "cryomancer", "holy", "beastmaster"],
		{"holy": ["Chastise"]}, ["raider", "raider", "archer"])
	var cleric := _hero(scene, "mercy")
	if cleric == null:
		for h in scene.get("heroes"):
			if not h.is_companion and scene.call("_find_ability", h, "Chastise") != null:
				cleric = h
	ok(cleric != null, "the Holy Cleric spawned")
	if cleric == null:
		await _drop(scene)
		return
	var chastise: Ability = scene.call("_find_ability", cleric, "Chastise")
	var unburden: Ability = scene.call("_find_ability", cleric, "Unburden")
	ok(chastise != null and unburden != null,
		"§4: Chastise (earned) and Unburden (the class kit's) are on the unit")
	if chastise == null or unburden == null:
		await _drop(scene)
		return
	var foes: Array = scene.get("enemies")
	var foe: BattleUnit = foes[0]
	foe.max_hp = 100000
	foe.hp = 100000
	foe.pressure = 0
	cleric.resource = cleric.max_resource
	cleric.no_cover = 1
	# ---- CHASTISE PUTS ITS BREAK ON THE METER ----
	await scene.call("_resolve", cleric, chastise, foe, "good")
	ok(foe.pressure > 0,
		"§2: Chastise really moves the Break meter (%d)" % foe.pressure)
	ok(foe.hp < 100000, "§2: ...and deals its damage too")
	# ---- UNBURDEN: EVERY HARMFUL EFFECT, AND THE TAIL ----
	var ally: BattleUnit = null
	for h2 in scene.get("heroes"):
		if h2 != cleric and not h2.is_companion:
			ally = h2
			break
	if ally == null:
		await _drop(scene)
		return
	for id in ["exposed", "cripple", "sunder", "dazed"]:
		scene.call("_apply_status", ally, id, 3)
	cleric.resource = cleric.max_resource
	cleric.cooldowns.clear()
	await scene.call("_resolve", cleric, unburden, ally, "good")
	var still := 0
	for id2 in ["exposed", "cripple", "sunder", "dazed"]:
		if ally.has_status(id2):
			still += 1
	ok(still == 0, "§4: Unburden removes EVERY harmful effect (%d left)" % still)
	ok(ally.has_status("unburdened"), "§4: ...and leaves the mitigation behind")
	ok(String(ally.get_status("unburdened").get("src_name", "")) == cleric.unit_name,
		"§4: ...credited to the Cleric who cast it")
	# THE TAIL IS WHAT MAKES IT NEVER A WASTED CARD: cast on somebody carrying
	# NOTHING, the mitigation still lands. That is the unconditional rule as a
	# mechanic rather than as an intention.
	var clean: BattleUnit = cleric
	clean.purge_debuffs()
	clean.remove_status("unburdened")
	cleric.resource = cleric.max_resource
	cleric.cooldowns.clear()
	await scene.call("_resolve", cleric, unburden, clean, "good")
	ok(clean.has_status("unburdened"),
		"§4: ...and with nothing to remove it is still the mitigation")
	# And the cut is real, measured as a delta against the same blow twice.
	ally.remove_status("unburdened")
	ally.armor = 0.0
	ally.parry_chance = 0.0
	ally.block_chance = 0.0
	ally.max_hp = 100000
	ally.hp = 100000
	foe.no_cover = 1
	# FLAKE CLOSED BY BATCH BR — FORCED DETERMINISM, NOT A RETRY (the AK/AL/AR
	# discipline). This compares ONE blow against ONE blow, and the crit roll was
	# left live: a 20% cut cannot survive the other side landing a x1.5 crit, so
	# the check failed about one run in five against working code. Variance alone
	# never could flip it (the ratio would have to exceed 1.25 and randf_range
	# tops out at 1.1/0.9), which is what identifies the crit as the cause.
	# Reproduced on this batch's HEAD before it was touched; nothing in BR is on
	# Unburden's path.
	foe.crit_bonus = -1.0
	var strike: Ability = foe.abilities[0]
	await scene.call("_resolve", foe, strike, ally, "good")
	var bare := 100000 - ally.hp
	ally.hp = 100000
	scene.call("_apply_status", ally, "unburdened", 3)
	await scene.call("_resolve", foe, strike, ally, "good")
	var warded := 100000 - ally.hp
	ok(warded < bare,
		"§4: the mitigation really blunts the blow (%d against %d bare)" % [warded, bare])
	await _drop(scene)


func _live_exhortation() -> void:
	var scene := await _spawn(["berserker", "cryomancer", "inquisitor", "beastmaster"],
		{"inquisitor": ["Exhortation"]}, ["raider", "raider", "archer"])
	var cleric := _hero(scene, "conviction")
	ok(cleric != null, "the Devout spawned")
	if cleric == null:
		await _drop(scene)
		return
	var exhort: Ability = scene.call("_find_ability", cleric, "Exhortation")
	ok(exhort != null, "§4: Exhortation is assembled onto the unit")
	if exhort == null:
		await _drop(scene)
		return
	cleric.resource = cleric.max_resource
	await scene.call("_resolve", cleric, exhort, cleric, "good")
	var called := 0
	for h in scene.get("heroes"):
		if h.is_companion:
			continue
		if h.status_power("exhorted") == 35:
			called += 1
	ok(called == 4, "§4: Exhortation banks 35%% on the whole party (%d)" % called)
	# ---- BANKED, NOT TIMED — §6's own check, with a SLOW hero ----
	# Ten status ticks is far past any nominal window a 2- or 3-turn buff would
	# have had. If it were on a clock this is where it would be gone.
	var slow: BattleUnit = null
	for h2 in scene.get("heroes"):
		if h2 != cleric and not h2.is_companion:
			slow = h2
			break
	if slow == null:
		await _drop(scene)
		return
	for _t in 10:
		slow.tick_statuses()
	ok(slow.status_power("exhorted") == 35,
		"§6: it is still there after TEN turns — banked, not timed (%d)" % \
			slow.status_power("exhorted"))
	ok(slow.has_status("exhorted"), "§6: ...and the chip is still on the bar")
	# ---- AND IT IS SPENT BY THE NEXT ATTACK, ONCE ----
	var foes: Array = scene.get("enemies")
	var foe: BattleUnit = foes[0]
	foe.max_hp = 1000000
	foe.hp = 1000000
	foe.armor = 0.0
	foe.parry_chance = 0.0
	foe.block_chance = 0.0
	slow.no_cover = 1
	# FLAKE CLOSED BY BATCH BR — the same fault as the Unburden check above and
	# the same fix. This compares ONE blow against ONE blow with the crit roll
	# live, and a 25% buff cannot survive the PLAIN blow landing a x1.5 crit, so
	# it failed about one run in five against working code. FORCED, not retried.
	slow.crit_bonus = -1.0
	slow.resource = slow.max_resource
	var basic: Ability = slow.abilities[0]
	await scene.call("_resolve", slow, basic, foe, "good")
	ok(not slow.has_status("exhorted"),
		"§6: the next attack SPENDS it and the chip goes with it")
	var boosted := 1000000 - foe.hp
	foe.hp = 1000000
	slow.resource = slow.max_resource
	slow.cooldowns.clear()
	await scene.call("_resolve", slow, basic, foe, "good")
	var plain := 1000000 - foe.hp
	# Damage carries a +/-10% roll, so the assertion is that the boosted blow is
	# clear of the plain one's ceiling rather than exactly 25% above it.
	ok(boosted > plain,
		"§4: ...and the blow it paid for really landed harder (%d against %d)" % [
			boosted, plain])
	await _drop(scene)


func _live_undying_vigil() -> void:
	var scene := await _spawn(["berserker", "cryomancer", "occultist", "beastmaster"],
		{"occultist": ["Undying Vigil"]}, ["raider", "raider", "archer"])
	var cleric := _hero(scene, "old_gods")
	ok(cleric != null, "the Occultist spawned (again, for the vigil)")
	if cleric == null:
		await _drop(scene)
		return
	var vigil: Ability = scene.call("_find_ability", cleric, "Undying Vigil")
	ok(vigil != null, "§4: Undying Vigil is assembled onto the unit")
	if vigil == null:
		await _drop(scene)
		return
	var others: Array = []
	for h in scene.get("heroes"):
		if h != cleric and not h.is_companion:
			others.append(h)
	ok(others.size() >= 3, "§4: there is a warded ally and two others to choose between")
	if others.size() < 3:
		await _drop(scene)
		return
	var warded: BattleUnit = others[0]
	var lower: BattleUnit = others[1]
	var middle: BattleUnit = others[2]
	var higher: BattleUnit = cleric
	# THE BOARD IS THE DISCRIMINATOR. The warded ally sits at 60%, one ally at
	# 20% and one at 30%, and the caster stays at full. An implementation that
	# healed "whoever is lowest" without the strictly-below rule, or that
	# re-healed the warded one, or that took the wrong end of the pool, all fail
	# against this arrangement rather than against a two-body one.
	warded.hp = int(warded.max_hp * 0.60)
	lower.hp = int(lower.max_hp * 0.20)
	middle.hp = int(middle.max_hp * 0.30)
	higher.hp = higher.max_hp
	cleric.resource = cleric.max_resource
	await scene.call("_resolve", cleric, vigil, warded, "good")
	ok(warded.has_status("vigil"), "§4: the vigil lands on the warded ally")
	var lower_before := lower.hp
	var middle_before := middle.hp
	var higher_before := higher.hp
	var warded_before := warded.hp
	# ---- HEALING FROM **ANY** SOURCE, so the drive is a bare `heal_amount`
	# rather than a heal ability: nothing about the fork may depend on which
	# card produced the healing.
	var landed := warded.heal_amount(40, true)
	ok(landed > 0, "§6: a heal from no ability at all lands on the warded ally (%d)" % landed)
	ok(warded.hp == warded_before + landed, "§6: ...and it is the whole heal")
	ok(lower.hp == lower_before + maxi(int(round(landed * 0.5)), 1),
		"§6: the SECOND ally on lower health is healed for half as much (%d)" % [
			lower.hp - lower_before])
	ok(middle.hp == middle_before,
		"§6: ...the ally BETWEEN them is not the one chosen")
	ok(higher.hp == higher_before,
		"§6: ...and the ally on HIGHER health is not touched")
	# ---- IT DOES NOT CHAIN, AND THE CHAIN IS GENUINELY REACHABLE ----
	# The fork RAISES its recipient, so a second warded ally can end up above
	# somebody who was above them a moment ago — which is a real chain, not a
	# theoretical one. Ward the recipient too, reset the board, and heal again:
	# with the guard the middle ally is untouched, without it he is healed.
	scene.call("_apply_status", lower, "vigil", 3)
	warded.hp = int(warded.max_hp * 0.60)
	lower.hp = int(lower.max_hp * 0.20)
	middle.hp = int(middle.max_hp * 0.30)
	var lower_was := lower.hp
	var middle_was := middle.hp
	warded.heal_amount(60, true)
	ok(lower.hp > lower_was, "§6: the fork still reaches the second ally")
	ok(lower.hp / float(lower.max_hp) > middle.hp / float(middle.max_hp),
		"§6: ...and it lifts him ABOVE the third, so a chain would have somewhere to go")
	ok(middle.hp == middle_was,
		"§6: ...and does NOT chain onward from him (the re-entrancy guard)")
	var battle_src := _src("res://scripts/battle.gd")
	ok(battle_src.contains("var _vigil_forking := false"),
		"§6: the guard exists and is one flag")
	var unit_src := _src("res://scripts/unit.gd")
	ok(unit_src.contains("if final > 0 and has_status(\"vigil\") and vigil_cb.is_valid():"),
		"§6: the hook is at the bottom of heal_amount, so it sees every source")
	await _drop(scene)


# ---------- §5 THE DOCUMENTATION ----------

func _docs() -> void:
	var master := _src("res://docs/master.html")
	# THE STAMP GATE, SEVENTH COPY (see test_batch_bp's note). It reads the
	# CURRENT batch, not BQ's, and all seven move together.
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
	ok(_stamped >= "BQ",
		"§5: ...stamped no older than this suite's own batch (reads '%s')" % _stamped)
	for cls in TRANCHE_3:
		for nm in TRANCHE_3[cls]:
			ok(master.contains(nm), "§5: master.html lists %s" % nm)
	# INVERTED BY BATCH BR: BQ's own doc line recorded the seam as HALF filled,
	# which was true and had to be visible. BR filled the other half, so what a
	# later batch could break is no longer "did the doc admit the gap" but "did
	# the doc keep claiming a gap that is closed".
	ok(not master.to_lower().contains("half-filled") \
			and not master.to_lower().contains("half filled"),
		"§5+BR: master.html no longer records the class seam as HALF filled")
	# RE-POINTED AT THE ARCHIVE BY BATCH CX. The live changelog passed CW's 400 KB
	# threshold, so CX cut it at the CN/CO boundary: Batch BQ — with everything
	# from BP to CN — moved OUT OF THE REPO into `changelog-archive.html`. The old
	# `contains("Batch BQ")` would have gone on PASSING against the live file,
	# because later entries name the batch in their own prose — A CHECK THAT PASSES
	# WITHOUT ITS SUBJECT BEING IN THE FILE AT ALL. That is BZ's failure in
	# test_batch_bb and CD's in test_batch_bo, repaired here before it could bite.
	#
	# CD's pattern: anchor on the `<h2>` HEADING, and read the archive's path out of
	# the LIVE changelog's own header rather than hardcoding it, so the NEXT cut
	# moves this with it. See test_batch_bn for the full reasoning and the one
	# consequence — this suite now depends on a file that is NOT IN VERSION CONTROL
	# and FAILS LOUDLY without it, which is correct.
	var live_log := _src("res://docs/changelog.html")
	var arch_mark := live_log.find("/changelog-archive.html</code>")
	ok(arch_mark > 0, "§5: the live changelog names the archive's full path")
	var arch_open := live_log.rfind("<code>", arch_mark) + 6
	var arch_path := live_log.substr(arch_open,
		arch_mark + "/changelog-archive.html".length() - arch_open)
	var changelog := _src(arch_path)
	ok(changelog.length() > 100000,
		"§5: the archive opens at %s (%d chars)" % [arch_path, changelog.length()])
	ok(not live_log.contains("<h2>2026-08-13 &mdash; Batch BQ"),
		"§5: CX moved this batch's entry OUT of the live changelog")
	ok(changelog.contains("<h2>2026-08-13 &mdash; Batch BQ"),
		"§5: ...and the archive carries the Batch BQ entry")
	# SLICE ON THE HEADING, NOT ON THE PHRASE — the BE lesson, and it is a real
	# one: a later entry saying "every suite at its Batch BQ count" in its own
	# regression line would otherwise steal the slice and every assertion below
	# would silently stop asking its question. `&mdash; Batch BQ:` only ever
	# appears in the <h2>.
	var head_idx := changelog.find("&mdash; Batch BQ:")
	ok(head_idx >= 0, "§5: ...under its own <h2> heading")
	if head_idx >= 0:
		var next_idx := changelog.find("<h2>", head_idx + 4)
		var entry := changelog.substr(head_idx,
			(next_idx - head_idx) if next_idx > head_idx else -1)
		for cls2 in TRANCHE_3:
			for nm2 in TRANCHE_3[cls2]:
				var shipped := String(SHIPPED_AS.get(nm2, nm2))
				ok(entry.contains(shipped), "§5: the BQ entry names %s" % shipped)
		ok(entry.contains("Chastise"),
			"§5: ...and carries the Chastise finding")
	var glossary := _src("res://data/glossary.json")
	ok(glossary.contains("class_draft"),
		"§5: glossary.json has an entry for class-wide draft abilities")
	var claude := _src("res://CLAUDE.md")
	ok(claude.contains("CLASS_DRAFT_POOLS"),
		"§5: CLAUDE.md records CLASS_DRAFT_POOLS")
	# RE-POINTED AT BATCH DF. THE OLD CHECK CANNOT PASS AND MUST NOT: CW §1 split
	# this file into standing rules only and dropped every batch narrative with
	# the rest, so "CLAUDE.md carries the batch block" now asserts the opposite
	# of the architecture. WHAT REPLACED IT IS A RULE, and that is what is
	# asserted here — the one line CW wrote to stop the blocks coming back. The
	# batch's own narrative is asserted against the changelog below, on CD's `<h2>` pattern.
	# (INVERTING to `not contains("BATCH BQ")` was refused: a batch code is
	# legitimately named in passing inside surviving rules — CLAUDE.md names
	# BATCH BN twice and BATCH CE once that way — so the inverse would fail on
	# an ordinary citation. Anchor on the rule, not on the absence.)
	ok(claude.contains("DO NOT ADD A BATCH BLOCK TO THIS FILE"),
		"§5: ...and CLAUDE.md states the rule that replaced the batch block (CW §1)")


# ---------- harness ----------

func _spawn(specs: Array, granted: Dictionary, lineup: Array,
		learned := {}) -> Node:
	# NOTE THE DELIBERATE ASYMMETRY, AND IT IS THIS SUITE'S ONE DEPARTURE FROM
	# test_batch_bp's harness: `no_cover` is armed on the HEROES only, which is
	# what `enemies_keep_cover` buys. It is an absolute miss BYPASS, and Mirror
	# Image IS a miss — arming it on the enemies too would make every image look
	# broken. The enemy side gets it back, per unit, at the exact checks that
	# need a blow to land.
	return await Fixture.spawn(self, specs,
		{"difficulty": "wanderer", "enemies": lineup, "talents_by_spec": learned,
		"bm_by_spec": granted, "deterministic": true, "enemies_keep_cover": true})


# BATCH GN — does a hero of this class and lineage open holding the card, with
# the lineage's engine held AND with it dropped? A class-kit card must be both.
func _opens_with(class_key: String, spec: String, card: String) -> bool:
	for engines in [[Classes.engine_of_spec(spec)], []]:
		var held := false
		for ab in Classes.opening_kit(class_key, spec, engines):
			if ab.display_name == card:
				held = true
		if not held:
			return false
	return true


func _hero(scene: Node, passive: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if not h.is_companion and h.has_engine(passive):
			return h
	return null


func _drop(scene: Node) -> void:
	scene.queue_free()
	await process_frame
