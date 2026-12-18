# test_batch_aw.gd — THE DEVOUT: INVESTMENT. Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_aw.gd
#
# NOTE: run it WITHOUT --quit-after. It spawns live battles, and --quit-after
# kills a --script run mid-way and prints nothing at all (the AN gotcha).
#
# What it pins:
#   §1 CONVICTION'S THIRD CLAUSE. The growth is 3% of BASE and never of
#      current (linear, not 1.03^N), it HEALS him for the amount it grants,
#      and — the important one — MAX_HP RETURNS TO ITS PRE-BATTLE VALUE on the
#      party member after a victory, with hp clamped under it. Tenacity's own
#      battle-long gain is handled in the same sync and is asserted alongside.
#   §2 CONSECRATED GROUND IS A FAITH SOURCE IN THE BASE KIT — the drip lands
#      with FERVOR UNLEARNED, and the node deepens it 1 -> 2.
#   §3 THE TREE: 24 ids, 7/7/7 + 3 capstones, every final magnitude on the
#      node that owes it, and every counter ADDITIVE at its read site.
#   §4 THE STALWART <-> BASTION PAIR IS DISSOLVED: rows 5 and 6, both legal.
#   §5 BOTH AUTHORED FALLBACKS (Sacred Resolve -> 5 turns, Bulwark of
#      Fortitude -> 4 turns), and Bulwark is the first CLERIC capstone
#      that grants an ability (the brief said "in the game" — corrected).
#   §6 THE RUNE AUDIT: every re-pointed counter lands on a live read site and
#      pays its advertised number; the three cleric class-wide runes touch no
#      Devout counter.
#   §7 THE BOT: the ground goes up whenever it is off cooldown, the shield
#      aims at whoever is drawing fire, the blessing still finds a shield.
#   §9 THE HOLY RENAME leaves holy_vigil_pct and its read site untouched.
#   NEGATIVE CONTROLS for the three that would fail silently: the growth
#      reading current instead of base, the victory sync leaving the growth on
#      the party member, and Fervor still being required for the drip.
# BATCH BM RE-POINTED THIS FILE IN PLACE, mechanically and in two ways only:
# the capstone SHELF moved from row 8 to row 9 (rows 1-8 are lane rows now),
# and the tree gained a ROW-8 NODE PER LANE, so 24 became 27. Every magnitude,
# every id and every question this file asks is otherwise untouched — the
# tables below are the batch's own record of its 24 nodes and stay that.
#
# BATCH FX DELETED THE TREE THIS FILE WAS WRITTEN ABOUT. The twelve spec trees
# are gone (`Talents.LANE_TREES`, and every dv_* node with it); the Devout buys
# into the ONE class tree — twenty-seven `tn_*` nodes in three tiers of nine.
# EVERY FIELD READ SITE STOOD, so every MECHANIC this file drives is still
# driven, off the exact payload its retired node carried (`RETIRED`, below), or
# off the precedent-mapped `tn_*` node that carries the same field and number.
# Every question about the tree's SHAPE is asked of the one tree wherever it
# still has a subject there. What asked about the Devout tree ITSELF — its ids,
# lanes, rows, slots, homes, names, per-node magnitudes, payload shapes and
# tooltips — is deleted at its own site under DG §2, and each site says what it
# asked, why the subject is gone and how many checks went.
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
	Profile.save_path = "user://profile_batch_aw_test.json"
	Profile.loaded = false
	Profile.data = {}

	_tree_shape()
	_magnitudes()
	_additive_units()
	_dissolved_pair()
	_authored_fallbacks()
	_rune_audit()
	_bot_policy_source()
	_holy_rename()
	_negative_control_source()

	await _live_growth()
	await _live_growth_heals()
	await _live_apostle_stream()
	await _live_victory_sync()
	await _live_ground_drip()
	await _live_fallbacks()
	await _live_bastion_and_stalwart()

	if FileAccess.file_exists("user://profile_batch_aw_test.json"):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path("user://profile_batch_aw_test.json"))
	Profile.save_path = "user://profile.json"
	Profile.loaded = false
	Profile.data = {}

	for line in _report:
		print("  REPORT: %s" % line)
	print("test_batch_aw: %d checks / %d failures" % [checks, fails.size()])
	for f in fails:
		print("  FAIL: %s" % f)
	quit(1 if fails.size() > 0 else 0)


# ---------- helpers ----------

# BATCH FX: the tree the Devout buys into — the ONE class tree, since the
# twelve spec trees are deleted. `generate_tree` still takes the spec.
func _tree() -> Array:
	return Talents.generate_tree("inquisitor", "cleric")


# ---------- BATCH FX: the retired Devout nodes this suite still drives ----------
#
# FX deleted the Devout tree, and every field below kept its declaration and its
# read site (FX kept every one: a field no node writes is dormant, not deleted).
# So each live question is still asked — of the EXACT payload the retired node
# carried, lifted verbatim from HEAD's `LANE_TREES["inquisitor"]`. `_spawn` hands
# each one it is given to the Devout as a node BESIDE the live tree, so
# `apply_from_tree` applies it at the point in the spawn the Devout tree always
# did: after the earned picks, before the class passive, the runes and the
# upgrades. No live `tn_*` node writes any of these fields.
const RETIRED := {
	# FX: the payload the retired dv_apostle (Apostle) carried — the node is
	# deleted, the field and its read site stand.
	"dv_apostle": {"name": "Apostle", "payload": {"stat": {"apostle": 1}}},
	# FX: the payload the retired dv_fervor (Fervor) carried — the node is
	# deleted, the field and its read site stand.
	"dv_fervor": {"name": "Fervor", "payload": {"stat": {"fervor": 1}}},
	# FX: the payload the retired dv_stalwart (Stalwart) carried — the node is
	# deleted, the field and its read site stand.
	"dv_stalwart": {"name": "Stalwart", "payload": {"stat": {"stalwart_step": 20}}},
	# FX: the payload the retired dv_bastion (Bastion) carried — the node is
	# deleted; the `ability` arm it rode is live machinery (runes use it).
	"dv_bastion": {"name": "Bastion", "payload": {"ability": "Divine Shield",
		"set": {"cooldown": 0}}},
}

# FX: every counter the retired Devout tree wrote — its 27 nodes' `stat`
# payloads, inlined from HEAD's `LANE_TREES["inquisitor"]`. The tree is deleted;
# every one of these is still declared on `BattleUnit` except `max_hp_pct`, which
# is a cfg field the spawn block consumes (see `_cfg_consumed`).
const DEVOUT_COUNTERS := ["blessed_barrier_ranks", "aegis_ranks", "afterglow_ranks",
	"warded_ranks", "stalwart_step", "unyielding_ranks", "communion_ranks",
	"max_hp_pct", "devoutness_ranks", "faithful_step", "covenant_heal",
	"covenant_faith", "fervor", "oath_faith", "waters_ranks", "righteous_step",
	"pulse_ranks", "crusade_ranks", "purity_ranks", "lifewell_ranks",
	"layered_faith", "creed", "eternal_ground", "apostle", "judgement"]


