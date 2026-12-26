# BATCH EK — THE ARCHETYPE TAGS, AND THE PROOF THAT THEY DO NOTHING YET.
#
#   §1  COVERAGE — every draft card, every protected core, every rune carries a
#       tag, and the populations are DERIVED from the pools rather than listed
#   §2  THE VOCABULARY — every tag used is one of the six, at most two a card,
#       the first is the primary, and no card carries the same tag twice
#   §3  INERTNESS — no read site consults a tag for anything but display
#   §4  THE NAME SWEEP (BR §1) — no tag word is an ability, a talent node, a
#       status LABEL or a rune name, asserted LIVE so a future card trips it
#   §5  ONE BUILDER — `card_tag_line` is the only place a tag line is composed
#
# **WHY THIS GATE EXISTS AT ALL, GIVEN THE BATCH RULES NOTHING.** A gate
# encodes a ruling, and EK carries two. The first is that the vocabulary is
# SIX MECHANICS rather than six status names — the measurement is in
# `docs/reports/EK.md` §1 and `Classes.CARD_TAGS`'s header, and §2 here pins
# the set so a seventh word cannot arrive without somebody saying so. The
# second is §4's ruling: the tags are MECHANICALLY INERT in this batch by
# decision, not by accident, and **inertness is the one property that decays
# silently** — the day a clause reads a tag count, nothing else in the tree
# would notice.
#
# **§3 IS THE LOAD-BEARING ONE AND IT IS A POPULATION ASSERTION, NOT A GREP
# FOR A SHAPE.** It sweeps every `.gd` in the repo, comment-stripped, for any
# mention of the tag surface, and requires the set of files that name it to be
# EXACTLY the authored set: the two definitions, the one display surface, and
# the two targets that check it. A rule that only forbade `if tag ==` would be
# blind to every other way of reading one.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_ek.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

var _g := Gate.new()


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	_s1_coverage()
	_s2_vocabulary()
	_s3_inertness()
	_s4_name_sweep()
	_s5_one_builder()
	_g.report(self)


# ── §1 — COVERAGE ───────────────────────────────────────────────────────────
# **THE POPULATION IS `Classes.ability_corpus()` AND NOTHING ELSE, WHICH IS DA
# §3's RULE APPLIED RATHER THAN EXEMPTED.** The first draft of this gate read
# `spec_draft_pool` and `class_draft_pool` to say "every DRAFT card carries a
# tag" — and `check_da` §3 called it, correctly: that fingerprint is the two
# pool accessors, and a gate carrying both is re-deriving the corpus. **The
# exemption was not taken.** The corpus is a SUPERSET of the draft, the boss
# pools and the cores, so a corpus-wide coverage assertion answers the draft
# question and three more besides — `check_do`, `check_dp` and `check_dr` all
# record that needing no exemption is better than having one, and this is the
# fourth time that has been the cheaper answer.
#
# The cores are read through `protected_names`, which is not a pool accessor
# and is the only thing that knows what a spec opens holding.
func _s1_coverage() -> void:
	print("--- EK §1: coverage ---")
	var corpus: Array = Classes.ability_corpus()
	var corpus_missing: Array = []
	for ab in corpus:
		if Classes.card_tags(ab.display_name).is_empty():
			corpus_missing.append(ab.display_name)
	ok(corpus_missing.is_empty(),
		"every ability in the corpus carries a tag (%d without: %s)" % [
			corpus_missing.size(), ", ".join(corpus_missing)])
	print("    the corpus is %d abilities and %d carry a tag" % [
		corpus.size(), corpus.size() - corpus_missing.size()])

	var cores := {}
	for spec in Classes.SPEC_INFO:
		for nm in Classes.protected_names(String(spec)):
			cores[String(nm)] = true
	var core_missing: Array = []
	for nm2 in cores:
		if Classes.card_tags(String(nm2)).is_empty():
			core_missing.append(nm2)
	ok(core_missing.is_empty(),
		"every protected core carries a tag (%d without: %s)" % [
			core_missing.size(), ", ".join(core_missing)])
	print("    the protected cores are %d distinct names" % cores.size())

	# **AND THE TABLE MUST NOT OUTRUN THE CORPUS EITHER.** A row for a name
	# nothing resolves is a tag on a card that does not exist — the shape
	# `CLASS_POOLS` spent eighteen batches in.
	var live := {}
	for ab2 in corpus:
		live[ab2.display_name] = true
	var orphan: Array = []
	for key in Classes.CARD_TAGS:
		if not live.has(String(key)):
			orphan.append(key)
	ok(orphan.is_empty(), "no CARD_TAGS row names an ability outside the corpus (%s)"
		% ", ".join(orphan))
	ok(Classes.CARD_TAGS.size() == corpus.size(),
		"the table and the corpus are the same size (%d / %d)" % [
			Classes.CARD_TAGS.size(), corpus.size()])

	var rune_missing: Array = []
	var engines_all := 0
	var engines_untagged := 0
	for rid in Runes.ids():
		var is_engine := Runes.is_engine_rune(String(rid))
		if is_engine:
			engines_all += 1
		if Runes.rune_tags(String(rid)).is_empty():
			if is_engine:
				engines_untagged += 1
			else:
				rune_missing.append(rid)
	ok(rune_missing.is_empty(), "every authored ORDINARY rune carries a tag (%d without: %s)"
		% [rune_missing.size(), ", ".join(rune_missing)])
	# BATCH GK — THE ENGINE RUNES CARRY NONE, AND THIS GATE MAY NOT CLOSE THAT.
	# A tag says what a payload does; an engine rune has no payload — its engine
	# is a rule — and which words an engine wears is the designer's to say
	# (NEEDS A RULING, GK's report). The exemption is the engine runes as a set.
	ok(engines_all > 0 and engines_untagged == engines_all,
		"...and the %d engine runes are exempt as a set, untagged until a ruling (%d untagged)"
			% [engines_all, engines_untagged])
	print("    the rune layer is %d authored runes" % Runes.ids().size())
	var rune_orphan: Array = []
	for rk in Runes.RUNE_TAGS:
		if not Runes.ids().has(String(rk)):
			rune_orphan.append(rk)
	ok(rune_orphan.is_empty(), "no RUNE_TAGS row names a rune that is not authored (%s)"
		% ", ".join(rune_orphan))


