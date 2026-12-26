# BATCH FO — TWO RUNES FN FLAGGED, RULED.
#
#   §1  DEEPENING HEX SUBTRACTS 2 — the arithmetic driven on a live board at
#       every rung, EZ §5's "never shallower" property restated against the
#       subtraction, and THE FLOOR asserted as a ruling rather than as a guard
#       against a division by zero. **BATCH FX deleted the capstone the floor
#       was priced against, and BATCH FY re-derived the floor against the live
#       game (ruled by the designer)**: 8, because nothing installs a shallower
#       step than 10 and the rune subtracts 2. §1c pins the three numbers AS A
#       RELATION, and §1e asks the property of every step a live payload can
#       install rather than of a capstone that no longer exists
#   §2  THE WIDE WATCH IS RETIRED AND THE SHARED MARK REPLACES IT — the
#       retirement in both directions (kept AND unofferable), the new rune
#       driven on a live board through the HERO path and the COMPANION path,
#       and `_gain_focus` proved to be the only way in BEHAVIOURALLY. **BATCH
#       FY §3 restated the retirement's reason** (ruled: it stays retired, and
#       the Shared Mark holds its place), and §2a asserts the string records
#       THAT reason and no longer offers FO's as a live one
#   §3  THE `Overkill` COLLISION, ASSERTED RATHER THAN REPORTED — two nodes,
#       two specs, one word, and this batch ruled on none of it. **BATCH FX
#       deleted both nodes**: eight of its nine checks went with them (DG §2,
#       recorded at the section), and the ninth asserts that no node or rune
#       carries Overkill's clause — it lives only on the retired Wide Watch
#
# **WHY THIS BATCH EARNS A GATE.** It encodes two rulings and both decay
# silently, in opposite directions:
#
#   §1 DECAYS DOWNWARD. The `mini` it replaces was CLOSED at the bottom — no
#     composition could push it below the capstone's own 5. A subtraction is
#     OPEN at the bottom: anything else that lowers the threshold walks the
#     number toward the floor, and at the floor the rune is worth EXACTLY ZERO
#     again, which is the hole FN measured arriving by a new route. §1e is the
#     arm that reds when that happens, and it is the reason this gate exists.
#   §2 DECAYS BY DELETION. The Wide Watch is RETIRED, not removed — the Melted
#     Armor contract — and the tempting repair on the day something goes red is
#     to delete the entry, the field or the read site. A saved run holding the
#     rune reads all three. §2a asserts the entry is KEPT as hard as it asserts
#     it is unofferable.
#
# **AND §2's COMPANION ARM IS THE ONE THAT COULD NOT BE ARGUED.** *Ally* is
# heroes AND companions (CV §4 / DM §3), and DK §1's rule is that a widening is
# done when the EFFECT ARRIVES — measured on a live body, never inferred from a
# collection. A companion cannot stand beside a Sharpshooter in a legal run — one
# class each, summoning is the Hunter class's, and the Focus engine dismisses the
# pet (HB; BATCH HD §2 re-pointed the arm that records it from the party's shape
# to that door) — so the arm is unreachable in PLAY and drivable in a FIXTURE. It
# is driven.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_fo.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

# **THE SEATING, AND IT IS NOT THE SPEC ORDER.** `gate_fixture.spawn` builds a
# warrior/mage/cleric/hunter party and stamps the specs on positionally, so the
# Sharpshooter is seat 2 (the CLERIC seat) and the Beastmaster seat 3. Written
# out because getting it wrong reads as the rune failing rather than as the
# probe pointing at the wrong hero — which is what happened first here.
const SEAT := {"occultist": 0, "warden": 1, "sharpshooter": 2, "beastmaster": 3}
const DRIVE := ["occultist", "warden", "sharpshooter", "beastmaster"]

# THE TWO NUMBERS THE FLOOR IS PRICED AGAINST. Held here so §1c asserts the
# floor's REASON is still true, not only that the floor is still its number: FO's
# floor of 3 sat exactly on a capstone of 5 minus a subtraction of 2, and if
# either moved the floor was answering a question nobody asked any more.
# BATCH FX deleted the capstone, so CAPSTONE_INSTALLS is the retired Avatar of
# Ruin's value and nothing live installs it. **BATCH FY RE-DERIVED THE FLOOR
# (ruled by the designer):** the deepest the live game reaches is the base step
# minus the rune — 10 - 2 — so FLOOR is 8 and the relation §1c pins is
# `FLOOR == BASE_THRESHOLD - HEX_SUBTRACTS`. The retired 5 is driven in §1f as a
# CONSTRUCTED step below the floor, which is where it sits now.
const BASE_THRESHOLD := 10
const CAPSTONE_INSTALLS := 5
const HEX_SUBTRACTS := 2
const FLOOR := 8

var _g := Gate.new()


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	seed(20260908)
	print("BATCH FO — TWO RUNES FN FLAGGED, RULED")
	_s1_data()
	await _s1_driven()
	_s2_data()
	await _s2_driven()
	_s3_the_collision()
	_g.report(self)


# ═══ §1 — DEEPENING HEX SUBTRACTS 2 ══════════════════════════════════════════