# FX: every cell of the ONE tree, worn — what `Profile.worn_talents` hands a
# class that has bought the whole tree (a cell owned is a cell worn).
func _all_cells() -> Dictionary:
	var out := {}
	for t in _tree():
		out[String(t["id"])] = 1
	return out


# FX: the Devout's tree for one spawn — the live tree, plus a node for each
# RETIRED id the spawn learns. An id that is in NEITHER would apply nothing in
# silence, so it fails here instead of passing quietly.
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


# A cfg field the hero spawn block reads (as opposed to a BattleUnit property
# that setup() pushes straight into). set() SILENTLY DROPS an unknown name, so
# "something actually reads it" is the honest question either way.
func _cfg_consumed(field: String) -> bool:
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	return bsrc.contains(field)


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


# The party is warrior/mage/cleric/hunter, so the Devout is slot 2.
func _spawn(learned: Dictionary, member_patch := {},
		lineup := ["raider"]) -> Node:
	# A crit is the worst coin to leave live on a spec measured in healing.
	# BATCH FX: his tree is the one tree plus any RETIRED payload the spawn learns
	# (`_member_tree`), written through `patch` — which the fixture applies AFTER
	# it sets the tree, so the fixture itself did not move.
	var patch: Dictionary = member_patch.duplicate()
	patch["tree"] = _member_tree(learned)
	return await Fixture.spawn(self,
		["berserker", "pyromancer", "inquisitor", "beastmaster"],
		{"enemies": lineup, "talents": {2: learned.duplicate()}, "patch": {2: patch},
		"deterministic": true, "crit": -10.0})

# BATCH HL §3 — THE GAIN THAT DRIVES A RELEASE IS THE LIVE THRESHOLD, READ OFF
# `battle.gd`. The literal 5 this suite gained was the threshold before CZ §2 (it
# overshot three and the clamp made it a release); at eight it releases nothing.
# This suite DRIVES a release and asks what the release pays, never what the
# threshold is, so it reads the constant rather than mirroring it — the Faith
# suites that assert a rate keyed on the threshold (be to bi, bu, ce) mirror it.
func _release_gain(scene: Node) -> int:
	return int(preload("res://battle_source.gd").constant_map(scene.get_script())["FAITH_RELEASE"])


func _kill(scene: Node) -> void:
	await Fixture.kill(self, scene)


# ---------- §3 the tree's shape ----------

# BATCH FX — THE DEVOUT TREE IS DELETED, SO THIS SECTION ASKS WHAT STILL HAS A
# SUBJECT. The Devout buys into the ONE class tree; its size, its distinct ids,
# the rank each node is worn at, the tier each node sits in and its partition
# into tiers are questions with true answers there, and each is asked of it
# below. The per-node walks cover 27 nodes, as they covered the Devout's 27.
func _tree_shape() -> void:
	var tree := _tree()
	# RE-POINTED (FX): the one tree holds 27 nodes — three tiers of nine.
	ok(tree.size() == 27,
		"the one tree the Devout buys into holds 27 nodes (got %d)" % tree.size())
	var seen := {}
	for t in tree:
		seen[String(t.get("id", ""))] = true
	# FX: DG §2 — 24 CHECKS DELETED HERE. "the id %s survives", over the 24 ids AW
	# shipped (the deleted `IDS` table): every id survived and re-specced in
	# place, which is why saved picks migrated and no save version moved. FX
	# deleted every one (Profile moved to v3; `Run._migrate_trees` drops a
	# retired id from a saved member), so there is no id left for it to find.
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
	# Any exclusive reference must name a node that exists (the shape audit
	# test_batch_ai does generically, repeated here because AW moves lanes'
	# contents around).
	for t in tree:
		for ex in t.get("exclusive_with", []):
			ok(seen.has(String(ex)),
				"%s's exclusive reference %s names a live node" % [t.get("id", ""), ex])
	# FX: DG §2 — 45 CHECKS DELETED HERE: the 21 "sits at <lane> row <n>" homes
	# (Bulwark / Faith / Zeal, rows 1-7) and the 24 "is named <name>" labels,
	# DO's two renames (Righteous Fire, Unshaken) and EL's Crusade among them.
	# Both asked where a Devout node sat and what it was called; FX deleted the
	# nodes, the lanes and the rows. The mechanics under four of those names are
	# still driven live below, off `RETIRED`.


# ---------- §3 the magnitudes, which are final ----------

func _magnitudes() -> void:
	# **BATCH FX — 25 CHECKS DELETED HERE, UNDER DG §2.** This section asked each
	# Devout node to carry its final magnitude: 20 of the 21 "node writes field =
	# N" rows (BE's Communion at 15 and BH's Fervor and Binding Oath among them);
	# Bastion's two payload-shape checks (it SETS Divine Shield's cooldown to 0
	# and no longer merely subtracts a turn); and the three rendered tooltip
	# totals (Stalwart 55, Blessed are the Faithful 35, Righteous Fire 35). FX
	# deleted the twelve spec trees, so no node carries those numbers, shapes or
	# texts. THE FIELDS AND READ SITES STAND: §6 below still pins every read
	# site's units, and the live sections drive Bastion, Stalwart, Fervor and
	# Apostle — inlined from `RETIRED` — through the spawn.
	# RE-POINTED (FX): the two rows with a precedent-mapped node in the one tree
	# are asked of it — each carries the retired node's field and magnitude.
	var got = _stat_of("tn_unbreaking", "devoutness_ranks")
	ok(got != null and int(got) == 20,
		"tn_unbreaking writes devoutness_ranks = 20, Devoutness's own number (got %s)" % got)
	# Unwavering Faith rides the generic max-HP stat, so it is a float.
	var unw = _stat_of("tn_health", "max_hp_pct")
	ok(unw != null and abs(float(unw) - 0.20) < 0.0001,
		"tn_health raises maximum health 20%%, Unwavering Faith's own number (got %s)" % unw)


# ---------- §6 additive, not ranked ----------

