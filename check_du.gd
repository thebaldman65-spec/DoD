# BATCH DU — THE TWO TERMS A COMPANION CAN WEAR, AND THE WALK THAT CAN SEE
# EVERY BASIC ATTACK.
#
#   §0  the premises this whole gate stands on, re-derived rather than inherited
#   §1  CRIPPLE — measured on real blows, not asserted from a read site
#   §2  CHILLED — both terms, measured, at the magnitude the retired node carried
#       (read off the tree until BATCH FX deleted it — see `_hungering_rank`)
#   §3  WHAT A COMPANION CAN ACTUALLY REACH, and the arm that is unreachable
#   §4  the term that is deliberately still unread, and why it would pay nothing
#   §5  the corpus reaches every spec's LIVE basic attack
#   §6  the rulings are written where a later batch will read them
#
# WHY THE RATIO AND NOT THE READ SITE. DK's Empower defect was a status that
# attached perfectly, hung a chip and moved no number, and DT measured seven
# more of exactly that shape on this same damage path. A gate that asserted
# `battle.gd` CONTAINS a cripple read would have passed on every one of them.
# **SO EVERY ASSERTION BELOW IS A NUMBER OFF FORTY SEEDED BLOWS**, and the
# arithmetic each arm is checked against is derived from the hero strike loop's
# own constants rather than typed in twice.
#
# AND THE GATE IS THE COMPANION TO THE RULING, NOT DECORATION. `check_dk` §4
# re-measures `empower` and `check_dm` §2 re-measures `wrath` and
# `battle_shout` every battery run, so the day a read site appears for one of
# those the gates say the ruling is stale. Before DU, `cripple` and `chilled`
# had no such instrument in either direction — which is why the day the read
# was ADDED there was nothing to notice it, and why removing it again would
# have been silent.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_du.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

# Forty blows a side, one seed, both arms. The seed is per-PAIR and the same
# constant in every arm, so the variance roll and the crit coin are identical
# across arms and the only thing that differs is the status under test. DF's
# idiom, DD's method, and DK §4's `_blows` verbatim in intent.
const BLOWS := 40
const SEEDV := 20260829

# The hero strike loop's own numbers, and they are here so the failure MESSAGE
# can say what it wanted. §1 and §2 assert against these; a batch that retunes
# the loop and not this gate gets a red that names the disagreement rather than
# a silently re-derived pass.
const CRIPPLE_MULT := 0.75
const CHILL3_MULT := 0.85
const CHILL3_MIN := 3

var _g := Gate.new()


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	print("BATCH DU — THE COMPANION DAMAGE PATH READS TWO MORE TERMS")

	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(src != "", "battle.gd is readable")

	_s5_corpus()
	_s6_recorded()

	var scene: Node = await Gate.spawn(self, ["warden", "pyromancer", "cryomancer",
		"beastmaster"], {"deterministic": true})
	ok(Gate.flags_are_inert(scene), "the fixture is headless, so no bot mix is measured")
	await _live(scene)
	scene.queue_free()

	_g.report(self)


# ── the harness ─────────────────────────────────────────────────────────────
func _blows(scene: Node, comp: BattleUnit, foe: BattleUnit) -> int:
	var total := 0
	seed(SEEDV)
	for _i in BLOWS:
		var before: int = foe.hp
		await scene._companion_hit(comp, foe, 0.20 * comp.attack, 0)
		total += before - foe.hp
	return total


func _hunter(scene: Node) -> BattleUnit:
	for h in scene.get("heroes"):
		if not h.dead and not h.is_companion and h.hero_key == "hunter":
			return h
	return null


func _foe(scene: Node) -> BattleUnit:
	for e in scene.get("enemies"):
		if not e.dead:
			return e
	return null