func _s1_data() -> void:
	print("\n§1 — Deepening Hex: the payload, the field and the floor")
	var raw: String = preload("res://battle_source.gd").get_file_as_string("res://data/runes.json")
	var data: Dictionary = JSON.parse_string(raw) as Dictionary
	ok(data != null and data.has("deepening_hex"),
		"§1a: `deepening_hex` is not in the rune file — every arm below is vacuous")
	if data == null or not data.has("deepening_hex"):
		return
	var e: Dictionary = data["deepening_hex"]
	var stat: Dictionary = (e.get("payload", {}) as Dictionary).get("stat", {})

	# ── (a) THE PAYLOAD IS THE SUBTRACTION, AND THE OLD FIELD IS GONE ────────
	#
	# **BOTH DIRECTIONS, BECAUSE A RENAME THAT LEFT THE OLD FIELD STANDING IS
	# THE SILENT HALF.** `rune_hex_threshold` still declared on `BattleUnit`
	# would accept a stale payload from a saved run and be read by nothing — the
	# rune would install, log nothing and change nothing, which is the Standing
	# Ground failure arriving through a rename instead of through an author.
	ok(stat.has("rune_hex_deepen"),
		"§1a: the payload does not write `rune_hex_deepen` (%s)" % [stat.keys()])
	ok(int(stat.get("rune_hex_deepen", 0)) == HEX_SUBTRACTS,
		"§1a: the payload subtracts %s, not %d" % [stat.get("rune_hex_deepen", "<absent>"),
			HEX_SUBTRACTS])
	ok(not stat.has("rune_hex_threshold"),
		"§1a: the payload still writes the RETIRED `rune_hex_threshold`")
	var usrc: String = Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd"))
	ok(usrc.contains("var rune_hex_deepen"),
		"§1a: `rune_hex_deepen` is not declared on BattleUnit — the payload lands nowhere")
	ok(not usrc.contains("var rune_hex_threshold"),
		"§1a: `rune_hex_threshold` is STILL declared — a stale payload would land and be read by nothing")
	# AND THE COERCION LIST, WHICH IS THE AA TRAP. A `rune_` int whose name does
	# not end `_ranks` and is not listed reaches a typed int var as a FLOAT and
	# the hero fails to spawn — a runtime error, not a rounding.
	ok(Runes.STAT_INT_KEYS.has("rune_hex_deepen"),
		"§1a: `rune_hex_deepen` is not in `STAT_INT_KEYS` — JSON's float would throw at spawn")
	ok(not Runes.STAT_INT_KEYS.has("rune_hex_threshold"),
		"§1a: the retired field is still in `STAT_INT_KEYS`")

	# ── (b) THE CARD SAYS WHAT THE CODE DOES, INCLUDING THE FLOOR ────────────
	#
	# **THE FLOOR IS ON THE CARD BECAUSE IT IS A RULE THE PLAYER MEETS.** A
	# value left off a line is a stat nobody knows they have (`text-standard`
	# §1), and a subtraction with an invisible bottom is exactly that. BATCH FY:
	# the floor is 8 now, and the card states the number the code floors at —
	# the needle is built off FLOOR so the card and the constant cannot part.
	# BATCH IJ §2 — read through the door a surface reads it by: its figures are tokens since IJ.
	var d := String(Runes.config("deepening_hex").get("desc", ""))
	ok(d.contains("TWO stacks sooner"),
		"§1b: the card no longer states the SUBTRACTION — reads `%s`" % d)
	ok(d.contains("never sooner than every %s" % _ordinal(FLOOR)),
		"§1b: the card no longer states the FLOOR of %d — reads `%s`" % [FLOOR, d])
	# BATCH HK §3 — the flat price is 150g (ruled).
	ok(int(e.get("price", 0)) == 150,
		"§1b: Deepening Hex left the flat 150g (%s)" % e.get("price", "<absent>"))
	ok(not e.has("retired"),
		"§1b: Deepening Hex was RETIRED rather than re-pointed")

	# ── (c) THE FLOOR AND THE TWO NUMBERS IT IS PRICED AGAINST ──────────────
	#
	# **A FLOOR IS A RULING AND ITS REASON IS AN ARITHMETIC RELATION.** FO chose
	# 3 because `5 - 2` reached it exactly: the deepest the live tree could go, so
	# it changed nothing and refused everything below. **FY re-derived it the same
	# way against the live game: 8, because `10 - 2` reaches it exactly** — the
	# capstone that installed 5 went with the twelve trees at FX and nothing
	# installs a shallower step. If the base or the subtraction moves, that
	# relation is broken and the floor is answering a question nobody asked — so
	# all three are asserted together, and the relation is asserted as one.
	var bsrc: String = Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	ok(bsrc.contains("const RUIN_FLOOR := %d" % FLOOR),
		"§1c: `RUIN_FLOOR` is not %d in the source" % FLOOR)
	ok(bsrc.contains("const RUIN_THRESHOLD := %d" % BASE_THRESHOLD),
		"§1c: `RUIN_THRESHOLD` is not %d — the floor's pricing has moved under it"
			% BASE_THRESHOLD)
	ok(bsrc.contains("maxi(step - occ.rune_hex_deepen, RUIN_FLOOR)"),
		"§1c: `_ruin_threshold` no longer reads as a floored subtraction")
	ok(not bsrc.contains("mini(step, occ.rune_hex_threshold)"),
		"§1c: the retired `mini` is still in the fight")
	# ── BATCH FY §2: THE FLOOR, RE-DERIVED AGAINST THE LIVE GAME (ruled by the
	# designer: "re-derive against the live tree") ────────────────────────────
	# FO priced RUIN_FLOOR as `5 - 2 = 3` off Avatar of Ruin (`oc_avatar_ruin`),
	# which installed a step of 5. **That capstone went with the twelve trees at
	# FX**, and FX's two arms here asserted the state it left: nothing installs a
	# shallower step, and 3 bound no live build. FY re-derived the floor by FO's
	# own method: the deepest a live Occultist reaches is the base step minus the
	# rune, `10 - 2`, so the floor is 8 and it sits EXACTLY on the one live build
	# — it changes nothing today and refuses everything below, as FO's did.
	#   · the live relation is three numbers and one equation — the base step
	#     (10) and the floor (8), pinned against the source above, the rune's
	#     subtraction (2), pinned against its payload in §1a, and
	#     `FLOOR == BASE_THRESHOLD - HEX_SUBTRACTS`;
	#   · NOTHING installs a shallower step — asserted over every node of the one
	#     tree AND every rune payload, retired ones included (a saved run can
	#     still hold a retired rune).
	# **A node or rune that writes `avatar_ruin` again brings back the question**
	# — and because the floor now sits on the rune's own result, the question
	# arrives at once: a step of 9 leaves the rune one stack, 8 leaves it none,
	# and below 8 the floor RAISES the step, so the rune would make that holder's
	# detonation shallower. The first arm below is what reds to say so; §1e asks
	# the property of every step a live payload can install, and §1f drives the
	# retired capstone's 5 as a CONSTRUCTED step below the floor.
	var step_writers: Array = []
	for nd in Talents.TREE:
		if _writes_key((nd as Dictionary).get("payload", {}), "avatar_ruin"):
			step_writers.append("node:" + String((nd as Dictionary).get("id", "")))
	for rid in data:
		if _writes_key((data[rid] as Dictionary).get("payload", {}), "avatar_ruin"):
			step_writers.append("rune:" + String(rid))
	ok(step_writers.is_empty(),
		"§1c: %s write `avatar_ruin` — a shallower Ruin step is installable again, so RUIN_FLOOR's question is back: is %d still the exact bottom of what can be reached? (below %d the floor RAISES the step)"
			% [step_writers, FLOOR, FLOOR])
	# BATCH FY — THE ANCHOR ABOVE IS AN ABSENCE, SO IT GETS ITS POSITIVE ARM. The
	# same walk over the same population, pointed at the field the rune DOES
	# write, must find the rune and only the rune. Without this, a walk that
	# reached no payload at all would satisfy "nothing writes `avatar_ruin`"
	# exactly as well as a clean tree does.
	var deepen_writers: Array = []
	for nd in Talents.TREE:
		if _writes_key((nd as Dictionary).get("payload", {}), "rune_hex_deepen"):
			deepen_writers.append("node:" + String((nd as Dictionary).get("id", "")))
	for rid in data:
		if _writes_key((data[rid] as Dictionary).get("payload", {}), "rune_hex_deepen"):
			deepen_writers.append("rune:" + String(rid))
	ok(deepen_writers == ["rune:deepening_hex"],
		"§1c: the writer walk found %s writing `rune_hex_deepen`, not exactly the Deepening Hex rune — the walk above it is not reaching the payloads it claims to clear"
			% [deepen_writers])
	ok(FLOOR == BASE_THRESHOLD - HEX_SUBTRACTS,
		"§1c: the floor (%d) is not the base step minus the rune (%d - %d) — the relation FY derived it from is broken, so the floor answers a question nobody asked"
			% [FLOOR, BASE_THRESHOLD, HEX_SUBTRACTS])


