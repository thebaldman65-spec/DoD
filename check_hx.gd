# BATCH HX — THE CHECKS A REFERENCE IS HELD BY, AND THE BIGGER FILE.
#
#   §1a RETIRED AT THE DOCS CLEANUP (18 Dec) — it held each reference's index rows
#       in the old `CLAUDE.md`; the new file indexes files, not rules, and the old
#       one is archived in DoD-archive/.
#   §1b NO RULE TEXT STANDS IN TWO RULE FILES, CASE SET ASIDE — a run of twelve
#       words shared by any two of the five rule files, and a rule statement (a
#       heading or a bold lead) standing as a statement in a second file.
#   §1c NO RULE IS WRITTEN BACK INTO `CLAUDE.md` — the file's blocks are a
#       KNOWN population (since the docs cleanup, its five how-to-work blocks),
#       so a new block reds until its author has said which file it belongs in,
#       and a known block that is gone is a notice.
#   §1d THE RULE FILES' NAMES RESOLVE — every backticked file, function,
#       constant and identifier in the five rule files (the two references since
#       HX; `CLAUDE.md` and the ways of working since IU §1b; `docs/design-rules.md`
#       since the docs cleanup) is found in the tree,
#       or read here; (a) and found OUTSIDE an instrument's needle, or named here
#       with what the sentence does with it; (b) a constant's value written beside
#       its name is the value the script declares; (c) THE CEILING — the mentions
#       of a dead name that stand as a live claim do not rise (IU §1b).
#   §2  THE STATE ARCHIVE — `docs/state.md` names it in its own header, a reader
#       reaches it through that name, and no section stands in both halves.
#   §3  THE TWO RULES EVERY BRIEF WROTE BY HAND STAND IN THE INSTRUMENT RULES,
#       each with its row, and neither is written into `CLAUDE.md`.
#   §5  THE RULINGS, WHERE A FUTURE SESSION READS THEM (`docs/design-rules.md`).
#
# ── WHY THIS GATE EXISTS ────────────────────────────────────────────────────
# HV §3e re-read both references from the commit that made each to HEAD and
# found the same thing twice: a split HELD ON SUBSTANCE and ROTTED AT ITS SEAM —
# an index row missing (GW §2's), a rule standing in both files (the autoload
# rule), seven kilobytes of instrument rules written back into `CLAUDE.md` after
# the seam was taken, unindexed. **Opening the file protected neither. A
# mechanical check is what protected both**, and nothing mechanical held either
# seam: `check_ff` §4 and §5 hold the COMBAT index's structure and nothing else.
#
# ── WHAT THIS GATE CANNOT DO, SAID FIRST ────────────────────────────────────
# **A RULE'S SUBJECT IS NOT A STRING.** §1c does not decide whether a block is
# an instrument rule: HX measured two lexical classifiers and both failed — the
# instrument file's vocabulary scores a game rule (a retired piece of content is
# kept) as high as a supersession rule, and the seam sentence's own nouns
# (*gate*, *sweep*, *control*) are game words too while half the instrument
# file's blocks name none of them. **What a gate CAN hold is the moment a block
# is written**: the population is known, so the batch that writes a new block
# meets this gate and says which file it binds. A rule written into an
# EXISTING block as a bullet is not seen — the named limit.
#
# **AND §1d IS THE MECHANICAL HALF OF A CLAIMS SWEEP, NOT THE SWEEP.** A name
# that resolves can still sit in a false sentence (*`check_es` is the only gate
# that reads it*). HX's census sized both populations (`docs/reports/HX.md` §1d);
# the claims a gate can read beyond a name are read where they are cheap.
#
# **WHAT §1d(c) COST AND WHAT IT CAN HOLD (IU §1b).** IU widened the walk to the
# four rule files and read every dead name it met there — 52 in `CLAUDE.md`, one
# reading each, and each a record, an engine name or a key once IU's repairs had
# landed — and set the ceiling at the count that was left. It holds ONE shape of
# stale claim: a sentence about a symbol the tree does not have, written in
# backticks. It cannot see a false count, a wrong figure, a present-tense
# measurement, a false sentence about a live name, or a dead name in plain prose;
# and a reading is a judgement the gate records, never one it checks. The ledger
# of IU's 193 claims (`check_iu` §1) holds the rest of what IU repaired.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_hx.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

var _g := Gate.new()

# §1b — THE SHARED RUNS STANDING TODAY, NAMED AND LEFT. Each is the pair of files
# and the run's opening words as §1b prints them. A run not on this list reds; a
# run on it that has gone is a notice (delete the line).
const KNOWN_SHARED := [
	"instrument-rules.md ~ design-rules.md: before writing a comment that names a banned",  # RULE TEXT IN TWO FILES: EV §5's mirror (DT), also in design-rules' DR §2 entry (was CLAUDE.md's)
	"instrument-rules.md ~ combat-rules.md: rules the file a batch is required to",  # each reference's own opening, of itself
	"instrument-rules.md ~ combat-rules.md: a rule that belongs to two subjects stays",  # the tiebreak, in both references' preambles
	"instrument-rules.md ~ combat-rules.md: when a rule moves back or across the",  # each reference of itself: its pins move with its rules
	"instrument-rules.md ~ combat-rules.md: this file is under the same ceiling procedure",  # each reference of itself: no ceiling stated
]

# §1b — THE RULE STATEMENTS STANDING IN TWO FILES TODAY, NAMED AND LEFT.
const KNOWN_STATEMENTS := [
	"instrument-rules.md ~ combat-rules.md: when a rule moves back or across, the pin moves with it in the same batch",  # each reference of itself
	"instrument-rules.md ~ combat-rules.md: this file is under the same ceiling procedure as claude.md and has no stated ceiling",  # each reference of itself
]

