# BATCH FF — THE INSTRUMENT RESIDUE FOLLOWS EF'S SEAM, AND THE INDEX IS PROVED
# NOT TO BE STANDING IN FOR THE RULES.
#
#   §1  THE EIGHT MOVED RULES LIVE IN THE REFERENCE AS HEADINGS, and are not
#       headings in `CLAUDE.md`
#   §2  AND THE RULE ITSELF MOVED, not just its title — a BODY sentence out of
#       each one is in the reference and is NOT in `CLAUDE.md`
#   §3  THE REFERENCE STILL POINTS BACK AT THE REQUIRED READ, and `CLAUDE.md`
#       names it by path
#   §5  THE SUBJECT SEAM (GR §2) — the two files name each other, and no line
#       of a rule in `docs/combat-rules.md` also stands in `CLAUDE.md`
#
# **DOCS CLEANUP (18 Dec): THE INDEX HALVES ARE RETIRED.** The new `CLAUDE.md`
# is a short how-to-work file whose one index names FILES, not rules, so it has
# neither of the two rule indexes this gate located (`WHAT IS OVER THERE`, `WHAT
# IS IN THE COMBAT RULES`). Retired with them: §0's index spans, §1's one-row
# arm, §3's required-read and tiebreak sentences, §4 (a pin resolving only on
# an index row — no rule title is an index row any longer) and §5's row, orphan
# and row-count arms. The old file is archived in DoD-archive/.
#
# **GR §2 SPLIT `CLAUDE.md` A THIRD TIME, BY SUBJECT, AND ADDED A SECOND INDEX.**
# Nine rules about how a fight resolves went to `docs/combat-rules.md` and nine
# more rows went into `CLAUDE.md` — nine more places a pin can resolve on a
# title while the rule it names is gone, which is the hazard §4 exists for. So
# §0 locates every index, §4 accuses a needle that resolves only inside any of
# them, and §5 asks the seam's own residency questions of the new one.
#
# **WHY THIS BATCH EARNS A GATE, AND WHY §4 IS THE HALF WORTH HAVING.** EF
# proved by control that an INDEX OF HEADINGS CAN SATISFY A PIN: rewording the
# rule reds, rewording the index does not. FF adds EIGHT more index rows, so it
# adds eight more places a future pin can be satisfied without ever reading a
# rule. §1 and §2 pin THIS batch's eight; §4 is the one that keeps working —
# it walks every suite and gate, locates every literal each asserts into
# `CLAUDE.md`, and fails the day one of them resolves NOWHERE BUT THE INDEX.
#
#   THE BODY NEEDLES IN §2 ARE THE SHARP HALF. A heading can be an index row.
#     A sentence out of the middle of a rule cannot, so §2 is what separates
#     "the rule moved" from "the title moved and the rule was dropped".
#   NOTHING HERE COMPARES A FILE SIZE. Two sizes agreeing is consistent with a
#     duplicated block and a dropped one; the byte-exact reconstruction of both
#     halves is in `docs/reports/FF.md` §2 and is a batch-time proof against
#     the pre-split commit, which a gate on disk cannot reproduce.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_ff.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

var _g := Gate.new()