func _s1_driven() -> void:
	print("\n§1 — Deepening Hex, driven on a live board")
	var scene: Node = await Gate.spawn(self, DRIVE)
	var heroes: Array = scene.get("heroes")
	ok(heroes.size() >= 4, "§1d: the spawn returned %d heroes" % heroes.size())
	if heroes.size() < 4:
		return
	var occ: BattleUnit = heroes[int(SEAT["occultist"])]

	# ── (d) THE ARITHMETIC ON THE LIVE BOARD ────────────────────────────────
	occ.rune_hex_deepen = 0
	occ.avatar_ruin = 0
	var base: int = scene._ruin_threshold()
	ok(base == BASE_THRESHOLD,
		"§1d: Ruin detonates every %dth by default, not every %dth" % [base, BASE_THRESHOLD])
	occ.rune_hex_deepen = HEX_SUBTRACTS
	var runed: int = scene._ruin_threshold()
	ok(runed == BASE_THRESHOLD - HEX_SUBTRACTS,
		"§1d: the rune alone reads %d, not %d" % [runed, BASE_THRESHOLD - HEX_SUBTRACTS])
	# BATCH FY — THE DORMANT READ, KEPT AND ASSERTED. Nothing writes `avatar_ruin`
	# since FX, and its read in `_ruin_threshold` stands for the next writer: set
	# by hand, it still installs its step. (FO's "rune AND capstone reads 3" arm
	# asked the capstone build, which no longer exists; its step now sits below
	# the floor and is driven in §1f, where that state belongs.)
	occ.rune_hex_deepen = 0
	occ.avatar_ruin = CAPSTONE_INSTALLS
	var cap_only: int = scene._ruin_threshold()
	ok(cap_only == CAPSTONE_INSTALLS,
		"§1d: the dormant `avatar_ruin` read no longer installs its step (reads %d, not %d) — the read site the next writer would reach has gone"
			% [cap_only, CAPSTONE_INSTALLS])
	occ.avatar_ruin = 0

	# ── (e) EZ §5's PROPERTY, ASKED OF EVERY STEP A LIVE PAYLOAD CAN INSTALL ─
	#
	# **THE ASSERTION IS NOT DELETED FOR HAVING HAD ITS SUBJECT CHANGED.** EZ §5
	# asserted the rune can never make a capstone holder's detonation SHALLOWER;
	# that is the property, and FO asked it of two builds, untalented and
	# capstone. **The capstone is gone, so FY asks it of the POPULATION instead**:
	# the base step, plus every step any node of the one tree or any rune payload
	# (retired included) writes into `avatar_ruin`. Today that is the base alone,
	# and the day a payload installs a step the property is asked of it without an
	# edit here — which is where a floor sitting on the rune's own result would
	# show up first.
	#
	# **AND THE HALF THE `mini` COULD NOT GIVE: IT IS WORTH SOMETHING.** FN
	# measured the rune at EXACTLY ZERO for a capstone holder and that is what FO
	# took. A property arm alone would pass on `mini` again, which satisfies
	# "never shallower" perfectly and pays nothing — so the STRICT inequality is
	# asserted on every step, and it is the arm that reds the day anything lowers
	# the threshold onto the floor.
	var steps: Array = [BASE_THRESHOLD]
	var raw_r: String = preload("res://battle_source.gd").get_file_as_string("res://data/runes.json")
	var runes_d: Dictionary = JSON.parse_string(raw_r) as Dictionary
	for nd in Talents.TREE:
		for v in _values_of_key((nd as Dictionary).get("payload", {}), "avatar_ruin"):
			if not steps.has(int(v)):
				steps.append(int(v))
	for rid in runes_d:
		for v in _values_of_key((runes_d[rid] as Dictionary).get("payload", {}), "avatar_ruin"):
			if not steps.has(int(v)):
				steps.append(int(v))
	ok(not steps.is_empty() and int(steps[0]) == BASE_THRESHOLD,
		"§1e: the population of steps does not start at the base %d (%s) — the arms below read nothing"
			% [BASE_THRESHOLD, str(steps)])
	var asked := 0
	for s in steps:
		occ.avatar_ruin = 0 if int(s) == BASE_THRESHOLD else int(s)
		occ.rune_hex_deepen = 0
		var bare: int = scene._ruin_threshold()
		occ.rune_hex_deepen = HEX_SUBTRACTS
		var held: int = scene._ruin_threshold()
		ok(held <= bare,
			"§1e: at a step of %d holding the rune made the hex SHALLOWER (%d > %d) — the fault the `mini` existed to stop"
				% [int(s), held, bare])
		ok(held < bare,
			"§1e: at a step of %d the rune is worth ZERO (%d == %d) — FN's hole is OPEN again"
				% [int(s), held, bare])
		ok(bare - held == HEX_SUBTRACTS,
			"§1e: at a step of %d the rune pays %d, not the same %d it pays every build"
				% [int(s), bare - held, HEX_SUBTRACTS])
		asked += 1
	occ.avatar_ruin = 0
	print("    §1e: CHECKED %d of %d live step(s) %s — the base, and every step a live payload installs"
		% [asked, steps.size(), str(steps)])

	# ── (f) THE FLOOR BITES, AND IT IS DRIVEN AT BOTH EDGES AND BELOW ───────
	#
	# Unreachable in the live game — nothing installs a step below 10 — so the
	# state is CONSTRUCTED rather than waited for. That is the whole point: the
	# floor guards a composition that does not exist YET. **BELOW THE FLOOR IT
	# RAISES THE STEP**, and since FY the retired capstone's 5 is such a step:
	# a holder of both would detonate LATER with the rune than without it. That is
	# the ruled floor's shape (FO's own arm raised a step of 1 to its floor), and
	# it is why §1c's writer arm reds before any live build can meet it.
	occ.rune_hex_deepen = HEX_SUBTRACTS
	occ.avatar_ruin = FLOOR + 1
	var edge: int = scene._ruin_threshold()
	ok(edge == FLOOR,
		"§1f: at a threshold of %d the subtraction reached %d — the floor did not bite"
			% [FLOOR + 1, edge])
	occ.avatar_ruin = FLOOR
	var atfloor: int = scene._ruin_threshold()
	ok(atfloor == FLOOR,
		"§1f: at the floor itself the subtraction read %d" % atfloor)
	occ.avatar_ruin = CAPSTONE_INSTALLS
	ok(scene._ruin_threshold() == FLOOR,
		"§1f: the retired capstone's step (%d), below the floor, read %d rather than the floor %d"
			% [CAPSTONE_INSTALLS, scene._ruin_threshold(), FLOOR])
	occ.avatar_ruin = 1
	ok(scene._ruin_threshold() == FLOOR,
		"§1f: a threshold BELOW the floor was not raised to it (%d) — `st %% step` is a division"
			% scene._ruin_threshold())
	ok(scene._ruin_threshold() > 0,
		"§1f: the threshold reached ZERO — `_gain_ruin`'s modulo would throw")
	occ.avatar_ruin = 0

	# ── (g) THE DETONATION ITSELF, NOT ONLY THE FUNCTION ────────────────────
	#
	# **A THRESHOLD FUNCTION RETURNING 8 IS NOT A HEX DETONATING AT 8.**
	# `_gain_ruin` arms on `st % step == 0`, so this walks real stacks onto a
	# real enemy and reads the primer. The control is the stack BEFORE it: at
	# seven the bomb must NOT be armed, or "primed at eight" is satisfied by a
	# mark that primes at every stack.
	var foes: Array = scene.get("enemies")
	ok(foes.size() >= 2, "§1g: the spawn returned %d enemies" % foes.size())
	if foes.size() < 2:
		return
	var foe: BattleUnit = foes[0]
	occ.rune_hex_deepen = HEX_SUBTRACTS
	for i in 7:
		scene._gain_ruin(foe, 1)
	ok(not foe.has_status("ruin_primed"),
		"§1g: SEVEN stacks primed the mark — the arm below proves nothing")
	scene._gain_ruin(foe, 1)
	ok(foe.has_status("ruin_primed"),
		"§1g: EIGHT stacks did not prime the mark — the subtraction never reached the fight")
	# AND THE CONTROL WITHOUT THE RUNE: ten, not eight.
	var foe2: BattleUnit = foes[1]
	occ.rune_hex_deepen = 0
	for _i in 8:
		scene._gain_ruin(foe2, 1)
	ok(not foe2.has_status("ruin_primed"),
		"§1g: eight stacks primed a mark with NO rune held — the arm above is not measuring the rune")
	for _i in 2:
		scene._gain_ruin(foe2, 1)
	ok(foe2.has_status("ruin_primed"),
		"§1g: ten stacks did not prime an unruned mark — the base threshold is not %d"
			% BASE_THRESHOLD)