# The rank of the node that deepens the chill malus.
#
# **IT WAS READ OFF THE TREE, AND THE REASON STILL STANDS**: typing 3 in here
# would make §2's expected ratio agree with itself instead of with the game —
# the exact shape of a check that has stopped asking.
#
# **BATCH FX DELETED THE NODE AND KEPT THE FIELD.** `cr_hungering` (Hungering
# Cold, the Cryomancer's Winter lane) went with the twelve spec trees, and no
# node of the one tree writes `hungering_ranks`. FX kept every field read site,
# so the field is DORMANT rather than gone: the hero strike loop and
# `_companion_hit` both still read it through
# `_max_hero_rank("hungering_ranks", "rune_hungering_ranks")`, which is the read
# site §2's node arms measure. Its only other writer is a RETIRED rune
# (`long_winter`), on the `rune_` half and at a different magnitude, so nothing
# live carries this number. **The number is therefore the retired node's own,
# taken from its payload and landed through the live stat applicator** rather
# than typed as a bare 3 — the arm still measures the FIELD at its read site, at
# the magnitude a player last held, and a change to how a stat payload lands
# reaches this arm too.
# FX: the payload the retired cr_hungering (Hungering Cold) carried — the node
# is deleted, the field and its read site stand.
const RETIRED_HUNGERING := {"stat": {"hungering_ranks": 3}}


func _hungering_rank() -> int:
	var cfg := {}
	Talents.apply_payload(cfg, RETIRED_HUNGERING, 1, {})
	return int(cfg.get("hungering_ranks", 0))