# Every counter must hold its OWN magnitude in the units its read site sums.
# Asserted against the SOURCE, because a read site that still multiplies by a
# rank pays a node's 20 as 400 and nothing crashes.
func _additive_units() -> void:
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	for pair in [
			# BATCH EM — the rune's half is summed at the site now, so these
			# literals carry the pair. THE QUESTION IS UNCHANGED: the counter is
			# read as a MAGNITUDE (a `0.01 *` on the counter itself), never as a
			# rank multiplied by a step. The `dead_math` sweep below is what pins
			# the coefficient, and it did not move.
			["0.01 * (devout.blessed_barrier_ranks", "Blessed Barrier"],
			["0.01 * attacker.aegis_ranks", "Radient Aegis"],
			["0.01 * devout.afterglow_ranks", "Afterglow"],
			["0.01 * (devout.warded_ranks + devout.rune_warded_ranks)", "Warded Robes"],
			["0.01 * attacker.stalwart_step", "Stalwart"],
			["0.01 * devout.unyielding_ranks", "Unyielding Aegis"],
			["0.01 * devout.communion_ranks", "Communion"],
			["0.01 * (devout.faithful_step", "Blessed are the Faithful"],
			["0.01 * devout.covenant_heal", "Sacred Covenant"],
			# BATCH BH §2: Fervor is a gate on the multiplier now, not an
			# addend on the drip. Its read site is `_faith_stack_mult`.
			["devout.fervor > 0", "Fervor"],
			["devout.oath_faith > 0", "Binding Oath"],
			["0.01 * zl_dv.waters_ranks", "Cleansing Waters"],
			["0.01 * (cg_dv.righteous_step + cg_dv.rune_righteous_step)", "Righteous Fire"],
			["0.01 * (zl_dv.pulse_ranks + zl_dv.rune_pulse_ranks)", "Healing Pulse"],
			["1 + attacker.crusade_ranks", "Crusade"],
			["0.01 * attacker.purity_ranks", "Purity"],
			["0.01 * (cg_dv.lifewell_ranks + cg_dv.rune_lifewell_ranks)", "Lifewell"],
			["0.01 * cg_dv.judgement", "Judgement"]]:
		ok(bsrc.contains(String(pair[0])),
			"%s reads its counter additively (%s)" % [pair[1], pair[0]])
	# No old ranked counter may survive anywhere.
	var usrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	var rsrc := preload("res://battle_source.gd").get_file_as_string("res://data/runes.json")
	# BATCH BH §2 ADDED `fervor_step` AND `oath_ranks` to this sweep: both were
	# live AW counters and both are deleted now, so the same rule that keeps an
	# old ranked name from surviving keeps these from surviving either.
	for dead in ["stalwart_ranks", "righteous_ranks", "faithful_ranks",
			"fervor_ranks", "covenant_ranks", "fervor_step", "oath_ranks"]:
		# BATCH BH §2 SHARPENED THE PREDICATE, and it is a sharpening rather
		# than a weakening: the question is "can anything READ OR WRITE this
		# counter", and a bare `contains` also trips on a COMMENT naming the
		# field — which is exactly how this project records that a field was
		# deleted deliberately (the BA `plague_bearer` precedent asks a later
		# batch not to re-add one, and it can only ask by naming it). So the
		# three greps now look for a read (`.name`), a declaration (`var name`)
		# and a rune key (`"name"`) rather than for the string anywhere.
		ok(not bsrc.contains("." + dead) and not usrc.contains("var " + dead)
			and not rsrc.contains('"%s"' % dead),
			"the ranked counter %s has no read site, no declaration and no rune key" % dead)
	# Nor may an old ranked MULTIPLIER survive on a counter that kept its name.
	for dead_math in ["0.04 * devout.blessed_barrier_ranks",
			"0.15 * attacker.aegis_ranks", "0.05 * devout.afterglow_ranks",
			"0.10 * devout.warded_ranks", "0.30 * devout.unyielding_ranks",
			"0.20 * devout.communion_ranks", "0.15 * zl_dv.waters_ranks",
			"0.02 * zl_dv.pulse_ranks", "0.10 * attacker.purity_ranks",
			"0.20 * cg_dv.lifewell_ranks", "5 * dvn_ranks"]:
		ok(not bsrc.contains(dead_math),
			"no ranked multiplier survives: %s" % dead_math)
	# THE GROWTH HAS EXACTLY ONE IMPLEMENTATION — a second one could disagree
	# about the base, which is the whole load-bearing part of §1.
	ok(bsrc.count("func _conviction_growth") == 1
		and bsrc.count("_conviction_growth(") == 2,
		"Conviction's growth has one definition and one caller")
	ok(bsrc.count("conviction_hp_gained +=") == 1,
		"...and exactly one place accumulates the leak guard")


# ---------- §4 the dissolved pair ----------

func _dissolved_pair() -> void:
	# Batch K authored Stalwart <-> Bastion as an in-lane fork — a bigger
	# shield, or a more frequent one. BATCH AI'S ROW EXCLUSIVITY DESTROYED
	# THAT FORK: they sit in rows 5 and 6 of one lane, so a player holds both.
	# **BATCH FX — 2 CHECKS DELETED HERE, UNDER DG §2.** "Stalwart and Bastion
	# sit in DIFFERENT rows (5 and 6)" and "...of the same lane, so both are
	# reachable on one build" asked where two Devout nodes sat; FX deleted the
	# nodes, the lanes and the rows. Both payloads are still driven TOGETHER,
	# live, in `_live_bastion_and_stalwart`, off `RETIRED`.
	# RE-POINTED (FX): "neither node still names the other as exclusive", asked of
	# the one tree — where no node names any other, because buying is wearing.
	var named := 0
	for t in _tree():
		named += (t.get("exclusive_with", []) as Array).size()
	ok(named == 0, "no node of the one tree names another as exclusive (%d references over %d nodes)"
		% [named, _tree().size()])
	# The prose list in CLAUDE.md is the last place the pair survived, and it
	# has to stop claiming it (test_runes._exclusives has been a bare `pass`
	# since Batch AI, so nothing else was watching).
	var claude := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	# BATCH DG §2 — ASSERTIONS DELETED HERE, AND IT IS A DELIBERATE EXCEPTION TO
	# "NEVER DELETE AN ASSERTION", RECORDED AS ONE. They pinned CLAUDE.md's
	# EXCLUSIVE-PAIR LIST. CW §1 removed that list along with Batch AA's
	# narrative, and THE STRINGS EXIST NOWHERE — not in CLAUDE.md, master.html,
	# the live changelog, or changelog-archive.html, which reaches back to Batch
	# 1, so this is not an archiving gap. The rule they guarded was already dead
	# when CW dropped it: the removed block's own closing sentence records that
	# Batch AI retired `test_runes._exclusives` to a bare `pass`.
	# THE NEVER-DELETE RULE PROTECTS A LIVE QUESTION FROM BEING SILENCED, AND
	# THIS IS NOT ONE. A check asking about a deleted feature cannot pass, cannot
	# fail meaningfully, and cannot be repointed at anything. The live half of
	# the question survives above, asserted off the TREE, where "these two nodes
	# share a lane and sit in different rows" is true and checkable.
	# CARRIED AND NAMED: the assertion below now passes VACUOUSLY — `find` is
	# -1, so Godot's `substr` returns "" and every substring is absent from it.
	# It is left standing rather than deleted because DG's sanctioned fall is
	# the six REDS and nothing else, and it is recorded as owed in
	# docs/state.md with its two siblings in `as` and `at`.
	# BATCH IT §3b — REPAIRED TO INTENT: the 120-character window was a fixed read from an anchor `find` cannot locate, so
	# it was the empty string and the negative was true of nothing (IT §3a's census: a MISS). Its subject — the LIVE list of
	# exclusive pairs — went with CW §1, so the window has nothing to stand on; what the question still asks is whether the
	# pair is named as live anywhere in the rules, and that is a whole-file read with no position to miss. The anchor's
	# absence is asserted as the reason, so the day a list comes back this says so.
	ok(claude.find("no rune may write") < 0,
		"the LIVE exclusive-pair list this read is back in CLAUDE.md — read the pair inside it again")
	ok(not claude.contains("stalwart/bastion"),
		"...and it is out of the LIVE half of that list")