# ═══ §2 — THE WIDE WATCH IS RETIRED, THE SHARED MARK REPLACES IT ══════════════

func _s2_data() -> void:
	print("\n§2 — the Wide Watch retired, the Shared Mark authored")
	var raw: String = preload("res://battle_source.gd").get_file_as_string("res://data/runes.json")
	var data: Dictionary = JSON.parse_string(raw) as Dictionary
	ok(data != null and data.has("wide_watch") and data.has("shared_mark"),
		"§2a: one of the two entries is missing from the rune file")
	if data == null or not data.has("wide_watch") or not data.has("shared_mark"):
		return

	# ── (a) RETIRED, AND KEPT — THE MELTED ARMOR CONTRACT, BOTH HALVES ──────
	#
	# **THE KEPT HALF IS ASSERTED AS HARD AS THE RETIRED HALF, AND IT IS THE ONE
	# A REPAIR WILL REACH FOR.** Retirement means it stops being OFFERED. A
	# saved run can be holding this rune right now, so `config`, `build` and the
	# read site all have to keep working — and the tempting green on the day
	# something reds is to delete the entry, the field or the arm in
	# `_sharpshooter_focus`. All three are pinned PRESENT here.
	var ww: Dictionary = data["wide_watch"]
	var r := String(ww.get("retired", ""))
	ok(r != "", "§2a: the Wide Watch carries no retirement string")
	ok(r.contains("BATCH FO"),
		"§2a: the retirement string names no batch — a retirement must be DECLARATIVE")
	ok(r.contains("LOST:"),
		"§2a: the retirement string names no LOSS — that is the record a future author needs")
	# BATCH FY §3 — THE REASON IS RESTATED, RULED BY THE DESIGNER: the Wide
	# Watch STAYS RETIRED, and the reason is now that its place is filled. FO's
	# string recorded "it was authored against a base a node already provided",
	# and FX deleted that node, so the string as written told a future author the
	# collision was still there. This arm used to require the string to NAME the
	# node (Overkill) it duplicated; it now requires the CURRENT reason — the
	# Shared Mark holds the slot — and that the restatement is dated. **The
	# negative anchor is paired with those two positive arms**: FO's sentence may
	# not stand in the string as a live reason, and the string must still say
	# what the rune is retired FOR. (Naming Overkill as history is allowed; the
	# string does, as a reason it records as VOID.)
	ok(r.contains("Shared Mark"),
		"§2a: the retirement string does not record the CURRENT reason — the Shared Mark holds the Wide Watch's place (FY §3)")
	ok(r.contains("BATCH FY"),
		"§2a: the retirement string does not date the restated reason — a retirement must be DECLARATIVE")
	ok(not r.contains("AUTHORED AGAINST A BASE A NODE ALREADY PROVIDED"),
		"§2a: the retirement string still offers FO's reason as live — that base was deleted at FX, and the sentence would send a future author looking for a collision that is not there")
	# **BATCH HC §1 — THE SCOPE MOVED WITH ALL 110, AND THE LINEAGE IT WAS
	# WRITTEN FOR IS KEPT BESIDE IT.** A retired entry's `spec:` scope became its
	# class's like every live one (FE §1's one-vocabulary ruling), and the lineage
	# is `written_for`, the history field. The arm still asks that the kept entry
	# is whole, now in the fields that carry it.
	ok(String(ww.get("name", "")) == "Wide Watch"
			and String(ww.get("scope", "")) == "class:hunter"
			and String(ww.get("written_for", "")) == "sharpshooter"
			and int(ww.get("price", 0)) == 100,
		"§2a: the retired entry lost its name, scope, lineage or price — a saved run holding it breaks")
	ok(((ww.get("payload", {}) as Dictionary).get("stat", {}) as Dictionary)
			.has("rune_wide_watch"),
		"§2a: the retired entry lost its payload — a saved run holding it installs nothing")
	ok(String(Runes.config("wide_watch").get("name", "")) == "Wide Watch",
		"§2a: `Runes.config` no longer resolves the retired id")
	ok(not (Runes.build("wide_watch").get("payload", {}) as Dictionary).is_empty(),
		"§2a: `Runes.build` no longer resolves the retired id")
	ok(Runes.is_retired("wide_watch"),
		"§2a: `Runes.is_retired` does not agree with the file")
	ok(not (Runes.rune_shape("wide_watch") as Array).is_empty(),
		"§2a: the retired entry lost its `RUNE_SHAPES` row — it reads as a lane-rule entry (check_et §1)")
	# THE READ SITE, WHICH NO DATA SWEEP CAN SEE.
	var bsrc: String = Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	ok(bsrc.contains("attacker.rune_wide_watch > 0"),
		"§2a: the Wide Watch's read site came out with its offer — a saved run holding it now pays NOTHING")
	var usrc: String = Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd"))
	ok(usrc.contains("var rune_wide_watch"),
		"§2a: `rune_wide_watch` is no longer declared — the retired payload lands nowhere")

	# ── (b) AND IT IS UNOFFERABLE, THROUGH THE ONE DOOR ─────────────────────
	#
	# **`eligible_ids` IS THE ONLY DOOR** — `generate` and `run_state.grant_rune`
	# both reach the authored pool through it. Asserted with its POSITIVE arm
	# beside it: a gate that only checked absence reads green on the day the
	# whole pool stops rolling.
	# BATCH GV — SEATED WITH HIS ENGINE RUNE EQUIPPED, as class selection hands
	# it (GK's rule for a hand-built lineage seat). The Shared Mark reads Lethal
	# Aim's Focus and is offered only while that engine is equipped
	# (`Runes.ENGINE_READ`), so the member without it asked this arm of nobody.
	var member := {"key": "hunter", "spec": "sharpshooter", "runes": [],
		"abilities": [], "earned_abilities": [], "bm_abilities": [],
		"engines": Runes.engine_pouch_for_spec("sharpshooter")}
	var offer: Array = Runes.eligible_ids(member, [])
	ok(not offer.has("wide_watch"),
		"§2b: the RETIRED Wide Watch is still offerable to a Sharpshooter")
	ok(offer.has("shared_mark"),
		"§2b: the Shared Mark is NOT offerable to a Sharpshooter — the whole pool may have stopped rolling (%d offered)"
			% offer.size())

	# ── (c) THE NEW ENTRY, AND EVERY TABLE IT OWES A ROW ────────────────────
	var sm: Dictionary = data["shared_mark"]
	ok(String(sm.get("name", "")) == "Shared Mark",
		"§2c: the rune is named `%s`" % sm.get("name", ""))
	# **BARE, NOT `Rune of the ...`.** All sixty live entries are bare and every
	# `Rune of the ...` in the file is retired; the brief's display heading is
	# not the authored name. Asserted as a POPULATION so the convention is what
	# is pinned, not this one string.
	var of_live := 0
	var live := 0
	var hf_live := 0
	var crest_live := 0
	var engines := 0
	var engines_of := 0
	for id in data:
		if (data[id] as Dictionary).has("retired"):
			continue
		# BATCH GK — THE ENGINE RUNES ARE LIVE AND WEAR `Rune of the …` BY THE
		# BRIEF: counted beside the pool, never inside it. Twenty-four since GO.
		if String((data[id] as Dictionary).get("engine", "")) != "":
			engines += 1
			if String((data[id] as Dictionary).get("name", "")).begins_with("Rune of the "):
				engines_of += 1
			continue
		live += 1
		# BATCH HF — its fifteen are written for no lineage, and are counted apart
		# so the trade this arm asks about is still FO's (they are bare too, and the
		# convention above binds them with the rest).
		# BATCH HO §3 — AND THE CREST'S TWO ARE COUNTED APART FROM BOTH: written for
		# no lineage and for no class, live, and bare-named with the rest.
		if Runes.is_party_scope(String((data[id] as Dictionary).get("scope", ""))):
			crest_live += 1
		elif String((data[id] as Dictionary).get("written_for", "")) == "":
			hf_live += 1
		if String((data[id] as Dictionary).get("name", "")).to_lower().begins_with("rune of"):
			of_live += 1
	ok(of_live == 0,
		"§2c: %d LIVE ordinary entries are named `Rune of the ...` — the bare convention is broken" % of_live)
	# **BATCH HF MOVED THE POOL 60 -> 75 AND NOT THE TRADE**: fifteen class runes
	# written for no lineage, so the pool written for a lineage is still FO's 60.
	# **BATCH HP MOVED THE CREST'S 2 -> 4 AND NOT THE TRADE**: three live crest runes
	# authored and Fellowship retired (HP §2, §3), none written for a lineage, so the
	# pool written for one is still FO's 60.
	# **BATCH JG MOVED THE CREST'S 4 -> 5 AND NOT THE TRADE**: Communion, written for no lineage.
	# **BATCH KB MOVED HF's 15 -> 17**: Common Foe and Pounce, the Tracker's and the Skirmisher's rules made ordinary.
	# **BATCH LP MOVED HF's 17 -> 20**: Red Sacrament, Seared Veins and Pale Prey, written for no lineage.
	# **BATCH LV MOVED HF's 20 -> 25 AND THE CREST'S 5 -> 6**: five class runes and Breaking Tide, none written for a lineage.
	ok(live == 91 and hf_live == 25 and crest_live == 6 and live - hf_live - crest_live == 60,
		"§2c: the live pool is %d (%d of them HF's, %d the crest's), not 60 + 25 + 6 — one out and one in was not the trade" % [live, hf_live, crest_live])
	# **BATCH LW MOVED THE ENGINES 24 -> 25**: the Rune of the Avenger (core). **BATCH LY: 25 -> 26**, the Butcher's. **BATCH LZ: 26 -> 27**, the Mender's.
	ok(engines == 27 and engines_of == engines,
		"§2c: ...and the twenty-seven ENGINE runes beside it all wear `Rune of the …`, the charter's names (%d of %d)"
			% [engines_of, engines])
	# BATCH HC §1 — the Hunter's since the spec scope went, written for the
	# Sharpshooter; offered only while Lethal Aim is slotted (`Runes.ENGINE_READ`).
	ok(String(sm.get("scope", "")) == "class:hunter"
			and String(sm.get("written_for", "")) == "sharpshooter",
		"§2c: the Shared Mark is scoped `%s`, written for `%s`" % [sm.get("scope", ""), sm.get("written_for", "")])
	# BATCH HK §3 — the flat price is 150g (ruled). (§2a's retired Wide Watch keeps
	# the 100 it was authored at: a retirement keeps its price.)
	ok(int(sm.get("price", 0)) == 150, "§2c: the Shared Mark is not the flat 150g")
	ok(not sm.has("condition")
			and not (sm.get("payload", {}) as Dictionary).has("condition"),
		"§2c: the Shared Mark carries a CONDITION — THRESHOLD and BREADTH are retired (FN)")
	ok(not sm.has("requires_ability"),
		"§2c: the Shared Mark requires an ability — it is a PASSIVE and reads the meter, not a card")
	ok((Runes.rune_shape("shared_mark") as Array) == ["PASSIVE"],
		"§2c: `RUNE_SHAPES` reads %s, not [PASSIVE]" % [Runes.rune_shape("shared_mark")])
	ok(Runes.RUNE_TAGS.has("shared_mark"),
		"§2c: the Shared Mark has no `RUNE_TAGS` row — `check_fe` §1 counts the table against the pool")
	ok(Runes.STAT_INT_KEYS.has("rune_shared_mark"),
		"§2c: `rune_shared_mark` is not in `STAT_INT_KEYS` — JSON's float would throw at spawn")
	ok(usrc.contains("var rune_shared_mark"),
		"§2c: `rune_shared_mark` is not declared on BattleUnit")
	# BATCH IJ §2 — read through the door a surface reads it by: its figure is a token since IJ.
	var d := String(Runes.config("shared_mark").get("desc", ""))
	ok(d.contains("5 Focus"),
		"§2c: the card does not state what an ally's blow is worth — reads `%s`" % d)
	ok(d.contains("ally"),
		"§2c: the card does not say ALLY, which is the word the code implements — reads `%s`" % d)
	ok(bsrc.contains("const SHARED_MARK_FOCUS := 5"),
		"§2c: the card's 5 and the code's magnitude have parted")