# §1c — EVERY BLOCK OF `CLAUDE.md`, BY ITS HEADING'S TEXT. DOCS CLEANUP (18 Dec): the file was rewritten as a short
# how-to-work file (git, the battery, working rules, the art agents, an index); the old file's ~110 blocks are archived
# in DoD-archive/ and every standing game rule moved to `docs/design-rules.md`. A new block here reds until its author
# has said which file it belongs in — a game rule goes to `docs/design-rules.md`, not here.
const KNOWN_BLOCKS := [
	"Where everything lives",
	"Git and branches",
	"The battery",
	"Working rules",
	"Assets and the art agents",
]

# §1c — THE INSTRUMENT RULES WRITTEN BACK AFTER THE SEAM WAS TAKEN (HV §3e), named and left until a ruling
# moves them. HG–HJ's two stood here from HX and MOVED to `docs/instrument-rules.md` at HY §4, by the designer's
# ruling, byte for byte; none is left. A block this table names is printed every run, so it is never forgotten.
const WRITTEN_BACK := {}

# §1d — THE BACKTICKED NAMES THAT ARE NOT REPO NAMES, BY DESIGN: a path
# pattern, a player's file named bare, a shell fragment. A path under `user://`
# is passed by rule, never listed: spelled here, the player's save path is the
# one string `check_fi` §5 lets no file but `run_state.gd` carry.
const NOT_REPO_NAMES := [
	"docs/reports/<CODE>.md",
	"docs/reports/XX.md",
	".gd",
	"res://data/*.json",
	"check_*.gd",
	".godot",
	"grep -ln \"Last updated\" test_batch_*.gd",
	"run_save.bin",
	"relics.json",
	"target=(${SCENE[$name]:---script $name.gd})",
	"data/*.json",
	"chr(39)",
	"profile.json",
	"app_userdata",
	# DOCS CLEANUP (18 Dec) — named by the new CLAUDE.md and docs/design-rules.md, outside the tree by design:
	".mcp.json",  # gitignored; holds API keys, never committed
	"~/Documents/.claude/agents/sprite-artist.md",  # the art agents live in the user's folder, not the repo
	"~/Documents/.claude/agents/ui-artist.md",
	".godot/imported",  # Godot's import cache, ignored
	"scripts/battle*.gd",  # a path pattern, the battle script's chain
	"_enemy",  # a file suffix in the chain's list (`battle_specials_enemy.gd`)
]

# §1d(a) — THE NAMES THE REFERENCES CARRY THAT LIVE ONLY INSIDE AN INSTRUMENT'S
# STRINGS, each with what its sentence does with it. A name gone from the game
# and from every instrument's code still resolves to a plain search while a gate
# pins it absent BY NAMING IT — `check_dv` holds `roll_ability_offer` that way —
# so the population is derived and only the reading is written here: a RECORD
# of a deletion is correct and stays (EB §2: sweeping one deletes the project's
# memory of why a symbol is gone); a KEY or a convention word is an
# instrument's own; a LIVE CLAIM IN A DEAD NAME is the stale shape, named and
# queued. A new member reds; a member that has gone prints a notice. **Since IU
# §1b each line carries its MENTIONS**: a known name written into a new sentence is
# a new claim nobody has read, and only the count shows it. **And an ABSENCE is a
# sentence whose claim is that the tree lacks the name**: the day the game or an
# instrument's code carries it, the sentence is false, and that reds instead of
# printing a notice. A name that resolves nowhere at all is read here too — the
# line's own string is what makes it resolve (`CLAUDE.md` keeps records of
# deletions no needle pins absent).
const KNOWN_NEEDLE_ONLY := {
	"instrument-rules.md::wd_hold_line": [1, "a KEY — `check_dk` §1's pin table names an entry by the node it pinned"],
	"instrument-rules.md::dv_waters": [1, "a KEY — `check_dk` §1's pin table, re-pointed at `_next_unit()`'s walk"],
	"instrument-rules.md::CLASS_POOLS": [2, "a RECORD of a deletion (DY §3) — the sentence says it was deleted"],
	"instrument-rules.md::_overburn_drain": [1, "a RECORD of a deletion — EB §2's own example of one that must not be swept"],
	"instrument-rules.md::AXIS": [1, "a CONVENTION word — the AXIS/SYNERGY comment lines six tranche suites pin"],
	"instrument-rules.md::SYNERGY": [1, "a CONVENTION word — the AXIS/SYNERGY comment lines six tranche suites pin"],
	"instrument-rules.md::iu_disposition": [1, "a KEY — the positional census of record's column, which `check_iu` §5 reads (IU §0.3)"],
	"combat-rules.md::wd_tank_spank": [1, "a RECORD — DK §1's fifth candidate, in the past tense since IU §1 (CR19); FX deleted the node"],
	# DOCS CLEANUP (18 Dec) — the records the old CLAUDE.md kept moved with their rules to docs/design-rules.md;
	# the ones the condensed file no longer names went with the archived file (DoD-archive/).
	"design-rules.md::CLASS_POOLS": [2, "a RECORD of a deletion (DY §3) — DY's worked example of scaffolding"],
	"design-rules.md::class_pool": [1, "a RECORD of a deletion — `CLASS_POOLS`'s accessor, deleted with it (DY §3)"],
	"design-rules.md::can_equip": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::equipped_learned": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::equip_cell": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::award_talent_points": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::award_spec_point": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::can_learn": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::purse_for": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::points_spent": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::MAX_PER_ROW": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::start_talent_points": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::LANE_TREES": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::LANE_NAMES": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::TIER_ROWS": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::CAPSTONE_ROW": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::LANES": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::CELLS_PER_SPEC": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::unequip_row": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::equipped_talents": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX)"],
	"design-rules.md::_target_lane": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX) — the lane build `DOD_SIM_BUILDS` drove"],
	"design-rules.md::rows_built": [1, "a RECORD of a deletion — the talent system's names, DELETED, NOT ZEROED (BM; the twelve trees at FX) — the lane build `DOD_SIM_BUILDS` drove"],
	"design-rules.md::passive_id": [1, "a RECORD of a deletion — GK replaced it with `engines`; the sentence says so"],
	"design-rules.md::rune_": [5, "a CONVENTION word — the field prefix every rune twin carries (`rune_X`)"],
	"design-rules.md::draft_card_is_class": [1, "a RECORD of a deletion (EH)"],
	"design-rules.md::CLASS_DRAFT_SHARE": [1, "a RECORD of a deletion (EH)"],
	"design-rules.md::harness_1": [1, "a KEY — `baselines.json`'s rows for the harness's live counts"],
	"design-rules.md::harness_3": [1, "a KEY — `baselines.json`'s rows for the harness's live counts"],
	"design-rules.md::_worse_grade": [1, "a RECORD of a deletion — the sentence says it and `_GRADE_ORDER` are deleted"],
	"design-rules.md::DOD_SIM_MAP": [1, "an ABSENCE — a retired sim variable; the sentence says `scripts/` names none of them"],
	"design-rules.md::DOD_SIM_MINIBOSS": [1, "an ABSENCE — a retired sim variable; the sentence says `scripts/` names none of them"],
	"design-rules.md::DOD_SIM_START_RUNE": [1, "an ABSENCE — a retired sim variable; the sentence says `scripts/` names none of them"],
	"design-rules.md::DOD_SIM_SPEC_OPENING": [1, "an ABSENCE — a retired sim variable; the sentence says `scripts/` names none of them"],
}

