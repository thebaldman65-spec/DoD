# Dawn of Decay — INSTRUMENT RULES

**THE FILE A BATCH IS REQUIRED TO READ IS `CLAUDE.md`, AT THE REPO ROOT. THIS FILE IS THE
REFERENCE IT POINTS AT.** It holds the standing rules that bind the INSTRUMENTS — the suites, the
gates, the battery, `baselines.json`, the negative controls, the sweeps and the censuses, and the
discipline for operating on the tracked documents. **It holds no rule about what the game may
contain**, and it is not a second place to look for one.

**THE SEAM IS WHAT A RULE BINDS, NOT WHAT IT IS ABOUT (SET AT EF §2).** A rule that governs how a
batch VERIFIES itself is here. A rule that governs what the GAME may contain is in `CLAUDE.md` — or, where
it is about how a fight resolves and nothing else, in `docs/combat-rules.md` (GR §2, the paragraph below).
**Where a rule does both, it stayed in `CLAUDE.md`** — a batch that reads only one of the two must
not be able to miss a rule about the game, so the tiebreak runs one way only.

**HALF OF THAT TIEBREAK IS RETIRED AT GR §2, BY THE DESIGNER'S RULING.** The paragraph above said only *in
`CLAUDE.md`* until IV folded this qualification into its sentence (IR01, the designer's: a sentence that needs
three lines of context to be true carries them): the rules about how a fight
resolves, and nothing else, are in `docs/combat-rules.md`, a second reference `CLAUDE.md` points at.
The rest stands — a rule that governs how a batch verifies itself is here, and a rule that belongs to
two subjects stays in `CLAUDE.md`. **A batch meeting the paragraph above must not refuse a subject
split on its strength.**

The two halves were asserted to re-concatenate byte for byte against
the pre-split file before either was trusted — at EF §2 and again at FF §2. **The THREE `##`
section headings that carry orphaned material are new**, and each is marked as this file's own:
EF's two carry the orphaned `###` blocks, and FF's carries the four bullets that came out of
`CLAUDE.md`'s *Working agreement*. **NEVER PROVE A SPLIT BY COMPARING SIZES** — two sizes agreeing
is consistent with a duplicated block and a dropped one. The proof is byte-exact reconstruction of
both halves plus a heading partition, and it is in `docs/reports/FF.md` §2.

**WHEN A RULE MOVES BACK OR ACROSS, THE PIN MOVES WITH IT IN THE SAME BATCH.** Four assertions were
re-pointed at this file when it was created (`check_ec` §2 twice, `test_batch_ce` twice); **FF's
eight blocks needed none — a sweep of every needle any suite or gate asserts into `CLAUDE.md`
found ZERO inside the payload before a byte moved**, which is what makes a re-point necessary
rather than decorative. And
`build_pin_manifest.py` and `check_ec` both treat this file as a tracked document, so a pin written
against it is inside the instruments' territory rather than outside it.

**THIS FILE TAKES NO CEILING (ruled at JZ, JY's ruling 14, the designer's): it is opened on demand, and a ceiling bounds what
every batch reads.** A ceiling is DERIVED, not chosen; the arithmetic for one is in
`docs/reports/EF.md` §2 and the live size is printed by `check_fr` §5 every battery. **Do not state this file's live
size in this file.**

---

## AN INSTRUMENT'S CORPUS MUST NOT CONTAIN WHAT THE INSTRUMENT REWRITES (STANDING, SET AT EE §2)
> **Before quoting a measurement, name the files in its corpus that the batch itself writes.** A
> measurement whose evidence includes the batch's own output is partly measuring its own input, and
> it reads exactly like a measurement that is not.

- **`docs/state.md` IS OUT OF ANY CITATION CORPUS, ALWAYS.** It is rewritten from scratch every
  batch, so *"is this rule quoted anywhere?"* is partly a question about what the last rewrite
  happened to say — **a rule can change category with nobody touching it**, and one did between EC
  and ED. `docs/reports/<CODE>.md` and `docs/changelog.html` gain the batch's own prose the same
  way; **name them, or report the number as the range it is.**
- **THE SHAPE HAS COST THIS PROJECT FOUR TIMES AND THREE OF THE FOUR WERE FOUND BY A DISAGREEMENT,
  NOT BY A FAILURE.** EC's greedy capture window was live *inside the census EC used to measure that
  very defect*. The sync ratio held its own numerator, so while the share was a target a batch could meet it by
  committing an unrelated file. **An instrument folded into its own subject reports a clean tree in
  the same words a clean tree does** — which is EA §1's rule arriving through the corpus instead of
  through an empty match.
- **THE FOUR PLACES THAT ALREADY CLOSE IT ARE THE PATTERN TO COPY**, so nobody re-derives them:
  `check_de` and `check_ed` each name themselves in a `SELF` constant and drop out of their own
  sweep; `check_ec` §3 deliberately binds **no** document holder, because a section building
  synthetic assertion text would otherwise be extracted as if a suite had written it; `check_da` §3
  keeps the same discipline for a gate whose source carries its own fingerprint.
- **WHERE THE CORPUS CANNOT BE NARROWED, WEIGHT IT OUT AND SAY SO.** A gate that must read a file
  the batch writes — `check_de` against `baselines.json` — is sound because the file is the CLAIM
  being tested, not evidence about it. **That distinction is the test: is the churning file the
  claim, or the evidence?**

## THE CHANGELOG IS ARCHIVED ON A SCHEDULE (STANDING, SET AT BATCH CW §4)

BZ split the changelog once, by hand, when it got too large. **This is that split as a rule
rather than an event.** **CX is the first cut made BY the rule** — live 494.2 KB → 162.1 KB at the
CN/CO boundary, 23 entries moved, 140 entries before and after. Its two lessons are folded in
below.

- **THE THRESHOLD IS 400 KB.** When `docs/changelog.html` exceeds it, cut at the next batch
  boundary and move the OLDEST entries into `changelog-archive.html`, leaving the live file the
  most recent ones. Aim to leave the live file around 150 KB — the size BZ's own cut produced —
  so the next cut is many batches away rather than immediate.
  · **`KB` IS DECIMAL AND THE BAR IS 400,000 BYTES, WHICH IS THE STRICTER OF THE TWO READINGS.**
    Everything else in this project is measured in KiB, so this line has always had two readings
    9,600 bytes apart — and they are not academic: they put the last crossing a whole batch apart
    (FB on the decimal reading, FC on the binary one). **The literal reading is also the one that
    fires earlier**, which is the safe direction for a bar whose only job is to be noticed.
    `check_fg.gd` §1 prints both figures beside the bar so nobody has to guess which is meant.
  · **AND THE UNIT IS BYTES, NEVER CHARACTERS.** `String.length()` in a Godot gate is a CHARACTER
    count; these documents hold thousands of bytes of multi-byte punctuation, so a gate reading
    `.length()` reports a file smaller than the census does and says nothing about it.
- **CUT AT A BATCH BOUNDARY AND EDIT NO ENTRY.** The live file starts at a batch; the archive
  ends at the one before it.
- **ARCHIVE MEANS MOVE, NEVER DELETE** — to `DoD-archive/changelog-archive.html`.
  **The live file never moves**, which is why `docs/build_docs.py`
  reads it by relative path and keeps working.
- **ASSERT THE HALVES RE-CONCATENATE BYTE FOR BYTE BEFORE TRUSTING THE SPLIT.** Extract every
  `<h2>` heading from the original and from both halves: the counts must sum, with zero overlap
  and order preserved, and the two bodies joined must be byte-identical to the original.
  **A split that drops one entry of 140 is invisible and no suite would catch it. Do not assert
  file sizes** — sizes agreeing is consistent with a duplicated entry and a dropped one.
- **AN `<h2>` DOES NOT ALWAYS FIT ON ONE LINE, AND A LINE-ANCHORED EXTRACTOR WILL QUIETLY MISS
  ONE.** Batch BF's heading wraps, so at CX `^<h2>.*</h2>$` counted 107 where the archive held 108.
  **Match across lines, and count the same thing two different ways** — CX caught this only
  because a `grep -c '^<h2>'` and a regex disagreed by one, which is exactly the size of the
  error the byte-for-byte rule exists to catch.
- **VERIFY FROM A BACKUP, WITH A SECOND SCRIPT.** The splitter asserting its own arithmetic proves
  the splitter self-consistent, not the split correct. CX re-derived every heading from untouched
  copies of both original files and asserted each of the 140 appears **exactly once** across the
  two halves, and that none was invented.
- **BOTH HALVES CARRY A HEADER NAMING THE OTHER**, with the counterpart's full path. In a year
  neither file's contents will say where the rest went.
- **ANYTHING THAT READS THE CHANGELOG FOLLOWS CD'S PATTERN — ANCHOR ON THE `<h2>` HEADING, AND
  REACH THE ARCHIVE BY FOLLOWING THE PATH OUT OF THE LIVE FILE'S OWN HEADER, NEVER BY
  HARDCODING IT.** A bare `changelog.contains("Batch BN")` is satisfied by a LATER entry naming
  that batch in its own prose, so it **passes without its subject being in the file at all** —
  a check that has stopped asking its question, with no throw to announce it. Two suites have
  done exactly this.
- **THE CUT IS OWED AT THE NEXT BATCH BOUNDARY, AND `check_fg.gd` §1 IS WHAT SAYS SO.** Over the
  bar is a printed WARNING and not a failure; over the bar *without this batch's own newest entry*
  — the file as the previous batch left it — is a FAILURE, because that is the next boundary and
  the cut was not taken. See the standing rule below for why it is split that way.
- **THE CUT IS NOT DONE UNTIL EVERY SUITE WHOSE ENTRY MOVED IS RE-POINTED, IN THE SAME BATCH.**
  CX moved 23 entries and re-pointed **eleven suites** (bp, bq, br, bs, bt, bu, bv, bw, bx, cb,
  ce). **Eight of them would have gone on PASSING** — a bare `contains("Batch XX")` is satisfied
  by a later entry naming the batch in prose. BZ left that debt for BB, CD found the same thing in
  BO two batches later; **it is cheaper by far to repair it in the batch that causes it.**
  Fourteen suites now read the archive, so a cut that forgets this breaks a suite the batch never
  touched.
  · **AND A BOUNDARY LITERAL HAS TWO READERS, NOT ONE.** FG re-pointed `check_dv` §4 and expected
    that to be the whole debt; `check_ec` §2 verifies that every document pin in the tree
    RESOLVES, so the same four stale literals came back a second time under another gate's name.
    **Re-point the gate, then re-run the gate that reads the gates.**
  · **AN ALTERNATION WHOSE WEAKER MEMBER IS ALWAYS TRUE IS NOT A CHECK.** `check_dv` §4 asked that
    the live header record which batch made the cut, as
    `contains("Batch DV</b> at DF/DG") or contains("Batch DV")` — and the header names every cut
    in its own history, so the second member held no matter what the first said. It would have
    passed with the first deleted. **A cut writes its own batch into that header, so pin THAT**,
    and note that `check_ec` §1 counted this among nine live alternations and correctly reported
    it satisfied: reading a group by its operator is not the same as the group asking anything.
  · **AND PINNING THAT IS NOT ENOUGH EITHER, BECAUSE THE HEADER KEEPS EVERY CUT.** FG replaced
    the alternation with `contains("Batch FG</b> at EP/EQ")`, which asked its question for exactly
    one batch: the history sentence still carries that clause after the next cut, so the arm is
    satisfied by the RECORD again, one cut later and by a shorter road. **GZ measured it** — run
    unmodified against the cut tree, four of `check_dv` §4's five boundary literals failed and
    **this one passed**. Re-pointed at GZ, not repaired: the fix is to pin the header's LAST cut
    rather than a named one, and a repair is its own batch.
  · **THE RE-POINT DEBT HAS ALWAYS BEEN COUNTED OVER THE `.gd` READERS, AND THAT IS NOT THE
    POPULATION.** GZ swept for every file that states the boundary rather than every file that
    opens the changelog. **`README.md` still named Batch BP** — the boundary BZ's first split
    left, carried unchanged through CX, DV and FG, **126 batches and three cuts stale** — and
    `CLAUDE.md` carried two more, the number of cuts taken and the archive folder's byte size,
    which every cut moves. **Nothing in the tree opens `README.md`**, which is the whole reason:
    a file no instrument reads is a file whose claims can never go red. **Sweep by the CLAIM, not
    by the reader.**

## A CEILING NOBODY MEASURES IS A CEILING THAT GETS CROSSED SILENTLY (STANDING, Batch FG §2)
> **A THRESHOLD WITH NO INSTRUMENT IS A NOTE, NOT A GATE.** A number written into a rule is a
> number nobody reads again. If a bar is worth stating, something in the battery owes a reading
> of the file against it — every run, in print, whether or not it is close.

**TWO INSTANCES, AND BOTH WENT UNMEASURED FOR THEIR WHOLE LIVES.**

| the bar | where it is stated | what watched it | what happened |
|---|---|---|---|
| `docs/changelog.html` at 400 KB | CW §4, the block above | nothing, from CW to FG | crossed at FB/FC and **four batches went past in silence** |
| `CLAUDE.md` at 290 KiB (re-derived since; its bar is stated in its own ceiling block alone) | EE §1, `CLAUDE.md`'s ceiling block | nothing, from EE to FG | not yet crossed — **found out by measuring rather than by arriving** |

- **THE FAILURE MODE IS NOT THAT THE BAR IS WRONG. IT IS THAT NOTHING LOOKS.** `check_dv` §4
  printed the live changelog's ENTRY COUNT every single battery from DV onward and nothing
  anywhere printed its SIZE, so the tree was green the whole way across. The last recorded reading
  was *"about seven batches away"* and seven batches came and went; every re-measurement of that
  estimate had shortened it — seventeen, thirteen, eight, seven — **which is the direction a
  carried-forward number never moves on its own**, and was the only warning anyone got.
- **THE WARNING IS THE LINE AND THE FAILURE IS THE DEADLINE.** This is the choice a watcher has to
  make and it is not "warn or fail". A gate that reds the moment a bar is crossed reds on a batch
  whose only crime is writing its own changelog entry, and the answer to either bar is a whole
  batch of work — a cut with its own rejoin proof — **so a red on
  the crossing batch asks it to do a second batch's work inside its own, and trains everyone to ignore it.**
  A gate that only warns is ignorable, which is precisely what four batches of silence look like.
  **So: over the bar is a WARNING, and over the bar for a SECOND BATCH RUNNING is a FAILURE.** It
  cannot be ignored twice, and the red never lands on a batch that had no warning in front of it.
- **DERIVE THE SECOND ARM FROM THE RULE'S OWN WORDS, NEVER FROM A MARGIN SOMEBODY CHOSE.** The
  changelog rule says *cut at the NEXT batch boundary*, so the second arm measures the file
  **without its newest entry** — which is the file as the previous batch left it, needs no memory,
  no stored number and no git, and fires on exactly the batch the rule blames. Where a file has no
  per-entry structure to lean on (`CLAUDE.md`), the deadline is the ceiling plus **the largest
  single-batch growth on record** — the same figure that file's own ceiling was derived from.
  **No new magnitude is authored in either arm.**
- **THE GATE HOLDS NO COPY OF EITHER NUMBER.** Both bars are parsed out of the rule that states
  them, because a second copy of a number is this project's oldest recurring defect. It asserts
  that EVERY statement of a bar within its own file AGREES, so a half-edited rule goes red instead
  of leaving a gate measuring against the copy nobody updated. **A gate that falls back to a
  hardcoded bar when it cannot find the rule is worse than one that fails**: the rule is the
  authority, and a gate that cannot find it must say so.
  · **AND IT DID HOLD ONE, IN THE CHECK THAT ASSERTED THE RULE'S FORM (found at FU §1).** Both
    form checks were `contains()` on the whole sentence, number included, so the first batch to
    move a bar took the gate red with a correct rule and a correct file — **22 / 1, while its parse
    arms had already followed the new number.** A gate that parses a number out of prose can still
    hold a copy in the check that asserts the prose's FORM. **Assert the form with the same pattern
    that parses the number**, never with a literal of the sentence.
- **THE COST OF THE MISS IS THE MEASURE OF THE RULE.** Four batches of drift cost one whole batch
  to repair, and the repair moved 36 entries and re-pointed two gates. That is cheap because the
  changelog is append-only prose. **The same silence on a bar with a harder procedure behind it is
  not cheap**, and `CLAUDE.md`'s is the harder one: FF measured that there is no third seam of its
  kind, so the batch that met 290 KiB had two moves and both were the designer's — FU §1 took one,
  and `CLAUDE.md`'s ceiling block names what is left. **Finding
  that out early is the whole value.**
- **A CEILING's CONDITION READS THE ROOM PROJECTED TO THE CLOSE: THE ROOM AT THE OPEN, LESS WHAT THE BATCH EXPECTS TO WRITE, AGAINST THE BAR (JH §3, the designer's).** JG's brief said *cut only under 14 KiB*, the open read 15.52, nothing was cut, and JG then wrote 5,329 B: the condition read the room at the wrong moment. **The expected writing is stated before the work, and the close's reading is set beside it**, with the net and the projected figure for the next batch, so a projection that ran short is found by the batch that made it.

## A CEILING IS A NUMBER WITH AN ANSWER BEHIND IT (STANDING, Batch GZ §6, recorded at HA §5)
> **A bar is worth stating only where crossing it has an answer the rules allow.** The changelog's
> answer is to MOVE entries into the archive; `CLAUDE.md`'s is to SPLIT. **A file whose only answer
> would be to delete has no ceiling**, because a number with no action behind it is a warning nobody
> can obey.

- **THIS IS THE BLOCK ABOVE'S COROLLARY, AND IT DECIDES WHICH FILES THAT BLOCK BINDS.** FG's rule
  is that a bar nobody measures gets crossed silently, so every stated bar owes an instrument. This
  one says which bars may be stated at all: **a ceiling nobody can answer asks for the thing the
  rules forbid.**
- **THE CASE IS `DoD-archive/changelog-archive.html` (GZ §6), AND IT HAS NO CEILING ON PURPOSE.**
  It IS the archive, and CW §4 says *ARCHIVE MEANS MOVE, NEVER DELETE* in the same block that would
  have to state its bar, so the bar's one remedy is the one that block bans. **Its
  two real costs are met elsewhere**: it is deselected from the knowledge sync by name, so it costs
  the sync nothing at any size, and its repo cost is git's. What it is owed is a READING in a file
  something asserts on, and `CLAUDE.md`'s sync block carries the folder's bytes.
- **BEFORE PROPOSING A CEILING, NAME ITS ANSWER.** A move, a split or a re-derivation that loses
  nothing makes the bar a rule, and the block above says what it then owes. A deletion, a prune or
  nothing at all means the bar is not stated: report the reading instead, and say why there is no
  bar.

## ON A SPLIT-CLAUSE CARD, EVERY PIN NAMES THE CLAUSE IT PINS (STANDING, Batch DM §2)
> **A pin that matches the CARD rather than the CLAUSE can go red for the wrong reason, or stay
> green while its subject moves — which is the failure pin-as-measurement exists to prevent.**

- **ANCHOR ON THE CLAUSE LINE AND SEARCH BACKWARD FOR THE WALK.** The clause line is the unique
  half; the walk is often shared. **More than one site in `battle.gd` spells
  `heroes.filter(func(he): return not he.dead and not he.is_companion)` byte for byte — `check_dm` §1
  prints the live count (IA §5 dropped the figure that stood here, which went stale and was found and left twice)** —
  Bulwark and Consecrated Ground among them — so a forward `find` from the walk reads the wrong site
  more often than the right one. **`check_dm` §1 asserted TWO on its first run and the gate caught it**, which is
  the count-in-a-brief fault landing inside the instrument written to prevent it; the live count is
  PRINTED now and the assertion is the property (`> 1`) rather than a number. **DL was bitten by exactly this** — a
  forward `find` on War Stomp's guard measured a site 200k characters earlier — and fixed the
  fragments rather than the direction. `check_dm` §1 fixes the direction, and asserts that the two
  walks are STILL shared so the hazard cannot quietly disappear.
- **TWO OF `check_dk`'s ELEVEN PINS WERE AUDITED AND BOTH MOVED.** Its `wd_hold_line` entry pinned
  the `hold_bd` clause and stopped — **`undying` is a second group clause in the same loop and
  could have been moved onto bare `heroes` with that entry still green.** Its `dv_waters` entry
  pinned the rank-and-roll gate, which keeps nothing narrow: **the table's heading says "the read
  line that keeps them narrow" and that fragment would have stayed green with the whole turn-start
  block deleted.** Re-pointed at `_next_unit()`'s walk, which is what actually excludes a companion
  — and which serves the whole per-turn family, so one pin replaces three copies.

## A SUITE MUST NOT PIN THE SAVE VERSION LITERAL (STANDING — BK §6's RULE, RE-LEARNED AT CT)
**Three batches have now broken a sibling suite by bumping the save version.** BL's recap ledgers
broke BK's pinned `8`; BM's move to `10` broke it again; **CT's move to `11` broke `test_batch_bl`
and `test_batch_bm`, both of which pinned `10`.** BK §6 was re-pointed to **"8 or later"** with a
comment saying "so the next bump does not fail a map test either" — and BK is the one that passed.
- **A suite asserts the INVARIANT IT OWNS, never the newest number.** BL owns "the recap ledgers are
  in the save"; BM owns "the party and its equipped talents are in the save, and a pre-v10 save is
  refused". Neither is a claim about which version is current.
- **The idiom is BK's, and all three now use it:** parse the number out of the source and assert
  `>=` a floor. Do not write `contains('"version": N')`.
- **The refusal floor is a SEPARATE assertion and it is fine to pin** — `if save_version < 10:` is a
  real invariant about what this build will load, not a moving number.
- **THE SAME DISEASE, THIRD DOOR: `test_batch_bx` pinned the SOURCE TEXT of a guard.** CT split
  the draft's one guard — a sim, or no column owed — into two guards so §3's chaining had somewhere to
  live; the behaviour is identical. Re-pointed and **SCOPED TO THE FUNCTION BODY** — strictly
  stronger than the global `contains` it replaced, which at CT would have passed on either of the two
  `if Run.sim_run:` lines then elsewhere in that file. **A source-grep suite should scope to the function
  it is talking about**, or it is asserting that a string exists somewhere in what was 2,000 lines at CT.
- **NOT EVERY PIN IS A MISTAKE, AND `test_batch_ce`'s GLOSSARY COUNT IS THE COUNTER-EXAMPLE.** Its
  comment says the count is pinned *deliberately*, so growth "should have to be stated rather than
  absorbed". **Bump it and say what was added and why; do not loosen it to `>=`.** CT bumped 94 → 96
  and, in doing so, deleted three entries it had already written — per-item entries for the three new
  items, each fully described by its own tooltip, in a category (`run`) that has never held one.
  **The pin did its job: it forced the question and the answer was "two, not five".**

## THE BATTERY IS A SCRIPT NOW — `run_battery.sh` (STANDING, SET AT CP §1)
It was reconstructed by hand every batch, and this file carried three scars from that. All three
are baked in: **flags in an ARRAY** (zsh does not word-split an unquoted expansion, which silently
under-ran `test_batch_bl`), a **count grep that accepts a comma or none**, and a **`^ *FAIL` grep
that needs no indent**. Two are CP's own:
- **A PER-SUITE WATCHDOG, because a hang has no count and a hung suite takes the whole battery with
  it.** Every later count then goes MISSING rather than wrong, which is the one failure mode a
  count-diffing rule cannot catch. A timeout is reported as its OWN outcome.
- **A LOCK, because killing a hung suite's Godot does NOT kill the battery that spawned it.** Two
  invocations ran into one log directory during CP, every count became whichever process finished
  last, and nothing errored. That run was discarded.
- **THE SUITES PRINT COUNTS IN FIVE DIFFERENT FORMATS** (`N checks, M failures` / `N passed, M
  FAILED` / `N checks / M failures` / `checks: N  failures: M` / `sections: S  checks: N
  failures: M`), so any single grep reports `?` for some. **A COUNT THE HARNESS CANNOT PARSE IS
  WORSE THAN A COUNT NOBODY DIFFS** — CD's rule, one layer further out.
- **BATCH DE ADDED THREE THINGS AND REMOVED ONE.** `test_batch_cp` is in `SUITES` at last (it was
  in no array and only `test_batch_cd` ran it); the script writes a **manifest** of what it ran;
  and the **count differ runs as a post-pass at the end** (`check_de`). **`TMO[test_batch_cd]=2400`
  is gone** — that bound existed only because the suite spawned forty-five child Godots, and
  nothing in `SUITES` spawns a suite any more.

## THE COUNT DIFFER IS A PROPERTY OF THE RUN, NOT OF A SUITE IN IT (STANDING, SET AT BATCH DE)
> **Comparing this run's counts to recorded ones belongs to the RUNNER.** A suite that spawns
> suites **squares the work when you widen it**, so the instrument gets more expensive exactly as
> it gets more useful — and the only lever left is to watch less.

- **ASK WHAT THE SUITE DOES THAT THE RUNNER CANNOT, AND ACCEPT "NOTHING" AS AN ANSWER.**
  `run_battery.sh` already spawns every target, captures every stream INCLUDING STDERR, greps the
  count shapes and counts the throw markers. **The only thing it did not do was COMPARE.**
- **THE DIFFER IS `check_de.gd`, A POST-PASS THAT READS THE LOGS THE RUNNER WROTE AND SPAWNS
  NOTHING.** It runs last, so it covers the gates, the harness and the scene runs too. **Reading a
  file cannot nest, so the nesting is structurally impossible rather than merely avoided**, and the
  table may hold the suite that could never watch itself.
- **IT IS RE-RUNNABLE IN SECONDS** over a log directory that already exists, and the answer cannot
  drift because the evidence is fixed. **That is what lets a batch write `docs/state.md` and its
  report AFTER the battery and still certify the tree.**
- **WRITTEN IN GDSCRIPT, NOT IN SHELL.** Bash string handling is how the count grep came to be too
  narrow three times, and how a message spelling a throw marker out in full would make the battery
  accuse the differ of throwing. **The count-differ has been mis-instrumented twice; it is not a
  place to be clever.**
- **A FALL AND A RISE ARE NOT THE SAME EVENT, AND THE POLARITY INVERTS BETWEEN THE TWO HALVES.**
  A **FALLING CHECK COUNT** is this project's signature failure — **ERROR**; a RISING one is
  usually a suite's own loop walking new content — **NOTICE**. So **the FLOOR of a band is
  asserted and the ceiling is not.** A **RISING FAILURE COUNT** is the extra red nobody named —
  **ERROR**; a FALLING one means something was repaired — **NOTICE**.
- **BASELINE THE FAILURE COUNT PER SUITE — IT IS WORTH MORE THAN THE CHECK COUNT.** Among dozens of
  known failures **one more is invisible**, and a suite already red for an unrelated reason is
  where a real finding hides for batches. **A red check does not announce a second problem
  underneath it.** A suite going 6 red to 7 is reported exactly as loudly as one going 0 to 1.
- **A NOTICE IS NOT SILENCE. A BASELINE MOVES ONLY IN THE BATCH THAT CAUSES THE MOVEMENT, AND THE
  CHANGELOG SAYS WHY.** Otherwise the table drifts into whatever the code happens to do.
- **THE RUNNER WRITES A MANIFEST (`$OUT/.ran`) AND THE DIFFER TRUSTS IT RATHER THAN THE DIRECTORY
  LISTING.** `$OUT` is not cleared between runs, so a target that failed to launch would otherwise
  be blessed by its PREVIOUS run's log — **the one fault a count-differ must never commit.** A
  subset invocation writes a short manifest and **the differ says so instead of reporting a clean
  tree.**
## COUNTS, BANDS, FLAKES AND THE PARSE FLOOR (this file's own heading, FF §1)
**The four bullets below stood inside `CLAUDE.md`'s *Working agreement* and moved here unedited.**
They are the part of that block that binds an INSTRUMENT rather than the game: `baselines.json`,
the battery's count grep, and the parse floor. **The rest of the Working agreement stayed** — the
docs contract, the text standard and the fold rule all bind what the game may contain.