# ── §2 — THE VOCABULARY ─────────────────────────────────────────────────────
func _s2_vocabulary() -> void:
	print("--- EK §2: the vocabulary ---")
	# BATCH EL §2 — SEVEN. MARK joined and six of the six were renamed; the
	# EQUALITY is what makes an eighth a decision somebody made, which is why
	# it is BUMPED rather than loosened to a `>=` (CV's idiom). **Seven is the
	# stated ceiling** — `Classes.TAG_ORDER`'s header carries the argument.
	ok(Classes.TAG_ORDER.size() == 7, "the vocabulary is seven words (%d)"
		% Classes.TAG_ORDER.size())
	ok(Classes.TAG_INFO.size() == Classes.TAG_ORDER.size(),
		"TAG_INFO and TAG_ORDER hold the same number of words (%d / %d)" % [
			Classes.TAG_INFO.size(), Classes.TAG_ORDER.size()])
	var no_meaning: Array = []
	for t in Classes.TAG_ORDER:
		if Classes.tag_meaning(String(t)) == "":
			no_meaning.append(t)
	ok(no_meaning.is_empty(), "every tag states what it means (%s)" % ", ".join(no_meaning))

	var bad_word: Array = []
	var too_many: Array = []
	var repeated: Array = []
	for key in Classes.CARD_TAGS:
		var t2: Array = Classes.CARD_TAGS[key]
		if t2.size() < 1 or t2.size() > 2:
			too_many.append("%s(%d)" % [key, t2.size()])
		var seen := {}
		for x in t2:
			if not Classes.TAG_ORDER.has(String(x)):
				bad_word.append("%s:%s" % [key, x])
			if seen.has(String(x)):
				repeated.append(key)
			seen[String(x)] = true
	ok(bad_word.is_empty(), "every ability tag is one of the six (%s)" % ", ".join(bad_word))
	ok(too_many.is_empty(), "every ability carries one or two tags (%s)" % ", ".join(too_many))
	ok(repeated.is_empty(), "no ability carries the same tag twice (%s)" % ", ".join(repeated))

	var r_bad: Array = []
	var r_many: Array = []
	var r_rep: Array = []
	for rk in Runes.RUNE_TAGS:
		var rt: Array = Runes.RUNE_TAGS[rk]
		if rt.size() < 1 or rt.size() > 2:
			r_many.append("%s(%d)" % [rk, rt.size()])
		var rseen := {}
		for y in rt:
			if not Classes.TAG_ORDER.has(String(y)):
				r_bad.append("%s:%s" % [rk, y])
			if rseen.has(String(y)):
				r_rep.append(rk)
			rseen[String(y)] = true
	ok(r_bad.is_empty(), "every rune tag is one of the six (%s)" % ", ".join(r_bad))
	ok(r_many.is_empty(), "every rune carries one or two tags (%s)" % ", ".join(r_many))
	ok(r_rep.is_empty(), "no rune carries the same tag twice (%s)" % ", ".join(r_rep))

	# THE PRIMARY IS THE FIRST ELEMENT AND NOTHING ELSE DECIDES IT.
	var wrong_primary: Array = []
	for key2 in Classes.CARD_TAGS:
		var t3: Array = Classes.CARD_TAGS[key2]
		if Classes.card_tag_primary(String(key2)) != String(t3[0]):
			wrong_primary.append(key2)
	ok(wrong_primary.is_empty(), "the primary is the first element on every row (%s)"
		% ", ".join(wrong_primary))

	# **A COUNT IS PRINTED AND NOT ASSERTED.** The spread is a fact about
	# today's corpus and it moves whenever a pool does; the PROPERTY above is
	# what is worth pinning (DX §1).
	var spread := {}
	for t4 in Classes.TAG_ORDER:
		spread[t4] = 0
	for key3 in Classes.CARD_TAGS:
		var p := Classes.card_tag_primary(String(key3))
		spread[p] = int(spread.get(p, 0)) + 1
	var line := ""
	for t5 in Classes.TAG_ORDER:
		line += "%s %d   " % [t5, int(spread[t5])]
	print("    primary spread over %d abilities: %s" % [Classes.CARD_TAGS.size(), line])


# ── §3 — INERTNESS ──────────────────────────────────────────────────────────
# **THE ONE PROPERTY THAT DECAYS SILENTLY.** Every `.gd` in the repo is swept,
# comment-stripped, for any mention of the tag surface, and the set of files
# that name it must be EXACTLY this list. A batch that keys a clause off a tag
# has to move a line here and say why.
# **BATCH ES §4 ADDED FIVE NAMES AND THAT IS THE POINT OF KEEPING THIS LIST
# AUTHORED.** ES built the reading machinery — a census, a count, a breadth and
# the two predicates a rune asks through — and every one of them is a new way to
# read a tag. A sweep that did not grow with them would go on reporting the
# population it was written for while the real one moved underneath it, which is
# the exact failure `check_dw` exists to catch one layer up.
#
# **BATCH EZ ADDED EIGHT MORE, AND BATCH FN TOOK THE SAME EIGHT BACK OUT.** ES
# built the machinery and nothing read it; EZ is where twenty-one runes finally
# did, through the PRIMARY-ONLY arithmetic and the two fraction conditions §0
# ruled (`primary_tag_count` / `primary_tag_census` / `primary_tag_peak`,
# `threshold_met` / `breadth_met_fraction`, `loadout_condition_met`) and the two
# surfaces that printed the state ES required be visible (`threshold_line`,
# `breadth_line`). **FK retired THRESHOLD and BREADTH going forward and FN took
# them off the eight runes that still carried one, so all eight names are gone
# from the tree** — `check_fn` §2 asserts each is absent AND uncalled.
#
# **THEY COME OFF THIS LIST RATHER THAN STAYING ON IT AT ZERO**, and the reason
# is this section's own: a word here is a WAY TO READ A TAG, and a way that
# does not exist cannot be one. Leaving them would make `TAG_DEFINERS` pass for
# a reason that is no longer true — `classes.gd` would still be sweeping clean
# on nine words instead of on the six it actually holds. The removal is recorded
# in the comment rather than in a zero, which is EA §5's rule about a population
# that shrinks.
const TAG_SURFACE := ["CARD_TAGS", "card_tags", "card_tag_primary",
	"card_tag_line", "TAG_INFO", "TAG_ORDER", "tag_meaning",
	"RUNE_TAGS", "rune_tags", "rune_tag_line",
	"tag_count", "tag_census", "tag_breadth", "tag_threshold_met",
	"breadth_met"]