func _live(scene: Node) -> void:
	var bm := _hunter(scene)
	ok(bm != null, "the fixture fields a hunter to summon with")
	if bm == null:
		return
	await scene._do_summon(bm, "ursus")
	var comps: Array = scene.get("companions")
	ok(comps.size() > 0, "the summon put a companion on the field")
	if comps.is_empty():
		return
	var comp: BattleUnit = comps[0]

	# ── §0 — THE PREMISES ───────────────────────────────────────────────────
	# Re-derived here rather than inherited from DT's report. Every number below
	# is meaningless if any of these has moved.
	print("\n§0 — the premises, re-derived")
	ok(not scene.get("heroes").has(comp),
		"`heroes` now carries the companion — it would take the hero loop's terms and this gate measures nothing")
	ok(scene._hero_side().has(comp),
		"`_hero_side()` does not hold the living companion — an enemy can no longer aim at it and §1's premise is gone")
	ok(comp.is_hero and comp.is_companion,
		"a companion is no longer built `is_hero` — every `not attacker.is_hero` gate in the strike loop changes meaning")
	ok(comp.engines.is_empty(),
		"a companion holds an engine now (`%s`) — the ten engine-gated terms are reachable and DT's count is stale" % str(comp.engines))
	# THE ENEMY HALF, DERIVED FROM THE DATA AND NOT LISTED. Two abilities carry
	# Cripple today; what matters is that the number is not zero, because a
	# malus nothing applies is not an exploit.
	var edata: Dictionary = JSON.parse_string(
		preload("res://battle_source.gd").get_file_as_string("res://data/enemies.json"))
	var crip_ab: Array = []
	for kind in edata:
		for ab in (edata[kind].get("abilities", []) as Array):
			if String((ab.get("applies_status", {}) as Dictionary).get("id", "")) == "cripple":
				crip_ab.append("%s (%s)" % [ab.get("display_name", "?"), kind])
	ok(not crip_ab.is_empty(),
		"NO enemy ability applies Cripple any more — §1 is repairing an exploit nothing can reach")
	print("  enemy abilities that land Cripple: %d — %s" % [crip_ab.size(),
		", ".join(crip_ab)])

	var foe := _foe(scene)
	ok(foe != null, "the fixture fields a foe for the companion to strike")
	if foe == null:
		return
	foe.max_hp = 100000000
	foe.hp = foe.max_hp
	foe.statuses.clear()
	comp.statuses.clear()
	comp.dead = false
	comp.hp = comp.max_hp
	# A LARGE ATTACK so the band measures the term and not integer rounding —
	# `check_di` §5's scar, inherited rather than re-learned.
	comp.attack = 5000

	var plain := await _blows(scene, comp, foe)
	ok(plain > 0, "the plain arm landed no damage at all — every ratio below divides by zero")
	if plain <= 0:
		return

	# ── §1 — CRIPPLE ────────────────────────────────────────────────────────
	print("\n§1 — a crippled companion bites a quarter softer, measured")
	comp.statuses.clear()
	var ci: Array = scene.STATUS_INFO["cripple"]
	comp.add_status("cripple", ci[0], ci[1], ci[2], 99, ci[3])
	ok(comp.has_status("cripple"),
		"the companion will not hold Cripple, so §1 is measuring nothing")
	var crip := await _blows(scene, comp, foe)
	var r1 := float(crip) / float(plain)
	print("  %d seeded blows: %d plain, %d Crippled — ratio %.4f (want %.4f)" % [
		BLOWS, plain, crip, r1, CRIPPLE_MULT])
	ok(absf(r1 - CRIPPLE_MULT) < 0.002,
		"Cripple moves a companion's damage by %.4f, want %.4f — the read at `_companion_hit` is gone or has been retuned, and an enemy debuff is paying nothing again" % [r1, CRIPPLE_MULT])

	# ── §2 — CHILLED, BOTH TERMS ────────────────────────────────────────────
	print("\n§2 — both chilled terms, measured, at the retired node's magnitude")
	var hr := _hungering_rank()
	ok(hr > 0,
		"the retired node's payload lands `hungering_ranks` %d — §2's second arm would measure nothing" % hr)
	# ARM A — one stack, no rank anywhere. Below the threshold and with no node
	# behind it, the correct answer is NO CHANGE, and asserting that is what
	# stops a batch from making the malus flat.
	comp.statuses.clear()
	scene._apply_status(comp, "chilled", 3)
	ok(comp.status_stacks("chilled") == 1,
		"one application of Chilled no longer lands exactly one stack (reads %d)" % comp.status_stacks("chilled"))
	var ch1 := await _blows(scene, comp, foe)
	var r2 := float(ch1) / float(plain)
	print("  1 stack, no node:      ratio %.4f (want 1.0000 — under the threshold)" % r2)
	ok(absf(r2 - 1.0) < 0.002,
		"one stack of Chilled and no node moved a companion's damage (%.4f) — the threshold arm is firing below its own floor" % r2)
	# ARM B — the threshold arm.
	comp.statuses.clear()
	for _i in CHILL3_MIN:
		scene._apply_status(comp, "chilled", 3)
	ok(comp.status_stacks("chilled") == CHILL3_MIN,
		"three applications no longer reach %d stacks (reads %d)" % [
			CHILL3_MIN, comp.status_stacks("chilled")])
	var ch3 := await _blows(scene, comp, foe)
	var r3 := float(ch3) / float(plain)
	print("  %d stacks, no node:     ratio %.4f (want %.4f)" % [CHILL3_MIN, r3, CHILL3_MULT])
	ok(absf(r3 - CHILL3_MULT) < 0.002,
		"%d stacks of Chilled move a companion's damage by %.4f, want %.4f" % [
			CHILL3_MIN, r3, CHILL3_MULT])
	# ARM C — the NODE arm, on one stack, which isolates the second term from
	# the first: the threshold arm cannot fire at one stack, so anything this
	# arm moves is the node and only the node.
	var carrier: BattleUnit = null
	for h2 in scene.get("heroes"):
		if not h2.is_companion and not h2.dead and carrier == null:
			carrier = h2
	ok(carrier != null, "no living hero to carry the rank")
	if carrier == null:
		return
	var kept_rank: int = carrier.hungering_ranks
	carrier.hungering_ranks = hr
	ok(scene._max_hero_rank("hungering_ranks") == hr,
		"the party's rank reads %d, not the node's %d" % [
			scene._max_hero_rank("hungering_ranks"), hr])
	comp.statuses.clear()
	scene._apply_status(comp, "chilled", 3)
	var ch1n := await _blows(scene, comp, foe)
	var r4 := float(ch1n) / float(plain)
	var want4 := 1.0 - 0.01 * hr * 1
	print("  1 stack, node rank %d:  ratio %.4f (want %.4f)" % [hr, r4, want4])
	ok(absf(r4 - want4) < 0.002,
		"the per-stack node term pays %.4f on one stack, want %.4f — the companion path reads the threshold arm and not this one" % [r4, want4])
	# ARM D — both terms at once, which is the only arm that would catch a
	# version that read one of them and silently dropped the other.
	comp.statuses.clear()
	for _i2 in CHILL3_MIN:
		scene._apply_status(comp, "chilled", 3)
	var ch3n := await _blows(scene, comp, foe)
	var r5 := float(ch3n) / float(plain)
	var want5 := CHILL3_MULT * (1.0 - 0.01 * hr * CHILL3_MIN)
	print("  %d stacks, node rank %d: ratio %.4f (want %.4f — both terms)" % [
		CHILL3_MIN, hr, r5, want5])
	ok(absf(r5 - want5) < 0.002,
		"both chilled terms together pay %.4f, want %.4f — one of the two is missing from the companion path" % [r5, want5])
	carrier.hungering_ranks = kept_rank

	# ── §3 — WHAT A COMPANION CAN ACTUALLY REACH ────────────────────────────
	# **THE ARM ABOVE IS DRIVEN AT A DEPTH THE GAME CANNOT CURRENTLY PRODUCE,
	# AND SAYING SO IS THE FINDING RATHER THAN A CAVEAT.** The only application
	# of Chilled that reaches a companion is the HOARFROST modifier's stamp, and
	# it lands ONE. The stack count was NOT raised to make the threshold arm
	# reachable — that would be authoring — so the arm is written, measured at a
	# depth a fixture can force, and reported as unreachable in play.
	print("\n§3 — what a companion can reach, measured rather than assumed")
	comp.statuses.clear()
	scene._stamp_modifier(comp, "hoarfrost")
	var stamped: int = comp.status_stacks("chilled")
	ok(stamped == 1,
		"the frost bargain stamps %d stack(s) on a summoned companion, not 1 — §3's ceiling has moved and the report is stale" % stamped)
	print("  the frost bargain stamps %d stack on a companion; the threshold arm needs %d," % [
		stamped, CHILL3_MIN])
	print("  so the threshold term is UNREACHABLE in play today and is written anyway.")

	# ── §4 — THE TERM THAT IS DELIBERATELY STILL UNREAD ─────────────────────
	print("\n§4 — typed relic damage is inert TWICE OVER and is not read")
	comp.statuses.clear()
	comp.type_dmg_bonus = {}
	# RE-POINTED AT IZ §5: Tinderbox — the bargain that wrote a fire bonus onto a companion — is removed, so §4's first half (a
	# companion CAN be given one) has no writer in the game; the bonus is written by hand as it wrote it, and the arm below still
	# drives the second half, the one that holds: a companion's blow carries no damage type.
	scene._stamp_modifier(comp, "tinderbox")
	ok(comp.type_dmg_bonus.is_empty(),
		"a removed bargain still writes a typed bonus onto a companion — Tinderbox's branch is back in the stamp")
	comp.type_dmg_bonus = {"fire": 0.75}
	print("  a companion CAN be given %s" % str(comp.type_dmg_bonus))
	var tind := await _blows(scene, comp, foe)
	ok(tind == plain,
		"a typed damage bonus now moves a companion's blow (%d vs %d) — it has grown a damage TYPE, and §4's second reason is gone" % [tind, plain])
	print("  ...and it pays nothing: %d against %d plain. A companion's blow carries no damage type," % [
		tind, plain])
	print("  so reading the bonus would find nothing to apply it to. Reported, not fixed.")
	comp.type_dmg_bonus = {}
	comp.statuses.clear()