func _s2_driven() -> void:
	print("\n§2 — the Shared Mark, driven on a live board")
	var built: Dictionary = Runes.build("shared_mark")
	built["equipped"] = true
	# BATCH HS — THE BLOWS BELOW ARE MADE TO LAND (the fixture's deterministic seat):
	# §2d asks what an ally's LANDED blow on the mark pays, and with the dice free the
	# opening blow can miss. HR's dice landed it; HS's generator change (no event in the
	# run's first three nodes) moved the dice every fresh run is dealt, and it missed —
	# 0 Focus where 5 was owed. ATTRIBUTED BY A STUB: HS's game with that one line set
	# back to HR's read this gate 90 / 0, message for message. HR §6's rule: construct
	# the state the arm asks about, never wait for a lucky draw.
	var scene: Node = await Gate.spawn(self, DRIVE,
		{"party": {int(SEAT["sharpshooter"]): {"runes": [built]}}, "deterministic": true})
	var heroes: Array = scene.get("heroes")
	var foes: Array = scene.get("enemies")
	ok(heroes.size() >= 4 and foes.size() >= 2,
		"§2d: the spawn returned %d heroes and %d enemies" % [heroes.size(), foes.size()])
	if heroes.size() < 4 or foes.size() < 2:
		return
	var ss: BattleUnit = heroes[int(SEAT["sharpshooter"])]
	var ally: BattleUnit = heroes[int(SEAT["occultist"])]
	var bm: BattleUnit = heroes[int(SEAT["beastmaster"])]
	var mark: BattleUnit = foes[0]
	var other: BattleUnit = foes[1]
	# **THE MARK IS TOPPED UP BEFORE EVERY ARM, AND THAT IS NOT COSMETIC.** Eight
	# blows land on one raider below; a mark that DIES mid-section reads exactly
	# like the rune paying nothing — `_sharpshooter_focus` takes the
	# `victim.dead` branch and `last_attack_target` is nulled — and every arm
	# after it would fail for a reason that has nothing to do with the rune.

	# **THE SEATING IS ASSERTED, NOT ASSUMED.** A probe pointed at the wrong
	# seat reads exactly like the rune paying nothing, and that is how this arm
	# failed first.
	ok(ss.has_engine("lethal_aim"),
		"§2d: seat %d is not the Sharpshooter (engines `%s`)" % [int(SEAT["sharpshooter"]),
			str(ss.engines)])
	ok(ss.second_resource_name == "Focus",
		"§2d: the holder's meter is `%s`, not Focus" % ss.second_resource_name)
	ok(ss.rune_shared_mark == 1,
		"§2d: the rune did not reach the spawned hero (`rune_shared_mark` = %d)"
			% ss.rune_shared_mark)
	var pay: int = scene.get("SHARED_MARK_FOCUS")

	# ── (d) AN ALLY WORKS THE MARK ──────────────────────────────────────────
	_revive(mark, other)
	ss.last_attack_target = mark
	ss.second_resource = 0
	await scene._resolve(ally, ally.abilities[0], mark, "good")
	var on_mark: int = ss.second_resource
	ok(on_mark == pay,
		"§2d: an ally striking the mark paid %d Focus, not %d" % [on_mark, pay])

	# ── THE CONTROL, AND IT IS THE SAME BLOW AT A DIFFERENT BODY ────────────
	#
	# **WITHOUT THIS THE ARM ABOVE PASSES ON A RUNE THAT PAYS ON EVERY ATTACK.**
	# The clause is not "an ally attacks"; it is "an ally attacks THE ENEMY HE
	# LAST ATTACKED", and only the pair separates the two.
	_revive(mark, other)
	ss.last_attack_target = mark
	ss.second_resource = 0
	await scene._resolve(ally, ally.abilities[0], other, "good")
	ok(ss.second_resource == 0,
		"§2d: an ally striking a DIFFERENT enemy paid %d Focus — the rune is not reading the mark"
			% ss.second_resource)

	# ── AND THE HOLDER'S OWN BLOW IS PAID ONCE ──────────────────────────────
	#
	# `_sharpshooter_focus` already pays him for working his own mark. A hook
	# that did not exclude the holder would pay that PLUS the rune and would read
	# as the rune working — a second write site for one event, wearing a rune's
	# name. **THE COMPARISON IS THE SAME BLOW WITH THE RUNE OFF, NOT A NUMBER**:
	# the engine's own magnitude is `20 + muscle_memory_ranks`, and pinning it
	# here would put a second copy of a talent's value in a rune's gate.
	_revive(mark, other)
	ss.last_attack_target = mark
	ss.second_resource = 0
	await scene._resolve(ss, ss.abilities[0], mark, "good")
	var own_with: int = ss.second_resource
	ss.rune_shared_mark = 0
	_revive(mark, other)
	ss.last_attack_target = mark
	ss.second_resource = 0
	await scene._resolve(ss, ss.abilities[0], mark, "good")
	var own_without: int = ss.second_resource
	ss.rune_shared_mark = 1
	ok(own_without > 0,
		"§2d: the holder's own blow on his own mark paid NOTHING even with the rune off — the engine is not being reached and the arm below is vacuous")
	ok(own_with == own_without,
		"§2d: the holder's own blow paid %d holding the rune against %d without it — one event, paid twice"
			% [own_with, own_without])

	# ── (e) AND WITHOUT THE RUNE, NOTHING ───────────────────────────────────
	ss.rune_shared_mark = 0
	_revive(mark, other)
	ss.last_attack_target = mark
	ss.second_resource = 0
	await scene._resolve(ally, ally.abilities[0], mark, "good")
	ok(ss.second_resource == 0,
		"§2e: an ally's blow paid %d Focus with the rune NOT held — the arms above are not measuring the rune"
			% ss.second_resource)
	ss.rune_shared_mark = 1

	# ── (f) `_gain_focus` IS THE ONLY WAY IN, PROVED BEHAVIOURALLY ──────────
	#
	# **A SOURCE READ WOULD ONLY SAY THE CALL IS SPELLED THERE.** Spray of
	# Arrows caps the meter at 50 inside `_gain_focus` and nowhere else, so a
	# rune writing `second_resource` directly would sail past it. The meter is
	# parked ON the cap and an ally then works the mark: through the engine it
	# cannot move, and around it, it would.
	ss.spray = 1
	ok(scene._focus_cap(ss) == 50,
		"§2f: the Spray ceiling read %d, not 50 — the control below cannot bind"
			% scene._focus_cap(ss))
	_revive(mark, other)
	ss.second_resource = 50
	ss.last_attack_target = mark
	await scene._resolve(ally, ally.abilities[0], mark, "good")
	ok(ss.second_resource == 50,
		"§2f: an ally's blow pushed the meter to %d THROUGH the Spray ceiling — the rune has its own write site"
			% ss.second_resource)
	# THE POSITIVE ARM: with the ceiling gone the same blow pays. Without it the
	# arm above passes on a rune that pays nothing at all.
	ss.spray = 0
	_revive(mark, other)
	ss.second_resource = 50
	ss.last_attack_target = mark
	await scene._resolve(ally, ally.abilities[0], mark, "good")
	ok(ss.second_resource == 50 + pay,
		"§2f: with the ceiling lifted the same blow read %d, not %d" % [
			ss.second_resource, 50 + pay])

	# ── (g) THE COMPANION ARM, MEASURED ON A LIVE BODY ──────────────────────
	#
	# **DK §1's RULE MET WITH A MEASUREMENT RATHER THAN WITH AN ARGUMENT.**
	# *Ally* is heroes AND companions, a beast's blows go through
	# `_companion_hit` and never enter the hero strike loop, and a widening that
	# changes no measurement is worse than the narrow word. This party is
	# ILLEGAL — two Hunter lineages — and that is stated rather than hidden: no run
	# reaches it, and the fixture is what makes the arm drivable at all.
	# **BATCH HD §2 — REPAIRED: WHAT MAKES IT UNREACHABLE IS A DOOR, NOT THE PARTY'S
	# SHAPE.** This asked that both lineages were the Hunter's, which stayed true
	# while it stopped being the reason: engines are held, not born (GK), so from GK
	# to HB one Hunter could slot Lethal Aim and Pack Bond together and field a
	# companion beside his own Focus — REACHABLE — while this read green. Since HB
	# the Focus engine dismisses the pet, so the one hero of a party who can call a
	# companion is refused it while he holds Focus. Asserted at that door: the
	# engine dismisses, the kit it opens with has no pet card, and the summon door
	# refuses him — each beside the positive arm, a Pack Bond Hunter who is not
	# refused.
	ok(Classes.dismisses_pet(["lethal_aim"]) and Classes.dismisses_pet(["pack", "lethal_aim"])
			and not Classes.dismisses_pet(["pack"]),
		"§2g: the Focus engine no longer dismisses the pet (alone %s, beside Pack Bond %s; Pack Bond alone %s) — a companion can stand beside a Focus holder in a legal run" % [
			Classes.dismisses_pet(["lethal_aim"]), Classes.dismisses_pet(["pack", "lethal_aim"]),
			Classes.dismisses_pet(["pack"])])
	ok(not Classes.class_kit_names_for("hunter", ["lethal_aim"]).has(Classes.PET_CARD)
			and Classes.class_kit_names_for("hunter", ["pack"]).has(Classes.PET_CARD),
		"§2g: a Focus holder's kit %s / a Pack Bond Hunter's %s — the pet card is not where the dismissal says" % [
			str(Classes.class_kit_names_for("hunter", ["lethal_aim"])),
			str(Classes.class_kit_names_for("hunter", ["pack"]))])
	var cw: Ability = Classes.pool_ability("Call the Wilds")
	ss.resource = 99999
	ss.cooldowns.clear()
	bm.resource = 99999
	bm.cooldowns.clear()
	ok(cw != null and not bool(scene._ability_usable(ss, cw)) and bool(scene._ability_usable(bm, cw)),
		"§2g: the summon door — a Focus holder %s, a Pack Bond Hunter %s — must refuse the first and open for the second" % [
			"refused" if cw != null and not bool(scene._ability_usable(ss, cw)) else "ADMITTED",
			"admitted" if cw != null and bool(scene._ability_usable(bm, cw)) else "REFUSED"])
	ok(bm.has_engine("pack"),
		"§2g: seat %d is not the Beastmaster (engines `%s`)" % [int(SEAT["beastmaster"]),
			str(bm.engines)])
	await scene._do_summon(bm, "canis")
	var comps: Array = scene.get("companions")
	ok(comps.size() >= 1, "§2g: no companion was summoned (%d)" % comps.size())
	if comps.size() < 1:
		return
	var beast: BattleUnit = comps[0]
	ok(beast.is_companion,
		"§2g: the summoned body is not flagged as a companion — the arm is driving a hero")
	_revive(mark, other)
	ss.second_resource = 0
	ss.last_attack_target = mark
	await scene._companion_hit(beast, mark, 5.0, 0)
	ok(ss.second_resource == pay,
		"§2g: a COMPANION striking the mark paid %d Focus, not %d — the card says ALLY and the code implements HERO"
			% [ss.second_resource, pay])
	_revive(mark, other)
	ss.second_resource = 0
	ss.last_attack_target = mark
	await scene._companion_hit(beast, other, 5.0, 0)
	ok(ss.second_resource == 0,
		"§2g: a companion striking a DIFFERENT enemy paid %d Focus" % ss.second_resource)