# THE EIGHT, AS (heading, a sentence out of the BODY). The body needle is taken
# from the middle of the moved text deliberately: it is the member no index row
# could ever carry, which is what makes the pair a real test rather than two
# readings of the same string.
const MOVED := [
	["COUNTS, BANDS, FLAKES AND THE PARSE FLOOR",
		"A BAND WIDE ENOUGH TO COVER A GENUINE FAILURE CANNOT REPORT ONE"],
	["THE SHELL, THE ENGINE AND THE FILES",
		"ZSH DOES NOT WORD-SPLIT UNQUOTED EXPANSIONS"],
	["RUN HEAD'S OWN GATE AGAINST THE NEW CODE BEFORE RE-POINTING IT",
		"THE COST OF SKIPPING IT IS A BATTERY"],
	["AN EXACT COUNTERFACTUAL IS EXACT ABOUT THE PAIRING",
		"QUOTE THE PAIRED DELTA AS EXACT AND THE LEVEL AS A SAMPLE"],
	["AN ARM IS NOT READ UNTIL ITS PROCESS HAS EXITED",
		"EACH ARM WRITES ITS OWN DONE MARKER AND THE READER POLLS FOR THE MARKER"],
	["A SNAPSHOT TAKEN MID-WAY MEASURES WHATEVER HAPPENED TO BE DONE AT THE TIME",
		"COPY THE WHOLE TREE BEFORE THE FIRST EDIT, AND DIFF AGAINST THAT"],
	["PROSE RECORDING A REMOVAL READS EXACTLY LIKE THE REMOVAL NOT HAPPENING",
		"A COMMENT CANNOT CONCATENATE"],
	["THE READ SITE IS THE LINE, NOT THE FUNCTION",
		"A THIRD CATEGORY EXISTS AND IT IS NOT THE SHAPE"],
]

var _cm := ""
var _ir := ""


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	print("BATCH FF — THE SEAM'S RESIDENCY, AND THE INDEX IS NOT THE RULE")
	# The literal is written out on the assignment line on purpose: `check_ea`
	# §3 sweeps every identifier ASSIGNED from `res://CLAUDE.md`, and a const
	# path would hand it a holder it cannot see.
	var cm := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	var ir := preload("res://battle_source.gd").get_file_as_string("res://docs/instrument-rules.md")
	_cm = cm
	_ir = ir
	ok(_cm.length() > 1000, "CLAUDE.md read back %d chars" % _cm.length())
	ok(_ir.length() > 40000, "docs/instrument-rules.md read back %d chars" % _ir.length())
	_s1_headings()
	_s2_bodies()
	_s3_the_tiebreak()
	_s5_the_subject_seam()
	_g.report(self)


func _is_heading_line(txt: String, needle: String) -> int:
	var n := 0
	for line in txt.split("\n"):
		if (line.begins_with("## ") or line.begins_with("### ")) and line.contains(needle):
			n += 1
	return n


# ── §1 — THE HEADING LIVES IN THE REFERENCE, NOT IN `CLAUDE.md` ─────────────
func _s1_headings() -> void:
	print("\n§1 — the eight moved headings: in the reference as headings, not headings in CLAUDE.md")
	for pair in MOVED:
		var head: String = pair[0]
		ok(_is_heading_line(_ir, head) == 1,
			"§1: `%s` is a heading %d times in the reference — it should be exactly once" % [
				head, _is_heading_line(_ir, head)])
		ok(_is_heading_line(_cm, head) == 0,
			"§1: `%s` is STILL a heading in CLAUDE.md — the rule did not move" % head)
	print("  %d headings checked" % MOVED.size())


# ── §2 — AND THE RULE MOVED, NOT ONLY ITS TITLE ─────────────────────────────
func _s2_bodies() -> void:
	print("\n§2 — a BODY sentence out of each moved rule: in the reference, absent from CLAUDE.md")
	for pair in MOVED:
		var head: String = pair[0]
		var body: String = pair[1]
		ok(_ir.count(body) == 1,
			"§2: the body of `%s` reads %d times in the reference — the rule is missing or duplicated" % [
				head, _ir.count(body)])
		ok(_cm.count(body) == 0,
			"§2: the body of `%s` is STILL in CLAUDE.md — a rule in two files is two rules" % head)
	print("  %d body sentences checked, none of which an index row could carry" % MOVED.size())