# §1d — THE FIVE RULE FILES the walk reads (`check_hx` §1b's five; design-rules.md since the docs cleanup).
const RULE_FILES := ["instrument-rules.md", "combat-rules.md", "CLAUDE.md", "ways-of-working.md", "design-rules.md"]

# §1d(c) — THE CEILING (IU §1b): mentions of a dead name standing as a live claim
# in the rule files, unread or read as one. IU repaired the last (`wd_tank_spank`'s
# sentence, CR19) and set it where it stood. It does not rise; a batch that writes
# a new one repairs it or reds.
const LIVE_CLAIM_CEILING := 0


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	print("BATCH HX — THE CHECKS A REFERENCE IS HELD BY, AND THE BIGGER FILE")
	var cm := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	var ir := preload("res://battle_source.gd").get_file_as_string("res://docs/instrument-rules.md")
	var cr := preload("res://battle_source.gd").get_file_as_string("res://docs/combat-rules.md")
	var wow := preload("res://battle_source.gd").get_file_as_string("res://docs/ways-of-working.md")
	var dr := preload("res://battle_source.gd").get_file_as_string("res://docs/design-rules.md")
	ok(cm.length() > 1000, "§0: CLAUDE.md read back %d chars" % cm.length())
	ok(dr.length() > 100000, "§0: docs/design-rules.md read back %d chars" % dr.length())
	ok(ir.length() > 40000, "§0: docs/instrument-rules.md read back %d chars" % ir.length())
	ok(cr.length() > 10000, "§0: docs/combat-rules.md read back %d chars" % cr.length())
	ok(wow.length() > 5000, "§0: docs/ways-of-working.md read back %d chars" % wow.length())
	_s1b_no_second_copy(cm, ir, cr, wow, dr)
	_s1c_not_written_back(cm)
	_s1d_names_resolve(cm, ir, cr, wow, dr)
	_s2_the_state_archive()
	_s3_the_two_rules()
	_s5_the_rulings()
	_g.report(self)


# ── §1b — NO RULE TEXT IN TWO RULE FILES, CASE SET ASIDE ────────────────────
#
# THE UNIT IS A RUN OF TWELVE WORDS, lowercased, with the markdown taken off
# (the emphasis and the code ticks) and the line markers too — so a rewrap, a
# change of case or a bold that moved cannot hide a copy, which is the hole
# `check_ff` §2's needles had (one of FF's eight stands in `CLAUDE.md` again,
# in another case). Twelve because sixty characters, `check_fr` §2's floor, is
# about ten words and the seam's own vocabulary shares eleven-word phrases that
# are not a rule (*the suites, the gates, the battery, baselines.json, the
# negative controls*). (The old `CLAUDE.md`'s two index spans were left out
# here; the new file has neither, and `docs/design-rules.md` joined the
# comparison at the docs cleanup.)
#
# AND A RULE STATEMENT — a heading, or the bold lead of a bullet — that stands
# as a statement in a second file is a duplicate however short it is: the
# autoload rule is eight words, a heading in one file and a bold lead in the
# other.
func _words(txt: String) -> PackedStringArray:
	var t := txt.to_lower().replace("`", " ").replace("*", " ")
	var rx := RegEx.new()
	rx.compile("[a-z0-9_§']+")
	var out := PackedStringArray()
	for m in rx.search_all(t):
		out.append(m.get_string())
	return out


# EVERY INDEX A SHINGLE STANDS AT, not its first (IU §5): keyed to its first, a
# run whose words also stood earlier in the file was cut in two and part of it
# read at the earlier place — IT's census found the combat-scope run split so.
func _shingles(ws: PackedStringArray, n: int) -> Dictionary:
	var d := {}
	for i in range(0, ws.size() - n + 1):
		var key := " ".join(ws.slice(i, i + n))
		if not d.has(key):
			d[key] = []
		(d[key] as Array).append(i)
	return d


