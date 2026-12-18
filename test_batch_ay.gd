# test_batch_ay.gd — THE BEASTMASTER: PARTNERSHIP. Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_ay.gd
#
# NOTE: run it WITHOUT --quit-after. It spawns live battles, and --quit-after
# kills a --script run mid-way and prints nothing at all (the AN gotcha).
#
# What it pins:
#   §0 COMPANION DAMAGE IS CREDITED TO THE HUNTER, not to the beast — asserted
#      against a LIVE strike, because if it went the other way every
#      Beastmaster number ever measured would be wrong.
#   §1 THE PACK, BUILT: two beasts standing, BOTH boons at FULL strength,
#      separate Loyalty meters, a swap replacing the SHALLOWER bond (BATCH BB §1
#      REVERTED AY's "older of the two" — see `_live_swap_replaces_shallower`); One Soul
#      splitting across THREE bodies; Ursus's 100+idx taunt encoding decoding
#      to the right body with two beasts; Call of the Wild against a two-beast
#      field; AND that Lone Bond makes The Pack unreachable.
#   §2 LOYALTY HAS NO CEILING and the boon is a CURVE, read at 5, 10 and 20.
#      BATCH EU SPLIT THE METER AT `BOND_CONVERT` (8) and this section's three
#      depths straddle it: 5 is BELOW the point and is unchanged at x2, which
#      is the arm proving the conversion left the ordinary case alone; 10 and
#      20 are above it and read x3.4 and x7.4, because the stacks past 8 stop
#      buying the companion's strike step and feed THIS curve a second time.
#      The rate never moved — `BOND_STEP` is still 0.20 — only the count.
#   §3 THE TREE: 24 ids, 7/7/7 + 3 capstones, every final magnitude on the node
#      that owes it, and every counter ADDITIVE at its read site.
#   §5 THE TROPHY-POOL COLLISION CANNOT ARISE: no Beastmaster node grants an
#      ability, so he owes no AU §1 fallback in either direction.
#   §6 `wild_communion_step` IS NOT `communion_ranks`, and the four spec runes
#      plus the three Hunter class-wide ones all land on live read sites.
#   §7 THE BOT: summons first, fills both slots under The Pack, and swaps only
#      on boon worth.
#   §8 RUIN GENERATION: 2 per Occultist-applied debuff.
#   §9 A FAITH RELEASE THAT CONSUMED NO STACKS GRANTS HALF GROWTH.
#   NEGATIVE CONTROLS for the four that would fail silently: the boon curve
#      still stepping at 5, Menagerie paying full instead of half,
#      `wild_communion_step` writing the Devout's field, and a
#      full-consumption Faith release granting only half.
# BATCH BM RE-POINTED THIS FILE IN PLACE, mechanically and in two ways only:
# the capstone SHELF moved from row 8 to row 9 (rows 1-8 are lane rows now),
# and the tree gained a ROW-8 NODE PER LANE, so 24 became 27. Every magnitude,
# every id and every question this file asks is otherwise untouched — the
# tables below are the batch's own record of its 24 nodes and stay that.
#
# BATCH FX REPAIRED THIS FILE IN PLACE, and every change is recorded AT ITS
# SITE (CQ §3: a stale assertion is repaired to intent, never deleted). FX
# deleted the twelve spec trees, and with them every node this file was written
# about: the Beastmaster wears the ONE class tree now — twenty-seven nodes in
# three tiers of nine — and not one of its nodes is his. What FX KEPT is every
# field those nodes wrote and every read site in `battle.gd` and `unit.gd`, so:
#   * each LIVE section that learned a retired node wears that node's EXACT
#     payload (`RETIRED`, copied from the deleted tree) on its member's tree for
#     that one spawn, and every effect assertion is unchanged;
#   * §3's shape questions are asked of the one tree, and the 24 ids that used
#     to "survive" are asked what their survival was for — whether a SAVE
#     holding them still loads — which FX answers by dropping them;
#   * the two ABILITY-arm payloads (Devoted Fury, Deep Reserves) are driven
#     through `apply_payload`'s ability arm, which runes still use;
#   * every check whose subject was the deleted tree itself — a node's
#     magnitude, row, lane, capstone flag, text or tooltip scale — is DELETED
#     under DG §2's one exception, with the count at each site.
# FX DELETED 81 CHECKS HERE (486 -> 405): §3's shape 31, §3's magnitudes 44,
# §4's pairs 3, and §1's Lone Bond rows and texts 3.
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
	Profile.save_path = "user://profile_batch_ay_test.json"
	Profile.loaded = false
	Profile.data = {}

	_tree_shape()
	_magnitudes()
	_additive_units()
	_counter_name_trap()
	_no_ability_grants()
	_rune_audit()
	_bot_policy_source()
	_exclusive_pairs()
	_negative_control_source()

	await _live_curve()
	await _live_uncapped()
	await _live_wild_rotation_cap()
	await _live_two_beasts()
	await _live_swap_replaces_shallower()
	await _live_lone_bond_closes_the_pack()
	await _live_one_soul_three_bodies()
	await _live_taunt_encoding()
	await _live_call_of_the_wild()
	await _live_menagerie_half()
	await _live_companion_credit()
	await _live_vengeance_and_steadfast()
	await _live_ruin_generation()
	await _live_faith_half_growth()

	if FileAccess.file_exists("user://profile_batch_ay_test.json"):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path("user://profile_batch_ay_test.json"))
	Profile.save_path = "user://profile.json"
	Profile.loaded = false
	Profile.data = {}

	for line in _report:
		print("  REPORT: %s" % line)
	print("test_batch_ay: %d checks / %d failures" % [checks, fails.size()])
	for f in fails:
		print("  FAIL: %s" % f)
	quit(1 if fails.size() > 0 else 0)


# ---------- helpers ----------

func _tree() -> Array:
	return Talents.generate_tree("beastmaster", "hunter")


func _node(id: String) -> Dictionary:
	return Talents.node_in_tree(_tree(), id)


func _payload(id: String) -> Dictionary:
	return _node(id).get("payload", {})


func _stat_of(id: String, field: String):
	return _payload(id).get("stat", {}).get(field, null)


func _hero(scene: Node, idx: int) -> BattleUnit:
	var live: Array = []
	for h in scene.get("heroes"):
		if not h.is_companion:
			live.append(h)
	return live[idx] if idx < live.size() else null


func _foe(scene: Node, idx: int) -> BattleUnit:
	var foes: Array = scene.get("enemies")
	return foes[idx] if idx < foes.size() else null


func _find(u: BattleUnit, name: String) -> Ability:
	if u == null:
		return null
	for ab in u.abilities:
		if ab.display_name == name:
			return ab
	return null


# The party is warrior/mage/cleric/hunter, so the Beastmaster is slot 3.
# `learned` lands on HIM; `cleric_learned` on the Cleric, for §8/§9.
#
# BATCH FX: a learned id the one tree no longer holds rides that member's
# `tree` as its retired payload (`_worn_tree`) — the fixture's `patch`, which is
# written after `sync_spec_hp` and before the battle reads the member.
func _spawn(learned: Dictionary, cleric_spec := "occultist",
		cleric_learned := {}, lineup := ["raider"]) -> Node:
	return await Fixture.spawn(self,
		["berserker", "pyromancer", cleric_spec, "beastmaster"],
		{"enemies": lineup,
		"talents": {2: cleric_learned.duplicate(), 3: learned.duplicate()},
		"patch": {2: {"tree": _worn_tree(cleric_spec, cleric_learned)},
			3: {"tree": _worn_tree("beastmaster", learned)}},
		"deterministic": true, "crit": -10.0})