# The authored readers, SPLIT IN TWO AT BATCH EL §3 BECAUSE THEY ARE TWO
# DIFFERENT CLAIMS AND ONLY ONE OF THEM IS ABOUT THE GAME.
#
# **EL's BRIEF RULED THAT THIS POPULATION MUST NOT MOVE, AND IT MOVED — BY ONE
# GATE.** `check_el.gd` reads `CARD_TAGS` to derive MARK's population out of
# `battle.DISPEL_NEVER`, so it names the tag surface and lands in the sweep.
# **That is a sixth CHECKER, not a sixth reader**, and rolling the two counts
# into one number is what made the brief's rule impossible to obey without
# either weakening the gate or refusing to write one.
#
# **THE HALF THAT IS A CLAIM ABOUT THE GAME. IT WAS THREE FROM EK TO ER AND IT
# IS FOUR AT BATCH ES §4, WHICH IS THE BATCH THAT ENDED THE TAGS' INERTNESS.**
# Two files DEFINE the tables (`classes.gd` the cards' and the counting
# primitives, `runes.gd` the runes' and the two predicates a rune asks through)
# and TWO DISPLAY them: `map_screen.gd` draws the draft card's tag line and now
# the loadout panel's census, and **`party_screen.gd` IS THE FOURTH** — the hero
# sheet, which `docs/state.md` has recommended as the tags' surface since EK and
# which is the only screen where a player reads a whole loadout at once.
#
# **WHY A FOURTH IS ALLOWED HERE WHEN A FOURTH WAS THE THING EK ASSERTED
# AGAINST.** EK's claim was that nothing reads a tag for anything but DISPLAY,
# and that is still exactly the claim: both new readers draw a line and neither
# branches on a tag — asserted below, over `TAG_ORDER` itself. What moved is the
# number of places that display one, not what displaying one is allowed to do.
#
# **BATCH FN LEFT THIS LIST AT FOUR AND CHANGED WHAT TWO OF THEM DRAW.** The
# `RUNE CONDITIONS` line came off the loadout panel and the hero sheet with the
# conditions it displayed; both screens keep their `CARRIED BY TAG` census, so
# both are still DISPLAYS and both are still here. **The tags are player-facing
# and are not conditions** — that is EK's whole point and it survives the
# retirement untouched.
#
# **BATCH IH §3 — AND THE HERO SHEET LEFT IT.** The sheet shows what the hero is, and its
# `CARRIED BY TAG` census went with the cards to the loadout panel, which is the one display
# now; `party_screen.gd` names no tag surface and is held in `NO_TAG_FILES` below.
# **BATCH MA — THE TRADE'S THREE JOINED IT**: an ability among them shows its tag line, as a pick's tile does.
const TAG_DEFINERS := ["scripts/classes.gd", "scripts/map_screen.gd", "scripts/runes.gd", "scripts/trade_panel.gd"]

# ── BATCH EZ — A THIRD CATEGORY, BECAUSE §3's CLAIM CHANGED AND SAYING SO IS
# THE WHOLE JOB OF THIS SECTION ────────────────────────────────────────────
#
# **EK's CLAIM WAS "NOTHING READS A TAG FOR ANYTHING BUT DISPLAY". THAT ENDED
# AT BATCH EZ AND IT ENDED DELIBERATELY**: twenty-one runes are authored and
# eight of them are gated on §0's two loadout conditions, so a payload is now
# refused or applied on the strength of a tag count. **This list is that fact,
# written down.**
#
# A CONSUMER IS A FILE THAT REACHES THE MACHINERY WITHOUT HOLDING ANY OF IT.
# `talents.gd` calls `Runes.loadout_condition_met` and hands the whole
# `condition` dict through; it names no tag WORD, no table, no census and no
# predicate — asserted below, and that is a stricter claim than the one it
# replaces. The rune layer's vocabulary stays in the rune layer (ES §4's rule),
# and the one door is the only thing that crosses the line.
#
# **A SECOND CONSUMER IS A DECISION SOMEBODY HAS TO MAKE.** The list is
# authored, so the day `battle.gd` or `run_state.gd` starts asking a loadout
# question — recounting per hit, say, which ES §4 explicitly rules against —
# this section is what says so.
#
# ── BATCH FN — THE LIST IS EMPTY AGAIN, AND THAT IS A TIGHTER BOUND ─────────
# **`talents.gd` WAS THE ONE CONSUMER AND IT IS BACK IN `NO_TAG_FILES`.** EZ
# moved it here because `condition_met` handed the whole `cond` dict to
# `Runes.loadout_condition_met`; FN retired both tag conditions, so that call is
# gone and the file names no word of the surface at all. **A file asserted to
# name NOTHING is a stronger claim than one asserted to name exactly the door**,
# which is the direction EZ's own comment said this category could move back in.
# The category is KEPT at zero rather than deleted: the day a rune asks a
# loadout question again, the door comes back and it comes back here.
const TAG_CONSUMERS: Array = []

# The one word a consumer is allowed to name: the door itself. **The door does
# not exist today** (FN removed it), so this is the NAME the next one would
# have to take rather than a live spelling — kept for the same reason the
# category above is.
const TAG_DOOR := "loadout_condition_met"