# ---------- §5 the two authored fallbacks ----------

func _authored_fallbacks() -> void:
	# **BATCH DO INVERTED THIS SECTION.** AW authored two fallbacks so that a
	# node granting what the hero already held would not be dead; DO's charter
	# removes the premise. Both cards moved into `SPEC_DRAFT_POOLS` and both
	# cells were re-authored.
	#
	# **`dv_bulwark` IS THE ONE TO WATCH AND IT IS UNTOUCHED WHERE IT MATTERS.**
	# CV ruled Bulwark of Fortitude's 5% party heal UNCONDITIONAL (CR §7), and
	# that ruling lives in the ABILITY'S text, in `Classes.pending_talent_ability`
	# — which DO did not open. The card moved by NAME only.
	# **BATCH FX — 6 CHECKS DELETED HERE, UNDER DG §2.** "the Zeal row-3 cell
	# hands out NOTHING", "the Bulwark capstone hands out NOTHING", the Bulwark
	# twin of "...so it carries no fallback either", and — below — "NO capstone
	# grants an ability any more" and the two "dv_apostle / dv_judgement grants
	# no ability" checks asked about cells and capstones of the Devout tree, and FX
	# deleted it; the one tree has no capstone row. What they asked is asked below
	# of EVERY cell of the one tree: whether any grants, and whether any carries a
	# collision fallback.
	# **BATCH HI — RE-POINTED FROM THE SHELF TO THE POOL.** "Drafts from the Devout"
	# read his SHELF (the pool key is `inquisitor`), which is where both cards are
	# authored; since GP a Cleric draws his class's one pool, and that pool is what
	# makes either card earnable.
	ok(Classes.draft_pool("cleric").has("Sacred Resolve"),
		"...while the card itself is drafted off the Cleric's one pool")
	ok(Classes.draft_pool("cleric").has("Bulwark of Fortitude"),
		"...while the card itself is drafted off the Cleric's one pool")
	var card: Ability = Classes.pending_talent_ability("Bulwark of Fortitude")
	# IJ §2: the heal is 5% of each hero's own maximum, which `{mhp:5}` (the caster's) did not say.
	ok(card != null and card.description.contains("heals each hero 5% of that\nhero's maximum health"),
		"CV'S RULING SURVIVES THE MOVE: the cast still heals every hero 5% at once")
	# CORRECTION TO THE BATCH BRIEF, reported rather than glossed: §5 calls this
	# "the first capstone in the game that grants an ability and therefore needs
	# a fallback at all". IT IS NOT — NINE capstones grant one (the list is
	# reported below), and eight of them predate this batch. What is true is
	# the half the brief gives as its reason: Holy's three granted none, so
	# dv_bulwark is the first CLERIC capstone to owe a fallback. Asserted
	# across every tree, which is how the miscount surfaced.
	# NOTE Classes.SPEC_IDS is keyed by CLASS, not by spec — Talents.LANE_TREES
	# is the one place that holds every tree by spec id.
	# THE MISCOUNT THIS LOOP FOUND IS WORTH KEEPING AND IS INVERTED, NOT CUT.
	# AW's brief called dv_bulwark "the first capstone in the game that grants
	# an ability"; the loop showed NINE did. **DO took all nine — and the other
	# thirteen granting nodes in rows 2, 3 and 4 that a capstone-only count
	# never sees.** The loop now asserts the population is EMPTY, over the whole
	# layer rather than over row 9, and prints the live figure beside it.
	# RE-POINTED (FX): the census DO inverted to ZERO "over the whole layer rather
	# than over row 9" is taken over the ONE tree — which IS the whole layer now,
	# every class's — together with the fallback half the per-cell checks asked.
	var granting_all: Array = []
	var arms := 0
	for t in _tree():
		if (t.get("payload", {}) as Dictionary).has("upgrade"):
			arms += 1
		if Talents.granted_name(t.get("payload", {})) == "":
			continue
		granting_all.append(String(t.get("id", "")))
	ok(arms == 0, "no cell of the one tree carries a collision fallback (%d of %d do)"
		% [arms, _tree().size()])
	ok(granting_all.is_empty(),
		"...and no node of the one tree grants an ability (%d do: %s)" % [
			granting_all.size(), ", ".join(granting_all)])
	_report.append("ability-granting talent nodes in the one tree: %d (DO's charter; FX)"
		% granting_all.size())


# ---------- §6 the rune audit ----------

