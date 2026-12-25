# test_batch_cd.gd — HYGIENE: the dead test symbols, and the draft target.
# Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_cd.gd
#
# NO --quit-after: it kills a --script run mid-way and prints nothing (the AN
# gotcha). Nothing here spawns a scene or touches an autoload, so the whole
# suite is safe in `_initialize`.
#
# BATCH DE — THE COUNT DIFFER HAS LEFT THIS FILE, AND THAT IS THE WHOLE BATCH.
#
# §1 USED TO SPAWN FORTY-FIVE CHILD GODOTS from inside a suite the battery was
# itself running — the battery inside the battery — because a GDScript runtime
# error is invisible to the suite it happens in and the only instrument that
# sees a throw is stderr. It cost about 22 minutes and took the run from 29.6
# minutes to roughly 50. DD widened it from five suites to forty-five and the
# price went up with the coverage, WHICH IS THE TELL: a suite that spawns suites
# squares the work when you widen it, so the instrument got more expensive
# exactly as it got more useful.
#
# DE ASKED WHAT THIS FILE DID THAT THE RUNNER COULD NOT, AND FOR THAT HALF THE
# HONEST ANSWER WAS NOTHING. `run_battery.sh` already spawns every target and
# already captures every stream, stderr included (`>"$log" 2>&1`); it already
# greps the same three count shapes and already counts the same two throw
# markers. The only thing it did not do was COMPARE — and comparing this run's
# counts to recorded ones is a property of the RUN, not of any suite in it. So
# the differ is `check_de.gd` now: a post-pass that reads the logs the runner
# has already written, spawns nothing, and cannot nest because reading a file is
# not running a suite. The baselines are `baselines.json`.
#
# WHAT STAYED, AND WHY IT HAD TO. The other three sections are not the differ
# and the runner cannot do them: they read the project's SOURCE and its DATA —
# the dead symbols pinned absent across the test tree, the draft target stated
# in four documents, and the pools measured through `Classes`. A shell runner
# has no `Classes` and no opinion about prose. They are assertions about the
# tree, they belong in a suite, and this is that suite.
#
# THIS FILE IS WATCHED BY `check_de` NOW, WHICH THE OLD DESIGN COULD NOT DO:
# `baselines.json` could never hold `test_batch_cd.gd`, because a suite that
# drives itself does not terminate. A post-pass has no such hazard.
extends SceneTree

# BATCH HH §2 — for `Fixture.one_pool_a_class`, the fact the per-shelf floor in §2
# was retired onto; nothing else here reaches the fixture.
const Fixture = preload("res://suite_fixture.gd")

# Every site that was aborting, by the symbol that aborted it. Pinned ABSENT
# from the test tree so the same dead name cannot come back in a sixth suite.
const DEAD_TEST_SYMBOLS := ["award_talent_points", "award_spec_point",
	"start_rune_enabled"]