func _norm(s: String) -> String:
	var rx := RegEx.new()
	rx.compile("\\s+")
	var t := s.to_lower().replace("`", "").replace("*", "")
	t = rx.sub(t, " ", true).strip_edges()
	while t.ends_with(".") or t.ends_with(":") or t.ends_with(","):
		t = t.substr(0, t.length() - 1)
	return t


func _statements(txt: String) -> Array:
	var out: Array = []
	var prov := RegEx.new()
	# THE PROVENANCE PARENTHESIS GOES, AND ONLY IT (IU §5): cut to the line's end,
	# a heading with a clause after its provenance lost the clause — DM §3's
	# *RULE ON CLAUSES, NOT ON ABILITIES* was never compared. An unclosed one, a
	# heading wrapped mid-parenthesis, still runs to the end.
	prov.compile("\\s*\\((STANDING|SET AT|Batch|RULED|this file|GATHERED)[^)]*(\\)|$)")
	var bold := RegEx.new()
	bold.compile("(?m)^\\s*(?:- |· |\\d+\\. |> )?\\*\\*([^*\\n][^*]{20,400}?)\\*\\*")
	for line in txt.split("\n"):
		if line.begins_with("## ") or line.begins_with("### "):
			var h := prov.sub(line.lstrip("# "), "", true)
			var n := _norm(h)
			if n.split(" ").size() >= 5:
				out.append(n)
	for m in bold.search_all(txt):
		var n2 := _norm(m.get_string(1))
		if n2.split(" ").size() >= 5:
			out.append(n2)
	return out


func _s1b_no_second_copy(cm: String, ir: String, cr: String, wow: String, dr: String) -> void:
	print("\n§1b — no rule text stands in two rule files, case set aside")
	var texts := {"CLAUDE.md": cm, "instrument-rules.md": ir,
		"combat-rules.md": cr, "ways-of-working.md": wow, "design-rules.md": dr}
	var names: Array = texts.keys()
	var words := {}
	var shs := {}
	for nm in names:
		words[nm] = _words(String(texts[nm]))
		shs[nm] = _shingles(words[nm], 12)
	# A RUN THAT SITS WHOLLY INSIDE A HEADING OF ANY OF THE FOUR FILES IS A RULE
	# CITED BY ITS TITLE — the pointer `docs/ways-of-working.md` asks for (*it
	# POINTS at it and does not restate it*) — and is printed, never failed. ANY
	# of the four, not the pair compared: two files citing one title of a third
	# share the run and neither holds a copy (HX's re-tune R04 found the pair's
	# own headings blind to that).
	var all_heads: Array = []
	for nm0 in names:
		for line in String(texts[nm0]).split("\n"):
			if line.begins_with("## ") or line.begins_with("### "):
				all_heads.append(" ".join(_words(line)))
	var found: Array = []
	var cited: Array = []
	for i in names.size():
		for j in range(i + 1, names.size()):
			var a: String = names[i]
			var b: String = names[j]
			var pos: Array = []
			for key in shs[a]:
				if shs[b].has(key):
					for at in shs[a][key]:
						pos.append(int(at))
			pos.sort()
			var runs: Array = []
			for p in pos:
				if not runs.is_empty() and p <= int(runs[-1][1]) + 1:
					runs[-1][1] = p
				else:
					runs.append([p, p])
			for r in runs:
				var wa: PackedStringArray = words[a]
				var length := int(r[1]) - int(r[0]) + 12
				var opening := " ".join(wa.slice(int(r[0]), int(r[0]) + 8))
				var whole := " ".join(wa.slice(int(r[0]), int(r[0]) + length))
				var is_title := false
				for hw2 in all_heads:
					if String(hw2).contains(whole):
						is_title = true
				if is_title:
					cited.append("%s ~ %s: %s (%d words)" % [a, b, opening, length])
				else:
					found.append("%s ~ %s: %s (%d words)" % [a, b, opening, length])
	var new_runs: Array = []
	for f in found:
		var known := false
		for k in KNOWN_SHARED:
			if String(f).begins_with(String(k)):
				known = true
		if not known:
			new_runs.append(f)
	var gone: Array = []
	for k2 in KNOWN_SHARED:
		var seen := false
		for f2 in found:
			if String(f2).begins_with(String(k2)):
				seen = true
		if not seen:
			gone.append(k2)
	for c in cited:
		print("  [a title cited] %s" % c)
	for nr in new_runs:
		print("    SHARED RUN: %s" % nr)
	ok(new_runs.is_empty(),
		"§1b: %d run(s) of twelve words stand in two rule files and are not known: %s" % [
			new_runs.size(), " / ".join(PackedStringArray(new_runs))])
	for g in gone:
		print("  [notice] §1b: the known shared run `%s` is gone — delete its line" % g)
	# THE STATEMENTS.
	var stmts := {}
	for nm2 in names:
		stmts[nm2] = _statements(String(texts[nm2]))
	var dup_st: Array = []
	for i2 in names.size():
		for j2 in range(i2 + 1, names.size()):
			for s1 in stmts[names[i2]]:
				for s2 in stmts[names[j2]]:
					if String(s1).contains(String(s2)) or String(s2).contains(String(s1)):
						var key2 := "%s ~ %s: %s" % [names[i2], names[j2],
							String(s1 if String(s1).length() <= String(s2).length() else s2)]
						if not dup_st.has(key2):
							dup_st.append(key2)
	var new_st: Array = []
	for d in dup_st:
		if not KNOWN_STATEMENTS.has(d):
			new_st.append(d)
	for ns in new_st:
		print("    SHARED STATEMENT: %s" % ns)
	ok(new_st.is_empty(),
		"§1b: %d rule statement(s) stand as a statement in two rule files and are not known: %s" % [
			new_st.size(), " / ".join(PackedStringArray(new_st))])
	for k3 in KNOWN_STATEMENTS:
		if not dup_st.has(k3):
			print("  [notice] §1b: the known shared statement `%s` is gone — delete its line" % k3)
	var n_sh := 0
	for nm3 in names:
		n_sh += (shs[nm3] as Dictionary).size()
	ok(n_sh > 50000, "§1b: only %d word runs were built across the four files — the arm has gone vacuous" % n_sh)
	print("  CHECKED %d twelve-word runs across %d files: %d shared (%d known); %d shared statements (%d known)" % [
		n_sh, names.size(), found.size(), found.size() - new_runs.size(), dup_st.size(), dup_st.size() - new_st.size()])


