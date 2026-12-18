# test_batch_ax.gd — THE OCCULTIST: CORRUPTION. Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_ax.gd
#
# NOTE: run it WITHOUT --quit-after. It spawns live battles, and --quit-after
# kills a --script run mid-way and prints nothing at all (the AN gotcha).
#
# What it pins:
#   §1 RUIN HAS NO MAXIMUM AND NEVER CLEARS, and it detonates on every TENTH
#      stack. The stacks SURVIVE 10, 20 and 30; a stack landing on 11 does not
#      re-arm; the detonation is 90% of Attack and 25% party heal; the
#      lifesteal is 2% PER STACK and REFUSES to exceed 40% with Soul Leech,
#      Gluttony and Soul Glut all learned; the amplification is uncapped.
#   §2 THE BOSS RULE IS LEGIBLE, not patched: the lane text, the glossary and
#      the ability tooltips all say it and all name BREAK as the key — and no
#      boss workaround was added to the guard.
#   §3 THE TREE: 24 ids, 7/7/7 + 3 capstones, every final magnitude on the node
#      that owes it, and every counter ADDITIVE at its read site.
#   §4 BOTH AUTHORED FALLBACKS (Mind Flay -> three minds, Mass Hysteria -> 2cd).
#   §5 THE RUNE AUDIT: every re-pointed counter lands on a live read site, the
#      three Cleric class-wide runes touch no Occultist counter, and the
#      Hollow Chalice's healing clamp is CHECKED rather than trusted.
#   §6 THE BOT: it focuses Ruin, and it holds the madness casts against an
#      unbroken boss.
#   §7 FERVOR: the brief's premise was stale — the ground already paid 2 a turn
#      with the node learned, which is the end state §7 asked for. Pinned at
#      that value so the finding cannot rot.
#   NEGATIVE CONTROLS for the three that would fail silently: a detonation
#      clearing the stacks, the lifesteal uncapped, and Ruin arming on any
#      stack rather than only on a multiple of the threshold.
# BATCH BM RE-POINTED THIS FILE IN PLACE, mechanically and in two ways only:
# the capstone SHELF moved from row 8 to row 9 (rows 1-8 are lane rows now),
# and the tree gained a ROW-8 NODE PER LANE, so 24 became 27. Every magnitude,
# every id and every question this file asks is otherwise untouched — the
# tables below are the batch's own record of its 24 nodes and stay that.
#
# BATCH FX DELETED THE TREE THIS FILE WAS WRITTEN ABOUT. The twelve spec trees
# are gone (`Talents.LANE_TREES`, and every oc_* node with it); the Occultist
# buys into the ONE class tree — twenty-seven `tn_*` nodes in three tiers of
# nine. EVERY FIELD READ SITE STOOD, so every MECHANIC this file drives is still
# driven, off the exact payload its retired node carried (`RETIRED`, below), or
# off the precedent-mapped `tn_*` node that carries the same field and number.
# Every question about the tree's SHAPE is asked of the one tree wherever it
# still has a subject there. What asked about the Occultist tree ITSELF — its
# ids, lanes, rows, slots, homes, names, per-node magnitudes and tooltips, and
# Ruined Mind's text — is deleted at its own site under DG §2, and each site
# says what it asked, why the subject is gone and how many checks went.
extends SceneTree

# BATCH DD — THE ONE AUTHORED BATTLE FIXTURE FOR THE SUITES. `_spawn` stood in
# 37 suites as 36 bodies and `_kill` in 14 as one; both are authored once now.
# This suite keeps its own SIGNATURE and delegates, so not one call site moved.
const Fixture = preload("res://suite_fixture.gd")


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
	Profile.save_path = "user://profile_batch_ax_test.json"
	Profile.loaded = false
	Profile.data = {}

	_tree_shape()
	_magnitudes()
	_additive_units()
	_no_exclusive_pairs()
	_boss_legibility()
	_rune_audit()
	_bot_policy_source()
	_fervor_unmoved()
	_negative_control_source()

	await _live_thresholds()
	await _live_stacks_survive()
	await _live_detonation_payload()
	await _live_avatar_of_ruin()
	await _live_lifesteal_per_stack()
	await _live_lifesteal_cap()
	await _live_amplification()
	await _live_fallbacks()
	await _live_fervor()

	if FileAccess.file_exists("user://profile_batch_ax_test.json"):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path("user://profile_batch_ax_test.json"))
	Profile.save_path = "user://profile.json"
	Profile.loaded = false
	Profile.data = {}

	for line in _report:
		print("  REPORT: %s" % line)
	print("test_batch_ax: %d checks / %d failures" % [checks, fails.size()])
	for f in fails:
		print("  FAIL: %s" % f)
	quit(1 if fails.size() > 0 else 0)


# ---------- helpers ----------

# BATCH FX: the tree the Occultist buys into — the ONE class tree, since the
# twelve spec trees are deleted. `generate_tree` still takes the spec.
func _tree() -> Array:
	return Talents.generate_tree("occultist", "cleric")


# ---------- BATCH FX: the retired nodes this suite still drives ----------
#
# FX deleted the Occultist tree (and the Devout's, whose Fervor §7 drives), and
# every field below kept its declaration and its read site (FX kept every one: a
# field no node writes is dormant, not deleted). So each live question is still
# asked — of the EXACT payload the retired node carried, lifted verbatim from
# HEAD's `LANE_TREES`. `_spawn` hands each one it is given to the Cleric as a
# node BESIDE the live tree, so `apply_from_tree` applies it at the point in the
# spawn the spec tree always did: after the earned picks, before the class
# passive, the runes and the upgrades. No live `tn_*` node writes these fields.
const RETIRED := {
	# FX: the payload the retired oc_avatar_ruin (Avatar of Ruin) carried — the
	# node is deleted, the field and its read site stand.
	"oc_avatar_ruin": {"name": "Avatar of Ruin", "payload": {"stat": {"avatar_ruin": 5}}},
	# FX: the payload the retired oc_soul_leech (Soul Leech) carried — the node is
	# deleted, the field and its read site stand.
	"oc_soul_leech": {"name": "Soul Leech", "payload": {"stat": {"soul_leech_step": 3}}},
	# FX: the payload the retired oc_gluttony (Gluttony) carried — the node is
	# deleted, the field and its read site stand.
	"oc_gluttony": {"name": "Gluttony", "payload": {"stat": {"gluttony_ranks": 3}}},
	# FX: the payload the retired oc_soul_glut (Soul Glut) carried — the node is
	# deleted, the field and its read site stand.
	"oc_soul_glut": {"name": "Soul Glut", "payload": {"stat": {"soul_glut": 1}}},
	# FX: the payload the retired oc_deep_hex (Deeper Hex) carried — the node is
	# deleted, the field and its read site stand.
	"oc_deep_hex": {"name": "Deeper Hex", "payload": {"stat": {"deep_hex_step": 3}}},
	# FX: the payload the retired dv_fervor (Fervor) carried — the node is
	# deleted, the field and its read site stand.
	"dv_fervor": {"name": "Fervor", "payload": {"stat": {"fervor": 1}}},
}


# FX: every cell of the ONE tree, worn — what `Profile.worn_talents` hands a
# class that has bought the whole tree (a cell owned is a cell worn).
func _all_cells() -> Dictionary:
	var out := {}
	for t in _tree():
		out[String(t["id"])] = 1
	return out


# FX: a Cleric's tree for one spawn — the live tree (the same one tree for every
# spec), plus a node for each RETIRED id the spawn learns. An id that is in
# NEITHER would apply nothing in silence, so it fails here instead of passing.
func _member_tree(learned: Dictionary) -> Array:
	var tree := _tree()
	for id in learned:
		if not Talents.node_in_tree(tree, String(id)).is_empty():
			continue
		if not RETIRED.has(id):
			ok(false, "the spawn learns %s, which is neither a live node nor a RETIRED payload" % id)
			continue
		tree.append({"id": String(id), "name": String(RETIRED[id]["name"]), "desc": "",
			"payload": (RETIRED[id]["payload"] as Dictionary).duplicate(true)})
	return tree