# The half that is a claim about the INSTRUMENTS. A gate reading a tag cannot
# change how the game behaves, so this list grows with the tree — but it is
# still AUTHORED rather than derived from a `check_*.gd` glob, because a
# derived list would bless a gate that started doing something else.
# **BATCH EZ ADDED THE FIFTH.** `check_ez.gd` is the gate for the twenty-one
# runes and it drives both fraction conditions, so it names the surface for the
# ordinary reason a checker does. It is a CHECKER and not a reader: nothing it
# does changes how the game behaves, which is the whole reason this half of the
# population is allowed to grow with the tree while the other half is not.
# **BATCH FE ADDED THE SEVENTH, AND FOR THE SAME REASON AGAIN.** `check_fe.gd`
# is the gate for the ruling that carried FD's demotion into `RUNE_TAGS`, so it
# reads that table and `CARD_TAGS` both — the second as its positive arm, because
# a batch that "fixed" the runes by re-breaking the cards is the failure this
# list exists to make visible. **Listed, not exempted.**
#
# **BATCH FD ADDED THE SIXTH, AND FOR THE SAME REASON.** `check_fd.gd` is the
# gate for FD §2's ruling that no card carries BREAK as its PRIMARY, so it reads
# `CARD_TAGS`, `TAG_ORDER`, `RUNE_TAGS` and `primary_tag_peak`. **It changes no
# behaviour and it is not exempted** — it is listed, which is what this half of
# the population is for.
#
# **BATCH FH ADDED THE EIGHTH, AND FOR THE SAME REASON A THIRD TIME.**
# `check_fh.gd` drives a whole run through the real screens, and two of the
# things it drives are tag surfaces: §2 reads `Classes.card_tag_line` OFF THE
# DRAFT CARD — EK §3's own feature, checked on the screen where the decision
# happens rather than off the table — and §4 breaks and restores a rune's tag
# threshold by benching, which needs `TAG_ORDER` and `primary_tag_count`. **It
# changes no behaviour and it is not exempted; it is listed**, which is what
# this half of the population is for. **AND IT IS THE THIRD BATCH RUNNING TO
# LEARN THAT A NEW GATE JOINS THIS LIST BY EXISTING**: FH's second pre-pass
# ran a chosen subset rather than every gate, so this red arrived from the
# battery instead of from the pre-pass that was written to catch it.
# **BATCH FK ADDED THE NINTH, AND IT IS THE FOURTH BATCH RUNNING TO LEARN THAT
# A NEW GATE JOINS THIS LIST BY EXISTING.** `check_fk.gd` §2 asserts that not
# one of FK's thirty-nine runes carries a THRESHOLD or a BREADTH — the two gated
# secondaries the designer retired going forward — and that the six already
# shipped ARE still gated, so it reads `tag_threshold` and `tag_breadth` off the
# payloads. **It changes no behaviour and it is not exempted; it is listed**,
# which is what this half of the population is for.
# **BATCH FN ADDED THE TENTH, AND IT IS THE FIFTH BATCH RUNNING TO LEARN THAT
# A NEW GATE JOINS THIS LIST BY EXISTING.** `check_fn.gd` is the gate for the
# ungating: §1 reads the payloads and `RUNE_SHAPES` for a retired secondary, §2
# sweeps `classes.gd` and `runes.gd` for the nine names that came out and the
# seven that stayed, and §4 builds its failing loadouts off `TAG_ORDER` and
# `card_tag_primary`. **It changes no behaviour and it is not exempted; it is
# listed.**
# **BATCH FO ADDED THE ELEVENTH, AND IT IS THE SIXTH BATCH RUNNING TO LEARN
# THAT A NEW GATE JOINS THIS LIST BY EXISTING.** `check_fo.gd` §2c asserts the
# Shared Mark carries a `RUNE_TAGS` row — the new rune replaces the Wide Watch,
# whose row is KEPT because a retired entry still resolves, so the table grows
# where the live pool does not and `check_fe` §1's RESOURCE column moves with
# it. **It changes no behaviour and it is not exempted; it is listed.**
# **AND THIS ARM CAUGHT IT RATHER THAN THE BATCH PREDICTING IT**, which is the
# same sentence the five notes above carry: the pre-pass that would have found
# it has to run EVERY gate, and a chosen subset is what keeps missing this one.
# **BATCH GN ADDED THE TWELFTH, AND IT IS THE SEVENTH BATCH RUNNING TO LEARN
# THAT A NEW GATE JOINS THIS LIST BY EXISTING.** `check_gn.gd` §0 asserts that
# Magic Burst and Nexus Ward — the kit's new card and its renamed one — each
# carry a `CARD_TAGS` row. **It changes no behaviour and it is not exempted; it
# is listed.** The pre-pass caught it, because the pre-pass ran every gate.
# **BATCH GU ADDED `check_gu.gd`, AND FOR ONCE THE LIST WAS WRITTEN BEFORE THE
# BATTERY RATHER THAN LEARNED FROM IT.** Its §1 and §2 ask each card's PRIMARY
# tag: the swap and the kit's strikes do different jobs, and three cards the
# field role pairs with Snare Trap are a MARK, a RESOURCE card and a MARK. **It
# changes no behaviour and it is not exempted; it is listed.**
# **BATCH HD ADDED `test_batch_ar.gd`, THE FIRST SUITE ON THE LIST, AND THE
# PRE-PASS CAUGHT IT RATHER THAN THE BATCH.** HD §2 retired AR's *his opening
# kit is still all fire* and asserts the fact that retired it in its place — the
# Pyromancer opens with a DEFENSE card of the Mage class kit — so it asks each
# opening card's tags through `Classes.card_tags`. **It changes no behaviour and
# it is not exempted; it is listed.** A suite joins the list the same way a gate
# does: by checking a tag, which is all this half of the population records.
# **BATCH HF ADDED `check_hf.gd`, LISTED BEFORE THE BATTERY.** Its §0 asks each of
# the fifteen class runes, and Summon Aper, for a row in the tables — the owed row
# EK §1 requires of any new rune or card. **It changes no behaviour and it is not
# exempted; it is listed.**
# **BATCH HO ADDED `check_ho.gd`, LISTED BEFORE THE BATTERY.** Its §5a asks each of
# the two crest runes for its tag row and its shape row — the same owed row, for the
# first runes that belong to no class. **It changes no behaviour and it is not
# exempted; it is listed.**
# **BATCH HP ADDED `check_hp.gd`, LISTED BEFORE THE BATTERY.** Its §2a asks each of
# the three live crest runes for its tag row and its shape row — the owed row EK §1
# requires of any new rune. **It changes no behaviour and it is not exempted; it is
# listed.**
# **BATCH IF ADDED `check_if.gd`, LISTED BEFORE THE BATTERY.** Its §2 asks that Smoulder, the card IF authored, has
# its `CARD_TAGS` row — a card without one is a card the draft's tag line cannot draw — so it names the surface.
# **BATCH KX ADDED `check_kx.gd`, LISTED (ITS PRE-RUN FOUND IT, NOT ITS AUTHOR).** Its §7 sweeps every name in the game for
# Marrowfire's near-misses, and the tags are one population of names, as in `check_jg`'s §3h. **It changes no behaviour and
# it is not exempted; it is listed.**
# **BATCH KY ADDED `check_ky.gd`, LISTED BEFORE THE PRE-RUN.** Its §7 sweeps every name in the game for Foxglove's near-misses,
# the tags among them, as `check_kx`'s does. **It changes no behaviour and it is not exempted; it is listed.**
# **BATCH KZ ADDED `check_kz.gd`, LISTED BEFORE THE PRE-RUN.** Its §7 sweeps every name in the game for Reckoning's
# near-misses, the tags among them, as `check_ky`'s does. **It changes no behaviour and it is not exempted; it is listed.**
const TAG_CHECKERS := ["check_ek.gd", "check_el.gd", "check_es.gd",
	"check_ez.gd", "check_fd.gd", "check_fe.gd", "check_fh.gd",
	"check_fk.gd", "check_fn.gd", "check_fo.gd", "check_gn.gd",
	"check_go.gd", "check_gu.gd", "check_hf.gd", "check_ho.gd", "check_hp.gd",
	"check_if.gd", "check_jg.gd", "check_jh.gd", "check_kx.gd", "check_ky.gd", "check_kz.gd", "check_map_screen.gd", "test_batch_ar.gd"]