# ── §3 — THE REFERENCE POINTS BACK AT THE REQUIRED READ ─────────────────────
func _s3_the_tiebreak() -> void:
	print("\n§3 — there are not two files a batch must read")
	# THE HOLDERS ARE RE-READ FROM THE PATH LITERAL HERE RATHER THAN TAKEN OFF
	# `_cm` / `_ir`. `build_pin_manifest.py` attributes a pin by propagating the
	# identifier ASSIGNED from `res://…`, and a member var filled by `_cm = cm`
	# breaks that chain — so every literal below would have been a pin into a
	# tracked document that the manifest could not see, and `check_ed` could not
	# enforce. **AN INSTRUMENT'S TERRITORY IS A CLAIM** (EC §2), and this gate
	# is not exempt from it.
	var cm := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	var ir := preload("res://battle_source.gd").get_file_as_string("res://docs/instrument-rules.md")
	ok(cm.contains("docs/instrument-rules.md"),
		"§3: CLAUDE.md no longer names the reference file by path")
	# THE NEEDLE DELIBERATELY DOES NOT OPEN WITH THE SENTENCE'S FIRST WORDS.
	# `check_ea` §3 forbids a literal matching `BATCH <1-3 caps>` pinned into
	# either rule file, and the full sentence reads "…A BATCH IS REQUIRED…" —
	# which that regex reads as the batch code `IS`. The gate is right to be
	# blunt about it and the needle is the cheaper half to move. Found by the
	# battery, because this gate did not exist when FA §1b's pre-pass was run.
	ok(ir.contains("REQUIRED TO READ IS `CLAUDE.md`"),
		"§3: the reference no longer points back at the required read")
	ok(ir.contains("It holds no rule about what the game may"),
		"§3: the reference no longer declares that it holds no game-content rule")
	# THE PROOF SHAPE IS RECORDED WHERE THE NEXT SPLIT WILL LOOK FOR IT.
	ok(ir.contains("NEVER PROVE A SPLIT BY COMPARING SIZES"),
		"§3: the reference no longer carries the rule that a size compare is not a rejoin proof")


# ── §5 — THE SUBJECT SEAM (GR §2) ───────────────────────────────────────────
#
# The two files declare the seam, each from its own side, and no line of a rule
# in `docs/combat-rules.md` stands verbatim in `CLAUDE.md`: a rule in two files
# is two rules, and a line out of a body is the member no index row carries.
# SIXTY CHARACTERS, the floor `check_fr` §2 reasons out. (The index-row arms —
# each row names one heading, each heading has one row, the row count floored at
# nine — retired at the docs cleanup with the index they read.)
func _s5_the_subject_seam() -> void:
	print("\n§5 — the subject seam: the two files name each other, and no rule stands in both")
	# The holders are read from the path literal HERE, on the assignment line,
	# so `build_pin_manifest.py` and `check_ea` §3 both see them (FF §2e).
	var cm := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	var cr := preload("res://battle_source.gd").get_file_as_string("res://docs/combat-rules.md")
	ok(cr.length() > 10000, "§5: docs/combat-rules.md read back %d chars" % cr.length())
	# THE TWO FILES DECLARE THE SEAM, EACH FROM ITS OWN SIDE.
	ok(cm.contains("docs/combat-rules.md"),
		"§5: CLAUDE.md no longer names the combat rules by path")
	ok(cr.contains("REQUIRED TO READ IS `CLAUDE.md`"),
		"§5: the combat rules no longer point back at the required read")
	ok(cr.contains("THE SEAM IS WHAT A RULE IS ABOUT"),
		"§5: the combat rules no longer state the test that put a rule there")
	var body_at := cr.find("\n---\n")
	# NO RULE IN BOTH FILES. Headings and table rows are left out — a heading is
	# what an index is FOR — and so are blockquote markers' bare lines.
	var compared := 0
	var dupes: Array = []
	for raw in cr.substr(maxi(body_at, 0)).split("\n"):
		var line4 := String(raw).strip_edges()
		if line4.length() < 60 or line4.begins_with("#") or line4.begins_with("|"):
			continue
		compared += 1
		if cm.contains(line4):
			dupes.append(line4.substr(0, 60))
	ok(compared >= 200,
		"§5: only %d body lines were long enough to compare — the arm has gone vacuous" % compared)
	ok(dupes.is_empty(),
		"§5: %d line(s) of a rule in docs/combat-rules.md also stand in CLAUDE.md: %s" % [
			dupes.size(), " / ".join(dupes)])
	print("  %d body lines compared; %d in both" % [compared, dupes.size()])