# ── §1c — A REFERENCE'S SUBJECT IS NOT WRITTEN BACK ─────────────────────────
func _block_keys(cm: String) -> Array:
	# A HEADING THAT WRAPS onto a second heading line of the same level is one
	# heading (three do in `CLAUDE.md`), and the key is its text with ONE
	# trailing parenthesis — the provenance — taken off, so a batch adding a
	# citation to a heading's provenance does not move its key.
	var prov := RegEx.new()
	prov.compile("\\s*\\([^()]*\\)\\s*$")
	var heads: Array = []
	var lines := cm.split("\n")
	var i := 0
	while i < lines.size():
		var line := String(lines[i])
		if line.begins_with("## ") or line.begins_with("### "):
			var marker := line.substr(0, line.find(" ") + 1)
			var text := line.substr(marker.length())
			while i + 1 < lines.size() and String(lines[i + 1]).begins_with(marker) \
					and not String(lines[i + 1]).begins_with(marker + "#"):
				i += 1
				text += " " + String(lines[i]).substr(marker.length())
			heads.append(prov.sub(text, "", false).strip_edges())
		i += 1
	return heads


func _s1c_not_written_back(cm: String) -> void:
	print("\n§1c — a reference's subject is not written back into CLAUDE.md")
	var keys := _block_keys(cm)
	var new_blocks: Array = []
	for k in keys:
		if not KNOWN_BLOCKS.has(k):
			new_blocks.append(k)
	for nb in new_blocks:
		print("    BLOCK: %s" % nb)
	ok(new_blocks.is_empty(),
		"§1c: %d block(s) in CLAUDE.md are not in the known population: %s" % [
			new_blocks.size(), " / ".join(PackedStringArray(new_blocks))])
	# BOTH WAYS, AS THIS GATE'S HEADER SAYS (repaired at HY §4: until then a block that LEFT printed nothing, so
	# a block moved out — or deleted — passed in silence): a known block that is gone is a notice, never a red.
	for kb in KNOWN_BLOCKS:
		if not keys.has(kb):
			print("  [notice] §1c: the known block `%s` is gone from CLAUDE.md — delete its line" % kb)
	for wb in WRITTEN_BACK:
		print("  [written back, named and left] %s — %s" % [wb, WRITTEN_BACK[wb]])
	print("  %d blocks read" % keys.size())


# ── §1d — THE REFERENCES' NAMES RESOLVE ─────────────────────────────────────
func _corpora() -> Dictionary:
	# THREE READINGS OF ONE WALK. `whole` is every name the tree carries; `game` is
	# the game's scripts, data and scenes, where a string IS a read site
	# (`has_status("charging")`); `instr` is the root's instruments with their
	# strings masked, because there a string is a needle. The root's two
	# data files — the baselines and the pin manifest, which holds every needle —
	# are in `whole` alone.
	var whole := ""
	var game := ""
	var instr := ""
	for dir_any in ["res://scripts", "res://", "res://data", "res://scenes"]:
		var dir_path: String = dir_any
		var d := DirAccess.open(dir_path)
		if d == null:
			continue
		var at_root := dir_path == "res://"
		for f_any in d.get_files():
			var f: String = f_any
			var p: String = ("res://" + f) if at_root else dir_path.path_join(f)
			if f.ends_with(".gd"):
				var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string(p))
				whole += src + "\n"
				if at_root:
					instr += _mask_strings(src) + "\n"
				else:
					game += src + "\n"
			elif f.ends_with(".sh") or f.ends_with(".py"):
				var kept := ""
				for line in preload("res://battle_source.gd").get_file_as_string(p).split("\n"):
					if not String(line).strip_edges().begins_with("#"):
						kept += line + "\n"
				whole += kept
				instr += kept
			elif f.ends_with(".json") or f.ends_with(".tscn") or f == "project.godot":
				var t := preload("res://battle_source.gd").get_file_as_string(p) + "\n"
				whole += t
				if not at_root or f == "project.godot":
					game += t
				elif f.ends_with(".tscn"):
					instr += t
	return {"whole": whole, "game": game, "instr": instr}


# A line's strings blanked once `Gate.strip_comments` has taken its comments —
# both quotes, because a needle is written in either.
func _mask_strings(src: String) -> String:
	var out := ""
	for raw in src.split("\n"):
		var line := String(raw)
		var quote := ""
		var kept := ""
		var i := 0
		while i < line.length():
			var c := line[i]
			if quote != "":
				if c == "\\":
					kept += "  "
					i += 2
					continue
				if c == quote:
					quote = ""
					kept += c
				else:
					kept += " "
			elif c == "\"" or c == "'":
				quote = c
				kept += c
			else:
				kept += c
			i += 1
		out += kept + "\n"
	return out