# The files a MECHANIC would have to live in. Asserted at ZERO separately from
# the set above, because "the set is exactly these five" and "battle.gd holds
# none" fail in different ways and the second is the one that matters.
# **BATCH EZ MOVED `talents.gd` OUT OF THIS LIST AND INTO `TAG_CONSUMERS`, AND
# THE LIST DID NOT GET WEAKER FOR IT** — that file is asserted to name exactly
# ONE word of the surface (the door) and nothing else, which is a tighter bound
# than "none", not a looser one. **The five that remain are the ones where a
# MECHANIC would have to live**, and `battle.gd` is still the one that matters:
# ES §4 rules the count is read at the SPAWN and never in the strike loop, and
# `battle.gd` holding zero is what says that rule is still obeyed.
# **BATCH FN PUT `talents.gd` BACK, WHICH IS THE SIXTH.** It left this list at
# EZ because it named the one door; the door is gone, so it names nothing again.
const NO_TAG_FILES := ["scripts/battle.gd", "scripts/unit.gd",
	"scripts/run_state.gd", "scripts/run_sim.gd",
	"scripts/ability.gd", "scripts/talents.gd", "scripts/party_screen.gd"]

func _s3_inertness() -> void:
	print("--- EK §3: inertness ---")
	var found := {}
	var walked := 0
	for path in _all_gd():
		var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + path))
		if src == "":
			continue
		walked += 1
		for word in TAG_SURFACE:
			if src.contains(String(word)):
				found[path] = true
				break
	# **THE SWEEP ASSERTS ITS OWN POPULATION** (EA §5): a walk that read nothing
	# would report a clean tree.
	ok(walked >= 80, "the inertness sweep read a real population (%d .gd files)" % walked)
	var names: Array = found.keys()
	names.sort()
	# THE TWO HALVES FAIL SEPARATELY. A fourth file in the shipped game naming
	# a tag is a different fault from a fourth gate checking one, and reporting
	# them as one number is what stopped this section from being obeyable.
	var in_game: Array = []
	var in_gates: Array = []
	for n in names:
		if String(n).begins_with("check_") or String(n).begins_with("test_"):
			in_gates.append(n)
		else:
			in_game.append(n)
	var def_expected: Array = TAG_DEFINERS.duplicate()
	def_expected.append_array(TAG_CONSUMERS)
	def_expected.sort()
	var chk_expected: Array = TAG_CHECKERS.duplicate()
	chk_expected.sort()
	ok(in_game == def_expected,
		"exactly the authored FILES in the GAME name a tag — found [%s], expected [%s]"
			% [", ".join(in_game), ", ".join(def_expected)])
	ok(in_gates == chk_expected,
		"exactly the authored TARGETS check a tag — found [%s], expected [%s]"
			% [", ".join(in_gates), ", ".join(chk_expected)])
	print("    %d of %d .gd files name the tag surface (%d in the game, %d in the targets)"
		% [names.size(), walked, in_game.size(), in_gates.size()])

	# **THE CONSUMERS NAME THE DOOR AND NOTHING ELSE.** Asserted as an equality
	# rather than as "contains the door", so a consumer that started reading a
	# census, a count or a predicate directly turns this red — which is the
	# failure the third category exists to catch and the one a bare membership
	# test would bless.
	for fc in TAG_CONSUMERS:
		var cbody := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + fc))
		var cnamed: Array = []
		for cw in TAG_SURFACE:
			if cbody.contains(String(cw)):
				cnamed.append(String(cw))
		ok(cnamed == [TAG_DOOR],
			"%s reaches the machinery through the one door and nothing else — names [%s]"
				% [fc, ", ".join(cnamed)])
		var ctagged: Array = []
		for ctw in Classes.TAG_ORDER:
			if cbody.contains('"%s"' % String(ctw)):
				ctagged.append(String(ctw))
		ok(ctagged.is_empty(),
			"%s names no tag WORD (%s) — the vocabulary stays in the rune layer"
				% [fc, ", ".join(ctagged)])

	for f in NO_TAG_FILES:
		var body := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + f))
		var hits: Array = []
		for w2 in TAG_SURFACE:
			if body.contains(String(w2)):
				hits.append(w2)
		ok(hits.is_empty(), "%s reads no tag (%s)" % [f, ", ".join(hits)])

	# **AND THE DISPLAY SURFACES ONLY DISPLAY. BATCH ES §4 RE-POINTED THIS RULE
	# RATHER THAN LOOSENING IT, AND THE NEW SHAPE IS STRICTER.** It used to
	# forbid `map_screen.gd` from naming anything but the line builder, which was
	# a proxy for "does not branch on a tag" — and ES made the proxy wrong
	# without making the property wrong: a census IS a display, and both screens
	# take one now.
	#
	# **THE PROPERTY ITSELF IS ASSERTABLE AND IS ASSERTED: A SURFACE MAY NOT NAME
	# A TAG WORD.** You cannot branch on a tag without naming it, and iterating
	# `TAG_ORDER` — which is what a census display does — never does. The
	# population is `TAG_ORDER` itself rather than a list, so an eighth tag is
	# covered by doing nothing.
	for f2 in ["scripts/map_screen.gd"]:
		var disp := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + f2))
		var named: Array = []
		for tw in Classes.TAG_ORDER:
			if disp.contains('"%s"' % String(tw)):
				named.append(String(tw))
		ok(named.is_empty(),
			"%s names a tag word (%s) — a display surface iterates TAG_ORDER, it does not branch on a tag"
				% [f2, ", ".join(named)])
	# The builder is still called exactly once, which is what stops a second
	# copy of the draft card's line.
	var ms := Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/map_screen.gd"))
	var reads: int = ms.count("card_tag_line")
	ok(reads == 1, "map_screen builds the draft line once (%d)" % reads)
	for w3 in ["CARD_TAGS", "card_tags(", "TAG_INFO", "card_tag_primary"]:
		ok(not ms.contains(String(w3)),
			"map_screen does not reach past the builder for %s" % w3)


