# BATCH FK — FORTY RUNES, EIGHT SPECS, AND THE INSTRUMENT FOR WHAT BINDS THEM.
#
#   §1  the pool census: 60 live across all twelve specs, flat 150g (HK §3), and the
#       TWO SCOPE STRINGS THAT WOULD ROLL FOR NOBODY are absent by assertion
#   §2  NO THRESHOLD AND NO BREADTH among the thirty-nine — the secondaries the
#       designer retired going forward. **THE EIGHT ALREADY-SHIPPED GATED RUNES
#       WERE ASSERTED STILL GATED HERE AND THAT ARM INVERTED AT BATCH FN**: it
#       existed so "none is authored" could not be satisfied by quietly ungating
#       the eight that were owed a repair, and FN paid the repair, so it now
#       asserts none of the eight carries a condition. Same question, pointed
#       the other way — and EIGHT, not the six five lines of this file said
#   §3  THE ANTI-INERT WALK, and it is this gate's reason to exist: every field
#       every FK payload writes is DECLARED on `BattleUnit` and READ somewhere
#       in `scripts/`. A payload that applies and pays nothing is this project's
#       most common shipped defect
#   §4  the int-coercion list, both arms — every FK int is in
#       `Runes.STAT_INT_KEYS` and the one FLOAT is not
#   §5  `requires_ability` resolves against the real corpus, and against the
#       scoped hero's own reachable pool
#   §6  THE RUNE OF THE STANDING GROUND IS ABSENT, AND THE REASON IS ASSERTED
#       RATHER THAN WRITTEN DOWN — Consecrated Ground already kindles every
#       hero standing in it, so the rune would have shipped 100% inert. If a
#       later batch makes that clause false, THIS is what says the rune is now
#       authorable rather than a comment nobody re-reads
#
# **WHY §3 IS THE LOAD-BEARING SECTION.** DK measured Empower attaching to a
# beast at exactly 1.0000 and BI measured a rune-condition that could never be
# met; both read as working. A rune is a JSON entry, a declared field and a read
# site, and only the middle one is visible to a reader of `runes.json`. This
# walks all three for all thirty-nine.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_fk.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

# **THE THIRTY-NINE, BY ID.** Listed rather than derived, and that is deliberate:
# a walk that derived "the FK runes" from a property (a scope not in EZ's four,
# say) would go stale the moment a later batch authored a fortieth, and it would
# go stale QUIETLY — the walk would simply cover more and still pass. A batch
# adding a rune adds a line here, which is a person reading this comment.
const FK_IDS := [
	"last_word", "blood_debt_rune", "butchers_bill", "open_vein",
	"slaughterhouse_rune",
	"long_fuse", "ashfall", "chain_fire", "ember_leap", "pyre_debt",
	"second_winter", "killing_cold_fk", "glass_prison", "cold_snap_fk",
	"deep_cold",
	"resonant_core_fk", "half_note", "overtone", "dissonance", "overflow",
	"whetstone", "mirror_guard", "open_line", "long_blade", "naked_blade",
	"vigil", "open_hand_fk", "long_watch_holy", "grace", "martyr_fk",
	"layered_aegis", "deep_absorb", "fourth_stack", "bare_altar",
	"long_poison", "second_barb", "full_board", "carrion", "thin_blood",
]

# **THE EIGHT GATED RUNES EZ AND FC SHIPPED — EIGHT, AND THIS LIST WAS ALWAYS
# RIGHT.** Eleven lines across five files called them six, five of them in this
# file; FL §2a derived the count off this constant and FN corrected the eleven.
# FK did not repair them and §2 asserted they were STILL GATED; **FN ungated all
# eight and the arm inverted.** The list is kept under its own name because it
# is the POPULATION — a walk deriving "the gated ones" from a property is empty
# now and would pass on a tree where all eight had been deleted.
const WAS_GATED := ["deepening_hex", "wide_rite", "bracing_line",
	"long_watch", "heavy_bolts", "wide_watch", "answering_pack", "shared_scent"]

# The ONE float among the thirty-nine's payload fields. Coercing it would
# flatten 0.03 to zero, which is the failure that reads exactly like the rune
# working (the Bared Guard's -0.15 precedent).
const FK_FLOAT := "rune_seasoned_off_bonus"