func _rune_audit() -> void:
	var probe := BattleUnit.new()
	var spec_runes := ["warded_robes", "binding_oath", "burning_censer",
		"standing_vow"]
	for id in spec_runes:
		var cfg: Dictionary = Runes.config(id)
		# BATCH HC §1 — every spec rune is `class:<key>` now and `written_for` keeps
		# the lineage it was scoped to, so the Devout's four are Cleric runes written
		# for him (the code key is `inquisitor`, never `devout`).
		ok(String(cfg.get("scope", "")) == "class:cleric"
				and String(cfg.get("written_for", "")) == "inquisitor",
			"%s is a Cleric rune written for the Devout" % id)
		for field in Runes.build(id)["payload"].get("stat", {}):
			var f := String(field)
			# A live field is either a BattleUnit property or a cfg field the
			# spawn block consumes — max_hp_pct is the latter, which is why
			# `f in probe` alone is not the whole question.
			ok(f in probe or _cfg_consumed(f),
				"%s writes a LIVE field: %s" % [id, f])
			# JSON parses every number as a float and BattleUnit.setup() pushes
			# cfg straight into typed vars — the Batch AA trap. Every one of
			# these is an int except the max-HP scar.
			var v = Runes.build(id)["payload"]["stat"][f]
			ok(typeof(v) == TYPE_INT or f == "max_hp_pct",
				"%s: %s survived typing as an int (got %s)" % [id, f, typeof(v)])
	probe.free()
	# THE RE-POINTS, BY THEIR ADVERTISED NUMBERS. Every one of the four pays
	# exactly what it paid before AW and exactly what its text says — the units
	# moved, not the magnitudes.
	var wr: Dictionary = Runes.build("warded_robes")["payload"]["stat"]
	# BATCH EM RE-KEYED THE RUNE SIDE IN PLACE. The charter disconnects runes
	# from the talent trees, so each clause below writes `rune_X` instead of
	# the node's `X` and the read site sums the pair. **NOT ONE MAGNITUDE
	# MOVED** — the question these checks ask is the same one, of the field
	# the rune now owns.
	ok(int(wr.get("rune_blessed_barrier_ranks", 0)) == 4
		and int(wr.get("rune_warded_ranks", 0)) == 10,
		"the Warded Robes pays its advertised 4%% absorb-heal and +10%% armor (got %s)" % str(wr))
	var bo: Dictionary = Runes.build("binding_oath")["payload"]["stat"]
	# BATCH BH §2 RE-POINTED THE FIRST CLAUSE IN PLACE. The node stopped
	# leaving a remnant, so "a release leaves 1 stack standing" had no
	# equivalent value; the rune keeps the RELATIONSHIP (Faith that persists)
	# through the Devout's own meter instead. Its SECOND clause is byte-
	# untouched, which is what this check is really guarding.
	ok(int(bo.get("oath_opening", 0)) == 1 and int(bo.get("rune_faithful_step", 0)) == 5,
		"the Binding Oath opens with 1 Faith of his own and heals 5%% more (got %s)" % str(bo))
	var bc: Dictionary = Runes.build("burning_censer")["payload"]["stat"]
	ok(int(bc.get("rune_righteous_step", 0)) == 10
		and int(bc.get("rune_lifewell_ranks", 0)) == 20,
		"the Burning Censer reflects 10%% more and mends a fifth of it (got %s)" % str(bc))
	ok(float(bc.get("max_hp_pct", 0.0)) < 0.0,
		"...and it still carries a real cost (ES §3: the label went, the clause stayed)")
	var sv: Dictionary = Runes.build("standing_vow")["payload"]["stat"]
	ok(int(sv.get("rune_blessed_barrier_ranks", 0)) == 4
		and int(sv.get("rune_devoutness_ranks", 0)) == 5
		and int(sv.get("rune_pulse_ranks", 0)) == 2,
		"the Standing Vow pays 4%% / -5%% BD / 2%% a turn (got %s)" % str(sv))
	# A rune writing an int field whose name does not end "_ranks" MUST be in
	# STAT_INT_KEYS or JSON's float slides into a typed int var and the hero
	# fails to spawn — the AA trap, through the AW door.
	# BATCH BH §2: `fervor_step` left the list with the field; `oath_opening`
	# joined it, being the bare int the re-pointed rune now writes.
	for f2 in ["faithful_step", "righteous_step", "stalwart_step", "oath_opening"]:
		ok(Runes.STAT_INT_KEYS.has(f2),
			"%s is listed in Runes.STAT_INT_KEYS" % f2)
	# **BATCH FX — 8 CHECKS DELETED HERE, UNDER DG §2.** The walk of the eight
	# spec:inquisitor runes, "%s's lane tag names a live Devout lane", asked that a
	# rune's lane tag found a lane of the Devout tree, so it was not homeless in
	# the bot's build policy or the per-lane coverage test (the AS Honed Lance).
	# FX deleted the trees, the one tree has no lanes, and the per-lane build
	# policy went with them: a tag can name nothing live, and nothing in
	# `scripts/` reads a rune's `lane` (only `Runes.build` copies it onto the
	# instance). Three retired Devout runes still carry one (Bulwark, Faith, Zeal)
	# — inert data, reported rather than touched.
	# THE THREE CLERIC CLASS-WIDE RUNES TOUCH NO DEVOUT COUNTER.
	# RE-POINTED (FX): the Devout counters are the FIELDS the retired Devout tree
	# wrote, so the set is `DEVOUT_COUNTERS` rather than a walk of a tree that no
	# longer holds them. (The one tree's own fields are general stats — `speed`,
	# which the Martyr rune writes, among them — and a rune sharing unit math is
	# not talent-keyed: EM's UNIT_MATH.)
	for id3 in ["zealotry", "martyr", "binding_souls"]:
		var cfg3: Dictionary = Runes.config(id3)
		ok(String(cfg3.get("scope", "")) == "class:cleric", "%s is class-wide" % id3)
		for f5 in cfg3["payload"].get("stat", {}):
			ok(not DEVOUT_COUNTERS.has(String(f5)),
				"%s must not write the Devout tree counter %s" % [id3, f5])
	# A RUNE WHOSE NODE IS GONE KEEPS ITS READ SITE AND IS FLAGGED, never
	# silently deleted. AW retires no Devout node, so there is nothing to
	# vault — asserted so a later batch that DOES retire one has to say so.
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	# BATCH BH §2: `oath_ranks` -> `oath_opening`, the field the rune writes now.
	for still_live in ["blessed_barrier_ranks", "warded_ranks", "oath_opening",
			"faithful_step", "righteous_step", "lifewell_ranks",
			"devoutness_ranks", "pulse_ranks"]:
		ok(bsrc.contains(still_live),
			"every rune-written Devout counter still has a live read site: %s" % still_live)


# ---------- §7 the bot ----------

func _bot_policy_source() -> void:
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	# The ground is the Faith engine now, so the old "3+ foes" mitigation gate
	# is gone and it comes BEFORE the shield in the policy.
	var ground_at := bsrc.find("var ground_ab := _find_ability(u, \"Consecrated Ground\")")
	var shield_at := bsrc.find("var shield_ab := _find_ability(u, \"Divine Shield\")")
	ok(ground_at > 0 and shield_at > ground_at,
		"the bot lays Consecrated Ground BEFORE it considers Divine Shield")
	ok(not bsrc.contains("and u.ability_ready(ground_ab) and foes.size() >= 3"),
		"...and no longer waits for three foes to do it")
	# The shield aims at whoever is drawing fire, falling back to lowest health.
	ok(bsrc.contains("var shield_t := _likeliest_target(allies)"),
		"the bot aims Divine Shield at the likeliest target")
	ok(bsrc.contains("shield_t = weakest_ally"),
		"...falling back to lowest health when nothing is drawing fire")
	ok(bsrc.count("func _likeliest_target") == 1,
		"the likeliest-target question has exactly one answer")
	# Blessing of Zeal onto a shield-holder is the Batch K fix and STAYS.
	ok(bsrc.contains("if zh.has_status(\"barrier\") \\"),
		"the bot still sends Blessing of Zeal to a shield-holder")


# ---------- §9 the Holy rename ----------

func _holy_rename() -> void:
	# **BATCH FX — 4 CHECKS DELETED HERE, UNDER DG §2.** "hl_beacon is renamed
	# Hour of Need", "...and still writes holy_vigil_pct = 15", "the Warden's
	# Shared Vigil keeps its name" (wd_fortress) and "...and exactly one is called
	# Hour of Need" asked about two nodes of two deleted trees — the Holy's and the
	# Warden's — and FX deleted both. The COUNTER half of the question stands and
	# is asked below: the read site and its threshold are untouched, and
	# `test_batch_av` drives the retired payload through them live.
	# THE COUNTER AND EVERY READ SITE STAY EXACTLY AS THEY ARE — this is a
	# label only, and a rename that moved a counter would be a silent re-tune.
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(bsrc.contains("0.01 * hv_c.holy_vigil_pct"),
		"...against an untouched read site")
	ok(bsrc.contains("const HOLY_VIGIL_AT := 0.30"),
		"...and an untouched threshold")
	# And the collision is gone: no two nodes in the game share a name across
	# the Cleric and Warrior trees by accident again.
	# RE-POINTED (FX): the collision the two name counts guarded — two nodes
	# sharing one name — is asked of the ONE tree, every name at once. It is
	# every node in the game now.
	var names := {}
	for t in _tree():
		var nm := String(t.get("name", ""))
		names[nm] = int(names.get(nm, 0)) + 1
	var twice: Array = []
	for nm in names:
		if int(names[nm]) > 1:
			twice.append(nm)
	ok(twice.is_empty() and names.size() == _tree().size(),
		"no two nodes of the one tree share a name (%d names over %d nodes; twice: %s)"
			% [names.size(), _tree().size(), str(twice)])