func _all_gd() -> Array:
	var out: Array = []
	var stack: Array = ["res://"]
	while not stack.is_empty():
		var dir_path := String(stack.pop_back())
		var d := DirAccess.open(dir_path)
		if d == null:
			continue
		for sub in d.get_directories():
			if sub.begins_with(".") or sub == "assets":
				continue
			stack.append(dir_path + sub + "/")
		for f in d.get_files():
			if f.ends_with(".gd"):
				out.append((dir_path + f).replace("res://", ""))
	out.sort()
	return out


# ── §4 — THE NAME SWEEP (BR §1) ─────────────────────────────────────────────
# **ASSERTED LIVE, NOT RECORDED.** EK renamed two of its six because they
# collided — WARD with the `Ward` chip, TEMPO with the `Tempo` chip and three
# talent nodes — and **EL took TEMPO back by moving the chip, the nodes and the
# LANE instead** (§1). The whole point of either rename is that the collision
# must not come back. A card, node, lane, item, status or rune authored later
# with one of these seven words trips here.
# **BATCH EL §3 — THE POPULATION GREW AND ONE TAG CARRIES NAMED EXEMPTIONS.**
#
# TWO SURFACES WERE ADDED, BOTH BECAUSE EK'S OWN SWEEP MISSED THEM. `_node_names`
# collects `"name"` keys, so a talent LANE — which lives under `"lane"` — was
# invisible: `Tempo` was the Sharpshooter's third lane as well as a chip and
# three nodes, and EL had to free nine more strings than its brief listed. ITEM
# names were absent too, and the pouch button on the map screen renders
# `Defense` — the same screen the draft card's tag line is drawn on.
#
# **AND `MARK` SHIPS WITH FOUR NAMED COLLISIONS, WHICH IS NOT WHAT HAPPENED TO
# WARD AND TEMPO.** Those two named DIFFERENT things wearing one word. Hunter's
# Mark, Quarry's Mark and Mark of the Hunt ARE marks and all three CARRY the
# tag, and the `party_mark` chip reads "Hunter's Mark" for the same reason. The
# exemption is a LIST rather than a skip, so a fifth collision — a new card, a
# node, a rune — still turns this section red.
const CLASH_EXEMPT := {
	# **BATCH EZ ADDED THE FIFTH, AND IT IS THE FIRST THAT IS A RUNE.** The
	# Standing Mark is the Occultist's, and the mark it names is RUIN — which
	# is a mark, carries the tag, and is the same-meaning collision EL's rule
	# ships and names. **The rune's own tag row is `["DEBUFF", "DEFENSE"]` and
	# not MARK**, because MARK means "lays a lasting mark on ONE enemy" and Ruin
	# is the Occultist's whole board; the word in the name is doing different
	# work from the word in the vocabulary, which is exactly the case the
	# exemption list exists to record rather than to hide.
	# **BATCH FO ADDED THE SIXTH, AND IT IS THE SECOND RUNE — CAUGHT BY THIS
	# GATE RATHER THAN BY THE BATCH.** FO's own BR §1 sweep over 1,363 labels
	# read the Shared Mark clean on both hard tests (0 exact, 0 containment) and
	# flagged nineteen shared-word near-misses; **this equality is what turned
	# one of them into a decision.** It is the EZ case again: the mark the rune
	# names is the Sharpshooter's `last_attack_target` — a lasting mark on ONE
	# enemy, so it really is a mark and the word is doing the same work — while
	# **the rune's own tag row is `["RESOURCE"]` and not MARK**, because what
	# the rune DOES is build a meter. The word in the name and the word in the
	# vocabulary are different work, which is precisely what this list records
	# rather than hides.
	#
	# **AND THE SET COMPARISON IS WHY IT ARRIVED AT ALL.** A subtraction would
	# have let a sixth collision hide behind five older ones; the equality made
	# a new name a red the day it landed. `Quarry's Mark` is in this list and is
	# the sharpest neighbour the new rune has — a live SHARPSHOOTER card in his
	# own pool, read by the same function — and it SHIPS, which is BR §1's
	# disposition for a label collision: nothing resolves a rune by name.
	"MARK": ["ability:Hunter's Mark", "ability:Mark of the Hunt",
		"ability:Quarry's Mark", "rune:Shared Mark", "rune:Standing Mark",
		"status label:Hunter's Mark"],
	# **DEFENSE MEETS THE DEFENSE POTION, AND THE POUCH BUTTON RENDERS IT ON
	# THE SAME SCREEN.** `map_screen._draw_footer` prints
	# `ITEM_INFO[id][0].replace(" Potion", "")`, so the button reads "Defense"
	# — and `_draw_hero_cards`, twelve hundred lines up in the same file, draws
	# the tag line. **They are never in one visible frame**: the draft is an
	# overlay dimming the map at 0.86 alpha and the pouch is behind it. That is
	# a NARROWER exposure than `Ward` had (a chip and a tag both inside the
	# battle) and a WIDER one than a talent node's, and EL ships it rather than
	# renaming a fourth thing. **An item carries no tag**, so nothing can ever
	# render `DEFENSE` and `Defense` as two labels on one row.
	"DEFENSE": ["item:Defense Potion", "item:defense"],
	# **BATCH FX ADDED FIVE, ON THREE TAGS, AND THEY ARE THE FIRST THAT ARE
	# NODES OF THE ONE TREE.** FX named five of its twenty-seven nodes with a tag
	# word, and this equality turned all five into a decision the day the tree
	# landed — which is what the set comparison is for.
	# **BREAK AND RESOURCE MEAN WHAT THE TAGS MEAN.** `You Break Harder` and `We
	# Do Not Break` move a Break meter — the enemy's, and the heroes' own — and
	# `A Bigger Resource Pool` and `Pay a Lethal Hit out of Your Resource Pool`
	# move Rage or Mana: the same-meaning collision EL's rule ships and names.
	# **`Mitigation per Debuff You Carry` IS THE OTHER CASE.** The word does
	# different work there: the node pays for debuffs the hero CARRIES, where the
	# tag means debuffs a card LANDS. That is exactly the case the Standing
	# Mark's comment above says this list exists to record rather than to hide.
	# **AND ALL FIVE NAMES ARE THE DESIGNER'S** — the brief's own labels — so a
	# rename is queued as a ruling, not taken by this batch.
	# **BATCH IK §4 TOOK THAT RULING FOR THE DEBUFF ONE**: the node is Iron Will again (the name wins;
	# FX's label opens its words, which this sweep does not read), so DEBUFF collides with nothing and
	# its row is gone — an equality left naming it would red on the repair. Four remain, all ruled ships.
	"BREAK": ["node:We Do Not Break", "node:You Break Harder"],
	"RESOURCE": ["node:A Bigger Resource Pool",
		"node:Pay a Lethal Hit out of Your Resource Pool"],
}