func _node(id: String) -> Dictionary:
	return Talents.node_in_tree(_tree(), id)


func _payload(id: String) -> Dictionary:
	return _node(id).get("payload", {})


func _stat_of(id: String, field: String):
	return _payload(id).get("stat", {}).get(field, null)


func _find(u: BattleUnit, name: String) -> Ability:
	if u == null:
		return null
	for ab in u.abilities:
		if ab.display_name == name:
			return ab
	return null


func _hero(scene: Node, idx: int) -> BattleUnit:
	var live: Array = []
	for h in scene.get("heroes"):
		if not h.is_companion:
			live.append(h)
	return live[idx] if idx < live.size() else null


func _foe(scene: Node, idx: int) -> BattleUnit:
	var foes: Array = scene.get("enemies")
	return foes[idx] if idx < foes.size() else null


# The party is warrior/mage/cleric/hunter, so the Occultist is slot 2.
func _spawn(learned: Dictionary, member_patch := {},
		lineup := ["raider"]) -> Node:
	# A crit is the worst coin to leave live in a test that reads an exact heal.
	# BATCH FX: his tree is the one tree plus any RETIRED payload the spawn learns
	# (`_member_tree`), written through `patch` — which the fixture applies AFTER
	# it sets the tree, so the fixture itself did not move.
	var patch: Dictionary = member_patch.duplicate()
	patch["tree"] = _member_tree(learned)
	return await Fixture.spawn(self,
		["berserker", "pyromancer", "occultist", "beastmaster"],
		{"enemies": lineup, "talents": {2: learned.duplicate()}, "patch": {2: patch},
		"deterministic": true, "crit": -10.0})


func _kill(scene: Node) -> void:
	await Fixture.kill(self, scene)


# ---------- §3 the tree's shape ----------

# BATCH FX — THE OCCULTIST TREE IS DELETED, SO THIS SECTION ASKS WHAT STILL HAS
# A SUBJECT. The Occultist buys into the ONE class tree; its size, its distinct
# ids, the rank each node is worn at, the tier each node sits in and its
# partition into tiers are questions with true answers there, and each is asked
# of it below. The per-node walks cover 27 nodes, as they covered his 27.
func _tree_shape() -> void:
	var tree := _tree()
	# RE-POINTED (FX): the one tree holds 27 nodes — three tiers of nine.
	ok(tree.size() == 27,
		"the one tree the Occultist buys into holds 27 nodes (got %d)" % tree.size())
	var seen := {}
	for t in tree:
		seen[String(t.get("id", ""))] = true
	# FX: DG §2 — 24 CHECKS DELETED HERE. "the id %s survives", over the 24 ids
	# Batch L's tree shipped (the deleted `IDS` table): every id survived and
	# re-specced in place, which is why saved picks migrated and no save version
	# moved. FX deleted every one (Profile moved to v3; `Run._migrate_trees`
	# drops a retired id from a saved member), so there is no id left to find.
	# RE-POINTED (FX): no id is carried twice in the one tree.
	ok(seen.size() == 27,
		"...and the one tree carries 27 distinct ids — none twice (got %d distinct)" % seen.size())
	# A cell owned is a cell worn, and the handoff is where a node's RANK comes
	# from now — so "a single-rank node" is asked of what the handoff wears.
	var worn := Talents.worn_learned(tree, seen)
	var per_tier := {}
	for t in tree:
		# RE-POINTED (FX): asked of the rank the FX handoff wears the node at.
		ok(int(worn.get(String(t.get("id", "")), 0)) == 1,
			"%s is worn at a single rank" % t.get("id", ""))
		# RE-POINTED (FX): the one tree has no capstone row, so every node stands
		# where the old `else` branch stood — and "sits on a real row" is asked of
		# the position it has now, its TIER.
		var tier := int(t.get("tier", 0))
		ok(tier >= 1 and tier <= Talents.TIERS,
			"%s sits in a real tier (got %d)" % [t.get("id", ""), tier])
		per_tier[tier] = per_tier.get(tier, 0) + 1
	# FX: DG §2 — 2 CHECKS DELETED HERE: "exactly three capstones" and "the three
	# capstones sit on three different lanes". The one tree has no capstone row
	# and no lanes.
	# RE-POINTED (FX): "lane X holds its 8 row nodes" becomes "tier N holds its
	# nine" — the one tree's partition, asked of the one tree.
	for tier in range(1, Talents.TIERS + 1):
		ok(per_tier.get(tier, 0) == Talents.NODES_PER_TIER,
			"tier %d holds %d nodes (got %d)" % [tier, Talents.NODES_PER_TIER,
				per_tier.get(tier, 0)])
	# FX: DG §2 — 27 CHECKS DELETED HERE: "no two nodes share the slot
	# <lane>/<row>" — every row of every lane filled exactly once, because the
	# row WAS the choice. The one tree has no lanes and no rows, and no node is a
	# choice against another: a cell bought is a cell worn.
	# Any exclusive reference must name a node that exists.
	for t in tree:
		for ex in t.get("exclusive_with", []):
			ok(seen.has(String(ex)),
				"%s's exclusive reference %s names a live node" % [t.get("id", ""), ex])
	# FX: DG §2 — 48 CHECKS DELETED HERE: the 24 "sits at <lane> row <n>" homes
	# (Ruin / Madness / Leech, rows 1-7, and BM's row-9 capstones) and the 24 "is
	# named <name>" labels, DO's two renames (Whispers, Bedlam) among them. Both
	# asked where an Occultist node sat and what it was called; FX deleted the
	# nodes, the lanes and the rows. The mechanics under five of those names are
	# still driven live below, off `RETIRED`.


# ---------- §3 the magnitudes, one per node ----------

func _magnitudes() -> void:
	# **BATCH FX — 23 CHECKS DELETED HERE, UNDER DG §2** (and 8 more below). This
	# section asked each Occultist node to carry its final magnitude: 21 of the 22
	# "node writes field = N" rows (DP's Whispers at +2 among them), and Pleasure
	# from Pain's two — it writes `pleasure_pct` = 2.5, and NOT `pleasure_ranks`.
	# FX deleted the twelve spec trees, so no node carries those numbers. THE
	# FIELDS AND READ SITES STAND: §5 below still pins every read site's units,
	# and the live sections drive Deeper Hex, Soul Leech, Gluttony, Soul Glut and
	# Avatar of Ruin — inlined from `RETIRED` — through the spawn.
	# RE-POINTED (FX): Broken Will is the one row with a precedent-mapped node in
	# the one tree — tn_break carries oc_broken_will's field and magnitude.
	var got = _stat_of("tn_break", "broken_will_ranks")
	ok(got != null and int(got) == 25,
		"tn_break writes broken_will_ranks = 25, Broken Will's own number (got %s)" % got)
	# PLEASURE FROM PAIN IS FRACTIONAL, and that is why its field was renamed:
	# Runes.STAT_INT_KEYS coerces anything ending in "_ranks" to an int, which
	# would silently round 2.5 down to 2. The node is gone (FX); the FIELD and
	# its read site stand, and the coercion list is still what decides whether a
	# rune writing a fraction into it would be rounded.
	ok(not Runes.STAT_INT_KEYS.has("pleasure_pct"),
		"pleasure_pct is deliberately absent from STAT_INT_KEYS — the field is fractional")
	# The three counters holding an INCREASE on a base the kit already pays are
	# named `_step` (and a FOURTH, barter_step, has the same shape and takes the
	# same treatment — reported rather than silently generalised).
	for step_field in ["deep_hex_step", "soul_leech_step", "whispers_step",
			"barter_step"]:
		ok(Runes.STAT_INT_KEYS.has(step_field),
			"%s is registered in STAT_INT_KEYS (the AA trap)" % step_field)
	ok(Runes.STAT_INT_KEYS.has("spread_ruin"),
		"spread_ruin is registered too — a rune writes it")
	# FX: DG §2 — 8 CHECKS DELETED HERE: the seven rendered tooltips (Deeper Hex,
	# Whispers, Soul Leech, Dark Barter, Pact of Flesh, Pleasure from Pain, Avatar
	# of Ruin) and Empowered Hex's "says ALWAYS and leaves no placeholder". Each
	# read the `desc` / `scale` text of an Occultist node; FX deleted the nodes,
	# so there is no text left for a player — or a check — to read.