func _kind(t: String) -> String:
	var rx_path := RegEx.new()
	rx_path.compile("\\.(gd|md|json|sh|py|html|cfg|bin|tscn|godot|txt)\\b")
	if rx_path.search(t) != null:
		return "path"
	var rx_call := RegEx.new()
	rx_call.compile("^[A-Za-z_][\\w.]*\\(")
	if rx_call.search(t) != null:
		return "call"
	var rx_const := RegEx.new()
	rx_const.compile("^[A-Z][A-Z0-9_]{2,}$")
	if rx_const.search(t) != null:
		return "const"
	var rx_dot := RegEx.new()
	rx_dot.compile("^[A-Za-z_]\\w*\\.[A-Za-z_]\\w*$")
	if rx_dot.search(t) != null:
		return "dotted"
	var rx_id := RegEx.new()
	rx_id.compile("^[a-z_][a-z0-9_]*$")
	if rx_id.search(t) != null and t.contains("_"):
		return "ident"
	return ""


func _word_in(corpus: String, w: String) -> bool:
	var rx := RegEx.new()
	rx.compile("\\b" + w + "\\b")
	return rx.search(corpus) != null


func _path_exists(t: String) -> bool:
	var rx := RegEx.new()
	rx.compile("([\\w./-]+\\.(gd|md|json|sh|py|html|cfg|bin|tscn|godot|txt))")
	var m := rx.search(t)
	if m == null:
		return false
	var p := m.get_string(1).trim_prefix("res://")
	for base in ["res://", "res://docs/", "res://docs/reports/", "res://scripts/", "res://data/", "res://scenes/", "res://DoD-archive/"]:
		if FileAccess.file_exists(base + p) or FileAccess.file_exists(base + p.get_file()):
			return true
	# AN ASSET IS FOUND BY ITS NAME (IU §5): `OFL.txt`, the font's licence, was a
	# "dotted" name read by its extension until `.txt` became a path.
	return _asset_names().has(p.get_file())


var _assets := {}


func _asset_names() -> Dictionary:
	if _assets.is_empty():
		var todo: Array = ["res://assets"]
		while not todo.is_empty():
			var dir_path: String = todo.pop_back()
			var d := DirAccess.open(dir_path)
			if d == null:
				continue
			for sub in d.get_directories():
				todo.append(dir_path.path_join(sub))
			for f in d.get_files():
				_assets[f] = true
	return _assets