# The two display names that are NOT code keys. A rune scoped to either rolls
# for nobody, silently — FJ §0's finding, and the one this gate can keep true.
# **BATCH HC §1 — THE TRAP MOVED TO THE MAPPING, AND IT IS KEPT THERE.** No rune
# carries a spec scope now; the lineage it was written for is `written_for`, and
# its class came off the CODE key (`inquisitor` -> the Cleric, `mystic` -> the
# Hunter). A display name in `written_for` is the same slip one field over: it
# maps to no class, so the rune would have been scoped to nothing.
const NOT_KEYS := ["devout", "survivalist"]

var _g := Gate.new()


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	_s1_the_pool()
	_s2_no_threshold_no_breadth()
	_s3_every_field_declared_and_read()
	_s4_the_int_list()
	_s5_requires_ability_resolves()
	_s6_the_standing_ground_is_absent()
	_g.report(self)


# ── §1 ──────────────────────────────────────────────────────────────────────
func _s1_the_pool() -> void:
	print("\n§1 — the pool: 60 live across twelve specs, flat 150g")
	var live: Array = []
	var by_spec := {}
	var priced_wrong: Array = []
	var bad_scope: Array = []
	var engines: Array = []
	var hf_class: Array = []
	var crest: Array = []
	for id in Runes.ids():
		if Runes.is_retired(String(id)):
			continue
		# BATCH GK — THE ENGINE RUNES ARE LIVE AND ARE NOT THIS POOL: class-scoped
		# by the charter, and counted beside it below.
		if Runes.is_engine_rune(String(id)):
			engines.append(String(id))
			continue
		var cfg: Dictionary = Runes.config(String(id))
		var scope := String(cfg.get("scope", ""))
		var wf := String(cfg.get("written_for", ""))
		# BATCH HO §3 — NOR ARE THE CREST'S: scope `party`, which `Runes._scope_ok`
		# passes for every hero (HK §4), so it is a scope that rolls for EVERYBODY
		# and not the stray one the arm below names. Counted beside the pool, as the
		# engine runes and HF's are, and held to the flat price with them. Asked
		# before the no-lineage arm, which would otherwise read a crest rune as a
		# class rune with a scope no class answers to.
		if Runes.is_party_scope(scope):
			crest.append(String(id))
			if wf != "":
				bad_scope.append("%s=%s (the crest's, and written for %s)" % [id, scope, wf])
			if int(cfg.get("price", 0)) != 150:
				priced_wrong.append("%s=%s" % [id, cfg.get("price", 0)])
			continue
		# BATCH HF — AND NEITHER ARE HF's FIFTEEN: written for their CLASS and for
		# no lineage (`written_for` absent), so they are counted beside this pool
		# as the engine runes are, and held to the same two rules the pool is — a
		# class scope a hero can be dealt, and the flat price (150g since HK §3).
		if wf == "":
			hf_class.append(String(id))
			if not (scope.begins_with("class:") and Classes.CLASS_KITS.has(scope.trim_prefix("class:"))):
				bad_scope.append("%s=%s (written for no lineage)" % [id, scope])
			if int(cfg.get("price", 0)) != 150:
				priced_wrong.append("%s=%s" % [id, cfg.get("price", 0)])
			continue
		live.append(String(id))
		if NOT_KEYS.has(wf):
			bad_scope.append("%s written for %s" % [id, wf])
		# BATCH HC §1 — THE SCOPE IS THE CLASS OF THE LINEAGE IT WAS WRITTEN FOR,
		# and nothing else; a scope that is not a class, or the wrong class, rolls
		# for nobody or for the wrong heroes.
		if scope != "class:" + Classes.class_of_spec(wf) or Classes.class_of_spec(wf) == "":
			bad_scope.append("%s=%s (written for %s)" % [id, scope, wf])
		# BATCH HK §3 — the flat price is 150g (ruled).
		if int(cfg.get("price", 0)) != 150:
			priced_wrong.append("%s=%s" % [id, cfg.get("price", 0)])
		by_spec[wf] = int(by_spec.get(wf, 0)) + 1
	ok(live.size() == 60, "§1: the live pool is %d, not 60" % live.size())
	# BATCH LP — AND LP's THREE: Red Sacrament, Seared Veins and Pale Prey, written for their class, feeding on Bleed.
	# BATCH LV — AND LV's FIVE, written for their class.
	ok(hf_class.size() == 25,
		"§1: %d live runes are written for no lineage, not HF's fifteen, KB's two, LP's three and LV's five — %s" % [hf_class.size(), hf_class])
	# BATCH HP §2 — FOUR SINCE HP: Tithe, and the three that pay while a condition on
	# who stands holds (Empty Pulpit, Dead Air, Dirge). Fellowship is retired (HP §3)
	# and is skipped with the other retired entries at the head of the walk.
	# BATCH JG §3 — FIVE SINCE JG: Communion.
	# SIX SINCE LV: Breaking Tide.
	ok(crest.size() == 6, "§1: %d live runes are the crest's, not LV's six — %s" % [crest.size(), crest])
	ok(by_spec.size() == 12,
		"§1: the live pool spans %d specs, not all 12 — %s" % [
			by_spec.size(), by_spec.keys()])
	# **THE TWO NAMES THAT ROLL FOR NOBODY, ASSERTED BOTH WAYS.** The absence of
	# `spec:devout` is one arm; the PRESENCE of `spec:inquisitor` is the other,
	# and without it a batch that deleted the Devout's four entirely would pass
	# the first arm cleanly.
	ok(bad_scope.is_empty(),
		"§1: a live rune carries a scope that rolls for nobody — %s" % [bad_scope])
	ok(int(by_spec.get("inquisitor", 0)) > 0,
		"§1: nothing is written for `inquisitor` — the Devout's set is gone")
	ok(int(by_spec.get("mystic", 0)) > 0,
		"§1: nothing is written for `mystic` — the Survivalist's set is gone")
	ok(priced_wrong.is_empty(),
		"§1: price is not flat 150g across the live pool (HK §3) — %s" % [priced_wrong])
	# EZ §0's own rule, carried forward: a live rune carrying a `lane` is ES §5's
	# severed rule coming back.
	var laned: Array = []
	for id2 in FK_IDS:
		if Runes.config(String(id2)).has("lane"):
			laned.append(id2)
	ok(laned.is_empty(), "§1: an FK rune carries a `lane` — %s" % [laned])
	var eng_bad: Array = []
	for eid in engines:
		var ecfg: Dictionary = Runes.config(String(eid))
		if String(ecfg.get("scope", "")) != "class:" + Classes.engine_class(String(ecfg.get("engine", ""))) \
				or int(ecfg.get("price", 0)) != 150:
			eng_bad.append(String(eid))
	# BATCH GO: 15 -> 24, the designer's nine rule engines — six a class.
	# BATCH LW: 24 -> 25, the Avenger, the Warrior's seventh. BATCH LY: 25 -> 26, the Butcher, his eighth. BATCH LZ: 26 -> 27, the Mender, the Cleric's seventh.
	ok(engines.size() == 27 and eng_bad.is_empty(),
		"§1: ...and beside it the twenty-seven ENGINE runes (GK, GO, LW, LY, LZ), each scoped to its engine's class at the flat 150g, HK §3 (%d; wrong: %s)"
			% [engines.size(), eng_bad])
	print("    live by spec: %s" % [by_spec])