# ---------- §5 the counters are ADDITIVE at their read sites ----------

func _additive_units() -> void:
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	for pair in [
			# BATCH EM — the rune's half is summed at the site now, so these
			# literals carry the pair. THE QUESTION IS UNCHANGED: the counter is
			# read as a MAGNITUDE (a `0.01 *` on the counter itself), never as a
			# rank multiplied by a step. The `dead_math` sweep below is what pins
			# the coefficient, and it did not move.
			["0.01 * (2 + ruin_occ.deep_hex_step", "Deeper Hex"],
			["0.01 * chan_r", "Corrupted Channeling"],
			["0.01 * (attacker.broken_will_ranks", "Broken Will"],
			["0.01 * occ.grim_ranks", "Grim Focus"],
			# BATCH EN — Entropy sums its two halves into a LOCAL, Spread of
			# Madness's shape below and for its reason: the guard is what goes
			# dead on an Occultist holding the Rune of the Deepening Ruin and
			# not the node. Measured live at EN: 130 fires -> 0.
			["else ent_occ.entropy_ranks + ent_occ.rune_entropy_ranks",
				"Entropy (both halves)"],
			["u.take_hit(0, ent_rank)", "Entropy"],
			["_gain_ruin(e, occ.unravel_ranks)", "Unraveling"],
			# BATCH DP — THREE NEEDLES FOLLOWED THEIR NODES ONTO RUIN. Spread of
			# Madness and Whispers both read PSYCHOSIS, which only Mind Flay applies
			# and DO moved that card into the draft; both are re-pointed onto the
			# passive, which the Occultist owns in every run. THE COUNTERS ARE STILL
			# ADDITIVE, which is what this section exists to prove.
			# Spread of Madness sums its two halves into LOCALS, because the guard
			# is what goes silently dead on a rune-only Occultist (DP's case).
			# Both the local and its definition are pinned.
			["var sp_chance := occ.spread_ranks + occ.rune_spread_ranks",
				"Spread of Madness (both halves)"],
			["randf() < 0.01 * sp_chance", "Spread of Madness"],
			["var sp_ruin := occ.spread_ruin + occ.rune_spread_ruin",
				"Spread of Madness (the Ruin it marks — both halves)"],
			["_gain_ruin(caught, sp_ruin)",
				"Spread of Madness (the Ruin it marks)"],
			["return OLD_GODS_MARK + occ.whispers_step", "Whispers"],
			["0.01 * mirror_r", "Umbral Mirror"],
			["_gain_ruin(strike_target, mad_occ.delirium_ranks)", "Delirium"],
			["0.01 * mad_occ.cackling_ranks", "Cackling Mirror"],
			["var torment_turns := occ.torment_ranks", "Lingering Torment"],
			["(2 + occ_leech.soul_leech_step + occ_leech.rune_soul_leech_step",
				"Soul Leech / Gluttony"],
			# BATCH EN — and the same for Pleasure from Pain (76 fires -> 0).
			["var pp_pct := u.pleasure_pct + u.rune_pleasure_pct",
				"Pleasure from Pain (both halves)"],
			["0.01 * pp_pct", "Pleasure from Pain"],
			["0.01 * mi_ranks", "Murderous Intent"],
			["0.20 - 0.01 * attacker.pact_flesh_ranks", "Pact of Flesh"],
			["0.15 + 0.01 * attacker.barter_step", "Dark Barter"],
			["0.01 * attacker.invigoration_ranks", "Invigoration"],
			["0.01 * attacker.emp_hex_ranks", "Empowered Hex"]]:
		ok(bsrc.contains(String(pair[0])),
			"%s reads its counter additively (%s)" % [pair[1], pair[0]])
	# No old ranked counter may survive anywhere.
	var usrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	var rsrc := preload("res://battle_source.gd").get_file_as_string("res://data/runes.json")
	for dead in ["deep_hex_ranks", "soul_leech_ranks", "whispers_ranks",
			"barter_ranks", "pleasure_ranks"]:
		ok(not bsrc.contains(dead) and not usrc.contains(dead)
			and not rsrc.contains(dead),
			"the ranked counter %s is gone from every read site" % dead)
	# Nor may an old ranked MULTIPLIER survive on a counter that kept its name.
	for dead_math in ["0.25 * occ.grim_ranks", "5 * ent_occ.entropy_ranks",
			"0.15 * spread_r", "0.10 * mirror_r", "0.25 * attacker.emp_hex_ranks",
			"0.25 * chan_r", "0.10 * mi_ranks", "0.03 * mad_occ.cackling_ranks",
			"2 * occ.torment_ranks", "0.10 * attacker.pact_flesh_ranks",
			"0.05 * attacker.broken_will_ranks", "0.02 * attacker.invigoration_ranks"]:
		ok(not bsrc.contains(dead_math),
			"no ranked multiplier survives: %s" % dead_math)
	# §1's machinery has ONE implementation each — a second threshold or a
	# second cap could disagree with the first and nothing would crash.
	ok(bsrc.count("func _ruin_threshold") == 1,
		"the detonation threshold has exactly one implementation")
	# BATCH EZ RE-POINTED THE FINGERPRINT AND NOT THE PROPERTY. The read site
	# used to be `minf(..., RUIN_LEECH_CAP)` and the closing paren was the
	# match; the Rune of the Standing Mark raises the CAP (40% -> 60%), so the
	# site now sums the constant with a rune-owned field into a local exactly
	# as `soul_leech_step + rune_soul_leech_step` does two lines above it.
	# **ONE DEFINITION AND ONE READ SITE IS STILL THE CLAIM AND IT IS ASSERTED
	# MORE TIGHTLY THAN BEFORE**: the whole comment-stripped source may name
	# the constant exactly TWICE — the `const` and the one read. The old form
	# allowed it to appear anywhere else as long as one occurrence closed a
	# paren.
	var bsrc_code := ""
	for bs_ln in bsrc.split("\n"):
		if not bs_ln.strip_edges().begins_with("#"):
			bsrc_code += bs_ln + "\n"
	ok(bsrc_code.count("const RUIN_LEECH_CAP") == 1
		and bsrc_code.count("RUIN_LEECH_CAP") == 2,
		"the lifesteal cap has one definition and one read site (%d mentions)"
			% bsrc_code.count("RUIN_LEECH_CAP"))
	ok(bsrc.contains("const RUIN_THRESHOLD := 10"),
		"the base threshold is 10")
	ok(bsrc.contains("const RUIN_LEECH_CAP := 0.40"),
		"the lifesteal cap is 40% of the damage dealt")


# ---------- §5 no named exclusive pair of his survives ----------

func _no_exclusive_pairs() -> void:
	# Batch L already retired Pact of Flesh <-> Grim Focus (a CROSS-LANE pair
	# that Batch AI's row exclusivity would have destroyed anyway). §5 asked
	# whether another survives: none does, in the data OR in CLAUDE.md's prose.
	# **BATCH FX — 2 CHECKS DELETED HERE, UNDER DG §2.** "the retired Pact of
	# Flesh <-> Grim Focus pair left nothing behind" and "...and they are still in
	# different lanes, so both are reachable" asked about two nodes of the
	# Occultist tree (oc_pact_flesh, oc_grim); FX deleted them and their lanes. The
	# live half of §5's question survives, below, asked of the tree he buys.
	var live_pairs := 0
	for t in _tree():
		live_pairs += (t.get("exclusive_with", []) as Array).size()
	# RE-POINTED (FX): the same walk, over the one tree the Occultist buys into.
	ok(live_pairs == 0, "the one tree names no exclusive pair at all (%d)" % live_pairs)
	var guide := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	ok(not guide.contains("oc_pact_flesh↔") and not guide.contains("oc_grim↔"),
		"...and CLAUDE.md's prose list names none of his either")
	_report.append("exclusive pairs on the one tree the Occultist buys: 0 (data and prose)")


# ---------- §2 the boss rule is LEGIBLE, and unpatched ----------