func _s1d_names_resolve(cm: String, ir: String, cr: String, wow: String, dr: String) -> void:
	print("\n§1d — every backticked name in the five rule files resolves")
	var corp := _corpora()
	var corpus: String = corp["whole"]
	var game: String = corp["game"]
	var instr: String = corp["instr"]
	ok(corpus.length() > 1000000, "§1d: the code corpus read back %d chars — the walk has broken" % corpus.length())
	ok(game.length() > 1000000 and instr.length() > 500000,
		"§1d(a): the game read back %d chars and the instruments' code %d — the split has broken" % [
			game.length(), instr.length()])
	var tick := RegEx.new()
	tick.compile("`([^`\\n]+)`")
	var checked := 0
	var per_file := {}
	var unresolved: Array = []
	var needle_only: Array = []
	var new_needle_only: Array = []
	# Every MENTION of a dead name is counted, not each name once (IU §1b): a known
	# name written into a new sentence is a new claim, and only its count shows it.
	var mentions := {}
	var dead_in := {}
	var texts := {"instrument-rules.md": ir, "combat-rules.md": cr, "CLAUDE.md": cm, "ways-of-working.md": wow,
		"design-rules.md": dr}
	for f in RULE_FILES:
		var pair := [f, texts[f]]
		var seen := {}
		var n_file := 0
		for m in tick.search_all(String(pair[1])):
			var t := m.get_string(1)
			if seen.has(t):
				if seen[t] != "":
					mentions[seen[t]] = int(mentions[seen[t]]) + 1
				continue
			seen[t] = ""
			var kind := _kind(t)
			if kind == "":
				continue
			checked += 1
			n_file += 1
			if t.begins_with("user://"):
				continue
			var good := false
			var w := ""
			match kind:
				"path":
					good = _path_exists(t)
				"call":
					var head := t.substr(0, t.find("("))
					w = head.get_slice(".", head.get_slice_count(".") - 1)
				"const", "ident":
					w = t
				"dotted":
					w = t.get_slice(".", 1)
			if w != "":
				good = _word_in(corpus, w)
			var key := ""
			if not good and not NOT_REPO_NAMES.has(t):
				key = "%s::%s" % [pair[0], t]
				dead_in[key] = "dead"
				if not unresolved.has(key):
					unresolved.append(key)
			if good and w != "" and not NOT_REPO_NAMES.has(t) and not _word_in(game, w) and not _word_in(instr, w):
				key = "%s::%s" % [pair[0], w]
				dead_in[key] = "needle"
				if not needle_only.has(key):
					needle_only.append(key)
			if key != "":
				seen[t] = key
				mentions[key] = int(mentions.get(key, 0)) + 1
		per_file[pair[0]] = n_file
	# A name is READ when its table carries it with at least as many mentions as
	# the files hold; the mentions past that are new sentences nobody has read.
	var unread := {}
	for k in mentions:
		var known: Array = _known(dead_in[k]).get(k, [0, ""])
		if int(mentions[k]) > int(known[0]):
			unread[k] = int(mentions[k]) - int(known[0])
	for k in unresolved:
		print("    UNRESOLVED: %s ×%d" % [k, mentions[k]])
	var new_dead: Array = unresolved.filter(func(k): return unread.has(k))
	ok(new_dead.is_empty(),
		"§1d: %d backticked name(s) in the rule files resolve nowhere in the tree: %s" % [
			new_dead.size(), " / ".join(PackedStringArray(new_dead.map(func(k): return "%s (%d unread)" % [k, unread[k]])))])
	ok(checked >= 1300 and int(per_file.get("design-rules.md", 0)) >= 900,
		"§1d: only %d names were checked, %d of them in docs/design-rules.md — the extractor has stopped matching" % [
			checked, int(per_file.get("design-rules.md", 0))])
	print("  CHECKED %d names across the five rule files (%s); %d resolve nowhere" % [checked,
		", ".join(PackedStringArray(RULE_FILES.map(func(f): return "%s %d" % [f, per_file.get(f, 0)]))), unresolved.size()])
	# (a) — a name found only inside an instrument's needle.
	for k in needle_only:
		print("  [needle only] %s ×%d — %s" % [k, mentions[k], (KNOWN_NEEDLE_ONLY.get(k, [0, "NEW: not read yet"]) as Array)[1]])
		if unread.has(k):
			new_needle_only.append("%s (%d unread)" % [k, unread[k]])
	ok(new_needle_only.is_empty(),
		"§1d(a): %d name(s) in the rule files live only inside an instrument's string — a dead name a needle keeps alive, or a key nobody has read: %s" % [
			new_needle_only.size(), " / ".join(PackedStringArray(new_needle_only))])
	var absent_broken: Array = []
	for k in KNOWN_NEEDLE_ONLY:
		var line: Array = KNOWN_NEEDLE_ONLY[k]
		var held := int(mentions.get(k, 0)) if dead_in.get(k, "") == "needle" else 0
		if held == 0 and String(line[1]).begins_with("an ABSENCE"):
			absent_broken.append("%s — %s" % [k, line[1]])
		elif held == 0:
			print("  NOTICE: %s is no longer found only in a needle — delete its KNOWN_NEEDLE_ONLY line" % k)
		elif held < int(line[0]):
			print("  NOTICE: %s is mentioned %d time(s), its line says %d — lower it" % [k, held, line[0]])
	ok(absent_broken.is_empty(),
		"§1d(c): %d name(s) a sentence says the tree does not have resolve in it now — the claim was its absence: %s" % [
			absent_broken.size(), " / ".join(PackedStringArray(absent_broken))])
	print("  (a) CHECKED %d names against the game and the instruments' code; %d live only in a needle, %d of them read" % [
		checked, needle_only.size(), needle_only.size() - new_needle_only.size()])
	# (c) — THE CEILING (IU §1b). A dead name's mention stands as a claim when it is
	# unread or read as a live one; the count of them does not rise.
	var standing: Array = []
	var n_standing := 0
	for k in mentions:
		var reading := String((_known(dead_in[k]).get(k, [0, ""]) as Array)[1])
		var n := int(unread.get(k, 0))
		if reading.begins_with("a LIVE CLAIM"):
			n = int(mentions[k])
		if n > 0:
			n_standing += n
			standing.append("%s ×%d" % [k, n])
	ok(n_standing <= LIVE_CLAIM_CEILING,
		"§1d(c): %d mention(s) of a dead name stand as a live claim in the rule files, unread or read as one, over the ceiling of %d (IU §1b) — %s" % [
			n_standing, LIVE_CLAIM_CEILING, " / ".join(PackedStringArray(standing))])
	ok(mentions.size() >= 30,
		"§1d(c): only %d dead names were found across the four rule files — the walk has stopped seeing the records it reads" % mentions.size())
	print("  (c) CHECKED %d dead names, %d mentions; %d stand as a live claim, ceiling %d" % [
		mentions.size(), mentions.values().reduce(func(a, b): return a + b, 0), n_standing, LIVE_CLAIM_CEILING])
	# (b) — a constant's value written beside its name.
	var stated := RegEx.new()
	stated.compile("`(?:[\\w.]*\\.)?([A-Z][A-Z0-9_]+)\\s*:?=\\s*([^`]+)`")
	var values := 0
	var wrong: Array = []
	for f in RULE_FILES:
		var pair := [f, texts[f]]
		for m in stated.search_all(String(pair[1])):
			var name := m.get_string(1)
			var said := m.get_string(2).strip_edges()
			var decl := RegEx.new()
			decl.compile("(?m)^\\s*(?:static\\s+)?(?:const|var)\\s+" + name + "\\s*(?::\\s*\\w+\\s*)?:?=\\s*([^\\n]+)")
			var d := decl.search(corpus)
			# An environment variable is set on a command line and declared nowhere.
			if d == null and name.begins_with("DOD_"):
				continue
			values += 1
			var held := d.get_string(1).strip_edges() if d != null else "<declared nowhere>"
			var decl_pick := ("the first declaration of %s in the corpus's walk order, `%s`" % [name, d.get_string(0).strip_edges()]) \
				if d != null else "no declaration of %s in the corpus's walk order" % name
			print("  [stated] %s: `%s` — declared %s" % [pair[0], m.get_string(0).trim_prefix("`").trim_suffix("`"), held])
			if held != said:
				wrong.append(("%s: %s is %s in the script, %s in the reference" % [pair[0], name, held, said]) + " — %s" % decl_pick)
	ok(wrong.is_empty(),
		"§1d(b): %d constant value(s) in the rule files are not the declared ones: %s" % [
			wrong.size(), " / ".join(PackedStringArray(wrong))])
	print("  (b) CHECKED %d stated constant values; %d wrong" % [values, wrong.size()])


# A name that resolves nowhere has no line to be read by: it reds until a line names
# it, and the line, a string in this gate, is what makes it resolve.
func _known(tag: String) -> Dictionary:
	return KNOWN_NEEDLE_ONLY if tag == "needle" else {}