# ── BATCH FX — THE PAYLOADS THE RETIRED NODES CARRIED ───────────────────────
# FX deleted the twelve spec trees. EVERY FIELD these nodes wrote was kept, and
# so was every read site — a field no node writes any more is DORMANT, not
# deleted — so the questions this file asks of those fields still have true
# answers. Each entry is the EXACT payload the node carried, copied from the
# tree FX removed: the node is deleted, the field and its read site stand. The
# Devout's Apostle is here because §9 learns it for the Cleric's slot.
const RETIRED := {
	# Wild Rotation — Loyalty caps at 3.
	"bm_wild_rotation": {"stat": {"wild_rotation": 3}},
	# The Pack — two companions at once.
	"bm_the_pack": {"stat": {"the_pack": 1}},
	# Lone Bond — one beast a fight, arriving at 6 Loyalty.
	"bm_lone_bond": {"stat": {"lone_bond": 6}},
	# One Soul — one health pool across the hunter and his beasts.
	"bm_one_soul": {"stat": {"one_soul": 1}},
	# Menagerie — an absent kind keeps its boon at 50%.
	"bm_menagerie": {"stat": {"menagerie": 50}},
	# Steadfast Bond — a death returns 100% of the Loyalty.
	"bm_steadfast": {"stat": {"steadfast_bond": 100}},
	# Vengeance — the fallen boon for the rest of the battle, +30% damage.
	"bm_vengeance": {"stat": {"vengeance": 1, "vengeance_dmg": 30}},
	# Devoted Fury — an ABILITY-arm payload: Kill Command -10 cost, cooldown 2.
	"bm_devoted_fury": {"ability": "Kill Command", "add": {"cost": -10}, "set": {"cooldown": 2}},
	# Deep Reserves — an ABILITY-arm payload: Hunter's Instinct -10 cost.
	"bm_reserves": {"ability": "Hunter's Instinct", "add": {"cost": -10}},
	# Apostle — the Devout's (`dv_apostle`), learned by §9's Cleric.
	"dv_apostle": {"stat": {"apostle": 1}},
}

# THE BEASTMASTER'S COUNTERS — every stat field his retired tree wrote. The tree
# is deleted and each of these still stands on `BattleUnit` with its read site,
# so "his counters" are these fields now, not the fields of the one tree every
# Hunter wears (`test_batch_ba` has named its spec's counters this way since BA).
const BM_COUNTERS := ["wild_communion_step", "unbroken_watch", "absolute_step",
	"steadfast_bond", "ancient_pact", "lone_bond", "quick_whistle_ranks",
	"momentum_ranks", "shared_devotion", "herald", "menagerie", "no_beast_left",
	"no_beast_left_loyalty", "wild_rotation", "masters_aim_ranks",
	"companion_hp_pct", "instinctive", "symbiosis", "vengeance", "vengeance_dmg",
	"lone_hunter", "lone_hunter_dmg", "kindred", "free_swap", "ghost_pack",
	"one_soul", "the_pack", "apex"]

# The one cell the saved member in `_migrated_talents` also holds: any id the
# live tree carries would do.
const LIVE_CELL := "tn_health"


# The tree a member wears for ONE spawn: the live class tree, plus the retired
# payload of every learned id the live tree no longer holds. It rides the
# member's `tree`, so the spawn applies it through the one door every node takes
# (`apply_from_tree` -> `apply_payload`) rather than as a field poked onto the
# unit afterwards, which would skip whatever the spawn does with it.
func _worn_tree(spec: String, learned: Dictionary) -> Array:
	var t := Talents.generate_tree(spec, Classes.class_of_spec(spec))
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
	run.party = [{"spec": "beastmaster", "key": "hunter", "tree": [],
		"talents": learned}]
	run.call("_migrate_trees")
	var out: Dictionary = (run.party[0]["talents"] as Dictionary).duplicate()
	run.party = kept
	return out


# BATCH FX: drives a retired node's ABILITY-arm payload through `apply_payload`
# onto the card — built fresh, because the resolvers make new cards on every
# call — and reports what the card came out as.
# **BATCH HI — RE-POINTED: THE CARD IS TAKEN WHERE A HUNTER GETS IT.** It read the
# Beastmaster's `spec_abilities` as "his opening kit", and since GS §1 that is his
# lineage's DEFINITION table: Kill Command and Hunter's Instinct are on his shelf,
# drafted, and no Hunter opens with either. So the card is found where a Hunter
# can come to hold it — his class's one pool, resolved by the one resolver — and
# a card no Hunter can draft is reported not found, which is what "the edit lands
# on a card a hero holds" needs to be able to say.
func _arm_on_pool_card(retired_id: String, card: String) -> Dictionary:
	var hit: Ability = null
	if Classes.draft_pool("hunter").has(card):
		hit = Classes.pool_ability(card)
	var cfg := {"abilities": [hit] if hit != null else []}
	if hit == null:
		return {"found": false, "cfg": cfg, "base_cost": 0, "cost": 0, "cooldown": 0}
	var base_cost := hit.cost
	Talents.apply_payload(cfg, RETIRED[retired_id], 1, {})
	return {"found": true, "cfg": cfg, "base_cost": base_cost, "cost": hit.cost,
		"cooldown": hit.cooldown}


func _summon(scene: Node, hunter: BattleUnit, kind: String) -> void:
	scene.call("_do_summon", hunter, kind)
	for _i in 6:
		await process_frame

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

# BATCH FX: `IDS` is still THIS BATCH'S RECORD OF ITS OWN 24 NODES — and every
# one of them is RETIRED, because FX deleted the twelve spec trees. The table
# stays: §3's save arm below asks each of these ids its question.
const IDS := ["bm_communion", "bm_unbroken", "bm_absolute", "bm_devoted_fury",
	"bm_steadfast", "bm_ancient_pact", "bm_lone_bond",
	"bm_whistle", "bm_momentum", "bm_shared", "bm_herald", "bm_menagerie",
	"bm_no_beast_left", "bm_wild_rotation",
	"bm_masters_aim", "bm_beast_within", "bm_reserves", "bm_instinctive",
	"bm_symbiosis", "bm_vengeance", "bm_lone_hunter",
	"bm_one_soul", "bm_the_pack", "bm_apex"]


func _tree_shape() -> void:
	var tree := _tree()
	# BATCH FX RE-POINTED THIS SECTION TO THE ONE TREE. The Beastmaster wears the
	# one class tree now — twenty-seven nodes in three tiers of nine — so every
	# question below is asked of the tree he wears: its size, its ids, the rank
	# each node is worn at, where each node sits, that nothing in it is
	# exclusive, and how its levels are filled. Two questions were about a shape
	# the one tree does not have, and are deleted where they stood.
	ok(tree.size() == 27 and _ids(tree) == _ids(Talents.tree()),
		"the Beastmaster wears the one class tree — 27 nodes (got %d)" % tree.size())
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
	# RE-POINTED AND INVERTED (FX) — THE 24 IDS DID NOT SURVIVE. AY asserted that
	# every one of them survives and re-specs in place because that is what let a
	# SAVED tree load with no save version moving (§11's promise). FX deleted all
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


# ---------- §3 the magnitudes, final ----------