func _boss_legibility() -> void:
	# THE MECHANIC IS UNTOUCHED. The guard still refuses all three madness
	# statuses on an unbroken boss, and `force` is still the only way past it —
	# no Occultist workaround was added.
	# BATCH CR §1 — RE-POINTED: "two callers, both Batch AH perfects" IS NOW
	# ONE. Two abilities bought the carve-out with perfects CN orphaned, so both
	# were re-gated on BROKEN; only Pommel Strike still buys it, and only
	# because it KEPT its bar. The three checks below pin that both doors are
	# shut, because CR's standing rule is that nothing else may pass `force` and
	# prose alone has never held a rule on this project.
	#
	# BATCH DR §2 — **ONE OF THOSE TWO ABILITIES IS RETIRED AND THIS CHECK IS
	# NOT.** The assertion below was never about that card: it refuses a
	# `_hold_freeze` call that FORCES the freeze, from ANY caller, and Glacial
	# Prison and Cryoclasm are the two that reach that function now. Only the
	# message moved, because a failure naming a card that no longer exists
	# sends the next batch looking for the wrong thing.
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(bsrc.contains('if not force and id in ["stunned", "frozen", "psychosis", "bewitch", "hysteria"] \\'),
		"the boss guard still refuses all three madness statuses")
	# RE-POINTED 1 -> 2 (Batch BT), AND THE QUESTION IS UNCHANGED. What this
	# check exists to refuse is a boss EXCEPTION decided by a name test inside
	# `_apply_status`; what it counts is the explicit `force` argument that keeps
	# every exception visible at its CALL SITE. Batch BT gave `_hold_freeze` the
	# same argument, defaulted off, and THREADS it to `_apply_status` — so there
	# are two declarations of one mechanism rather than a second mechanism, and
	# the next line is what says so.
	ok(bsrc.count("force := false") == 2,
		"...and `force` is still an explicit argument (2 declarations: _apply_status, _hold_freeze)")
	# RE-POINTED AT BATCH DF, AND THE QUESTION IS UNCHANGED AGAIN. DA §2 gave the
	# freeze ONE authored duration — `_freeze_turns()` — because Glacial Prison's
	# recast refusal PROPOSES the number this line WRITES, and CR §3's defect was
	# exactly a duration authored in the handler and again in the gate's table.
	# So `1 if timed else -1` became `frozen_turns`. What this check refuses is
	# unchanged: a boss exception decided by a NAME TEST inside `_apply_status`
	# rather than by the explicit `force` argument threaded from the call site.
	# RE-POINTED AGAIN AT BATCH DI, THE THIRD TIME, AND THE QUESTION IS STILL
	# UNCHANGED. DI made `_hold_freeze` pass its OWN `src` through to
	# `_apply_status` — it had held one in its signature since BT and threw it
	# away, which is why the sixth argument reads `src` now and not `null`.
	# `force` is threaded exactly as before, in the same position, from the same
	# call site. **The needle now pins the SOURCE SLOT TOO**, which is DI's
	# standing rule ("a status is applied with its `src`") made testable at the
	# one site in this file that can see it: a later batch reverting either
	# argument to `null` fails here.
	ok(bsrc.contains('_apply_status(target, "frozen", frozen_turns, 0, 0, src, force)'),
		"...and _hold_freeze THREADS it rather than deciding by name")
	# BATCH CR §1 — THE TWO CLOSED DOORS, ASSERTED SHUT.
	ok(not bsrc.contains("_hold_freeze(target, attacker, true)"),
		"a freeze is being FORCED past the carve-out — a boss resists until Broken")
	ok(not bsrc.contains('sn_st["perfect"] = true'),
		"Snare Trap no longer stamps its spring PERFECT — the Stun waits on Broken")
	# ...and the one door that stays open, named so a sixth caller is visible.
	ok(bsrc.contains('is_perfect and ab.display_name == "Pommel Strike"'),
		"POMMEL STRIKE is the one ability left buying past the carve-out (it kept its bar)")
	# THE LANE TEXT says it, where a player picking talents reads it.
	# BATCH DO REMOVED TWO FROM THIS LIST AND IT IS NOT A WEAKENING. The boss
	# rule ("a boss resists until Broken") belongs to the CARD that applies the
	# madness, and `oc_mind_flay` and `oc_hysteria` stopped being those cards —
	# both moved into `SPEC_DRAFT_POOLS` and both cells were re-authored onto
	# the Occultist's protected core. **The rule is asserted on the cards
	# instead, which is where a player actually reads it.**
	#
	# BATCH DP EMPTIED THE NODE HALF OF THIS LIST, AND THAT IS THE SAME
	# MOVEMENT ONE STEP FURTHER. `oc_spread` and `oc_whispers` were the last
	# two nodes stating the rule, and they stated it because they MODIFIED
	# PSYCHOSIS — a status only Mind Flay applies. Both are re-pointed onto
	# RUIN, which no boss resists at all, so repeating the boss rule on them
	# would now be false rather than redundant.
	#
	# WHAT REPLACES IT IS STRONGER: the lane's row-8 cell is the EXCEPTION to
	# the boss rule now, so it is the one node that must still name it, and
	# naming a rule you are the exception to cannot be done vacuously.
	# **BATCH FX — 2 CHECKS DELETED HERE, UNDER DG §2.** "Ruined Mind names the
	# boss rule it excepts" and "...and pays for the exception in RUIN" read the
	# text of oc_permanent, the lane's row-8 cell. FX deleted it with its lane and
	# row, and no node of the one tree excepts the boss rule, so there is no
	# exception left to name it. Its field, `broken_mind`, is dormant and its
	# read site stands. THE RULE ITSELF IS STILL STATED — on the two cards, in
	# the glossary and in the tooltips, below — and still pinned there.
	for card in ["Mind Flay", "Mass Hysteria"]:
		var ab: Ability = Classes.spec_pool_ability("occultist", card)
		ok(ab != null and ab.description.contains("BROKEN"),
			"%s's CARD states the boss rule" % card)
	# THE GLOSSARY says it, and NAMES BREAK AS THE KEY.
	# Read through the door the glossary is shown by: since IJ §2 its figures are tokens `Glossary._load` resolves.
	var by_id := {}
	for e in Glossary.entries():
		by_id[String(e.get("id", ""))] = e
	for gid in ["status_psychosis", "status_bewitch", "status_hysteria"]:
		var long := String(by_id.get(gid, {}).get("long", ""))
		ok(long.contains("BROKEN") and long.contains("Break meter"),
			"the %s glossary entry names Break as the key" % gid)
	# THE ABILITY TOOLTIPS say it, where a player MEETS the ability.
	for pair in [["Mind Flay", "occultist"], ["Mass Hysteria", "occultist"]]:
		var ab := Classes.pending_talent_ability(String(pair[0]))
		ok(ab != null and ab.description.contains("BOSS RESISTS"),
			"%s's own tooltip states the boss rule" % pair[0])
	var bw: Ability = null
	for a in Classes.spec_abilities("occultist"):
		if a.display_name == "Bewitch":
			bw = a
	ok(bw != null and bw.description.contains("BOSS RESISTS UNTIL BROKEN"),
		"Bewitch's tooltip states it too")
	# AND THE RUIN ENTRY WAS REWRITTEN WHOLESALE.
	# BATCH GF — RE-POINTED, NOT DELETED. The entry said the mark NEVER CLEARS,
	# and four things take it away: an enemy mender's Cleansing Rite, Harvest,
	# the Occultist's own Requiem and the Open Wound rune. GF corrected the
	# entry toward the code, and the pin follows the corrected sentence: the mark
	# has no maximum and does not wear off, which is the permanence AX asked for.
	var ruin_long := String(by_id.get("status_ruin", {}).get("long", ""))
	for phrase in ["NO MAXIMUM", "DOES NOT WEAR OFF", "TENTH", "40%", "SURVIVE"]:
		ok(ruin_long.contains(phrase),
			"the Ruin glossary entry states '%s'" % phrase)


# ---------- §5 the rune audit ----------