# ── §2 — THE STATE ARCHIVE, REACHED THROUGH THE LIVE FILE ───────────────────
#
# CD's pattern, the changelog's (`check_dv` §4): the archive is found through the
# live file's OWN HEADER, never through a path written here, so moving it is one
# edit and a header that stops naming it reds. **NO SIZE IS ASSERTED** — two sizes
# agreeing is consistent with a section duplicated and one dropped. What is asked
# is the shape: the archive is there and says what it is, and no section heading
# stands in both halves, so a section is in one place or the other, never both.
func _s2_the_state_archive() -> void:
	print("\n§2 — the state archive, reached through docs/state.md's own header")
	var live := preload("res://battle_source.gd").get_file_as_string("res://docs/state.md")
	ok(live.length() > 10000, "§2: docs/state.md read back %d chars" % live.length())
	var stamp := live.find("Last rewritten")
	var mark := live.find("/state-archive.md`")
	ok(mark > 0 and (stamp < 0 or mark < stamp),
		"§2: docs/state.md's header no longer names its archive by its full path, above the Last rewritten line")
	# NO EARLY RETURN: a header that lost the name reds the arms below with it, and
	# the count stays the count (a falling count is the differ's error, DE).
	var arch_path := ""
	if mark > 0:
		var open_at := live.rfind("`", mark - 1) + 1
		arch_path = live.substr(open_at, mark + "/state-archive.md".length() - open_at)
	# DOCS CLEANUP (18 Dec) — the new header names the archive by its repo path (`DoD-archive/…`), so the
	# res://-form arm is retired and the reader resolves either spelling.
	if arch_path != "" and not arch_path.begins_with("res://"):
		arch_path = "res://" + arch_path
	var arch := preload("res://battle_source.gd").get_file_as_string(arch_path) if arch_path != "" else ""
	ok(arch.length() > 10000, "§2: the archive at %s reads %d chars" % [arch_path, arch.length()])
	ok(arch.contains("docs/state.md"), "§2: the archive does not name the live file it was cut from")
	# DOCS CLEANUP (18 Dec) — the rewritten live file holds its sections at `##`, the archive its closed blocks at
	# `###`; both levels of the live file are compared, or the arm below would compare nothing.
	var live_heads := _h3_heads(live) + _h2_heads(live)
	var arch_heads := _h3_heads(arch)
	var both: Array = []
	for h in arch_heads:
		if live_heads.has(h):
			both.append(String(h).substr(0, 90))
	ok(arch_heads.size() >= 20,
		"§2: the archive holds %d sections — the cut, or the reader, has broken" % arch_heads.size())
	ok(both.is_empty(),
		"§2: %d section(s) stand in both docs/state.md and its archive: %s" % [both.size(), " / ".join(PackedStringArray(both))])
	var struck := 0
	for h2 in live_heads:
		if String(h2).begins_with("~~"):
			struck += 1
	print("  the live file: %d sections, %d with a struck heading; the archive: %d sections; %d in both" % [
		live_heads.size(), struck, arch_heads.size(), both.size()])


func _h2_heads(txt: String) -> Array:
	var out: Array = []
	for line in txt.split("\n"):
		if line.begins_with("## "):
			out.append(line.substr(3).strip_edges())
	return out


func _h3_heads(txt: String) -> Array:
	var out: Array = []
	for line in txt.split("\n"):
		if line.begins_with("### "):
			out.append(line.substr(4).strip_edges())
	return out


# ── §3 — THE TWO RULES EVERY BRIEF WROTE BY HAND ────────────────────────────
#
# HV §3e counted them: *write the docs before the verification run* in 89 of 94
# briefs and *read the rows of `ps`* in 51, and in no rule file. They bind how a
# batch verifies itself, so they are INSTRUMENT rules and live in the reference —
# each as a block with its row (§1a holds the row), a sentence out of its body
# pinned against the reference, and the same sentence absent from `CLAUDE.md`
# with case set aside, which is the placement §1c exists to hold.
func _s3_the_two_rules() -> void:
	print("\n§3 — the two rules every brief wrote by hand, in the instrument rules")
	var ir := preload("res://battle_source.gd").get_file_as_string("res://docs/instrument-rules.md")
	var cm := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	ok(ir.contains("## STANDING RULE — WRITE THE DOCUMENTS BEFORE THE VERIFICATION RUN"),
		"§3: the instrument rules carry no block for writing the documents before the run")
	ok(ir.contains("A DOCUMENT EDITED AFTER THE RUN IS A TREE THE RUN DID NOT READ"),
		"§3: the documents rule has lost the sentence that says why")
	ok(ir.contains("## STANDING RULE — READ THE ROWS OF `ps`, NEVER A `grep -c`"),
		"§3: the instrument rules carry no block for reading the rows of ps")
	ok(ir.contains("A COUNT OVER `ps` COUNTS THE SEARCH TOO"),
		"§3: the ps rule has lost the sentence that says why")
	ok(not cm.to_lower().contains("a document edited after the run is a tree the run did not read"),
		"§3: the documents rule is written into CLAUDE.md as well — an instrument rule lives in the reference")
	ok(not cm.to_lower().contains("a count over `ps` counts the search too"),
		"§3: the ps rule is written into CLAUDE.md as well — an instrument rule lives in the reference")


# ── §5 — THE RULINGS, WHERE A FUTURE SESSION READS THEM ─────────────────────
# DOCS CLEANUP (18 Dec): the two carrier rulings are game rules and moved to docs/design-rules.md, so they are read
# there; the ceiling block's shape ruling and the instrument pointer's wording went with the old CLAUDE.md (archived
# in DoD-archive/) and are retired.
func _s5_the_rulings() -> void:
	print("\n§5 — HV's rulings, recorded in docs/design-rules.md")
	var cm := preload("res://battle_source.gd").get_file_as_string("res://docs/design-rules.md")
	ok(cm.contains("Frostbind's binding are laid with the carry held off"),
		"§5: the carrier rule does not record the Frostbind ruling")
	ok(cm.contains("a Covenant takes its share — kept, ruled"),
		"§5: the carrier rule does not record why the Covenant half is kept")