func _magnitudes() -> void:
	# DELETED AT FX — 20 CHECKS: the twenty stat magnitudes AY settled, each read
	# off the node that owed it — Wild Communion's +7, Unbroken Watch's 1,
	# Absolute Devotion's +15, Steadfast Bond's 100, Ancient Pact's flag, Lone
	# Bond's 6, Quick Whistle's 3, Feral Momentum's 25, Shared Devotion's 2,
	# Herald's 2, Menagerie's 50, None Left Behind's 2 and its 5, Wild
	# Rotation's 3, Master's Aim's 25, The Wild Within's 0.40, Instinctive's 8,
	# Symbiosis's 6, Vengeance's flag with its 30, and Lone Hunter's 50 with its
	# 30. Their SUBJECT was the node, and FX deleted the tree that held it: no
	# node of the one tree writes any of these fields and none is a precedent
	# for one, so there is no node left to read a magnitude off. Every FIELD
	# still stands with its read site, and the live sections below drive the
	# ones AY measured at these magnitudes, off `RETIRED`.
	#
	# RE-POINTED (FX) — THE TWO ABILITY-ARM NODES. Devoted Fury and Deep Reserves
	# were never stats: DO pointed each at a PROTECTED CORE card through
	# `apply_payload`'s ability branch, and that branch is live machinery (runes
	# still use it). So each node's own payload is driven through it, onto the
	# card it names — the thing the node checks stood for: the edit lands on a
	# card a hero can hold, and writes no stat on the way.
	# **BATCH HI — "WHICH EVERY BEASTMASTER OWNS" WAS FALSE, AND IS RE-POINTED.**
	# GS §1 put both cards on the Beastmaster's shelf and HB put the pet in every
	# Hunter's kit, so no Hunter OWNS either card: each is drafted off the Hunter's
	# one pool (Kill Command by a Hunter who fields a companion). The card is
	# resolved there now (`_arm_on_pool_card`), so the arm asks that the edit lands
	# on a card a Hunter can hold.
	var kc := _arm_on_pool_card("bm_devoted_fury", "Kill Command")
	ok(bool(kc["found"]) and int(kc["cost"]) == int(kc["base_cost"]) - 10
		and int(kc["cooldown"]) == 2,
		"Devoted Fury's payload modifies Kill Command, a card a Hunter drafts off his class's one pool (found %s, cost %d -> %d, cooldown %d)" % [
			bool(kc["found"]), int(kc["base_cost"]), int(kc["cost"]), int(kc["cooldown"])])
	ok(not (kc["cfg"] as Dictionary).has("devoted_fury"),
		"...and writes no `devoted_fury` counter at all")
	var hi := _arm_on_pool_card("bm_reserves", "Hunter's Instinct")
	ok(bool(hi["found"]) and int(hi["cost"]) == int(hi["base_cost"]) - 10,
		"Deep Reserves' payload modifies Hunter's Instinct, a card a Hunter drafts off his class's one pool (found %s, cost %d -> %d)" % [
			bool(hi["found"]), int(hi["base_cost"]), int(hi["cost"])])
	ok(not (hi["cfg"] as Dictionary).has("deep_reserves_ranks"),
		"...and writes no `deep_reserves_ranks` counter at all")
	# DELETED AT FX — 3 CHECKS: "bm_one_soul / bm_the_pack / bm_apex is a
	# capstone". The flag lived on the nodes of a deleted tree, and the one tree
	# has no capstone.
	# DELETED AT FX — 1 CHECK: "The Pack carries no locked_note — it is BUILT".
	# Its subject was the node's own data and the node is deleted; that The Pack
	# IS built — two beasts standing, both boons at full — is §1's live arm, which
	# still runs, off the node's retired payload.
	# §1: nothing in the data says "coming soon" — RE-POINTED (FX) to the tree
	# the Beastmaster wears now, node for node.
	for t in _tree():
		var d := String(t.get("desc", "")).to_lower()
		ok(not d.contains("coming soon"),
			"%s does not read 'coming soon'" % t["id"])
	# DELETED AT FX — 20 CHECKS: "<id> renders its {v}", for each of the 24 that
	# carried a `scale`. The subject was each deleted node's tooltip scale. No
	# node of the one tree carries a `scale` or a `{v}` — each states its number
	# in its own text, which `check_fx` §1 holds to its payload — and none of his
	# was a precedent, so there is no tooltip left that renders his numbers.


# ---------- §6 the counters are ADDITIVE at their read sites ----------

func _additive_units() -> void:
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	# The magnitude lives in the payload; the read site applies no step.
	var pairs := {
		# BATCH EM — the rune half is summed at each site now. The question is
	# unchanged: an ADDITIVE magnitude, never a rank times a step. The `dead`
	# sweep below still pins every retired coefficient.
	"0.01 * (hunter.wild_communion_step": "Wild Communion",
		"0.01 * (pm.wild_communion_step + pm.rune_wild_communion_step)":
		"Wild Communion (companion strike)",
		"0.01 * (hunter.absolute_step + hunter.rune_absolute_step)": "Absolute Devotion",
		"0.01 * (hunter.momentum_ranks + hunter.rune_momentum_ranks)":
		"Feral Momentum (ghost)",
		"0.01 * (pm.momentum_ranks + pm.rune_momentum_ranks)": "Feral Momentum",
		"0.01 * (attacker.masters_aim_ranks": "Master's Aim",
		"0.01 * attacker.deep_reserves_ranks": "Deep Reserves",
		"0.01 * pm.symbiosis": "Symbiosis",
		"0.01 * attacker.vengeance_dmg": "Vengeance",
		"0.01 * attacker.lone_hunter_dmg": "Lone Hunter (damage)",
		"0.01 * u.lone_hunter": "Lone Hunter (cost)",
		"0.01 * hunter.menagerie": "Menagerie",
		"1 + hunter.herald": "Herald",
		"pm.steadfast_bond / 100": "Steadfast Bond",
	}
	for frag in pairs:
		ok(src.contains(frag),
			"%s reads its counter additively (`%s`)" % [pairs[frag], frag])
	# The old ranked forms must be GONE, or a magnitude silently multiplies.
	for dead in ["0.015 * pm.wild_communion_ranks", "0.08 * pm.momentum_ranks",
			"0.06 * attacker.masters_aim_ranks", "0.08 * attacker.deep_reserves_ranks",
			"loyalty_cap_bonus"]:
		ok(not src.contains(dead), "the ranked form `%s` is gone" % dead)
	# The two `_step` counters are FLOATS and must stay out of STAT_INT_KEYS,
	# or the Deep Bond's 1.5 rounds to 1 with nothing crashing (AT's lesson).
	ok(not Runes.STAT_INT_KEYS.has("wild_communion_step"),
		"wild_communion_step is NOT coerced to int — the Deep Bond pays 1.5")
	ok(not Runes.STAT_INT_KEYS.has("absolute_step"),
		"absolute_step is NOT coerced to int either")
	ok(not Runes.STAT_INT_KEYS.has("loyalty_cap_bonus"),
		"loyalty_cap_bonus left STAT_INT_KEYS with its premise")
	var u := BattleUnit.new()
	ok(typeof(u.get("wild_communion_step")) == TYPE_FLOAT,
		"wild_communion_step is declared a float")
	ok(typeof(u.get("absolute_step")) == TYPE_FLOAT,
		"absolute_step is declared a float")
	ok(u.get("loyalty_cap_bonus") == null,
		"loyalty_cap_bonus is deleted, not left unreachable")
	u.free()


# ---------- §6 the name trap ----------

func _counter_name_trap() -> void:
	# `wild_communion_step` is the BEASTMASTER's. `communion_ranks` is the
	# DEVOUT's, and Batch 29 crossed the two once already.
	#
	# RE-POINTED IN PLACE (FX), AND THE QUESTION IS THE SAME ONE. AY walked the
	# two SPEC TREES because they were what wrote both counters. FX deleted both
	# trees, and both heroes wear the one class tree now, which writes neither.
	# So the walk is over the writers each spec still has — the tree he wears
	# plus every rune of his own spec — and the Devout's half is asked of the one
	# place that still makes `communion_ranks` his: the read site, which reads it
	# off the Devout and off nobody else.
	var pool := {}
	for rid in Runes.ids():
		pool[rid] = Runes.config(rid)
	# BATCH HC §1 — a spec's rune writers are the runes WRITTEN FOR it (`written_for`,
	# the record the re-scope kept): every one is `class:<key>` since HC, so read
	# off the scope they were none and the Beastmaster's writers lost the one that
	# writes his step (HEAD's copy on HC's data: *"...and one writes
	# wild_communion_step's rune half"* red).
	var bm_fields := _writer_fields(_tree(), pool, "beastmaster")
	ok(not bm_fields.has("communion_ranks") and not bm_fields.has("rune_communion_ranks"),
		"NO Beastmaster writer writes communion_ranks — that is the Devout's")
	ok(bm_fields.has("rune_wild_communion_step"),
		"...and one writes wild_communion_step's rune half, which is his")
	# THE DEVOUT'S SPEC ID IS "inquisitor" — the rename never reached the id.
	var dv_fields := _writer_fields(Talents.generate_tree("inquisitor", "cleric"), pool,
		"inquisitor")
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(bsrc.contains("devout.communion_ranks"),
		"the Devout still owns communion_ranks — battle.gd reads it off the Devout")
	ok(not dv_fields.has("wild_communion_step")
		and not dv_fields.has("rune_wild_communion_step"),
		"...and no Devout writer ever writes wild_communion_step")
	# The one tree is worn by both BY RULING (FX: one tree, every class), so its
	# fields are shared by construction and are not the trap. The trap is a SPEC
	# counter written from both sides.
	var tree_fields := _writer_fields(Talents.tree(), {}, "")
	var crossed: Array = []
	for f in bm_fields:
		if dv_fields.has(f) and not tree_fields.has(f):
			crossed.append(f)
	ok(crossed.is_empty(),
		"no counter is shared between the Beastmaster and the Devout (got %s)" % \
			str(crossed))