func _rune_audit() -> void:
	var data: Dictionary = JSON.parse_string(
		preload("res://battle_source.gd").get_file_as_string("res://data/runes.json"))
	# RE-POINTED, and — except for the one that could not be — each still pays
	# exactly what it paid before this batch. Only the units moved.
	var dr: Dictionary = data["deepening_ruin"]["payload"]["stat"]
	# BATCH EM RE-KEYED THE RUNE SIDE IN PLACE. The charter disconnects runes
	# from the talent trees, so each clause below writes `rune_X` instead of
	# the node's `X` and the read site sums the pair. **NOT ONE MAGNITUDE
	# MOVED** — the question these checks ask is the same one, of the field
	# the rune now owns.
	# BATCH EN RE-KEYED `entropy_ranks` — the last three of EM's 59, taking
	# option A of the four EM priced: a field of its own, summed at the drip's
	# EXISTING tick. **NOT ONE MAGNITUDE MOVED HERE EITHER**, so this asks the
	# same question of the field the rune now owns, and asks the bare name to be
	# ABSENT: writing both would pay a holder of the node twice.
	ok(int(dr.get("rune_deep_hex_step", 0)) == 1
		and int(dr.get("rune_entropy_ranks", 0)) == 5
		and not dr.has("entropy_ranks"),
		"the Deepening Ruin pays +1%/stack and 5 Break damage — exactly its old value")
	var wd: Dictionary = data["whispering_dark"]["payload"]["stat"]
	ok(int(wd.get("rune_broken_will_ranks", 0)) == 5
		and int(wd.get("rune_spread_ranks", 0)) == 15
		and int(wd.get("rune_spread_ruin", 0)) == 1
		and is_equal_approx(float(wd.get("rune_pleasure_pct", 0.0)), 0.5)
		and not wd.has("pleasure_pct"),
		"the Whispering Dark pays +5% BD / +15% spread / 1 Ruin / 0.5% — its old values")
	# THE ONE THAT COULD NOT PAY WHAT IT PAID, and it is reported rather than
	# hidden: AX changed the lifesteal's UNIT from a flat rate to a per-stack
	# one, so "5% more from Ruined targets" has no equivalent. It keeps the
	# RELATIONSHIP it always had — exactly one node's worth of each dial.
	var hc: Dictionary = data["hollow_chalice"]["payload"]["stat"]
	# RE-POINTED (FX): "one node's worth" is the magnitude each retired node
	# carried, inlined in `RETIRED` — the same payloads `_live_lifesteal_cap`
	# drives — since the nodes it used to be read off are deleted.
	ok(int(hc.get("rune_soul_leech_step", 0))
			== int(RETIRED["oc_soul_leech"]["payload"]["stat"]["soul_leech_step"])
		and int(hc.get("rune_gluttony_ranks", 0))
			== int(RETIRED["oc_gluttony"]["payload"]["stat"]["gluttony_ranks"]),
		"the Hollow Chalice still pays one node's worth of each dial")
	ok(String(data["hollow_chalice"]["desc"]).contains("per stack"),
		"...and its description was rewritten to the new units, not left lying")
	# EVERY RUNE-WRITTEN COUNTER STILL HAS A LIVE READ SITE — this batch retires
	# no node, so nothing may be left homeless.
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	for rid in ["deepening_ruin", "whispering_dark", "hollow_chalice"]:
		for field in (data[rid]["payload"].get("stat", {}) as Dictionary):
			if field == "healing_received_mult":
				continue
			ok(bsrc.contains(String(field)),
				"%s's %s has a live read site" % [rid, field])
	# THE THREE CLERIC CLASS-WIDE RUNES TOUCH NO OCCULTIST COUNTER.
	var oc_fields := ["emp_hex_ranks", "soul_leech_step", "pleasure_pct",
		"channeling_ranks", "murderous_ranks", "invigoration_ranks",
		"spread_ranks", "spread_ruin", "mirror_ranks", "broken_will_ranks",
		"deep_hex_step", "grim_ranks", "entropy_ranks", "unravel_ranks",
		"whispers_step", "delirium_ranks", "cackling_ranks", "torment_ranks",
		"broken_mind",  # BATCH DP: Ruined Mind's depth gate
		"gluttony_ranks", "pact_flesh_ranks", "barter_step", "avatar_ruin",
		"soul_glut"]
	for rid in data:
		# BATCH HC §1 — THE THREE ARE THE ONES AUTHORED CLASS-WIDE, which carry no
		# `written_for`: every lineage's runes are `class:cleric` too since the
		# spec scope went, and walking them would widen this to a question it
		# never asked.
		if String(data[rid].get("scope", "")) != "class:cleric" \
				or String(data[rid].get("written_for", "")) != "":
			continue
		for field in (data[rid]["payload"].get("stat", {}) as Dictionary):
			ok(not oc_fields.has(String(field)),
				"the class-wide %s touches no Occultist counter (%s)" % [rid, field])
	# THE HOLLOW CHALICE CLAMP, CHECKED RATHER THAN TRUSTED (§5 named it).
	# healing_received_mult is a running SUM onto 1.0 and heal_amount FLOORS it
	# at zero: if the reachable worst case crossed -1.0, two runes would
	# silently become "you cannot be healed at all".
	var uni := 0.0
	var by_scope := {}
	for rid in data:
		var v = (data[rid]["payload"].get("stat", {}) as Dictionary).get(
			"healing_received_mult", null)
		if v == null or float(v) >= 0.0:
			continue
		# BATCH HC §1 — keyed by the lineage a rune was written for where it was
		# (`written_for`), so the worst loadout is still summed per hero who can
		# hold the pair — the scope is the class now and would merge them.
		var scope := String(data[rid].get("scope", "universal"))
		if String(data[rid].get("written_for", "")) != "":
			scope = "spec:" + String(data[rid]["written_for"])
		if scope == "universal":
			uni += float(v)
		else:
			by_scope[scope] = float(by_scope.get(scope, 0.0)) + float(v)
	var worst := uni
	for scope in by_scope:
		worst = minf(worst, uni + float(by_scope[scope]))
	ok(1.0 + worst > 0.0,
		"the healing clamp is not reachable: worst loadout sums to %.2f" % worst)
	_report.append("healing_received_mult worst reachable sum: %.2f (floor is -1.00); Hollow Chalice contributes %.2f" % [
		worst, float(by_scope.get("spec:occultist", 0.0))])


# ---------- §6 the bot ----------

func _bot_policy_source() -> void:
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	# (1) FOCUS RUIN. The helper exists, it is the ONLY thing the Occultist
	# branch aims, and the generic lowest-HP pick no longer reaches him.
	ok(bsrc.count("func _ruin_focus") == 1, "the focus rule has one implementation")
	ok(bsrc.contains("var oc_t := _ruin_focus(foes, target_foe)"),
		"...and the Occultist branch calls it")
	for cast in ["return [mflay, oc_t]", "return [bwitch, oc_t]",
			"return [hex, oc_t]", "return [u.abilities[0], oc_t]"]:
		ok(bsrc.contains(cast), "the bot aims %s at the focused mark" % cast)
	# (2) HOLD THE MADNESS AGAINST AN UNBROKEN BOSS — they are refused
	# outright, so casting one spends the turn on nothing.
	ok(bsrc.contains("var oc_gated: bool = oc_t.is_boss and not oc_t.broken"),
		"the bot knows when the madness casts are gated")
	ok(bsrc.count("and not oc_gated:") == 3,
		"...and all three madness casts are held behind it (Hysteria, Mind Flay, Bewitch)")
	# Hex and Shadowrend are NOT gated — they are the Break that opens the gate.
	ok(not bsrc.contains("if hex != null and u.resource >= hex.cost and u.ability_ready(hex) and not oc_gated"),
		"Hex of Ruin is never held back — grinding Break is the plan")


# ---------- §7 Fervor: the brief's premise was stale ----------