# ---------- negative controls, at the source ----------

# The three that would fail SILENTLY. A growth reading CURRENT looks like a
# working node until a long fight; a sync that forgets the subtraction looks
# like a working battle until the map card shows the swollen bar; a drip that
# still needs Fervor looks exactly like a spec whose party-wide source is
# simply not very good.
func _negative_control_source() -> void:
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var rsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/run_sim.gd")
	# RE-POINTED BY BATCH AY, with the reason in the file: §9 put the
	# percentage in a local (`pct`) so a no-consume release can halve it, so
	# the literal expression moved. THE QUESTION IS UNCHANGED — the growth
	# must read the CAPTURED BASE and never the current maximum.
	ok(bsrc.contains("devout.conviction_base_hp * pct"),
		"NEGATIVE CONTROL: the growth reads the captured BASE, not max_hp")
	ok(not bsrc.contains("devout.max_hp * CONVICTION_GROWTH_PCT"),
		"NEGATIVE CONTROL: no path multiplies the CURRENT maximum")
	ok(not bsrc.contains("devout.max_hp * pct"),
		"NEGATIVE CONTROL: ...and the halved path does not either")
	# RE-POINTED BY BATCH BJ §1, with the reason here: the two victory-sync
	# copies (battle.gd's and RunSim's) were deduplicated into ONE
	# implementation, BattleUnit.sync_victory_state. THE QUESTION IS
	# UNCHANGED — the growth must come off the saved maximum — but there is
	# only one site to ask it of now, plus the requirement that BOTH old
	# callers still route through it.
	var usrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	ok(usrc.contains("- conviction_hp_gained"),
		"NEGATIVE CONTROL: the shared victory sync subtracts the growth")
	ok(bsrc.contains("heroes[i].sync_victory_state(Run.party[i])"),
		"NEGATIVE CONTROL: battle.gd's victory branch calls the shared sync")
	ok(rsrc.contains("battle.heroes[i].sync_victory_state(run.party[i])"),
		"NEGATIVE CONTROL: RunSim's victory path calls the same shared sync")
	# The sync must keep subtracting Tenacity's own battle-long gain as well.
	# CORRECTION TO THE BATCH BRIEF, recorded not glossed: it describes
	# Tenacity's growth as PERMANENT. It is not — tenacity_hp_gained has been
	# excluded from the save sync since Batch W, exactly like this one. The two
	# fields still must not be merged, for a better reason: Unkillable's mend
	# reads `max_hp - tenacity_hp_gained` as "the pool he brought into the
	# battle" and must mean TENACITY'S growth alone.
	ok(usrc.contains("max_hp - tenacity_hp_gained"),
		"Tenacity's battle-long gain is still subtracted at the shared sync")
	ok(bsrc.contains("- strike_target.tenacity_hp_gained"),
		"...and Unkillable still reads tenacity_hp_gained alone (why they stay separate)")
	ok(bsrc.count("devout.conviction_hp_gained += step") == 1
		and not bsrc.contains("heroes[i].conviction_hp_gained"),
		"conviction_hp_gained has exactly one writer in battle.gd; the read moved to the shared sync")
	# The drip must not be gated on the node.
	# BATCH BH §2 STRENGTHENED THIS RATHER THAN RE-POINTING IT. AW's question
	# was "the drip is not GATED on Fervor"; the drip is not touched by Fervor
	# at all now, so the check asserts the stronger thing — the flat 1.
	# RE-POINTED AT BATCH DF, AND STRENGTHENED RATHER THAN FOLLOWED. DA §1 gave
	# the drip a NAMED constant, so the literal `1` left the call site — but the
	# question is "a flat 1", not "however battle.gd spells it". Both halves are
	# asserted: the call goes through the constant, AND the constant is 1. The
	# LIVE checks above measure the same thing through a real turn.
	ok(bsrc.contains("_gain_faith(u, FAITH_PER_GROUND_TURN, \"ground\")")
		and bsrc.contains("const FAITH_PER_GROUND_TURN := 1")
		and not bsrc.contains("devout.fervor_step"),
		"NEGATIVE CONTROL: the ground's Faith drip is a flat 1, un-gated and un-deepened")


# ---------- live: §1 the growth is LINEAR ON BASE ----------

func _live_growth() -> void:
	var scene := await _spawn({})
	var dv := _hero(scene, 2)
	var ally := _hero(scene, 0)
	ok(dv != null and dv.has_engine("conviction"), "slot 2 is the Devout")
	# A BIG base, deliberately: at 100 max HP a 3% step rounds to 3 whether the
	# clause is linear or compounding for the first several releases, so a
	# small hero cannot tell the two apart. At 1000 they diverge immediately.
	dv.max_hp = 1000
	dv.hp = 1000
	dv.conviction_hp_gained = 0
	dv.conviction_base_hp = 0
	for i in 10:
		ally.faith_stacks = 0
		scene._gain_faith(ally, _release_gain(scene), "absorb")
	ok(dv.conviction_base_hp == 1000,
		"the base is captured once, at the first release (got %d)" % dv.conviction_base_hp)
	ok(dv.max_hp == 1300,
		"TEN releases raise his maximum by 10 x 3%% of BASE = 300 (got %d)" % (dv.max_hp - 1000))
	ok(dv.conviction_hp_gained == 300,
		"...and the leak guard accumulated every point (got %d)" % dv.conviction_hp_gained)
	# 1.03^10 x 1000 = 1343.9. THE WHOLE POINT OF "3% OF BASE": the loop still
	# compounds THROUGH THE KIT, but the clause must never compound against
	# itself, because Apostle turns releases into a stream.
	ok(dv.max_hp < 1340,
		"NEGATIVE CONTROL: the growth is LINEAR — a compounding 1.03^10 would read 1344 (got %d)" % dv.max_hp)
	_report.append("Conviction growth: 10 releases, base 1000 -> max %d (linear 1300, compounding 1344)" % dv.max_hp)
	await _kill(scene)


# ---------- live: §1 it HEALS him for the amount ----------

func _live_growth_heals() -> void:
	var scene := await _spawn({})
	var dv := _hero(scene, 2)
	var ally := _hero(scene, 0)
	dv.max_hp = 1000
	dv.hp = 1000
	dv.conviction_hp_gained = 0
	dv.conviction_base_hp = 0
	# The release heals the ALLY, so the Devout's own health can only move
	# because of the growth clause — the point being that the dividend arrives
	# as USABLE health rather than as an empty bar.
	ally.faith_stacks = 0
	scene._gain_faith(ally, _release_gain(scene), "absorb")
	ok(dv.max_hp == 1030, "one release: maximum 1000 -> %d" % dv.max_hp)
	ok(dv.hp == dv.max_hp,
		"...and he is healed for the amount granted, so the new bar is FULL (%d/%d)" % [dv.hp, dv.max_hp])
	# And from a wounded start the heal lands rather than the ceiling merely
	# moving — an empty 30 HP would read as a working clause on a full bar.
	dv.hp = 500
	ally.faith_stacks = 0
	scene._gain_faith(ally, _release_gain(scene), "absorb")
	ok(dv.max_hp == 1060, "a second release: maximum -> %d" % dv.max_hp)
	ok(dv.hp >= 530,
		"...and a wounded Devout genuinely gains the health (500 -> %d)" % dv.hp)
	_report.append("growth heal from wounded: 500 -> %d against a step of 30" % dv.hp)
	await _kill(scene)