# ═══ §3 — THE `Overkill` COLLISION, AND THE NODE THE WIDE WATCH'S RETIREMENT NAMES
#
# **THIS BATCH RULED ON NOTHING HERE AND THE GATE IS WHY THE FINDING SURVIVES.**
# A collision reported in a batch report is a collision nobody reads again —
# `docs/reports/` is the one file class no instrument covers.
#
# ── BATCH FX: EIGHT OF THIS SECTION'S NINE CHECKS ARE DELETED UNDER DG §2 ─────
# They asserted the COLLISION ITSELF, off the twelve spec trees: that exactly two
# talent nodes were named `Overkill` (1); that their ids were `bz_warcry` and
# `ss_overkill` (1), in the Berserker's and the Sharpshooter's trees (1); that the
# two ids were distinct, which is what made it a label collision and not a break
# (1); that the Sharpshooter's sat in his `Penetration` lane (1) and that his tree
# still had a `Precision` lane for the note-needles to mean anything (1); and, off
# the note that sat beside `bz_warcry` in `talents.gd`, that the note named
# Penetration and never Precision (2). **FX deleted the twelve spec trees**: both
# nodes, both lanes and the note are gone, the one tree has no lanes, and no node
# of it is named `Overkill`. There is no collision left and nothing to re-point
# those eight at. **The RECORD of the collision outlives it**: `CLAUDE.md` still
# carries "`Overkill` IS TWO LIVE TALENT NODES AT ROW 7 IN TWO TREES", which is
# now false — the drift these arms were written to surface. It is REPORTED, not
# asserted, because that file is not this gate's to correct.
#
# ── THE NINTH CARRIES THE STATE FX LEFT, AND IT IS THE TRIPWIRE ──────────────
# It ties §3 to §2. The Wide Watch was retired at FO because the Sharpshooter's
# Overkill already kept his Focus "in FULL" through a kill — the rune's whole
# clause by a different route. **That reason went with `ss_overkill` at FX.** No
# node of the one tree carries the clause, by its text or by its `overkill`
# field (whose read sites stand, dormant, in the kill carry and in
# `_sharpshooter_focus`), and no rune writes `overkill` — so the clause now lives
# ONLY on the retired rune, whose kept half §2a still pins. **BATCH FY §3 RULED
# THAT IT STAYS RETIRED** (the designer): the Shared Mark holds its place, and
# that is the reason §2a now requires the string to record. This arm still
# asserts the present truth, and the day a node or rune carries the clause again
# it reds: a duplicate of the retired rune's clause is live, which is FO's reason
# arriving back beside FY's.