func _fervor_unmoved() -> void:
	# BATCH AX §7 asked for "Consecrated Ground pays 2 a turn rather than 3
	# with the node learned". THE GROUND ALREADY PAID 2: AW put a base drip of
	# 1 in the kit and priced Fervor as a +1 increase, so the end state the
	# brief specified was already shipped and the change is a NO-OP. Corrected
	# toward the code (the house rule), reported, and PINNED here so the
	# finding cannot rot into a silent regression.
	# BATCH BH §2 RE-POINTED THIS IN PLACE AND INVERTED IT, which is the honest
	# thing to do with it rather than deleting it. AX's finding was "the ground
	# already pays 2 with Fervor learned, so the brief's instruction is a
	# no-op". BH §2 re-specced Fervor off the drip entirely — a deeper drip is
	# a release-frequency multiplier and that is the whole subject of that
	# batch — so the ground pays 1 with the node or without it. The finding
	# AX pinned is now HISTORY; what is worth pinning at this site is that the
	# drip is Batch AW §2's base and nothing deepens it.
	# RE-POINTED (FX): Fervor's cell went with the Devout tree, and the talent
	# layer this site speaks for is the ONE tree now — so "nothing deepens the
	# drip" is asked of every node of it: none writes the increase, and none
	# promises it.
	var dv_tree := Talents.generate_tree("inquisitor", "cleric")
	var deepens := 0
	var promises := 0
	for t in dv_tree:
		if (t.get("payload", {}).get("stat", {}) as Dictionary).has("fervor_step"):
			deepens += 1
		if Talents.desc_for(t, 1).contains("per ally per turn"):
			promises += 1
	ok(deepens == 0,
		"no node of the one tree writes an increase on the drip (%d of %d do; Batch BH §2)"
			% [deepens, dv_tree.size()])
	ok(promises == 0,
		"...and no node's text promises a deeper drip (%d of %d do)" % [promises, dv_tree.size()])
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	# RE-POINTED AT BATCH DF, AND STRENGTHENED RATHER THAN FOLLOWED. DA §1 gave
	# the drip a NAMED constant, so the literal `1` left the call site — but the
	# question is "a flat 1", not "however battle.gd spells it". Both halves are
	# asserted: the call goes through the constant, AND the constant is 1. The
	# LIVE checks above measure the same thing through a real turn.
	ok(bsrc.contains("_gain_faith(u, FAITH_PER_GROUND_TURN, \"ground\")")
		and bsrc.contains("const FAITH_PER_GROUND_TURN := 1")
		and not bsrc.contains("devout.fervor_step"),
		"...the ground pays a flat 1, AW §2's base kit, un-deepened")
	_report.append("§7 was a NO-OP at AX (Fervor already paid +1). BATCH BH §2 then took "
		+ "Fervor off the drip entirely; the ground pays 1 with the node or without it.")


# ---------- the negative controls, in source ----------

func _negative_control_source() -> void:
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var usrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	# (1) A DETONATION CLEARING THE STACKS. This is the whole batch, and it
	# would look exactly like a working detonation if it regressed.
	#
	# RE-POINTED BY BATCH CE AND IT IS STRICTLY SHARPER THAN IT WAS. This used
	# to grep the WHOLE FILE for `target.remove_status("ruin")`, which was only
	# ever a proxy: it asked "does anything anywhere wash the mark off" when the
	# question is "does the DETONATION". Batch CE's REQUIEM consumes the pile
	# deliberately — that is the entire card — so the file-wide form would have
	# failed against correct code, and it would ALSO have passed forever if a
	# later batch renamed `_detonate_ruin`. It reads the detonation's own body
	# now, and asserts Requiem's site exists separately, so the two cannot be
	# confused for each other.
	var det_at := bsrc.find("func _detonate_ruin(")
	ok(det_at > 0, "the detonation is findable")
	# **BATCH FC — THE WINDOW WAS A MAGIC NUMBER AND IT HAD ALREADY OUTGROWN
	# THE FUNCTION.** `substr(det_at, 2600)` read 2600 characters where
	# `_detonate_ruin` was 2624 long at HEAD, so the last 24 characters of the
	# function — the tail of its death bookkeeping — were outside the negative
	# control BEFORE this batch touched anything. A fixed window silently shrinks
	# its own coverage every time the code inside it grows, and it prints exactly
	# as green when it covers half the function as when it covers all of it.
	#
	# **THE BODY IS DERIVED FROM THE NEXT DECLARATION INSTEAD, AND THE
	# DERIVATION IS ASSERTED**: a body that failed to find its end would read as
	# the whole rest of the file, which would make the control fire on Requiem's
	# site three thousand lines down and look like a real regression. Both ends
	# are checked, so the window cannot silently become too NARROW or too WIDE.
	# The bound is the file's own two-blank-line separator between top-level
	# declarations, NOT the next `func` — `_detonate_ruin` is followed by nine
	# thousand characters of block comment before the next declaration, and a
	# window that swallowed those would be looser than the 2600 it replaces.
	var det_end := bsrc.find("\n\n\n", det_at + 1)
	ok(det_end > det_at, "...and its end is findable — the body is bounded at both ends")
	var det_body := bsrc.substr(det_at, det_end - det_at) if det_end > det_at else ""
	# The floor is the 2600 the fixed window used to read, so coverage can never
	# go BACKWARDS; the ceiling is two orders of magnitude under the file's own
	# length, so a derivation that failed and returned the rest of `battle.gd`
	# cannot pass as a control.
	ok(det_body.length() > 2600 and det_body.length() < 20000,
		"...and the derived body is %d chars — a window that reads the whole file is not a control"
			% det_body.length())
	ok(det_body.contains("func _detonate_ruin(") and det_body.count("\nfunc ") == 0,
		"...and it holds exactly one function")
	ok(not det_body.contains('target.remove_status("ruin")\n'),
		"NEGATIVE CONTROL: nothing removes the Ruin status on detonation")
	ok(det_body.contains('target.remove_status("ruin_primed")'),
		"...only the PRIMER is consumed there")
	# REFACTOR battle-resolve — Requiem's arm moved two tabs shallower into `_special_requiem`, so the spend stands at two tabs.
	ok(bsrc.contains('\t\ttarget.remove_status("ruin")\n'),
		"...and Requiem's deliberate SPEND of the pile is a different site (Batch CE)")
	ok(bsrc.contains('target.remove_status("ruin_primed")'),
		"...only the PRIMER is consumed")
	# (2) THE LIFESTEAL UNCAPPED. Per-stack against uncapped stacks would let
	# the party heal more than it deals — with no error anywhere.
	# BATCH EZ: the cap is a LOCAL now (`leech_cap`), because the Standing Mark
	# raises it — so the control matches the `minf` the local is passed to
	# rather than the constant's own closing paren. **The question is unchanged
	# and is the one that matters**: an uncapped per-stack lifesteal against
	# uncapped stacks lets the party heal more than it deals, with no error
	# anywhere. Both halves are asserted, so neither the cap's assembly nor its
	# use can go missing on its own.
	ok(bsrc.contains("RUIN_LEECH_CAP \\") or bsrc.contains("RUIN_LEECH_CAP)"),
		"NEGATIVE CONTROL: the cap is still assembled from the constant")
	ok(bsrc.contains(", leech_cap)") or bsrc.contains("RUIN_LEECH_CAP)"),
		"NEGATIVE CONTROL: the lifesteal passes through minf() with the cap")
	ok(not bsrc.contains("var leech_pct := 0.10 +"),
		"...and the old flat 10%-while-any-Ruin rate is gone")
	# (3) RUIN ARMING ON ANY STACK. A `>=` here would arm on every stack past
	# the first threshold and the bomb would fire every turn.
	ok(bsrc.contains("st % step == 0"),
		"NEGATIVE CONTROL: the arming test is a MULTIPLE of the threshold")
	ok(not bsrc.contains('target.status_stacks("ruin") >= 5'),
		"...not a >= against the old fixed 5")
	ok(bsrc.contains("if st > 0 and st % step == 0"),
		"...and a REFUSED stack (0 % step == 0) cannot arm it either")
	# (4) THE CAP ON THE STACKS THEMSELVES. mini() in unit.add_status would
	# quietly hold Ruin at 5 forever and every other check here would pass.
	ok(not usrc.contains('s.stacks = mini(int(s.get("stacks", 1)) + 1, 5)'),
		"NEGATIVE CONTROL: unit.add_status no longer caps Ruin at 5")
	ok(usrc.contains('elif id == "ruin":'),
		"...but the Ruin branch is still there to stack it")