func _s4_name_sweep() -> void:
	print("--- EK §4: the BR §1 name sweep ---")
	var battle_src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var labels: Array = _status_labels(battle_src)
	ok(labels.size() >= 150,
		"the status-label arm read a real population (%d labels)" % labels.size())
	# BATCH FX — THE TALENT HALF IS THE ONE TREE, AND ITS POPULATION IS ASSERTED
	# FROM BOTH SIDES. The twelve spec trees are deleted and every hero wears
	# `Talents.TREE`, so the node and lane arms walk it ONCE.
	#   · THE NODE ARM GAINS A POSITIVE ARM. It must read every node of the tree
	#     by name. The population it walks fell from 324 names across twelve trees
	#     to 27, and the equality below can only see a blind node arm on a tag
	#     whose exemption names a node — five names on three tags since FX — so
	#     the population is asserted directly rather than left to that overlap.
	#   · THE LANE ARM IS RE-POINTED RATHER THAN DELETED. It asserted `>= 30`
	#     distinct lanes so that EL §3's lane sweep could not go blind while lanes
	#     existed. FX ruled the tree FLAT — no lanes and no rows — so the live
	#     answer is ZERO, and it is asserted as zero: an arm with nothing to read
	#     that SAYS so, rather than one that prints like a clean sweep. The day a
	#     `lane` key comes back this reds, and the floor comes back with it.
	var tree_names: Array = _node_names()
	ok(tree_names.size() == Talents.TREE.size() and not tree_names.is_empty(),
		"the node arm read the one tree (%d names off %d nodes)" % [
			tree_names.size(), Talents.TREE.size()])
	var lanes_seen := {}
	for ln in _lane_names():
		lanes_seen[ln] = true
	ok(lanes_seen.is_empty(),
		"the one tree carries a `lane` again (%s) — EL §3's lane arm has a population, and it is owed its floor back"
			% ", ".join(lanes_seen.keys()))
	print("    the talent half: CHECKED %d node names and %d lanes in the one tree of %d nodes"
		% [tree_names.size(), lanes_seen.size(), Talents.TREE.size()])
	for tag in Classes.TAG_ORDER:
		var word := String(tag).to_lower()
		var clashes: Array = []
		for ab in Classes.ability_corpus():
			if _has_word(ab.display_name.to_lower(), word):
				clashes.append("ability:" + ab.display_name)
		# BATCH FX — ONE TREE, WORN BY EVERY SPEC, SO IT IS WALKED ONCE.
		for node_name in tree_names:
			if _has_word(String(node_name).to_lower(), word):
				clashes.append("node:" + String(node_name))
		# BATCH EL §3 — THE LANE, WHICH THIS SWEEP COULD NOT SEE. Asserted empty
		# above since FX, and walked anyway, so a lane that comes back is swept.
		for lane_name in lanes_seen:
			if _has_word(String(lane_name).to_lower(), word):
				clashes.append("lane:" + String(lane_name))
		# BATCH EL §3 — THE ITEMS. `defense` is an item id and the pouch button
		# renders "Defense" on the very screen the tag line is drawn on.
		for iid in Run.ITEM_IDS:
			if _has_word(String(iid).to_lower(), word):
				clashes.append("item:" + String(iid))
			var iname := String((Run.ITEM_INFO[iid] as Array)[0])
			if _has_word(iname.to_lower(), word):
				clashes.append("item:" + iname)
		for sid in BattleUnit.DEBUFF_IDS:
			if _has_word(String(sid).to_lower(), word):
				clashes.append("status:" + String(sid))
		for rid in Runes.ids():
			var cfg: Dictionary = Runes.config(String(rid))
			var rn := String(cfg.get("name", ""))
			if _has_word(rn.to_lower(), word):
				clashes.append("rune:" + rn)
			# BATCH EL §3 — A RUNE CARRIES A LANE TOO, and it is the same hole
			# the talent lane was: the sweep read the NAME and nothing else.
			if _has_word(String(cfg.get("lane", "")).to_lower(), word):
				clashes.append("rune lane:" + String(cfg["lane"]))
		# BATCH EL §3 — THE RELICS. Named on their own screen (since KD twelve pay one hero, the rest every hero), and
		# `Ironbark Ward` is exactly the shape that made WARD untenable.
		for relic_id in Relics.POOL:
			if _has_word(String(relic_id).to_lower(), word):
				clashes.append("relic:" + String(relic_id))
			var reln := String((Relics.POOL[relic_id] as Dictionary).get("name", ""))
			if _has_word(reln.to_lower(), word):
				clashes.append("relic:" + reln)
		# The STATUS LABEL is the surface a player reads, and it is the half
		# that made WARD and TEMPO untenable. It lives in a const dictionary in
		# `battle.gd`, so it is read out of the source rather than off a class.
		#
		# **BATCH EL §3 REPAIRED THIS ARM AND IT WAS THE WEAKEST ONE IN THE
		# GATE.** It used to ask whether `battle.gd` contained `["Ward",` — an
		# EXACT whole label equal to the capitalised tag. That catches `Ward`
		# and `Tempo`, whose labels ARE the word, and is blind to every label
		# that merely CONTAINS it. `party_mark`'s label is "Hunter's Mark", so
		# under the old arm the MARK sweep reported the status half clean while
		# a chip rendered the word. Every label is extracted now and matched on
		# a word boundary like every other population.
		for lbl in _status_labels(battle_src):
			if _has_word(String(lbl).to_lower(), word):
				clashes.append("status label:" + String(lbl))
		# THE EXEMPTIONS ARE COMPARED AS A SET, NOT SUBTRACTED. A skip would
		# hide a NEW collision behind an old one; an equality means the tag
		# collides with exactly what EL wrote down and nothing else.
		var allowed: Array = (CLASH_EXEMPT.get(String(tag), []) as Array).duplicate()
		allowed.sort()
		clashes.sort()
		ok(clashes == allowed, "the tag %s collides with exactly what EL recorded — found [%s], expected [%s]" % [
			tag, ", ".join(clashes), ", ".join(allowed)])