# ── §2 ──────────────────────────────────────────────────────────────────────
# **"NONE OF THE FORTY CARRIES A THRESHOLD OR A BREADTH" WAS TWO CLAIMS, NOT
# ONE**, and a gate asserting only the first was one a batch could satisfy by
# ungating the eight that WERE gated. **BATCH FN UNGATED THEM ON PURPOSE**, so
# the second arm is inverted rather than deleted: it now asserts the eight carry
# NEITHER a condition NOR a label, which is the same guard against a silent
# re-gating that the original was against a silent ungating.
func _s2_no_threshold_no_breadth() -> void:
	print("\n§2 — no THRESHOLD and no BREADTH: the 39, and the 8 FN ungated")
	var gated_payload: Array = []
	var gated_label: Array = []
	for id in FK_IDS:
		var cfg: Dictionary = Runes.config(String(id))
		var payload: Dictionary = cfg.get("payload", {})
		var cond: Dictionary = payload.get("condition", {})
		if cond.has("tag_threshold") or cond.has("tag_breadth"):
			gated_payload.append("%s=%s" % [id, cond])
		var shape: Array = Runes.rune_shape(String(id))
		if shape.has("THRESHOLD") or shape.has("BREADTH"):
			gated_label.append("%s=%s" % [id, shape])
	ok(gated_payload.is_empty(),
		"§2: an FK payload carries a retired secondary's condition — %s" % [gated_payload])
	ok(gated_label.is_empty(),
		"§2: an FK shape row is labelled THRESHOLD or BREADTH — %s" % [gated_label])
	# **THE ARM THAT INVERTED AT FN.** It read "these eight still carry their
	# condition AND their label" and its job was to stop a batch satisfying the
	# negative above by ungating them quietly. FN ungated them LOUDLY, so the
	# same eight are now asserted to carry neither — and a re-gating is what
	# turns this red.
	var regated: Array = []
	for id2 in WAS_GATED:
		var p2: Dictionary = Runes.config(String(id2)).get("payload", {})
		var c2: Dictionary = p2.get("condition", {})
		var s2: Array = Runes.rune_shape(String(id2))
		if c2.has("tag_threshold") or c2.has("tag_breadth"):
			regated.append("%s payload" % id2)
		if s2.has("THRESHOLD") or s2.has("BREADTH"):
			regated.append("%s label" % id2)
	ok(regated.is_empty(),
		"§2: one of the eight FN ungated carries a retired secondary again — %s" % [regated])
	# ...and every FK shape is a real one. A TRADEOFF is the ONE secondary any
	# entry carries after FN, so its presence is the positive arm of the
	# negative above: a table somebody had emptied reads zero THRESHOLD too.
	var bad_shape: Array = []
	var tradeoffs := 0
	for id3 in FK_IDS:
		var s3: Array = Runes.rune_shape(String(id3))
		if s3.is_empty() or not Runes.RUNE_TYPES.has(String(s3[0])):
			bad_shape.append("%s=%s" % [id3, s3])
			continue
		for extra in s3.slice(1):
			if not Runes.RUNE_SECONDARIES.has(String(extra)):
				bad_shape.append("%s=%s" % [id3, s3])
			elif String(extra) == "TRADEOFF":
				tradeoffs += 1
	ok(bad_shape.is_empty(),
		"§2: an FK shape row is not [TYPE] or [TYPE, SECONDARY] — %s" % [bad_shape])
	ok(tradeoffs == 8,
		"§2: %d FK runes carry a TRADEOFF, not the 8 authored" % tradeoffs)