# ---------- live: §1 the threshold is every TENTH stack ----------

func _live_thresholds() -> void:
	var scene := await _spawn({})
	var occ := _hero(scene, 2)
	var foe := _foe(scene, 0)
	ok(occ != null and occ.has_engine("old_gods"), "slot 2 is the Occultist")
	ok(scene._ruin_threshold() == 10, "the threshold is 10 with no capstone")
	# Nine stacks is nothing at all — the old design would have blown twice by
	# now, which is exactly §1's stated cost.
	scene._gain_ruin(foe, 9)
	ok(foe.status_stacks("ruin") == 9, "nine stacks land (got %d)" % foe.status_stacks("ruin"))
	ok(not foe.has_status("ruin_primed"), "...and nine does not arm the mark")
	# THE TENTH ARMS IT.
	scene._gain_ruin(foe, 1)
	ok(foe.status_stacks("ruin") == 10, "the tenth stack lands")
	ok(foe.has_status("ruin_primed"), "...and IT arms the mark")
	# AND A STACK LANDING ON 11 DOES NOT RE-ARM (§9 names this one).
	scene._detonate_ruin(foe)
	ok(not foe.has_status("ruin_primed"), "the detonation consumed the primer")
	scene._gain_ruin(foe, 1)
	ok(foe.status_stacks("ruin") == 11, "an eleventh stack lands (got %d)" % foe.status_stacks("ruin"))
	ok(not foe.has_status("ruin_primed"),
		"NEGATIVE CONTROL LIVE: the eleventh stack does NOT re-arm the mark")
	await _kill(scene)


# ---------- live: §1 the stacks survive 10, 20 and 30 ----------

func _live_stacks_survive() -> void:
	var scene := await _spawn({})
	var foe := _foe(scene, 0)
	# A pool big enough that three detonations cannot kill him — this test is
	# about the stacks, not about lethality.
	foe.max_hp = 100000
	foe.hp = 100000
	var seen := PackedInt32Array()
	for i in 30:
		scene._gain_ruin(foe, 1)
		if foe.has_status("ruin_primed"):
			seen.append(foe.status_stacks("ruin"))
			var before := foe.status_stacks("ruin")
			scene._detonate_ruin(foe)
			ok(foe.status_stacks("ruin") == before,
				"the mark survives its detonation at %d stacks (got %d)" % [
					before, foe.status_stacks("ruin")])
	ok(Array(seen) == [10, 20, 30],
		"Ruin detonates at 10, 20 and 30 and nowhere else (got %s)" % str(Array(seen)))
	ok(foe.status_stacks("ruin") == 30,
		"...and thirty stacks are still standing at the end (got %d)" % foe.status_stacks("ruin"))
	await _kill(scene)


# ---------- live: §1 the detonation is bigger ----------

func _live_detonation_payload() -> void:
	var scene := await _spawn({})
	var occ := _hero(scene, 2)
	var ally := _hero(scene, 0)
	var foe := _foe(scene, 0)
	foe.max_hp = 100000
	foe.hp = 100000
	foe.resists = {}
	ally.healing_received_mult = 1.0
	ally.hp = 1
	occ.attack = 100
	scene._gain_ruin(foe, 10)
	ok(foe.has_status("ruin_primed"), "the mark is primed at ten")
	var hp_before := foe.hp
	scene._detonate_ruin(foe)
	var dealt := hp_before - foe.hp
	# 90% of Attack with the engine's own +-10% roll on top.
	ok(dealt >= 81 and dealt <= 99,
		"the detonation deals 90%% of Attack +-10%% (got %d off a 100 Attack)" % dealt)
	# 25% of the Occultist's max health, to every ally.
	ok(ally.hp - 1 == maxi(int(round(occ.max_hp * 0.25)), 1),
		"the party feasts for 25%% of his max health (got %d, expected %d)" % [
			ally.hp - 1, maxi(int(round(occ.max_hp * 0.25)), 1)])
	await _kill(scene)


# ---------- live: §3 Avatar of Ruin moves the threshold to 5 ----------

func _live_avatar_of_ruin() -> void:
	# FX: oc_avatar_ruin is inlined from `RETIRED` — the exact payload it carried.
	var scene := await _spawn({"oc_avatar_ruin": 1})
	var occ := _hero(scene, 2)
	var foe := _foe(scene, 0)
	foe.max_hp = 100000
	foe.hp = 100000
	ok(occ.avatar_ruin == 5, "Avatar of Ruin stamps the threshold it installs (got %d)" % occ.avatar_ruin)
	ok(scene._ruin_threshold() == 5, "...and the threshold really is 5")
	var seen := PackedInt32Array()
	for i in 15:
		scene._gain_ruin(foe, 1)
		if foe.has_status("ruin_primed"):
			seen.append(foe.status_stacks("ruin"))
			scene._detonate_ruin(foe)
	ok(Array(seen) == [5, 10, 15],
		"with the capstone it detonates at 5, 10 and 15 (got %s)" % str(Array(seen)))
	ok(foe.status_stacks("ruin") == 15,
		"...and the stacks still survive (got %d)" % foe.status_stacks("ruin"))
	await _kill(scene)


# ---------- live: §1 the lifesteal is PER STACK ----------

func _live_lifesteal_per_stack() -> void:
	# The base rate, no talents: 2% of the damage dealt per stack.
	var scene := await _spawn({})
	var hero := _hero(scene, 0)      # the Berserker — no Holy Conduit on him
	var foe := _foe(scene, 0)
	hero.healing_received_mult = 1.0
	foe.max_hp = 100000
	foe.hp = 100000
	foe.armor = 0.0
	foe.resists = {}
	scene._gain_ruin(foe, 5)
	hero.hp = 1
	var foe_before := foe.hp
	await scene._resolve(hero, hero.abilities[0], foe, "good")
	var dealt := foe_before - foe.hp
	var healed := hero.hp - 1
	ok(dealt > 0, "the strike landed (%d damage)" % dealt)
	# 2% x 5 stacks = 10% of the damage dealt.
	ok(healed == maxi(int(round(dealt * 0.10)), 1),
		"five stacks drink 10%% of %d = %d (got %d)" % [dealt,
			maxi(int(round(dealt * 0.10)), 1), healed])
	await _kill(scene)


# ---------- live: §1 the lifesteal REFUSES to exceed 40% ----------

func _live_lifesteal_cap() -> void:
	# Soul Leech, Gluttony AND Soul Glut all learned — 2+3+3 = 8% a stack, so
	# the cap bites at five stacks and everything past it is refused.
	# FX: all three are inlined from `RETIRED` — the exact payloads they carried.
	var scene := await _spawn({"oc_soul_leech": 1, "oc_gluttony": 1,
		"oc_soul_glut": 1})
	var occ := _hero(scene, 2)
	var hero := _hero(scene, 0)
	var mage := _hero(scene, 1)
	var foe := _foe(scene, 0)
	ok(occ.soul_leech_step == 3 and occ.gluttony_ranks == 3 and occ.soul_glut > 0,
		"all three Leech picks are stamped")
	hero.healing_received_mult = 1.0
	mage.healing_received_mult = 1.0
	foe.max_hp = 100000
	foe.hp = 100000
	foe.armor = 0.0
	foe.resists = {}
	# FIFTY stacks: an uncapped rate would be 400% of the damage dealt.
	scene._gain_ruin(foe, 50)
	ok(foe.status_stacks("ruin") == 50,
		"fifty stacks stand on one target (got %d)" % foe.status_stacks("ruin"))
	hero.hp = 1
	mage.hp = 1
	var foe_before := foe.hp
	await scene._resolve(hero, hero.abilities[0], foe, "good")
	var dealt := foe_before - foe.hp
	var healed := hero.hp - 1
	var capped := maxi(int(round(dealt * 0.40)), 1)
	ok(healed == capped,
		"fifty stacks still drink only 40%% of %d = %d (got %d)" % [dealt, capped, healed])
	ok(healed < dealt,
		"NEGATIVE CONTROL LIVE: the party cannot heal more than it deals (%d vs %d)" % [
			healed, dealt])
	# Soul Glut spreads the SAME capped draught, not a fresh uncapped one.
	ok(mage.hp - 1 == capped,
		"Soul Glut feeds the party the same capped amount (got %d, expected %d)" % [
			mage.hp - 1, capped])
	await _kill(scene)