# ---------- live: §1 the Apostle row, which is the one that matters ----------

func _live_apostle_stream() -> void:
	# RE-POINTED TWICE, AND THE SECOND TIME THE STREAM ITSELF WENT AWAY.
	# AW wrote this against an Apostle that stopped releases consuming stacks,
	# so every further Faith gain re-triggered one; AY §9 halved what those
	# free re-triggers paid; BATCH BG §2 MOVED THE CAPSTONE OFF THE RELEASE
	# AXIS ENTIRELY. Nothing parks an ally at five any more, so the stream is
	# not a thing the game can produce and the row it fed cannot be re-measured.
	#
	# What survives is the QUESTION this check was really asking — how much
	# maximum health a long fight's worth of releases lends the Devout — and
	# it is now asked of the shape the game actually has: thirteen releases,
	# each one rebuilt from zero, each one consuming its stacks and paying the
	# full 3%. The old number (13 x 15 on a 1000 base) is what it read while
	# Apostle multiplied frequency; the new one is 13 x 30, and BG's own suite
	# holds the negative control that the park is gone.
	# FX: dv_apostle is inlined from `RETIRED` — the exact payload it carried.
	var scene := await _spawn({"dv_apostle": 1})
	var dv := _hero(scene, 2)
	var ally := _hero(scene, 0)
	ok(dv.apostle == 1, "Apostle is learned")
	dv.max_hp = 1000
	dv.hp = 1000
	dv.conviction_hp_gained = 0
	dv.conviction_base_hp = 0
	ally.faith_stacks = 0
	scene._gain_faith(ally, _release_gain(scene), "absorb")
	ok(ally.faith_stacks == 0,
		"Batch BG: a release under Apostle consumes the stacks like any other")
	# Twelve further releases, i.e. a long fight's worth of absorbs — but each
	# one now costs five gains rather than one, which IS the repair.
	for i in 12:
		scene._gain_faith(ally, _release_gain(scene), "absorb")
	ok(ally.faith_stacks == 0, "...and each of them resets him again")
	ok(dv.max_hp == 1000 + 13 * 30,
		"13 releases = +39%% of base at the full step (got +%d%%)" % (
			(dv.max_hp - 1000) * 100 / 1000))
	_report.append("APOSTLE ROW (AW's number, re-pointed by BG): 13 releases in one fight = max_hp 1000 -> %d, +%d%% — and under BG each one costs a threshold's worth of Faith (%d), not one gain" % [
		dv.max_hp, (dv.max_hp - 1000) * 100 / 1000, _release_gain(scene)])
	await _kill(scene)


# ---------- live: §1 THE LANDMINE — max_hp must not leave the battle ----------

func _live_victory_sync() -> void:
	var scene := await _spawn({})
	var dv := _hero(scene, 2)
	var warrior := _hero(scene, 0)
	var run := root.get_node("/root/Run")
	var before_max: int = int(run.party[2]["max_hp"])
	var w_before_max: int = int(run.party[0]["max_hp"])
	ok(dv.max_hp == before_max,
		"the Devout spawns at his saved maximum (%d)" % before_max)
	# Grow him hard, and give the WARRIOR a Tenacity gain in the same battle —
	# the two loans are handled at one site and a merge would show up here.
	for i in 6:
		warrior.faith_stacks = 0
		scene._gain_faith(warrior, _release_gain(scene), "absorb")
	warrior.max_hp += 45
	warrior.tenacity_hp_gained += 45
	var grown: int = dv.max_hp
	ok(grown > before_max,
		"he really is bigger inside the fight (%d -> %d)" % [before_max, grown])
	# Wound him, so the hp clamp has something to bite on.
	dv.hp = dv.max_hp
	# Clear the field and let the NORMAL victory branch run — no special path.
	for e in scene.get("enemies"):
		e.hp = 0
		e._die()
	await scene._check_end()
	for _i in 4:
		await process_frame
	ok(int(run.party[2]["max_hp"]) == before_max,
		"MAX_HP RETURNS TO ITS PRE-BATTLE VALUE on the party member (%d -> %d, was %d in the fight)" % [
			before_max, int(run.party[2]["max_hp"]), grown])
	ok(int(run.party[2]["hp"]) <= int(run.party[2]["max_hp"]),
		"...with hp clamped under the restored maximum (%d/%d)" % [
			int(run.party[2]["hp"]), int(run.party[2]["max_hp"])])
	ok(int(run.party[0]["max_hp"]) == w_before_max,
		"Tenacity's battle-long gain is handled the same way at the same site (%d)" % int(run.party[0]["max_hp"]))
	_report.append("victory sync: Devout %d in-fight -> %d saved (pre-battle %d)" % [
		grown, int(run.party[2]["max_hp"]), before_max])
	await _kill(scene)


# ---------- live: §2 the ground is a Faith source with NO node ----------

func _live_ground_drip() -> void:
	# WITH FERVOR UNLEARNED. This is the whole of §2: Faith had one real source
	# on a 2-turn cooldown, so a passive promising a party-wide system
	# delivered to one ally at a time.
	var bare := await _spawn({})
	var dv := _hero(bare, 2)
	var ally := _hero(bare, 0)
	ok(dv.fervor == 0, "Fervor is NOT learned")
	ally.faith_stacks = 0
	# NO GROUND, NO FAITH — the gate has to be real or the next check is
	# measuring nothing.
	ally.remove_status("cons_ground")
	bare._ground_faith_tick(ally)
	ok(ally.faith_stacks == 0, "without the ground there is no drip at all")
	# THE REAL CLAUSE, driven the way a turn drives it.
	bare._apply_status(ally, "cons_ground", 3)
	bare._ground_faith_tick(ally)
	ok(ally.faith_stacks == 1,
		"the holy ground grants 1 Faith per ally per turn with NO node (got %d)" % ally.faith_stacks)
	bare._ground_faith_tick(ally)
	ok(ally.faith_stacks == 2, "...and again on the next turn (got %d)" % ally.faith_stacks)
	# It is one clause in one place, and the turn-start block calls it.
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(bsrc.count("func _ground_faith_tick") == 1
		and bsrc.count("_ground_faith_tick(u)") == 1,
		"the drip has one implementation and one caller")
	# RE-POINTED AT BATCH DF, AND STRENGTHENED RATHER THAN FOLLOWED. DA §1 gave
	# the drip a NAMED constant, so the literal `1` left the call site — but the
	# question is "a flat 1", not "however battle.gd spells it". Both halves are
	# asserted: the call goes through the constant, AND the constant is 1. The
	# LIVE checks above measure the same thing through a real turn.
	ok(bsrc.contains("_gain_faith(u, FAITH_PER_GROUND_TURN, \"ground\")")
		and bsrc.contains("const FAITH_PER_GROUND_TURN := 1"),
		"...and it is a flat 1, which is the whole of AW §2's base kit")
	await _kill(bare)
	# BATCH BH §2 RE-POINTED THE SECOND HALF OF THIS CHECK, and INVERTED it
	# rather than deleting it — which is the point. AW asked "does the node
	# DEEPEN the drip"; a deeper drip is a release-frequency multiplier, and
	# taking that off this lane is BH §2's whole subject. So the question the
	# check asks now is the opposite one, and it is the negative control that
	# would catch the node being put back: does Fervor leave the drip ALONE?
	# FX: dv_fervor is inlined from `RETIRED` — the exact payload it carried.
	var deep := await _spawn({"dv_fervor": 1})
	var dv2 := _hero(deep, 2)
	var ally2 := _hero(deep, 0)
	ok(dv2.fervor == 1, "Fervor is stamped as a gate on the HELD half")
	ally2.faith_stacks = 0
	deep._apply_status(ally2, "cons_ground", 3)
	deep._ground_faith_tick(ally2)
	ok(ally2.faith_stacks == 1,
		"...and with the node the drip is STILL 1 (got %d)" % ally2.faith_stacks)
	await _kill(deep)