# §2's arithmetic, transcribed once so every check below reads the same table.
#
# BATCH DO MOVED THE TARGET FOR THE FIRST TIME SINCE CI, AND IT IS NO LONGER A
# FLAT MULTIPLE. Twenty-two talent nodes GRANTED an ability; the charter now
# forbids that outright, so all twenty-two cards moved into their spec's draft
# pool instead of being deleted. THE FLOOR IS STILL EIGHT EVERYWHERE — no pool
# lost anything — but nine specs are DEEPER than eight now and three are not,
# so the per-spec expectation is a TABLE rather than one number. Writing it as
# `12 * 8` again would be the CI-era shape re-asserted over a tree that has
# moved past it, which is the exact fault this file exists to catch.
# BATCH DX §1 — THESE THREE ARE THE PROJECT'S ONLY SURVIVING EQUALITY AGAINST
# THE DRAFT, AND THAT IS THE RULING RATHER THAN AN OVERSIGHT.
#
# The draft GROWS: DO added twenty-two, DR a net +1, DS six. Until DX the total
# was pinned as an EQUALITY at **forty-one sites across thirteen files** — `>=`
# nowhere — so every one of those three batches had to hand-bump a dozen files
# at once, and a batch that forgot one would read as a regression rather than as
# a bump owed. That is CD §1's fault, and `check_dv` §4's changelog span was the
# sixth instance of it. **THIRTY-FIVE OF THEM ASSERT A FLOOR NOW, ACROSS TWELVE
# FILES; the six that remain are the six below and they are all in this one.**
#
# THE EQUALITY STAYS HERE BECAUSE THIS FILE IS THE AUTHORITY AND BECAUSE ONE OF
# THEM IS WORTH HAVING. A floor cannot see a card ARRIVING, and a card arriving
# unannounced is exactly what `PER_SPEC_DEPTH` exists to force a batch to state.
# So the signal is kept — at ONE site, beside the table a new card must move
# anyway, where the failure costs one edit in one file instead of thirty-five
# across twelve. **A STALENESS TRIPWIRE IS A SINGLE INSTRUMENT WHOSE MESSAGE SAYS
# THE GROUND MOVED**; thirty-five copies of one is not a tripwire, it is a tax.
const SPEC_TARGET := 159     # the twelve pools, summed from PER_SPEC_DEPTH — 129 until GS, 158 until HB, 159 until HL, 158 until IF
const CLASS_TARGET := 25     # summed from PER_CLASS_DEPTH — 25 until GN, 20 until JQ, 22 until LV
const DRAFT_TARGET := 184    # 159 + 25 (181 until LV, 179 until HL §1, 178 until IF §2, 179 until JQ)
const SPEC_FLOOR := 8        # CI's flat eight a shelf; asserted until HH §2, printed since (see §2)
# What each spec drafts from now. The nine that grew are the nine that HAD an
# ability-granting talent node; beastmaster, sharpshooter and mystic had none,
# which is why they alone still read eight.
const PER_SPEC_DEPTH := {
	# BATCH DR: the Swordmaster 10 -> 12 (§4's two new cards) and the Cryomancer
	# 12 -> 11 (§2 retired Flash Freeze). This table is the ONE authoritative
	# per-spec depth in the project; every other suite asserts the FLOOR and the
	# TOTAL, which is why those two movements cost one edit here and not twelve.
	# BATCH DS: the three HUNTER pools 8 -> 10, two cards apiece. They were the
	# three SHALLOWEST in the game and the only three still reading CI's flat
	# eight, because their trees granted nothing DO could move. **THE FLOOR IS
	# UNCHANGED AT EIGHT AND IS NOW SLACK EVERYWHERE** — the Warden's nine is
	# the shallowest pool in the game now — and it stays there deliberately:
	# `SPEC_FLOOR` catches a pool that EMPTIES, and ratcheting it to nine would
	# buy nothing but a re-edit next time a pool moves. (**SINCE HH §2 IT CATCHES
	# NOTHING AND IS PRINTED**: a class's shelves are one pool since GP, so a pool
	# emptying is this table's equality and the class floors' to catch — §2 says why.)
	# BATCH DY §1: the WARDEN 9 -> 10 (Rallying Shout), the ARCANIST 10 -> 12
	# (Arcane Surge and Reality Fracture) and the DEVOUT 10 -> 11 (Divine
	# Wrath). All four cards came OUT OF THE VAULT rather than being authored —
	# they were listed only in `CLASS_POOLS`, which had no exit, and DY §3
	# deleted that container behind them. **THE WARDEN WAS THE SHALLOWEST POOL
	# IN THE GAME AT NINE AND IS NOT ANY MORE**; ten is the floor across the
	# board now, and `SPEC_FLOOR` stays at EIGHT for the reason below.
	# BATCH GS §1: EVERY SHELF GREW, AND NOTHING WAS AUTHORED. An engine brings
	# only what it cannot run without, so each card a lineage opened with that is
	# neither its engine's enabler nor a class-kit card went onto its shelf — 29,
	# the four basics that were a lineage's override among them: the Berserker
	# +2, the Warden +1, the Swordmaster +2, the Pyromancer +3, the Cryomancer +3,
	# the Arcanist +4, the Holy +4, the Devout +2, the Occultist +3, the
	# Beastmaster +2, the Sharpshooter +2 and the Survivalist +1.
	# BATCH HB §2: THE SURVIVALIST 11 -> 12, AND NOTHING WAS AUTHORED. Tripwire
	# left the Hunter's class kit when Summon Companion took its slot, and it
	# lands on the shelf of the lineage that defines it — GS's rule: a card that
	# stops travelling lands on its lineage's shelf, never nowhere.
	# BATCH HL §1: THE SWORDMASTER 14 -> 13, AND NOTHING WAS RETIRED. Guard Change
	# travels with the Stances again (the designer took the engine in play and
	# could not change stance), and an enabler is in no pool — the table's own
	# rule, pointed the other way: a card that starts travelling leaves its shelf.
	# BATCH IF §2: THE PYROMANCER 16 -> 17 — Smoulder, the designer's card, authored on
	# his shelf (a fire card; drawn by every Mage, the pool being one since GP).
	"berserker": 12, "warden": 11, "swordmaster": 13,
	"pyromancer": 17, "cryomancer": 14, "arcanist": 16,
	"holy": 14, "inquisitor": 13, "occultist": 13,
	"beastmaster": 12, "sharpshooter": 12, "mystic": 12,
}
# **BATCH DY §1 — THE CLASS HALF STOPPED BEING A FLAT MULTIPLE, SO IT BECAME A
# TABLE TOO.** `CLASS_TARGET` was written `4 * 6` and asserted as such; Mana
# Shield takes the Mage pool to SEVEN, so that arithmetic is the CI-era shape
# re-asserted over a tree that has moved past it — the exact fault the header
# above names for the SPEC half. It is the same repair DO made there: one
# authoritative table, summed, with every other suite asserting the FLOOR.
# `CLASS_FLOOR` is a floor for `SPEC_FLOOR`'s reason — it catches a pool that
# EMPTIES rather than tracking the deepening. It stood at SIX until GN.
# **BATCH GN MOVED IT BY RULING, AND THE FLOOR WITH IT.** Five class-wide cards
# went into the class kits (`Classes.CLASS_KITS`): Nexus Ward and Magic Missiles
# out of the Mage pool (7 -> 5), Ministration, Unburden and Consecration out of
# the Cleric's (6 -> 3). No card was deleted. `CLASS_FLOOR` follows the
# shallowest pool the ruling leaves, three, for the reason it always had.
# **BATCH HI FOLDED THE FLOOR** into `Fixture.class_pool_floors` (§2): `CLASS_FLOOR`
# floors nothing now and is kept only as `PER_CLASS_DEPTH`'s lookup default.
# **BATCH JQ MOVED IT: the Warrior 6 -> 7 and the Cleric 3 -> 4**, two cards authored for the designer's answers to the
# warband — Read the Tell on the Warrior's class shelf, Forsake on the Cleric's. No card was moved or deleted.
# **BATCH LV MOVED IT: the Cleric 4 -> 6 and the Hunter 6 -> 7**, the designer's three (`design/content-designs.md`): Brand of
# Judgment and Bloom, and Tar Pit.
const PER_CLASS_DEPTH := {
	"warrior": 7, "mage": 5, "cleric": 6, "hunter": 7,
}
const CLASS_FLOOR := 3
# BATCH DO DELETED `DEEP_SPECS`, AND DELETED IT RATHER THAN LEAVING IT.
# It listed all twelve specs and existed only to answer "eight or five?" — a
# question CI ended and DO replaced outright with `PER_SPEC_DEPTH` above. A
# const nothing reads is the dead symbol this very file sweeps for.