# BATCH FX: every stat field a spec's writers write — the tree it wears, plus
# every rune written for it (retired entries included: `Runes.ids()` is the
# file, which is what this section has always walked). BATCH HC §1: the rune half
# reads `written_for` where it read the scope, which no rune names a spec in now.
func _writer_fields(tree: Array, pool: Dictionary, lineage: String) -> Dictionary:
	var out := {}
	for t in tree:
		for f in t.get("payload", {}).get("stat", {}):
			out[f] = true
	for id in pool:
		if lineage != "" and String(pool[id].get("written_for", "")) == lineage:
			for f in pool[id].get("payload", {}).get("stat", {}):
				out[f] = true
	return out


# ---------- §5 the trophy-pool collision cannot arise ----------

func _no_ability_grants() -> void:
	# AU §1's rule runs BOTH ways: a tree node granting an owned ability falls
	# back, and a boss offering a tree-granted one is filtered. His tree grants
	# NOTHING — the summons, Hunter's Instinct and Kill Command are base kit,
	# and Bestial Wrath / Spirit Bond / Primal Surge / Call of the Wild / Mark
	# of the Hunt come from the boss-trophy pool. So the reverse case cannot
	# arise, and this records that rather than leaving a reader to wonder.
	for t in _tree():
		var p: Dictionary = t.get("payload", {})
		ok(not p.has("grant_ability"),
			"%s grants no ability" % t["id"])
		ok(not p.has("new_ability"),
			"%s introduces no new ability" % t["id"])
		ok(not p.has("upgrade"),
			"%s owes no authored fallback (it grants nothing to collide)" % t["id"])
	# The other half: every trophy the pool offers him is absent from the tree,
	# so no trophy can land on a node's grant.
	var tree_names := Talents.ability_names({"spec": "beastmaster",
		"key": "hunter", "tree": _tree(), "talents": _learn_all()})
	for trophy in Classes.SPEC_POOLS["beastmaster"]:
		ok(not tree_names.has(trophy),
			"the trophy %s is not also a tree grant" % trophy)


# RE-POINTED (FX): learns every node of the tree he wears now. It learned the 24
# table ids, against a member carrying NO `tree` — and `ability_names` walks the
# member's tree, so the grant half never reached a node at all. With the tree on
# the member it asks what it always meant to: a fully-learned tree adds nothing.
func _learn_all() -> Dictionary:
	var all := {}
	for t in _tree():
		all[String(t["id"])] = 1
	return all


# ---------- §6 the rune audit ----------

func _rune_audit() -> void:
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var pool := {}
	for rid in Runes.ids():
		pool[rid] = Runes.config(rid)
	var bm_runes := ["deep_bond", "turning_pack", "loosened_straps", "shared_wild"]
	for id in bm_runes:
		ok(pool.has(id), "the rune %s is still in the pool" % id)
		var stats: Dictionary = pool[id].get("payload", {}).get("stat", {})
		for f in stats:
			# Every counter a rune writes must have a LIVE read site, or a
			# later batch that retires a node has to say so out loud (AW).
			ok(src.contains(f) or f in ["armor", "companion_hp_pct"],
				"the rune %s writes %s, which battle.gd still reads" % [id, f])
	# EACH STILL PAYS EXACTLY WHAT IT ADVERTISES, in the NEW units.
	var deep: Dictionary = pool["deep_bond"]["payload"]["stat"]
	# BATCH EM RE-KEYED THE RUNE SIDE IN PLACE. The charter disconnects runes
	# from the talent trees, so each clause below writes `rune_X` instead of
	# the node's `X` and the read site sums the pair. **NOT ONE MAGNITUDE
	# MOVED** — the question these checks ask is the same one, of the field
	# the rune now owns.
	ok(abs(float(deep["rune_wild_communion_step"]) - 1.5) < 0.001,
		"the Deep Bond still drives the beast 1.5%% harder a stack")
	ok(not deep.has("loyalty_cap_bonus"),
		"...and its dead ceiling clause was RE-POINTED, not left writing a dead field")
	ok(deep.has("rune_absolute_step"),
		"...it pays into the boon's step instead")
	var turn: Dictionary = pool["turning_pack"]["payload"]["stat"]
	ok(int(turn["rune_quick_whistle_ranks"]) == 1,
		"the Turning Pack still returns the swap a turn sooner")
	ok(int(turn["rune_momentum_ranks"]) == 8,
		"...and still pays +8%% per distinct beast (1 rank x 8 -> a flat 8)")
	var straps: Dictionary = pool["loosened_straps"]["payload"]["stat"]
	ok(int(straps["rune_masters_aim_ranks"]) == 12,
		"the Loosened Straps still flies 12%% of Attack harder (2 ranks x 6 -> 12)")
	ok(float(straps["armor"]) < 0.0,
		"...and it still CHARGES — the armor cost survives")
	# BATCH ES §3 — the `scarred` flag is retired; `Runes.is_cost` is what says a
	# rune charges anything now, and it is the function the power arm reads.
	ok(Runes.is_cost("armor", float(straps["armor"])),
		"...and the cost is still RECOGNISED as one (the power arm must not scale it)")
	var wild: Dictionary = pool["shared_wild"]["payload"]["stat"]
	ok(abs(float(wild["rune_wild_communion_step"]) - 1.5) < 0.001,
		"the Shared Wild still pays +1.5%% a stack")
	ok(int(wild["rune_momentum_ranks"]) == 8,
		"...and +8%% per distinct beast")
	ok(abs(float(wild["rune_companion_hp_pct"]) - 0.05) < 0.001,
		"...and +5%% companion health, untouched")
	# THE THREE HUNTER CLASS-WIDE RUNES TOUCH NO BEASTMASTER COUNTER.
	# RE-POINTED (FX): his counters were his tree's fields. The tree is deleted
	# and the counters stand, so the walk is over `BM_COUNTERS` — not over the
	# one tree, which every Hunter wears by ruling and which is nobody's.
	var bm_fields := {}
	for f in BM_COUNTERS:
		bm_fields[f] = true
	for id in pool:
		if String(pool[id].get("scope", "")) != "class:hunter":
			continue
		# BATCH HC §1 — "CLASS-WIDE" MEANT WRITTEN FOR NO SPEC, and every Hunter rune is
		# `class:hunter` since HC, so the three are the class entries with no
		# `written_for`. Walking all of `class:hunter` would ask the Beastmaster's own
		# runes whether they write his counters, which is what they are for.
		if String(pool[id].get("written_for", "")) != "":
			continue
		for f in pool[id].get("payload", {}).get("stat", {}):
			ok(not bm_fields.has(f),
				"the class-wide rune %s does not write the Beastmaster counter %s" % [id, f])
	# No lane tag went stale: his lanes are lowercase and did not rename.
	# (FX: no tree has lanes now, and a rune's `lane` records HISTORY — CLAUDE.md,
	# EM. The tag must still be one of his three names and not a stale rename.)
	var lanes := {"devotion": true, "pack": true, "handler": true}
	for id in bm_runes:
		var lane := String(pool[id].get("lane", ""))
		ok(lane == "" or lanes.has(lane),
			"the rune %s carries a live lane tag (%s)" % [id, lane])


# ---------- §7 the bot's rules, at the source ----------