- **A SUITE'S CHECK COUNT CAN DRIFT, AND A DRIFTING SUITE IS RECORDED AS A BAND, NOT A NUMBER.**
  A suite that walks generated content has a count that is a function of what it rolled, and
  **a count-diffing rule reads a drift as a regression.** **The live counts and bands live in
  `baselines.json` — ONE machine-readable file, and the only one. `check_de` reads it; a count
  restated anywhere else points at it, or carries the batch that measured it** — HY §6's rule for a live
  count (its block, below), which this sentence states since IV (IR09, the designer's): `docs/state.md`
  names each sanctioned red's failures with its batch — ~~two, and they stand as they are~~ *none since LF, which closed
  `check_gj`'s (the victory card's Bell) and `check_cm_live`'s (its repair).*
  *And since LF no row is a band: the five the battery audit found (`test_batch_an`, `test_batch_bk`, `check_hk`, `check_iu`
  and `test_rune_battle`'s failures) are one figure each, held so by `check_lf` §4, and floored by `check_de`. A drift met
  in one of them is re-derived at its loop, which the FAIL names; putting its band back is a ruling, not a recording.*
  - **A BAND ALSO CARRIES THE NUMBER OF OBSERVATIONS BEHIND IT (STANDING, DE §1).** A band is a
    claim about a distribution nobody has characterised, and **the number of readings behind it is
    part of the claim.** **A band written to a sample's exact extremes is exceeded by roughly two
    runs in eleven**, so: **floor = the lowest observation; ceiling = the highest PLUS the observed
    spread.** It is asymmetric because **the floor is the half that catches a real fault** — a
    section that stopped running costs hundreds of checks, not five. **Widen where a reading
    demands it and nowhere else**, so every number stays traceable to a run.
- **A FLAKY ASSERTION IS A THIRD KIND OF INSTABILITY AND IS NOT A DRIFT.** A suite whose COUNT is
  rock steady can still fail by chance when an assertion compares two damage rolls that can land
  on the same integer. **A bare `<` or `>` between two blows is not a check, it is a coin flip
  with good odds.**
  - **A RATIO WITH A MARGIN IS NOT THE ANSWER ON ITS OWN, AND COMPUTING THE PROPAGATED NOISE
    FIRST IS (STANDING, DE §4).** The first line of the strike block is `randf_range(0.9, 1.1)`,
    so **one blow carries ±10% and a RATIO of two carries up to 22%.** **A margin only works if it
    is WIDER than the noise it sits on. Do that arithmetic before choosing the band, not after
    the flake.** If the propagated noise is wider than the band the question needs, **THE BAND IS
    NOT AVAILABLE**: seed the pair and assert exactly.
  - **SEED THE PAIR, NOT THE SUITE.** `seed()` the same value immediately before EACH blow of a
    compared pair, so both draw the same variance and the only thing left between them is what is
    under test. **Where the check averages a LOOP of pairs, vary the seed per iteration**
    (`seed(base + i)`) or the averaging that makes its band meaningful collapses into the same
    measurement N times. **Where a GENERATED WALK is the subject, seed at every generation** —
    the guarantee is per-BOARD.
  - **THE BAND IS THE QUESTION. DO NOT WIDEN IT TO SWALLOW A FLAKE** — that deletes the check
    rather than repairing it.
  - **A SOURCE SWEEP CANNOT FIND A FLAKE, IN EITHER DIRECTION (STANDING, MEASURED AT DX §2).**
    **`seed()`-count is not evidence**: twenty suites and gates make unseeded draws and are
    perfectly stable, and a suite can call no RNG function at all while flaking on
    `battle.gd`'s own roll, which no sweep of the suite tree can see. **ONLY READINGS FIND A
    FLAKE, AND THE READINGS ARE IN `baselines.json`** — the rows carrying a `flake` field are the
    answer to "how many are there", and nothing else is.
  - **CHARACTERISE A FAILURE BEFORE NAMING IT.** A flake recorded as one thing at one rate has
    twice turned out to be a different thing at a different rate once it was measured at scale.
  - **A KNOWN FLAKE IS A PLACE A SECOND RED CAN HIDE (STANDING, FOUND AT DE §6).** A row banded
    `0–1` "for the known flake" hid a DETERMINISTIC failure at its floor for batches, because the
    band happened to admit the observed value and nothing ever contradicted the label. **WHEN A
    SUITE IS EXCUSED BY A KNOWN CAUSE, CHECK THAT THE RED IN FRONT OF YOU IS THAT CAUSE.**
  - **A BAND WIDE ENOUGH TO COVER A GENUINE FAILURE CANNOT REPORT ONE (STANDING, SET AT DF §0).**
    **A band is for a count that legitimately varies. It is never a place to admit a red.** The
    moment a floor is set above zero to stop a known failure from shouting, the row has stopped
    being a measurement and become an excuse — and **the one thing it can no longer do is tell you
    the failure is still there**, nor that a second has arrived beneath it. **A FAILURE COUNT'S
    FLOOR AND A CHECK COUNT'S FLOOR ARE NOT THE SAME KIND OF NUMBER**: a failure floor is a promise
    that exactly that many reds are known, named and deliberate, so it belongs in `baselines.json`
    **with the reason written beside it**, and a band around it is only ever a FLAKE's
    contribution, never a deterministic red's.
- **THE BATTERY'S COUNT GREP MUST MATCH EVERY SHAPE A SUITE PRINTS.** Three are in use:
  `checks: N   failures: N`, `BATCH XX: N passed, N FAILED`, and `N checks`. A count-diffing rule
  cannot see a regression in a suite whose count reads `?`, so a too-narrow grep is a blind spot
  that looks like coverage. This was found and fixed three separate times.
- **THE PARSE FLOOR COVERS EVERYTHING THE BATTERY SPAWNS, AND ITS POPULATION IS DERIVED FROM
  `run_battery.sh` RATHER THAN FROM A LIST OF DIRECTORIES (STANDING, WIDENED AT EI §1).**
  `check_parse` walks the battery's own `SUITES` and `GATES` arrays, every literal `--script`
  target, every `run_one`, every scene run, the transitive `preload` / `ext_resource` /
  `change_scene_to_file` closure of all of them, `project.godot`'s autoloads and main scene, what
  is left of `scripts/` and `scenes/`, and `res://data/*.json`. **A target added to the battery is
  covered the same day, without editing that gate.**
  · **A DIRECTORY LIST IS WHAT WENT STALE, THREE SEPARATE TIMES**, and the third one is the reason
    this rule is here: `gate_fixture.gd` was briefly broken and **the floor procedure every
    implement-only batch runs — grep stderr for `Parse Error` — came back CLEAN while 23 gates
    could not load**, because the repo ROOT was outside the walk. **DO NOT NARROW IT BACK TO A
    DIRECTORY**, and do not add a population by naming its folder.
  · **THE GATE MUST NOT `preload` ANYTHING.** A floor that preloads `gate_fixture.gd` cannot report
    that `gate_fixture.gd` is broken — it fails to load itself, prints a Parse Error, runs not one
    line and **exits 0**. The gate that checks the fixtures must not be one of the files that
    depends on them.
  · **ITS CHECK COUNT IS ITS COVERAGE AND THE FLOOR IS ASSERTED.** A failure total reads zero
    whether the walk covers 158 files or 41, which is exactly how it was short three times without
    anything going red. A FALL in that count is an error; a RISE is a notice telling the next batch
    to record the number in `baselines.json`.
  · **AND STILL GREP THE STREAM.** The tally is a ratchet on coverage, not the verdict. A data-file
    JSON error is the one population the engine says nothing about, so the gate prints that one to
    stderr naming itself a `Parse Error` — the floor procedure is one procedure.

## NEVER ASSERT AN EQUALITY AGAINST A COLLECTION THAT GROWS (STANDING, SET AT DX §1)
> **Changelog entries, corpus size, pool depth, suite counts, call-site counts — assert a FLOOR,
> or assert a PROPERTY.** An equality against a growing set fails on the next batch that does its
> job, and **the failure looks like a regression.**

**THIS IS CD §1's FAULT AND DX IS ITS SIXTH INSTANCE, WHICH IS WHY IT IS A CONSTRUCTION RULE
RATHER THAN A SIXTH TRAP.** The shape turned five suites red at once at CJ; `check_dv` §4 read
`live_span == 16` against a changelog that gains an entry every batch, so **DV's own acceptance was
the only run that could ever satisfy it and DW's own entry broke it.**

- **THE HARM IS NOT THE FAILING, IT IS THE FAILING'S DISGUISE.** A red that means *"a batch did its
  job"* is indistinguishable from a red that means *"something was deleted"*, and the next reader
  has to re-derive which. **A floor's failure has exactly one meaning: something LEFT.**
- **AND THE SECOND HARM IS THE COUNT OF SITES.** DX's sweep found **forty-one equalities across
  thirteen files pinning ONE growing number** — the draft total — with `>=` nowhere. DO, DR and DS
  each authored cards and each had to hand-bump a dozen files, and **a batch that missed one would
  have shipped a red that read as a regression.** **AT DX THIRTY-FIVE ASSERTED A FLOOR; the six that stayed
  were all in `test_batch_cd`.**
- **THE MESSAGE MOVES WITH THE OPERATOR.** A floor whose message still says *"holds 149"* has been
  half-repaired: it must name the **live figure** and the **direction** — *"has FALLEN to %d, below
  the 149 that shipped"* — or the reader still cannot tell the two meanings apart.

### THE ONE EXEMPTION, AND IT IS NARROW: A STALENESS TRIPWIRE

> **A staleness tripwire is a SINGLE site whose failure message says the ground moved and names
> what to re-derive.** It is a property assertion wearing an equality's clothes, and it is
> legitimate. **Thirty copies of one is not a tripwire, it is a tax.**

**A FLOOR CANNOT SEE A THING ARRIVING, AND SOMETIMES THE ARRIVAL IS THE EVENT WORTH CATCHING.**
`check_di`'s `CALL_SITES` equality caught DP silently deleting an `_apply_status` site, which is
exactly what it is for — and its sibling `SRC_FLOOR` is a ratchet, because that one measures
progress. **The pair is the model: the tripwire and the ratchet, side by side, each doing the job
the other cannot.**

- **THE TEST FOR THE EXEMPTION IS TWO QUESTIONS, AND BOTH MUST PASS.** *Is this the only site that
  pins this number?* and *does its failure message read as a notice rather than as a regression?*
  DX's sweep left five instruments standing on that test — `test_batch_cd`'s draft targets (beside
  `PER_SPEC_DEPTH`, the authoritative table a new card must move anyway), `check_di`'s
  `CALL_SITES`, `check_dv`'s two boss-pool census pins and its Holy-pool pin, and `check_cz`'s
  `SHIELD_SPECIALS` registry. **Count the SITES, not the files** — `test_batch_cd` held six
  assertions at DX and was one instrument.
- **PUT THE TRIPWIRE WHERE THE EDIT ALREADY HAS TO LAND.** The equality that survives belongs
  beside the authoritative table, so a batch that trips it makes ONE edit rather than twelve.
- **AND A TRIPWIRE THAT CANNOT SAY WHAT MOVED IS NOT ONE.** `test_batch_cd`'s message read
  `"the draft stands at %d of %d" % [DRAFT_TARGET, DRAFT_TARGET]` — the target twice, so the single
  assertion left to announce a moved draft would have reported *149 of 149* while the draft stood
  at 150. **That is the second-copy-of-a-count defect sitting inside the instrument written to
  catch drift**, and DW found the identical shape in two `test_batch_cp` messages one batch
  earlier. **When you keep an equality, make its message print the live figure.**

### REPAIR TO A FLOOR OR A PROPERTY, NEVER BY DELETING THE CHECK

**A count that FALLS is still the signal worth having; what must go is the ceiling that no longer
means anything.** This is CQ §3's rule applied to an operator rather than to a value.
- **NEGATIVE-CONTROL A FLOOR IN BOTH DIRECTIONS, BECAUSE A FLOOR THAT CAN NEVER FAIL IS THE HOLLOW
  CHECK THIS PROJECT HAS SPENT TWENTY BATCHES REMOVING.** Take one item OUT and confirm every floor
  reds; put one IN and confirm the floors stay silent **while the one surviving tripwire still
  fires.** DX ran both: a removal reds `check_dr` (2), `test_batch_cd` (5), `cp` (2), `bt` (1) and
  `ce` (4); an addition leaves all eleven floor files green and reds `test_batch_cd` alone, most
  sharply as `warden drafts 10 (want 9)`.
- **CONVERTING `==` TO `>=` MOVES NO CHECK COUNT** — one `ok()` before, one after — so a count that
  moves across this repair means an assertion was removed rather than re-pointed. All thirteen
  targets DX touched read their baselines exactly.
- **A FROZEN COLLECTION IS NOT A GROWING ONE AND ITS EQUALITY IS CORRECT.** The changelog ARCHIVE
  keeps its equality because only a cut moves it. **Ask whether a batch doing its job would ADD to it
  — that is the whole test.** (`CLASS_POOLS`' byte-freeze pins were the other example DX named;
  **DY §3 deleted that dict**, and those six pins assert its ABSENCE off the source now, which is
  the same claim made about a structure that is gone.)
- **AND THE FIRST SWEEP MISSED ONE, WHICH IS THE LIMIT OF A SWEEP BY ACCESSOR NAME.** DX's sweep
  matched `ok()` conditions that name a pool accessor, and `test_batch_bq` §3/§4 read
  `live.size() == 6` where `live` was assigned from `class_draft_pool()` two lines up. **It was the
  exact site the next batch to author a class-wide card would trip**, and DY was that batch.
  **A CONDITION READING A LOCAL IS STILL A CONDITION READING THE POOL** — sweep the variable, not
  just the call.

## PIN THE RULE, NEVER THE BATCH CODE (STANDING, SET AT EA §2)
> **A pin on a batch code tests WHEN something was written; a pin on a rule tests that the rule is
> still there.** `CLAUDE.md` stopped narrating batches at CW's split, so a check reading
> `contains("BATCH XX")` against it is asserting the presence of a structure that no longer exists.

- **AND EACH ONE PASSED ANYWAY, WHICH IS THE HALF WORTH KEEPING.** All six EA re-pointed were
  satisfied by a STANDING RULE that names the batch in passing — the difficulty ladder's
  attribution, the governor table's rewrite marker, the content-batch convention. **A check that
  passes for a reason other than the one it states has stopped asking its question**, and it reads
  green while it does it.
- **THE SHAPE HAS TWO FORMS AND THE SECOND IS THE ONE A READING MISSES.** A BARE pin
  (`contains("BATCH BS")`) is visible; a pin whose literal merely CARRIES a code
  (`contains("BATCH BN §2 — WAS x0.70")`) is a real rule pin that still reds the day the
  attribution is edited. **Re-point both: assert the number, the heading or the sentence — the
  thing the batch bought, not the batch.**
- **SWEEP BY THE VARIABLE HOLDING THE DOCUMENT, AND SCOPE IT PER FUNCTION.** Grepping for the
  filename finds the read, not the needle three hundred lines below it; and `test_batch_bx` binds
  the name `master` three times in one file — twice to a STRIPPED copy and once to the raw
  document — so a file-scoped map reports a violation that is not there. **DZ found three of these
  by reading and predicted a fourth it would not find. The fourth was one line below the third.**

## A SWEEP ASSERTS ITS OWN POPULATION, OR IT CANNOT TELL "CLEAN" FROM "READ NOTHING" (STANDING, EA §5)
> **Every sweep prints and asserts how much it looked at.** A walk that matched no files, no
> literals or no rows reports *no violations* in exactly the same words as a clean tree.

- **EA's OWN CONTROL FAILED THIS WAY AND IT IS WHY THE RULE IS HERE.** A probe asking which runes
  grant an ability read `runes.json` as an Array; it is a **Dictionary**, so the walk never ran and
  printed *"rune entries naming an ability grant = 0"*. **The real answer was four**, two of which
  collided with a spec draft pool at EA. The number was wrong in the safe-looking direction.
- **AND AN EXTRACTOR IS A POPULATION TOO.** EA's needle verifier read **32** asserted literals
  where there were **95** at EA, because it counted brackets inside string literals and glued every
  statement after a `"("` into one. **Mask the strings before counting depth**, take EVERY call in
  the logical statement rather than the first, follow chained calls (`doc.to_lower().contains(…)`),
  and model `or` groups — demanding both halves of an `or` is a false alarm, and a false alarm is
  how an instrument gets switched off.
- **AND EB §3 RE-MEASURED THAT HOLE: IT NEVER LOST A LITERAL, IT LOST THE BOUNDARY BETWEEN
  ASSERTIONS — WHICH IS WORSE.** Reading the tree with string-masking disabled found the **same 124
  distinct asserted literals** (90 positive, 34 negative) as the fixed extractor. What collapsed was
  the GROUPING: **73 positive groups became 45 and 30 negative became 25**, because an unbalanced
  `"("` glues the following statements into one. **An or-group passes when ANY member is present**,
  so 28 independent assertions were being satisfied by a sibling's hit rather than their own —
  a check passing for a reason other than the one it states, inside the instrument built to find
  exactly that. **The count to assert is the GROUP count, not the literal count.**
- **AND EC §1 RE-MEASURED IT A SECOND TIME. THE OR-GROUP SPLITTER HAD NEVER FIRED ONCE.** EB's
  build modelled `or` by splitting a statement at a TOP-LEVEL `or` — and **every assertion in this
  tree that pins a tracked document is wrapped in `ok(...)`, so the operator sits one bracket in and the depth-0 scan found none
  in any of the 82 files.** Every statement collapsed to a single group, and that group was
  satisfied when ANY member was present. **So a CONJUNCTION was being evaluated as a DISJUNCTION**:
  `contains(A) and contains(B)` passed on A alone. The splitter was not mis-tuned, it was
  unreachable, and a literal census read the same 125 members either way at EC.

## A GROUP OF LITERALS IS EVALUATED AS THE OPERATOR JOINS IT (STANDING, SET AT EC §1)
> **A GROUP OF LITERALS IS EVALUATED AS THE OPERATOR JOINS IT.** `and` means EVERY member must
> hold; `or` means ONE suffices. **Find the operator at the depth of the boolean EXPRESSION, not at
> the depth of the statement.**

- **THE TWO FAILURES ARE OPPOSITE AND BOTH ARE FATAL.** Satisfying a group when any member holds
  passes a conjunction on a sibling's hit — a check passing for a reason other than the one it
  states, silently. Demanding every member reds a genuine alternation — and **a false alarm is how
  an instrument gets switched off**, which is why the header sweep was left un-gated at 118 rows
  for 16 defects.
- **MEASURED: 103 asserting statements, 125 members, 10 CONJUNCTIONS and 9
  ALTERNATIONS.** At EC six of the nine alternations had a member that was legitimately absent, so a
  repair that treated every group as a conjunction would have raised **six false alarms on the first
  run**. All ten conjunctions held in full, so the hole cost nothing HERE — **it was a live
  blindness with no live defect under it, and that is a thing worth writing down rather than
  discovering again.**
- **ASSERT THAT THE MODEL FITS, DO NOT ASSUME IT.** `check_ec` §1 reds on a statement that mixes
  `and` and `or` at the boolean depth, because a two-shaped evaluator cannot judge one and
  guessing is how the first hole was dug.
- **AND THE SAME BOUNDARY GOVERNS POLARITY.** `not` may sit behind a RECEIVER, not just behind
  whitespace — `not FileAccess.get_file_as_string(…).contains("const CLASS_POOLS")` — and a fixed
  look-behind for `not\s*$` reads that as POSITIVE and reports a deliberately-absent literal as a
  needle that no longer resolves.
- **UNESCAPE IN ONE LEFT-TO-RIGHT PASS, NEVER AS A CHAIN OF `replace` CALLS.** A chain that runs
  `\n` before `\\` turns an ESCAPED BACKSLASH followed by `n` into a real newline, so a suite
  pinning the two raw characters a source file holds matches nothing. Six pins into `classes.gd`
  read as unresolved for that reason alone.

## AN INSTRUMENT'S TERRITORY IS A CLAIM (STANDING, SET AT EC §2)
> **AN INSTRUMENT'S TERRITORY IS A CLAIM, and a check living outside it is not protected by it.**
> Before trusting a green sweep, say what its haystack IS — and what it therefore is not.

- **THE POPULATION NOBODY HAD MEASURED: assertions that pin a literal into a `.gd` SOURCE file
  outnumber the ones pinning the tracked documents (six since the two references joined, `check_ec`'s `DOCS`), and every document instrument this project
  owns watches only the documents.** **THE LIVE FIGURES ARE NOT WRITTEN HERE**: `pin-manifest.json`
  carries them and `check_ed` prints them every battery, which is DJ §3's rule — a number with an
  instrument behind it cannot rot, and a number in prose always can. **EC's own copies proved it
  inside one batch**: the report and `docs/state.md` said 915, the changelog said 917 four times,
  and ED's re-derivation says both were low.
- **THE EXPOSED SUB-POPULATION IS THE COMMENT-RESIDENT ONE**: positive pins whose literal resolves
  ONLY inside a COMMENT of the target file, most of them into `classes.gd` and `battle.gd`.
  **A batch rewording one of those comments reds a suite with every document instrument green**,
  which is exactly what happened at EB. **`check_ed` §3 counts them and names the files**, and it
  asserts the `AXIS`/`SYNERGY` header convention is pinned by six different tranche suites at once —
  worth knowing before anybody tidies those headers.
- **COVERAGE IS RULED ON NOW, AND THE RULING IS THE MANIFEST (ED §2).** Extending the document
  instruments to source costs the noise the paragraph above warns about, and a rule saying "do not
  pin source" invalidates every existing pin. **`build_pin_manifest.py` DERIVES the manifest and
  `check_ed` ENFORCES it**, and that split is what stops it going stale: attribution needs holder
  propagation through function parameters, enforcement needs none, so the enforcing half cannot
  drift from the deriving one. **§1 verifies every recorded pin still resolves as recorded; §2
  catches a pin added without an entry; what §2 CANNOT see is written down at §2 itself.**
- **AND THE CENSUS FOUND A LIVE ONE.** `test_batch_bg` §2 sliced `battle.gd` from
  `find("# The fifth stack:")`, which BH had already deleted. `find` returned **-1**, Godot's
  `substr` on a negative offset returns **""**, and `not "".contains(anything)` is true — so **two
  checks passed while reading nothing at all**, and the comment above them already said the
  question was "asked of the whole branch". **A slice built from a `find()` is only as real as the
  anchor: assert the anchor resolved.**
  - **TWO THINGS LOOK LIKE THAT ASSERTION AND ARE NOT (EE §4).** **A ternary is not a guard**:
    `x.substr(i, n) if i >= 0 else ""` reads exactly like one and is the mechanism that makes the
    vacuum SILENT — it converts a crash into a negative assertion that holds for every needle.
    **And an ALTERNATION member does not prove its own slice**: `ok(slice.contains(A) or
    whole.contains(A), …)` is satisfied by the sibling while the slice reads nothing, which is EC's
    group boundary arriving one layer down. **Only an `ok()` on the OFFSET, or a positive read of
    the slice that stands ALONE, is a guard.**
  - **AND THE SWEEP FOR THIS SHAPE IS RE-RUN, NOT TRUSTED ONCE.** ED swept 87 slices and repaired
    three; re-derived at EE over a wider population it found **three more**, two of them on a
    COMMENT anchor — the fragile residency class — and one feeding a `for` loop rather than a
    `contains`. **The vacuum wears whatever the call site wears.**

## A SCAN THAT CAPTURES A WINDOW IS BLIND TO WHAT THE WINDOW SWALLOWED (STANDING, SET AT ED §2)
> **Capture the ARGUMENT, never a fixed span after it.** `finditer` resumes at the END of a match,
> so a greedy tail eats every later call in the same statement — and the second member of a
> conjunction is exactly what disappears.

- **THIS IS EC §1'S DEFECT IN A SECOND INSTRUMENT, AND EC'S OWN CENSUS WAS THE VICTIM.** EC closed
  the or-group boundary in the DOCUMENT sweep and measured the source population at **915** with a
  `.{0,600}` window still open. `ok(src.contains(A) and src.contains(B), …)` yielded A and stepped
  over B. A census cannot audit itself: the same statements are read
  either way and the total looks plausible at both.
- **THE TELL IS A COUNT THAT MOVES WHEN THE CAPTURE NARROWS**, not a failure. Nothing errored, and
  the population was quoted into a brief and a report before anybody re-derived it.
- **THE SAME BUG HAS A SECOND FORM: A LINE-BOUNDED BINDING.** `var src := _strip_comments(` with
  the `res://` path on the NEXT line binds nothing under `[^\n]*`, so every pin in that function is
  invisible. **Bind holders from STATEMENTS, which join continuations, never from lines.**
- **AND A THIRD, WHICH IS THE ONE THAT LOOKS LIKE PROSE:** masking only double-quoted strings
  leaves an unbalanced `(` inside a SINGLE-quoted one, depth never returns to zero, and sixty lines
  join into one statement. **GDScript has both quote styles; a masker that knows one is a
  statement-merger.** Strip comments first, or an apostrophe in prose opens a string that never
  closes — that one ate a third of the tree's declarations in ED's first build.
- **A FOURTH, ADDED AT FC §6: AN ANCHOR THAT MATCHES TWO SITES POINTS THE WINDOW AT THE WRONG ONE,
  AND THE NEGATIVE ARM THEN PASSES ABOUT NOTHING.** FC anchored a Requiem check on `"requiem":` and
  got the BOT's `ab.special == "requiem"` fifteen thousand lines earlier; the body it measured was
  never the handler, and *"Requiem fires no detonation"* went green over targeting code. **The
  PAIRED POSITIVE ARM is the only reason it was caught** — *"…and it SPENDS the pile, which is the
  whole card"* failed, which is a body-identity assertion wearing a behaviour assertion's clothes.
  **Anchor with the INDENT, assert the anchor's count is 1, and pair every "X is absent from this
  window" with an "…and this really is the window" that would fail on the wrong body.**
- **FC ALSO PAID THE HEADLINE RULE AND THE SECOND FORM, IN ONE BATCH, AND BOTH WERE ALREADY
  WRITTEN.** `test_batch_ax`'s detonation control read `substr(det_at, 2600)` against a function
  that was **2624 characters long at HEAD** — 24 characters outside the control before FC touched
  anything, and shrinking further with every line the function gains. It derives the body from the
  declaration separator now and asserts both ends. **And `check_ed` §2's own holder regex still
  carries the line-bounded binding this rule names two bullets up**: a haystack written as
  `var b_src := Gate.strip_comments(\n\tFileAccess.get_file_as_string("res://…"))` binds nothing,
  so five of FC's pins were invisible to the completeness scan while the manifest BUILDER saw them
  all — `check_ed` read **18 / 0 against a manifest missing five entries.** FC wrote its holder flat
  so both instruments cover it and **did not widen the scan**, which is a change to that gate's
  population. **A RULE THE INSTRUMENT ITSELF HAS NOT BEEN REPAIRED TO IS A RULE THAT WILL BE PAID
  AGAIN.**

## A COMMENT NAMING CODE IS A CLAIM, AND IT GOES STALE SILENTLY (STANDING, SET AT EB §2)
> **A comment naming a function, constant, ability or field is a claim that can go stale silently.
> When a batch deletes or renames something, it sweeps the comments too** — the compiler will not,
> and nothing else does.

- **FOUR INSTANCES OF ONE SHAPE EARNED THE RULE, AND THE SWEEP FOUND SIXTEEN.** Flash Freeze's
  suspension comment outlived both its justifications; `_hold_freeze`'s header said three callers
  where there were four; `battle.gd` listed Regalia as a live shield source that had never fired;
  `vault_ability()`'s header described the seven as returnable after they had been returned.
- **REPAIR BY DELETING THE STALE CLAIM WHERE THE THING IS GONE; CORRECT THE NAME WHERE THE THING
  ONLY MOVED.** DR's rule from Flash Freeze stands — *a comment corrected to describe a deleted
  feature is still a comment about a deleted feature* — but it is about DELETIONS. A RENAME leaves
  a live claim wearing a dead name, and deleting it throws away something true.
- **A COMMENT THAT RECORDS A DELETION IS CORRECT AND MUST NOT BE SWEPT.** Of the 118 unresolved
  names EB §2's sweep raised, **71 were records** — *"`CLASS_POOLS` IS DELETED"*, *"`_overburn_drain`
  is deleted"* — and repairing one of those would delete the project's memory of why a symbol is
  gone. **The stale ones are the comments that make a LIVE claim in a dead name.**
- **A COMMENT IN A `.gd` FILE IS AN ASSERTED SURFACE, AND EB BROKE A SUITE PROVING IT.** The
  needle verifier and the literal-flip sweep both tracked needles into the four tracked DOCUMENTS at EB.
  **Suites also assert literals against `.gd` SOURCE** — `test_batch_bl` control 1 pins the phrase
  `THIS BATCH DOES NOT SHIP ONE` inside `battle.gd` — and a comment-only edit changes a haystack
  neither instrument watches. EB reworded that sentence, **both document instruments stayed green,
  the comment-stripped diff read "comments only", and the battery took `bl` red.**
  · **THE SWEEP TO RUN IS THE SAME ONE WITH THE EDITED SOURCES AS THE DOCUMENTS**: every literal in
    the tree, at a floor of 4, tested for presence in each edited `.gd` file before and after.
    **A LOST literal is a candidate needle.** It takes seconds, and it sees before the battery what
    `check_ed` §1 sees at it.
  · **AND "COMMENTS ONLY" STOPS BEING A SAFETY ARGUMENT.** The comment-stripped diff proves no CODE
    moved; it says nothing about whether a suite reads the comment. Both proofs are owed.
  · **A STRING SHORTER THAN THE FLOOR IS SWEPT AT ITS OWN LENGTH (HU §4).** A chip tag is one to
    three characters, so the floor of 4 is blind to every one by construction: HU re-tagged fourteen
    statuses, the sweep read clean, and HEAD's `test_batch_bg` went red in the recon on Faith's
    `F0` — a chip a running fight writes, compared as text. **When a batch changes a tag, a counter's
    format or any literal under the floor, it greps the tree for the old string and the new at their
    own length, and reads every hit.**
- **THE HAYSTACK CANNOT BE A GREP, AND THIS IS THE SHARP PART.** `check_dv` asserts
  `not rs.contains("func roll_ability_offer")` and `test_batch_an` §1 holds the bare literal
  `"roll_ability_offer"` in its `gone_fn` list — **so the two checks that prove the function is
  deleted are exactly what make a text sweep report it as resolving.** The universe has to be a
  SYMBOL TABLE of declarations, matched by equality, and the declarations have to be read with the
  string literals MASKED — an unmasked `func\s+(\w+)` scan declares the dead name back into
  existence out of the assertion that pins it absent.
- **AND A GATE'S OWN COMMENT SAYING ITS ARM STANDS IN FOR THE THING IS THE SAME CLAIM, ONE LAYER UP (GM §3).**
  `check_ez` §5 drove the Split Shield through `_recast_writes` and said the table was *"the same answer the cast
  itself uses"*. From EZ to GM the cast never read the rune, so the section stayed green over a rune that did
  nothing in a fight. **A GATE THAT DRIVES A STAND-IN DRIVES THE THING AS WELL**, or it is a check that has stopped
  asking its question: `check_ez` §5 casts the card and reads what landed now, and `check_gm` §3 drives it through
  a whole bot turn.

## ARM A NEGATIVE CONTROL ON A NEEDLE A SUITE DEMONSTRABLY READS (STANDING, SET AT EB §3)
> **A control armed on unasserted prose reports the same green a working check does.** Arm it on
> something a suite demonstrably reads, and **confirm the disarmed state is RED before trusting the
> armed one.**

- **THIS IS A PRECONDITION ON THE NEGATIVE-CONTROL RULE, NOT A NEW RULE.** A control exists to prove
  an instrument BITES. One armed on a string nothing asserts proves only that nothing asserts it —
  and it says so in the same word a real pass does.
- **EA's FIRST CONTROL FAILED THIS WAY.** It wrapped a `CLAUDE.md` heading no suite reads, went
  green correctly, and was indistinguishable from a working check. The re-arm on one of EA §2's own
  re-pointed needles bit immediately, and `test_batch_bs` went 266 / 1.
- **THE ORDER IS: PICK THE NEEDLE OUT OF THE NEEDLE LIST, BREAK IT, SEE RED, RESTORE, SEE GREEN.**
  Picking the string first and hoping it is asserted is the step that fails. Restore **by `cp` from
  a scratchpad backup, never by `git checkout`** — that has cost this project a batch's uncommitted
  work once already.
- **AND "BREAK IT" MEANS THE NEEDLE MUST BE ABSENT AFTERWARDS, WHICH IS NOT THE SAME AS EDITING IT
  (added at FC §6).** Every instrument here asks `contains`, so an injection that EXTENDS the needle
  leaves it matching: FC armed `THE ABILITY DRAFT` → `THE ABILITY DRAFTT` in `master.html` and **both
  arms read green** — the sweep `LOST 0`, `test_batch_bo` 1140 / 0 — which is exactly the reading a
  control that bites nothing gives. Re-armed as `THE ABILITY DRAFX`, the sweep read `LOST 1` naming
  it and the suite went 1140 / 1 on `§6: ...and carries the draft's own section`. **ASSERT THE
  ABSENCE IN THE INJECTION ITSELF** (`assert needle not in text`) and **replace EVERY occurrence** —
  a single-occurrence replace on a needle written twice is the same false green.

## WRITE THE PREDICTED BASELINES BEFORE THE VERIFICATION RUN (STANDING, EARNED AT DF)
> **In a repair batch, write the predicted baselines BEFORE the verification run.** A baseline
> written afterwards records whatever happened; written first, it is a test. **The difference is
> whether the batch can fail.**

- **A BASELINE WRITTEN AFTER THE RUN CANNOT DISAGREE WITH IT.** Filling `baselines.json` in from
  the log is bookkeeping wearing the clothes of a check: every row matches, because every row was
  copied from the thing it claims to verify. **The file is only an instrument while the numbers in
  it were committed to in advance.**
- **PREDICT EVERY ROW YOU EXPECT TO MOVE, AND SAY WHICH DIRECTION AND BY HOW MUCH.** "The count
  falls" is not a prediction; "`as` falls by exactly two, `at` by three, `aw` by one, and nothing
  else moves" is. **A fall of the wrong SIZE is the same alarm as a fall nobody sanctioned** —
  it means something was deleted that the batch did not mean to delete.
- **THE TWO-SIDED FORM IS WHAT MAKES IT AN ACCEPTANCE TEST.** A smaller movement than predicted
  means a repair did not land. A LARGER one means something was repaired, deleted or broken by
  accident. **Both are reported rather than banked**, and neither is visible at all if the table
  was written from the run.
- **THIS EXTENDS THE RULE THAT A BASELINE MOVES ONLY IN THE BATCH THAT CAUSES THE MOVEMENT.** That
  rule says WHEN a row may move; this one says WHEN IT MAY BE WRITTEN. Together they are what stop
  the table drifting into whatever the code happens to do.

## WHAT A METER MEASURES IS NOT ALWAYS WHAT THE REPORT SAYS IT MEASURES (STANDING, FOUND AT CZ §2)
**`CY_METERS`' `conviction` row samples the DEVOUT'S OWN Faith, and his Faith HOLDS at the
threshold and never releases by rule (Batch BH §2).** It has never been able to say anything about
release frequency. Four batches quoted it as "the average fight ends without a release ever
firing"; the number that answers that was printed four lines below it the whole time —
`releases/battle` in the Faith decomposition, reading **0.51 to 1.49** on unmodified HEAD.
- **THE INSTRUMENT WAS NOT WRONG. THE SENTENCE ATTACHED TO IT WAS**, and the repair differs: a
  wrong instrument gets rebuilt, a wrong sentence gets rewritten. **Rebuilding an instrument
  mid-comparison throws away every figure you wanted to compare against**, so the row keeps its
  meaning and the caveat is written beside it in the code.
- **THE GENERAL TRAP: when a measurement and its interpretation agree about the VERDICT, nothing
  forces anyone to check whether they agree about the SUBJECT.** Every consequence drawn from the
  mis-reading happened to be sound, so it survived until a batch tried to fix the number rather
  than the mechanism.

## A STALE ASSERTION IS REPAIRED TO INTENT, NEVER DELETED (STANDING — CQ §3's RULE, RE-PAID AT DC)
> **Repair an assertion to the value the ruling establishes as INTENDED, never to whatever the
> code happens to do. Repoint it; do not remove it. And publish the check count either side,
> because the count is the proof.**

- **REPAIRING TO THE CODE IS HOW AN ACCIDENT GETS BLESSED AND THE EVIDENCE DISAPPEARS.** CQ §3's
  case is the one to remember: `test_batch_ce` asserted "a perfect hands over 3 stacks" and
  rewriting that to 3 would have made a bug permanent. **Where the intended value and the code
  agree, repair to the intended value anyway — the habit is the point.**
- **A SUITE THAT STOPS ASSERTING IS THE FAILURE BEING FIXED, NOT A WAY OF FIXING IT.** Deleting a
  check to reach green destroys exactly the thing that would have caught the next regression.
- ~~**THE ONE EXCEPTION, AND IT IS NARROW (STANDING, SET AT DG §2): A CHECK ASKING ABOUT A DELETED
  FEATURE IS NOT A LIVE QUESTION.**~~ **STRUCK AT HY §4, ON TWENTY BATCHES' PRACTICE: THE PRACTICE RETIRED ONTO THE FACT,
  SO THIS TEXT IS STALE. DO NOT APPLY IT.** When a check's subject was deleted, HD to HX retired the check onto the fact that
  deleted it 26 times (8 of them with a record line printed beside the fact) and deleted it with the fall predicted 3 times; eleven more were
  hybrids or re-points (HY's report, §4, names every one). **The live doctrine is HG's — *A SUPERSESSION IS A CLAIM, AND
  IT IS DRIVEN LIKE ONE*, moved into this file at HY §4** — so a check about a deleted subject is retired onto the fact, and
  this bullet is kept, struck, so it is not derived again. **What the practice kept of it is narrower than this bullet**: all
  three deletions were a ROW of an instrument's own table (`check_da`'s walk exemption at HJ, `check_gu`'s `BELOW` row at HL,
  `check_gv`'s `GROUPS` row at HP) — an instrument's own data going with its subject, each with its fall predicted and a note
  where it stood — never an assertion about the game. The struck text, as it stood: This rule exists to stop a live question being silenced. A
  check whose SUBJECT no longer exists anywhere — not in the code, not in the documents, not in
  the archive — **cannot pass, cannot fail meaningfully, and cannot be repointed at anything**,
  and keeping it red is not evidence: it is noise that hides the next real red. DG deleted six
  assertions pinning `CLAUDE.md`'s **exclusive-pair list**, whose strings CW's split removed and
  whose rule Batch AI had already retired to a bare `pass`.
  - **THE EXCEPTION IS PAID FOR WITH A PREDICTION, NOT WITH A JUDGEMENT.** State the exact
    post-deletion count in `baselines.json` BEFORE the run. **A fall of the wrong SIZE is the same
    alarm as an unsanctioned one** — it means something else went with it — and that prediction is
    the only thing standing between this exception and the failure the rule exists to prevent.
  - **RECORD IT AT THE DELETION SITE**, in a comment where the assertions stood, naming what they
    asked and why the subject is gone. A reader who finds a gap learns nothing.
  - **IF THE SUBJECT EXISTS ANYWHERE AT ALL, THIS IS NOT THE EXCEPTION — REPOINT INSTEAD.** The
    test is whether a true answer is available to the check, not whether one is convenient.
- **THE CHECK COUNT EITHER SIDE IS THE AUDIT, AND IT IS CHEAP.** A repaired assertion leaves the
  count UNCHANGED. **If a suite's count moves across a repair pass, an assertion was removed
  rather than repointed** — report the count before and after, per suite. DC's five moved by zero
  (34 / 78 / 47 / 233 / 91) while 23 failures went to none.
- **KEEP THE SHAPE WHEN YOU LOWER THE RUNG.** `bi` §1 ratchets a peak over four gains; under the
  threshold of three the fourth could not lift it. **Shortening the loop would have passed and stopped
  asking the question** — it asserts `mini(i + 1, RELEASE)` and still runs four times.
- **AND A MOVED THRESHOLD CAN INVALIDATE HOW AN ASSERTION LOOKS, NOT ONLY WHAT IT PINS.** DC's one
  failed repair: `be`'s Communion rate was repointed from three stacks to two and still read
  **0.0%** — because at one stack below the threshold an advance RELEASES and resets the count, so
  **the stack-count detector reads every fire as a miss.** The release counter is the only honest
  witness there. **`test_batch_bf` had written that rule at the function that needed it and `be`
  was repaired without reading it.** When you move a driven depth, ask what the drive now DOES.
- **A CONSTANT'S BLAST RADIUS IS EVERY ASSERTION THAT PINS A CONSEQUENCE OF IT, NOT ONLY THE ONES
  THAT NAME IT (STANDING, SET AT DF §1).** DC swept `FAITH_RELEASE` 5 → 3 and repaired 23
  assertions across `be`, `bf`, `bg`, `bh` and `bi` — **and left eight more standing in `bu` and
  `ce` for three batches.** The eight did not contain the words `FAITH_RELEASE` or the number 5 in
  any greppable place: they read `w.faith_peak == 5`, `m.faith_stacks == 4`, `1 +
  ELEVATION_STACKS_TEST`. **They were arithmetic ABOUT the threshold, so a search for the threshold
  cannot find them.** Sweep by driving the constant, not by grepping its name: change it, run
  everything, and let the failures enumerate the radius.
- **AND WHEN A THRESHOLD FALLS, A PROBE THAT PARKED BELOW IT MAY NOW CROSS IT — WHICH CAN MAKE THE
  CHECK STRONGER (DF §2).** `ce`'s Elevation probe drove three allies at 0, 1 and 2 to prove the
  card ADDS a count rather than writing a floor. At `RELEASE` = 3 two of the three released
  instead of coming to rest — and **the release was a better discriminator than the old one**,
  because a floor-write of 2 would have left all three at 2 and nobody would have released at all; since HL §3 ruled
  `RELEASE` eight, the two deeper allies come to rest again and `test_batch_ce` reads each outcome off the threshold. **Ask what
  the new threshold makes VISIBLE before assuming it has taken something away.**

## A HELPER COPIED BETWEEN GATES INHERITS ITS BUGS AND DIVERGES SILENTLY (STANDING, SET AT DA §3, THE GATES CONSOLIDATED AT DB §1)
> **Enumerate the ability corpus through `Classes.ability_corpus()`. Never copy another gate's
> walk.** A talent could grant an ability that lived in no pool, and a hand-rolled walk missed it.
> **A helper copied between gates inherits its bugs silently and diverges from its origin without
> anything reporting it.**

**THIS IS A DIFFERENT FAILURE FROM EVERY OTHER TRAP IN THIS FILE.** The rest are DRIFT: one
authority, edited, and a second copy left behind. This is **PROPAGATION BY COPY** — gates wrong in
N places from birth, because they copied a walk rather than deriving one. **Fixing the origin
leaves the rest.** Drift gives you one stale copy and a chance a diff notices; a copied helper
gives you N, all born wrong, none of them diffed against anything.

- **THE TELL IS A HELPER WITH THE SAME NAME IN THREE OR MORE GATES.** Ask whether the answer
  belongs to the GAME's data rather than to the test.
- **`check_cz`'s `_cl_only_corpus` IS THE ONE ALLOWED COPY**, because being a copy is its job — it
  is the negative control. **`check_da` names it as the exemption**, so a later reader cannot
  "consolidate" it into uselessness.
- **`_spawn` IS AUTHORED ONCE FOR THE GATES (`gate_fixture.gd`) AND ONCE FOR THE SUITES
  (`suite_fixture.gd`), AND `_kill` WITH IT.** Each suite keeps its OWN `_spawn` SIGNATURE and
  delegates — **thirty-seven signatures are not one signature** — so no call site moved.
  **`check_da` §3 no longer COUNTS the copies, it ASSERTS there are none**: a gate or suite that
  authors its own `_spawn`, or instantiates the battle scene by hand, fails it by name, and the
  hand-built boards that remain are a **named ratchet** rather than a wildcard.
- **THE MARK IS THE SCENE PATH'S LITERAL, AND A NEW GATE MEETS IT FIRST IN THE PRE-PASS (HK, HO).**
  `check_da` reads any `check_*.gd` that spells the fight scene's path as one that instantiates it —
  a gate that names the path only to COMPARE a resumed scene against it included (`check_ho` §2c at
  HO: 42 / 2). **Enter the fight through `Gate.enter_battle`, and ask what opened, never what its
  file is called.** A recon cannot see this red: it runs HEAD's root scripts, so the new gate is not
  in the copy, and HK's new gate and HO's each met the sweep in a full run. *(A recon on HEAD's targets. Since LF a Lane A
  recon on the frozen tree may stand as the run of record, and the new gate is in that tree; the gate-file walkers below
  still run standalone before it, so a red they find moves the freeze, not a whole run.)* **The gates that walk
  the gate FILES are run standalone against a new gate when it is written**: the targets that open
  the root or read the battery's own list, derived on the batch's tree and never listed — `check_ij` §0.4
  derives both routes and prints the count (the standing rule on a new gate's own source, below).
- **AND THE PICK SURFACES' ROAD WALKER WAS FOUR COPIES OF ONE HELPER (FOUND AT HZ), SO ONE NEW BUTTON STOPPED FOUR
  ROADS. SINCE IB §6a IT IS ONE ANSWER IN `gate_fixture.gd`** — `Gate.answer_hero_draft`, `Gate.pick_choices`,
  `Gate.bound_buttons` — **and the game marks its choices**: the bench step's choice carries a `choice` meta, and every
  button of the hero's draft screen is found by its binding. A walker asks for those, never for every button by its
  words; what each road records stays its own. **Since ID §1 the hero's screen is the one surface an owed pick opens**
  (the pick overlay is retired), so the helper answers its four sections, and the two the overlay held — the zone boss's
  ability and the upgrade — are one helper of their own (`Gate.answer_boss_and_upgrade`) that `answer_hero_draft` and the
  one walker with its own draft half (`check_fh`, which reads each card's tag line) both call: one answer, not two.
  **Since IE §5 a spent section is answered too**: where the boss's or the upgrade's offer is empty and draws its *Let it go*
  (`_stage_spend`), the helper presses it, as it lets an empty cache go, and its census counts *a spent … let go*.
- **THE DIFFERENCES THAT ARE REAL BECOME NAMED ARGUMENTS**, not invisible edits inside a copy:
  `deterministic`, `items`, `run`, and since then `lineage_cards`, `party` and `party_runes`
  (`gate_fixture.spawn`'s `opts`).
- **A BASE CLASS IS THE RIGHT SHAPE AND IT DOES NOT COMPILE.** `extends GateBase` on a `--script`
  SceneTree target fails with `Could not find base class` **and exits 0 having run nothing**. The
  fixture is a `preload`ed `RefCounted` for that reason, and carries **no `class_name`** — that
  registration lives in the gitignored `.godot` cache, so it would resolve here and fail on a
  fresh clone.
- **A FINGERPRINT IS ONLY AS WIDE AS THE POPULATION IT SWEEPS AND THE CONVENTION IT MATCHES.**
  Three hand-rolled walks stood in the tree for seventeen quiet readings: the sweep read
  `check_*.gd` only, the fingerprint matched the pool ACCESSORS where a walk read the CONSTANTS,
  and — the largest — it assumed a corpus walk touches the draft pools at all, so a walk reaching
  43 of 227 sat inside the swept population unseen. **THE WAY TO FIND THE NEXT HOLE IS TO ASK WHAT
  THE RULE IS ABOUT AND RE-DERIVE THE FINGERPRINT FROM THAT**, not to patch the holes you were
  told about.
- **THE WIDENED RULE ASKS WHAT A WALK IS RATHER THAN WHICH CALLS IT MAKES.** *A function that
  RETURNS a collection built out of two or more of the game's ability-source families is answering
  "what abilities exist?"* **THE RETURN IS THE DISCRIMINATOR** — a body that reads a pool and
  ASSERTS on it returns void and is not a walk.
- **A COUNT OF EXEMPTIONS MEASURES A FINGERPRINT'S SHARPNESS.** If widening a rule means exempting
  most of what it catches, the fingerprint is wrong and the exemptions are hiding it. **An
  exemption granted to a genuine violation is worse than the violation it covers**, and an
  exemption is keyed `file::func`, **never by file** — a file-scoped one blinds the rule to a new
  walk arriving in that file later. **COMMENTS ARE STRIPPED BEFORE THE MATCH**: prose describing a
  walk is not a walk.
- **AND THE REPAIR IS AN ADDED INSTRUMENT, NOT A LOOSENED ONE.** Loosening a rule to cover a new
  case re-argues every case it already settled; adding a second question beside it does not, and
  the two can disagree usefully. **ASSERT THE EXEMPTION TABLE'S SIZE FROM OUTSIDE**, so a batch
  adding one has to move a line in another file and say why.
- **A GATE THAT COUNTS A POPULATION IS ONLY AS GOOD AS ITS ENUMERATION, AND A GREEN EQUALITY OVER
  A SHORT WALK READS EXACTLY LIKE A GREEN EQUALITY.** **A named population is only useful while it
  is still the real one**, so a gate re-derives it live and requires the suite's table to equal it.
- **A FINGERPRINT WITH A HOLE DOES NOT FAIL LOUDLY AND DOES NOT FAIL SLOWLY — IT PASSES.**
## THE INSTRUMENTS AND THE HOLES THEY CANNOT SEE (this file's own heading, EF §2)

### A FINGERPRINT INSPECTS A POPULATION AND A CONVENTION, AND EACH IS A PLACE TO HIDE (Batch DW §1)
**THE RULE: a rule enforced by matching source text is only as wide as the population it sweeps and
the calling convention it matches, and a violation that avoids either one is invisible to it — so
when a fingerprint is written, WRITE DOWN WHAT IT CANNOT SEE.** `check_da` §3 was authored to catch
exactly what `test_batch_cp` did, the two existed side by side until DW repointed its walk, and it never
saw it.

- **THE HOLES ARE NOT SYMMETRIC AND THE COUNT OF THEM IS NOT KNOWABLE FROM INSIDE.** DV read the
  gate and named two; there were three, and the third was the largest — `check_cl_resolver` sat in
  the swept population the whole time, reading 43 of 227, because the fingerprint took *"a corpus
  walk reads the draft pools"* as a premise rather than as an assumption. **The way to find the
  third hole is to ask what the rule IS about and re-derive the fingerprint from that**, not to
  patch the two you were told about.
- **AND THE REPAIR IS AN ADDED INSTRUMENT, NOT A LOOSENED ONE.** The old sweep and both its
  exemptions are untouched at DW. Loosening a rule to cover a new case re-argues every case it
  already settled; adding a second question beside it does not, and the two can disagree usefully.
- **A COUNT OF EXEMPTIONS IS A MEASURE OF A FINGERPRINT'S SHARPNESS.** If widening a rule means
  exempting most of what it catches, the fingerprint is wrong and the exemptions are hiding it.
  **Sharpen the question until the catches are real** — DW's went from sixteen catches needing
  sixteen exemptions to three catches and one.
- **AND ASSERT THE EXEMPTION TABLE'S SIZE FROM OUTSIDE.** `check_dw` §0 pins `check_da`'s at ONE, so
  a batch that adds a second has to move a line in another file and say why.

## THE TRAPS — THE INSTRUMENT HALF (this file's own heading, EF §2)

**Every one of these cost a batch something.** The two traps that are about the GAME —
the documented exception and the names that look wrong and are right — stayed in `CLAUDE.md`
under the same section title; the shell, the engine and the files is this file's (below).

### GATES THAT PASS WITHOUT ASKING THEIR QUESTION
- **A GATE REPORTS ITS CHECK COUNT, NOT A VERDICT** — `GATE 2 PASS (165 checks)`, never a bare
  `GATE 2 PASS`. **A GATE THAT RUNS ZERO CHECKS MUST FAIL.** An empty gate is a broken gate, and
  it is the one case where silence has to be loud. Both rules live in `_check` / `_check_range` /
  `_go`, so a gate added later inherits them by doing nothing. **This existed because a deleted
  call aborted a gate outright: zero checks ran, zero failed, and it printed `GATE 2 PASS` on the
  way out — 129 assertions had never executed once, and twelve batches of VERIFIED blocks quoted
  it.** A count of zero failures is not evidence when the count of checks is also zero.
- **A COUNT THAT NOBODY DIFFS IS A WORD.** Printing a number is not enough: two suites printed
  counts that were wrong by 125 and 2,434 checks and nobody saw it for twelve batches. **A count
  is only visible at a glance if something is comparing it to what it should be.**
- **AND AN INSTRUMENT'S SCOPE IS PART OF ITS READING (STANDING, SET AT DD §1).** `cd`'s table held
  **five suites out of forty-five** from CD until DD — **a ninth of the project** — and the cost was
  measured rather than argued: **repairing five suites at DC did not move `cd` by one line, because
  none of the five was in the table.** A green differ over a ninth of the tree reads exactly like a
  green differ over the tree. **When a rule says "nothing moved", ask what it was watching.**
  - A floor
    cannot see a count that RISES, and `bx` gained five checks at CX and `al` lost one at CV —
    both found batches later, by accident, by somebody verifying something else.
  - **THE FAILURE HALF IS THE HALF A FLOOR NEVER HAD.** **A failure count moving inside an
    already-red suite is invisible in an aggregate**, and that is exactly how `test_batch_bi` stayed
    wrong for four batches while its suite was red for an unrelated reason.
  - **BANDS, WITH THE OBSERVATION COUNT BESIDE THEM.**
    **A band written from too few readings reads a normal run as
    a regression** — the same failure as a wrong count, in the opposite direction.
  - **AND A BAND WRITTEN TO A SAMPLE'S EXACT EXTREMES IS ONE OF THOSE. DD MEASURED IT.** `an`'s
    band was written from nine observations as 6047–6054 and **was exceeded on its tenth reading,
    inside the same batch** (6055, at zero failures). A sample's extremes are exceeded by roughly
    two runs in eleven. **THE RULE, APPLIED WHEN A BAND IS EXCEEDED AND NOT BEFORE: floor = the
    lowest observation; ceiling = the highest PLUS the observed spread.** It is asymmetric because
    **the floor is the half that catches a real fault** — a section that stopped running costs
    hundreds of checks, not five — so the floor stays tight and the ceiling takes the headroom.
    **Headroom goes where a reading demands it**, so every number in the table is traceable to a
    run.
- **VERIFY A PARSE BY GREPPING STDERR, NEVER BY A TALLY.** `grep -cE "Parse Error|SCRIPT ERROR"`
  over the run's own stream is the authority. **Godot returns a NON-NULL GDScript for a file whose
  parse failed** — it prints the error and hands back the resource anyway — so `load(path) != null`
  reported "0 failures" on a tree with a real Parse Error in it. `check_parse.gd` asks
  `can_instantiate()` now, which is false exactly when the parse is broken; **grep the stream
  anyway. A gate that can only pass is a gap.**
- **AND THE EXIT CODE IS NOT A SIGNAL EITHER — IT IS THE SAME DEFECT ONE LAYER OUT.** `load()`
  handing back a broken script and the process handing back `0` are one fault wearing two faces:
  **the tool reports success for work it did not do.** `check_da`'s first run printed a
  clean-looking report and **exited 0 with two `Parse Error` lines on stderr**; only the stderr
  grep caught it. **Batch DB reproduced it deliberately and it is trivial to hit** — a `--script`
  target whose BASE CLASS does not resolve prints
  `Parse Error: Could not find base class`, runs **not one line** of the gate, and **exits 0**:
  ```
  Godot --headless --path . --script probe_gate.gd ; echo $?
  SCRIPT ERROR: Parse Error: Could not find base class "ProbeBase".
  0
  ```
  **A gate that never ran cannot fail, and a runner that trusts `$?` will call that a pass.**
  `run_battery.sh` is right to print `throws=` beside every count and that column is not
  decoration — **`throws=` stands between this fault and a green report, beside the runner's NO VERDICT line and
  `check_de`'s no-throw assertion on every log.**
- **A CHECK THAT PASSES FOR A REASON IT IS NOT TESTING IS THE SAME GAP, AND ONLY A NEGATIVE
  CONTROL FINDS IT.** Deleting an ability's no-chain refusal did not trip the check written to
  catch it — the cast had just started a 5-turn cooldown, so the refusal came from the COOLDOWN
  and the assertion stayed green. **A check only discriminates once the thing under test is the
  ONLY thing that can produce the answer** (`sv.cooldowns.clear()` immediately before it).

### THE master.html STAMP GATE
- **THE STAMP CHECK IS DUPLICATED ACROSS FOURTEEN SUITES AND IS NO LONGER A LITERAL** (ah, bb,
  bn, bo, bp, bq, br, bs, bt, bu, bv, bw, bx, ce). Each finds `Last updated:`, reads the two-letter
  code out of `(Batch XX)` and asserts it is **no older than that suite's own batch code**, so a
  re-stamp never owes a bump again.
- **DO NOT AUTHOR ANOTHER LITERAL-STAMP CHECK.** The literal version had to be hand-bumped every
  batch to keep passing, and one re-stamp turned five of them red at once, where they sat until
  another batch found them while verifying something else. **This is the "check that can only
  pass" fault in its other direction: a check that can only pass for a SINGLE BATCH.**
- **THE COMPARISON LEANS ON TWO-LETTER CODES SORTING LEXICALLY.** A three-letter batch code needs
  one more line in each of the fourteen, and `substr(_code_at + 7, 2)` will read it wrong until
  it gets one.
- **GREP FOR THE GATE RATHER THAN TRUSTING A COUNT IN A DOCUMENT, THIS ONE INCLUDED** —
  `grep -ln "Last updated" test_batch_*.gd`. Published counts of it have been wrong in both
  directions more than once, and a grep for batch codes in COMMENTS will over-report it.

### SUITES AND THE HARNESS
- **A SUITE MUST NOT PIN THE SAVE VERSION LITERAL** — it turns a save bump into a suite failure
  that reads like a regression.
- **NEVER `preload` A SCRIPT THAT NAMES AN AUTOLOAD.** It resolves at parse time, before the
  autoload exists, and it cost a gate. **A `--script` GATE'S OWN CODE CAN NAME `Run`** — `check_ek`
  reads `Run.ITEM_IDS` and `Run.ITEM_INFO` and runs clean — and the other gates fetch the node
  instead.
- **BUT THE AUTOLOAD NODE ITSELF EXISTS UNDER `--script`, AND BATCH FI LEANS ON IT.** This bullet
  used to end *"a test that needs one must be a SCENE run"*, and that is not what was measured.
  `/root/Run` is ABSENT during `_initialize()` and PRESENT after the first `process_frame`, with
  `_ready()` already run — which is why every gate's `root.get_node("/root/Run")` works.
  **The identifier and the node are two different facts and only one of them is unavailable.**
- **A HARNESS PROCESS CANNOT REACH THE PLAYER'S RUN SAVE, AND NOTHING HAS TO REMEMBER THAT
  (Batch FI).** It could until FI, and this bullet used to read *"copy `run_save.bin` aside before
  a battery run"* — which is DISCIPLINE, and thirty batches of it did not stop the file being
  destroyed. `Run.save_path` is a var now and `Run._init()` points it at `Run.TEST_SAVE_PATH` for
  any process launched with `--script`, with a scene that is not the project's main scene, or
  headless. **A gate run BY HAND gets the harness path on the same terms as one run by the
  battery**, which is why the redirect is a property of the process and not of a wrapper script.
  `check_fi` is the instrument. **THE META LAYER IS NOT UNDER THIS**: `Profile.save_path` is still
  swapped by hand in each suite's own `_run` preamble, and `Relics.save_path`, a var since GJ, the same way by each gate that
  needs it.
- **THE BOT GUARD (`battle._nobody_can_press()`, CQ §1) IS A RULE OF `CLAUDE.md`'s *Working
  agreement* AND IS KEPT THERE ONLY.** A near-verbatim second copy stood here until GC deleted it,
  ruled by the designer: the guard decides how a battle waits for a player, which makes it a rule
  about the game, and a rule lives in one file.
- **`test_batch_bl.gd` NEEDS `--fixed-fps 12`, AND IT IS NOT THE `sim.sh` FLAG** (which passes
  240, for wall-clock speed). 12 makes each frame a big TIME step, because a real-play battle
  paces itself with `create_timer` waits. **Any future suite that must run a REAL-PLAY battle to
  completion wants the same trick.**
- **A SUITE THAT ARMS A FLAG ON EVERYONE FOR DETERMINISM CAN NEVER SEE THE BRANCH THAT FLAG
  SUPPRESSES.** Determinism bought at the cost of the code path under test is not determinism.

### THE SHELL, THE ENGINE AND THE FILES
- **ZSH DOES NOT WORD-SPLIT UNQUOTED EXPANSIONS: A BATTERY SCRIPT MUST HOLD FLAGS IN AN ARRAY,
  NOT A STRING.** `fps="--fixed-fps 12"` passed as bare `$fps` reaches Godot as ONE token, the
  flag is rejected, and the suite silently runs at the default step — reporting failures that read
  as real. Use `fps=(--fixed-fps 12)`. **The bash habit silently under-runs the one suite that
  most needs the flag.**
  · **IT CAME BACK AT FS AND IN THE SAME FILE.** Folding the two scene runs into `run_one` was
    written `target=(${SCENE[$name]:---script $name.gd})`, which looks like a default and is one
    token: Godot never saw a `--script` flag, ran the project instead, and sat until the watchdog
    killed it at 240s. **A `${...:-default}` whose default is more than one word is the same
    defect wearing a different syntax.** Write the branch out long-hand. It was caught by FS's own
    truncation control and not by reading — which is the argument for arming a control on a runner
    change at all.
- **`\n` IN A GDSCRIPT STRING IS TWO CHARACTERS, SO A `\bword\b` REGEX SILENTLY FAILS ON EVERY
  HAND-WRAPPED TOOLTIP.** The `n` of the escape is a WORD character, so `"this\nbeast's own gift"`
  has no word boundary before the word — and a rename pass skips exactly the multi-line
  descriptions that matter most. **Mask escapes to a non-word sentinel first, and add an ALL-CAPS
  rule.** Found by re-running the survey afterwards, not by the pass reporting anything:
  **a rename script that silently does 90% of the job looks identical to one that worked.**
- **A `data/*.json` FILE HAS ITS OWN WHITESPACE AND `json.dumps(..., indent=2)` REWRITES THE WHOLE
  FILE** — a one-entry glossary edit came out as a 1,966-line diff that buried the change.
  **ROUND-TRIP FIRST**: dump the unmodified parse and assert it equals the file byte for byte
  before writing, and only then edit. Nothing asserts a data file's whitespace.
  · **DO NOT ASSUME THE STYLE. THIS BULLET SAID "EVERY `data/*.json` FILE IS TAB-INDENTED" AND
    THAT WAS FALSE FOR HALF OF THEM** — `glossary.json` and `enemies.json` are indented with a
    SINGLE SPACE and carry no trailing newline; `events.json` is `json.dumps(obj, indent=4)` byte for byte, ASCII-escaped, with
    no trailing newline, and `runes.json` matches no simple `json.dumps` form at all. **The round-trip is what makes the specific value irrelevant**, which
    is why it is the half of this rule that binds: it found the error the other half asserted.
    Use `ensure_ascii=False` throughout.
- **A REFERENCE COUNT OF ZERO IS NOT EVIDENCE A FILE IS DEAD**, and it was wrong four ways in one
  audit, every one of which would have broken the build. (1) **Sprite paths are BUILT at runtime**
  (`"%s/%s_%s.png" % [...]`), so a sprite file can be named nowhere in source **and
  the parse gate still passes** after deleting it. (2) **A `class_name` global is reached by
  NAME and has no `preload` to find** (`Profile`, `Enemies`, `Glossary`, `GlossaryPanel`).
  (3) Two files can reference only each other, a closed loop with nothing pointing in, and both be
  live. (4) A font's `OFL.txt` is its LICENCE and may not be removed at any reference count.
- **NEW `class_name` FILES NEED `--headless --import` BEFORE THEY RESOLVE.**
- **GDScript gotchas that bit us:** multiline lambdas in call args (use named methods); ternaries
  need parens for type inference; `:=` can't infer from untyped funcs; edits via python heredocs
  (apostrophes! — use `chr(39)`); `min()`/`max()` are numeric-only, and **String args are a
  runtime error mid-`_init` that leaves a headless `--script` run idling forever** — compare with
  `<` instead. Children added in a SceneTree script's `_initialize` never fire `_ready` (root not
  ready) — park scene-spawning tests on the first `process_frame`.

## Verify before shipping
- **STANDING CONVENTION, SET AT BATCH CG AND BINDING ON EVERY CONTENT BATCH FROM IT: A CONTENT
  BATCH DOES NOT SHIP A TEST SUITE.** No new suite, no negative controls, no smoke sweeps, no
  measurement. **THE FLOOR IS: IT PARSES, IT RUNS, AND A LIVE BATTLE THROWS NOTHING** — that is
  the whole verification ask. **TESTING MOVES TO PERIODIC DEDICATED TEST BATCHES INSTEAD.**
  · **WHAT THIS DOES NOT LICENSE: LEAVING AN EXISTING SUITE ASSERTING SOMETHING THE BATCH JUST
    MADE FALSE.** A check whose subject was renamed or deleted has stopped asking its question,
    which is the exact fault CA, CD and CE spent three batches closing — so a content batch still
    RE-POINTS IN PLACE, with the reason in the file, and INVERTS rather than deletes where the
    correct answer moved. CG re-pointed three suites (ce, bi, av) under this rule while writing
    none.
  · Every "VERIFIED" block written before BATCH CE followed the old convention (a new suite, a
    battery pass and a wall of negative controls per batch). Those blocks live in
    the changelog's archive, `DoD-archive/changelog-archive.html`. **They are the record of what each batch did, not a
    standard a content batch is now held to.**
- Parse: run each scene headless with `--quit-after 90`, grep "SCRIPT ERROR".
  **THIRTEEN scenes in `scenes/`**, plus the two gate scenes at the repo root.
  `check_parse.gd` force-loads all of them in one pass and is the faster gate —
  **and since EI it force-loads the gates, the suites, both fixtures and the
  data JSON too, off a population derived from `run_battery.sh`.** The rule
  that binds it is the parse-floor bullet above, in FF §1's block;
  this line is the pointer, not a second copy.
- **`check_cm.gd` (Batch CM) is the GATED-ABILITY invariant gate**, and it is the enforcement
  behind the no-gated-healing rule in `CLAUDE.md`: it walks the whole ability corpus and fails
  if the gated set is not the five §1 names, if any gated ability heals or revives, if the draft
  card's tell disagrees with the flag, or if the tell breaks the standard's 44-character ceiling. **Run it
  in any batch that touches `Ability.gated` or adds an ability.**
- **`check_cm_live.gd` (Batch CM) DRIVES AN ATTACK AT THE DEFENSIVE BAR; `check_fh` §7 PRESSES THE BAR ITSELF.** Every
  headless battle takes `_defensive_brace`'s bot branch, so no attack reaches `_run_skill_check`'s defensive path
  headless; `check_fh` §7 calls it directly. *Since LF `check_cm_live` calls it too.* It spawns a real non-autoplay battle, drives an enemy attack into a
  Warden, ~~would press the bar by hand if it opened (headless it never does, so that code never runs)~~ *since LF drives the
  bar itself as `check_fh` §7 does, and classifies every attack by the brace's own `→ Braced` log line, so it measures the
  branch a headless attack takes; the Break half exact, the damage half a mean ratio over a floor of braced samples (LF's
  report, §2)*, and measures ×0.85 / ×0.75 plus "Sloppy equals Good".
  · **`block_chance = 0.0` DOES NOT TURN A WARDEN'S BLOCK OFF, and it cost this gate a false
    failure.** `_live_block_chance` adds `_plating_slice` (0.15 + Heavy Plating's climb) ON TOP
    of the field. The sum is clamped to [0,1], so **a large NEGATIVE field is what actually
    disables it** — and because a block throws the climb away, samples must be INTERLEAVED, not
    run in two consecutive blocks. **Any future Warden measurement wants both.**
- **`check_map.gd` (Batch BK) is the MAP GENERATION instrument**: N generated
  zones → node count, column widths, out-degree, foreclosure depth, the entry
  guarantee, reach contiguity, and the walked distribution under an unsteered
  route plus the three policies. ~0.2s a zone (26 warbands pre-rolled for
  hover-scouting), so 1500 zones is ~5 minutes.
- **`check_map_screen.tscn` (Batch BK) EXECUTES the
  lattice draw**, as any target that opens the map on an active run does (`check_fh` drives a whole run through it). The scene-parse gate loads map.tscn with no active run, so
  it bounces to the main menu and never draws a node. This builds the screen
  against a real in-flight run at three positions and opens its overlays — the hero's own screen (every pick
  a section of it since ID §1), the rune panel, the loadout panel and the bench step.
  It is a SCENE run, not `--script`; a `--script` target reaches the same draw by changing scene
  (`check_fh`), and a `--script` gate can name `Run` (`check_ek`).
- **`test_batch_bl.gd` NEEDS `--fixed-fps 12`, AND IT IS NOT THE `sim.sh` FLAG** (which passes
  240, for wall-clock speed). 12 makes each frame a big TIME step, because a real-play battle
  paces itself with `create_timer` waits. **Any future suite that must run a REAL-PLAY battle to
  completion wants the same trick.**
- **RUNNING THE FULL BATTERY USED TO DESTROY THE PLAYER'S IN-PROGRESS RUN, AND SINCE FI IT
  CANNOT.** Many suites spawn a live battle, and until FI `user://run_save.bin` was gone
  afterwards. FI's redirect (`Run.save_path`, above) closed that, and FY §5b measured it closed over
  every target: the file's md5 and modification time did not move. **Copy it aside before a
  battery run if the designer has a run going**, and say so afterwards either way; a redirect is
  code, and code moves.
  **THE META LAYER IS SAFE BY STATE, NOT BY CONSTRUCTION (FY §5b).** No target writes
  `profile.json`, because every writer points `Profile.save_path` at its own file first. **But
  `Relics.SAVE_PATH` is a `const`, and `Relics.save_path`, the var the writes use, moves only when a gate
  sets it by hand**, and any gate that reaches `_resolve_boss`,
  directly or through a live run, reaches `Relics.unlock_random()`. So the day any relic is locked,
  the battery unlocks relics at random in the player's file. It has not happened only because every
  relic is unlocked; the open item is in `docs/state.md`.
- **THE SIM IS `./sim.sh`.** `N` = N battles of the fixed raider/chief/archer/archer lineup (kit
  smoke only — **its win% carries NO difficulty signal**); `--sweep N` = N battles at each budget
  3/6/9/12; `--run N` = N complete runs with progression both sides, ending in the run report and
  a per-invocation `Matrix row:` line. **Assemble Matrix rows across runs; never re-run one row
  against another batch's flags.** Every flag is listed once, in the DEBUG SURFACES table in
  `CLAUDE.md` — **that table is the reference; do not restate it here or there.**
  · **TUNE AGAINST THE CURVE, NEVER ONE POINT.** The ~85% win-rate target describes TOP-BAND
    (budget 10-12) encounters only, and attrition (deaths/battle) is the sensitive dial.
  · **ALWAYS PRINT THE BUILD STRING BESIDE A RUN NUMBER.** The sim prints `builds=` (the tiers of
    the one class tree the party wears — FX) beside every run, because two rows taken at different
    depths are two different parties.
  · **NO SIM FIGURE TAKEN BEFORE FX MAY BE QUOTED ABOUT A NODE, AND SEVERAL HAVE BEEN.** Until FX
    a build was ONE LANE of each spec's tree, so two thirds of the lanes never appeared in any
    measurement taken here, and every fully-talented row wore nine nodes a hero. **The one tree has
    no lanes: a full-depth build wears all twenty-seven nodes**, so a pre-FX row and a post-FX row
    describe different parties and are never compared.
  · **A ROW IS ONLY COMPARABLE WITH ROWS TAKEN UNDER THE SAME STRUCTURE.** No pre-BK row is
    comparable with a post-BK one (`map=branch`, 48 slots, three real route policies rather
    than three samples of one), and **`DOD_SIM_DIFFICULTY` DEFAULTS TO RUNG 1 — an unset flag is
    NOT the old baseline.** Set `warden` explicitly for a baseline row.
  · **A COMPLETION DATED BEFORE GJ COUNTS THE THIRD ZONE BOSS, NEVER THE END BOSS (GJ).** Until GJ
    `run_sim.on_battle_end` ended every run at the third zone boss, so every completion the project
    quoted before it — BN's sweep, EN's, EO's and EP's arms and every one since — stops at encounter
    48 of 49. **The sim fights the end boss now and prints both off the same runs**: `completions=`
    is the end boss killed and `z3boss=` beside it is the old count. **A pre-GJ figure compares with
    `z3boss=` only**, and the gap between the two is the end boss's fight. `docs/reports/GJ.md` §1b
    carries the three rungs' untalented figures both ways.
  · **`d+h+p%` IS NOT A SHARE OF THE PARTY'S WORK, AND BREAK IS NOT IN IT.** Break has its own
    columns (`BD%`, `BDprev/b`) and **must not be folded in** — that needs an exchange rate
    between a Break point and a hit point that nobody can defend, and inventing it buries a
    guess inside every later measurement. **A BUILD THAT PAYS IN BREAK READS LOW IN `d+h+p%` BY
    CONSTRUCTION** — read it in `BD%` and never call such a build weak off `d+h+p%` alone.
  · **BREAK PREVENTED HAS ONE DOOR, `_prev_bd`** (per-hero total and named term written by the
    same call, so parts can never disagree with the total). **Break HEALING is a different
    question from Break refused** — Rallying Shout removes BANKED Break
    and is deliberately not booked; a batch that wants it wants a new column.
  · **RunSim CALLS `Profile` NOWHERE** — a sim that read the player's ledger would make every
    baseline depend on whoever ran it. `Run.sim_run = true` makes `save_run`/`clear_save`
    no-ops, so a sim can never touch the real save.
- **QUOTE THE RUN HARNESS AS "GATES 1/2/3", AND QUOTE THE COUNTS BESIDE THE VERDICT.** Its three
  standing rules live in `_check` / `_check_range` / `_go`, so a gate added later inherits the first two
  by doing nothing: **(1) A GATE REPORTS ITS CHECK COUNT, NOT A VERDICT** — `GATE 2 PASS (165
  checks)`, never a bare `GATE 2 PASS` — and **(2) A GATE THAT RUNS ZERO CHECKS MUST FAIL.** The third,
  **(3) A GATE MUST REACH ITS OWN END**, it inherits by ending on one `_finish()` call.
  **A COUNT OF ZERO FAILURES IS NOT EVIDENCE WHEN THE COUNT OF CHECKS IS ALSO ZERO**, and a
  gate that printed a WORD outlived two that printed wrong numbers. **THE LIVE COUNTS ARE IN
  `baselines.json`; treat a moved count as something to explain rather than a nuisance.**
- **A COUNT THAT NOBODY DIFFS IS A WORD.** Printing a number is not enough — two suites printed
  counts wrong by 125 and 2,434 checks and nobody saw it for twelve batches. **A count is only
  visible at a glance if something is comparing it to what it should be**, which is what
  `check_de` is for.
## STANDING RULE — A NUMBER QUOTED FROM ONE DOCUMENT INTO ANOTHER STOPS BEING A MEASUREMENT (Batch DJ §3)
> **Re-derive a figure at the point of use, or cite where it was measured and when.**

DI's `src` coverage figure — **53 of 204** — was a single-line grep that could not see the 25 calls
that wrap across lines; **twelve of those already passed a source, so the true figure was 63.** It
had been quoted into `docs/state.md`, into DH's own source comment and into DI's brief without ever
being re-taken.
· **AND THE COPY IN THE SOURCE COMMENT SURVIVED THE BATCH THAT CORRECTED THE OTHERS.** DI moved the
  figure in `docs/state.md` and left `battle.gd`'s Harvest comment reading 53, one line above a
  `244 call sites` that had been 204 since before DH. **A batch that corrects a number owes a sweep
  for its other copies**, and the copy in the code is the one nobody greps.
· **THE FIX IS NOT A BETTER NUMBER, IT IS FEWER COPIES.** DJ deleted both figures from that comment
  and pointed it at `check_di` §1, which walks the file and prints the live count on every battery
  run. **A number with an instrument behind it cannot rot; a number in prose always can.**
· **IT IS THE SAME DEFECT AS THE SECOND COPY RULE** (a count the two files take from `baselines.json`
  points at it, or carries the batch that measured it — HY §6's rule, which IV made that sentence state, IR50) — this
  is that rule applied to measurements taken inside a batch rather than to the baseline table.

## STANDING RULE — RUN HEAD'S OWN GATE AGAINST THE NEW CODE BEFORE RE-POINTING IT (Batch FA §1b)

> **A gate that asserts a behaviour IN THE DIRECTION IT IS CURRENTLY TRUE is an instrument for the
> batch that changes that behaviour. Run it unmodified against the new tree FIRST — before you edit
> a single assertion — and read every red. The reds you did not predict are the dependencies.**

- **FA IS THE WORKED EXAMPLE AND IT FOUND ONE THE BRIEF DID NOT NAME.** `check_ez` §1 asserted the
  loadout vacuity deliberately, *"so the day it is changed the gate says so."* FA is that day. Run
  unmodified against FA's code, HEAD's 96-check `check_ez` goes THREE red: the vacuity assertion
  (predicted), `13 of 21 landed`, and **all EIGHT gated runes named as not landing** (not
  predicted). §4's *condition MET* arm was the EMPTY LIST for all twenty-one and worked only
  because an empty list met both shapes vacuously.
- **THE COST OF SKIPPING IT IS A BATTERY.** That red is invisible from the diff — nothing in §4
  mentions emptiness, and the arm reads as an ordinary `_member(...)` call — so the first thing
  that would have found it is a forty-five-minute battery run, after the freeze.
- **AND A RE-POINTED ARM IS CHECKED BEFORE IT IS USED.** §4's replacement asserted, until FN retired the conditions it met, that the loadout
  it had just built really did meet the condition, **so a wrong arm read as one broken arm rather
  than as FA's twenty-one broken payloads.** A rebuilt arm is new code in the gate and gets no more
  trust than the code it is testing.
- **FB RAN IT AND FOUND NOTHING, AND THAT IS THE ENTRY WORTH HAVING.** Eighteen targets that read
  `data/runes.json`, unmodified, against FB's reverted payload before one assertion was edited:
  **exactly one red, the predicted one.** A rule that has only ever been recorded on the run that
  justified it reads as a rule about a near-miss. **The pass is cheap and its answer is information
  either way** — FB's clean result is what licensed re-pointing `check_ez` in one pass instead of
  two, and it cost about two minutes.
- **AND A COUNT THAT MOVES IS PART OF THE READING, NOT JUST A FAILURE.** `test_runes` came back
  **3803 against a recorded 3804** in that same pass — no failure, no red, nothing in the diff
  pointing at it. It located the whole delta in one `_int_restore` assertion **before**
  `baselines.json` moved, which is the difference between a baseline written off the arithmetic and
  one written off whatever the code happened to do.
- **A RE-POINT OPENS THE LONGEST CASE, NOT THE SHORTEST (IA §8b's lesson, a standing rule since IB).** `check_gt`'s first
  re-point at IA walked only panels with every slot filled and missed that an empty slot is a row, so the gate no longer
  opened what `CLAUDE.md` said it opened. **For every walk a batch re-points, name the longest and the emptiest
  configuration it now opens, and drive both**: a layout change can move which state is the extreme one.

## STANDING RULE — A GATE THAT WRITES THE STATE ITS ASSERTION IS ABOUT CANNOT FAIL WHEN THE DOOR THAT WRITES IT BREAKS (Batch GW §2)

> **Arranging a board is fine — a fixture seating a hero, a probe dressing enemies, a control
> stripping an engine to make an arm. Arranging THE VERY THING THE ASSERTION IS ABOUT is not: the
> gate then tests the READ SITE and nothing else, and the door that should have written the state
> can be broken, missing, or pointed at another body, for batches, while the gate reads green.
> Pair it with a PLUMBING arm through the real door, on the SAME body, or the gate is half an
> instrument.**

**THE WORKED EXAMPLE IS THE SHARED HIDE AND IT COST TWO BATCHES OF A DEAD 100-GOLD RUNE.**
`check_ez` §5 wrote `rune_shared_hide` onto the BEAST by hand and read `_shared_hide_mult` back at
1.25. The game writes that field onto the HUNTER and `_do_summon` never carried it across, so the
multiplier a real run read was 1.0000 — and the gate could not have said otherwise however badly
the rune was wired, because it was supplying the one input the defect was in.

- **THE BODY IS THE SHARP HALF OF THE RULE, AND IT IS THE HALF A SWEEP CAN FIND.** Ninety of GW's
  ninety-two sites set the field on the same unit the game writes it to, so they still ask a real
  question about the code that READS it; what they cannot see is the field failing to ARRIVE. Two
  set it on a body the game never writes it to at all, and those two are the ones that hid a dead
  rune. **A hand-set on the wrong body is not a weaker version of the same thing; it is a different
  defect, and it is the one worth sweeping for.**
- **`check_fx` §4 IS THE PATTERN TO COPY AND IT SAYS SO IN ITS OWN HEADER.** It splits the question
  in two: **(a) PLUMBING** — the node's value is on the unit after the spawn, per class, through the
  real door — and **(b) THE READ SITE** — the attached field moves the thing it is read into,
  driven off a hand-set value. *"Neither half proves the other: a field can land and be read
  nowhere, and a read site can be live while the spawn never writes it."* That header names EZ's
  Shared Hide as the defect it was built against, one batch before anybody found it.
- **A SECOND GATE READING THE OPPOSITE IS NOT A SAFETY NET.** `check_gv` §1 drove the same rune
  through the real door, measured 15 damage in all four arms, and recorded that as the EXPECTED
  state. So the tree held two instruments pointed at one rune, disagreeing, both green — because
  nothing compares two gates' readings of one subject, and neither said what the other assumed.
  **When a gate records a subject as dead, say which other gate asserts it alive.**
- **AND THE REPAIRED GATE OWES A CONTROL IN THE DIRECTION OF THE REPAIR.** Re-pointing `check_ez`
  to equip the rune is worth nothing until the copy is broken on purpose and the gate is watched
  going red: a gate that could not see this defect before has to be shown seeing it now.
- **THE SWEEP IS A REPORT WITH A CEILING, NOT A REPAIR (GW §2's ruling).** Ninety-two sites across
  nine files is a change to ninety checks, and a batch that rewrites ninety checks while changing
  the game is a batch nobody can read. `check_gw` §2 re-derives the count off the battery's own
  target list every run and fails only when it GROWS — a batch adding a legitimate hand-set raises
  the ceiling and says why in its report.
- **THE CENSUS's MISSES COUNT IS A CEILING THAT DOES NOT RISE (IU §0.3, the designer's), AND A BATCH THAT
  TOUCHES A TARGET CARRYING A MISSES ROW REPAIRS THAT ROW.** The positional census of record is the same instrument
  as the shape above (docs/reports/IT-positional-census.tsv, its `iu_disposition` column). IT reported twenty picks;
  IU repaired seven — the two material ones, each proved by breaking the subject it reads (IT's C06b), and the five
  on targets IU touched — and the thirteen IU left stand under the ceiling, each stamped with its target file's md5,
  so a batch that touches the file finds its own row: `check_iu` §5 reds a touched target whose row still stands, and
  prints the count. **The ceiling stops a new miss arriving and the touches clear the rest**; a miss is repaired, never
  recorded.
- **THE DIVERGENCE CENSUS's RULE COUNT IS A CEILING OF ZERO (IV §3, the designer's) — THE THIRD INSTRUMENT OF THIS
  SHAPE, AND THE THREE READ AS ONE PRACTICE.** IU's census of record (docs/reports/IU-bot-divergence.tsv) sorted twelve
  places the bot played by a different rule; IU repaired two and IV the other ten, each row closed in place with the batch
  that drove it, so the census holds RULE 0 — every row CLOSED, POLICY or MODEL, every POLICY with its reason and every
  MODEL named the bot standing in for the player's hands. `check_iv` §3b holds it: **a place the bot plays by a different
  rule is repaired in the batch that finds it, never recorded**, and the count does not rise. *The hand-sets above, the
  MISSES and the RULE rows are one practice*: a count of a known defect's shape, re-derived every battery, that fails
  only when it grows.
- **AND THE RULES A GATE COULD CHEAPLY HOLD AND DOES NOT ARE A STANDING LIST UNDER THE SAME PRACTICE (IV §5, the
  designer's).** IU's rules census of record (docs/reports/IU-rules-census.tsv, its cheap column) found 188 rules no
  gate fully holds that one could cheaply hold, **76 of them held by nothing at all** — the highest-value instrument
  work left, because a rule nothing holds is one a batch breaks with the file in front of it (IT broke HO §0 162
  times while no gate held it). **It is not a batch and it is not urgent**: each row is worked through by the batch that touches
  its rule's subject, which builds the gate the row names and re-reads the row in place, and the two counts are
  ceilings that do not rise (`check_iv` §5).

## STANDING RULE — A DRIVE IS A PROOF OF THE PREDICATE ONLY WHEN THE PREDICATE CHOOSES WHAT IT DRIVES (Batch IN §0.7, ruled by the designer)
> **A DRIVE IS A PROOF OF THE PREDICATE ONLY WHEN THE PREDICATE CHOOSES WHAT IT DRIVES.** An arm that casts on a body the
> gate named tests the handler's arithmetic on that body; it says nothing about whether the predicate would have chosen
> it. **A control that passes on an inverted subject is testing the gate's arithmetic and not the game's.**

- **THE CASE IS IM's CONTROL C10.** `check_im` §3b's driven arms cast each of the seven pick-refusing cards on bodies the
  gate named, so Funeral Pyre's predicate inverted against its handler left both driven arms GREEN and only the pool rows
  red. Once the arms cast on a body the predicate refuses and one it offers — the bodies taken from the predicate's own
  answer — C10b read both (`docs/reports/IM.md` §9).
- **IT IS THE BLOCK ABOVE SEEN FROM THE OTHER SIDE.** That one says do not seat what you assert; this one says assert what
  your own predicate seated. Both close the same gap: an arm whose subject the gate chose cannot fail when the game's
  choice of subject breaks.
- **AND IT BINDS A CONTROL AS WELL AS AN ARM.** A control that makes a gate fail makes it fail on the subject the gate
  itself picked, never on a subject the control named — so a control on a superlative pick (IM §0.8's rule) reads the
  FAIL line the gate prints for its own pick (IN §4's controls).

## STANDING RULE — A CENSUS BUILT FROM A SWEEP IS BOUNDED BY THE SWEEP's PATTERNS, AND IT IS RE-RUN AFTER ITS REPAIR PASS (Batch IO §0.10, ruled by the designer)
> **A CENSUS BUILT FROM A SWEEP IS BOUNDED BY THE SWEEP's PATTERNS, AND REPAIRING WHAT IT FOUND FINDS MORE.** A census of
> this kind is re-run AFTER its repair pass, not before: the repair pass reads code the sweep's patterns never matched, and
> what it meets there is the census's own blind spot, named in its own shape.

- **THE CASE IS IM's SUPERLATIVE CENSUS.** It named 57 sites from a sweep of variable names, sorts, argmax branches and
  first-found breaks; the agents repairing 34 of them at IN, reading the gates around each, found nine more first- or
  last-found picks of the same shape and four weaker — **in the 23 gate files they had to read anyway** — none of which any
  of the sweep's patterns could match (an index into a rolled offer, a loop that keeps the LAST holder it meets, the first
  button whose text matches). IO's re-census added the patterns the repair taught and read every target whole, so the
  sweep was a checklist and not the population; it is the census of record (IO's report, §6). **Its own repair pass was then
  asked what it met**: 21 picks outside its rows, every one a filler or the gate's own order, and all but four the census's
  rows or logged rejects already.
- **THE PATTERNS ARE PART OF THE CENSUS's TERRITORY** (EC §2's rule): a census that reports a count reports it over the
  shapes it could see, and says which shapes those were, so the next census starts from them and adds the ones its own
  repair finds.
- **AND THE RE-RUN IS THE VERIFICATION, NOT A FORMALITY**: the census that follows a repair pass is the one whose silence
  means something — the repair has read every site's neighbourhood once.

## STANDING RULE — THE STATE ARCHIVE TAKES THE NEWEST CUT FIRST (Batch IO §7, ruled by the designer)
> **`DoD-archive/state-archive.md` TAKES THE NEWEST CUT FIRST.** A batch's cut goes at the top, above the one before it,
> under its own *ARCHIVED AT* heading — the file's own header says *newest cut first*, and a reader opening it
> meets the latest closure first.

- **THE CASE IS IM's CUT, PUT AT THE FOOT**, against the header; IN found it there and moved it whole (every line accounted
  for, IM's cut byte-identical), and put its own at the top.
- **IT IS ASSERTED, NOT REMEMBERED**: `check_io` §7 reads every cut heading and reds unless the codes run newest first and
  the batch that writes this rule's latest cut stands at the top.

## STANDING RULE — A CUT INSIDE TWO STANDARD ERRORS IS NOT A MEASUREMENT, IT IS A TIE (Batch IP §0.4, ruled by the designer)
> **A CUT INSIDE TWO STANDARD ERRORS IS NOT A MEASUREMENT, IT IS A TIE.** A tie gets a second seed block, or it is named
> as arbitrary in the file. **It does not get recorded as a measured grade.**

- **THE CASE IS IO's RE-GRADE.** Three of its cuts sat inside two standard errors of the difference and were recorded as
  the sort put them, with the noise said in the report and nowhere a reader of the grades would meet it. IP measured the
  cuts again on a second seed block (IP's report, §1b): one became a measurement and two stayed ties, and the two are
  named arbitrary beside the grade table in `docs/state.md`.
- **THE PAIR IS THE TWO MEMBERS EITHER SIDE OF A CUT, ON THE INSTRUMENT IN FORCE — NEVER A LIST CARRIED FROM AN EARLIER
  CUT.** A removal from the deck shifts every cut one place, and a repaired instrument moves the members themselves: IP's
  brief named IO's three pairs, and on IP's table none of them stood at a cut — the re-measure took the pairs that did. A
  tie re-measured off a stale list measures pairs no grade depends on. **CONFIRMED AT IQ §0.3 (the designer's): a tie that
  matters is a tie at a cut, and the cuts move when the deck does — so the pairs are derived at the cut, never listed in a
  brief.**
- **A TIE IS NAMED WHERE THE GRADES ARE READ, NOT ONLY IN A REPORT.** The grade a tie hands out is still a grade the deck
  deals, so the sort's order stands; what changes is that the file holding the grades says which cuts the measurement
  could not make, so nobody reads a coin flip as a ranking.
- **A GRADE IS READ OFF THE READING. A TIE AT A CUT IS NAMED, NOT RESOLVED UPWARD (JC §0.5, the designer's): THE SETTLEMENT OF THIS RULE AND
  IY §0.3's, NOT A THIRD OPINION.** *A grade may overstate what a modifier costs but may not understate it* bars grading a modifier below what it
  was **measured** to cost, never below what its error bar permits. **The alternative ratchets the deck to all 5s over enough batches**, because
  every reading is inside some error of some cut: that is what a five-band scale does to a continuous quantity, and it is no defect. The case
  is Ambushed, a 4 at +12.02 ± 1.20, 0.20 under grade 5's floor, named as a tie as JB named it. This rule's *named as arbitrary in the file* is
  how such a grade is recorded; the second seed block stays available and is no longer owed.
- **AND A TIE THAT SURVIVES ITS SECOND BLOCK IS A MEASUREMENT THAT SUCCEEDED (IQ §0.2, the designer's — it qualifies the
  rule that heads this block).** *Two modifiers that cost the same belong in the same grade, and a boundary between them is an artifact of
  fixed counts, not a fact about the deck.* The cuts are made at fixed counts, and a deck that clusters guarantees an
  arbitrary cut wherever a cluster meets one; **the bands read grades, not modifiers**, so such a cut moves one modifier
  between two adjacent bands and nothing else. **So the tie gets no third block** — an hour spent ordering two modifiers the
  measurement has already said are equivalent — the sort's order stands, the cut is named arbitrary, and the reasoning stands
  beside the grades so nobody re-measures it. The case is IP's two: Deadened | Rot 0.0006 apart, Parched | Slick Footing
  0.0026.
- **RESOLUTION COMES FROM A POPULATION WHOSE SUBJECTS DIFFER MORE, NOT FROM MORE RUNS (IW §1, the designer's).** To tell N bands
  apart the readings must spread at least (N − 1) × 2se, and more runs buy that slowly — the standard error falls with the square
  root of the count, so halving it costs four times the runs and buys one decimal of a quantity nearly the same for every
  subject. A population on which the subjects' costs differ more buys it at the same count. **So a measurement too crowded to
  resolve its subjects first SCREENS candidate populations** — derived from what an earlier drive shows moving, each read on
  a few subjects that span the range at a modest count — **and its criterion and its floor are written before the screen runs**:
  a floor chosen after the readings is not a floor. Every candidate's ratio is reported, because a population that loses is
  evidence too. The case is IW's: nine candidates, five modifiers each, thirty runs; the incumbent (IG's three parties, all 27
  nodes, Ruin) read a spread of 12.3 of its own 2se, and the sim's default party untalented at Wanderer 20.1 — the ladder was
  measured there (`docs/reports/IW.md` §1).
- **AND THE INSTRUMENT's FIDELITY IS PROVED, NOT ASSERTED, BEFORE ITS READINGS ARE USED (IW §7, IP §2's block below).** A seeded
  drive re-driven on the same tree reproduces its probe lines byte for byte — IW's re-drive of IV's forced arm reproduced IV's
  84,097 — and a job driven with the probe's reads switched off reproduces its probe-on twin's every run and the sim's own report,
  which is what shows the probe spends no die.
- **AN ARM THAT MEASURES NOTHING HAPPENING IS AN ARM, WITH A COUNT, A SEED AND AN ERROR BAR. (IX §1, the designer's)** A baseline is
  the one figure that gives every other arm its meaning, so it is driven, kept and printed as an arm is — its seed block, its run
  count, its reading and its standard error, in the kept table and wherever the arms are read — and every arm is set against it
  as a PAIRED difference by seed, with that difference's own error, never as two intervals eyeballed side by side. **It is read
  by the rule the arms are read by, and that is asserted**: the *none* arm lays no modifier, so its bargain fights are read by
  node, which is the arms' rule only because on every arm the node reading and the modifier reading count the same fights —
  IV's reader counted a bargain fight only where a modifier stood, and could not read its own *none* arm. **And pairing buys
  what the runs share, no more**: a run diverges from its twin at its first bargain fight, so on IX's arms the paired error
  stood within a few percent of the unpaired one — the pairing makes the comparison honest, not cheap. *(Cheap since IY §1, the
  bullet below: the fight is seeded now, and the same pairing halves the error.)*
- **PAIR AT THE UNIT YOU MEASURE, NOT THE UNIT YOU RUN. (IY §1, the designer's)** The measurement's unit is the bargain fight and
  the seed's unit was the run, so the pairing cancelled nothing it was meant to: every die after a run's first branch was drawn
  from wherever that fight left the stream. **So the sim seeds the unit it measures** — `DOD_SIM_FIGHT_SEED=<block>` reseeds the
  dice at the step onto every node and at every won fight's spoils, off the block, the run's ordinal and the node's place
  (`RunSim._seed_node`), and spends no die unset — and a seeding change is **verified before it is used, on its own**: its
  switch proved inert unset (the tree reproduces HEAD line for line), the seed proved the node's and not the process's (a second
  process reproduces it), and **its readings held to the old instrument's as ties — a seeding change that moves a cost past two
  standard errors is not a seeding change**. IY's cheap arm's paired error fell from 0.94 to 0.55 of the unpaired. **A seeded
  fight is not an identical fight**: the parties diverge in state, and the rolls agree only until a branch goes another way.

## STANDING RULE — AN INSTRUMENT'S OWN FIDELITY IS A PREMISE OF EVERY MEASUREMENT IT TAKES (Batch IP §2, ruled by the designer)
> **AN INSTRUMENT'S OWN FIDELITY IS A PREMISE OF EVERY MEASUREMENT IT TAKES.** A defect known in the instrument is
> measured with anyway, correctly — *an instrument does not move in the batch that reads it* — **but the batch after it
> repairs the instrument and re-takes what the defect could have moved.** Not everything: what the defect touches, named
> by mechanism, and the baseline every figure is read against.

- **THE CASE IS THE SIM BOT's HEALTH POTION.** From CT to IP the bot drank a flat 40 where the player's potion heals
  `Run.HEALTH_POTION_PCT` of the drinker's maximum: another potion than the one the game has. IN found it, IO graded the
  deck with it on purpose, and IP repaired it — the bot reads `Run.health_potion_heal`, as the player's use path does —
  then re-took the five arms the potion could move, on both builds: **Bloodless** (it refuses healing), **Miasma** (it
  halves it), **Wasting** and **the Thin Veil** (they decide how often a potion is drunk) and **the arm with no
  modifier**. Two of the five moved by more than two standard errors, and one of them moved a grade (IP's report, §2).
- **THE MECHANISM IS THE POPULATION, NOT A GUESS.** A re-take that reads every arm is a new measurement, not a repair; one
  that reads only the arms somebody suspects is a guess. The re-taken arms are the ones whose door the defect sits behind,
  and the baseline beside them says whether the rest moved — at IP it moved inside its noise.
- **AND THE SECOND CASE CANNOT BE REPAIRED: THE BOT IS NOT A PLAYER.** The designer's first clean playthrough booked 18.33
  status events a normal fight on the Hierophant's ledger where the bot books 40.43 on IO's rung-1 road — the bot books
  2.2 times a player's — so a grade that turns on statuses laid carries that error, and no repair removes it. **A
  measurement names which of its figures turn on such a quantity**, beside the figures, where the next reader meets them
  (`docs/state.md`'s grade table carries the deck's).
- **AND A FIGURE THE REPAIR MOVES IS MARKED UNTIL IT IS RE-TAKEN (IV §1c, the designer's).
  A KNOWN-MOVED FIGURE LEFT UNMARKED IS THE STALE CLAIM THIS PROJECT SPENT TEN BATCHES RETIRING.** IV repaired the bot's rune caches, its order at a victory and the
  merchant's doors, drove every recorded figure a default sim took against the unchanged tree, paired by seed, and marked each
  one the drive read past its noise SUPERSEDED-PENDING in `docs/state.md`, with its measured delta and the batch that owes the
  re-take. **The re-take is not taken in the batch that repairs when the next batch must measure anyway** — the batch that
  authors the deck's middle re-measures the ladder — so the mark is the record between the two; `check_iv` §1c holds every
  mark to the kept drive table (docs/reports/IV-drive.tsv).

## STANDING RULE — AN EXACT COUNTERFACTUAL IS EXACT ABOUT THE PAIRING, NOT ABOUT THE ESTIMATE (Batch EX §1b)

> **A counterfactual that consumes no randomness removes the difference BETWEEN THE ARMS. It does
> not remove the sampling error in the rolls it is priced over.**

EW priced the surplus rate over one run set and read +1.351% at rows 1–9; EX priced it the same way
over three more and read **2.048% / 1.211% / 1.031%** — a full percentage point of spread on a
figure whose per-arm standard error is a tenth of that. **Nothing was wrong with either arithmetic.**
The quantity is dominated by a rare heavy tail, so the estimate inherits the tail's variance no
matter how exact the pairing is.

- **QUOTE THE PAIRED DELTA AS EXACT AND THE LEVEL AS A SAMPLE.** "0.50 buys exactly half of 1.00"
  is a property of the arithmetic and holds at every arm. "0.50 is worth +1.35%" is a reading of
  one run set.
- **A SAMPLE MAXIMUM OF AN UNBOUNDED TERM NEVER CONVERGES — never quote one as a bound.** Four arms
  gave worst totals of 7.20 / 11.12 / 12.24 / 18.09.
- **AND THE COUNTERFACTUAL RUNS HIGH AGAINST THE LIVE ARM, REPRODUCIBLY.** EW: 2.703 priced against
  1.717 live. EX: 2.048 priced against 1.235 live. **Bigger blows kill faster, so the meter feeding
  the tail has less time to build** — visible directly in EX's own arms, where the same counter-
  factual priced over arms that RAN at 0 / 0.50 / 1.00 falls monotonically. Treat a counterfactual
  as an upper reading and drive the live arm before quoting a swing.
- **A WORN RUNE LEAVES EVERY ROLL, SO A CREST ARM PAIRED AGAINST A NONE THAT ROLLS ITS ENTRY CARRIES A DIE SHIFT (JG's finding, recorded at JH §0.7, the designer's).** The drop's union, the Peddler's row and the event verb each leave out what the party holds, the Peddler and the event verb about six times as often as the drop (277 and 272 against 47 in 3,000 rolls, `check_jg` §3f), so an arm wearing a rune and a none that rolls the rune's entry part at the first drop and differ from then on for a reason that is not the rune. **Every crest reading before JH that paired an arm against such a none carries it** — JE's arms, JF's re-read, Dead Air's depth past two errors at Warden among them, and JG's pairing against its own tree; JG's against HEAD's none and its fight table rolled one union — **and none is re-read**: those arms read runes already in the pool, and no figure now rests on them. **THE CLEAN PAIRING IS HEAD's NONE FOR A RUNE NEW TO THE POOL, AND A NONE WITH THE RUNE's ENTRY STRUCK FROM `data/runes.json` FOR ONE ALREADY IN IT** — JH §2's, the first of the second kind, against HEAD with Communion struck. A none is checked for it, not assumed: the arm and a clean none read line for line until the rune first pays.

## STANDING RULE — AN ARM IS NOT READ UNTIL ITS PROCESS HAS EXITED (Batch EV §6g, recorded at EW §4)

> **An analysis over a log that is still being written reads a PREFIX and reports it as the run.
> Before reading an arm, confirm the process that writes it has exited — and confirm it by a marker
> the process itself writes, never by looking at the file.**

**THE SHAPE AND THE CONCLUSION SURVIVE THE TRUNCATION, WHICH IS WHY IT IS NOT CAUGHT BY READING
THE RESULT.** EV launched three arms in parallel and analysed two of them mid-flight: same shape,
same conclusion, **every count wrong** (rows 1–9 read 28,156 crit rolls against a true 34,785). It
was found only because the ONE arm that had already finished was bit-identical across both
readings — an accidental control.

- **THE PROCEDURE: EACH ARM WRITES ITS OWN DONE MARKER AND THE READER POLLS FOR THE MARKER.**
  `( ... ; echo "EXIT=$?" > arm.done ) &`, then a FOREGROUND `until [ -f arm.done ]` loop. **Not a
  `pgrep -f` wait loop** (it matches itself and never exits) and **not a backgrounded `sleep`**
  (a backgrounded call returns instantly and waits for nothing).
- **A DELIBERATE CONTROL IS AVAILABLE FOR FREE AND COSTS ONE ARM: run one arm that finishes early
  and read it twice.** If the two readings differ, something was still being written.
- **AND IT GENERALISES BEYOND SIM ARMS**: a battery log, a probe dump, any file a detached process
  is appending to. **The size of the file is not the signal** — a log that has stopped growing for
  a minute may simply be in a slow fight.

## STANDING RULE — A SNAPSHOT TAKEN MID-WAY MEASURES WHATEVER HAPPENED TO BE DONE AT THE TIME (Batch FA §5, recorded at FB §3)

> **A before/after instrument is only as wide as its two endpoints. Take the FIRST snapshot before
> the first byte moves and the LAST after the last one — a snapshot taken partway through reports a
> clean zero for every file that moved outside the pair, and a clean zero is what it looks like when
> the instrument is working.**

**IT IS THE SAME SHAPE AS READING A LOG THAT IS STILL BEING WRITTEN**, the rule directly above, and
it belongs beside it: both read a PREFIX of the thing they are measuring and report it as the whole.
The difference is only which end is short — the log rule is about a process that has not finished
writing, this one about an instrument that started reading too late.

- **FA IS THE WORKED EXAMPLE AND IT CAUGHT ITSELF.** FA's literal sweep took its second snapshot
  partway through the batch, so **`docs/state.md`'s rewrite fell outside the pair.** The sweep
  reported `LOST 0` across every document — for a file it had never compared. Re-run
  before-all-edits against final, `state.md` read **LOST 10**.
- **THE FAILURE IS INVISIBLE FROM THE RESULT, WHICH IS WHY THE RULE IS ABOUT PROCEDURE.** A sweep
  that skipped a file and a sweep that cleared it print the same line. This is the vacuous-check
  fault arriving through the instrument's WINDOW rather than through its predicate — the same
  family as a check whose key is wrong and skips every row while printing "0 violations".
- **THE PROCEDURE: COPY THE WHOLE TREE BEFORE THE FIRST EDIT, AND DIFF AGAINST THAT.** Not a needle
  list captured at some point during the work — the needle POPULATION may legitimately grow as the
  batch writes new assertions, so it is taken as the union of both corpora, but the DOCUMENTS must
  be compared against a copy that predates every edit. **FB took a 390-file `rsync` of the tree as
  its first action** and the endpoints could not drift after that.
- **AND THE SNAPSHOT INSTRUMENT IS ARMED LIKE ANY OTHER.** A green sweep over prose nothing reads is
  indistinguishable from a green sweep over prose everything reads. FB armed its own on
  `"PARTY" IS RETIRED FROM PLAYER-FACING TEXT` — a needle **written with escaped quotes** in
  `test_batch_bx.gd`, so a plain grep for the resolved text finds nothing and only an
  escape-resolving extractor sees it — and confirmed both arms: the sweep read `LOST 1` naming it,
  and `test_batch_bx` §4b went red. Restored and md5-verified.

## STANDING RULE — PROSE RECORDING A REMOVAL READS EXACTLY LIKE THE REMOVAL NOT HAPPENING (Batch EV §5, recorded at EW §4)

> **A comment that explains why a word is gone NAMES that word, and an instrument pinning the word
> absent matches the comment. Before writing a comment that names a banned string, ask whether
> anything greps for it.**

**EV RENAMED A LOCAL VARIABLE TO CLEAR A PIN `test_batch_bg` HOLDS ABSENT, AND THE COMMENT
EXPLAINING THE RENAME TRIPPED THE SAME PIN BY NAMING THE WORD.** The rename was correct; the
record of it was what went red.

- **THE FIX IS NEVER THE EXEMPTION.** An exemption granted to a sentence blinds the rule to a real
  violation arriving in that file later — this project has paid for that once already (`check_ds`
  in `check_da` §3). **Either the instrument strips comments first, or the prose does not spell the
  word.**
- **A COMMENT CANNOT CONCATENATE, WHICH IS WHY THE TWO HALVES ARE NOT SYMMETRIC.** A gate can split
  a literal at runtime so its own source does not carry the needle; prose has no such move. **So
  the burden falls on the prose**: say what the word was FOR without spelling it, and say in the
  paragraph why it is absent.
- **THIS IS THE SAME FAMILY AS DR §4's ABSENCE CHECK** — an instrument asserting a name is gone
  must strip comments before it looks — and the two rules are the two directions of one seam.

## STANDING RULE — THE READ SITE IS THE LINE, NOT THE FUNCTION (Batch EU, recorded at EV §4)

> **`_ghost_hit` holds a converting read and a raw read of the same meter in one variable, and so
> does `_companion_strike`. A POPULATION DERIVED BY WALKING FUNCTIONS WILL MERGE THE TWO AND BE
> WRONG IN BOTH DIRECTIONS** — it converts a gift nobody ruled, and it reports a function as
> "already handled" when only one of its two reads is.

**EVERY POPULATION THIS PROJECT HAS DERIVED BY WALKING FUNCTIONS HAS THAT SHAPE AVAILABLE TO IT** —
CN's 137, CO's refusal set, CY's delay cap, EM's 56. The rule is not about Loyalty; it is about how
a census is taken.

- **AND THE SWEEP HAS TO FOLLOW THE CALL, NOT THE FUNCTION, OR IT FINDS ONLY HALF.** EV §4 swept
  for it and a DIRECT sweep — one that looks for a converting read and a raw read in the same body
  — found **six** Loyalty functions at EV and **missed `_companion_strike`, which is the one EU named**,
  because its converting read was inside `_comp_dmg_mult`. A ONE-HOP sweep found four more.
  **The population is eight, and five of them are the real shape**: `_ghost_hit` (the strike step
  against Aguila's pierce), `_companion_strike` (against Canis's Bleed), `_stamp_loyalty_chip`
  (the paid half against all three gifts), `_resolve_special`'s Kill Command (`_comp_dmg_mult`
  against `kc_l`, which feeds the Bleed and the pierce) and `_autoplay_pick_kit` (the bot's
  `_bot_boon_worth` against Primal Surge's raw `>= 4` gate). **ALL FIVE ARE CORRECT TODAY**, which
  is the point: the shape is not a defect, it is a place a defect hides.
- **A THIRD CATEGORY EXISTS AND IT IS NOT THE SHAPE**: `_gain_loyalty` and `_do_summon` hold a raw
  accrual beside a call to `_stamp_loyalty_chip`, whose converting read is a DISPLAY. A sweep that
  does not separate a display call from a payout reports both as mixed reads.
- **AND THE FOCUS HALF CANNOT BE READ THE SAME WAY, WHICH IS WORTH KNOWING BEFORE SOMEONE TRIES.**
  `second_resource` is Resonance, Mercy and Focus in one field, so a raw read of it inside a Resonance
  or a Mercy branch is not a raw read of Focus at all; and `refresh_bars()` is a universal display
  call, so a one-hop sweep on Focus returns eleven functions and **not one of them is the shape**.
  **The Loyalty sweep is sharp because `loyalty` is Loyalty's alone.**


## STANDING RULE — A GATE THAT DRIVES A LIVE RUN OWNS THE PLAYER'S SAVE (Batch FH §2)
> **UNTIL FI, A TARGET THAT SET `Run.sim_run = false` WROTE `user://run_save.bin`, AND TWENTY-FOUR
> OF THEM DELETED IT (FH's census).** `gate_fixture.spawn` sets `sim_run = false` and `active = true` — it has
> to, because a `sim_run` battle is not the battle a player fights — and `battle._check_end` then
> reaches `Run.clear_save()` on a wipe and `Run.save_run()` on a victory.
>
> **CENSUSED BEHAVIOURALLY, NOT SAMPLED: every one of the 80 battery targets that reaches a spawn
> or sets `sim_run` was run ALONE against a fresh copy of a real 62,360 B run save, and the save
> checked after each. 24 DELETED IT, 56 left it byte-identical, none overwrote it in place:**
> `test_batch_an`, `check_flow`, `check_cm_live`, `check_co`, `check_cs`, `check_ct`, `check_cy`, `check_cz`, `check_da`, `check_di`, `check_dj`, `check_dk`, `check_dl`, `check_dm`, `check_dr`, `check_ds`, `check_du`, `check_dv`, `check_et`, `check_eu`, `check_ev`, `check_ew`, `check_ez` and `check_fd`.
>
> **AT FH ONLY `check_fh` PROTECTED IT END TO END, AND `check_ct` WAS THE CAUTIONARY CASE.** `check_ct`
> §2 backed the save up and put it back — with an arm asserting exactly that, which PASSED — and
> then its §3 spawned a battle that destroyed it after the restore. **A PROTECTION SCOPED TO A
> SECTION IS NOT A PROTECTION, AND ITS OWN PASSING ARM IS WHAT MAKES THAT INVISIBLE.**

- **AND A SAMPLE IS NOT A POPULATION. THIS BATCH GOT IT WRONG ONCE AND SHIPPED THE WRONG
  NUMBER.** The first measurement bisected EIGHT gates, happened to draw mostly document gates,
  and reported the population as TWO. The number was 24 at FH, and it was only found because the save
  went missing a second time after a re-run of seven targets that the "two" did not include.
  **Derive the candidate population from the source, then measure every member of it.**
- **THAT WAS TAKEN AT BATCH FI AND THE RULE ABOVE IS DISCHARGED: A GATE NO LONGER OWNS THE
  PLAYER'S SAVE, BECAUSE IT CANNOT REACH IT.** `Run.SAVE_PATH` stays a `const` and stays the
  player's file; the four file operations moved onto `Run.save_path`, a var, which `_init()`
  points at the harness path for any non-player process. **THE BACKUP WAS THE WRONG SHAPE EVEN
  WHERE IT WORKED**, and not only because it has to be remembered: the restore is
  `FileAccess.open(REAL_SAVE, WRITE)` followed by `store_buffer`, and the open TRUNCATES — so a
  process that died between those two calls left the player's save at zero bytes. Forty-one files
  carried that pair and none of them survives.
- **AND THE BACKUP MUST BE A FILE ON DISK, NOT A MEMBER.** `check_fh`'s first draft held the bytes
  in a member and restored them at the end of `_initialize`. Three `SCRIPT ERROR`s while the file
  was being written aborted the coroutine, so the restore never ran — and by then the drive's own
  end boss had already called `Run.clear_save()`. **The run save was destroyed and every
  subsequent run printed `none — nothing to protect`, which is a clean-looking line for a file
  that is gone.** A backup written before the first byte moves survives the abort; FH's gate then
  RECOVERED from it at the top of the next run and deleted it only after a successful restore, so
  it could never resurrect a save the player deleted themselves between two clean runs. Since FI
  `check_fh` backs nothing up: it holds the bytes in `_save_backup` only to compare them.
- **THE CONTROL IS TWO-ARMED AND THE SECOND ARM IS A KILL.** Arm one is HEAD's shape, which is
  what lost the save. Arm two: `kill -9` the gate the moment the save disappears, then run it
  again — **62,360 B recovered, byte-identical.**
- **AND A GUARDED RESTORE ARM MAKES THE CHECK COUNT DEPEND ON THE MACHINE.** Writing the
  byte-equality arm as `if _had_save: ok(...)` read **160 on a machine with no run in progress and
  161 on one with a save** — a baseline row that reds for a reason that has nothing to do with the
  tree. Both arms run unconditionally; the emptiness is inside the predicate.

## STANDING RULE — AN END-STATE CENSUS CANNOT SEE WHAT A TARGET PUTS BACK (Batch FI §1)
> **FH RAN EVERY CANDIDATE ALONE AGAINST A FRESH SAVE AND CHECKED THE FILE AFTERWARDS. THAT IS A
> SOUND METHOD AND IT UNDER-REPORTED THE POPULATION BY 42.** 24 targets ended with the save gone;
> **67 destroyed it during the run**, and 43 of those put it back before exiting, so the file the
> census looked at was byte-identical and the target read as harmless. A target that damages and
> repairs is still a target that damages — it just needs the repair to run.

- **MEASURE THE ACT, NOT THE RESIDUE.** FI re-derived the same population by printing from inside
  `Run`'s four save functions and reading the calls, which sees the 42 an end-state check cannot.
  The two readings agree exactly where they can: 24 never-restore + 1 restore-then-destroy-again
  = the 25 that end absent, and the 43 restorers were derived independently from the source.
- **AND THE CANDIDATE PREDICATE IS PART OF THE POPULATION.** FH derived its candidates as *"reaches
  a spawn or sets `sim_run`"* — 80 of 98 — which is where `test_batch_ah` escaped: it calls
  `run.new_run()`, that calls `clear_save()`, and it neither spawns nor sets `sim_run`. It destroyed
  the player's save until FI's redirect, restores nothing, and was never in the 80. **FH's own lesson was "derive the candidates
  from the source, then measure every member"; the correction is that the DERIVATION is the step
  that fails silently.** FI censused all 98 and derived nothing.
- **A PROTECTION SCOPED TO A SECTION IS NOT A PROTECTION**, and `check_ct` is the case: its §2
  restored the save and asserted the restore had worked — an arm that PASSED — while its §3 spawned
  a battle that destroyed it afterwards. It was the only file in the tree that both restored and
  ended absent, and its passing arm is what made that invisible for the whole time it was true.

## STANDING RULE — THE PIN MANIFEST BINDS A HOLDER OFF `var x :=`, NEVER OFF `var x: String =` (Batch FH §2)
> **`build_pin_manifest.py` binds a holder from `var\s+(\w+)\s*:?=`.** An explicitly typed
> declaration — `var src: String = FileAccess.get_file_as_string("res://scripts/battle.gd")` —
> does not match, so **every literal a gate pins into that file is invisible to the manifest and
> therefore to `check_ed`.** Measured: `check_fh` contributed **zero** pins with typed holders and
> **five** with inferred ones, and the manifest went 1412 → 1417.

- **THIS IS NOT A STYLE PREFERENCE AND IT BITES THE NEW GATES HARDEST.** A drive gate reads screens
  through `Node.get()` and `Node.call()`, whose returns are Variant, so its author reaches for
  explicit types everywhere — and then writes the one declaration that matters in the same style.
  **The holder declaration is the exception: it is always a `String`, so `:=` always infers.**
- **THE TELL IS `--check` SAYING `current`.** A manifest that cannot see a gate's pins is a
  manifest with nothing to add, so the regeneration is a no-op and reports success. **Grep the
  regenerated manifest for the gate's own filename before believing it.**
- **AND THE SAME HOLE HAS A SECOND MOUTH: A PATH HELD IN A `const`.** The binding needs a literal
  `"res://…"` **inside the `var` statement**, so `const DOC := "res://docs/master.html"` followed
  by `var doc := FileAccess.get_file_as_string(DOC)` binds nothing either — and a needle written as
  a named constant (`doc.contains(S7_OPEN)`) is not a literal at the call site, so even with the holder bound it
  is recorded only as a `non-literal` pin with no needle (residency `runtime`), which `check_ed` cannot verify. **Measured at FS: `check_fr` contributes 4 pins and NONE
  of them is into `ways-of-working.md`, the file it exists to read; `check_fs` contributes ZERO.**
  Two gates, and the manifest is blind to what both of them assert about a document.
  **THIS IS NOT AN ARGUMENT FOR INLINING THE PATH.** Named constants are how a gate says the same
  boundary twice without a second copy, and the sweep that actually protects a document edit is the
  reader-pool needle sweep, not the manifest. **It is an argument for knowing which instrument you
  are trusting**: `check_ed` is a ratchet on the pins it can SEE, and its clean reading over a new
  document gate means nothing at all.
- **A COVERAGE LOSS IS INVISIBLE TO THE INSTRUMENT THAT MEASURES COVERAGE, SO THE COUNT IS A FLOOR (IU §6, the
  designer's).** `check_ed` re-resolves the pins the manifest holds and cannot ask about a pin it stopped holding: IT's
  fell 1,924 → 1,881 with nothing watching. So `build_pin_manifest.py` records the count it wrote as the manifest's
  `floor`; a rise re-records it and needs nothing, and **a fall keeps the floor and reds `check_iu` §6 until the batch
  regenerates with `--fall "<code>: <why>"`**, which writes the fall into the manifest's `falls`, its batch and its
  reason beside it. **And the discipline under it: a new helper that holds a needle is taught to the builder in the
  batch that writes the helper** — `check_iu` passes every file it reads as a `res://` path written at the call, so
  each holder binds where it is declared.

## STANDING RULE — A TARGET CUT OFF BY A FRAME BUDGET IS INDISTINGUISHABLE FROM ONE THAT PRINTS NO VERDICT (Batch FR §5a, closed at Batch FS §1)
> **`--quit-after N` IS FRAMES, NOT SECONDS.** FR ran a doc pre-check with `--quit-after 900` as a
> hang guard and three gates — `check_cs`, `check_dk`, `check_dm` — printed no summary line at all.
> The reading was very nearly recorded as *"these three report no readable count"*, which is a REAL
> property of seven targets in this battery. **They were being cut off mid-run**, and the two
> outcomes produce byte-identical evidence: both exit **0**, both print a short log, and neither
> says which happened.

- **THE EXIT CODE IS NOT THE TELL AND WAS MEASURED RATHER THAN ASSUMED.** FS ran `check_cs` under a
  30-frame budget and with none: **exit 0 both times.** The truncated run's log is six lines of
  ordinary progress output. This is the same reason the project's parse floor greps stderr rather
  than reading a tally — **a Godot target that dies part-way still exits clean.**
- **THE BUDGET WAS THREE TO EIGHT TIMES TOO SMALL AND NOBODY COULD HAVE GUESSED THAT EITHER.**
  Bisected at FS to ±14 frames: `check_cs` completes at **1518**, `check_dk` at **3614**,
  `check_dm` at **7115**. A budget chosen for one fixture-driven gate is not a budget for another,
  because what a gate spends is `await process_frame` calls and those scale with what it drives.
  **A shared frame literal is the defect; a per-target budget beside the target is the fix.**
- **THE MECHANISM IS A COMPLETION MARKER, AND THE PROJECT ALREADY HAD ONE.** `baselines.json` has
  carried an `expect` string per row since DE — a line only a COMPLETE run prints — and it was set
  on exactly ONE of the seven rows that report no check count. It is on all seven now,
  `check_de` §1 asserts each, and **`check_de` §2 refuses a `checks: null` row that carries no
  marker**, so a future no-count target cannot join the table silently. `run_battery.sh` reads the
  same markers live and prints `*** NO VERDICT — INCOMPLETE ***` with the frame budget named,
  instead of `checks=?` for both cases.
- **A COUNT IS ITS OWN MARKER; A REPORT IS NOT.** Every counting target in this battery prints its
  tally in its FINAL summary, so a count present means the target reached its end — except `check_de`, which
  prints a count-shaped line per row before its own. The rule
  therefore only binds the targets that print no count — which is exactly the population an absent
  verdict says nothing about. Two of the seven printed no terminal line at all
  (`check_cl_width`, `check_map`) and were given one.
- **AND THE POPULATION IS ON THE RECORD RATHER THAN INFERRED.** The seven that print no check
  count by design are `check_cl_resolver`, `check_cl_width`, `check_cm`, `check_cn`, `check_flow`,
  `check_map` and `check_map_screen`. Four of them print `NAME: N failures`, `check_map_screen` prints `check_map_screen: OK`, and two are pure reports.
  **The list is written twice**: `run_battery.sh` names it for the live report (`NO_COUNT`) and
  `baselines.json` holds it as its `checks: null` rows, which `check_de` reads; `check_de` §2 holds the rows to
  the logs, and nothing holds `NO_COUNT` to the rows.
- **AND GATES READ A FILE WHOSE LAST LINES ARE WRITTEN AFTER THE VERIFICATION RUN, WHICH IS AN
  OBLIGATION AND NOT A DEFECT.** FS §2 put `docs/state.md` into `check_es` §4(2b)'s swept
  population, because that is where FR's third stale copy of the core-kit figure was standing.
  **`check_es` was the first gate to read that file's CONTENT and it is not the only one**:
  `check_hp` §5 reads it for a ruling recorded there, `check_hx` §2 reads its header for the
  archive's name, and `check_fg` §4 reads its preamble for its own ceiling (HY §3). **The readers are
  found by a census of `res://` reads, never from this list**
  (HX §2d). `check_fr` §4 asserts only that its conflict table names the file. Two things
  follow and both are load-bearing:
  · **THE ARMS ARE A FIXED TEN, ONE PER DOCUMENT AND NEVER ONE PER FIGURE.** A check count that
    rose and fell with how often `state.md` happened to state the claim would move in the batch
    AFTER the one that caused it, and no baseline can hold a number like that.
  · **A BATCH THAT REWRITES `docs/state.md` OWES EVERY READER OF IT A RE-RUN AGAINST THE SHIPPED
    TREE**, and owes the reading in its report. Only the lines that record the run are written
    after it (*WRITE THE DOCUMENTS BEFORE THE VERIFICATION RUN*, below), and without that re-run
    every batch would ship lines of `state.md` nothing had read.
- **THE PROOF IS THE PART THAT TRANSFERS.** A fix that makes the two distinguishable in theory and
  not in the battery's own output is not a fix. FS armed it four ways: a real gate truncated at 30
  frames (reported as INCOMPLETE, with the budget named), **the same gate with the budget removed**
  (104 checks / 0 failures), the new marker stripped from a completed log (`check_de` reds), and an
  `expect` field removed from a row (the §2 ratchet reds). **The second arm is the one that matters
  — the first alone only proves the message can be printed.**

## STANDING RULE — A BATCH CLEARS THE PREVIOUS BATCH'S ISOLATED COPIES WHEN IT FINISHES (Batch HO §5, ruled by the designer)
> **A batch clears the PREVIOUS batch's isolated copies when it finishes. One batch's worth stays for
> forensics, which is what they are for; everything older goes.**

- **WHAT AN ISOLATED COPY IS, AND WHY IT LEAVES SOMETHING BEHIND.** A control, a probe, a recon and a pre-pass each
  run in a copy of the tree outside the repository, and **each copy renames `config/name` in its `project.godot`
  before it runs**: Godot keys `user://` on that name, so a copy that kept it would read and write the player's own
  folder, and two copies that shared one would clobber each other's scratch files. The price is one folder a copy
  under Godot's `app_userdata`, named for the copy, that nothing removes — and the pile only grows unless a batch
  takes the last one's away.
- **THE BATCH'S OWN STAY, AND ARE NAMED SO THE NEXT BATCH CAN FIND THEM**: every copy is named *"Dawn of Decay XX …"*
  for its batch's letters, and the report counts them. **The next batch clears exactly those** — by that prefix, never
  by age and never the live game's folder, *"Dawn of Decay"*, which carries no suffix.
- **CLEARED MEANS MOVED TO THE TRASH, SO IT CAN BE UNDONE, AND THE REPORT SAYS THE COUNT BEFORE AND AFTER AND WHAT
  MOVED.** Emptying the Trash is the designer's.
- **IF THE SESSION REFUSES THE MOVE, THE BATCH SAYS SO AND DOES NOT PURSUE IT ANOTHER WAY** — it reports the count and
  leaves the clearing to the designer. HN's move of four hundred and sixty was refused; HO's of HN's eighteen was not.
- **`../save-backups/` IS NEVER TOUCHED BY IT.** A batch adds its own backup there and removes nothing.
- **THE MOVE IS RETIRED FROM THE BRIEF (IB §4, the designer's): A BATCH NO LONGER ATTEMPTS IT.** It was refused at HN
  and again at IA, and each refusal cost a section to report. **The clearing step is a report and a command**: the count
  and the disk of every spent batch's folders, and ONE command clearing every spent prefix at once, which the designer
  runs when he likes. The batch names its own folders and leaves them; the live *"Dawn of Decay"* folder and the backups
  stay untouched. The naming, the batch's own staying and the backups above stand.

## STANDING RULE — A GUARD ON A KEY A SAVE BRINGS IN IS PROVED BY TWO ARMS (Batch IQ §4, ruled by the designer)
> **A guard on a key that comes off a save is driven both ways: one arm reds on the UNGUARDED read, and one reds if the
> guard swallows a key the CODE chose.** A guard that drops every unknown key passes the first arm and hides every typo in
> a table the code indexes — the very defect a loud failure exists to show.

- **THE CASE IS THE OFFER's.** `check_iq` §4 writes a save frozen on the offer screen naming the deck's removed ids, loads
  it through the real door and opens the real screen: one stale option is dropped and two cards are drawn, three stale and
  the screen deals a fresh offer, none and it loads as it was saved — and the load spends no die. Its second arm hands the
  session's own offer an id the deck does not hold and asserts nothing filters it before the screen, which reads the deck
  straight. HEAD's code under the gate reads seventeen red (IQ's report, §4).
- **THE POPULATION IS EVERY READ OF SAVE DATA THROUGH A DATA TABLE, AND IT IS CENSUSED, NOT REMEMBERED.** IQ's census read
  167 such sites in the shipped game — the run save's fields, a member's keys, the profile and the relic ledger — and found
  133 guarded and 34 not: 22 that would crash on a save naming something gone, 9 that would show, pay or count something
  false (one of them a screen with no way out) and 3 harmless. The crashers and the strand are guarded where the save is
  read and driven in `check_iq` §4b, each against HEAD's code too; the rest are listed in IQ's report with why each does
  not crash. **A field a batch adds to a save adds its reads to that population, in the same batch.**
- **AND A RENAME MAP's TWO ARMS ARE THE SAME TWO (IR §2).** `check_ir` §2 writes a save carrying every renamed card's old
  name in every place a save holds a card's name, loads it through the real door and asserts each is read by today's — on
  HEAD's code every one stays old; and a save naming a card that never was loads with that name as it was saved and on the
  load's error line, translated by nothing and dropped by nothing. **A map that translated an unknown name would pass the
  first arm and hide every typo**, which is this block's reason one table along.

## STANDING RULE — A SCRATCH COPY ASSERTS ITS OWN PROJECT NAME BEFORE IT LAUNCHES ANYTHING (Batch IQ §7, ruled by the designer)
> **A SCRATCH COPY THAT RESTORES ITS TRACKED FILES RESTORES ITS PROJECT NAME, AND A PROJECT NAME IS WHICH USER-DATA FOLDER IT
> WRITES TO.** Every scratch copy asserts its own project name before it launches anything, and a copy whose name is the live
> one does not run.

- **THE CASE IS IP's THREE TRACE COPIES.** Each put HEAD's tracked files back with `git checkout HEAD -- .`, and `project.godot`
  is a tracked file: its live name came back with the rest, so their first trace runs executed in the player's own folder, two at once.
  Nothing was lost — the player's files were md5-identical when it was found, each gate restoring what it found — and it was
  found only by reading failures neither tree had (`docs/reports/IP.md` §9). **The rename the block above describes is made once,
  when a copy is made, and anything that rewrites the copy's tracked files can undo it** — a checkout, an rsync, a restore —
  with nothing to say so.
- **THE ASSERTION IS THE DRIVER's, NOT A HABIT: `lane.sh`, AT THE REPOSITORY's ROOT.** `check` reads the copy's `config/name`
  and the live name — `config/name` in HEAD's committed `project.godot`, never a typed string — and refuses, exit 1 and one
  line saying why, a copy named as the live project, a copy that names none, and the repository itself (which runs as the
  live project on purpose, through `./run_battery.sh`). `make` clones a copy, renames it and checks it; `godot` and `battery`
  launch nothing until the check passes. **Run the repository's own copy of the script**: it takes the directory it lives in
  for the repository, so a lane's copy would take the lane for it.
- **WHAT IT COSTS, MEASURED AT IQ**: one call a launch, about twenty milliseconds (`git show` and two `sed` reads), and the
  batch's own tooling launches through it — a probe, a trace, a control and a recon each start with the check.
- **IT IS HELD BY A DRIVE**: `check_iq` §7 runs the driver every battery on made-up copies — named as the live project
  (refused, and its `godot` door refuses too), named as their own (runs), the repository (refused), unnamed (refused).
- **A RULE WITH NO AFFORDANCE FOR A THING A BATCH NEEDS GETS BROKEN. BUILD THE AFFORDANCE, NOT THE EXCEPTION (IU §7,
  the designer's).** IT needed to ask whether a cross-class `const` parses in isolation, the driver could not launch a
  project holding no file of the game's, and IT ran Godot directly — the first new user folder in thirteen batches.
  **`./lane.sh probe <dir> <name> [<file>...]` makes a BARE PROBE**: a scratch project holding no file of the game's (one
  that lives in the repository is refused, and so is a copy of a tracked one, by content), named `DoD probe <name>` so its
  folder falls inside the one clearing command's last pattern by convention, and recorded in its `.lane`; `godot` runs it
  like any lane. **The rule's own words stay as they are**: every launch goes through the driver. `./lane.sh spent`
  prints the clearing command off the driver's one pattern list, and `./lane.sh strays` lists the folders no pattern
  holds — `check_iu` §7 drives the probe's three answers and reds on a stray nobody named.
- **ONE PROCESS A LANE, AND A LANE IN USE HANDS OUT ANOTHER — A LOCK IN THE DRIVER, NOT A RULE (IW §0.2, the designer's).**
  Two Godot processes in one lane share its `user://`, and a gate that writes the harness save races the other: IV's
  `check_ho` read 179 / 2 beside three gates launched into one lane, 179 / 1 beside one and 179 / 0 alone — a red that was
  not a defect, and it cost a diagnosis. A rule saying *one gate a lane* would be the IU §7 shape again, because running a
  batch's subset gates in parallel is the useful thing every batch does. So `godot` and `battery` ask whether a Godot already
  runs in the lane — its `--path`, resolved against the process's own directory, is the lane (`lane.sh busy` prints the pids)
  — and if one does, they refuse that lane, naming it and the pid, and run in another: the first idle lane beside it
  numbered after it, else a fresh clone of it named after it.
  **A REFUSAL WITH NO WAY FORWARD IS A RULE WEARING A LOCK's CLOTHES.** `check_iw` §0.2 drives it every battery: an idle
  lane runs the launch in place, and a busy one is refused by name and pid while the launch runs in the lane handed out.
- **WHAT IT CANNOT SEE**: a lane launched by hand, around the driver. The rule is that the driver is the one way a lane runs.

## STANDING RULE — A CLOSE THAT IS GATED ON ITS OWN INSTRUMENT CAN DEADLOCK, AND A BATCH IS NOT DONE UNTIL ITS CLOSE HAS RUN (Batch IR §0.8, ruled by the designer)
> **The close — the player's files read against their backup, the frozen tree against its hashes — is a batch's last
> step, and a batch whose verification is complete is not done until it has run. THE REPORT CARRIES THE CLOSE's OWN
> TIMESTAMP**, so a close that did not run shows in the report rather than in a silence.

- **THE CASE IS IQ's LAUNCHER.** Its last `wait` also waited on its own `ps` logger, which stops only when the step after that
  `wait` tells it to: the batteries finished at 23:37 and the script sat, its closing checks unrun, for three days. The
  verification was complete and the batch was not, and nothing in the tree could say so (`docs/reports/IQ.md` §9).
- **A LAUNCHER WAITS ON THE JOBS THAT END BY THEMSELVES, BY THEIR PIDS — NEVER A BARE `wait`** — or stops its watcher before the
  step that waits. A watcher a batch starts is stopped by the batch.
- **IT STANDS BESIDE THE LANE RULE ABOVE**, and for the same reason: both are about a batch's own tooling and the player's
  folder. The lane driver refuses a copy that would write it; this refuses to call a batch done before the step that reads it.

## STANDING RULE — AN INSTRUMENT PUTS A RUNE DOWN THROUGH `Run.hold_rune`, AND A SCOPE WALK NAMES EVERY BAND (Batch HO §1)
> **A gate or a suite that needs a rune held that it did not NAME — a rolled one, a granted one, a bought one — hands
> it to `Run.hold_rune`, the door every taken rune is put down at. It never appends one to `member["runes"]`. And a
> walk that branches on a rune's scope names every band the game has and reds on one it does not know.**

**THE FIRST RUNES OF A THIRD SCOPE TURNED OVER ARMS ACROSS THE RUNE INSTRUMENTS, AND MOST OF THEM NEVER WENT RED.** A
census of every gate and suite against the two crest runes (`docs/reports/HO.md`, the census) found the shapes below.
The reds were the cheap ones; the rest went on passing while asking nothing, or asking it of a state no run reaches.

- **A ROLLED RUNE WRITTEN ONTO A HERO'S LIST BY HAND CAN BE A STATE THE GAME CANNOT MAKE.** `hold_rune` decides by
  kind: a class rune is worn or held unworn by the hero of its class, a core rune taken from a cache waits unworn on
  its hero, a crest rune fills the crest or waits in the bag (HR §1 split the holdings; HK had every unworn kind bagged).
  An arm that appended whatever a roll returned seated a crest rune in a hero's slot, proved its exclusion by the pouch
  where the game proves it by `Run.party_rune_names`, and counted a floor two higher than its reading. **A fixture that
  seats a rune it NAMED on a hero who can wear it — `suite_fixture.gd`'s `runes` option, `gate_fixture.gd`'s `party` override, a reset to an empty list, a save's
  fossil — builds a state the game can make or a save can hold, and is not what this rule reaches**: most of the rune
  instruments do, `check_ho` among them.
- **AN ARM THAT PRESSES THE FIRST OFFER ASKS WHAT KIND IT PRESSED.** `offers[0]`, `live[0]` and a cache's first
  candidate are a draw. An arm that goes on to look for the rune on the hero who was offered it is a coin-flip the day
  a rune can land anywhere else — `check_fh` §3 had been one since HL §1 sent core runes to the bag, and its seed had
  happened not to draw one. **Look for the rune where its kind lands, or buy one of the kind the arm is about.**
- **A TABLE INDEXED BY `Runes.scope_band` HAS A KEY FOR EVERY BAND, AND A LOCAL COPY OF `_scope_ok` HAS A CASE FOR
  EVERY SCOPE.** One such table threw on the third band and took five arms down with it, unseen behind the throw; two
  walks skipped the new entries in silence. A walk that `continue`s past a scope it does not recognise has
  stopped asking: collect the unknown ones and assert there are none.
- **A BUTTON IS LOCATED BY WHAT THE SCREEN PRINTS, WHICH MAY BE MORE THAN A NAME.** A crest rune's cache button reads
  `<name>  (for the crest)`; a locator matching whole labels against rune names read it as no button, and the two
  absence arms behind it could not have seen one. **Count what the locator found against what the screen was handed.**
- **A COUNT OVER A SCOPE IS TAKEN BY ID WHEN A FIXTURE SHARES THE SCOPE.** `check_hk` §4c counted crest offers on the
  counter and read two — the fixture pair — only because the step before it had put the file's own two in the bag.
- **A FLOOR ON WHAT A CLASS IS OFFERED COUNTS THE CLASS'S OWN RUNES.** A rune every hero is offered rides every offer,
  so a floor on the offer's size sits above its reading by that many and a class can lose as many of its own unseen.
- **AND TWO GATES THAT WRITE A SAVE ARE NEVER RUN AT ONCE IN ONE COPY.** A copy has one `user://`; a whole-run gate
  beside a save gate handed the second two reds that were the first's file. One lane a copy, or one copy a lane.

## STANDING RULE — A FIXTURE THAT DRIVES A CONDITION ON WHO STANDS WRITES A FIELD THE LIVE DOOR CARRIES (Batch HP §1)
> **A gate or a suite whose fixture payload carries a key the battle reads as the fight runs — `heroes_include_class`,
> `heroes_lack_class`, `heroes_class_count`, `heroes_hold_core` (since HQ §1), `heroes_all_standing` — writes a field
> `Talents.LIVE_FIELDS` holds, and reads the heroes once the spawn has finished. On a consumed field the payload is
> refused and pays nothing, whatever the party, so an arm built that way reads "paid on 0" for both parties it compares.**

- **HL §6, HN §3 AND HO §2–§3 DROVE EVERY KEY WITH A FIXTURE CREST OF +9 MAXIMUM HEALTH.** Maximum health builds the
  health bar at the spawn, so since HP a live key on it is refused where the table loads and wherever a payload is
  applied — the arm's red reads exactly like a key that reads nothing. **A condition read once, as the fight opens
  (a node or a card, and no key on who stands — every one of those is live since HQ §1), still carries a consumed
  field**, because the spawn stamps it. A fixture that picks its field with `Talents.is_live` (`check_hl` §6) moved
  with the ruling; one that named `heroes_hold_core` as the read-once case (`check_hp` §1c, §1f) was re-pointed.
- **A LIVE PAYLOAD IS WRITTEN LAST.** `battle._open_live_payloads` runs at the end of the spawn, after the fallen are
  laid down; a gate reads the unit after the frames it waits, never the config, and never before the opening read.
- **A GATE THAT ENTERS A SECOND BATTLE HAS FREED THE FIRST.** Read every figure a battle is asked for before the next is
  entered; a scene read afterwards is a freed object, and the arm throws rather than reds.
- **A CYCLE'S RETURN IS ASSERTED WITH `==`, NEVER `is_equal_approx`.** The door recomputes a field so the figure comes
  back bit for bit; an approximate comparison passes the subtraction the door was built to avoid (`check_hp` §1d prints
  the subtraction's figure beside the base, so the arm's own control is on the line).
- **A REFUSED PAYLOAD `push_error`s AT EVERY APPLICATION.** A log carrying *A rune payload is refused* beside a green
  count is a fixture built on a consumed field, and is read as that before it is read as noise.

## STANDING RULE — A TALLY NAMED FOR A DOOR ROLLS THROUGH THAT DOOR (Batch HQ §3)
> **A column a gate prints under a surface's name — *Peddler*, *cache*, *bargain* — calls the function that surface
> calls, and the batch that gives a surface a door of its own re-points every such column in the same batch.** A
> column left on the shared door goes on asserting the gating, which holds through either door, and prints the wrong
> door's figures — so nothing reds, and every figure a report quotes from it describes a roll no player meets.

- **THE WORKED EXAMPLE STOOD FROM HL TO HP, FOUR BATCHES.** HL §1 gave the counter `Run.peddler_rune` — the shared roll less every
  core rune — and `check_he` §1's and `check_hf` §3's *Peddler* columns kept tallying `Run.generate_rune`, the cache's
  door, until HQ. HP found it with a stub arm while attributing a move, never by a red. **Re-pointed, 22 of the 23 Peddler figures that are not a
  withheld zero moved and no cache or bargain figure did**: the counter's draw is flat over the pool less its core runes, so each rune's expected count
  rises from 400 / pool to 400 / (pool − core), and the laid seed lands elsewhere (`docs/reports/HQ.md` §3).
- **THE RE-POINT ASSERTS WHAT ONLY THE NAMED DOOR DOES**, or it is a rename. Both columns now hold the counter to
  stocking no core rune while the cache beside it, on the same hero and the same seed, offers some — so a column that
  drifted back onto the shared door reds, where a re-pointed call alone would read the same either way.
- **AND A WALK THAT COUNTS WHAT IT TOOK THROUGH A DOOR ASKS NOTHING OF IT — ITS MESSAGE SAYS SO.** `test_batch_ak`'s
  whole-pool walk counted every payload *touched* under a ctx with no party, where a condition on who stands reads
  false, and called that *the pool still applies*. HQ narrowed the words to what the walk proves — the shared
  applicator takes every payload without a throw — and named the gates that ask what a payload pays. **A count that
  cannot fail is a population line, and is labelled as one.**

## STANDING RULE — A TIMED SCREEN ELEMENT IS READ AT TIME SCALE ONE (Batch HR §2)
> **`Gate.frames` runs the engine at a hundredfold time scale, so anything that fades on a timer — the map's toast
> fades in 1.9 s of game time — is gone two frames after it appears. A gate that reads a toast, or any tweened or
> timed element, steps the frames it reads across at `Engine.time_scale = 1.0`.**

`check_hr` §2's toast arms read red on a toast the map had drawn: the scene change after the victory card's Continue
was awaited through `Gate.frames`, and by the read the toast had faded and freed itself. **It looked exactly like a
missing toast.** The arm steps four frames at scale one (`check_hr._arrive`) and reads it there; everything else in
the drive keeps the fast frames.

## STANDING RULE — AN ARM THAT READS WHAT THE DICE DEALT IS A COIN FLIP THE NEXT BATCH CAN LOSE (Batch HR §6)
> **An arm whose answer depends on what a seeded draw happened to deal — which offer a shop put first, which hero landed
> the opening kill — passes on the dice it was written against and nothing else. A batch that moves the dice (a
> generator, a new roll, one more entry in a pool) flips it. Attribute the move with a stub arm, then CONSTRUCT the state
> the arm asks about; never re-seed to a lucky draw or raise a frame cap to wait for one.**

- **HR MET THREE AT ONCE, ALL GREEN FOR BATCHES.** HR §3's shop gate changed the board a fresh run is dealt, and every
  fixture that starts a run deals one from the same dice. `check_go` §12's Reaver is paid only for its holder's own
  kill, and its fragile foe died once, to the opening volley — the Warrior's under HEAD's dice, the Cleric's under HR's,
  and in 6000 frames never again. `check_fh` §3 bought the Peddler's first offer and asked the bag for it: a crest rune
  passed, a class rune failed. `check_fh` §9b had been one since HP added crest runes to the pool. **And HR wrote a fourth
  into its own new gate**: `check_hr` §1d's event verb granted whatever rune the dice drew, and a control that moved
  nothing but the dice (the shop gate at twelve) drew a crest rune into the bag and read it red. Its crest runes are
  held first now, so the grant is a hero's.
- **ATTRIBUTE BY STUBBING THE DICE-MOVER, NOT BY READING THE DIFF.** With the gate set to zero nodes, HEAD's `check_go`
  read HEAD's stretch to the frame and `check_gp`'s ok() trace read HEAD's message for message, in order — so the move
  was the dice and nothing else the batch changed. A green gate's count can move the same way (`check_gp` 474 → 469):
  that row moves with the trace as its reason, and is not a defect.
- **CONSTRUCT, THEN CONTROL.** `check_go`'s fragile foe now stands below half health, the lowest share on the board, so
  every bot's strike goes to it and each hero's kill comes round; `check_fh` buys a class rune through that row's own
  Buy whenever the counter holds one.
  **The repair is proved by breaking what the arm reads** — the Reaver's read cut, both of its stretches still read
  silent — because a constructed state that passes whatever the game does has stopped asking its question.

## STANDING RULE — A STRIKE A/B COMPARES ONE KIND OF BODY (Batch HS §2c)
> **An arm that compares the damage of one strike into two bodies to read ONE term — a breadth multiplier, a burning-
> target bonus — must strike two bodies of the SAME kind, the same seed into each. A body's armor, resistances and
> health are terms of the same product, and across kinds they can cancel the term the arm is reading — or fake it.**

- **`check_hs` §2c's FIRST DRAFT READ 19, 19 AND 19** for the Survivalist's Quick Shot into a ruptured Raider, its
  unmerged twin and a lone-Burn Archer: the Archer's armor (0.10 against the Raider's 0.15) bought back almost exactly the
  8% the Trapper's breadth term paid less, and the three read alike. It failed loud, so it was caught; **pointed the other
  way the same slip passes** — two terms that should differ read equal and the arm asserts nothing. The repair strikes the
  ruptured Raider, its twin Raider, and the first Raider again carrying a lone Burn: 19, 19, 17.
- **AND A TERM SHARED WITH THE FIELD MOVES WITH THE FIELD.** Pyroblast's burning-target bonus rides an Overburn holder's
  multiplier, which counts every burn-turn on the field, so clearing a body between strikes moves both. The arm reads the
  bonus's own log line beside the damage, so the term is named rather than inferred from a difference.

## STANDING RULE — WRITE THE DOCUMENTS BEFORE THE VERIFICATION RUN (Batch HX §3)

> **Every document a target reads is written before the run that certifies the tree** — `CLAUDE.md`, the two references,
> `docs/master.html`, the changelog, the design notes and `docs/state.md`'s claims, edited, swept and frozen first, so the
> run reads them as they will ship. **What is written after it is the batch report, which nothing opens, and the lines of
> `docs/state.md` that record the run** — and those are proved by re-running every target that reads the file, never assumed.

- **A DOCUMENT EDITED AFTER THE RUN IS A TREE THE RUN DID NOT READ.** Targets assert against `CLAUDE.md`'s,
  `docs/master.html`'s and the changelog's text, `check_fg` measures the changelog against its bar, and `docs/state.md` has
  readers of its own: a late edit can break a pin or gain one, and either surfaces a battery later. **Find a file's readers
  by a census of `res://` reads, never from a note** — this file named one reader of `docs/state.md` for batches while two
  read it.
- **A LATE EDIT THAT CANNOT WAIT IS PROVED, NOT ASSUMED**: the literal sweep against the copy the run read, the readers of
  the edited file re-run, and the tree re-stamped against the run's freeze — or the run is taken again.
- **WHY IT IS A RULE AND NOT A LINE IN THE NEXT BRIEF (HX §3).** HV §3e counted it in 89 of 94 briefs and in no rule file.
  A rule in a file costs its bytes once; a line in every brief costs them every batch, and the brief that forgets it costs a
  battery.


**THE READERS ARE THE FLOOR AND THE RECON IS THE VARIABLE PART (JF §6, the designer's).** JE's 87-minute recon found two reds; its fresh reader found two unmet orders and eleven false claims in the batch's own report, and three of its readers cost about 1.3 million tokens between them. **~~The blocks' reader, the close-read, a reader on the new text before any pre-run, a positional reader and a fresh reader on the assembled report are not optional and not negotiable against time.~~** *Struck at JT §1 for every lane but A: each lane runs the readers its floor names (A BATCH RUNS THE FLOOR OF ITS LANE, below), and in Lane A all five stand and are not negotiable against time.* **If something must be dropped for time it is a recon, by the rule below, and never a reader.**

**A RECON IS OWED WHEN THE GAME's CODE OR DATA MOVES. A GATE's, AN INSTRUMENT's OR THE RUNNER's OWN CHANGE IS COVERED BY THE PRE-RUN THAT RUNS IT, PLUS THE STANDALONE `check_de` AND THE ACCEPTANCE (JF §6, the designer's, extended to instruments and the runner at JG §0.4; it replaces JE §7's wording, which said *code and gates* where JE did this).** *(Lane A's since JT §1, and Lane B's on the condition its floor names since JV §0; a Lane C batch that moves a gate or the runner replays the readers of what it moved and runs `check_de` standalone over their logs.)* *The test, the batch's reading at JF, confirmed at JG §0.4, the designer's: a diff of `scripts/` and `data/` against the recon's tree or HEAD; a comment moves no die, and a code line owes the recon.* **The acceptance reads the whole either way** *(in Lane A only where an edit lands after the pre-run, by the designer's ruling on JT's candidate; Lanes B and C run none since JT §1)*. *In Lane A the pre-run may be the recon itself, one whole run of the tree that lands, where that recon ran on the tree frozen under the pre-run's conditions and held every line (LF §6, LF's reading; the Lane A floor names the conditions).*

**THE POSITIONAL RE-RUN RE-DERIVES ALL 489 READS EVERY BATCH, THE MECHANICAL PASSES DOING WHAT THEY CAN (JF §6, the designer's; JE §7's cut is withdrawn).** *(Every Lane A batch since JT §1: Lanes B and C run no positional reads.)* The honest skip was 26 of 489, and the selecting tool's parse, wrong since IX at the latest, had hidden 65 of JE's 91 skips, 24 of them over files JE edited: a cut worth five per cent is not worth a derivation that was wrong that long. **A haystack the census writes as a population — *every check_ .gd*, *six scripts*, a runtime log — goes to a reader**: it names no file, so no diff can clear it.

**A TOOL THAT CLEARS A READ HAS A CONTROL OF ITS OWN (JF §6, the designer's order; the sentence is the batch's).** The positional pass *pos_seq.py* cleared reads at two batches with none. Its control's first run found a move it read as unmoved, a needle on another line of one hunk, and a limit it could not see, a fixed-width read pushed by lines that hold no needle. The first is repaired and the second narrowed to what the census's prose names (`docs/reports/JF-posseq.tsv`, the tool as JE left it beside the tool as it stands).

**AN ASSERTION WRITTEN TO PASS IS NOT A PREDICTION (JD §8, JE §0.6, the designer's).** Every drive has a prediction written as a file first, with a figure in it that could be wrong. **EVERY PREDICTION IS A FILE WRITTEN BEFORE ITS LAUNCH, AND A READ-OUT's TABLES ARE PREDICTED TOO (JF §6, the designer's).**

**EVERY WAIT READS THE RUNNER's DONE LINE AND CARRIES A TIME BOUND (JE §0.6, the designer's).** A watcher whose condition can match its own command line cannot exit, and one cost JD six hours, so a wait names the marker it reads and the bound it stops at, and says which of the two ended it. **A LANE's NAME COMES FROM `lane.sh`, NEVER FROM A REPORT's PROSE (JE §6)**: a report drops the project's prefix, and eight folders at JD are what that costs.

## STANDING RULE — READ THE ROWS OF `ps`, NEVER A `grep -c` (Batch HX §3)

> **Whether something is running is answered by reading the rows `ps` prints — the command, its parent, how long it has
> run — never by counting matching lines.** A count cannot tell the process from the shell that went looking for it.

- **A COUNT OVER `ps` COUNTS THE SEARCH TOO.** A command here runs inside a shell whose command line carries the whole
  script, so a word the script names is in a live process's arguments: the `[G]odot` trick keeps `grep` off its own pattern
  and does nothing about the wrapper, or about a sibling in the same pipeline that names the install path. And `pgrep -f`
  matches its own wait loop, which then waits on itself.
- **READ THE ROWS, MATCH THE EXECUTABLE, AND NAME EACH ROW** (`ps -axo pid,ppid,stat,etime,command`): the battery's runner,
  a target's Godot, a probe, a waiter — and **the designer's game, a Godot with no `--headless`**, which reds every
  player-file arm it runs beside (six gates at HT, seventeen at HV). Read them before a run and through it.
- **WHY IT IS A RULE AND NOT A LINE IN THE NEXT BRIEF (HX §3).** HV §3e counted it in 51 of 94 briefs and in no rule file.

## STANDING RULE — RE-VERIFYING A CENSUS ENTRY MEANS DIFFING WHAT FEEDS THE ARM, NOT THE ARM'S OWN LINE (Batch HG §1b)
> **A census hands the next batch a file and a line. Both can still be exact while the entry is already
> repaired**, because a repair often lands in the lines ABOVE the assertion and never touches it.

**HG RE-DERIVED HA's 110 STALE ARMS AND A LINE CHECK WOULD HAVE COUNTED SEVENTY-ONE.** `check_fk` §5's
`ok(unreachable.is_empty(), …)` is byte-identical to the day HA read it; **HC §1 re-pointed the four lines that
build `reach`** from the lineage's own shelf to `Classes.draft_pool(cls)`, wrote the reason into the comment above
it, and left the assertion alone. The arm was done and the census would have said it was outstanding.

- **MAP THE ENTRY FORWARD, THEN DIFF ITS ENCLOSING FUNCTION WITH COMMENTS STRIPPED.** HG did both: 71 of 110 arms
  were textually unchanged, and **29 of those 71 sat in a function whose code had moved**. Twenty-eight of the
  moves were a neighbour's repair landing beside the arm; one was the arm's own.
- **THE COMMENT ABOVE AN ARM IS WHERE A RE-POINT IS RECORDED, so it is evidence and not decoration.** Every repair
  in this project writes its reason there (`docs/instrument-rules.md`), which is what makes this check cheap.
- **THIS IS EU's READ-SITE RULE POINTED THE OTHER WAY.** *The read site is the line, not the function* is about
  where a claim is PAID; this is about where a repair LANDS. A census entry needs both readings.

## STANDING RULE — A SUPERSESSION IS A CLAIM, AND IT IS DRIVEN LIKE ONE (Batch HG §2a)
> **Retiring an instrument because another one "asks it better" is a statement about the game's instruments, and
> it can simply be false. Inject the defect the retired arm guards and READ THE NAMED CHECK.**

**HG RAN EIGHT SUCH CONTROLS AND THREE REFUTED THE RULING IT HAD WRITTEN.**

- **`check_gp` read ZERO failures** with a lineage-gated card sitting in a class-wide shelf, because the gate
  withholds the card at the OFFER door whichever shelf it sits on — so nothing the gate drives breaks, and the arm
  proposed for retirement was the only one asking.
- **`check_gs` §1 caught one leaked enabler and was SILENT ON THE OTHER**, because the Sharpshooter's enabler is
  the Hunter's class basic and §0 exempts it by name. **Retiring all three siblings would have lost that case
  silently**; one is kept.
- **AND THE NAMED SUPERSEDER WAS WRONG FOR AN ENTIRE FAMILY OF EIGHT.** `check_gs` counts homes for the thirty
  RETURNING cards; the eight arms guard authored draft cards, which are not in that population.

**SO THE CONTROL IS TWO-ARMED IN THE USUAL WAY AND THE ARMS ARE NAMED:** the retired arm reds, which proves it
guarded the defect, **and the named check reds, which proves retiring it loses nothing.** A green second arm is not
a detail to note — it is the ruling being wrong.

- **AND A GREEN FIRST ARM IS THE OTHER WAY THE RULING IS WRONG: AN ARM THAT NEVER BITES IS NOT SUPERSEDED, IT IS
  VACUOUS (Batch HH §2).** HG sorted one of its seventeen superseded arms without driving it. Driven three ways — the
  defect written into its own lineage's definitions, into a sibling's, and into the class kit — the arm read green
  every time, and an ok() trace said why: it fires ZERO times, because it walks `Classes.SPEC_IDS`, whose keys are the
  four classes, and a class has no definition table. There is nothing to retire onto; it goes to a repair, as HD §2
  repaired the identical walk in another suite. **Count an arm's fires before sorting it** — a census reads a line,
  and a line can hold an assertion that never runs.
- **A RETIREMENT ASSERTS THE FACT THAT RETIRED IT, AND PRINTS WHAT IT USED TO READ (HD §2's four; HH's twenty-one).**
  The old computation stays and its reading is PRINTED as a `[record]`; the `ok()` becomes the game fact that made the
  question stale — GP's one pool a class (`suite_fixture.one_pool_a_class`, the one helper every shelf arm retires
  onto), GS §1's opening (a lineage defines more than it opens with), FX's one tree — so the day that fact stops
  holding, the retired question is live again and the arm goes red saying so. **An arm "retired" onto a new door for
  its OLD question is a re-point**, and the control tells the two apart: a retired arm stays GREEN on the defect it
  used to guard while its superseder goes red.
- **A SUPERSEDER IN ANOTHER TARGET IS A DEPENDENCY, AND IT IS RECORDED AT BOTH ENDS (Batch HH §2).** The retired arm
  names it at its site; the superseder carries a note naming every arm retired onto it, so a batch that retires or
  narrows it meets what stands on it. **Derive the population off the controls, never off a brief**: HH's brief named
  two such arms and the controls found six — two on `check_gs`, two on three other suites' whole-draft sweeps, and
  two on `test_batch_bp` §5's enabler arm, the only arm left asking the Sharpshooter's case.
- **A RE-POINT THAT NARROWS WHAT AN ARM CALLS A DEFECT CANNOT PASS HD's SECOND ARM, AND THE CONTROL THAT PROVES IT IS
  RUN REVERSED (Batch HI §3b).** HD's rule is that the repaired arm reds on the defect and HEAD's copy does not. Two of
  HI's arms called a SIBLING's shelf foreign to the hero (`test_batch_an`'s zone-boss arm, `test_batch_au`'s debug
  grant); under one pool a class it is his own, so the repair takes those cards OUT of the set, and every defect the new
  set can see the old one sees too: a roller or a grant handing out a sibling's boss card reds both. **That is the
  repair working, not failing.** What shows it was needed is the defect pointed the other way — the roller drawing
  the hero's OWN class pool: HEAD's arm went red on 21 of his own cards and the grant's on 105, and the repaired arms
  read nothing. **So: say before arming whether the repair widens or narrows the set; a widening takes HD's two arms,
  a narrowing takes the forward control (both red) AND the reversed one (HEAD alone red).**
- **AND ONE RE-POINT CAN DO BOTH AT ONCE, SO IT TAKES BOTH CONTROLS (Batch HJ).** Moving an arm from a lineage's shelf
  onto the class's one pool WIDENS its population and, where the gate tables now withhold a card, NARROWS what it
  calls a defect — `test_batch_ah`'s curation arms met Overcharge in the pool and had to ask its `ENGINE_READ` row
  where the old arm asked its absence. **Each half has its own defect**: a row deleted is seen by the repair alone
  (forward: the repair red, HEAD silent), and a gated card authored on the class-wide shelf is a defect only to HEAD
  (reversed: HEAD red, the repair silent). **A re-point that changes WHO an arm weighs — a population re-keyed
  from lineages to classes — can leave HEAD red on the same defect, and then the per-line FAIL text is the control**:
  the line HEAD does not print is the case its population missed. **And a target that loads another file's constants
  takes BOTH files into its HEAD arm** — `check_dp` reads `check_do`'s table, so HEAD's `check_dp` beside the new
  `check_do` weighed the new table and named every lineage; HJ ran that control again with HEAD's two.

## STANDING RULE — A BATCH RE-READS THE REFERENCE CLAIMS THAT NAME WHAT IT TOUCHED (Batch HY §6, ruled by the designer)
> **A batch re-reads every present-tense claim in a reference that names what the batch touched, and repairs or reports
> each.** Not a schedule — a step, taken by the batch that moves the code.

- **A CLAIM GOES STALE EXACTLY WHEN THE CODE IT NAMES MOVES, AND THE BATCH THAT MOVES IT IS THE ONE THAT KNOWS.** HX's
  census read every present-tense claim in the two references — 824, 735 of them mechanically checkable — and found 90 of
  those stale (`docs/reports/HX.md` §1d). A census meets that rot ten batches late, at about 2.1 million tokens a run;
  **the re-read was ruled over the census for that reason, and the census is not scheduled.**
- **THE POPULATION IS THE NAMES THE DIFF TOUCHES.** Every function, constant, field, status, file and gate the batch edits,
  matched against the names `check_hx` §1d already pulls out of both references; each sentence carrying one is read
  against the new tree. A claim the batch's own change falsifies is repaired in that batch; any other stale claim it
  meets there is reported in its report, with what is true.
- **ITS BLIND SPOT IS NAMED, NOT SOLVED**: a claim falsified by a symbol it does not name is never met by this step — the
  Seeking Missiles rune falsified the combat file's sentence about a multi-hit's single target without either name
  appearing in it. That is the kind only a census finds.

## STANDING RULE — A LIVE COUNT IN A REFERENCE POINTS AT THE INSTRUMENT THAT PRINTS IT, OR CARRIES ITS BATCH (Batch HY §6, ruled by the designer)
> **A reference does not state a live count as a bare present-tense figure.** It points at the instrument that prints
> the count (DJ §3's shape), or it names the batch that measured it, so the figure reads as that batch's. It is
> `CLAUDE.md`'s rule for a card and a comment — do not name a magnitude a constant holds (HO §0) — held to the two
> references, for counts.

- **COUNTS ROT SEVEN TIMES FASTER THAN VALUES.** In HX's census, 31 of the references' 106 count claims were stale (29.2%)
  against 3 of their 75 value claims (4.0%): a count is a fact about a population, and every batch that adds a member
  moves it without touching the sentence.
- **31 OF THE 87 STALE CLAIMS STANDING AFTER HX ARE COUNTS** (26 in this file, 5 in the combat rules) — the share this rule
  would have kept out had it stood from the start. They were not repaired by the rule: the 87 were a batch of their own, by
  ruling — IU, where each was repaired with its literal sweep or given its disposition (below).
- **IT LOOKS FORWARD**, as HO §0 does: a count written into either reference from here on obeys it.
- **A NEW STALE CLAIM IS A RED, NOT A ROW IN A CENSUS (IU §1b, the designer's), AND THE STANDING COUNT IS A CEILING
  THAT DOES NOT RISE.** IU ended a count that had stood in a report for ten batches: every claim its census read — HX's
  standing ones as IR recounted them, IQ's two, IT's 24, IS's readers' notes, and the copies and siblings beside them —
  left it with a disposition, kept as the ledger of record (docs/reports/IU-claims.tsv; IU's tally: 193, of them 169
  repaired, 16 true, 3 superseded and 5 standing on a ruling each names). Two ceilings hold what it left. `check_iu` §1
  holds the ledger — a repaired claim's false words do not stand again, and the claims left standing do not grow — and
  **`check_hx` §1d reads every backticked name in all four rule files**, each dead name read once and its mentions
  counted, so a sentence about a symbol the tree does not have reds until it is read, and §1d(c) holds the ones read as
  a live claim to the count IU left. **WHAT IT COST AND WHAT IT CAN HOLD**: one reading of the 52 dead names in
  `CLAUDE.md`, and a line in `check_hx` for each dead name a later sentence writes. It holds the dead-name shape alone: a
  false count, a wrong figure or a false sentence about a live name is not mechanically visible, and stays the re-read's
  above to find.

## STANDING RULE — RETIRING A TRUE CLAIM IS THE SAME DEFECT AS KEEPING A FALSE ONE (Batch IM §0.4, ruled by the designer)
> **And it is harder to find afterwards. A claim is retired against the code that decides it, never against a
> neighbouring finding.**

- **THE CASE IS IL's BRIEF.** IK's premise 27 said *no relic carries a weight*, and it was true of relics; the brief
  applied it to the Cairn of the Fallen, which is an EVENT — events draw by weight, and its 8 is true. IL read the event
  table before striking anything and retired nothing, so the claims stood at 86 (IL's report, premise 12).
- **WHY IT IS HARDER TO FIND**: a false claim that is kept is read, and the next re-read of the code it names catches it;
  a true claim that is retired is gone, and no re-read meets an absence. **So the retirement is the step that needs the
  code read**, at the line that decides the claim — the same reading HY §6's re-read asks of a claim the batch touched.

## STANDING RULE — A CENSUS A LATER BATCH WILL BE PRICED AGAINST IS KEPT, NOT JUST COUNTED (Batch ID §0.6, ruled by the designer)
> **A census a later batch will be priced against is kept, not just counted.** The sweep's rule, its command and its
> output go in the report or the scratchpad, so the next batch re-reads it instead of re-deriving it.

- **THE CASE: IA COUNTED 43 DOOR CALLS AND IC COULD NOT REPRODUCE THE NUMBER.** The sweep was in neither IA's report nor
  its scratchpad, so IC re-derived it from IA's one-line description, read 46 — 55 counting a tick's own label — found
  the first sweep's four blind spots, and widened it: an hour paid twice, and a figure the brief had priced against that
  nobody could check.
- **THE RULE, THE COMMAND AND THE OUTPUT ARE THREE THINGS, AND A COUNT IS NONE OF THEM.** The rule says what is matched
  and what is not (the population, the classes a hit falls into, what is excluded and why); the command is the one line
  that runs it; the output is every hit, not the total. A total with no output is IA's 43.
- **A SCRATCHPAD IS NOT THE TREE.** It lives under `/private/tmp` on one machine and is not the record; when the output is
  long it may stay there, and the report names the session and the path and carries the rule, the command and the
  totals, so the census can be re-run where it cannot be re-read.
- **IT BINDS FROM ID ON**: ID §3's glyph sweep (every ◆, ↑ and ✦ in every tracked script, document and data file, by
  class — ID's report, §3) and §1's census of the retired overlay at its deletion are its first two.

## STANDING RULE — A CENSUS's OWN LESS-THAN-FULL-CONFIDENCE ROWS ARE DRIVEN BY THE NEXT BATCH THAT TOUCHES THAT CENSUS (Batch IS §3b, ruled by the designer)
> **A CENSUS's OWN LESS-THAN-FULL-CONFIDENCE ROWS ARE DRIVEN BY THE NEXT BATCH THAT TOUCHES THAT CENSUS, NOT PARKED.** A census
> kept as the record of a population with *I believe* rows in it is a record with soft spots, and every batch priced against
> it inherits them. **Each closes to a verdict with its drive named, and the census file is amended in place** — it is kept
> as the record, so the amendment belongs in it, stamped with the batch that drove it.

- **THE CASE: IR's FLOOR CENSUS KEPT THREE ROWS IT READ AND DID NOT DRIVE** — Shatter's and Winter's Toll's floor on the turns held,
  Cull's and Harvest's guard and payout counting two ways, and Returned Burden's re-lay of an effect lifted at 0 turns. IS
  drove all three (its report, §3b) and amended the census where the rows stand: each GUARDED, each with the drive that says so.
- **A DRIVE IS NOT A SEARCH.** *Settle it by enumeration*: name every route the row's state can be reached by — every call
  that resolves a cast inside one turn, every source that lays the status — and construct the state where the code allows it,
  so the verdict rests on the population and not on not having found one. **A row GUARDED by a dormant field carries a
  liveness arm** that reds the day the field gets a writer (`check_is` §3b holds the Cryomancer's upkeep so).

## STANDING RULE — A BRIEF STATES WHAT A BATCH INTENDS TO TOUCH, NEVER WHAT IT DOES NOT (Batch IE §0.6, ruled by the designer)
> **A brief states what a batch intends to touch, never what it does not.** *(JT §1: a decision record's scope section is not what
> this rule forbids — `docs/ways-of-working.md`'s record section says why.)* The blast radius is the batch's to establish
> and the recon's shape follows from it — **so a brief that wants one recon says *confirm nothing reaches the damage path,
> then take one recon*, and a batch that finds otherwise takes two and says so.**

- **THE CASE: ID's PREMISE 25 — *nothing in this batch is in the damage path* — WAS FALSE, AND IT CHOSE THE VERIFICATION's
  SHAPE.** A display chip (the class passive's) was laid as a status, so deleting it took four Sanctity events and four
  dice out of every battle's opening, and one recon of HEAD's battery against all of ID's code had to carry both causes.
  A premise about what a batch does NOT touch cannot be checked by the brief's author, who has not read the code the
  batch will move; the batch can, by reading every door its change passes.
- **SO THE BATCH CONFIRMS THE BLAST RADIUS BEFORE IT SETS THE RECON, AND SAYS WHAT IT FOUND.** One recon, when one is owed, when the change
  reaches no seeded die and no shared door; one recon per cause when it does — the first cause alone, then all of the
  batch's code — so each move is attributed to one cause by a stub rather than argued apart afterwards. IE's §2a moved the
  spawn path (an engine chip was a status, a float and a die), so IE took two.

## STANDING RULE — THE LITERAL SWEEP RUNS BEFORE THE PREDICTION, NOT AFTER IT (Batch IE §0.5, ruled by the designer)
> **The literal sweep — every gate and suite literal present in HEAD's game files and gone from the new ones, and every
> shorter one at its own length — runs before a recon's prediction is written, and the prediction names every needle it
> lists.** A grep for the functions a batch moved finds the readers that call them and none of the readers that quote them.

- **THE CASE: ID's PREDICTION WAS WRITTEN OFF A FUNCTION-NAME GREP AND MISSED THREE REDS** — `test_batch_bx`'s two source
  needles, `test_batch_bo`'s third and `check_ed`'s manifest pin — **and the sweep, run afterwards, listed all three.** A
  needle that names no function is invisible to a grep for function names, and a suite that reads a game file's text pins
  whatever lines it quotes.
- **THE PREDICTION CARRIES THE SWEEP's OUTPUT**: each LOST needle with its owner, each GAINED one a negative assertion could
  read, each short flip — beside the gates the function census found, so a red the sweep listed is never a surprise.

## THE LITERAL-DIGIT RULE IS A BASELINE, NOT A GATE (STANDING, CP §3)
CL §1's rule is that a parenthetical is COMPUTED and never authored. **Swept at CP over every authored
field, the corpus held 89 across 979 fields — not the ~200 CP's brief assumed — and CL was RIGHT
to make it a report**: most are legitimate prose that is not a resolved value (`(max 5)`,
`(0-100)`, `(2 on a crit)`, `(cap 100)`), so **asserting zero fails against correct text.**
`test_batch_cp` pins the **ability-level offenders EXACTLY** (the surface CL's rule was
about, and the one CK taught the draft card to render) and the corpus count as a **CEILING**. A new
authored digit trips either way. CP recorded its fourteen as OWED rather than rewritten, because
rewriting shipped player-facing text is authoring; CQ §5 rewrote thirteen of them, and the named set
now is DW §2's.
**AND THE PERFECT RULE IS NOT A BICONDITIONAL.** CN's enforceable direction — runs no check ⇒ no
Perfect — holds at **ZERO violations**. The converse fails for a NAMED set (`CHECK_WITHOUT_PERFECT`) whose
bars still multiply damage. CP found five (Called Shot, Coup de Grâce, Pinning Shot, Powershot,
Rampage), and **git showed all five had had an empty `perfect_text` since long before CN** — an
authoring pattern, not a regression. The set is NAMED so a new one trips.
**CK's MISSING WIDTH MEASUREMENT (`check_ck_width.gd`): 195 abilities, 725 block lines, mean 3.72
a card (the brief's "five" is 3.72), and 8 lines (1.1%) exceed the 258px card — worst +94px
(Feint's Perfect).** So the block costs the column its LINE COUNT, which CK already measured; it is
NOT a wrapping problem.

## STANDING RULE — EK'S INERTNESS CLAIM ENDED AT EZ AND CAME BACK AT FN (Batch EZ, deliberately; Batch FN, by ruling)

> **`check_ek` §3's claim was "nothing reads a tag for anything but DISPLAY". That ended at EZ, on
> purpose — it did not decay, it was spent. FN retired both rune conditions and it is TRUE AGAIN,
> for a different reason: not that nothing has been built, but that what was built was ruled out.**

- **THE GATE GREW A THIRD CATEGORY RATHER THAN LOSING A CLAIM, AND THE CATEGORY IS KEPT AT ZERO.**
  `TAG_DEFINERS` is still the four files that define or display the tables; `TAG_CHECKERS` is the
  gates; and **`TAG_CONSUMERS` is a file that reaches the machinery through the one door without
  holding any of it.** `talents.gd` was its only member, asserted to name **EXACTLY the door** and
  no other word of the surface and no tag WORD at all — a tighter bound than "none", not a looser
  one. **FN removed the door, so that file names nothing again and moves back into
  `NO_TAG_FILES`**, which is tighter still. **The empty category stays**: the day a rune asks a
  loadout question, the file that asks is listed there rather than the list being invented again.
- **`battle.gd` STILL HOLDS ZERO AND THAT IS THE ONE THAT MATTERS.** It is what says ES §4's "read
  at the SPAWN, never in the strike loop" is still obeyed. A per-hit recount would be 84 multiplier
  terms' worth of work for a number that cannot move.

## STANDING RULE — A CENSUS OF READERS COVERS WHAT A BATCH MOVES, NOT ONLY WHAT IT DELETES (Batch II §0.7, ruled by the designer)
> **A function, a block or a line a batch moves keeps every reader the old place had, and they break the way a deletion's
> do.** A census of a change's readers walks the needles of what moved — code and prose alike — beside what was deleted,
> before the prediction is written.

- **THE CASE: IH's CENSUS READ 47 ARMS IN 14 FILES AND MISSED FOUR**, and all four read the hero sheet's prologue — sixty
  lines IH moved into `Run.hero_live_config` rather than removed. The census filed them as readers of kept code; `check_hl`
  found them by going red, and one of them, an absence pin, would have passed with nothing to read.
- **A BLOCK MOVED BETWEEN RULE FILES IS THE SAME SHAPE.** Every needle in it is a pin in the manifest and a literal in some
  gate: the literal sweep runs over each document the move touches, and the prediction names `check_ed` and `check_hx`
  before either moves.

## STANDING RULE — PLAYER-FACING TEXT THAT STATES A NUMBER READS IT OFF THE CONSTANT, OR AN INSTRUMENT ASSERTS THE TWO AGREE (Batch II §0.7, ruled by the designer)
> **A number the player reads — on a card, a rune, a chip, a rule line, a sheet, a tooltip — is formatted from the constant
> the fight uses, or a gate asserts that the text and the constant agree.** HZ §1d ruled it for chips (the magnitude off the
> payload); this is the same rule on every surface, and it is how `CLAUDE.md`'s HO §0 block is verified.

- **SIX OF ONE SHAPE.** IH found the fifth and the sixth by hand and fixed both to read their constants: Sanctity's rule
  text said 16 after IG set the step to 13, and the Swordmaster's Stances line said +15% where the fight pays 30%
  (`check_ih` §0d and §3 hold each).
- **THE SWEEP FOR THE REST WAS BUILT AT IJ: EVERY PLAYER-FACING STRING READ AGAINST THE CODE, ITS LITERALS CONVERTED TO
  READ THEIR CONSTANTS, ITS DISAGREEMENTS REPAIRED, AND WHAT NO CONSTANT DECIDES PINNED** (the census and its counts are
  IJ's report). `CLAUDE.md`'s text standard says how a token is written and where it is read; `check_ij` §2 asserts no
  surface reads one raw and §3 ties each pinned figure to the code that decides it. A batch that writes a number into
  player-facing text formats it from the constant in the same change, or adds its row to `check_ij` §3.

## STANDING RULE — A NEW GATE's OWN SOURCE IS READ BY THE GATE-SOURCE READERS BEFORE THE ACCEPTANCE, NOT BY IT (Batch IJ §0.4, ruled by the designer)
> **A NEW GATE's OWN SOURCE IS READ BY THE GATE-SOURCE READERS BEFORE THE ACCEPTANCE, NOT BY IT.** The population is the
> targets that open `"res://"` — II §9g names nineteen of them — and running them over the new gate costs minutes where the
> acceptance costs eighty.

- **WHY: A NEW GATE IS NOT IN HEAD's BATTERY, SO NO RECON CAN SEE IT** — a recon runs HEAD's targets, and every target that
  reads gate source meets the new gate for the first time in the acceptance. *(Since LF the recon that stands as a Lane A
  batch's run of record runs the frozen tree, its new gate in it, under that floor's conditions: the gate-source readers
  still run standalone first.)* **The case is II's own `check_ii`**, which
  pinned a batch code in a needle: `check_ea` §3 read it 397 / 2 in the first acceptance, which neither recon could have
  shown, and the repair was right and cost a second whole acceptance.
- **THE POPULATION IS DERIVED ON THE BATCH's TREE, NEVER QUOTED**: `grep -l '"res://"'` over the battery's targets —
  nineteen at II, and the new gate among them the day it opens the root itself. Some walk the root and some build a path
  under it from a list; all are cheap, so all run. A target that loads another gate by its own path reads a named file,
  never a new one, and is not this population. Each reads its count with no failure before the acceptance, and the new
  gate's own reading is taken in the same pass.
- **AND IT IS EVERY ROUTE A TARGET READS ANOTHER TARGET's SOURCE BY, NOT THE ONE IJ DERIVED (IL §0.6 — IJ §0.4's own
  defect, the designer's).** Two routes stand: the targets that open the root, and the targets that read the battery's own list off `run_battery.sh` and open each target it names. `check_gw` §2 takes the second, so the first alone missed it, and IK's recon 2 read it red on a new
  gate's one hand-set field where every reader had read green. **Twenty-three at IL** — the twenty-two that open the root,
  `check_il` the new one among them, and `check_gw`; `check_parse` takes both — and `check_ij` §0.4 derives both routes off the tree and prints the count. A
  route found later joins that derivation in the batch that finds it, and its readers run with the rest.

## STANDING RULE — AN INSTRUMENT THAT CANNOT READ A DEFECT IS NOT AN INSTRUMENT (Batch IK §0.12, ruled by the designer)
> **AN INSTRUMENT THAT CANNOT READ A DEFECT IS NOT AN INSTRUMENT.** A sweep that reads nothing of everything has failed until
> it is shown to bite, because zero is indistinguishable from a clean tree; and **a needle that offers alternatives passes on
> the dead one and hides the loss of the live one. Every alternative in a needle is live, or it is deleted.**

- **THE TWO CASES ARE IJ's.** Its literal sweep read nothing lost and nothing gained on its first run — zsh handed the
  twenty-five paths over as one argument, so it swept a file that did not exist — and the empty result was the tell. And
  `check_fm` §2a accepted a retired sentence as one side of an alternation: the dead text satisfied the needle, so the live
  text could have gone missing under a green read.
- **AND THE THIRD, BITING A THIRD TIME, WAS `check_gv`'s BLOOD DEBT ARM**: it handed `_resolve` an enemy target the game
  never gives Blood Price, so it passed on a rune no player could fire (IJ's census row N023). It casts on the card's real
  target since IK §1, and `check_ik` §1 drives the player's own turn.
- **SO AN INSTRUMENT SAYS HOW IT BIT.** A sweep prints what it read and over how many, and is run once against a planted hit
  it must find; a needle is one phrase standing in the text today, never a choice between an old phrase and a new one; and
  an arm reaches its subject the way the game does, never through a call the game cannot make.

## STANDING RULE — A FACT ABOUT A FIELD's REACH IS READ AT THE FIELD's READ SITES, NEVER AT ITS WRITES (Batch IM §0.2, ruled by the designer)
> **A text that names a field is graded against where the field is READ.** Where it is written answers only whether it is
> written; what it reaches is a property of the lines that read it (EU's rule: the read site is the line).

- **THE CASE IS IJ's CENSUS, AND IT GRADED FOUR TEXTS TRUE THAT WERE NOT.** The tree's *More Damage Dealt* and *Less Damage
  Taken* (R036, R037), the Dragonbone Idol and the Horn of the First War (R073, R078) each said bare *damage*; each writes
  `dmg_bonus` or `dmg_taken_bonus` (the relics through the spawn's `hero_attack_mult`), and both fields are read in the strike
  loop alone. The census's reader found the write, matched the figure and stopped. IL's re-read named them and IM gave each
  the word *strike*. **Two of the four are talent nodes every class can buy**, so the narrower reach had stood on the tree.
- **HOW IT IS APPLIED**: every read site of the field is traced — and a field read under a guard, or only on one branch of
  a loop, is read there — and the claim is graded against what those lines together reach. A census row records the read
  site it graded against, never the write.

## STANDING RULE — A GATE THAT SELECTS ITS SUBJECT BY A SUPERLATIVE NAMES THE SUBJECT IT PICKED (Batch IM §0.8, ruled by the designer)
> **In its FAIL line.** A gate that picks its subject by *longest*, *widest*, *first*, *most* or *fewest* re-selects it
> whenever any text or datum in the population changes, **and no literal sweep can see a sort order move** — nothing is
> lost and nothing gained; the ranking moved. The FAIL line says which subject the gate picked, so the next batch that
> moves a text sees which subject moved with it.

- **THE CASE IS `check_ia` §2d AT IL.** It took the Warrior's ordinary rune with the longest shown words, and Blood Debt's
  new sentence made Blood Debt that rune — one asking for a card a fresh Warrior does not hold, so the event verb could
  hand it to nobody. No literal moved; recon 1 read it red. Its FAIL line names the rune since.
- **IM's CENSUS OF THE BATTERY: 57 SITES OF THE SHAPE** — 17 ranked by a measure, 40 the first or last found in a data
  or roll order — and 23 named their pick in every FAIL line at IM, 11 in some and 23 in none (IM's report, §0.8, holds
  the list, one row a site). **IN §4 repaired the 34 as a batch, the designer's** — *as each is next touched* would leave
  them blind for exactly as long as nobody touches them, and the defect is that an UNRELATED batch re-selects them — so
  all 57 name their pick at IN (`check_in` §4 holds the 34; IN's report, §4, the census again) — **SHORT BY SEVEN, FOUND AT IO**:
  IO's re-census read A5, A13, A14, B6, B17, B28 and B30 naming their pick in some FAIL lines only, and repaired them with the
  rest of its sites (IO's report, §6; `check_io` §6). A new site of the shape names its pick in the batch that writes it.
- **AND IT IS A VERIFICATION STEP, NOT ONLY A SHAPE**: before a batch writes its prediction, it finds every superlative
  pick whose population its diff touches and names each one's pick on HEAD's tree and on its own.
- **A PICK IS A SITE WHEN THE ASSERTION's VERDICT DEPENDS ON WHICH MEMBER WAS PICKED (IO's ruling 8, the designer's).** A
  pick whose verdict holds for nearly any member — a filler, the first body of a warband, a hero's slot 0 — cannot be
  invalidated by a re-selection, **which is the only failure this rule exists to catch**, so a filler is listed and not
  repaired: IO's census lists 321 (the WEAK rows of IO's census file, docs/reports/IO-census.tsv). **The test is asked of
  every pick a census finds, so the next census does not re-ask whether a filler is a site.**

## STANDING RULE — A WINDOW ASSERTS IT ENDS INSIDE ITS OWN SUBJECT, AND A POSITIONAL PICK ASSERTS IT PICKED WHAT ITS PREDICATE NAMES (Batch IT §3b, ruled by the designer)
> **A WINDOW ASSERTS IT ENDS INSIDE ITS OWN SUBJECT. A POSITIONAL PICK ASSERTS THAT WHAT IT PICKED IS WHAT ITS PREDICATE
> NAMES.** A read that takes a fixed length from an anchor is a positional read of its END, so the two are one shape: a read
> that selects its subject by where it sits rather than by what it is. **Each passes while the code it was written against
> holds still, and stops asking anything once that code moves** — IS found five that had already stopped.

- **FIVE OF AN UNBOUNDED FAMILY IS NOT A REPAIR, SO THE FAMILY WAS CENSUSED FIRST (IT §3a).** Every positional and fixed-length
  read in the battery's targets and the two fixtures, one row a read — its anchor, how it selects, what its assertion is about,
  ASKS-ITS-QUESTION or MISSES, and the tree it read — kept as the census of record (docs/reports/IT-positional-census.tsv):
  **489 reads, 78 MISSES — 53 fixed windows and 25 positional picks.** Dozens, so the brief's stop held: every window and IS's
  five picks were repaired (58), and the other 20 picks are reported as a population in the census, each row naming where it
  lands.
- **THE SUBJECT IS CUT BY ITS OWN END, NEVER BY A COUNT.** `gate_fixture.gd` holds the helpers: `block` (a statement's
  indentation block, cut where its indentation returns), `subject` (an anchor to the next named end), `ends_inside`, and
  `comment_above` with `is_comment` for the comment lines directly above a line. **A repaired read asserts its subject was
  found**, so an empty window reds rather than reading as an absence.
- **THE VERIFICATION IS NOT THE NEW INDEX.** A re-pointed pick is proved by breaking the thing it is about and watching it red —
  what none of IS's five could do — one control a piece, armed on the subject the predicate chose (IM's C10).
- **A NEW READ OF THIS SHAPE IS CUT BY ITS SUBJECT IN THE BATCH THAT WRITES IT.** A `substr(at, N)`, a first match whose
  assertion never says what it matched, or a read past an anchor with no end of its own is this family's next member.

## STANDING RULE — AN ALARM's BAR IS SET BY THE THING IT IS ALARMING ABOUT, AND STRUCTURE IS FENCED (Batch IT §4, ruled by the designer)
> **AN ALARM's BAR IS SET BY THE THING IT IS ALARMING ABOUT. A ONE-TIME STRUCTURAL SECTION IS NOT THAT THING.** `check_fg` §4
> reads the largest single-batch growth `docs/state.md` records, and IS's index section made IS the record — +36,759 B where
> ES's +13,700 had stood — so a batch had set the bar its own alarm reads.

- **THE EXCLUSION IS MECHANICAL, OR IT IS AN ESCAPE HATCH.** Bytes between a named pair of fences — an `INDEX:BEGIN` comment
  naming its batch and section, and its `INDEX:END` — are structure and do not count as a batch's writing. The record stays
  ES's, and a batch whose net holds a fenced section records the section's bytes beside its net, in the form `check_fg` §4b
  parses. **`check_fg` §4b asserts the claim is fenced**: the fence it names stands once, closes after it opens and holds a
  section, the record is below the claimed net, and the net less the fenced bytes is within the record.
- **A SECTION A GATE CANNOT IDENTIFY IS NOT STRUCTURAL, WHATEVER A BATCH CALLS IT.** The next batch that wants its growth
  excused fences it, names it and makes it revertible — and a revert of the fenced section returns the record to ES's with
  nothing else to do.

## STANDING RULE — A LATENT DEFECT THAT NEEDS A WRITER GETS A GATE THAT REDS WHEN THE WRITER APPEARS (Batch IT §7, the designer's)
> **A LATENT DEFECT THAT NEEDS A WRITER GETS A GATE THAT REDS WHEN THE WRITER APPEARS.** It is better than a FOUND AT line,
> which waits for a reader: the gate derives the writers of the state the defect needs from the source every battery, and
> reds the day one is authored, naming the defect it arms.

- **THE WORKED EXAMPLE IS THE CRYOMANCER's SAME-TURN HOLD ROUTE (IS §3b).** A hold laid and paid inside one turn would make
  Shatter's and Winter's Toll's floor of 1 a defect; nothing writes the route today, so it is armed, not repaired, and
  `check_is` §3b reds when a writer appears.
- **A LATENT SHAPE A BATCH FINDS AND DOES NOT REPAIR IS OFFERED THIS FIRST.** Where its writers can be derived, the gate is
  written in the batch that finds it; a FOUND AT line is for the shape whose writers cannot be. *(In Lane A since JT §1: a Lane B or
  C floor builds no gate, so such a batch records the shape in FOUND AT, names the lane that owes it, and says so in its closing block.)*

## STANDING RULE — WHEN A RULE AND ITS OWN GATE CONTRADICT, THE CODE DECIDES (Batch IV §0.4, ruled by the designer)
> **A RULE AND ITS OWN GATE ARE TWO DESCRIPTIONS OF ONE BEHAVIOUR. WHEN THEY DISAGREE, THE BEHAVIOUR IS THE ARBITER, AND
> ONE OF THEM IS A DEFECT.** Not the rule's seniority and not the gate's: read what the code does; whichever of the two
> describes it stands, and the other is repaired in the batch that finds them.

- **THE FIRST INSTANCE IS THE RULES CENSUS's S3-009** (IU §2; docs/reports/IU-rules-census.tsv). `CLAUDE.md`'s Momentum
  paragraph said a new blow path that bypasses the strike loop owes the door a call of its own, and `check_ft` §6c holds
  the door's call at one site. **The code routes every enemy blow that would bypass the loop through it** — Blood
  Tribute and the wind-up's landing each resolve as a plain attack copy, the Hysteria pattern — so the one call is what
  the game does: the gate stood, and IV rewrote the paragraph to say so, the census row re-read in place.
- **IT IS THE CENSUS's PRACTICE, WRITTEN AS A RULE, SO THE NEXT ONE NEEDS NO RULING.** A census that reads every rule
  against its gate meets these; its row records which side the code took, and the batch repairs the other.
- **THE ARBITER IS THE CODE AS IT RUNS, NOT AS A COMMENT DESCRIBES IT** — a comment naming code is a claim (EB §2's
  block), and a third description is not a tiebreak.

## STANDING RULE — A BATCH READS `docs/state.md` AGAINST ITS FINISHED WORK: THE CLOSE-READ (Batch IV §0.1, the designer's)
> **A BATCH's WORK CHANGES WHAT THE FILE SAYS IS TRUE. READING THE FILE AGAINST THE FINISHED WORK IS HOW THE BATCH FINDS OUT.**
> At its close a batch reads every block of `docs/state.md` it did not open *(a Lane A or C batch since JT §1; Lane B takes no close-read)* — whole, by a reader outside the working
> read — and records each that bore on the work with what it found there and whether a trigger would have routed it
> (ROUTED, or NOT ROUTED with the row repaired in the batch). Its output is the routing record's third list.

- **IT WAS THE INDEX PILOT's FOURTH CONDITION, AND THE PILOT ENDED AT IV; THIS DID NOT END WITH IT** (the designer's).
  The pilot asked whether a bounded read is a sufficient read, and three reports gave one answer — no wrong premise out
  of a bounded read, every miss a stale entry the close-read caught. **The close-read was never the pilot's question**:
  IU closed two items with it and repaired a line its own work had falsified, and it keeps running under this name.
- **IT IS NOT HY §6's RE-READ** (the block that re-reads the reference claims naming what a batch touched): that one reads
  the two references by the names a diff touches; this one reads the state file block by block. Each finds what the
  other cannot.
- **WHAT IT COSTS**: a reader, not a batch — IU's read the 85 blocks it had not opened, 152,392 B (its report, §8).

## STANDING RULE — A BATCH RUNS THE FLOOR OF ITS LANE (Batch JT §1, the designer's)
> **A batch runs its lane's floor.** The lanes — what work each covers, that the decision record declares one, and that the
> report says which ran — are `docs/ways-of-working.md`'s; what each lane verifies is here, because a floor is how a batch
> verifies itself.

- **LANE A, STRUCTURAL — THE WHOLE FLOOR.** The push check; the routing of record before any edit; the blocks' reader before
  the first edit reaches a lane; the premises at source; the literal sweep; the documents replayed from HEAD behind a hash
  guard; the new text's reader and the close-read; a recon; the pre-run; a new gate; all the positional reads; the controls;
  the fresh reader on the assembled report; ~~the acceptance~~ the acceptance only where an edit lands after the pre-run,
  retired otherwise (the designer's ruling on JT's candidate, 10 November); the landing; the two ceiling readings.
  · **A RECON THAT IS THE PRE-RUN: ONE WHOLE RUN, NOT TWO (LF §6: LF's reading of the designer's *Yes, start it* on the
    battery audit's recommendations, 6 December — the reading, not the designer's words, and the designer's to reverse).**
    A recon launched on the frozen tree that lands, under the pre-run's own conditions, that holds every line IS the pre-run,
    the run of record: no second whole run of that tree follows it. The conditions: the prediction for every line written
    before its launch; the tree's md5 freeze taken before it and read back after it; the lane that lands, the battery's own
    runner and no bound overridden; every reader and control that can mend the tree finished first; nothing else running on
    the machine. Where the recon ran on another tree, missed a condition, or a line did not hold, it was reconnaissance and
    the pre-run runs as before; an edit after it owes the acceptance, as an edit after the pre-run does. A recon is still
    owed where its own rule says. The reason: from LA to LD each batch ran a recon on its final build and then the run of record
    on that build frozen (their reports call it the acceptance), and the second whole run found nothing the first had not (the battery audit's finding 1, which
    LF's report, §6, carries).
- **LANE B, CONTENT — IT PARSES, IT RUNS, THE EXISTING GATES PASS, THE COUNT, THE PUSH CHECK, THE LANDING, THE TWO CEILING
  READINGS.** No routing of record, no blocks' reader, no close-read and no new gate — **unless the content makes a document
  false, and then that document is named and mended, and the batch says so.**
  · **WHY THAT IS ENOUGH: IT IS THE PAYOFF FOR A DELIBERATE DECISION.** The rules that govern content derive their populations
    off the data rather than listing them — JI's 1.4× line, JO's Break price, JK's spend coverage, JO's *no status on a move
    that deals nothing*, JQ's `HEX_IDS` — so a kind whose second move falls under the line reds a gate with no new check
    written. That is how JS added seven kinds and had every one priced, banded and coverage-checked without a figure invented.
  · **AND A RECON WHEN ITS CONTENT REACHES A GATE's `ADDED_SINCE` OR THE COMPOSER (JV §0, the designer's).** JU ran one its floor
    did not name, and was right to: its four kinds reached the lists eleven gates keep of the warband their batch left, and the
    composer's cost, and its recon found the reds in those lists and the composer's two timeouts. *(JV's reading, not the
    designer's words:)* a kind added to a roster reaches both, so a Lane B batch that adds a kind runs a recon.
- **LANE C, RECORD — THE DOCUMENTARY HALF ONLY.** The push check; the routing of record; the close-read; the documents replayed
  from HEAD; the new text's reader; the two ceiling readings; the landing. **No recon, no new game gate and no count: no line
  a fight runs through moves, and the batch says so plainly.**
- **WHERE THE WORK MOVES WHAT ITS LANE DOES NOT COVER, THE WORK DECIDES** *(JT's reading, not the designer's words)*: a Lane C
  batch whose work moves a line a fight runs through takes the floor that line owes — JT's own brief ordered the recon on that
  condition — and the report names the lane it actually ran. A document a Lane B batch's content makes false is mended inside
  Lane B, as above.
- **IN EVERY LANE THE RECORD's QUOTES AND THE PLAN's PREMISES ARE CHECKED AT SOURCE BEFORE AN EDIT** *(JT's reading)*:
  `CLAUDE.md`'s *VERIFY THE BRIEF AGAINST THE REPO* binds the record as it bound a brief; only Lane A's floor keeps them as a
  table. **And in every lane *it parses* is read off stderr** (the parse floor, above), never off a tally or an exit code.

## STANDING RULE — A CHECK THAT HAS PASSED EVERY BATCH FOR TEN BATCHES IS A CANDIDATE FOR RETIREMENT, AND EVERY REPORT NAMES ITS CANDIDATES (Batch JT §1, the designer's)
> **Every check in this tree was earned by a real defect, which is why the floor became the dominant cost of making
> anything. A check that has passed every batch for ten batches is a candidate for retirement, and every report names its
> candidates.**

- **A CHECK HERE IS A STEP OF THE FLOOR, NOT A GATE's ARM** *(JT's reading, not the designer's words)*: the steps each lane
  runs, as JT §2's audit read them. An arm that passes every battery is a gate working, and an arm that cannot fail is the
  vacuous-arm rules' (*GATES THAT PASS WITHOUT ASKING THEIR QUESTION*, above), not this one's.
- **NAMING IS NOT RETIRING.** Each candidate goes to the report's NEEDS A RULING with its figures — the batches it ran in, the
  times it discriminated and what it caught — and a recommendation, and the designer rules. **A floor with no way to shrink
  only grows**, and a check that has not discriminated in ten batches is either load-bearing in a way nobody has stated or it
  is ritual: the report is where the difference becomes visible.
- **A CANDIDATE's RULING IS HELD, NEVER TAKEN ON THE RECOMMENDATION** *(JT's reading)*: `CLAUDE.md`'s *DO NOT ASK* takes a
  recommendation so nothing waits, but a check stays in its floor until the designer retires it, so the floor never shrinks by default.
- **A GUARD THAT PREVENTS IS NAMED APART, NEVER A CANDIDATE ON ITS SILENCE** *(JT's brief §2 asked it of the audit; keeping
  it standing is JT's reading)*. A step whose work is to stop a defect being made — a hash guard that refuses to land over a
  moved file, a push check before a batch builds on its tree, an alarm read before a ceiling is crossed — leaves nothing in a
  report when it works. It is listed with what it prevents.
- **A CATCH IS COUNTED ONLY WHERE THE REPORT SAYS WHAT CAUGHT IT** *(JT's addition, not the designer's words)*. A finding
  reported with no element named cannot feed this rule, so a report names the step of the floor that found each finding.
  JT §2's audit over JI–JS is the first count (`docs/reports/JT-floor.tsv`) and says which catches the reports left
  unattributable.

## STANDING RULE — AN INSTRUMENT READS THE BATTLE SCRIPT AS ONE TEXT, THROUGH `battle_source.gd` (Batch LR, the designer's split)
> **Since LR the battle script is eleven files, and every gate and suite reads it through one door:
> `preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")` is the eleven joined, lowest first, and
> a part read by its own path is empty.** LR swapped every `FileAccess.get_file_as_string(` at the root for the door, one
> for one, so a pin into `battle.gd` still resolves into the battle script, and `build_pin_manifest.py` reads the same
> join (its `BATTLE_PARTS` is the door's `PARTS`; `check_lr` §5 holds the two lists equal).

- **WHY A PART READS EMPTY**: a gate that walks `scripts/` and reads every file would otherwise read the battle script
  twice, once joined and once in parts. **A reader that needs one part's own text reads it with `FileAccess` itself and
  says why** — the door and `check_lr` are the two, and `check_lr` §6 reds on any other root script that does.
- **A CONSTANT MAP IS ASKED OF THE DOOR**: `get_script_constant_map()` lists a file's own constants and none it inherits,
  so on the battle node, whose script is `battle_scene.gd`, it lists none. `battle_source.gd`'s `constant_map(script)`
  merges the chain, lowest first. A constant read off the node, or off the loaded script, needs no door.
- **A WINDOW NAMES ITS FUNCTIONS (`battle_source.gd`'s `function_text`)**. Text from `func A` to `func B` was the
  functions between them while the script was one file; once A and B sit in two of the eleven, it is everything in
  between. And a needle's FIRST occurrence in the joined text is not the one it was: a function a lower file holds comes
  first now. **A gate that asks where a needle sits asks it inside the function it is about**, read whole through the
  door. LR re-pointed every such read the battery showed (`docs/reports/LR.md` §4), and `check_lr` cannot see the next
  one: a read that lands on another occurrence and still passes is a check that stopped asking its question, so the batch
  that moves a function between parts re-reads the positional reads that name it.
- **A FUNCTION SPLIT INTO PIECES IS READ AS ITSELF AND ITS PIECES (refactor/battle-resolve)**. `_resolve_special`'s arms
  moved whole, each into a `_special_<name>` of its own in five files by class pool — `battle_specials_warrior.gd`,
  `battle_specials_mage.gd`, `battle_specials_cleric.gd`, `battle_specials_hunter.gd` and `battle_specials_enemy.gd`
  (sixteen parts now). A gate asking for `_resolve_special`'s text asks for the code that resolves a special, so `battle_source.gd`'s
  `composed_of` lists the pieces (`SPECIAL_ARMS`'s values, in the old arm order) and both function readers —
  `function_text` and `Gate.fn_body` — read the function and then each piece. A read that walks lines or names the
  function holding a needle reads the arm's own name, and is repaired to say the arm belongs to `_resolve_special`.
  **And `_resolve` the same way**: its body moved into stage functions it calls with the cast's `ResolveCtx`
  (`_resolve_target(ctx)` … `_resolve_close(ctx)`), and `composed_of` lists them in the order the cast calls them, which is
  the order their lines stood in `_resolve`.