# ── §3 ──────────────────────────────────────────────────────────────────────
# **THE ANTI-INERT WALK.** A rune is three things and `runes.json` shows one of
# them. This reads the payload's field names off the data, checks each is
# DECLARED on `BattleUnit`, and checks each is READ somewhere under `scripts/`
# other than its own declaration.
#
# **THE READ SWEEP STRIPS ONLY THE COMMENT AND KEEPS THE STRINGS**, which is
# FJ §5's finding taken as a rule: half this codebase's field reads are
# string-keyed (`_max_hero_rank("frigid_ranks", "rune_frigid_ranks")`), so a
# sweep that masked string literals reported five live fields as dead. It fails
# toward the alarming answer, which is why it is worth stating.
func _s3_every_field_declared_and_read() -> void:
	print("\n§3 — every FK payload field is declared, and every one is read")
	var unit_src := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	var sources: Array = []
	for f in ["res://scripts/battle.gd", "res://scripts/unit.gd",
			"res://scripts/run_state.gd", "res://scripts/runes.gd"]:
		sources.append(_strip_comments(preload("res://battle_source.gd").get_file_as_string(f)))
	var undeclared: Array = []
	var unread: Array = []
	var fields: Array = []
	for id in FK_IDS:
		var stat: Dictionary = Runes.config(String(id)).get("payload", {}).get("stat", {})
		ok(not stat.is_empty(), "§3: %s carries no `stat` payload at all" % id)
		for f2 in stat:
			var field := String(f2)
			if not fields.has(field):
				fields.append(field)
			if not unit_src.contains("var %s " % field) \
					and not unit_src.contains("var %s:" % field) \
					and not unit_src.contains("var %s	" % field):
				undeclared.append("%s <- %s" % [field, id])
			# A READ is any mention outside the declaration line. The declaration
			# lives in `unit.gd` alone, so counting mentions there against 1 and
			# every other file against 0 is the whole test.
			var hits := 0
			for src in sources:
				hits += src.count(field)
			if hits <= 1:
				unread.append("%s <- %s (%d mentions)" % [field, id, hits])
	ok(undeclared.is_empty(),
		"§3: an FK payload writes a field `BattleUnit` does not declare — %s" % [undeclared])
	ok(unread.is_empty(),
		"§3: an FK payload writes a field NOTHING READS — %s" % [unread])
	# **FORTY FIELDS FOR THIRTY-NINE RUNES**, and the extra one is the
	# Whetstone: it writes a FLAG (which arms the growth) and a STEP (the idle
	# `rune_seasoned_off_bonus` the Bared Guard used to write), because "grows
	# each turn" is not a magnitude one field can hold.
	ok(fields.size() == 40,
		"§3: the thirty-nine write %d distinct fields, not 40" % fields.size())
	print("    %d distinct payload fields, all declared, all read" % fields.size())