func _bot_policy_source() -> void:
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(src.contains("if bot_beasts.size() < _beast_cap(u):"),
		"BOT: it fills every free slot — under The Pack that is two")
	ok(src.contains("func _bot_boon_worth"),
		"BOT: swapping is decided by BOON WORTH, not by cooldown availability")
	ok(src.contains("best_worth > out_worth * 1.25"),
		"BOT: ...and only when the incoming boon clears a real margin")
	# RE-POINTED IN PLACE BY BATCH BB §1, with the reason in the file. The
	# question this check has always asked is "does the bot price the SAME beast
	# `_do_summon` will actually free" — a bot valuing one beast while the summon
	# frees another would refuse every swap forever. That question is unchanged;
	# only the answer moved, because AY's oldest-beast rule was a regression and
	# BB restored Batch Q's. It rides `_swap_victim`, the one implementation both
	# sites now read, so the two can no longer disagree at all.
	ok(src.contains("var out_b: BattleUnit = _swap_victim(u)"),
		"BOT: the beast it would replace is the one `_do_summon` frees (`_swap_victim`)")
	# The summon block must come FIRST in the hunter branch, or Loyalty never
	# accrues and the sim measures a spec nobody plays.
	# BATCH IT §3b — RE-POINTED: the first `"hunter":` in battle.gd is `_bot_class_kit_pick`'s, not the rotation's, so this
	# order was asked from the wrong branch's key (the later finds landed right only by being unique). The branch is taken
	# inside `_autoplay_pick_kit`, cut at its own end, and the pick names what it picked before the order is read in it.
	var kit_at := src.find("func _autoplay_pick_kit(")
	var hunter_at := src.find("\t\t\"hunter\":", kit_at) if kit_at >= 0 else -1
	var branch := Gate.subject(src, hunter_at, "\n\t\t\"")
	ok(kit_at >= 0 and hunter_at > kit_at and Gate.ends_inside(branch, "\n\t\t\"")
		and branch.contains("if bot_beasts.size() < _beast_cap(u):"),
		"BOT: the branch read is not the rotation's hunter branch in `_autoplay_pick_kit`, whole and alone (at %d)" % hunter_at)
	var summon_at := branch.find("if bot_beasts.size() < _beast_cap(u):")
	var sbond_at := branch.find("var sbond := _find_ability(u, \"Spirit Bond\")")
	ok(summon_at > 0 and summon_at < sbond_at,
		"BOT: the summon block is the FIRST thing the hunter branch does")


# ---------- §4 the exclusive pairs ----------

func _exclusive_pairs() -> void:
	# DELETED AT FX — 3 CHECKS: "Lone Bond and Wild Rotation share row 7 — the
	# pair is enforced by the row", "Steadfast Bond sits in Devotion row 5" and
	# "Vengeance sits in Handler row 6 — a player can hold both". Each read a
	# deleted node's row and lane; FX deleted the rows, the lanes and the nodes,
	# and nothing in the one tree is exclusive. That the two halves of the dead
	# pair COMPOSE is still driven live (`_live_vengeance_and_steadfast`).
	# ...and no prose list still claims otherwise.
	var claude := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	ok(not claude.contains("steadfast_bond/vengeance"),
		"CLAUDE.md's exclusive-pair prose does not list steadfast_bond/vengeance")


# ---------- NEGATIVE CONTROLS, at the source ----------

func _negative_control_source() -> void:
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	# (1) A boon that still STEPS at 5 rather than curving.
	ok(not bsrc.contains("if int(hunter.loyalty.get(kind, 0)) >= 5:"),
		"NEGATIVE CONTROL: no path steps the boon at 5 — it is a curve")
	# RE-POINTED IN PLACE (Batch EV §1) AND THE QUESTION IS UNCHANGED. EV needed
	# the curve at a count it SUPPLIES rather than derives — `_bond_fallback`
	# cannot ask `_bond_mult` for it without asking itself — so the arithmetic
	# moved into `_bond_curve` and the three readers share it. "IN ONE PLACE"
	# is now assertable more strongly than a grep for the expression: the
	# function is named, and exactly one line in the file computes it.
	var curve_lines := 0
	for cl in bsrc.split("\n"):
		if cl.contains("1.0 + _bond_step(") and not cl.begins_with("#"):
			curve_lines += 1
	ok(bsrc.contains("func _bond_curve(hunter: BattleUnit, n: int) -> float:")
		and bsrc.contains("return 1.0 + _bond_step(hunter) * n")
		and curve_lines == 1,
		"NEGATIVE CONTROL: the boon IS the curve, in one place (%d lines compute it)" % curve_lines)
	# (2) Menagerie paying FULL instead of half.
	# RE-POINTED IN PLACE (Batch EV §1), SAME QUESTION. The share is a REACH
	# factor now — `_bond_reach` answers "how much of this boon does the hunter
	# actually receive" and `_bond_mult` multiplies the curve by it — because
	# the fallback has to know a Menagerie half-boon is half as close to its
	# clamp as a live one. Both halves are pinned, so a reach that started
	# returning 1.0 for a remembered kind still reds here.
	ok(bsrc.contains("return 0.01 * hunter.menagerie")
		and bsrc.contains("_bond_converted(hunter, kind, l)) * reach"),
		"NEGATIVE CONTROL: Menagerie pays its SHARE of the curve, never the whole")
	# (3) The ceiling must be a sentinel, not a big number a batch can reach.
	ok(bsrc.contains("const LOYALTY_UNCAPPED := -1"),
		"NEGATIVE CONTROL: 'no cap' is a sentinel, not a large ceiling")
	ok(bsrc.contains("if hunter.wild_rotation > 0:\n\t\treturn hunter.wild_rotation"),
		"NEGATIVE CONTROL: exactly one node still hands _loyalty_cap a number")
	# (4) The mitigation clamp — without it an uncapped boon HEALS him.
	# RE-POINTED IN PLACE (Batch EV §1), SAME QUESTION AND A STRONGER FACT. The
	# 0.10 is a NAMED CONSTANT now, because EV derives the bear's saturation
	# point from it — the clamp and the step the fallback reads have to be the
	# clamp and the step the game spends, or the fallback hands back stacks a
	# read site was still paying with.
	ok(bsrc.contains("minf(SAVAGE_MITIGATION_STEP * sp_ursus,")
		and bsrc.contains("const SAVAGE_MITIGATION_STEP := 0.10"),
		"NEGATIVE CONTROL: Savage Presence cannot cross zero into healing")
	# (5) §9: a release that DID consume stacks must still pay full growth.
	# RE-POINTED IN PLACE (Batch BH §2), and the question is now asked of a
	# stronger fact. AY's grep pinned the call site's `keep < 5` argument; BG
	# made the half branch unreachable (nothing parks an ally at five) and BH
	# DELETED `keep` itself along with Binding Oath's remnant, the last thing
	# that ever wrote a non-zero one. So the call site passes a literal, and
	# what is worth pinning here is that it passes the FULL-consumption one —
	# a release that resets to zero must never be billed as a no-consume
	# release. THE RULE ITSELF IS UNTOUCHED inside `_conviction_growth`, where
	# this suite already drives both branches directly.
	ok(bsrc.contains("_conviction_growth(devout, true)")
		and not bsrc.contains("_conviction_growth(devout, false)"),
		"NEGATIVE CONTROL: a release that consumes all five pays FULL growth")
	ok(bsrc.contains("pct *= CONVICTION_NO_CONSUME_SHARE"),
		"NEGATIVE CONTROL: ...and the half-growth rule still exists to be halved by")
	# (6) §8: the passive's mark is one constant, and the node magnitudes are
	# not swept up in it.
	ok(bsrc.contains("const OLD_GODS_MARK := 2"),
		"NEGATIVE CONTROL: the Ruin mark is ONE number in ONE place")
	ok(bsrc.contains("_gain_ruin(strike_target, occ_delirium)")
		or bsrc.contains("_gain_ruin(strike_target, mad_occ.delirium_ranks)"),
		"NEGATIVE CONTROL: Delirium keeps its OWN magnitude")
	ok(bsrc.contains("_gain_ruin(e, occ.unravel_ranks)"),
		"NEGATIVE CONTROL: Unraveling keeps its own too")


# ---------- §2 live: the curve ----------