# ---------- live: §5 both fallbacks, in BOTH acquisition orders ----------

func _live_fallbacks() -> void:
	# The node GRANTS when the ability was not already in hand.
	# BATCH DO: buying the cells hands out nothing, so a build with no earned
	# cards holds neither ability. That is the charter working.
	# RE-POINTED (FX): both spawns learned dv_resolve and dv_bulwark, two cells FX
	# deleted. The question — does buying the talents hand the card out, or write
	# the fallback counters — is asked of a Devout wearing EVERY cell of the one
	# tree, none of which grants, so nothing can collide.
	var granted := await _spawn(_all_cells())
	var dv := _hero(granted, 2)
	ok(_find(dv, "Sacred Resolve") == null,
		"wearing every cell of the one tree grants no Sacred Resolve (DO; FX)")
	ok(_find(dv, "Bulwark of Fortitude") == null, "...nor Bulwark of Fortitude (DO; FX)")
	ok(dv.resolve_extra_turns == 0 and dv.bulwark_extra_turns == 0,
		"...and neither counter is written, because nothing can collide")
	await _kill(granted)
	# EARNED FIRST, then the node: it upgrades instead of granting. Earned
	# picks go on BEFORE the tree at both kit-assembly sites (the AH ordering
	# fix), which is what makes cfg["abilities"] the honest question.
	var owned := await _spawn(_all_cells(),
		{"bm_abilities": ["Sacred Resolve", "Bulwark of Fortitude"]})
	var dv2 := _hero(owned, 2)
	# BATCH DO: both counters are READ-ONLY-ZERO — an `upgrade` arm fires only
	# on a grant collision, and no talent grants. Their read sites in
	# `battle.gd` are still live (and both names are in `runes.gd`'s coercion
	# list against the day a rune writes them), so the branches are DRIVEN from
	# here rather than left unreachable and unproved.
	ok(dv2.resolve_extra_turns == 0,
		"`resolve_extra_turns` is read-only-zero — nothing grants (got %d)" % dv2.resolve_extra_turns)
	ok(dv2.bulwark_extra_turns == 0,
		"`bulwark_extra_turns` is read-only-zero — nothing grants (got %d)" % dv2.bulwark_extra_turns)
	dv2.resolve_extra_turns = 2
	dv2.bulwark_extra_turns = 1
	var res_count := 0
	for ab in dv2.abilities:
		if ab.display_name == "Sacred Resolve":
			res_count += 1
	ok(res_count == 1, "...and nothing was double-granted (got %d copies)" % res_count)
	# LIVE: the split really lasts 5 turns, not 3.
	var resolve := _find(dv2, "Sacred Resolve")
	ok(resolve != null, "Sacred Resolve is in hand")
	if resolve != null:
		var mark := _hero(owned, 0)
		mark.remove_status("unity")
		await owned._resolve_special(dv2, resolve, dv2, "good", 1.0)
		var st: Dictionary = mark.get_status("unity")
		ok(not st.is_empty() and int(st.get("turns", 0)) >= 5,
			"...and the party's souls stay bound 5 turns (got %s)" % st.get("turns", 0))
	var bulwark := _find(dv2, "Bulwark of Fortitude")
	if bulwark != null:
		var mark2 := _hero(owned, 1)
		mark2.remove_status("bulwark")
		await owned._resolve_special(dv2, bulwark, dv2, "good", 1.0)
		var st2: Dictionary = mark2.get_status("bulwark")
		ok(not st2.is_empty() and int(st2.get("turns", 0)) >= 4,
			"...and the Bulwark holds 4 turns (got %s)" % st2.get("turns", 0))
	await _kill(owned)


# ---------- live: §4 the pair a player now holds BOTH of ----------

func _live_bastion_and_stalwart() -> void:
	# MEASURE THE COMBINATION, because it is legal now and it is large: a
	# shield absorbing 55% of his maximum, on no cooldown.
	# BATCH CQ §3 — 55 SINCE CN §3'S FOLD: Divine Shield's base went 30% -> 35%
	# (the perfect's share, folded in) and Stalwart still adds its 20 points.
	# FX: dv_stalwart and dv_bastion are inlined from `RETIRED` — the exact
	# payloads they carried, worn together as the pair always could be.
	var scene := await _spawn({"dv_stalwart": 1, "dv_bastion": 1})
	var dv := _hero(scene, 2)
	var ally := _hero(scene, 0)
	ok(dv.stalwart_step == 20, "Stalwart is stamped as the +20-point increase")
	var shield_ab := _find(dv, "Divine Shield")
	ok(shield_ab != null, "Divine Shield is in hand")
	if shield_ab != null:
		ok(shield_ab.cooldown == 0,
			"Bastion leaves Divine Shield with NO cooldown (got %d)" % shield_ab.cooldown)
		ally.remove_status("barrier")
		# aegis is unlearned here, so no echo can muddy the reading.
		await scene._resolve_special(dv, shield_ab, ally, "good", 1.0)
		var st: Dictionary = ally.get_status("barrier")
		ok(not st.is_empty(), "the shield lands")
		if not st.is_empty():
			var pow_got := int(st.get("power", 0))
			var want := int(round(dv.max_hp * 0.55))
			ok(abs(pow_got - want) <= 1,
				"...absorbing 55%% of his maximum (want %d, got %d)" % [want, pow_got])
			_report.append("STALWART + BASTION, now legal together: %d absorb (55%% of %d max) on a 0-turn cooldown" % [
				pow_got, dv.max_hp])
		# And the absorb feeds Faith — the reason the pair is an engine.
		ally.faith_stacks = 0
		ally.take_hit(20, 0)
		ok(ally.faith_stacks >= 1,
			"...and the absorb builds Faith (got %d)" % ally.faith_stacks)
	await _kill(scene)