func _s3_the_collision() -> void:
	print("\n§3 — the node the Wide Watch's retirement names, asked of the one tree")
	var raw: String = preload("res://battle_source.gd").get_file_as_string("res://data/runes.json")
	var runes: Dictionary = JSON.parse_string(raw) as Dictionary
	var carriers: Array = []
	for nd in Talents.TREE:
		var node := nd as Dictionary
		if String(node.get("desc", "")).contains("Focus in FULL") \
				or _writes_key(node.get("payload", {}), "overkill"):
			carriers.append("node:" + String(node.get("id", "")))
	for rid in runes:
		if _writes_key((runes[rid] as Dictionary).get("payload", {}), "overkill"):
			carriers.append("rune:" + String(rid))
	ok(carriers.is_empty(),
		"§3: %s carry Overkill's Focus clause again — the retired Wide Watch's clause is live elsewhere, which is FO's reason for retiring it arriving back beside FY's (its place is filled)"
			% [carriers])
	print("    Overkill's Focus clause: carried by %s — it lives only on the retired Wide Watch"
		% ("no node of the one tree and no rune" if carriers.is_empty() else ", ".join(carriers)))


# Does any dictionary inside this payload carry `key`? A payload can nest
# (`also`, `upgrade`), so the walk is recursive. BATCH FX — §1c and §3 ask it of
# every node of the one tree and every rune payload.
func _writes_key(o, key: String) -> bool:
	if o is Dictionary:
		if (o as Dictionary).has(key):
			return true
		for k in o:
			if _writes_key(o[k], key):
				return true
	elif o is Array:
		for x in o:
			if _writes_key(x, key):
				return true
	return false


# Every value a payload writes into `key`, walked the way `_writes_key` walks.
# BATCH FY — §1e asks the property of every step a live payload installs, so it
# needs the values, not only whether one exists.
func _values_of_key(o, key: String) -> Array:
	var out: Array = []
	if o is Dictionary:
		if (o as Dictionary).has(key):
			out.append((o as Dictionary)[key])
		for k in o:
			if String(k) != key:
				out.append_array(_values_of_key(o[k], key))
	elif o is Array:
		for x in o:
			out.append_array(_values_of_key(x, key))
	return out


# The ordinal the card writes a step in — "every 8th", "every 3rd".
func _ordinal(n: int) -> String:
	var suffix := "th"
	if n % 100 < 11 or n % 100 > 13:
		match n % 10:
			1: suffix = "st"
			2: suffix = "nd"
			3: suffix = "rd"
	return "%d%s" % [n, suffix]


# Both bodies back to full and alive before an arm. `check_dj` §1's idiom.
func _revive(a: BattleUnit, b: BattleUnit) -> void:
	for u in [a, b]:
		if u == null:
			continue
		u.dead = false
		u.hp = u.max_hp