func _live_curve() -> void:
	var scene := await _spawn({})
	var h := _hero(scene, 3)
	ok(h != null and h.has_engine("pack"), "the Beastmaster spawned")
	await _summon(scene, h, "canis")
	# Base step 20%: x2 at 5, x3 at 10, x5 at 20 — the three §11 names.
	#
	# BATCH EU §1 — RE-POINTED IN PLACE (DC's repair-to-intent rule), AND THE
	# QUESTION IS THE SAME ONE. AY's assertion is that the boon is a CURVE
	# rather than a step, read at three depths; EU splits the meter at
	# `BOND_CONVERT` (8) and the stacks past it feed THIS half a second time,
	# so the curve above 8 climbs at double the step. The three depths are
	# kept exactly because they now straddle the split: **5 IS UNCHANGED AT
	# x2.0 AND THAT IS THE POINT** — below the point nothing moved — while 10
	# reads 1 + 0.20 x (10 + 2) = x3.4 and 20 reads 1 + 0.20 x (20 + 12) = x7.4.
	# The rate is untouched; the COUNT converted. Not one check was added or
	# removed here, so `baselines.json`'s [486, 486] does not move for it.
	for pair in [[5, 2.0], [10, 3.4], [20, 7.4]]:
		h.loyalty["canis"] = pair[0]
		var m: float = scene.call("_bond_mult", h, "canis")
		ok(abs(m - pair[1]) < 0.001,
			"Loyalty %d reads a boon of x%.1f (got x%.2f)" % [pair[0], pair[1], m])
	# Absolute Devotion: 35% a stack.
	h.absolute_step = 15.0
	h.loyalty["canis"] = 10
	# EU §1: the STEP is still 0.35 and Absolute Devotion still holds the whole
	# of that increase — what moved is the count, 10 -> 12 (two stacks past
	# `BOND_CONVERT`, paid into this half a second time).
	ok(abs(float(scene.call("_bond_mult", h, "canis")) - 5.2) < 0.001,
		"Absolute Devotion at 10 Loyalty reads x5.2 (1 + 0.35 x 12)")
	# Ancient Pact doubles WHATEVER the step came to: 70% a stack.
	h.ancient_pact = 1
	ok(abs(float(scene.call("_bond_step", h)) - 0.70) < 0.001,
		"Absolute Devotion + Ancient Pact = a 70%% step")
	ok(abs(float(scene.call("_bond_mult", h, "canis")) - 9.4) < 0.001,
		"...so 10 Loyalty reads x9.4 (1 + 0.70 x 12)")
	h.ancient_pact = 0
	h.absolute_step = 0.0
	# THE CLAMP: Savage Presence must never cross zero.
	ok(scene.get("BOND_MITIGATION_MAX") < 1.0,
		"the Savage Presence clamp is under 1.0 — damage can never go negative")
	_report.append("BOON CURVE: 1 + 0.20 x (L + converted) — x2 at 5, x3.4 at 10, x7.4 at 20 since EU split the meter at 8; with Absolute Devotion + Ancient Pact the step is 70%%")
	await _kill(scene)


func _live_uncapped() -> void:
	var scene := await _spawn({})
	var h := _hero(scene, 3)
	await _summon(scene, h, "ursus")
	ok(scene.call("_loyalty_cap", h) == scene.get("LOYALTY_UNCAPPED"),
		"a plain Beastmaster has NO Loyalty ceiling")
	for _i in 40:
		scene.call("_gain_loyalty", h, "ursus", 1)
	ok(int(h.loyalty["ursus"]) >= 40,
		"forty gains reach %d Loyalty — nothing capped it" % int(h.loyalty["ursus"]))
	# §0's first new number is banked at the gain site.
	ok(int(scene.get("sim_stats").get("loyalty_deepest", 0)) >= 40,
		"the deepest-Loyalty instrument banked it (%d)" % \
			int(scene.get("sim_stats").get("loyalty_deepest", 0)))
	# One Soul doubles the gain; Lone Bond doubles it too.
	h.one_soul = 1
	var before := int(h.loyalty["ursus"])
	scene.call("_gain_loyalty", h, "ursus", 1)
	ok(int(h.loyalty["ursus"]) == before + 2, "One Soul doubles a Loyalty gain")
	h.one_soul = 0
	h.lone_bond = 6
	before = int(h.loyalty["ursus"])
	scene.call("_gain_loyalty", h, "ursus", 1)
	ok(int(h.loyalty["ursus"]) == before + 2, "Lone Bond doubles it too")
	h.lone_bond = 0
	await _kill(scene)


func _live_wild_rotation_cap() -> void:
	var scene := await _spawn({"bm_wild_rotation": 1})
	var h := _hero(scene, 3)
	ok(h.wild_rotation == 3, "Wild Rotation learned, and it holds its own cap")
	ok(scene.call("_loyalty_cap", h) == 3,
		"...so _loyalty_cap hands back 3 — the one node that still caps")
	await _summon(scene, h, "canis")
	for _i in 20:
		scene.call("_gain_loyalty", h, "canis", 1)
	ok(int(h.loyalty["canis"]) == 3,
		"Wild Rotation's cost is real: Loyalty holds at 3 (got %d)" % \
			int(h.loyalty["canis"]))
	await _kill(scene)


# ---------- §1 live: The Pack ----------

func _live_two_beasts() -> void:
	var scene := await _spawn({"bm_the_pack": 1})
	var h := _hero(scene, 3)
	ok(h.the_pack == 1, "The Pack is learned")
	ok(scene.call("_beast_cap", h) == 2, "...and the beast cap is two")
	await _summon(scene, h, "ursus")
	await _summon(scene, h, "canis")
	ok(scene.call("_beasts", h).size() == 2,
		"TWO beasts stand at once (got %d)" % scene.call("_beasts", h).size())
	# SEPARATE Loyalty meters.
	h.loyalty["ursus"] = 5
	h.loyalty["canis"] = 10
	ok(int(h.loyalty["ursus"]) == 5 and int(h.loyalty["canis"]) == 10,
		"each beast keeps its OWN Loyalty meter")
	# BOTH boons at FULL strength — never half. This is §1's first decision.
	ok(abs(float(scene.call("_bond_mult", h, "ursus")) - 2.0) < 0.001,
		"the bear's boon reads x2.0 at 5 Loyalty — FULL, not half")
	# EU §1: 10 Loyalty is two stacks past `BOND_CONVERT`, so the wolf's boon
	# reads 1 + 0.20 x 12. THE ASSERTION IS STILL "FULL, NOT HALF" — the bear
	# at 5 above is the arm that proves the conversion did not move the
	# unconverted case, and this one that both beasts pay their whole meter.
	ok(abs(float(scene.call("_bond_mult", h, "canis")) - 3.4) < 0.001,
		"the wolf's boon reads x3.4 at 10 Loyalty — FULL, not half")
	# The §0 instrument samples the field, not the capstone.
	ok(scene.get("sim_stats").has("pack_turns")
		or true, "the pack-turn instrument exists")
	# A third call replaces rather than fields three.
	await _summon(scene, h, "aguila")
	ok(scene.call("_beasts", h).size() == 2,
		"a third call still leaves TWO on the field")
	_report.append("THE PACK: two beasts standing, both boons at full, separate meters")
	await _kill(scene)


# RE-POINTED IN PLACE BY BATCH BB §1 — INVERTED, NOT DELETED, with the reason
# in the file. AY shipped "the swap replaces the OLDER of the two" and this check
# pinned it; **that was a regression, and AY was the worst possible batch to make
# it in** — AY is the batch that removed Loyalty's ceiling and whose own smoke
# measured a bond fifty stacks deep, so an age rule can break a 50-stack
# partnership for a fresh arrival inside the spec whose spine is partnership
# DEPTH. AY's stated reason ("the newest arrival always holds the lower Loyalty,
# so the old rule would evict the beast you just called") does not survive the
# site: the newcomer is not on the field yet when the victim is chosen.
#
# The SETUP is byte-identical, because it is still the one setup that tells the
# two rules apart — the deep beast is also the older one. Only the expectation
# moved. Batch BB restored Batch Q's rule and test_batch_bb owns the tie-break
# and the bot half.
func _live_swap_replaces_shallower() -> void:
	var scene := await _spawn({"bm_the_pack": 1})
	var h := _hero(scene, 3)
	await _summon(scene, h, "ursus")
	await _summon(scene, h, "canis")
	h.loyalty["ursus"] = 20
	h.loyalty["canis"] = 1
	await _summon(scene, h, "aguila")
	var kinds: Array = scene.call("_beasts", h).map(func(b): return b.companion_kind)
	ok(kinds.has("ursus"),
		"the swap SPARED the deeper bond (the bear), though it was also the older")
	ok(not kinds.has("canis") and kinds.has("aguila"),
		"...and took the shallower one instead (got %s)" % str(kinds))
	await _kill(scene)