# ── §5 — THE WALK REACHES EVERY LIVE BASIC ATTACK ───────────────────────────
# DERIVED, NEVER LISTED. Naming the four overrides here would pass on a fifth
# being authored and never reaching the walk, which is the defect DU §4 fixed
# wearing a different name.
#
# **BATCH GS §1 DELETED `apply_kit_overrides`, AND THIS SECTION FOLLOWS THE FOUR
# CARDS RATHER THAN THE DELETED WALK.** No lineage replaces its class basic any
# more — slot 0 is the class basic for every hero — and Fireball, Frostbolt,
# Arcane Explosion and Shadowrend are draft cards on their lineages' shelves,
# defined by name in `Classes.basic_override_ability`. DU §4's question is the
# same one: the corpus must reach every card a hero can swing. So the live kit
# is read off the one kit builder, and the four are found by their one definer
# and asserted drafted — on exactly one shelf each and inside the corpus.
func _s5_corpus() -> void:
	print("\n§5 — every spec's LIVE basic attack is in the one authorised walk")
	var names := {}
	for ab in Classes.ability_corpus():
		names[ab.display_name] = true
	var missing: Array = []
	var overridden: Array = []
	for spec in Classes.SPEC_INFO:
		var ck := Classes.class_of_spec(spec)
		if ck == "":
			continue
		var plain_kit: Array = Classes.kit(ck)
		# BATCH GS — the live kit is `Classes.opening_kit` with the lineage's own
		# engine held (what `protected_names` reads), not the class kit replayed
		# through the deleted overrides.
		var live_kit: Array = Classes.opening_kit(ck, spec, [Classes.engine_of_spec(spec)])
		for i in live_kit.size():
			var nm: String = live_kit[i].display_name
			if not names.has(nm):
				missing.append("%s/%s" % [spec, nm])
			if i < plain_kit.size() and nm != String(plain_kit[i].display_name):
				overridden.append("%s -> %s" % [spec, nm])
	for m in missing:
		ok(false, "%s is a live protected-core ability the corpus walk cannot see (BATCH DU §4)" % m)
	ok(missing.is_empty(),
		"every spec's live basic attack is reachable through `Classes.ability_corpus()`")
	# BATCH GS — THIS READ `not overridden.is_empty()` AND ITS MESSAGE CAME TRUE:
	# no spec overrides its class basic any more (GS §1). It is inverted rather
	# than deleted, so a lineage that took slot 0 again reds here — and the four
	# it stood guard over are asserted just below, where they live now.
	ok(overridden.is_empty(),
		"a spec replaces its class basic at spawn again (%s) — GS §1 opens every hero on it" % ", ".join(overridden))
	print("  %d spec(s) replace their class basic at spawn%s" % [
		overridden.size(), (": " + ", ".join(overridden)) if not overridden.is_empty() else ""])
	# BATCH GS — THE FOUR THAT WERE A LINEAGE'S BASIC, FOUND BY THEIR ONE DEFINER
	# over every name the corpus or a shelf holds, so the day one leaves every
	# shelf it is still found and named here. Four on record (`check_dv` §5 pins
	# the class each came out of); each on exactly one lineage's shelf; each in
	# the corpus, which is DU §4's hole kept closed by a pool rather than a replay.
	var candidates := names.duplicate()
	for spec4 in Classes.SPEC_DRAFT_POOLS:
		for nm4 in Classes.SPEC_DRAFT_POOLS[spec4]:
			candidates[String(nm4)] = true
	var shelved := {}
	for nm5 in candidates:
		if Classes.basic_override_ability(String(nm5)) != null:
			shelved[String(nm5)] = []
	for spec5 in Classes.SPEC_DRAFT_POOLS:
		for nm6 in Classes.SPEC_DRAFT_POOLS[spec5]:
			if shelved.has(String(nm6)):
				shelved[String(nm6)].append(String(spec5))
	var off_one: Array = []
	var unseen: Array = []
	for nm7 in shelved:
		if (shelved[nm7] as Array).size() != 1:
			off_one.append("%s %s" % [nm7, str(shelved[nm7])])
		if not names.has(nm7):
			unseen.append(String(nm7))
	ok(shelved.size() == 4,
		"`Classes.basic_override_ability` defines %d cards the corpus or a shelf holds, not the 4 GS §1 drafted (%s)" % [
			shelved.size(), ", ".join(PackedStringArray(shelved.keys()))])
	ok(off_one.is_empty(),
		"a former basic is not on exactly one lineage's shelf: %s" % ", ".join(PackedStringArray(off_one)))
	ok(unseen.is_empty(),
		"a former basic the corpus walk cannot see: %s — BATCH DU §4's hole, reopened" % ", ".join(PackedStringArray(unseen)))
	var homes := PackedStringArray()
	for nm8 in shelved:
		homes.append("%s (%s)" % [nm8, ", ".join(PackedStringArray(shelved[nm8]))])
	print("  %d former basics drafted from a shelf: %s" % [shelved.size(), ", ".join(homes)])
	# AND THE FIGURE THE BLIND SPOT PRODUCED, DERIVED SO IT CANNOT BE MIS-QUOTED
	# AGAIN. "Twelve cooldown-zero abilities in the protected cores" is twelve
	# INSTANCES across twelve specs; the DISTINCT count is what a reader hears.
	# BATCH GS — the protected core is what `Classes.protected_names` reads: the
	# one kit builder with the lineage's own engine held (the class basic, the
	# engine's enablers and the class kit). It was the overridden basic plus the
	# lineage's whole opening table, which since GS is a DEFINITION table and no
	# longer a core.
	var inst := 0
	var distinct := {}
	for spec2 in Classes.SPEC_INFO:
		var ck2 := Classes.class_of_spec(spec2)
		if ck2 == "":
			continue
		for ab2 in Classes.opening_kit(ck2, spec2, [Classes.engine_of_spec(spec2)]):
			if ab2 != null and ab2.cooldown == 0:
				inst += 1
				distinct[ab2.display_name] = true
	# **RETIRED BY BATCH HD §2, WITH ITS REASON — KEPT AND SAID TO BE KEPT.** The
	# arm that stood here asserted INSTANCES exceed DISTINCT names, so the day the
	# two agreed DU's correction would read as stale. **Since GS it could not fail:**
	# every lineage opens on its CLASS's basic (no engine overrides it any more), so
	# the three lineages of a class count one free basic three times and the census
	# holds four basics twelve times over by construction — whatever any card's
	# cooldown is. The census is still taken and printed below (it is the record);
	# what is asserted is the construction that retired the arm, so the day an
	# engine replaces a class basic again — the per-lineage cores DU counted — this
	# goes red and says the arm's subject is back.
	var own_basic: Array = []
	for spec3 in Classes.SPEC_INFO:
		var ck3 := Classes.class_of_spec(spec3)
		if ck3 == "":
			continue
		var opened: Array = Classes.opening_kit(ck3, spec3, [Classes.engine_of_spec(spec3)])
		var basic3: Array = Classes.kit(ck3)
		if opened.is_empty() or basic3.is_empty() \
				or String(opened[0].display_name) != String(basic3[0].display_name):
			own_basic.append(spec3)
	ok(own_basic.is_empty(),
		"a lineage opens on something other than its class's basic (%s) — the per-lineage cores DU's census counted are back, and its instances/distinct arm is owed again (retired at HD §2)" % ", ".join(PackedStringArray(own_basic)))
	print("  protected-core cooldown-zero: %d INSTANCES, %d DISTINCT names — %s" % [
		inst, distinct.size(), ", ".join(distinct.keys())])
	print("  (DU's instances/distinct arm RETIRED at HD §2: every lineage opens on its class's basic, so instances exceed names by construction)")


# ── §6 — THE RULINGS ARE WRITTEN DOWN ───────────────────────────────────────
func _s6_recorded() -> void:
	print("\n§6 — the two rulings are recorded where a later batch will read them")
	# DOCS CLEANUP (18 Dec) — both rulings moved to docs/design-rules.md.
	var cm := preload("res://battle_source.gd").get_file_as_string("res://docs/design-rules.md")
	ok(cm != "", "docs/design-rules.md is readable")
	ok(cm.contains("A repeatable draft card is legitimate when priced elsewhere"),
		"docs/design-rules.md does not carry DU §1's ruling")
	ok(cm.contains("A cooldown is not the only rate limiter"),
		"docs/design-rules.md carries the ruling without the REASONING, which is the half a later batch needs")
	ok(cm.contains("A dead player card is a dead card; a dead enemy debuff is an exploit"),
		"docs/design-rules.md does not carry DU §2's distinction — the reason this widening was taken where DK's was not")