# ---------- live: §1 the AMPLIFICATION is deliberately uncapped ----------

func _live_amplification() -> void:
	# FX: oc_deep_hex is inlined from `RETIRED` — the exact payload it carried.
	var scene := await _spawn({"oc_deep_hex": 1})
	var occ := _hero(scene, 2)
	var hero := _hero(scene, 0)
	var foe := _foe(scene, 0)
	ok(occ.deep_hex_step == 3, "Deeper Hex is stamped as the +3 increase")
	foe.max_hp = 1000000
	foe.hp = 1000000
	foe.armor = 0.0
	foe.resists = {}
	# SUM ~10 casts a side: even with crit off, a single pair sits inside a
	# +-22% envelope and would pass a wrong curve (the AT lesson).
	var clean := 0
	for i in 10:
		var before := foe.hp
		await scene._resolve(hero, hero.abilities[0], foe, "good")
		clean += before - foe.hp
	scene._gain_ruin(foe, 20)
	var marked := 0
	for i in 10:
		var before2 := foe.hp
		await scene._resolve(hero, hero.abilities[0], foe, "good")
		marked += before2 - foe.hp
	# 20 stacks x 5% = +100% damage taken. No ceiling anywhere in the path.
	var ratio := float(marked) / maxf(float(clean), 1.0)
	ok(ratio > 1.80 and ratio < 2.20,
		"twenty stacks under Deeper Hex is +100%% damage taken (ratio %.2f)" % ratio)
	_report.append("Deeper Hex at 20 stacks measured x%.2f damage taken (uncapped by design)" % ratio)
	await _kill(scene)


# ---------- live: §4 both authored fallbacks ----------

func _live_fallbacks() -> void:
	# **BATCH DO INVERTED THIS SECTION.** Buying the cells hands out nothing —
	# a talent may not grant an ability — so a build with no earned cards holds
	# neither. THE RUNE OF THE FLAYED MIND STILL GRANTS MIND FLAY, and that is
	# the distinction the charter is built on: a rune is bought with knowledge
	# of the run in front of you.
	# RE-POINTED (FX): both spawns learned oc_mind_flay and oc_hysteria, two cells
	# FX deleted. The question — does buying the talents hand the card out, or
	# upgrade an earned one — is asked of an Occultist wearing EVERY cell of the
	# one tree, none of which grants, so nothing can collide.
	var granted := await _spawn(_all_cells())
	var occ := _hero(granted, 2)
	ok(_find(occ, "Mind Flay") == null,
		"wearing every cell of the one tree grants no Mind Flay (DO; FX)")
	ok(_find(occ, "Mass Hysteria") == null, "...nor Mass Hysteria (DO; FX)")
	var base_mf: Ability = Classes.spec_pool_ability("occultist", "Mind Flay")
	ok(base_mf != null and base_mf.choose_two and not base_mf.choose_three,
		"...and the CARD still takes TWO minds, unchanged by the move")
	var base_mh: Ability = Classes.spec_pool_ability("occultist", "Mass Hysteria")
	ok(base_mh != null and base_mh.cooldown == 4,
		"...and Mass Hysteria keeps its 4 cooldown")
	await _kill(granted)
	# EARNED FIRST, then the node: it upgrades instead of granting. Earned picks
	# go on BEFORE the tree at both kit-assembly sites (the AH ordering fix),
	# which is what makes cfg["abilities"] the honest question.
	var owned := await _spawn(_all_cells(),
		{"bm_abilities": ["Mind Flay", "Mass Hysteria"]})
	var occ2 := _hero(owned, 2)
	var mf2 := _find(occ2, "Mind Flay")
	var mh2 := _find(occ2, "Mass Hysteria")
	ok(mf2 != null and mh2 != null, "the earned abilities are in the kit")
	# BATCH DO: an `upgrade` arm fires only on a grant collision and no talent
	# grants, so the earned cards keep their BASE shape. The upgraded variants
	# had no source but the collision, so they are asserted ABSENT — a card
	# promising what nothing can grant is the DM defect.
	ok(mf2 != null and mf2.choose_two and not mf2.choose_three,
		"an earned Mind Flay stays at TWO minds — nothing upgrades it (DO)")
	ok(mf2 != null and not mf2.description.contains("THREE"),
		"...and its tooltip promises no third")
	ok(mh2 != null and mh2.cooldown == 4,
		"an earned Mass Hysteria keeps its 4 cooldown (got %d)" % (
			mh2.cooldown if mh2 != null else -1))
	# The kit holds ONE of each — an upgrade must never double-grant.
	var n_flay := 0
	for a in occ2.abilities:
		if a.display_name == "Mind Flay":
			n_flay += 1
	ok(n_flay == 1, "...and neither node double-granted (%d Mind Flays)" % n_flay)
	await _kill(owned)
	# NEITHER CELL OWES A FALLBACK ANY MORE, BECAUSE NEITHER CAN COLLIDE.
	# **BATCH FX — 2 CHECKS DELETED HERE, UNDER DG §2, AND 2 RE-POINTED.** The loop
	# asked both questions of oc_mind_flay and oc_hysteria, two deleted cells.
	# Each question is asked ONCE now, of every cell of the one tree — the half
	# of each pair that would repeat it word for word is the half that went.
	var grants := 0
	var arms := 0
	for t in _tree():
		if Talents.granted_name(t.get("payload", {})) != "":
			grants += 1
		if (t.get("payload", {}) as Dictionary).has("upgrade"):
			arms += 1
	ok(grants == 0, "no cell of the one tree grants, so none owes a fallback (%d of %d do)"
		% [grants, _tree().size()])
	ok(arms == 0, "...and none carries an `upgrade` arm either (%d of %d do)"
		% [arms, _tree().size()])


# ---------- live: §7 the ground still pays 2 a turn with Fervor ----------

func _live_fervor() -> void:
	# §7 asked for this number and it was already the shipped one. Driven, not
	# grepped, so the report's claim is a measurement.
	var run := root.get_node("/root/Run")
	run.sim_run = false
	run.new_run(["warrior", "mage", "cleric", "hunter"], [], "standard")
	var specs := ["berserker", "pyromancer", "inquisitor", "beastmaster"]
	for i in run.party.size():
		run.party[i]["spec"] = specs[i]
		# BATCH GK — seated by lineage, so holding that lineage's engine rune.
		run.party[i]["engines"] = Runes.engine_pouch_for_spec(String(specs[i]))
		run.party[i]["tree"] = Talents.generate_tree(specs[i], run.party[i]["key"])
		run.party[i]["runes"] = []
		run.party[i]["talents"] = {"dv_fervor": 1} if i == 2 else {}
		# FX: dv_fervor is inlined from `RETIRED` — the Devout's tree is the one
		# tree now, plus the exact payload the retired node carried.
		if i == 2:
			run.party[i]["tree"] = _member_tree(run.party[i]["talents"])
		run.sync_spec_hp(i)
	run.specs_chosen = true
	run.active = true
	run.encounter = {"type": "fight", "theme": "Warband", "enemies": ["raider"]}
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "1")
	var scene: Node = load("res://scenes/battle.tscn").instantiate()
	root.add_child(scene)
	for _i in 20:
		await process_frame
	var dv := _hero(scene, 2)
	var ally := _hero(scene, 0)
	ok(dv != null and dv.fervor == 1, "Fervor is stamped as a gate on the HELD half")
	ally.faith_stacks = 0
	scene._apply_status(ally, "cons_ground", 3)
	scene._ground_faith_tick(ally)
	ok(ally.faith_stacks == 1,
		"Consecrated Ground pays 1 a turn WITH the node learned too (got %d)" % ally.faith_stacks)
	await _kill(scene)