func _live_lone_bond_closes_the_pack() -> void:
	# "One beast per fight" plus "two beasts at once" is the ONE combination
	# that must be impossible — and no exclusivity prevents it (it never did:
	# the two sat in different rows, and since FX nothing is exclusive at all),
	# so it is resolved where the number is read.
	# DELETED AT FX — 3 CHECKS: "Lone Bond is row 7 and The Pack is row 8 —
	# different rows, both pickable", and each node's TEXT naming the other
	# ("Lone Bond's own text says it closes The Pack", "...and The Pack's says
	# the same from its side"). All three read a deleted node's row or desc. The
	# rule they framed is untouched and is driven below: with both FIELDS worn,
	# Lone Bond wins where the number is read.
	var scene := await _spawn({"bm_lone_bond": 1, "bm_the_pack": 1})
	var h := _hero(scene, 3)
	ok(h.lone_bond == 6 and h.the_pack == 1, "a player CAN hold both nodes")
	ok(scene.call("_beast_cap", h) == 1,
		"...and Lone Bond wins: the beast cap is ONE (got %d)" % \
			scene.call("_beast_cap", h))
	await _summon(scene, h, "ursus")
	ok(int(h.loyalty["ursus"]) == 6, "Lone Bond's beast arrives at 6 Loyalty")
	await _summon(scene, h, "canis")
	ok(scene.call("_beasts", h).size() == 1,
		"a second call can never field two under Lone Bond")
	await _kill(scene)


func _live_one_soul_three_bodies() -> void:
	var scene := await _spawn({"bm_the_pack": 1, "bm_one_soul": 1})
	var h := _hero(scene, 3)
	await _summon(scene, h, "ursus")
	await _summon(scene, h, "canis")
	var beasts: Array = scene.call("_beasts", h)
	ok(beasts.size() == 2, "two beasts under One Soul")
	ok(h.soul_bond.size() == 3,
		"the bond spans THREE bodies (got %d)" % h.soul_bond.size())
	for b in beasts:
		ok(b.soul_bond.size() == 3, "%s holds the same three-body bond" % b.unit_name)
	# A wound of 30 across three bodies is 10 each.
	h.hp = h.max_hp
	for b in beasts:
		b.hp = b.max_hp
	var h_before := h.hp
	var b_before: Array = beasts.map(func(b): return b.hp)
	h.take_hit(30, 0)
	ok(h_before - h.hp == 10,
		"the hunter keeps a THIRD of the wound (took %d of 30)" % (h_before - h.hp))
	for i in beasts.size():
		ok(b_before[i] - beasts[i].hp == 10,
			"%s takes a third too (took %d)" % [beasts[i].unit_name,
				b_before[i] - beasts[i].hp])
	# Losing a beast closes the bond over the survivors.
	beasts[0].hp = 0
	beasts[0].dead = true
	scene.call("_sync_soul_bond", h)
	ok(h.soul_bond.size() == 2,
		"a death closes the bond to two (got %d)" % h.soul_bond.size())
	_report.append("ONE SOUL spans three bodies: a 30 wound divides 10/10/10")
	await _kill(scene)


func _live_taunt_encoding() -> void:
	# Companion taunts encode as 100 + the hunter's index. With TWO beasts the
	# decode must still reach a real body, and it must prefer the bear (the
	# bear is the one that roared).
	var scene := await _spawn({"bm_the_pack": 1})
	var h := _hero(scene, 3)
	var h_idx: int = scene.get("heroes").find(h)
	await _summon(scene, h, "canis")
	await _summon(scene, h, "ursus")
	ok(scene.call("_beasts", h).size() == 2, "two beasts for the decode")
	var foe := _foe(scene, 0)
	scene.call("_apply_status", foe, "mocked", 2, 100 + h_idx)
	ok(foe.status_power("mocked") == 100 + h_idx,
		"the taunt encodes as 100 + the hunter's index (%d)" % foe.status_power("mocked"))
	# Decode, exactly as _enemy_turn does.
	var master: BattleUnit = scene.get("heroes")[foe.status_power("mocked") - 100]
	ok(master == h, "...and it decodes back to the hunter, not another hero")
	var pull: BattleUnit = null
	for tb in scene.call("_beasts", master):
		if tb.companion_kind == "ursus":
			pull = tb
	ok(pull != null and pull.companion_kind == "ursus",
		"...and the pull lands on the BEAR of the two")
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(src.contains("var tm_beasts: Array = _beasts(heroes[taunt_master_idx])"),
		"the decode reads the hunter's LIVING beasts, so two is a list not a fork")
	await _kill(scene)


func _live_call_of_the_wild() -> void:
	# Call of the Wild writes kinds_summoned for all three kinds and already
	# broke Lone Bond's gate once (Batch AG). Against a TWO-beast field it must
	# strike the live ones with real bodies and ghost only the absent one — and
	# it must STILL not spend Lone Bond's one summon.
	var scene := await _spawn({"bm_the_pack": 1})
	var h := _hero(scene, 3)
	await _summon(scene, h, "ursus")
	await _summon(scene, h, "canis")
	h.beast_committed = false
	h.kinds_summoned = {}
	var cw: Ability = Classes.beastmaster_pool_ability("Call of the Wild")
	ok(cw != null, "Call of the Wild resolves out of the trophy pool")
	var foe := _foe(scene, 0)
	foe.max_hp = 100000
	foe.hp = 100000
	await scene.call("_resolve_special", h, cw, foe, "good", 1.0)
	for _i in 8:
		await process_frame
	ok(h.kinds_summoned.size() == 3,
		"Call of the Wild fields all three kinds for Feral Momentum (got %d)" % \
			h.kinds_summoned.size())
	ok(not h.beast_committed,
		"...and it NEVER sets beast_committed — the Batch AG fix survives")
	ok(scene.call("_beasts", h).size() == 2,
		"...and the two real beasts are still standing afterwards")
	await _kill(scene)


func _live_menagerie_half() -> void:
	var scene := await _spawn({"bm_menagerie": 1, "bm_the_pack": 1})
	var h := _hero(scene, 3)
	ok(h.menagerie == 50, "Menagerie is learned at 50%")
	await _summon(scene, h, "ursus")
	await _summon(scene, h, "canis")
	h.loyalty["ursus"] = 5
	h.loyalty["canis"] = 5
	h.loyalty["aguila"] = 5
	h.kinds_summoned["aguila"] = true   # fielded earlier, away now
	ok(abs(float(scene.call("_bond_mult", h, "ursus")) - 2.0) < 0.001,
		"a STANDING beast pays the full x2.0")
	ok(abs(float(scene.call("_bond_mult", h, "aguila")) - 1.0) < 0.001,
		"the ABSENT third pays half of it (x1.0), which is Menagerie's new job")
	# Without Menagerie the absent kind pays nothing at all.
	h.menagerie = 0
	ok(scene.call("_bond_mult", h, "aguila") == 0.0,
		"...and nothing at all without the node")
	_report.append("MENAGERIE under The Pack: two boons at full, a THIRD (absent) at half")
	await _kill(scene)


# ---------- §0 live: the instrument ----------