# ── §4 ──────────────────────────────────────────────────────────────────────
# **BOTH ARMS, BECAUSE THE LIST FAILS IN TWO DIRECTIONS.** An int MISSING from
# it is a runtime error at spawn — loud, and the hero simply does not appear. A
# FLOAT wrongly ON it is silent: JSON's 0.03 is coerced to 0 and the rune reads
# exactly like a rune that works.
func _s4_the_int_list() -> void:
	print("\n§4 — the coercion list, both directions")
	var missing: Array = []
	var wrongly_listed: Array = []
	for id in FK_IDS:
		var stat: Dictionary = Runes.config(String(id)).get("payload", {}).get("stat", {})
		for f in stat:
			var field := String(f)
			var v = stat[f]
			var is_int: bool = float(v) == floor(float(v)) and field != FK_FLOAT
			if is_int and not Runes.STAT_INT_KEYS.has(field) \
					and not field.ends_with("_ranks"):
				missing.append(field)
			if field == FK_FLOAT and Runes.STAT_INT_KEYS.has(field):
				wrongly_listed.append(field)
	ok(missing.is_empty(),
		"§4: an FK int field is not in STAT_INT_KEYS — the hero fails to spawn — %s" % [missing])
	ok(wrongly_listed.is_empty(),
		"§4: the ONE float is on the coercion list and would flatten to 0 — %s" % [wrongly_listed])
	# The float really is one, in the data. Without this the arm above passes on
	# a payload somebody quietly changed to an int.
	var wh: Dictionary = Runes.config("whetstone").get("payload", {}).get("stat", {})
	ok(wh.has(FK_FLOAT) and float(wh[FK_FLOAT]) != floor(float(wh[FK_FLOAT])),
		"§4: the Whetstone's step is no longer fractional — %s" % [wh])


# ── §5 ──────────────────────────────────────────────────────────────────────
# **A rune naming an ability its hero cannot own applies silently and does
# NOTHING** — `Talents.apply_payload` matches on `display_name`. So the name has
# to exist in the corpus, AND it has to be reachable by the spec the rune is
# scoped to, or the rune rolls and is inert for everyone who can buy it.
func _s5_requires_ability_resolves() -> void:
	print("\n§5 — every `requires_ability` resolves, and is reachable")
	var corpus: Array = []
	for ab in Classes.ability_corpus():
		corpus.append(String(ab.display_name))
	var unknown: Array = []
	var unreachable: Array = []
	var n := 0
	for id in FK_IDS:
		var cfg: Dictionary = Runes.config(String(id))
		var req := String(cfg.get("requires_ability", ""))
		if req == "":
			continue
		n += 1
		if not corpus.has(req):
			unknown.append("%s -> %s" % [id, req])
			continue
		# **BATCH HC §1 — THE BUYERS ARE THE CLASS NOW, SO THE REACH IS THE
		# CLASS'S.** A rune reaches every hero of its class and `requires_ability`
		# withholds it from one who does not hold the card, so the question this
		# arm asks — can anybody who can buy it own the card? — is asked of every
		# route a hero of the class has to a card: the class kit, the one draft
		# pool (GP), every lineage's zone-boss pool, and every engine's enablers.
		var cls := String(cfg.get("scope", "")).trim_prefix("class:")
		# **ALL FOUR CHANNELS, AND ALL FOUR ARE NAME LISTS.** FJ §1's finding:
		# `hold_ability()` is the one writer, so a zone-boss pick and an elite
		# draft both land in `bm_abilities` and either can satisfy a
		# `requires_ability`. Reading only the spec draft pool would call a
		# boss-pool rune unreachable — which is exactly what the Rune of Blood
		# Debt is (Blood Price is `SPEC_POOLS` only).
		var reach: Array = []
		reach.append_array(Classes.class_kit_names(cls))
		reach.append_array(Classes.draft_pool(cls))
		for sp in Classes.SPEC_IDS.get(cls, []):
			reach.append_array(Classes.protected_names(String(sp)))
			reach.append_array(Classes.spec_pool(String(sp)))
		if not reach.has(req):
			unreachable.append("%s -> %s (no hero of %s can hold it)" % [id, req, cls])
	ok(unknown.is_empty(),
		"§5: an FK rune requires an ability that is not in the corpus — %s" % [unknown])
	ok(unreachable.is_empty(),
		"§5: an FK rune requires an ability no hero of its class can hold — %s" % [unreachable])
	ok(n == 14, "§5: %d FK runes carry `requires_ability`, not 14" % n)