# BATCH EL §3 — EVERY STATUS LABEL, out of `STATUS_INFO`'s own source block.
# BOUNDED TO THE BLOCK rather than swept over the file, because `battle.gd`
# holds other `"key": ["Label",` dictionaries and a clash reported out of one
# of those would be a clash with something no player reads. The population is
# asserted below (EA §5): a walk that read nothing reports a clean tree.
func _status_labels(src: String) -> Array:
	var out: Array = []
	var start := src.find("const STATUS_INFO := {")
	if start < 0:
		return out
	var body := src.substr(start, src.find("\n}", start) - start)
	var re := RegEx.create_from_string("\n\t\"[a-z0-9_]+\": \\[\"([^\"]+)\",")
	for m in re.search_all(body):
		out.append(m.get_string(1))
	return out


# BATCH EL §3 — LANE NAMES. They lived under a `"lane"` key on every node, so
# `_collect_names`'s `"name"` walk never reached one, and `Tempo` sat in nine
# of them while EK's sweep reported the tag clean. BATCH FX: the walk is over
# the ONE tree, which carries no lane — §4's population arm asserts exactly that.
func _lane_names() -> Array:
	var seen := {}
	_collect_lanes(Talents.TREE, seen)
	return seen.keys()


func _collect_lanes(o, seen: Dictionary) -> void:
	if o is Dictionary:
		for k in o:
			if String(k) == "lane" and o[k] is String:
				seen[String(o[k])] = true
			_collect_lanes(o[k], seen)
	elif o is Array:
		for x in o:
			_collect_lanes(x, seen)


# BATCH FX — THE ONE TREE'S NODE NAMES. Every hero wears `Talents.TREE`, so
# there is one population where there were twelve.
func _node_names() -> Array:
	var out: Array = []
	_collect_names(Talents.TREE, out)
	return out


func _collect_names(o, out: Array) -> void:
	if o is Dictionary:
		for k in o:
			if String(k) == "name" and o[k] is String:
				out.append(String(o[k]))
			_collect_names(o[k], out)
	elif o is Array:
		for x in o:
			_collect_names(x, out)


# Word-boundary matching, because "Ward" inside "Warden" is not a collision and
# a bare `contains` says it is. The memory this rule comes from is DoD's own:
# "Berserk" inside "Berserker".
func _has_word(hay: String, needle: String) -> bool:
	var i := hay.find(needle)
	while i >= 0:
		var before_ok := i == 0 or not _is_word_char(hay[i - 1])
		var end := i + needle.length()
		var after_ok := end >= hay.length() or not _is_word_char(hay[end])
		if before_ok and after_ok:
			return true
		i = hay.find(needle, i + 1)
	return false


func _is_word_char(c: String) -> bool:
	return c.is_valid_identifier() or c == "_" or (c >= "0" and c <= "9")


# ── §5 — ONE BUILDER ────────────────────────────────────────────────────────
# CK §1's rule, one layer down: a second surface taking tags on must not draw
# them a second way. The separator lives in exactly one function.
func _s5_one_builder() -> void:
	print("--- EK §5: one builder ---")
	ok(Classes.card_tag_line("Fireball") == " · ".join(Classes.card_tags("Fireball")),
		"card_tag_line composes exactly what the table holds")
	ok(Classes.card_tag_line("no such card") == "",
		"a name with no row builds an empty line, not a stray separator")
	var one_tag := ""
	for key in Classes.CARD_TAGS:
		if (Classes.CARD_TAGS[key] as Array).size() == 1:
			one_tag = String(key)
			break
	ok(one_tag != "" and not Classes.card_tag_line(one_tag).contains("·"),
		"a single-tag card carries no separator (%s -> '%s')" % [
			one_tag, Classes.card_tag_line(one_tag)])
	var cs := Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/classes.gd"))
	ok(cs.count("\" · \"") == 1,
		"the separator is authored once in classes.gd (%d)" % cs.count("\" · \""))