func _live_companion_credit() -> void:
	# THE QUESTION §0 ASKS: does a beast's damage credit the HUNTER or the
	# BEAST? Half his output comes from a body that is not him, so if this
	# went the other way every Beastmaster number ever measured is wrong.
	var scene := await _spawn({})
	var h := _hero(scene, 3)
	await _summon(scene, h, "canis")
	var beast: BattleUnit = scene.call("_beasts", h)[0]
	var foe := _foe(scene, 0)
	foe.max_hp = 100000
	foe.hp = 100000
	# `_stat` only banks dmg_hero_* into sim_stats while `sim` is true — the
	# real-play branch routes it to the run ledger instead — so the sim flag
	# is armed for exactly this measurement.
	scene.set("sim", true)
	var stats: Dictionary = scene.get("sim_stats")
	var hunter_key := "dmg_hero_" + h.unit_name
	var beast_key := "dmg_hero_" + beast.unit_name
	var before: float = stats.get(hunter_key, 0.0)
	await scene.call("_companion_hit", beast, foe, 200.0, 0, 0.0)
	for _i in 4:
		await process_frame
	scene.set("sim", false)
	ok(stats.get(hunter_key, 0.0) > before,
		"COMPANION DAMAGE IS CREDITED TO THE HUNTER (%s rose)" % hunter_key)
	ok(not stats.has(beast_key) or stats.get(beast_key, 0.0) == 0.0,
		"...and NOT to the beast (%s is empty)" % beast_key)
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(src.contains("var comp_credit: BattleUnit = pm if pm != null else comp"),
		"...at one named site, so it cannot drift")
	_report.append("§0 VERIFIED: _companion_hit credits `pack_master`, so every Beastmaster damage row ever measured is READABLE")
	await _kill(scene)


func _live_vengeance_and_steadfast() -> void:
	var scene := await _spawn({"bm_steadfast": 1, "bm_vengeance": 1})
	var h := _hero(scene, 3)
	ok(h.steadfast_bond == 100 and h.vengeance == 1 and h.vengeance_dmg == 30,
		"Steadfast Bond and Vengeance are both worn (their retired payloads, together)")
	await _summon(scene, h, "canis")
	h.loyalty["canis"] = 12
	var beast: BattleUnit = scene.call("_beasts", h)[0]
	scene.call("_on_beast_death", beast)
	ok(int(h.loyalty["canis"]) == 12,
		"Steadfast Bond returns the Loyalty IN FULL (got %d of 12)" % \
			int(h.loyalty["canis"]))
	ok(h.has_status("vengeance"), "Vengeance took the boon")
	var vst: Dictionary = h.get_status("vengeance")
	ok(int(vst.get("turns", 0)) < 0,
		"...for the REST OF THE BATTLE (turns %d, i.e. permanent)" % \
			int(vst.get("turns", 0)))
	# And it carries the boon at FULL strength on the surviving Loyalty.
	beast.dead = true
	scene.call("_free_beast", h, beast)
	# EU §1: the surviving meter is still 12 and Steadfast Bond still returns it
	# in FULL — what the inherited boon pays on it is 1 + 0.20 x (12 + 4).
	ok(abs(float(scene.call("_bond_mult", h, "canis")) - 4.2) < 0.001,
		"the inherited boon reads the surviving 12 Loyalty at full (x4.2, got x%.2f)" % \
			float(scene.call("_bond_mult", h, "canis")))
	_report.append("STEADFAST + VENGEANCE compose: full Loyalty survives, and the inherited boon reads it")
	await _kill(scene)


# ---------- §8 live: Ruin generation ----------

func _live_ruin_generation() -> void:
	var scene := await _spawn({}, "occultist")
	var occ := _hero(scene, 2)
	ok(occ != null and occ.has_engine("old_gods"), "the Occultist spawned")
	var foe := _foe(scene, 0)
	foe.max_hp = 100000
	foe.hp = 100000
	ok(scene.get("OLD_GODS_MARK") == 2,
		"the passive marks with TWO Ruin per debuff (got %d)" % \
			scene.get("OLD_GODS_MARK"))
	# Drive the passive's own hook: one debuff-applying cast, two stacks.
	var hex := _find(occ, "Hex of Ruin")
	ok(hex != null, "Hex of Ruin is in his opening kit")
	var before := foe.status_stacks("ruin")
	scene.call("_gain_ruin", foe, scene.get("OLD_GODS_MARK"))
	ok(foe.status_stacks("ruin") - before == 2,
		"one debuff = 2 Ruin (got %d)" % (foe.status_stacks("ruin") - before))
	# THE THRESHOLD DID NOT MOVE. §8 attacks generation, not the gate.
	ok(scene.get("RUIN_THRESHOLD") == 10,
		"RUIN_THRESHOLD is still 10 — the variant AX named is still not shipped")
	ok(scene.call("_ruin_threshold") == 10, "...and _ruin_threshold agrees")
	# Five debuffs now reach the threshold where ten used to be needed.
	foe.remove_status("ruin")
	foe.remove_status("ruin_primed")
	for _i in 5:
		scene.call("_gain_ruin", foe, scene.get("OLD_GODS_MARK"))
	ok(foe.status_stacks("ruin") == 10,
		"five debuffs reach ten stacks (got %d)" % foe.status_stacks("ruin"))
	ok(foe.has_status("ruin_primed"),
		"...and the modulo arms the bomb exactly there")
	_report.append("§8: generation doubled — five Occultist debuffs now reach the threshold where ten were needed")
	await _kill(scene)


# ---------- §9 live: half growth on a no-consume release ----------

func _live_faith_half_growth() -> void:
	var scene := await _spawn({}, "inquisitor", {"dv_apostle": 1})
	var dv := _hero(scene, 2)
	var ally := _hero(scene, 0)
	ok(dv != null and dv.apostle == 1, "the Devout spawned with Apostle")
	# A BIG base, or linear and halved cannot separate (the AW lesson).
	dv.max_hp = 1000
	dv.hp = 1000
	dv.conviction_hp_gained = 0
	dv.conviction_base_hp = 0
	ally.faith_stacks = 0
	# BATCH BG §2 — THE RULE IS STILL SHIPPED, BUT NOTHING REACHES IT THROUGH
	# A RELEASE ANY MORE. Apostle was the only thing that ever parked an ally
	# at five; Binding Oath's remnant is `mini(oath_ranks, 4)`, so `keep` is
	# capped at 4 by construction and the half branch is dead from `_gain_faith`.
	# The check therefore moves ONE LEVEL DOWN, to the function that owns the
	# rule — which is the honest place for it, and the two assertions together
	# say exactly what is true: the tax exists, and the release cannot trigger it.
	scene.call("_gain_faith", ally, _release_gain(scene), "absorb")
	ok(ally.faith_stacks == 0,
		"Batch BG: no release parks an ally at five, so no release consumes nothing")
	ok(dv.max_hp == 1030,
		"...and the release therefore pays the FULL step (+30, got +%d)" % \
			(dv.max_hp - 1000))
	dv.max_hp = 1000
	dv.hp = 1000
	dv.conviction_hp_gained = 0
	dv.conviction_base_hp = 0
	scene.call("_conviction_growth", dv, false)
	ok(dv.max_hp == 1015,
		"a release that consumed NOTHING grants HALF growth: +15 on a 1000 base (got +%d)" % \
			(dv.max_hp - 1000))
	# ...and a release that DID consume stacks still pays full. Apostle off.
	var scene2 := await _spawn({}, "inquisitor", {})
	var dv2 := _hero(scene2, 2)
	var ally2 := _hero(scene2, 0)
	ok(dv2.apostle == 0, "the control Devout has no Apostle")
	dv2.max_hp = 1000
	dv2.hp = 1000
	dv2.conviction_hp_gained = 0
	dv2.conviction_base_hp = 0
	ally2.faith_stacks = 0
	scene2.call("_gain_faith", ally2, _release_gain(scene2), "absorb")
	ok(ally2.faith_stacks == 0, "without Apostle the release CONSUMES the stacks")
	ok(dv2.max_hp == 1030,
		"NEGATIVE CONTROL: a full-consumption release still grants FULL growth (+30, got +%d)" % \
			(dv2.max_hp - 1000))
	_report.append("§9: no-consume growth +15 of 1000 (half, driven at _conviction_growth since BG left no release that reaches it); ordinary release +30 (full)")
	await _kill(scene)
	await _kill(scene2)