# ── §6 ──────────────────────────────────────────────────────────────────────
# **THE RUNE THAT IS NOT HERE, AND WHY — AS AN ASSERTION RATHER THAN A NOTE.**
# The brief authored a Rune of the Standing Ground reading *"Consecrated Ground
# grants Faith to allies standing in it, not only to its caster."* That is the
# BASE KIT and has been since Batch AW §2, so the rune would have shipped 100%
# inert and the brief's own ruling is that a rune which ships inert is worse
# than one that does not ship.
#
# **BOTH HALVES ARE ASSERTED, AND THE SECOND IS THE ONE THAT MATTERS.** The
# first (no such rune) is a fact about the data. The second is the REASON: the
# ground's status is applied to EVERY living non-companion hero, and the drip is
# paid to whichever hero holds it. **If a later batch narrows that to the
# caster, this arm reds and the rune becomes authorable** — which is the whole
# point of asserting a reason rather than writing it in a report nobody re-reads.
func _s6_the_standing_ground_is_absent() -> void:
	print("\n§6 — the Standing Ground is absent, and the reason is asserted")
	var named: Array = []
	for id2 in Runes.ids():
		if String(Runes.config(String(id2)).get("name", "")).contains("Standing Ground"):
			named.append(id2)
	ok(named.is_empty(),
		"§6: a Rune of the Standing Ground is in the pool — %s" % [named])
	var battle := _strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	# The ground is laid on EVERY hero — the loop, not a single `_apply_status`.
	ok(battle.contains('_apply_status(h, "cons_ground", 3, 0, 0, attacker)'),
		"§6: Consecrated Ground no longer stamps the whole party — the rune is authorable now")
	ok(battle.contains('_gain_faith(u, FAITH_PER_GROUND_TURN, "ground")'),
		"§6: the ground's drip no longer pays the hero standing in it")
	# ...and Fervor granted no Faith, which was the brief's OTHER false premise:
	# a payout multiplier that never touched the drip.
	#
	# **BATCH FX — ONE CHECK STOOD HERE AND IT IS DELETED UNDER DG §2.** It
	# pinned Fervor's own desc in `talents.gd` ("It grants no extra Faith at
	# all.") so that the brief's claim — *Fervor is the node that already extends
	# the ground to allies* — stayed visibly false. **FX deleted the twelve spec
	# trees and `dv_fervor` with them**: the one tree has no node of that name, no
	# Faith node at all (a talent may not touch an engine), and nothing writing
	# its `fervor` field; no rune writes `fervor` either (swept over
	# `data/runes.json`). The premise has no subject left anywhere a check can
	# read, so there is nothing to re-point it at. The field and its read sites
	# stand, dormant, in `battle.gd`. **The two assertions above are the REASON
	# the Standing Ground is inert, and they are untouched** — this section still
	# asks its question; only the record of a second, now-moot premise is gone.


# **STRIP THE COMMENT, KEEP THE STRINGS.** FJ §5's rule: half this codebase's
# field reads are string-keyed, so masking string literals reports live fields
# as dead. Quotes are tracked so a `#` inside `"#e05050"` does not truncate.
func _strip_comments(src: String) -> String:
	var out := ""
	for line in src.split("\n"):
		var q := ""
		var cut := line.length()
		for i in line.length():
			var c := line[i]
			if q != "":
				if c == q and (i == 0 or line[i - 1] != "\\"):
					q = ""
			elif c == '"' or c == "'":
				q = c
			elif c == "#":
				cut = i
				break
		out += line.substr(0, cut) + "\n"
	return out