# The forms the dead denominator was written in, across four files. Matched as
# PHRASES rather than as the bare number, for the reason at `_target` below.
const STALE_TARGET_PHRASES := ["of ~96", "of a target ~96", "target of ~96",
	"of about ninety-six", "OF ~96"]

var checks := 0
var fails: Array = []


func _initialize() -> void:
	_dead_calls()
	_target()
	_pools()
	for m in fails:
		print("FAIL: " + m)
	print("test_batch_cd: %d checks / %d failures" % [checks, fails.size()])
	quit()


func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails.append(msg)


func _src(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return "" if f == null else preload("res://battle_source.gd").get_file_as_string(path)


# §2's half of the same problem, from the documentation side: CD's own
# correction has to WRITE `~96` in order to say it is dead, so what is banned is
# the PHRASE that states a target rather than the string.
func _states_stale_target(text: String, phrase: String) -> bool:
	return text.to_lower().contains(phrase.to_lower())


# COMMENTS AND STRING LITERALS ARE STRIPPED BEFORE §1'S SWEEP, AND THAT IS
# LOAD-BEARING RATHER THAN TIDY — Batch BS learned it the expensive way and this
# batch would have re-learned it. Every one of CD's five repairs NAMES the dead
# symbol on purpose: in a tombstone comment saying why it went, and in a
# `has_method("...")` assertion pinning it absent. A bare `contains` therefore
# flags exactly the code that is correct, and the obvious "fix" is to delete the
# line that tells the next author not to bring the call back.
#
# What can actually throw is a CALL, so a call is what is searched for. Handles
# `#` inside a string and `\"` inside one; the project uses no single-quoted or
# triple-quoted literals (checked, not assumed).
func _code_only(src: String) -> String:
	var out := ""
	var in_str := false
	var in_comment := false
	var i := 0
	while i < src.length():
		var c := src[i]
		if in_comment:
			if c == "\n":
				in_comment = false
				out += c
		elif in_str:
			if c == "\\":
				i += 1
			elif c == "\"":
				in_str = false
		elif c == "\"":
			in_str = true
		elif c == "#":
			in_comment = true
		else:
			out += c
		i += 1
	return out


# Every test_*.gd and check_*.gd in the project root. Read off the DIRECTORY
# rather than from a list, so a suite added later is covered by doing nothing.
func _test_tree() -> Array:
	var out: Array = []
	var d := DirAccess.open("res://")
	if d == null:
		return out
	for f in d.get_files():
		if (f.begins_with("test_") or f.begins_with("check_")) and f.ends_with(".gd"):
			out.append(String(f))
	out.sort()
	return out


# ---------- §1: and the dead names cannot come back ----------

func _dead_calls() -> void:
	print("\n§1 the dead names resolve nowhere in the test tree")
	var tree := _test_tree()
	ok(tree.size() >= 43, "the test tree holds %d suites to sweep" % tree.size())
	ok(tree.has("test_batch_cd.gd"), "...including this one")
	for sym in DEAD_TEST_SYMBOLS:
		var carriers: Array = []
		for f in tree:
			if _code_only(_src("res://" + f)).contains("." + sym + "("):
				carriers.append(f)
		ok(carriers.is_empty(),
			"`%s` is CALLED by no suite (found in: %s)" % [sym, ", ".join(carriers)])
	# THE POSITIVE CONTROL, because a sweep that can only pass is a gap (BQ's
	# rule, and CB's own harness lesson): the stripper must still SEE a call.
	# `_code_only` returning "" would make every line above pass forever.
	ok(_code_only("run.award_talent_points(\"boss\")").contains(".award_talent_points("),
		"the sweep can see a real call")
	ok(not _code_only("# run.award_talent_points(\"boss\")")
		.contains(".award_talent_points("), "...and not one inside a comment")
	ok(not _code_only("ok(run.has_method(\"award_talent_points\"))")
		.contains("award_talent_points"), "...nor one inside a string literal")
	# The other half of the same question, at the source of truth: the deleted
	# names are still deleted. test_batch_bm pins this against run_state; it is
	# repeated here because §1's repairs are only correct while it holds.
	var rs := _src("res://scripts/run_state.gd")
	ok(not rs.contains("func award_talent_points"),
		"BM's deletion stands: run_state defines no award_talent_points")
	ok(not rs.contains("func award_spec_point"),
		"...nor award_spec_point")
	ok(not rs.contains("func start_rune_enabled"),
		"AN's deletion stands: run_state defines no start_rune_enabled")
	ok(rs.contains("func bank_zone_boss_points"),
		"...and the ONE live door, bank_zone_boss_points, is present")


# ---------- §2: the draft target ----------

func _target() -> void:
	print("\n§2 the draft target is %d, and ~96 is stated nowhere live" % DRAFT_TARGET)
	# The arithmetic itself, so a later batch moving the target has to move a
	# number here and read the reason beside it.
	# The table and the total must agree, or one of them is a stale copy.
	var depth_sum := 0
	for k in PER_SPEC_DEPTH:
		depth_sum += int(PER_SPEC_DEPTH[k])
	var class_sum := 0
	for k2 in PER_CLASS_DEPTH:
		class_sum += int(PER_CLASS_DEPTH[k2])
	ok(PER_SPEC_DEPTH.size() == 12, "the depth table names all twelve specs")
	ok(SPEC_TARGET == depth_sum,
		"the spec pool target is the table summed (%d)" % depth_sum)
	ok(PER_CLASS_DEPTH.size() == 4, "the class depth table names all four classes")
	ok(CLASS_TARGET == class_sum,
		"the class-wide target is ITS table summed (%d) — it is no longer 4 x 6 (DY §1)" % class_sum)
	ok(DRAFT_TARGET == SPEC_TARGET + CLASS_TARGET,
		"the draft target is %d + %d = %d" % [SPEC_TARGET, CLASS_TARGET, DRAFT_TARGET])
	# THE LIVE SITES. `~96` came from an older assumption of six spec cards per
	# spec; CB completed the Mage at EIGHT and test_batch_bt has asserted depth
	# 8 ever since, so the tests have encoded the right figure while the prose
	# contradicted it. These are the files a reader treats as current truth.
	# WHAT IS BANNED IS THE STALE DENOMINATOR, NOT THE STRING. CD's own
	# corrections have to NAME `~96` to say it is dead — in classes.gd, in
	# CLAUDE.md and in the changelog — so a bare `contains("~96")` fails against
	# the very text that fixes the problem, and the obvious repair is to delete
	# the correction. The discriminating form is the phrase that STATES a
	# target: "of ~96", "of a target ~96", "of about ninety-six".
	for phrase in STALE_TARGET_PHRASES:
		ok(not _states_stale_target(_src("res://docs/master.html"), phrase),
			"master.html states no \"%s\"" % phrase)
	# master.html is CURRENT TRUTH ONLY — no history lives in it by standing
	# rule — so there it can be held to the stricter form: the string at all.
	var master := _src("res://docs/master.html")
	ok(not master.contains("~96"), "master.html carries no ~96 at all")
	# **BATCH DY §1 — THE NEEDLES ARE RENDERED FROM THE CONSTANTS NOW, NOT
	# AUTHORED.** They read `"149 of 149"` and `"125 spec"` as literals, so the
	# batch that moved the draft had to find and hand-edit them here as well as
	# in the document — a second copy of a count, which is this project's oldest
	# recurring defect and the one CL §1 wrote a rule about. The DOCUMENT still
	# carries the figure (that is the point of the check); this file no longer
	# carries a second copy of it.
	ok(master.contains("%d of %d" % [DRAFT_TARGET, DRAFT_TARGET]),
		"master.html states %d of %d" % [DRAFT_TARGET, DRAFT_TARGET])
	ok(master.contains("%d spec" % SPEC_TARGET),
		"...and names the %d-card spec half" % SPEC_TARGET)
	var classes := _src("res://scripts/classes.gd")
	for phrase in STALE_TARGET_PHRASES:
		ok(not _states_stale_target(classes, phrase),
			"classes.gd states no \"%s\"" % phrase)
	ok(classes.contains("A TARGET %d" % DRAFT_TARGET),
		"...it carries the real target (%d)" % DRAFT_TARGET)
	# What must be current is the STANDING REFERENCE, so that is what is read.
	# RE-POINTED AT docs/cleanup: the draft reference lives in
	# docs/design-rules.md under "### Draft pool reference and floors", and its
	# blocks are "### " headings, so the END anchor below reads "\n### ".
	var cm := _src("res://docs/design-rules.md")
	var anchor := "### Draft pool reference and floors ["
	var at := cm.find(anchor)
	ok(at >= 0, "docs/design-rules.md carries the standing draft reference")
	# End the slice at the next standing block, so a later batch's prose cannot
	# quietly extend what this check is reading (the BE anchor lesson).
	# REPAIRED BY BATCH DG §5, AND IT HAD NEVER ONCE BITTEN. It searched for
	# "### STANDING" — THREE hashes — against a file in which every heading is
	# "## STANDING", TWO. `find` returned -1, the guard fell through to the
	# `stop <= 0` arm, and the slice ran to END OF FILE: 20,949 characters
	# against the block's 10,337. The assertions below went on passing because
	# the correct sentence also lives inside the true block, so this was A
	# CHECK THAT HAD STOPPED ASKING ITS QUESTION WITH NO FAILURE TO ANNOUNCE
	# IT — in the suite whose whole job is finding exactly that.
	# THE LEADING NEWLINE IS LOAD-BEARING: `tail` opens mid-heading at the
	# anchor, so the "## STANDING" it must not match is its OWN, and a leading
	# "\n" is what excludes it. Anchoring on the bare heading would slice the
	# block to nothing and every assertion below would go red at once.
	var tail := cm.substr(at)
	var stop := tail.find("\n### ")
	# AND THE GUARD ASSERTS THAT IT RESOLVED, which is the half that was
	# missing. A fall-through is only silent while nothing asks; an anchor that
	# stops matching is RED now rather than quietly wide. CP's rule — an
	# instrument repaired without a negative control is an instrument nobody
	# has tested — and the control was run: changing the "##" back to "###"
	# turns this line red on its own.
	ok(stop > 0, "...and the block's END anchor resolves, so the slice is bounded")
	var block := tail if stop <= 0 else tail.substr(0, stop)
	ok(block.length() > 500, "...and the slice covers it (%d chars)" % block.length())
	for phrase in STALE_TARGET_PHRASES:
		ok(not _states_stale_target(block, phrase),
			"the standing reference states no \"%s\"" % phrase)
	# RE-POINTED BY BATCH CE, and the question is unchanged: does the STANDING
	# reference carry the LIVE count against the REAL target? Only the correct
	# answer moved. COMMENT CORRECTED BY BATCH DG §3 — it still read "the draft
	# is 102 and what is owed is the Hunter and Warrior thirds", which CH and CI
	# paid; the draft is 120 of 120 and nothing is owed.
	ok(block.contains("%d cards (%d spec + %d class-wide)"
			% [DRAFT_TARGET, SPEC_TARGET, CLASS_TARGET]),
		"...it states %d of %d" % [DRAFT_TARGET, DRAFT_TARGET])
	# RE-POINTED BY BATCH CI, AND IT IS AN INVERSION: the Warrior third is paid,
	# so the standing block must no longer name ANYTHING as owed. Asserting the
	# absence of a debt is what keeps §6's "rewrite rather than patch" honest —
	# a block that still said "9 are owed" beside a 120-of-120 count would be
	# exactly the half-edited prose CD's own sweep exists to catch.
	ok(block.to_lower().contains("nothing owed"),
		"...and states that NOTHING is owed")
	ok(not block.contains("9 ARE OWED") and not block.contains("9 are owed"),
		"...and no longer names a debt that has been paid")
	# No suite may carry the stale denominator either: a test whose MESSAGE
	# states a wrong target teaches it to whoever reads the failure — and four
	# suites carried it in exactly that form. This file is the one legitimate
	# mention (its const table is what makes the sweep possible), so it is the
	# one exemption, named rather than left to a wildcard.
	var carriers: Array = []
	for f in _test_tree():
		if f == "test_batch_cd.gd":
			continue
		if _src("res://" + f).contains("~96"):
			carriers.append(f)
	ok(carriers.is_empty(), "no suite states ~96 (found in: %s)" % ", ".join(carriers))


# ---------- §2: what the pools actually hold ----------

func _pools() -> void:
	print("\n§2 the pools measured against that target")
	var spec_total := 0
	var specs: Array = []
	for key in Classes.SPEC_IDS:
		for spec in Classes.SPEC_IDS[key]:
			specs.append(String(spec))
	ok(specs.size() == 12, "twelve specs (%d)" % specs.size())
	var under_floor: Array = []
	for spec in specs:
		var pool: Array = Classes.spec_draft_pool(spec)
		spec_total += pool.size()
		# BATCH DO: the expectation is the TABLE now, and the FLOOR is asserted
		# beside it — a pool quietly emptying trips the floor even if a later
		# batch forgets to move the table with it.
		# **BATCH HH §2 — THE PER-SHELF FLOOR THAT STOOD BELOW THIS LINE WAS RETIRED
		# ONTO IT** (and onto the class floors): see the block after this loop. So
		# this equality is now the one arm in this suite that reds on a shelf
		# emptying, and retiring or loosening it re-opens that floor.
		var want := int(PER_SPEC_DEPTH.get(spec, SPEC_FLOOR))
		ok(pool.size() == want, "%s drafts %d (want %d)" % [spec, pool.size(), want])
		if pool.size() < SPEC_FLOOR:
			under_floor.append("%s (%d)" % [spec, pool.size()])
		# A pool with a repeat would keep the count and change the draft.
		var seen := {}
		for n in pool:
			seen[String(n)] = 1
		ok(seen.size() == pool.size(), "%s's pool holds no duplicate" % spec)
	# **RETIRED BY BATCH HH §2 — SUPERSEDED, KEPT AND SAID TO BE KEPT.** The loop
	# asked each of the twelve lineage shelves to hold at least CI's flat eight,
	# "so a pool that quietly empties trips". **GP made a class's shelves ONE POOL**,
	# so a hero draws his class's pool and a shelf is where a card was written down:
	# HD §3 folded thirty-six shelf floors into `Fixture.class_pool_floors`, which the
	# twelve draft suites assert per class and in both halves. That helper, and the
	# per-shelf depth equality just above (`PER_SPEC_DEPTH`, the authoritative table),
	# are this floor's superseders: HG's control c6 emptied the Warden's shelf and
	# both went red (the helper in `test_batch_bo` and `test_batch_bp`), and HH
	# re-drove it. The floor is still read and PRINTED as the record; what is asserted
	# is the fact that retired it, one pool a class, so the day the shelves are split
	# again this goes red and says the old question is live.
	var gp := Fixture.one_pool_a_class("test_batch_cd, §2's per-shelf floor of eight")
	ok(bool(gp[0]), String(gp[1]))
	print("  [record] §2's per-shelf floor of %d, retired at HH §2 onto the depth table and the class floors: %d shelf(s) under it %s" % [
		SPEC_FLOOR, under_floor.size(), str(under_floor)])
	ok(spec_total == SPEC_TARGET,
		"SPEC_DRAFT_POOLS holds %d entries (got %d)" % [SPEC_TARGET, spec_total])
	ok(spec_total > 12 * 8,
		"...which is ABOVE CI's flat ninety-six — DO's twenty-two landed here")
	# **AND THE SHALLOWEST POOL IN THE GAME IS NAMED RATHER THAN LEFT TO BE
	# RE-DERIVED.** DS deepened the three Hunter pools because they were the
	# shallowest; DY deepened the Warden's nine for the same reason. Whichever
	# pool is thinnest is the one a card is owed to next, so this prints it.
	# **BATCH HI — RE-POINTED FROM THE THINNEST SHELF TO THE THINNEST POOL.** It read
	# `PER_SPEC_DEPTH` — the SHELF table — for the shallowest shelf and held it to DY's
	# ten. **GP made a class's shelves one pool**, so a card is owed to the pool a hero
	# draws, and HD §3 measured which half of it goes thin: what a hero holding NO
	# engine can be offered. So the thinnest pool is that half's minimum across the
	# four classes, named here as the one a card is owed to next and held to its own
	# floor in `Fixture.CLASS_POOL_FLOOR` — the one table of class floors.
	var thinnest := 999
	var thin_who := ""
	for cls9 in Fixture.CLASS_POOL_FLOOR:
		var bare9: int = Classes.offerable(Classes.draft_pool(String(cls9)), []).size()
		if bare9 < thinnest:
			thinnest = bare9
			thin_who = String(cls9)
	var thin_floor := int((Fixture.CLASS_POOL_FLOOR.get(thin_who, {}) as Dictionary).get("bare", 1))
	ok(thin_who != "" and thinnest >= maxi(thin_floor, 1),
		"the thinnest pool is the %s's no-engine offer at %d — below its floor of %d, so a card is owed there" % [
			thin_who, thinnest, thin_floor])
	print("  thinnest pool (what a no-engine hero is offered): %s at %d, floor %d — the one a card is owed to next" % [
		thin_who, thinnest, thin_floor])
	var class_total := 0
	for cls in Classes.CLASS_DRAFT_POOLS:
		var cpool: Array = Classes.class_draft_pool(String(cls))
		class_total += cpool.size()
		# THE PER-CLASS EQUALITY, FOR `PER_SPEC_DEPTH`'S REASON: a floor cannot
		# see a card ARRIVING, and this file is where a batch is made to say so.
		var cwant := int(PER_CLASS_DEPTH.get(cls, CLASS_FLOOR))
		ok(cpool.size() == cwant,
			"%s draws %d class-wide (want %d)" % [cls, cpool.size(), cwant])
		var cseen := {}
		for cn in cpool:
			cseen[String(cn)] = 1
		ok(cseen.size() == cpool.size(), "%s's class pool holds no duplicate" % cls)
	# **BATCH HI — THE CLASS-WIDE SHELF FLOOR IS FOLDED, AS HD §3 FOLDED ELEVEN SUITES'
	# (ruled: the fiftieth arm).** The loop above asked each class-wide SHELF for at
	# least `CLASS_FLOOR` — the shape HD §3 folded into the class floors everywhere
	# else, missed by every census because it was never on HA's list (HH found it).
	# A class-wide shelf is where a card is authored, and since GP a hero draws his
	# class's one pool: a shelf floor reds on a card moved between two shelves of one
	# class, which moves nothing he is offered, and says nothing when a lineage shelf
	# empties or the gate thins what a no-engine hero sees. **The question is kept —
	# did a pool quietly empty — and asked where it means something**: the class's
	# one pool, both halves, by the helper the other eleven draft suites share. The
	# per-class EQUALITY above (`PER_CLASS_DEPTH`) is the authoritative table and
	# stays; `CLASS_FLOOR` stays as that lookup's default and floors nothing now.
	for fl in Fixture.class_pool_floors("test_batch_cd §2"):
		ok(bool(fl[0]), String(fl[1]))
	ok(class_total == CLASS_TARGET,
		"CLASS_DRAFT_POOLS holds %d entries (got %d)" % [CLASS_TARGET, class_total])
	# BATCH DX §1 — THE MESSAGE PRINTED THE TARGET TWICE, so the one assertion
	# left to announce a moved draft could never say what it had moved TO. That
	# is the second-copy-of-a-count defect sitting inside the tripwire written
	# to catch drift — DW found the identical shape in two `test_batch_cp`
	# messages. Both figures are live now.
	ok(spec_total + class_total == DRAFT_TARGET,
		"the draft stands at %d of %d" % [spec_total + class_total, DRAFT_TARGET])
	# INVERTED BY BATCH CI RATHER THAN DELETED. This asserted a DEBT for four
	# batches; the debt is paid, so what it asserts now is that there is none —
	# which is the thing a later batch could actually break (a pool emptying, a
	# card quietly removed), and it is still the same question.
	ok(DRAFT_TARGET - (spec_total + class_total) == 0,
		"NOTHING is owed — the draft is complete at %d of %d" % [
			spec_total + class_total, DRAFT_TARGET])
	ok(SPEC_TARGET - spec_total == 0,
		"...and the spec half is at %d of %d" % [spec_total, SPEC_TARGET])
