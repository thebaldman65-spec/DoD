# Dawn of Decay — project guide for Claude

Turn-based party roguelike (Godot 4.7, GDScript). **`docs/master.html`
("DoD Master Document.docx") is the authoritative design reference** — keep it
updated alongside `docs/changelog.html` (the living changelog). The original
`../*.docx` concept docs are superseded by both.

## WHAT THIS FILE IS, AND WHAT IT IS NOT (STANDING, SET AT BATCH CW)

**THIS FILE HOLDS STANDING RULES ONLY — things that govern what a FUTURE session does.**
Nothing else. It was split at CW because it had been doing two jobs and doing both badly: it
had grown a narrative block per batch since the beginning, and the rules that actually bind
behaviour were buried among sixty of them. **A rule buried in a batch block is a rule about to
be forgotten**, and that is the whole reason for the split.

**THE TEST FOR A LINE IN HERE: does it tell a future session what to do or not do?** If it
describes what happened, it is not a rule and it does not belong here.

- **What happened** → `docs/changelog.html` (and `changelog-archive.html`).
- **Where the project is right now** — open queue, live counts, what is known-broken →
  **`docs/state.md`**, which is REWRITTEN every batch and never appended to — and what it closes goes to
  `DoD-archive/state-archive.md` (HX §2).
- **What the game currently is** → `docs/master.html`.
- **Why a decision was made** → `docs/design-notes.md`.
- **What a given batch did** → `docs/reports/<CODE>.md`.
- **How a batch VERIFIES itself** — the suites, the gates, the battery, `baselines.json`, the
  negative controls and the sweeps → **`docs/instrument-rules.md`**, split out of this file at
  EF §2. **This file stays the required read**; that one is the reference it points at.
- **How a FIGHT RESOLVES** — the damage and status doors, the crit roll, a multi-hit's charges, the
  collections a loop walks and the enemy's turn, where a rule is about that and nothing else →
  **`docs/combat-rules.md`**, split out of this file at GR §2 by the designer's ruling. **This file
  stays the required read**, and the block below the instrument pointer says what moved and why.
- **How a batch COMES TO EXIST** — how design is settled before a brief is written, what is read
  before content is authored, and which decisions are the batch's rather than the designer's →
  **`docs/ways-of-working.md`** (FL §1). **It is not a third seam of the rule tree**: every rule
  about what the game may contain is still here or in `docs/combat-rules.md`, and every rule about
  how a batch verifies itself is still in `docs/instrument-rules.md`. That file binds the
  conversation UPSTREAM of a brief, which none of those three has ever covered. **Nothing in it is
  summarised here.**
- **What the project is, where things live, and which file a reader opens first** → `README.md`,
  **which says only what cannot go stale (ruled at HA §4)**: no batch, count, boundary, size, branch
  or phase, and a pointer to `docs/state.md` wherever a live fact would go. **The reason: a file no
  instrument reads will always drift, so it must not contain anything that can.** Nothing in the tree
  opens `README.md`, which is how GZ found it naming a changelog boundary three cuts old.

**DO NOT ADD A BATCH BLOCK TO THIS FILE.** If a batch learns something that binds future
work, add or amend a RULE here in the file's own voice — dateless, batch-agnostic, stated as
an instruction. Cite the batch that set it in parentheses for provenance, and stop there.
**Target: this file stays under a stated CEILING IN KiB — see the ceiling block below.** It is
not measured as a share of anything, and it does not state its own live size: writing that number
into this file changes it.

**WHAT A BATCH CLOSES HERE MOVES OUT, AS WHAT `docs/state.md` CLOSES DOES (STANDING, SET AT II §4, RULED BY THE DESIGNER).**
A block whose subject is settled and asserted, a block a later ruling superseded, or a record of a decision nobody will
reopen moves byte for byte to the reference it belongs in, with its index row, in the batch that closes it — and **a
supersession is recorded, never deleted** (HY §2's rule for HN §1). **Every batch that writes a standing rule here asks
whether the block it supersedes can move to a reference.** The unit is a whole block; the reasoning beside a live rule
stays with it (GY §1, in the ceiling block). **A CLOSED BLOCK NO REFERENCE HOLDS IS STRUCK TO A LINE THAT NAMES WHAT CLOSED
IT AND WHICH REPORT HOLDS THE RECORD — after reading that report. A block whose record stands nowhere else stays whole (IJ
§0.2, the designer's).** **When this file needs the room a struck line goes to `DoD-archive/state-archive.md`, under the batch that moved it (JE §3).** This file is the rules; `docs/reports/` is the archive, so the line is a struck heading where the
block stood and never a new file.

**A RULING RECORDED BEFORE IT IS BUILT SAYS SO (STANDING, SET AT GC, RULED BY THE DESIGNER).**
> **`CLAUDE.md` states what the game IS; a decision taken and not yet implemented is marked
> RULED, NOT BUILT until it is. A batch reads the present tense as a fact.**

- **THE MARKER IS THAT EXACT PHRASE, WRITTEN BESIDE THE CLAIM IT QUALIFIES**, so one sweep finds every
  instance and a reader meets it where the claim is. `docs/state.md`, `docs/instrument-rules.md` and
  `docs/ways-of-working.md` use the same phrase for the same reason.
- **THE BATCH THAT BUILDS THE THING TAKES THE MARKER OFF, IN THE SAME BATCH.** A marker that outlives
  its build is this fault pointed the other way: *"not built"* is read as a fact too, and a batch routes
  around, or builds a second time, something that exists.
- **THE WORKED EXAMPLE IS FT §1**, which recorded Focus as the Hunter's class core while the only hero
  who carries Focus is the Sharpshooter. **GC's census of 881 claims resting on a merge
  ruling, across the five documents that state the present and the game's own source, found ten of
  that shape, FT §1's among them**: six say a class core is attached, three describe the engine
  move as done, and one named a relic that was never authored. None is in `docs/master.html` or in
  the source (`docs/reports/GC.md` §3).
- **`docs/master.html` NEVER CARRIES IT.** That document shows only what is in the game, so a thing
  ruled and not built is absent from it rather than marked in it.

## THE INSTRUMENT RULES LIVE IN `docs/instrument-rules.md` (STANDING, SET AT EF §2)
> **THIS FILE IS THE REQUIRED READ. `docs/instrument-rules.md` IS A REFERENCE IT POINTS AT, AND IT
> IS OPENED WHEN A BATCH BUILDS, REPAIRS OR RUNS AN INSTRUMENT.** There are not two files a batch
> must read: **every rule about what the GAME may contain is in this file**, and the tiebreak below
> runs one way only.

- **THE BLOCKQUOTE'S *every rule about what the GAME may contain is in this file* IS RETIRED AT GR §2,
  BY THE DESIGNER'S RULING — A BATCH THAT MEETS IT MUST NOT REFUSE A SUBJECT SPLIT ON ITS STRENGTH.**
  That guarantee, and the test below that made it hold (*what a rule binds, not what it is about*),
  are what made the subject seam unavailable: three quarters of this file is rule about the game
  (FF §1), so no seam cut by what a rule binds could move any of it, and the file crossed its
  ceiling at GP with nothing left of that kind. **The rules about how a fight resolves, and nothing
  else, are in `docs/combat-rules.md` now** (the block below). **What stands is the rest**: the
  binds-not-about test still decides what is an instrument rule, and **a rule that belongs to two
  subjects still stays here** — on this seam and on the subject seam alike.
- **THE SEAM IS WHAT A RULE BINDS, NOT WHAT IT IS ABOUT.** A rule that governs how a batch VERIFIES
  itself — a suite, a gate, the battery, `baselines.json`, a negative control, a sweep, a census, or
  an operation on a tracked document — is in `docs/instrument-rules.md`. A rule that governs what
  the game may contain is here. **WHERE A RULE DOES BOTH, IT STAYS HERE.**
- **THE SPLIT IS THE CEILING BLOCK'S OWN PROCEDURE, TAKEN EARLY ON PURPOSE.** The seam was measured
  before the ceiling was near, and **a seam is cleaner measured than reached** — a split taken under
  a ceiling is a split taken in a hurry.
- **WHEN A NEW RULE IS WRITTEN, IT GOES IN ONE FILE AND IS NOT SUMMARISED IN THE OTHER.** A summary
  is a second copy of a rule, and **a second copy is what let this file contradict itself 1900 lines
  apart after CW's split** — DL found that contradiction four batches later. The list below is an
  INDEX of headings, not a restatement of anything.
- **AND THE INDEX IS HEADING TEXT, SO A PIN CAN BE SATISFIED BY IT. PIN A MOVED RULE AGAINST THE
  FILE THE RULE LIVES IN.** `contains("AN INSTRUMENT'S TERRITORY IS A CLAIM")` against THIS file
  passes off the row below while the rule itself could have been deleted — **a check that has
  stopped asking its question**, which is the CW/CD fault arriving through an index instead of
  through prose. **`check_ec` §2's own two needles are pinned against `docs/instrument-rules.md`
  for exactly that reason**, and every document instrument scopes a pin to the file it names.
- **AND SINCE HX THE SEAM IS HELD BY CHECKS, NOT BY BEING OPENED (`check_hx` §1, HV §3e's four).** Both references held on
  substance and rotted at their seams — a row missing, a rule standing in two files, instrument rules written back into this
  one — and only a mechanical check ever held either. **Every block of a reference has its row and every row names one
  block** (§1a, derived from the files, both indexes); **no run of twelve words and no rule statement stands in two rule
  files, case set aside** (§1b); **a new block in this file reds until its author says which file it binds** (§1c); and
  **every name a reference backticks resolves in the tree, and not only inside a gate's needle** (§1d). **A batch that
  writes a rule into a reference writes its row here in the same batch.**

**WHAT IS OVER THERE** — the blocks below, in the order they stood here; the two `###` children of
the equality rule travel with their parent. **Eight of the rows are FF §2's**, and they are the
residue: rules written into this file AFTER the seam was taken, which the seam's own test puts on
the other side of it. **Every row after those eight was written straight into the reference rather
than moved there** — FG's, FH's, FI's, FR §5a's as FS §1 closed it, GZ §6's as HA §5 recorded it, HO's two, HP's one, HQ's one, HR's two, HS's one, HX's two, HY's two, ID's one, IE's two, II's two, IJ's one, IK's one, IM's three, IN's one, IO's two, IP's two, IQ's two, IR's one, IS's one, IT's three, IV's two, JT's two and LR's one —
and GW §2's, written there at GW and given its row only at HX (HV §3e found it missing; `check_hx` §1a now reds on one) —
and four more are MOVED, FF §2's way: HG–HJ's census and supersession blocks, written back into this file after the seam
was taken and sent over at HY §4 by the designer's ruling, and II §4's two, the archive practice's first pass — CP §3's
literal-digit baseline and EK's inertness claim, each settled and asserted — each byte for byte (`check_hx` §1c reds on a
new block written here):

| | |
|---|---|
| AN INSTRUMENT'S CORPUS MUST NOT CONTAIN WHAT THE INSTRUMENT REWRITES | EE §2 |
| THE CHANGELOG IS ARCHIVED ON A SCHEDULE | CW §4 |
| ON A SPLIT-CLAUSE CARD, EVERY PIN NAMES THE CLAUSE IT PINS | DM §2 |
| A SUITE MUST NOT PIN THE SAVE VERSION LITERAL | BK §6 / CT |
| THE BATTERY IS A SCRIPT NOW | CP §1 |
| THE COUNT DIFFER IS A PROPERTY OF THE RUN, NOT OF A SUITE IN IT | DE |
| NEVER ASSERT AN EQUALITY AGAINST A COLLECTION THAT GROWS *(+ the staleness-tripwire exemption, and repair to a floor)* | DX §1 |
| PIN THE RULE, NEVER THE BATCH CODE | EA §2 |
| A SWEEP ASSERTS ITS OWN POPULATION | EA §5 |
| A GROUP OF LITERALS IS EVALUATED AS THE OPERATOR JOINS IT | EC §1 |
| AN INSTRUMENT'S TERRITORY IS A CLAIM | EC §2 |
| A SCAN THAT CAPTURES A WINDOW IS BLIND TO WHAT THE WINDOW SWALLOWED | ED §2 |
| A COMMENT NAMING CODE IS A CLAIM, AND IT GOES STALE SILENTLY | EB §2 |
| ARM A NEGATIVE CONTROL ON A NEEDLE A SUITE DEMONSTRABLY READS | EB §3 |
| WRITE THE PREDICTED BASELINES BEFORE THE VERIFICATION RUN | DF |
| WHAT A METER MEASURES IS NOT ALWAYS WHAT THE REPORT SAYS IT MEASURES | CZ §2 |
| A STALE ASSERTION IS REPAIRED TO INTENT, NEVER DELETED | CQ §3 / DC |
| A HELPER COPIED BETWEEN GATES INHERITS ITS BUGS AND DIVERGES SILENTLY | DA §3 / DB §1 |
| A FINGERPRINT INSPECTS A POPULATION AND A CONVENTION | DW §1 |
| GATES THAT PASS WITHOUT ASKING THEIR QUESTION | CW §1 |
| THE master.html STAMP GATE | CW §1 |
| SUITES AND THE HARNESS | CW §1 |
| Verify before shipping *(the battery, the gates, the sim, the run harness)* | CG onward |
| A NUMBER QUOTED FROM ONE DOCUMENT INTO ANOTHER STOPS BEING A MEASUREMENT | DJ §3 |
| COUNTS, BANDS, FLAKES AND THE PARSE FLOOR *(four bullets out of the Working agreement)* | DE / DF / EI |
| THE SHELL, THE ENGINE AND THE FILES *(a fourth `###` under THE TRAPS)* | CW §1 onward |
| RUN HEAD'S OWN GATE AGAINST THE NEW CODE BEFORE RE-POINTING IT | FA §1b |
| AN EXACT COUNTERFACTUAL IS EXACT ABOUT THE PAIRING, NOT ABOUT THE ESTIMATE | EX §1b |
| AN ARM IS NOT READ UNTIL ITS PROCESS HAS EXITED | EV §6g |
| A SNAPSHOT TAKEN MID-WAY MEASURES WHATEVER HAPPENED TO BE DONE AT THE TIME | FA §5 |
| PROSE RECORDING A REMOVAL READS EXACTLY LIKE THE REMOVAL NOT HAPPENING | EV §5 |
| THE READ SITE IS THE LINE, NOT THE FUNCTION | EU |
| A CEILING NOBODY MEASURES IS A CEILING THAT GETS CROSSED SILENTLY | FG §2 |
| A GATE THAT DRIVES A LIVE RUN OWNS THE PLAYER'S SAVE | FH §2 |
| THE PIN MANIFEST BINDS A HOLDER OFF `var x :=`, NEVER OFF `var x: String =` | FH §2 |
| AN END-STATE CENSUS CANNOT SEE WHAT A TARGET PUTS BACK | FI §1 |
| A TARGET CUT OFF BY A FRAME BUDGET IS INDISTINGUISHABLE FROM ONE THAT PRINTS NO VERDICT | FR §5a / FS §1 |
| A GATE THAT WRITES THE STATE ITS ASSERTION IS ABOUT CANNOT FAIL WHEN THE DOOR THAT WRITES IT BREAKS | GW §2 |
| A CEILING IS A NUMBER WITH AN ANSWER BEHIND IT | GZ §6 / HA §5 |
| A BATCH CLEARS THE PREVIOUS BATCH'S ISOLATED COPIES WHEN IT FINISHES | HO §5 |
| AN INSTRUMENT PUTS A RUNE DOWN THROUGH `Run.hold_rune`, AND A SCOPE WALK NAMES EVERY BAND | HO §1 |
| A FIXTURE THAT DRIVES A CONDITION ON WHO STANDS WRITES A FIELD THE LIVE DOOR CARRIES | HP §1 |
| A TALLY NAMED FOR A DOOR ROLLS THROUGH THAT DOOR | HQ §3 |
| A TIMED SCREEN ELEMENT IS READ AT TIME SCALE ONE | HR §2 |
| AN ARM THAT READS WHAT THE DICE DEALT IS A COIN FLIP THE NEXT BATCH CAN LOSE | HR §6 |
| A STRIKE A/B COMPARES ONE KIND OF BODY | HS §2c |
| WRITE THE DOCUMENTS BEFORE THE VERIFICATION RUN | HX §3 |
| READ THE ROWS OF `ps`, NEVER A `grep -c` | HX §3 |
| RE-VERIFYING A CENSUS ENTRY MEANS DIFFING WHAT FEEDS THE ARM, NOT THE ARM'S OWN LINE | HG §1b |
| A SUPERSESSION IS A CLAIM, AND IT IS DRIVEN LIKE ONE | HG §2a / HH / HI / HJ |
| A BATCH RE-READS THE REFERENCE CLAIMS THAT NAME WHAT IT TOUCHED | HY §6 |
| A LIVE COUNT IN A REFERENCE POINTS AT THE INSTRUMENT THAT PRINTS IT, OR CARRIES ITS BATCH | HY §6 |
| A CENSUS A LATER BATCH WILL BE PRICED AGAINST IS KEPT, NOT JUST COUNTED | ID §0.6 |
| A BRIEF STATES WHAT A BATCH INTENDS TO TOUCH, NEVER WHAT IT DOES NOT | IE §0.6 |
| THE LITERAL SWEEP RUNS BEFORE THE PREDICTION, NOT AFTER IT | IE §0.5 |
| THE LITERAL-DIGIT RULE IS A BASELINE, NOT A GATE | CP §3, moved at II §4 |
| EK'S INERTNESS CLAIM ENDED AT EZ AND CAME BACK AT FN | EZ / FN, moved at II §4 |
| A CENSUS OF READERS COVERS WHAT A BATCH MOVES, NOT ONLY WHAT IT DELETES | II §0.7 |
| PLAYER-FACING TEXT THAT STATES A NUMBER READS IT OFF THE CONSTANT, OR AN INSTRUMENT ASSERTS THE TWO AGREE | II §0.7 |
| A NEW GATE's OWN SOURCE IS READ BY THE GATE-SOURCE READERS BEFORE THE ACCEPTANCE, NOT BY IT | IJ §0.4 |
| AN INSTRUMENT THAT CANNOT READ A DEFECT IS NOT AN INSTRUMENT | IK §0.12 |
| RETIRING A TRUE CLAIM IS THE SAME DEFECT AS KEEPING A FALSE ONE | IM §0.4 |
| A FACT ABOUT A FIELD's REACH IS READ AT THE FIELD's READ SITES, NEVER AT ITS WRITES | IM §0.2 |
| A GATE THAT SELECTS ITS SUBJECT BY A SUPERLATIVE NAMES THE SUBJECT IT PICKED | IM §0.8 |
| A DRIVE IS A PROOF OF THE PREDICATE ONLY WHEN THE PREDICATE CHOOSES WHAT IT DRIVES | IN §0.7 |
| A CENSUS BUILT FROM A SWEEP IS BOUNDED BY THE SWEEP's PATTERNS, AND IT IS RE-RUN AFTER ITS REPAIR PASS | IO §0.10 |
| THE STATE ARCHIVE TAKES THE NEWEST CUT FIRST | IO §7 |
| A CUT INSIDE TWO STANDARD ERRORS IS NOT A MEASUREMENT, IT IS A TIE | IP §0.4 |
| AN INSTRUMENT'S OWN FIDELITY IS A PREMISE OF EVERY MEASUREMENT IT TAKES | IP §2 |
| A GUARD ON A KEY A SAVE BRINGS IN IS PROVED BY TWO ARMS | IQ §4 |
| A SCRATCH COPY ASSERTS ITS OWN PROJECT NAME BEFORE IT LAUNCHES ANYTHING | IQ §7 |
| A CLOSE THAT IS GATED ON ITS OWN INSTRUMENT CAN DEADLOCK, AND A BATCH IS NOT DONE UNTIL ITS CLOSE HAS RUN | IR §0.8 |
| A CENSUS's OWN LESS-THAN-FULL-CONFIDENCE ROWS ARE DRIVEN BY THE NEXT BATCH THAT TOUCHES THAT CENSUS | IS §3b |
| A WINDOW ASSERTS IT ENDS INSIDE ITS OWN SUBJECT, AND A POSITIONAL PICK ASSERTS IT PICKED WHAT ITS PREDICATE NAMES | IT §3b |
| AN ALARM's BAR IS SET BY THE THING IT IS ALARMING ABOUT, AND STRUCTURE IS FENCED | IT §4 |
| A LATENT DEFECT THAT NEEDS A WRITER GETS A GATE THAT REDS WHEN THE WRITER APPEARS | IT §7 |
| WHEN A RULE AND ITS OWN GATE CONTRADICT, THE CODE DECIDES | IV §0.4 |
| A BATCH READS `docs/state.md` AGAINST ITS FINISHED WORK: THE CLOSE-READ | IV §0.1 |
| A BATCH RUNS THE FLOOR OF ITS LANE | JT §1 |
| A CHECK THAT HAS PASSED EVERY BATCH FOR TEN BATCHES IS A CANDIDATE FOR RETIREMENT, AND EVERY REPORT NAMES ITS CANDIDATES | JT §1 |
| AN INSTRUMENT READS THE BATTLE SCRIPT AS ONE TEXT, THROUGH `battle_source.gd` | LR |

## THE COMBAT RULES LIVE IN `docs/combat-rules.md` (STANDING, SET AT GR §2, RULED BY THE DESIGNER)
> **THIS FILE IS STILL THE ONE A BATCH MUST READ. `docs/combat-rules.md` IS A REFERENCE IT POINTS AT,
> AND IT IS OPENED WHEN A BATCH CHANGES HOW A FIGHT RESOLVES** — the damage door and the attribution
> frame, the status door and what a status carries, the crit roll, a multi-hit's charges, the
> collections a loop walks and the enemy's declared turn. **It holds the rules that are about that
> and about nothing else.**

- **THE SEAM IS WHAT A RULE IS ABOUT, AND IT WAS TAKEN AT THE SUBJECT BATCHES READ LEAST.** FU §1
  named the subject seam once the instrument seam was spent, and the designer ruled it at GR with this
  file past its ceiling since GP. **Of the subjects large enough to be a seam, combat law is the one
  the fewest batches wrote into since FF**; card, engine and rune law were each written into by more,
  so moving any of those would have sent more batches to two files. **That is the test for any later
  subject split: the subject a batch reads least often, never the largest one.** The measurement is
  `docs/reports/GR.md` §1.
- **A RULE ABOUT A FIGHT THAT IS ALSO ABOUT A CARD, A RUNE, AN ENGINE, A TALENT, THE LADDER OR THE RUN
  STAYED HERE.** That is the tiebreak's surviving half — *where a rule does both, it stays here* — run
  across the subject seam, and it kept half of combat law in this file: the skill check with its two
  children, the Sharpshooter's sequence, removing a skill check, the recast refusal with the two
  rules under it about its table and the bot, and the companion's blow. Each one's second subject is
  named in `docs/reports/GR.md` §1.
- **THE INDEX HAZARD ABOVE BINDS THIS INDEX TOO.** The rows below are heading text, so a pin can
  resolve on one while the rule it names is gone: **pin a moved rule against `docs/combat-rules.md`.**
  `check_ff` §4 sweeps both indexes for a pin that resolves only inside one, and its §5 asserts that
  every row below names exactly one heading in that file and that no line of a rule there also
  stands here.

**WHAT IS IN THE COMBAT RULES** — nine blocks, in the order they stood here:

| | |
|---|---|
| THE CLAMPED CALL SITES, AND WHY `update_status` IS NOT CLAMPED | CP §0 |
| HARD CONTROL LANDS ON A BOSS ONLY ONCE IT IS BROKEN | CR §1 |
| ENEMY INTENT: ONE DECLARED-ACTION STORE, THREE RE-VALIDATION BRANCHES | BL §1 |
| THE RECAP LEDGERS AND THEIR BOUND | BL §2 |
| CRIT CHANCE ABOVE A CERTAINTY BECOMES CRIT MULTIPLIER | EW, rate ruled at EX |
| CHARGES AND ON-HIT EFFECTS COUNT HITS, NOT CASTS | BR §1 |
| A STATUS IS APPLIED WITH ITS `src` | DI |
| `heroes` DOES NOT CONTAIN THE COMPANIONS; `companions` DOES | DJ §1 |
| A WIDENING IS DONE WHEN THE EFFECT ARRIVES, NOT WHEN THE COLLECTION WIDENS | DK §1 |

## Working agreement (user's standing rules)
- User is a beginner coder: explain plainly; Claude writes all code; user is
  the designer + playtester. Iterate on their feedback each session.
- EVERY design change: (1) update `docs/master.html` (current truth) and bump
  its "Last updated" timestamp; (2) add an entry to `docs/changelog.html`
  (newest first); (3) **the `.docx` exports STAY STALE — do NOT rebuild them
  (ruled by the designer at FG, recorded at FH §4, written here at FN §3)**;
  (4) add a short "why" entry AT THE TOP of docs/design-notes.md — newest
  first, which is that file's own header — rationale only, not instructions.
  - **THE WORD *append* STOOD HERE UNTIL GY §2 AND IT SENT SIX ENTRIES TO THE
    FOOT.** Step (2) says *newest first* and step (4) said *append*, so the
    contrast read as an instruction, and GK, GM, GN, GO, GV and GW each wrote
    their rationale below nine thousand lines of older notes where a reader
    following the header will not find it. **Nothing asserts on position** —
    the three suites that read that file ask only that their own batch is
    named — so the drift was silent for six batches. The position is stated in
    both steps now, and in `docs/ways-of-working.md`'s merge table, which said
    *Append-only* for the same reason.
  - **THE REASON, RECORDED WITH THE RULE SO THE REBUILD IS NOT RE-PROPOSED AS A
    FIX.** `docs/build_docs.py` reads `docs/changelog.html` by relative name,
    and that file is **the RECENT HALF only** — the changelog has been cut six
    times (BZ at BO/BP, CX at CN/CO, DV at DF/DG, FG at EP/EQ, GZ at FS/FT, IZ at HR/HS) and everything
    older lives in `DoD-archive/changelog-archive.html`. **Rebuilding would
    overwrite `DoD Changelog.docx` with the recent half and drop the rest**,
    which is not a stale export becoming fresh; it is an archive being
    destroyed. **The archive is the archive.** The `.docx` files are dated
    2026-09-06 and are expected to stay behind the HTML.
  - **THE SCRIPT IS KEPT AND IS NOT DELETED.** `docs/build_docs.py` still
    resolves and still works; the day the changelog stops being cut, or the day
    the exporter learns to concatenate the archive first, the rebuild comes
    back. **A tool that is not run is not a tool that is wrong.**
  - **AND THE RULING LIVED IN A CLOSED REPORT UNTIL FN.** `docs/reports/FH.md`
    §4 carried it and nothing else in the tree did, while this step said the
    opposite — **a closed batch report is a file class no instrument
    reads and no sweep covers**, so a rule contradicted only there is a rule a
    future batch follows. FL §2c found it; FN wrote it here.
- master.html shows ONLY what is currently in the game (user rule 07-20):
  no vault lists, no "was/now/moved/reworked/renamed" notes, no decision
  dates — change history belongs in changelog.html alone.
  - **`master.html` SAYS WHAT THE GAME IS. A CLAUSE ABOUT WHAT IT WAS, OR WHY, GOES TO `design-notes.md` OR
    GOES (ruled at IR's brief §0.6, the designer's).** The stamp stays: it is the freshness marker, not history.
    **The reason is the shape, not a count**: a sentence about what the game is gets re-read by every batch that touches
    its mechanic, and one about what it was is re-read by nobody, so it rots by construction. **AND THE TEST IS *IS THIS
    RE-READ* — THE RULE's OPERATIVE HALF (confirmed at IT §0.2, the designer's)**, never *is this a rationale*: a card's
    role and its *Builds with:* line are re-read by every batch that touches the card, so they stay; history is not, so it
    goes, with the reasoning fused to it; reasoning in the present tense stays. A clause carrying reasoning worth keeping
    moves rather than dies (IS §6 took the strip; the moved reasoning stands in `design-notes.md`).
    · **THE STRIP WAS PREVENTION, NOT REPAIR (IT §0.2, the designer's).** Of IQ's 171 false facts in this document, 10 sat in
      a history clause, 22 counting a present-tense fact stamped *now* or *since*, and **140 in plain present-tense prose**
      (IS §6's measurement). So its falseness is a maintenance problem, not a structural one, and **the structural answer
      is a figure behind a door**: `check_iq` §2 reads its figures against the field or the constant that decides them —
      the card catalogue's own since IT §2. A batch does not read the strip as the defect fix it was not.
- Terminology: damage against the Break meter = "Break damage (BD)" everywhere.
- **DO NOT ASK. DECIDE, AND SAY WHAT YOU DECIDED (STANDING, SET AT JC, THE DESIGNER's WORD, GIVEN TWICE).** JB asked seven times and the
  answer was the recommendation seven times out of seven: the asking cost a conversation and changed nothing. **Nothing waits on a reply**:
  no step of any brief is blocked on one, and a brief that seems to need one got a premise wrong, which is what the report's premise table is for.
  *A balance decision is not taken: it goes before the designer with its options (the last bullet below); that its build waits on
  the answer is KA's reading.*
  · **A PREMISE THAT TURNS OUT FALSE**: when a card, a rule or a measurement has to change because of one, change it the way you would
    recommend — a figure excepted, which goes before the designer (the last bullet below) — and write down what you changed and why. Those are findings with an obvious answer, not preferences.
  · **A CHOICE THAT IS GENUINELY THE DESIGNER's AND CANNOT BE UNMADE INSIDE THE BATCH**: take the recommendation anyway and put it in NEEDS A
    RULING — what you took, what the alternative was, and what reversing it would cost. **A ruling owed is not a batch stalled.** A
    balance decision is not taken this way: it is laid before the designer with its options (the last bullet below).
  · **THE BRIEF STAYS WRONG WHERE IT WAS WRONG**: correcting a premise in flight does not shrink the premise table. Every departure is
    still named there and in FOUND AT.
  · **IT SETTLES WHO DECIDES IN FLIGHT, NOT WHAT A BATCH MAY AUTHOR**: a batch still authors no rune, and still applies no fold that moves a
    magnitude on its own judgment; what those two rules keep from a batch it reports, as they say. *(This clause is JC's reading, not the
    designer's words, and JC's NEEDS A RULING asks.)*
  · **THE WORD REMOVES THE QUESTION, NOT THE RULING (JD §0.3, the designer's, who kept the clause above as it was written).** A premise breaking mid-batch is a **correctness** question and
    belongs to whoever is holding the code. A rune's text or a magnitude is a **taste** question and belongs to the designer. The word does not move the second kind; it only stops the first
    kind from waiting. *Break has no rate* forced a mechanic to be invented mid-batch, and it was, and it was right, which is correctness; authoring Fractured from nothing would not have been.
  · **EVERY BALANCE DECISION IS THE DESIGNER's, AND IT GOES IN FRONT OF THE DESIGNER WITH OPTIONS (KA, the designer's word, given
    mid-batch):** *"make a note that i will handle all balance decisions, you only need to run sim to test your code. when a
    balance decision is made,  palce it infront of me with options"*. So a batch decides no balance figure on its own judgment and
    takes no balance recommendation as its own: it lays each before the designer with its options, and a figure the designer has
    ruled is built as ruled. **The sim tests the batch's code** — that a change does what it says and breaks nothing — **and decides
    no figure.** *KA's reading, not the word's letter: what counts as balance (a figure, a magnitude, a price, a cooldown, a
    re-tune); the recommendation first among the options; nothing built on an open balance question until it is answered; a figure
    a ruled derivation reads off a measurement (IX §3's grades) is that ruling applied, and the batch reports the move. And a rune's
    rule and text stay RUNE CONTENT IS WRITTEN WITH THE DESIGNER's, never offered as options, while its figures go before the
    designer with options once the designer has written it — ruled so at KB, KA's ruling 4 (a), the designer's.*
    **AND BALANCING WAITS UNTIL THE CORE SYSTEMS ARE IN (the designer's word, 1 December, after KQ):** *"dont worry about
    balancing ,we need to get all the core systems in before we do any balancing"*. So a batch proposes no balance read and lays
    no balance question before the designer until the designer says the core systems are in, and the balance questions already
    put stand parked, not owed (`docs/state.md`). *KR's reading, not the word's letter: a figure a new system cannot be built
    without is put with the system's own options, as KR's share was, and left for tuning; the sim still tests the code.*
- **A FOLD, A RENAME OR A REFACTOR THAT CHANGES A MAGNITUDE IS A DESIGN CHANGE. IT GOES TO THE
  DESIGNER AS A REPORT AND IS NEVER APPLIED ON THE BATCH'S OWN JUDGMENT (STANDING, SET AT BATCH
  CQ §6).** The rule exists because of CN §3: removing the timing bar from 113 abilities orphaned
  their Perfect bonuses, and folding each one into its base effect was mechanically correct and
  locally reasonable at all **105** sites — an orphaned bonus genuinely has nowhere else to go.
  It still **moved 105 magnitudes nobody chose**, **undid one explicit decision** (Elevation: the
  designer picked 2 Faith with a raised cost over 3 at CG, and the fold made it 3), and
  **converted eighteen timed buffs into permanent ones** by pushing their duration to or past
  their own cooldown — a class of change that is invisible in a diff of magnitudes.
  **THE BATCH THAT FOLDS IS THE ONE LEAST ABLE TO SEE THIS**, because each individual fold looks
  like tidying; only the census shows the size of it. Report every one, revert only where the
  change overwrote an explicit, recent decision, and leave the rest for the designer.
- **"IS THERE ANYBODY THERE TO PRESS?" IS ONE QUESTION, ASKED IN ONE PLACE (STANDING, CQ §1).**
  `battle._nobody_can_press()` is `sim or autoplay or DisplayServer.get_name() == "headless"`.
  `sim or autoplay` names the two BOTS, **not the absence of a player**: a hand-driven suite is
  neither, because it sets `Run.active` and clears `sim`/`autoplay`/`sim_run` precisely to get
  the real battle path. Four suites (al, bp, br, bw) hung for five batches on
  `_defensive_brace`'s `else` branch awaiting `_skill_done` — a signal only a key press emits —
  at zero CPU, mid-battle. **A Profile flag is not a bot guard**
  either: `check_cm_live.gd` set two by hand, which is one file knowing about the trap. **Any
  future headless modal will hit this.**
- **ALL PLAYER-FACING TEXT IS WRITTEN TO `docs/text-standard.html` (STANDING, SET AT BATCH CJ).
  EVERY BATCH FROM CJ FORWARD, INCLUDING TUNING THAT COMES OUT OF PLAYTESTING.** Ability
  `description` and `perfect_text`, `passive_desc`, status/chip text, talent nodes, runes,
  relics, glossary, and master.html's tables. The load-bearing rules:
  · **HERO AND ALLY ARE THE ONLY TWO WORDS, AND THAT LAW IS THE STANDARD's §4.9 (MOVED AT JE §3, THE DESIGNER's).** A card that says
    *hero* or *ally*, a pick on the hero side and the word *party* are written to §4.9 and §4.9b, which holds what this file held
    as its own block; the block's history is in `DoD-archive/state-archive.md`.
  · **~~TWO TIERS~~ — SUPERSEDED AT BATCH CL §1. DO NOT APPLY IT.** The rule was: draft screen
    and glossary may show percentages and formulas, everywhere else may not, because mid-combat
    surfaces could not show arithmetic. **CL DELETED THE SPLIT by removing its premise** — a
    percentage is now followed by its computed value in parentheses (`20% of maximum health
    (34)`) on every surface, so the player is never asked to compute anything AND the formula
    stays visible so scaling stays legible. One rule, everywhere. `text-standard.html` §1 was
    REWRITTEN rather than appended to, on the brief's instruction: a superseded rule left in
    place is how BY's "quote only gates 1 and 3" survived twelve batches. **This bullet is kept
    only as a pointer, because the two-tier phrasing outlived its own deletion here for three
    batches** — it is the thing to check when a rule looks like it contradicts the standard.
  · **THE PARENTHETICAL IS COMPUTED AT RENDER TIME AND NEVER AUTHORED (STANDING, CL §1).**
    `Classes.resolve_values` expands a token; **a literal digit inside parentheses in any
    authored field is a defect**, because typing one creates a second copy of a number that can
    drift from the code — the exact failure `text-audit.html` exists to catch. Four resolution
    cases: a *final* percentage resolves to the resulting TOTAL **on chips only**; volatile
    stats resolve live and are allowed to move between reads; where there is nothing to resolve
    against (glossary, a draft card with no target) the percentage stands alone with **no
    placeholder and no dash**; and resolution follows **the owner the prose names**, which is
    why §4.2's name-the-owner rule has to be right before the wiring is.
  · **A FIGURE THE CODE HOLDS IS READ, NEVER RETYPED (IJ §2).** An authored text that states a
    number a constant or its own entry holds writes a token — `{=Battle.VESPERS_PCT*100}`,
    `{=@damage}`, `{=@damage*Ability.GRADE_DMG_MULT.perfect}` — and `Classes.resolve_figures` reads
    it at the door a surface reads the text by: `Ability.make`, `Runes._load`, `Glossary._load`,
    `Classes.engine_desc`, `Talents.desc_for` and `Relics.desc_of`. A table the code holds formats
    its figure inside its `const`. **A token anywhere else prints raw; one naming nothing stays
    visible and errors.** A figure no constant decides is pinned to the code that does
    (`check_ij` §3). HO §0's rule below is untouched: a card still names no OTHER rule's figure.
    **A COUNT A DOOR CAN COMPUTE BELONGS BEHIND A DOOR, NOT DELETED (IY §0.5, the designer's).** A count a text states that the
    code can count off a table it holds — how many modifiers a band holds — is no constant, so it is a `figure_` function of a
    figure source taking nothing (`{=Run.figure_modifiers_dealt_beneath_top}`), which `Classes.figure_value` calls at the door:
    the sentence is true forever instead of losing its count and being vague forever. **A count only a door can compute is not
    a reason to strike it.**
    **A PIN IS AN ANSWER, NOT A BACKLOG (IU §0.4, the designer's).** A pin asserts that the text and the code agree,
    so a pinned figure cannot be false without reddening: `check_ij` §3's pins (438 at IT) are a maintenance cost, not
    a correctness risk, and they stay pinned. **A FIGURE A BATCH RE-TUNES GETS A CONSTANT THEN** — the pins shrink as
    the game is tuned, which is exactly when a door pays and a pin costs.
  · **A FIGURE IS NAMED FOR WHAT IT IS, AND TWO EQUAL LITERALS ARE USUALLY TWO CONSTANTS (IT §2a, the designer's).**
    **TWO LITERALS WITH THE SAME VALUE ARE ONE CONSTANT ONLY IF A RE-TUNE WOULD MOVE BOTH; OTHERWISE THEY ARE TWO
    CONSTANTS THAT HAPPEN TO BE EQUAL** — a Good and a Perfect figure are two; a recast table's copy of the same write is
    one. The name says what the figure IS, the card first (`MOCKING_BLOW_TURNS`, `UNBURDEN_CUT`), never where it is used;
    where one figure genuinely belongs to two effects it is one constant, and the batch names the pair and why they move
    together (Killing Frost's freeze and the Chilled pile's ceiling are `BattleUnit.CHILLED_FREEZE_STACKS`). **The test is
    a re-tune**: move the constant at its source and only the texts that should move, move. **And `docs/master.html`'s
    card catalogue reads its figures through the same doors** — `check_iq` §2f holds every figure its *What it does*
    cells state against the field or the constant that decides it, so a figure stated there with no door reds.
  · **A CONSTANT A TEXT READS HOLDS THE FIGURE THE TEXT STATES (IU §0.1, the designer's).** **EVERY `+ 1`
    BETWEEN A CONSTANT AND ITS TEXT IS A SECOND COPY OF ONE RULE**: a re-tune moves the text by the right amount
    only if the arithmetic in the text matches the arithmetic at the apply. So the constant holds the card's figure
    and the apply reads it bare; a second reader that genuinely wants another value derives it at its own line, and
    only where deriving is wrong does the constant get a name for what it holds instead. IT found nine one under
    their card; IU re-valued all nine, no read wanting the lower value (`check_iu` §3 reads each card through its
    door, drives each cast and reds on a `+ 1` beside the name).
  · **The player must never be asked to do math while choosing an action.** This half of the
    old rule SURVIVES CL and is the reason the parenthetical exists. The battle tooltip already
    computes damage/BD/cooldown/initiative/Perfect, so a description restating them in
    arithmetic is still a second copy of a number the renderer has.
  · **NO DESIGN RATIONALE ON A CARD, EVER — it goes in `changelog.html`.** Flavor is welcome:
    ONE short clause, mechanically empty, removable. If it could be mistaken for a rule, cut it.
  · **No pronouns** ("Loses 20% of current health", not "he loses"/"you lose"). **Always name
    whose percentage.** **`(Perfect: X)`, the value alone.** **Keywords capitalised — Break
    matters most.** **Never a bare "3 turns"** (duration vs cooldown). **State what a second
    cast does** whenever one is possible.
  · **LINE CEILING 44 CHARACTERS, MEASURED not guessed** (Open Sans SemiBold at font 11 in the
    258px draft card; 45 is where it overflows). **`check_cl_width` reports the ability corpus
    against it every battery.**
  · **A STATUS'S CHIP TAG IS ITS OWN (HU §4).** No two statuses show the same letters on a chip — **a
    counter's letters included**: Bleed's `Bl<n>`, Chilled's `C<n>` and Faith's `Fa<n>` own their
    letters, and a fixed tag that reads as one of them is the collision (Blighted's `Bl` beside
    `Bl37`). A chip that leads with a signed value (`+12%`) is a value, not a tag. **The designer
    had Frostbite's and Frostbind's `Fb` and Blighted's and Bleed's `Bl` re-tagged and the rest
    swept for; the sweep found eleven more shared tags (Slow Burn's `SB` three ways), and the
    rarer status of each moved — fourteen re-tagged in all.** `check_hu` §4a
    walks every tag and every counter; **not `BD`** (Break damage's shorthand, CG §3) **and not
    `Ru`** (Rupture's). **AND CASE DOES NOT TELL TWO TAGS APART (HV §1, ruled by the designer)**: a
    chip is read at a glance on a small sprite, not parsed — Snare Line's `SL` beside Slowed's `Sl`,
    both a Hunter's and both on one enemy, decided it — so §4a's walk sets case aside, and the rarer
    of nine such pairs moved.
  · **`\n` IS LOAD-BEARING IN TOOLTIPS AND MUST NOT BE STRIPPED THERE.** No tooltip autowraps:
    Godot's default does not, and LQ's keyword hover (`scripts/rich_tip.gd`, the one override of
    `make_custom_tooltip`) is unwrapped on purpose — strip the breaks and a
    322-char description renders ~2000px wide. The no-`\n` rule applies TO `passive_desc` where it
    renders in an autowrapping label — the hero sheet and the spec screen flatten its breaks as they
    render it, and the field keeps them for the chip tooltip, which does not autowrap; removing them
    from ability descriptions needs a custom tooltip that wraps FIRST, which is a code batch.
  · **THE CODE'S FIELD IS AUTHORITATIVE — master.html is corrected toward it, never the reverse.**
    **THE TWO ARE NOT THE SAME STRING: of the draft ability rows in master.html, ZERO carry the
    code's sentence** (independently authored, median 3.0x longer). **Do not calibrate "how the
    cards read" from master.html — it is text no player has ever seen.**
  · **AND WHEN A CLAIM OF FACT IS CORRECTED, SWEEP FOR EVERY COPY OF IT — THE DOCUMENT IS ONE
    SURFACE OF THREE (Batch EH §2).** BP corrected *"Guard Change is the only stance swap in the
    game"* in `PROTECTED_CORES`'s `why` and left the identical sentence **twice in `master.html`
    and once in a `classes.gd` comment one screen above the line it fixed**, where all three sat
    for nineteen batches. **EH FOUND `master.html`'S FACTUAL PROSE ASSERTED BY NOTHING**, proved by a
    two-armed control at EH: putting the false sentence back leaves all five of its readers green,
    while breaking a literal a suite demonstrably reads turns `test_batch_ah` red. **A false claim
    in that document does not decay and is not caught; it is only ever found by someone looking.**
  · **A SECTION BEING CURRENT IS NOT EVIDENCE THAT THE SECTION ABOVE IT IS.** EH found `master.html`
    §6b fully swept for EG's slot ladder and the bench, and **§6a — fifty lines up, describing the
    same mechanism — still saying "There is no cap and no swap step" and "a full run ends at
    core + 3 + 2 = 6 abilities", which BO §2 made false**. A batch sweeps the section it is writing
    in. **Sweep for the MECHANISM across the document, not for the section you edited.**
  · `docs/text-audit.html` is the REPORT of what is currently non-conforming, in three buckets,
    and **IT NOW HOLDS TWO PASSES**: Batch CJ's over abilities, runes, statuses and the length
    ceiling, and **§CK at the foot** over the 93 glossary entries, all enemy text and all event
    text. **Bucket 1 first: polishing the grammar on a wrong description makes it read more
    confidently while staying wrong.**
    · **CJ'S TWO BUCKET-1 ITEMS ARE BOTH CLOSED BY BATCH CK, AND SO IS ITS LARGEST BUCKET-2
      ITEM.** (1) **The Warrior ability is `Ironclad` now, not "Iron Will"** — the name its own
      status id always carried; **the WARDEN TALENT keeps `iron_will` and keeps the name Iron
      Will**, and master.html §4.6 carries two rows where it carried one. **Do not "restore" Iron
      Will to the ability; the collision is what was fixed.** (2) **Battle Shout's registry
      fallback carries NO NUMBERS** — stripped rather than corrected, because there is no single
      number that is right across nodes 0/1/2. **Do not put a magnitude back into it.**
      (3) **The draft card renders the computed block** — see the CK §1 standing reference below.
    · **§CK's OWN bucket 1 is CLOSED**: the end boss's `Regalia` is castable, and its description
      names the mechanic it resolves.
- `addendum.html` is RETIRED (frozen history; do not update it). **Batch BZ moved it out of
  `docs/` and BATCH FH BROUGHT IT BACK INTO THE REPO** at `res://DoD-archive/addendum.html`; it is
  not `docs/addendum.html` and it is not outside the repo any more.
- User drops new assets in `../imported files/` — always check there.
  New character sprites follow the spec in `~/Documents/.claude/agents/sprite-artist.md`
  (96x96 frame strips, ~72 px characters shown at 2x, named `Name_Idle/Walk/Attack01/Hurt/Death.png`);
  the old Soldier-format 100x100 rule is RETIRED. Work-in-progress art lives in
  `assets/sprites/test/` and is not wired into the game until the designer says so.
- Commit AND PUSH (origin/main) after each change batch. **A MERGE BATCH PUSHES TO THE MERGE
  BRANCH INSTEAD, AND CONFIRMS THAT BRANCH'S REMOTE AGAINST LOCAL HEAD — the rule and the
  per-file conflict conventions live in `docs/ways-of-working.md` and are not restated here
  (FQ §2).** Launch the game for playtesting via
  `/Applications/Godot.app/Contents/MacOS/Godot --path <this dir>` (background,
  watch stderr for errors).

## EVERY BATCH WRITES ITS REPORT INTO THE REPO (STANDING, SET AT BATCH CW §3)

**`docs/reports/<CODE>.md`, committed with the batch.** Same content as the chat summary — what
shipped, what was measured, what was found and not fixed, what needs a ruling — but committed,
so it arrives through the knowledge sync instead of being hand-copied into a chat window. *(On the merge branch it does not: the
synced copy stops at Batch GI, and the designer forwards the report — FOUND AT JT in `docs/state.md`.)*

- **THE COPYING IS WHAT THIS REPLACES, AND IT HAD ALREADY LOST THINGS.** CL's overflow
  measurement was written into `text-standard.html` §4.8 and then reported as missing. **A report
  that says something is absent when it is present is harder to catch than an absence** — nobody
  goes looking for a thing they have been told is not there.
- **THE FILE IS THE REPORT, NOT A SUMMARY OF IT.** Do not write a short version here and a long
  version in chat. If it is worth telling the designer, it goes in the file.
- **A RULING THE BATCH NEEDS GOES UNDER ITS OWN HEADING**, so the designer can answer without
  reading the rest.
- **RETROFIT NOTHING.** Reports written before CW stay where they are.
- **A LETTER WHOSE BRIEF WAS AUTHORED AND NEVER RUN IS SPENT, AND THE NEXT BATCH SAYS SO IN ITS CHANGELOG ENTRY**
  (CC at CD §3, CF at CG §0, GD in GE's report; **HM was folded into HL**, HL §0): a gap between letters is not a lost batch.
- **A REPORT DOES NOT SHIP WITH AN UNSUBSTITUTED TEMPLATE TOKEN (STANDING, SET AT HU §0, the designer's).** Grep the
  finished report for `@@` before it is written out. **The verdict is what the next batch is built on; a report without one
  has not reported.** `docs/state.md` is held to the same grep, for the same reason.
  · **AND THE DRAFT STAYS IN THE SCRATCHPAD UNTIL ITS VERDICT IS IN (HU's addition, not the designer's words).** ~~Nothing in
    the tree reads `docs/reports/`, so landing a report before its run buys nothing~~ *(false since `check_jc` §3,
    `check_iu` §8, `check_jr` §2 and `check_jt` read it — struck at JT §1)* — and a draft in the tree is read as the
    report. HT's, with its verdict, its acceptance paragraph and its count of copies still tokens, stood in the working tree
    for the whole acceptance run and was read there; the file it committed carried none (`docs/reports/HU.md` §0).
  · **AND A SECOND GREP, ON THE SAME FINISHED REPORT, ASKS FOR ITS CLOSING BLOCK (JT §1, the designer's).** A report whose last block is not
    headed *WHAT THE NEXT DECISION RECORD OWES*, naming the lane, what was decided, what it was written from and the open
    questions, has not reported either, and it does not land. What the block holds is `docs/ways-of-working.md`'s;
    `check_jt` reads the newest report for it every battery, the backstop a batch late if this step is skipped.

## THIS FILE IS MEASURED IN KiB, AND THE CEILING IS 580 KiB (STANDING, RULED AT EE §1, RAISED AT FU §1, GY §1 AND HN §1, AT HY §2 OVER HN's OWN RULING, AND AT KC §1 OVER HY's NEXT-MOVE SENTENCE)
> **`CLAUDE.md` IS MEASURED AS A SIZE, NEVER AS A SHARE OF THE SYNC, AND THE CEILING IS 580 KiB.**
> **When it is reached the answer is a SPLIT. It is never a prune.** The 3%-of-sync target this
> replaces is retired: three readings killed it and all three are recorded below, so nobody derives
> it again.

- **A TARGET YOU CAN MEET BY COMMITTING AN UNRELATED FILE IS NOT MEASURING DENSITY.** ED cleared 3%
  **without removing a byte** — the file GREW that batch — because the denominator grew, and 296 KiB
  of that growth was the pin manifest ED itself added. The numerator is inside the denominator, so
  writing a rule moves both; **the share was never a property of this file.**
- **AND THE PRUNE HAS NOW FAILED TWICE, MEASURED.** DZ cut **51.18 KiB** at the cost of a whole
  batch and the ratio was back over target **two batches later**. ED then read every never-cited
  block and retired **NONE** — zero dead rules, zero surviving narrative, two stale NAMES repaired.
  **There is no dead weight to cut, and that has been tested rather than judged.**
- **NEVER-QUOTED IS NOT DEAD.** "Neither asserted nor quoted" is a fact about citation, not about
  load. **Nobody quotes the rule they are obeying**, so a well-obeyed rule and a dead one produce
  identical evidence under a citation count. **Do not prune this file by a reference count.**
- **THE 580 KiB IS DERIVED, NOT CHOSEN — BY EE's OWN METHOD WITH CURRENT INPUTS, ON ITS SIXTH RUN
  (ruled by the designer at FU §1, GY §1, HN §1, HY §2 and KC §1).** The FLOOR is measured, and since GY it is
  this file's own reading rather than a past split's: **three audits have found nothing dead in it**
  — ED read all 43 never-cited blocks and retired none, FF classified all 105 by what each binds,
  GR classified all 113 by subject — so a rules-only reading of this file IS its reading, which is
  the bullet below's *a ceiling derived from a file's own size moves with the file*. **KB's close
  was 506.19 KiB (518,341 B)**, read at KC before it wrote a byte (HY's run read HX's, 437.19 KiB). The HEADROOM is measured, and it is
  the term nobody should quote without re-measuring:
  the largest single-batch growth on record is **+8.10 KiB**, and **a ceiling within one batch's
  reach fires on whoever writes the big batch rather than on the file's condition**, so it is ten
  of those. 506.19 + 80.99 = 587.18, **stated as 580 and rounded DOWN** — a ceiling above its own
  derivation is one nobody trusts.
  · **THIS WAS THE CEILING'S THIRD RE-DERIVATION (HN's, AT 470), AND HN §1 RULED THAT A FOURTH IS NOT THE ANSWER —
    SUPERSEDED AT HY §2, BY THE DESIGNER, ON HX's OWN ARITHMETIC. BOTH ARE RECORDED, AND NEITHER IS
    DELETED.** HN's objection was that a re-derivation grows what every batch loads, and its reason
    still stands as the reason a ceiling exists: **every batch pays the full read**, so a ceiling
    that only ever rises is measuring nothing. **HX's trim answered the objection by measurement** —
    the read, this file and `docs/state.md` together, fell 124,894 B, from 890.84 KiB to 768.87 KiB
    (−13.7%), and `docs/state.md` closed HX 108,045 B under this file where it had stood 21,333 B over
    it — so the fifth run was taken on a read already paid down. **A ruling reversed by a measurement
    is the record working, which is why this one is kept beside its reversal.**
    · **AND THE ROOM IS FINITE, SAID PLAINLY.** The two files at their two ceilings — this one at 510
      KiB, `docs/state.md` at its own 380 KiB (HY §3) — were a read of **911,360 B: 857 B under where
      the read stood at HW's close** (912,217 B), the read the trim was taken to relieve. *JJ §1 raised that file's to 440 KiB and JS §0 to 520 KiB,
      the designer's, because the routing bounds a batch's working read of it: the two ceilings were 1,054,720 B at JS and are 1,126,400 B since KC, past where HX
      began, and the ceiling no longer measures the working read, so the sentence that follows is HY's, kept as its record.* The room is
      real and it runs out where HX began; **when it does, the re-measure decides the shape, not a
      sixth run of this arithmetic.**
      *Superseded at KC §1, by the designer (23 November, in conversation: "Yes, raise to 580"): the re-measure ran — HX §0's
      order, closed at IV §0.1 with no index and nothing struck — so the shape was settled, and of the moves put to the
      designer (this run, a subject split, no ceiling) the designer took this run. HY's sentence is kept as its record,
      beside the ruling that reversed it, as HN's is beside HY's.*
    **The next move at HN's ceiling was a recon
    on the file's SHAPE, queued at HN and run at HV** (`docs/reports/HV.md` §3): whether an index plus
    subjects read on demand beats one file with a moving ceiling. **RULED AT HX §0 (the designer's), AND
    THE ORDER IS NOT HV's: the checks a reference is held by first (`check_hx` §1), then `docs/state.md`'s trim, then a
    re-measure — HV's nine-unit pilot waits, and the block index is decided at the re-measure.** **DECIDED AT IV §0.1 (the
    designer's): THIS FILE TAKES NO INDEX, AND NOTHING IS STRUCK FROM IT** — IU §2 read 817 rules against their gates (HELD
    299, PARTLY 229, NONE 284) and 112 of the 120 blocks hold one no gate fully holds, so by the census's own rule nearly the
    whole file is core, and an index whose core is 112 of 120 blocks routes around nothing; `docs/state.md` keeps its own
    (its index section). The reason, so a session that
    finds HV's order does not wonder: `docs/state.md` was the larger file in the same read, with no ceiling, and trimming it
    asks the pilot's question — does taking content out of the required read cost anything — of a far larger population,
    with no rule moving. **GY's rejection of splitting the
    reasoning out (below) stands, and it is not the seam that recon reconsiders.**
  · **THE RECORD THE HEADROOM TERM READS DID NOT MOVE AT GY, AT HN, AT HY OR AT KC, AND EACH TIME THAT WAS
    MEASURED RATHER THAN ASSUMED.** Over EE's own window — the 106 batch commits from DK to HX — the
    largest single-batch growth is still **EZ's +8,293 B**, standing through the 74 batches since
    it; the largest since GR's split, and since FF, is HK's +8,085 B. **KC read every batch commit from DK to KB the same way:
    177 batch commits of 172 batches, still EZ's, and the largest since HY's run is IH's +7,149 B; HY's *106* is a slip
    for 116 (120 commits), where HN's *105 batches from DK to HL* reproduces.** **EB's +8,287 B is the figure
    that went stale**, at GR. A later batch re-running this arithmetic re-measures the term before
    quoting it, and finds it the same way: per-batch deltas of this file across its history, over
    EE's window — **a batch before CW's split wrote a narrative block here** (CB's +30,385 B), so it
    is not a rules-only batch and not the record.
  · **THIS WAS THE METHOD'S THIRD RUN AND THE CEILING'S SECOND RE-DERIVATION, AND WHAT THAT MEANS IS
    WRITTEN HERE RATHER THAN LEFT TO BE NOTICED (GY §1).** EE derived 290, FU re-derived 340, GY
    re-derived 410 — and over the same span the split has been taken three times (EF §2, FF §1,
    GR §2), after CW's split before them. **A file split four times whose ceiling has moved twice is
    a file that grows faster than any structure contains**, and the two instruments say so from
    opposite ends: nothing in it is dead (three audits, zero retirements), and nothing left in it
    comes away cleanly (FF's and GR's measurements). **So the re-derivation is not a retreat and it
    is not a repair — it is the only move the procedure has left that costs less than it buys**, and
    the next one was the same arithmetic on the same two inputs. **HN §1 ran it, and ruled that the
    one after it is not** (the bullet above).
  · **THE ROUNDING COST MORE AT GY, AND IT IS STATED SO IT IS NOT READ AS A SLIP.** EE's 291.49
    became 290 and discarded 1.49; FU's 342.03 became 340 and discarded 2.03; **GY's 417.63 became
    410 and discarded 7.63**, because the derived figure landed just past a ten, so that ceiling
    carried **9.1** worst batches of headroom where EE's carried 9.8 and FU's 9.75. **HN's 474.65
    becomes 470 and discards 4.65, and carries 9.4; HY's 518.18 becomes 510, discards 8.18, and
    carries 9.0; KC's 587.18 becomes 580, discards 7.18, and carries 9.1.** Each is rounded DOWN, which is the rule; the
    multiple is reported so nobody re-derives it in the belief the arithmetic slipped.
  · **THE FOURTH RUN CAME FOURTEEN BATCHES AFTER GY's, AND GY's *24 TO 31* WAS A THIRD TOO LONG**:
    the file grew 1.32 times GY's rate (`docs/reports/HL.md` §7). **From HL's reading the headroom
    under 470 was 76.33 KiB: about 15 batches at HL's +5,269 B, about 19 at the 4,172 B mean of the
    fourteen batches GY–HL, and about 9.7 at HK's +8,085 B — no sooner than 9.4 at the record.**
    These are HN's figures on HN's window; the live reading belongs in `docs/state.md`, per the
    bullet below, and the rate is re-measured before it is quoted. **HN ruled the shape recon owed before
    the file arrived there**, and the arithmetic not the answer next time — the recon ran at HV, and the second half was superseded (the first bullet above).
    **THE FIFTH RUN CAME ELEVEN BATCHES AFTER HN's, and from HX's close the headroom under 510 was
    72.81 KiB: about 18 batches at the 4,077 B mean of the ten batches HO–HX, and no sooner than 9.0 at
    the record** — HY's figures on HY's window, re-measured before they are quoted, like HN's.
    **THE SIXTH RUN CAME 56 BATCHES AFTER HY's, and from KB's close the headroom under 580 is 73.81 KiB: about
    14 batches at JG's +5,329 B, the rate `docs/state.md` projects with; about 56 at the 1,344 B mean of the batch
    commits HZ–KB; about 106 at the 711 B mean of the ten batches JS–KB, written while the file stood 3.81 to 10.92
    KiB under the old bar; and no sooner than 9.1 at the record** — KC's figures on KC's window, re-measured like HY's.
  · **AND A THIRD OPTION WAS WEIGHED AT GY AND REJECTED: SPLITTING THE REASONING OUT. DO NOT
    RE-PROPOSE IT.** Much of this file is reasoning recorded beside a rule *so it is not
    re-litigated* rather than rule that binds — **97.04 KiB across 202 `·` sub-bullets at GX's
    reading**, larger than any subject seam FF or GR measured, so it is a real seam by size and it
    is the obvious next one to reach for. *(The size of the part is here; the SHARE is not, because
    a share and a part between them state the whole, which is the bullet below's rule broken by
    division. The live reading is in `docs/state.md`.)* **It stays.** The reasoning is the thing that
    stops a batch re-proposing a settled question, and a batch only meets it by reading it: moving
    it out of the required read defeats the one purpose it was written for, and leaves behind rules
    whose *why* is a pointer nobody follows until after they have argued. **It is also the half no
    citation count can see** — *NEVER-QUOTED IS NOT DEAD*, above — so the seam that looks cheapest
    under a reference count is the one that costs most.
  · **EE's 290 WAS THE SAME ARITHMETIC ON INPUTS FORTY BATCHES OLD, AND RAISING IT IS NOT A
    RETREAT.** Its floor was DZ's 210.59 KiB, taken before the instrument half left this file, and
    its headroom was ten of EB's +8,287 B. **EZ has since grown the file by +8,293 B — six bytes
    more — so the record the headroom term reads is EZ's now.** **A ceiling with no cut available
    and no seam available is a wall**, and the batch that meets it is the one that discovers this
    mid-write: ED and FF measured that there is nothing to cut, FF measured that there is nowhere to
    move it, and FT reached it with less headroom than one standing rule costs. **Recorded so the
    raise is not read later as a ceiling abandoned.**
- **THE PROCEDURE AT THE CEILING IS A SPLIT, AND IT HAS BEEN TAKEN THREE TIMES (EF §2, FF §1, GR
  §2).** A ceiling in KiB is a ceiling on the READ, not on how many rules the project may hold —
  **splitting caps
  the read without capping the rules, and pruning caps the rules, which is why it was always the
  wrong instrument.** **Take CW's split discipline with it**: both halves name each other by
  path, every suite whose pin moved is re-pointed in the SAME batch, and the halves are asserted to
  re-concatenate byte for byte.
  · **AND FF MEASURED THAT THERE IS NO THIRD SEAM OF THIS KIND. A LATER BATCH AT THE CEILING IS
    NOT LOOKING FOR ONE.** FF classified all 105 blocks by what each BINDS and the residue is
    spent: **roughly three quarters of this file is now rule about what the game may contain**,
    which the tiebreak above keeps here by construction, and FF took what was left of the
    instrument half. **The `STANDING REFERENCE` blocks are NOT the seam this block used to name
    them as** — there are eight of them now, not seven, and the two largest (the protected cores,
    and engine/axis/tag) are the vocabulary every new card is authored against, so the tiebreak
    keeps both. The classification and
    its per-group sizes are in `docs/reports/FF.md` §1 — do not re-derive them from a proposal.
  · **AT THE CEILING THE PROCEDURE IS EXHAUSTED, AND THE NEXT QUESTION IS NAMED HERE SO IT IS NOT
    REDISCOVERED (FU §1; RE-RUN AT GY §1).** Split-never-prune has no seam left of the kind it
    takes, and the ceiling has now been re-derived **five times** (FU §1 at 340, GY §1 at 410, HN §1 at
    470, HY §2 at 510, KC §1 at 580). **No re-derivation was the same move made twice**: every audit of this file has found nothing dead,
    so its next rules-only reading is its own size on the day, and a ceiling derived from a file's
    own size moves with the file. **That is what makes the move repeatable and also what makes it
    cheap — which is the reason to say out loud that it is not free**: each run buys ten worst
    batches and nothing else, and the bullet above says how many that is. **THE SEAM THAT
    EXISTS IS BY SUBJECT, NOT BY WHAT A RULE BINDS.** At FF's classification COMBAT RESOLUTION LAW
    was **66.74 KiB** over 24 blocks and CARD / ABILITY AUTHORING LAW **59.12 KiB** over 21, and
    either could become a reference this file points at, the way `docs/instrument-rules.md` did.
    **It is a real seam and it is not the one FF's tiebreak allows** — the tiebreak keeps every rule
    about what the game may contain in the required read, and both subjects are exactly that — **so
    taking it is overturning the tiebreak for a subject, and that is the designer's ruling.** Both
    figures are FF's, measured on a 280.80 KiB file: re-measure them before quoting them as this
    file's shape.
  · **RULED AT GR AND TAKEN — AND THERE IS NO FOURTH SEAM THAT BATCHES READ RARELY.** The designer
    ruled the subject seam, GR re-measured it rather than quoting FF, and nine combat blocks moved:
    the block near the top of this file names them and says why the other nine stayed. **What is left
    is card law, engine law and rune law — more than half of this file, and each written into by more
    batches than combat law** — and every other subject is small or is mostly one of those three. **So
    the next batch at this ceiling is not looking for a seam either, and both of its moves are the
    designer's**: split a subject batches read often and accept that more of them then open two
    files (rune law is the one that would come away cleanly, and the merge's rune step reads it every
    batch), or re-derive the ceiling a second time, which the bullet above says moves with the file.
    The measurement and the headroom this split bought are in `docs/reports/GR.md` §1 and §5.
    · **THE DESIGNER TOOK THE SECOND AT GY §1, AND THE REASON IS GR's OWN TEST AND NOT EF's RETIRED
      GUARANTEE.** *There are not two files a batch must read* was **retired at GR §2** and cannot
      be the argument any more — this file says so in the instrument-rules pointer block near its top. What rules out
      rune law is the test GR left in its place: **the subject a batch reads LEAST, never the
      largest one.** Rune law is the subject batches read MOST — written into by **10** of the 38
      batch commits since FF, against card law's 7, engine law's 7 and combat law's 4 — so it is the
      worst candidate on GR's measurement, not the best, and the merge's rune step reads it every
      batch on top of that. **A seam that sends the most batches to two files is the one seam this
      procedure must not take**, and the ceiling moved instead.
  · **TAKE A SPLIT AT A MEASURED SEAM, NOT AT A REACHED CEILING (STANDING, EF §2).** EF split at
    52.50 KiB of headroom rather than at zero. **A seam is cleaner measured than reached**, and a
    split taken under a ceiling is a split taken in a hurry — which is the same argument that made
    the prune the wrong instrument.
- **THE 580 KiB BINDS THIS FILE, THE REQUIRED READ, AND ITS FLOOR IS THIS FILE ALONE.** EE's 290 was
  derived on a file that still held the instrument half, so it was conservative for this file alone
  and fired later than its own derivation would have. **FF's post-split reading carries no such
  term**, so that caveat retires with the number it described. **`docs/instrument-rules.md` and
  `docs/combat-rules.md` take no ceiling (ruled at JZ, JY's ruling 14, the designer's)**: a ceiling bounds what every
  batch reads, and those two are opened on demand; EF's arithmetic for one is in `docs/reports/EF.md` §2.
- **DO NOT STATE THIS FILE'S LIVE SIZE IN THIS FILE.** The live reading belongs in `docs/state.md`
  and the batch report. **A file that records its own size changes it by recording it**, which is
  the same shape as *an instrument's corpus must not contain what the instrument rewrites*, in
  `docs/instrument-rules.md`.
- **AND SOMETHING MEASURES IT NOW: `check_fg.gd` §2, EVERY BATTERY (Batch FG).** From EE to FG this
  ceiling had no instrument at all — the number was stated here and nothing ever read the file
  against it, which is how the changelog's own threshold came to be crossed four batches running
  with a green tree. **The gate parses the bar out of the two sentences above, and since FU §1 it
  holds no copy of the number anywhere** — its form check carried the old ceiling as a literal
  until the ceiling moved and took it red, which is the second-copy defect arriving inside the gate
  written against it. It asserts the statements agree; over the ceiling is a printed WARNING, and
  over it by more than the largest single-batch growth on record is a FAILURE. **The reasoning for
  the two arms is FG §2's row in the index above**, in `docs/instrument-rules.md`, written beside the
  changelog's own threshold — its title is not repeated here, because a title repeated in this file
  is a second place a pin can resolve, which is the hazard the index bullet above names. **Reword
  either sentence and the gate says it cannot find its bar** — which is deliberate, and is why the
  wording is load-bearing.

## Repo weight and the knowledge-base sync (STANDING — BY, ACTED ON AT BZ AND CW)
**The number that matters is not the repo, it is the TEXT.** Most of the repo is `assets/` —
mp3/wav/png/ttf that a knowledge-base sync does not ingest. **The sync is the only figure to
watch. Live sizes and percentages are not written here — `python3 claude_md_census.py` prints
them** — they move every batch.

- **THE REPO IS NOT CARRYING DEAD WEIGHT — IT IS CARRYING ITS OWN HISTORY.** BY audited all 219
  tracked files and found exactly ONE dead file, a `.DS_Store`. **That is why every saving since
  has come from moving history out, never from deleting anything.**
- **DO NOT ARCHIVE THE TEST SUITES, AND DO NOT DELETE THEM FOR SPACE.** They are the single
  largest block in the sync and **they must be in the repo to run.** Each encodes decisions in
  assertion form — suites have been re-pointed in place *with their reason* precisely so a later
  batch could not quietly reverse a decision. **Written down before someone proposes deleting
  them.** They can be DESELECTED from the sync (see below); that is a different act.
- **THE SUITES DO NOT NEED TO BE IN THE KNOWLEDGE SYNC — CLAUDE CODE READS THEM OFF DISK.**
  Anything that only Claude Code ever opens is a candidate for deselection in the connector's
  file picker: the suites, `docs/build_docs.py`, the archived changelog, and any audit document
  whose findings have been ruled on and applied. **Deselecting is not deleting and does not touch
  the repo.**
- **`DoD-archive/` IS IN THE REPO AS OF BATCH FH, AND IT IS THE FIRST FILE THE PICKER MUST DROP.**
  It was kept OUT of the repo for sync capacity alone, which cost version control and GitHub
  backup for 1,646,681 B of history that four cuts had moved there. **The picker is the tool for
  the capacity problem and the repo is the tool for the backup problem, and they were being
  solved with the same lever.** Tracked and deselected is what the test suites already do.
  **DESELECT `DoD-archive/` — all three files (the state archive joined it at HX §2). It is 2,170,901 B** at HX — no longer
  more than every `check_*.gd` put together, as it was at FH. **THE SHARE IS NOT CARRIED HERE AND THE BYTES
  ARE**, because a share moves every time any other file does: FH wrote *14.2%* and FS measured
  the same two files at **13.0%** without either of them changing by a byte. **Run
  `python3 claude_md_census.py` for the live file count and total** — that is what it is for.
- **A DERIVED FILE IS THE BEST DESELECTION CANDIDATE THERE IS, AND `pin-manifest.json` IS ONE
  (EE §3).** It is generated by `build_pin_manifest.py`, enforced by `check_ed` off disk every
  battery, and **the design instance has never read it**. Nothing is lost by regenerating it, which
  is the property the suites do not have. **It stays in the repo and the gate goes on reading it.**
  **A generated artefact belongs in the repo and not in the sync**, and adding one to the sync used
  to be a way to satisfy a ratio — which is half of why that ratio is retired.
- **WHAT MUST STAY SELECTED:** `CLAUDE.md`, **`docs/instrument-rules.md`**,
  **`docs/combat-rules.md`**, **`docs/ways-of-working.md`**, `docs/state.md`, `docs/changelog.html`,
  `docs/master.html`,
  `docs/design-notes.md`, `docs/text-standard.html`, **`docs/spec-recon.html` and
  `docs/merge-recon.html`** — the last two are what authoring and the merge read, across the whole
  class-merge project — and the game scripts: **`scripts/` in full**, which is `battle.gd`,
  `unit.gd`, `classes.gd`, `talents.gd`, `run_state.gd` and the screens and contains ZERO test
  suites. **A SPLIT ADDS A FILE TO THIS LIST, NEVER REMOVES ONE FROM THE SYNC** — the rules did not
  stop being rules by moving.
- **`docs/reports/` STAYS OUT OF THE SYNC, AND EACH REPORT IS FORWARDED BY HAND (RULED AT JZ, JY's RULING 15,
  THE DESIGNER's).** This list said *must stay selected* from EE until FS moved the entry here, and FS's brief stated the
  reports already deselected; the picker's state is not in the repo and no instrument can read it, so the disagreement stood
  recorded from FS to JY. **The ruling settles it the picker's way**, and with it **`docs/text-audit.html` and
  `docs/talent-audit.html` leave the sync** — both closed, their findings ruled — **and `docs/systems-recon.html` stays
  out.** The picker is the designer's; this line says what it is ruled to hold, and the designer makes the change.
- **THE TEST SUITES ARE AT THE REPO ROOT, NOT IN `scripts/`.** `scripts/` is game code and stays
  selected in full. **Deselecting "the scripts folder" would drop `battle.gd` and keep every
  suite — the exact inverse of the intent.** Check a path before acting on a size figure.
- **THE BATTLE SCRIPT IS THE LARGEST CODE IN THE PROJECT AND IS NOT A SYNC PROBLEM THAT CAN BE
  SOLVED**, because it is read constantly. **It was split deliberately at LR, into eleven files by
  subject** (the Architecture block below), before it became unworkable; the split moved no line
  inside a function, so it is the same text in the sync, in eleven files of `scripts/`.
- `addendum.html` is RETIRED (frozen history; do not update it) and lives in the archive folder,
  not in `docs/`.
- **THE SHARE OF THE SYNC IS NOT A TARGET AND IS NOT TRACKED (RULED AT EE §1).** `CLAUDE.md` is
  measured in KiB against a stated ceiling — see the ceiling block above. **The sync figure is still
  worth WATCHING**, because it is what the connector ingests; it is simply not a budget any file is
  held to. Live sizes come from `python3 claude_md_census.py`, not from a document.

## The skill check — FOUR CASES, AND THE BAR IS PARAMETERIC (STANDING, SET AT CM, CN AND CS)
`docs/master.html` §4.2 documents all four cases: the normal check, the gated check, the
defensive check, and the Sharpshooter's SEQUENCE. **They share ONE bar and ONE set of zones, and
those are a PROFILE rather than constants.**
- **THE DEFAULT PROFILE IS AUTHORITATIVE, NOT A FALLBACK.** `battle.SC_PROFILE_DEFAULT` is what
  every caller uses except the Sharpshooter's basic attack. **A LATER BATCH THAT EDITS A VALUE
  THERE CHANGES EVERY CHECK IN THE GAME AT ONCE.** `check_cn.gd` asserts the values AND THE FIELD
  COUNT, and asserts that the zone rects and grade boundaries the profile produces are the ones
  the pre-CN formulas drew. **The live values are in `docs/state.md`.**
- **`check_cn.gd` PINS THOSE VALUES BY NUMBER, SO MOVING ONE IS TWO EDITS, NOT ONE (BATCH EY).**
  `WANT_PROFILE` carries a literal copy of the default. A batch that moves the constant and not
  the pin ships a gate reading **1 failure against a `fails: [0, 0]` row** — measured, not
  predicted. **That is the gate working**, and the pin is moved to the new value rather than
  loosened.
- **STANDING, SET AT EY: DIFFICULTY IS BOUGHT WITH `sweep_time`, NOT WITH THE HALF-WIDTHS.**
  The two are interchangeable on paper — difficulty is `half * sweep_time` — and the alternative
  of **widening `perfect_half` / `good_half` instead of slowing the bar was priced at EY and NOT
  TAKEN.** Recorded so it is not re-proposed later as a discovery. They are NOT equivalent in
  what else they move: the half-widths are **fractions of the track**, so widening them changes
  the picture the player aims at and pushes the Sharpshooter's opening Good zone toward the whole
  bar, while `sweep_time` leaves every zone the width it has always been drawn at and buys the
  same tolerance in seconds. **The zone rects are the reason**: a wider zone is a visibly easier
  bar, a slower one is the same bar with more time in it.
- **`centre` IS WIRED AND UNUSED; `presses` > 1 IS THE SHARPSHOOTER'S BASIC AND NOTHING ELSE.**
- **THE ZONE RECTS ARE RESIZED PER CAST** (`_apply_sc_profile`), not built once at UI setup.
  Grading and drawing come off the same dictionary on the same line of execution — split them and
  a profile that widens the window grades one thing and draws another, and **the player would be
  aiming at a lie.**
- **A WIDENED WINDOW IS INVISIBLE TO EVERY INSTRUMENT THE PROJECT OWNS**, because the bot never
  runs the bar — it rolls a grade off hardcoded probabilities.

### THE RULE EVERY PROFILE IS AUTHORED TO (STANDING, SET AT CN, BINDING ON CO)
> **VARY THE CHARACTER, HOLD THE DIFFICULTY CONSTANT.** A profile expresses a spec's identity,
> not its difficulty. **The Perfect window is authored as a FRACTION OF SWEEP TIME, not as a
> fixed width** — so a fast narrow bar and a slow wide one are exactly as hard to land while
> feeling nothing alike. **A spec whose bar is genuinely harder is a spec a player can lose
> access to through no fault of their build**, which is the failure mode that sank timed hits in
> Legend of Dragoon and Mother 3.
>
> **ONE DELIBERATE EXCEPTION, AND IT IS OPT-IN:** the **Sharpshooter**, whose bar is meant to be
> harder and to pay more. *(A second, a relic swapping a hero's bar for a riskier one, was named
> here from CN and never authored: no relic in `relics.gd` has ever touched the bar. GC deleted
> the clause, ruled by the designer, rather than keep it as a conditional.)* **The Long Draw rune,
> which adds a press at every stage and lifts the cap by the same one, is sanctioned where the cap
> is — the sequence block below — and it is opt-in because it is bought.**
>
> **THE SHARPSHOOTER'S EXCEPTION IS SPENT, AND IT IS A FIXED OFFSET RATHER THAN A SLOPE:** 15%
> less timing tolerance than everybody else's, the same 15% at one press and at four. Harder than
> everyone else's, not harder the better you play. **It is taken against `SC_PROFILE_DEFAULT` in
> `_sharpshooter_basic_profile` rather than written as a literal**, so it survives a change to the
> default as an offset.
>
> **HIS PROFILE RESTATES `sweep_time` AND INHERITS THE TOLERANCE, AND THOSE ARE DIFFERENT
> ANSWERS TO "does a change to the default reach him" (MEASURED AT EY).** `sweep_time` is the
> literal `SS_SEQ_SWEEP` — his bar keeps its 0.52 s pass whatever the default does — but both
> half-widths are computed through `scale = SC_PROFILE_DEFAULT["sweep_time"] * SS_SEQ_OFFSET /
> SS_SEQ_SWEEP`, so **a change to the base sweep reaches him in full, as tolerance rather than as
> pace.** He is therefore the ONE caster who takes all of such a change's difficulty and none of
> its wall-clock. **"It restates the field, so the change misses him" is the wrong reading and a
> batch must not act on it** — read the derivation, not the key.

### WHERE THE CHECK COMES OFF (STANDING, SET AT BATCH CN §2)
**`Ability.runs_skill_check()` is the ONE answer**, and the cast path is where it is asked.
**`check_cn` prints the live population every battery.**
- **THE CRITERION IS MECHANICAL: remove the check wherever the grade multiplier has nothing to
  multiply.** No damage and no Break damage means the Perfect and Sloppy multipliers both resolve
  to nothing.
- **THE FIELDS ALONE ARE NOT THE CRITERION, AND THIS IS THE TRAP CN FOUND.** Half the corpus does
  its work inside a `special` handler, so `damage: 0, pressure: 0` is TRUE of Feint, Guard Change,
  Kill Command, Harvest and others that hit hard. `Ability.DAMAGE_SPECIALS` names the handlers
  that actually resolve damage or BD; **a field-only test would have stripped the bar off every
  one of them.**
- **ONLY THE BASE EFFECT COUNTS.** A handler whose only damage sits inside `if is_perfect` is
  caught — that branch is the orphaned bonus, not a reason to keep grading.
  · **AN ORPHANED BONUS IS REMOVED OR FOLDED, AND THAT IS A SECOND QUESTION.** **THE CRITERION
    DECIDES WHETHER AN ABILITY GRADES; IT DOES NOT DECIDE WHAT AN ORPHANED BONUS BECOMES.**
    Folding one in handed a card a free extra enemy attack with no natural gate, acquired by
    accident.
- **FIVE OVERRIDES.** **Heals keep their check** (`Ability.HEAL_SPECIALS`, an authored list
  because "is this a heal" is a question about the card — Renewal heals through a status, so
  nothing heals at cast time and a purely mechanical read would take its bar away while HEAL
  beside it kept one). **Shields lose theirs.** **Pure debuff appliers lose theirs** — the grade
  has never affected whether a status lands. **Break damage counts as something to multiply**, so
  an ability with BD and no HP damage KEEPS its bar. **And one card deals damage with no bar,
  named in `Ability.NO_BAR_BY_DESIGN`** — Call of the Wild, whose bar is the designer's to rule on.
- **A GATED ABILITY ALWAYS KEEPS ITS BAR.** **An ability whose Sloppy loses the cast cannot lose
  the check that produces the Sloppy**, and obeying the bare criterion there would have deleted a
  feature in silence.
- **BASIC ATTACKS RESOLVE AT A FIXED GOOD, EXCEPT THE SHARPSHOOTER'S.** Read off **slot 0** and
  off the **hero's held engine**, not off a name: his basic IS Quick Shot, the same object two other
  specs carry, so there is no card to flag.
- **THE NO-CHECK TEST SITS ABOVE THE AUTOPLAY ROLL AND THAT ORDER IS LOAD-BEARING.** Leave the
  bot's Perfect roll on top and it rolls Perfects nobody can press for, **every folded bonus gets
  paid twice in a sim**, and the balance numbers stop describing the player's game.
- **CLEAR `perfect_text` / `perfect_id` WHEREVER A BONUS WAS FOLDED**, or the draft card
  advertises a bonus that can never fire.
- **NOTHING IS CONSUMED UNTIL AFTER THE GRADE**, so a gated failure is the existing cancel path
  with the turn spent instead of returned. **Neither gated feature has or needs a refund path** —
  "refund the resource" is undefined for a card that eats an enemy's meter or a companion's.
- **`_grade_skill_check()` TAKES NO ARGUMENTS AND MUST NOT LEARN WHICH ABILITY IT IS GRADING.**
  The caller knows; the flag is tested at the call site. `_run_skill_check`'s `mode` argument names
  *what* is being graded ("" / "gated" / "defensive") and picks only the top line, the tint and
  which orientation card is owed.
- **STANDING RULE: NO HEALING OR REVIVAL ABILITY IS EVER GATED.** Resurrection is deliberately
  excluded and this is a rule, not a scoping choice — **losing a resurrection to a hand slip is
  the worst outcome the system could produce.** A later batch extending the gated set **must not
  reach for one**. `check_cm.gd` asserts it over the whole corpus, not over the gated five.
- **STANDING RULE: THE DEFENSIVE CHECK CAN ONLY MITIGATE.** Perfect is ×0.85 damage and ×0.75
  Break; **Good and Sloppy are IDENTICAL and never worse.** `_defensive_brace` returns a *boolean*
  rather than a grade, so **the absence of a third outcome is structural** rather than a convention
  somebody has to remember. **A defensive check must never be able to make an incoming blow
  larger.**
- **THE GATED TELL IS `Classes.GATED_TELL`, ONE string on three surfaces** (ability button, battle
  tooltip, draft card; the bar prints its own line while it sweeps) and **never authored into a
  description**.
- **`_has_defensive_check` IS THE ONE ANSWER TO "does this unit get a defensive bar".** It reads
  `u.stance` DIRECTLY and deliberately NOT through `_stance_satisfies` — that helper is for
  ABILITY gates, so a Feigned Guard does not conjure a defensive check.
- **TWO NARROWINGS OF "every qualifying incoming attack":** a **counter** raises no bar (a free
  swing drawn by the hero's own action), and an attack carrying a **`special`** raises none
  (`_defensive_brace` refuses it before a bar is drawn; the mitigation a Perfect brace pays sits in the shared door,
  which a strike and, since LI, a hero card's own blow both pass).
- **PACING IS THE KNOWN RISK AND IT IS UNCAPPED ON PURPOSE FOR THE FIRST PASS** — a cap is a
  retreat available afterwards, and it is a designer's call.
## NEVER `preload` A SCRIPT THAT NAMES AN AUTOLOAD (STANDING, SET AT BATCH CT — AND IT COST A GATE)
**`run_sim.gd` carried a hand-copied mirror of `shop_screen.gd`'s `ITEM_PRICES`. CT replaced the
copy with `const ITEM_PRICES := preload("res://scripts/shop_screen.gd").ITEM_PRICES` — and that
"fix" was worse than the duplication it removed.**
- `shop_screen.gd` names the **`Run` autoload** at compile time. **Autoloads are NOT registered when
  a `--script` SceneTree compiles its dependency chain**, so the preload failed with
  `Identifier not found: Run`, cascaded through `run_sim.gd`, and took **`test_run_harness.gd`** down
  with it.
- **THE DAMAGE WAS NEARLY INVISIBLE.** The battery still printed `GATE 1 PASS`, `GATE 2 PASS`,
  `GATE 3 PASS`. The only tells were `throws=3` beside them and **GATE 2 reporting 57 checks against
  its documented 165** — it ran barely a third of itself and said PASS. **This is exactly why the
  battery reports the throw count beside the check count** (CD's rule), and exactly why the
  harness's live counts stand in `baselines.json` (`harness_1` to `harness_3`) and nowhere here. **Read both. A gate that passes
  with throws is not a gate that passed.**
- **THE FIX IS RUNTIME, NOT COMPILE TIME:** `ITEM_PRICES` and `SELL_FRACTION` now live in
  `run_state.gd` beside `ITEM_INFO` and the stack caps — §6's "single place these numbers are
  written" covers a price as much as a heal — and both consumers read them off the run node they
  already hold. **No preload, so nothing to fail at compile time.**
- **The general rule: a `--script` harness can only compile files that name no autoload.** Reading a
  const off the autoload's own script at runtime is always safe; `preload`ing anything that mentions
  an autoload — `Run`, `Settings` or `Music` — is never safe. `Profile`, `Talents`, `Classes` and
  `Relics` are `class_name` scripts, not autoloads, and gates name them at compile time freely.

## THE POUCH IS SLOT-LIMITED (STANDING, SET AT BATCH CT §1)
**Acquiring an item is a choice about what to give up.** A **slot** holds one item **TYPE** and its
whole stack — six Health Potions are one slot, not six. **4 → 5 → 6 by zone**
(`ITEM_SLOTS_BY_ZONE`), announced on the zone-victory screen in `_resolve_boss`.
- **THE CAP IS THE DESIGN, NOT A LIMITATION.** Items cost no turn, so before it the shop only ever
  asked "can you afford it" and the answer was yes to everything in reach. Gold was the only
  ceiling; slots are the tradeoff.
- **A STACK FALLING TO ZERO DOES NOT FREE ITS SLOT.** The key stays in `Run.items` until the type is
  **discarded** (map pouch, confirmed) or **sold** (merchant, 40% of listed price). This is why
  `slots_used()` is `items.size()` and never a count of positive stacks — if an emptied stack freed
  its slot the cap would stop binding exactly when it should be biting. **Every writer of
  `Run.items` must respect this**; `events.gd`'s negative-count take is the one direct write an event makes,
  and it is deliberate for exactly this reason; the map's item use, the two end-of-battle syncs and
  a fight's loss bank (`battle._bank_party_losses`, GH) write counts directly too, and every one of
  them leaves the key standing at zero.
- **TWO WALLS, AND THEY MUST NEVER BE CONFLATED: NO ROOM IS A CHOICE, A FULL STACK IS A WALL.**
  A grant with no slot becomes a **swap offer** queued on `Run.pending_item_offers` and resolved as a
  row of the map's picks screen, which the arrival tail opens for it (take it and give up a named stack, or **decline** —
  declining is always a button, and a row still undecided at Done is declined, LK §2; an offer that finds room by then is
  taken quietly and the tail goes on, IC §3). A grant over the **per-type stack cap** is still **refused with a message**,
  which is Batch AN §6 standing unchanged. `needs_slot()` answers the first; `item_full()` the
  second. **Ask `needs_slot()` BEFORE `add_item()`** or a choice is printed as a refusal.
- **STACK CAPS ARE PER TYPE NOW** (`ITEM_STACK_CAPS`, default `ITEM_CAP` = 6): Cleansing Draught 4,
  Cursed Visage 2, Resonating Hourglass 2. **Never hardcode "six" in a refusal message again** —
  three of the eight items are not six.
- **A SALE MUST BE A LOSS** (`SELL_FRACTION` = 0.4). An even trade makes the shop a free locker:
  buy everything, park the overflow with the merchant, collect it next visit, and the cap means
  nothing.

## ITEM EFFECTS ARE PERCENTAGES OR SCALE WITH RUN DEPTH (STANDING, SET AT BATCH CT §6)
**A flat number in the pouch decays against a party that grows.** The free healing scaled and the
paid healing did not: clearing a slot heals `SLOT_HEAL_PCT` (15%) of maximum and heroes gain **+2%
base HP per win**, so a flat-40 Health Potion was worth less every fight while the shop kept
charging 30 gold for it. **Do not author a flat item value.**
- Health **20% of max HP**; Mana **40% of max resource**; Bomb **50 base × (1 + 0.02 ×
  `combat_wins`)**, the heroes' own rate. Revive (50%) and Defense (+10% armor) were already
  percentages and are untouched.
- **The values live in `Run` as functions** — `health_potion_heal`, `mana_potion_restore`,
  `bomb_damage` — and **battle and map both CALL them**. The old comment claimed the two "read the
  same 40" while each spelled the literal out separately, which is a claim, not a mechanism.
- **FLAGGED, NOT TUNED: the Health Potion is a NERF at run start.** Base class HP is 154/99/121/110,
  so 20% is 31/20/24/22 against the old 40, and it only overtakes 40 past 200 max HP. Shipped as the
  brief specified. Mana's 40% **is** the old flat 40 at the base max of 100, and the Bomb opens at
  50 — those two are washes and this one is not.

## VERIFY THE BRIEF AGAINST THE REPO BEFORE IMPLEMENTING IT (STANDING)
**A brief's mechanical claims are checked against the code before anything is edited, every
time.** This is not scepticism about the designer — a brief is written from a document, and the
document drifts from the code. **Three consecutive briefs (CR, CT, CV) each carried between three
and five wrong claims, and every one was caught this way.**

### AND A PRECEDENT IS A CLAIM, SO A PRECEDENT GETS CHECKED (STANDING, SET AT EI §2)
> **When a brief cites a precedent — a prior ruling, a mechanism, an existing ladder or convention
> — the batch VERIFIES it against the code before building on it, and reports if it does not
> hold.** A wrong precedent is worse than a wrong number: a number gets re-derived, and a
> precedent gets INHERITED.

**THE RULE ABOUT FIGURES DID NOT COVER THIS, AND THE GAP IS WHY IT IS WRITTEN DOWN.** The standing
rules already say to derive a figure from the file rather than quote it — but a precedent is not a
figure, and nothing told a batch to check one. **DOCUMENTS GET SWEPT AND BRIEFS DO NOT**, so a
false precedent has no instrument standing between it and the next batch; it propagates by being
read, which is the one channel this project has never gated.

- **THE WORKED EXAMPLE IS THREE ERRORS IN ONE LINEAGE, ALL OF THEM IN BRIEFS.** CT asserted a rune
  equip ladder that had been deleted at AN §9, and found that itself. **Eleven batches later EG's
  brief asserted the same ladder.** EH's brief then diagnosed the source as `master.html` — and
  **that document has never carried the claim**, so the correction was aimed at a file that was
  right all along.
- **THIS IS ALREADY WHAT HAPPENS, AND THAT IS THE ARGUMENT FOR WRITING IT DOWN RATHER THAN AGAINST
  IT.** It is why EG caught CT's and why EH caught EG's. **A practice nobody has stated survives
  only as long as every session thinks to do it.**
- **IT IS FORWARD-LOOKING ONLY. DO NOT SWEEP PAST BRIEFS.** They are history, the changelog holds
  them, and the reports already record every correction.

**THE SHAPES THE ERRORS TAKE, so they can be recognised early:**
- **A NAMED PRECEDENT THAT DOES NOT EXIST — AND THIS ONE HAS NOW BEEN NAMED BY TWO BRIEFS,
  ELEVEN BATCHES APART.** "Follow the rune equip-slot ladder — it grows 2→3→4 by zone and announces
  each new slot": that ladder was DELETED at AN §9 and `rune_slots()` has returned a flat 3 ever
  since. There was nothing to copy at CT and there was nothing to copy at EG. **A FALSE PRECEDENT
  SURVIVES BEING CAUGHT**, because it is caught in a batch report and briefs are written from the
  design document. **When one is found, correct the document it came from, not only the batch.**
  - **AND EH SWEPT `master.html` FOR THIS ONE AND IT WAS NEVER THERE.** The document said "three
    flat slots", "no runes and three empty slots" and "three rune slots" in all four places it
    mentioned them. **The false ladder lived in the BRIEFS, not in the document** — so "correct the
    document it came from" means FINDING which document it came from, and the answer here was
    neither `master.html` nor any file in the repo. **Do not assume the design document is the
    source of a false precedent; check it.**
- **A LAYOUT CLAIM THAT WAS NEVER MEASURED.** "Six buttons fit the existing row" — at the shipped
  pitch, button six spanned x=1270–1452 on a 1280-wide viewport. **Measure it; do not eyeball it.**
- **A NAME THAT COLLIDES WITH A LIVE ONE.** A requested status id already existed under a
  near-identical name. **Sweep the roster before authoring.**
- **TWO MECHANISMS DESCRIBED AS ONE.** "Exactly as the Bomb and Defense Potion already do" — the
  Bomb is refused by `_usable_on_map` (the button never lights); the Defense Potion's button is
  ENABLED and toasts a refusal after the press. **Pick one and say which.**
- **A COUNT THAT IS LOW.** Re-derived counts have come back LARGER four times (four→five,
  16→28, 37→220, and **7→16 at EH**). **A NAMED LIST CANNOT AUDIT ITSELF — the list is the thing
  under suspicion.** Run the sweep over the whole population, not over the names the brief supplies.
  **THE EH INSTANCE IS THE ONE TO REMEMBER, BECAUSE THE AUDIT THAT MISSED IT WAS ITSELF A CHECK OF
  A BRIEF'S CLAIM.** EG's record reads *"all seven named enablers are in `protected_names` for their
  spec"*, and every word is true — it audited the seven the brief listed. `PROTECTED_CORES` named
  **sixteen, across nine specs** (nine across seven since GS §1); the nine outside the brief's list were
  outside the audit. All sixteen were protected, so the CONCLUSION held and only the sweep did not. **A right conclusion
  reached over the wrong population is the hardest kind to catch, because nothing goes red.**
- **A CLAIM ABOUT A PRIOR BATCH'S OUTCOME.** One brief stated a previous batch "left them red"
  when the battery had been green since. **Check the repo, not the brief's memory of it.**

**REPORT EVERY DISCREPANCY IN THE BATCH REPORT, INCLUDING THE ONES THAT MADE NO DIFFERENCE.**
The brief is the shared record; leaving an error in it means the next brief inherits it.

## THE SHARPSHOOTER'S BASIC IS A SEQUENCE (STANDING, SET AT BATCH CS)
**HIS BASIC ATTACK ONLY. No other ability of his changes, and no other hero's bar moves at all.**
`_is_sharpshooter_basic` is the single answer to "is this it" — read off the hero's held engine
(`lethal_aim`) and off **slot 0**, never off a name, because his basic IS Quick Shot and two other
specs carry the same object.
- **ONE PRESS, PLUS ONE PER 50 FOCUS HELD, CAPPED AT FOUR**, read at the moment the bar opens.
- **THE CAP IS FOUR, AND A RUNE MAY RAISE IT. A BATCH MAY NOT (AMENDED AT GC, RULED BY THE
  DESIGNER).** The Long Draw rune is the sanctioned exception: it adds one press at every stage and
  raises the cap by that same one. At the top stage its five-press chain opens at the four-press
  row — `SS_SEQ_OPEN` has four rows and is deliberately not extended, and GE §3 ruled that it stays
  so — so the fifth press is one more taper step with no widening. **THAT NARROWING IS NOT THE
  RUNE'S COST: THE COST IS THE MISS** (the partial-credit bullet below, GE §1). `check_cs.gd`
  asserts the cap, `check_ez` §5 the rune, and the reason sits beside `SS_SEQ_MAX_PRESSES`.
  · **CS'S REASON, KEPT RATHER THAN DROPPED:** *"Focus has no ceiling, so an uncapped rule makes
    400 Focus a nine-press sequence with a tightening window on his most-used action — an ability
    a player without the reflexes simply cannot use."* **Four is the ceiling; Focus keeps climbing
    and the sequence does not.** The half worth keeping is the BOUND: a chain whose length follows
    a meter with no ceiling has no length.
  · **WHY A RUNE MAY AND A BATCH MAY NOT.** A batch that raises `SS_SEQ_MAX_PRESSES` lengthens every
    Sharpshooter's most-used action for every player at once, which is CN's *spec a player can lose
    access to through no fault of their build*. A rune IS the build: bought per hero, per run,
    declinable, and written with the designer. It raises the cap by its own fixed figure, so the
    chain still does not follow Focus. **A rune that raised the cap by an amount read off Focus
    would be the uncapped rule again, and this amendment does not sanction it.**
  · **EY'S SLOWER BAR OUTGREW THE REASON AT FOUR AND NOT PAST IT, SO ONLY THE SECOND HALF IS KEPT.**
    At the base sweep of 1.00, `check_cs`'s own model lands the capped four-press chain 98.8% of the
    time and his opening window is 97.3% of the track (EY §1b): at the cap the difficulty half of
    the reason no longer holds, and nothing here rests on it. **Past the cap it still holds,
    because the taper compounds** — the same model lands a nine-press chain 49.5% of the time
    (19.5% at 0.72). The slower bar moved the collapse about two presses deeper and did not remove
    it. The table is in `docs/reports/GC.md` §2.
- **PARTIAL CREDIT: every landed press counts, a miss ENDS the sequence and keeps what came
  before.** "Landed" is Good or better. **This REPLACED CN's worst-grade combine rather than
  joining it** — `_worse_grade` and `_GRADE_ORDER` are deleted, so both behaviours are not left
  reachable.
  · **WITH THE LONG DRAW HELD, A MISS COSTS (STANDING, SET AT GE §1, RULED BY THE DESIGNER).** The
    press that breaks the chain takes back `SS_SEQ_MISS_DRAIN`, TWICE what a press pays — the press
    attempted and one already banked — and the constant is written against
    `SS_SEQ_FOCUS_PER_PRESS`, so the relation is the rule and not the 16 it evaluates to. **IT IS
    DECIDED IN `_pay_sequence_focus`, WHERE PARTIAL CREDIT ALREADY IS, AND NOWHERE ELSE**: one net
    figure through one `_gain_focus` call, because what a broken chain is worth is one question and
    a second site would be a second answer to it. **IT READS `missed`, WHICH THE BAR AND THE BOT
    WRITE WHERE THE MISS HAPPENS, NEVER "NOT FULL"** — a cancel is not full either, and a cast the
    player withdrew is not a press he missed. **THE FLOOR IS ZERO AND IT IS `_gain_focus`'s**: a
    hero at 8 Focus who misses his first press lands at 0. `check_cs` §7 drives a miss at every
    press, with the rune and without.
  · **PRICE A RUNE'S COST IN WHAT THE CHAIN PAYS, NEVER IN HOW OFTEN IT LANDS (GE §1).** EZ and GC
    both called the fifth press's narrowing the rune's cost off a landing rate, and at 150+ Focus
    the rune still paid about seven Focus a basic more than the bare chain, because partial credit
    pays the presses that land. **The drain did not make it a trade either; it made the gain
    smaller.** On `check_cs`'s model a chain breaks 1.2–4.0% of the time, so sixteen Focus a miss
    costs 0.2–0.6 a basic against the seven or eight the added press pays, and `check_cs` §7
    prints the worth every battery. The sim bot's flat 85%-a-press roll prices the same rune as a
    LOSS at every stage. **It is balanced for the human player, and the drain
    stays (ruled at JZ, JY's ruling 9, the designer's)**; the tables are in `docs/reports/GE.md` §1.
- **IT PAYS IN FOCUS, NOT DAMAGE.** Damage resolves off the FIRST press's grade and later presses
  add none — a deep-Focus Sharpshooter **ramps faster, he does not hit harder per swing**, because
  Focus already converts to crit chance and then crit multiplier.
- **THE PAYOUT IS AFTER `_resolve`, NOT BEFORE IT.** `_sharpshooter_focus` dumps the meter to zero
  on a target switch; paying first would delete the points the same shot just earned. `_gain_focus`
  is the only way in, so every ledger sees it as it sees the engine's.
- **ONLY THE GOOD WINDOW WIDENS WITH THE PRESS COUNT. THE PERFECT WINDOW IS DELIBERATELY HELD
  FIXED** — the first press's Perfect sets the damage, so widening it would let depth buy damage
  directly, which is the thing "ramp faster, not hit harder" exists to prevent.
- **THE §4 LANDING-RATE TABLE COMES FROM A STATED MODEL, NOT FROM PLAY DATA, AND NOTHING IN THIS
  REPO CAN MEASURE IT.** The bot never runs the bar, so a widened window is invisible to every
  instrument the project owns. `check_cs.gd` re-derives the table from the constants so a
  hand-edited row cannot pass silently — **but the timing-error SD is a guess about human reflexes
  and the gate cannot check it.**
- **PIN THE PAYOUT CONSTANTS, NOT JUST THE ARITHMETIC.** Every payout assertion written as
  `landed * SS_SEQ_FOCUS_PER_PRESS` passes a negative control that moves the constant.
- **THE TELL IS KEYED ON THE PRESS COUNT, NOT ON A NEW `mode`**, and an early end reads as
  **"CHAIN BROKEN 2 / 4 — Good"** rather than vanishing, because a sequence that just stops reads
  as dropped input.
- **THE BOT ROLLS PER PRESS AND STOPS AT THE FIRST FAILURE.** At one press it is byte-for-byte the
  line it always was, so no other hero's grade moves.
- **OPEN, REPORTED AND NOT ACTED ON: the gold Perfect zone is drawn on presses 2–4 and buys
  nothing there.** Hiding it after the first press is the obvious fix and would make "the first
  press sets the damage" visible without text — a design change and the designer's call.
## REMOVING A SKILL CHECK MAKES ITS PERFECT-ONLY BEHAVIOUR UNCONDITIONAL (STANDING, CR §7)
> **Any Perfect that gated a BINARY — boss immunity, an extra strike, a refund — must be ruled on
> BEFORE the bar comes off, not audited afterwards.**

A magnitude fold is visible in a diff and a census can find it later. **A BINARY IS NOT A
MAGNITUDE**: "the Stun lands on an unbroken boss" and "one of those strikes lands at once" are
rules that switch from off to always-on, and nothing in the diff of `X if is_perfect else Y`
becoming `X` says which kind of thing just changed. CN's criterion answered *does this ability
still grade?* correctly 113 times; **it never asked what the orphaned bonus should become**, and
folding was assumed because folding preserves the most. Three of CR's seven cards are that gap:
Bewitch's free enemy attack, and Flash Freeze and Snare Trap deleting a game-wide immunity rule.

## A PASSIVE PAID IN DAMAGE TAKEN INVERTS AGAINST EVERY BATCH THAT HELPS THE PARTY (STANDING, CZ §1)
> **A passive paid in what the party is trying to prevent needs a SECOND TERM the hero controls.
> Tuning cannot fix it — any number you pick is a number the next mitigation buff will erode.**

Blood Frenzy pays the Berserker for health he has already LOST, so **better healing, better
mitigation and better play all weaken him.** CY did not set out to nerf him: it made buffs cheaper
to hold, the party held more of them, he took less damage, and his own band got *shallower* in a
batch aimed at helping him. **That will keep happening.**
- **THE SECOND TERM IS RAGE SPENT, AND WHAT MAKES IT THE RIGHT ONE IS THAT HE CONTROLS IT.** Every
  other candidate was a version of "the fight went badly", which is the same failure one door
  along. His pool already moves Rage constantly, so **his own cards feed his own passive.**
- **THE BAND DOES NOT GROW, AND ENFORCING THAT IS HALF THE DESIGN.** `FRENZY_MAX_STEPS` = 20 is the
  ceiling the health term ALREADY had; the steps are SUMMED and then CLAMPED, so the second term
  fills the band **sooner** and can never make it **deeper**. **A Berserker already in the red gains
  nothing from it** — at that point the identity term is paying in full. Adding on top would change
  what the spec IS.
- **THE RATE IS A RULE, NOT A CONSTANT: `FRENZY_RAGE_PER_STEP` = 5, because a full Rage bar is 100
  and five Rage is 5% of it** — the health term's own rate off the other bar. *+2% per 5% of health
  missing, +2% per 5% of Rage spent.*
- **THE LEDGER BOOKS WHAT LEFT THE BAR, NEVER `ab.cost`.** One function
  (`BattleUnit.note_resource_spent`), five callers — four where Rage leaves the bar, and the Blood Price rune's Rage-equivalent of missing health. Measuring the bar is what catches the waivers
  (Snap Shot, Twin Hunt), the discounts (`_eff_cost`), the refunds (`resource_gain`) and the clamp
  at zero **without knowing any of their names** — and it is what makes the term un-farmable.
- **A FOURTH SPEND SITE ADDED LATER MUST REPORT TO IT** or the band silently under-pays.

## FAITH RELEASES AT `FAITH_RELEASE`, AND ONE NUMBER SETS BOTH THE HOLD AND THE RELEASE (STANDING, CZ §2, AMENDED DA §1)
**The threshold is ONE number (`battle.FAITH_RELEASE` — **8 since HL §3, ruled**; 3 from CZ) and it was a literal `5` in three
places** — the cap on the count, the release branch, and Communion's "still building" guard.
**THE BUILDERS ARE BACK AT THEIR PRE-CZ RATES: `FAITH_PER_ABSORB` 2, `FAITH_PER_GROUND_TURN` 1.**
- **SHORTENING THE BAR LOWERS THE HELD CEILING TOO, AND THAT IS THE COST.** Faith pays on the
  highest count held and the count caps at the threshold, so the deepest benefit an ally can carry
  fell from 5 stacks to 3. **CZ's lane traded depth of hold for frequency of release, deliberately.** **HL §3's eight
  moved it back the other way, and the ceiling rose with it** — an ally's peak and the Devout's own count to 8;
  `docs/reports/HL.md` §3 prices what the peak pays. **THE FULL PEAK PAYS, CONFIRMED AT HN §2 (the designer's)** —
  16% mitigation and +12% damage at the top — **because it is one number rather than two, and the only reading under
  which Forbearance buys anything**: a paid peak capped apart from the threshold makes *hold one more stack* pay nothing.
- **A BUILDER RATE THAT MEETS THE THRESHOLD IN ONE EVENT CHANGES WHAT THE CARD IS, AND THAT IS WHY
  CZ's BUILDERS WENT BACK.** At 3 per absorb against a threshold of 3, **one absorbed hit is a
  whole release** — a shielded ally never HOLDS Faith, so `faith_peak`, the high-water mark the
  whole lane pays on, stops existing for allies and the card becomes a per-hit heal. **A magnitude
  that changes what a card IS must never be a silent consequence of a threshold moving somewhere
  else.** `check_da` asserts the RELATIONSHIP (`FAITH_PER_ABSORB < FAITH_RELEASE`) as the rule, beside a pin
  of each number, and drives one absorb live to prove the hold is there.
- **THE THRESHOLD WAS SIZED AGAINST STRUCTURE AND THE BUILDERS WERE SIZED AGAINST A BAD NUMBER.**
  That is the whole of why one stayed and both went back. CZ sized the builders against CY's
  arrival row and then itself proved that row samples the Devout's own held meter; the figure that
  answers "does a release fire" is `releases/battle`, and it read **0.81 a battle at rung 2**, not
  1.6 of 5. **When a batch discredits the measurement it is sized against, everything it sized is
  owed a re-derivation — including the parts that look fine.**
- **RAISING THE ABSORB RATE DOES NOT MOVE THE ARRIVAL FIGURE.** That row is the Devout's own meter,
  fed by the ground drip on his own turns; absorbs buy ally release frequency and nothing else.
  Measured, not assumed.
- **THE SUITES WERE PAID AT DC, AND THE DERIVED BAND IS WHAT MOVED.** An ally's count is clamped
  at the threshold and releases on reaching it, so **the deepest an ally can HOLD is 2 (7 since HL §3).** Each of `be`, `bf`, `bg`, `bh`, `bi`, `bu` and `ce` carries `const RELEASE := 8` (3 until HL §3) and
  `const HELD_MAX := RELEASE - 1` **once**, so the next ruling costs one line a suite.
- **AND DA'S REVERT MOVED THE CODE AND LEFT TWO PIECES OF PROSE BEHIND, FOR FOUR BATCHES.** The
  Devout's `passive_desc` in `classes.gd` and the `faith` status chip in `battle.gd` read
  **"3 a hit"** until DC, against `FAITH_PER_ABSORB` = **2**; `docs/master.html` said `(2 a hit)` the whole
  time. **The documentation was right and the game was wrong**, and the suite that asks the
  question was already red for the threshold, so nothing announced it. **When a batch reverts a
  constant, sweep the PROSE for the number it reverted** — the code change is the easy half.

## CARD TEXT AND COMMENTS DO NOT NAME A MAGNITUDE A CONSTANT HOLDS (STANDING, SET AT HO §0, RULED BY THE DESIGNER)
> **CARD TEXT AND COMMENTS DO NOT NAME A MAGNITUDE A CONSTANT HOLDS.** Say it relative to the rule —
> *reaches the cap*, *the threshold* — or say it not at all. **DJ §3's principle: fewer copies, not a
> better number.**

- **DF §1's RULE, IN `docs/text-standard.html` §4.13 SINCE ITS CUT, SAYS TO SWEEP THE NUMBER WHEN A CONSTANT MOVES; THIS ONE SAYS NOT TO
  WRITE IT, SO THERE IS NOTHING TO SWEEP.** It was ruled on the fourth kind of text one threshold move left stale: a card, the comments on
  two handlers, and two rows of `docs/master.html` each went on speaking `FAITH_RELEASE`'s old figure.
- **THE WORKED EXAMPLE IS ELEVATION'S CARD**: *"A hero who reaches the cap with it RELEASES on the spot"*, chosen over
  *"within two stacks of the threshold"*, which still spoke the GRANT. It survives a move of the threshold and a move
  of the grant alike. `check_ho` §7 holds the card's words and asserts the only figure in them is its own.
- **A CARD STATING ITS OWN COST AND PAYOUT IS WHAT A CARD IS (CONFIRMED AT HP §0, the designer's).** The rule binds a
  text that quotes ANOTHER rule's constant — a cap, a threshold, a rate. A card's own cost and its own payout are what
  the card is, and the text standard has printed them since CL: Elevation's *gains 2 stacks* is its own grant
  (`ELEVATION_STACKS`), and a rune's *30% of it* is its own figure. **Recorded here so the next batch does not
  re-litigate it**: a card that names its own figure is not a breach, and a card that names another rule's is.
- **IT IS FORWARD-LOOKING, AND WHAT ALREADY NAMES ONE IS A CENSUS, NOT A SWEEP A BATCH TAKES ON ITS OWN.** A comment is
  an asserted surface, so each is repaired with its literal sweep, in the batch that touches its subject. **HP §6
  cleared Faith's census**: HO's five and eight more its own sweep found, thirteen comments that spoke the threshold
  as a figure in the present tense. **A sweep for the next one reads every comment line** — the eighth sat under a
  header that opens with a batch mark, and a sweep that skipped such lines as history skipped it (`check_hp` §6 holds
  the thirteen phrases absent). A dated record of what a batch did (*CZ moved it 5 → 3*) is history and stays.

## A PURE BUFF COSTS HALF A SWING (STANDING, SET AT BATCH CY §1)
> **A pure buff's initiative delay is capped at HALF the basic attack's delay. Setting up costs
> less tempo than swinging.**

**WRITE IT AGAINST `BASIC_DELAY`, NEVER AS THE 1.0 IT EVALUATES TO.** `Ability.BUFF_DELAY_CAP` is
`BASIC_DELAY * 0.5`, and `BASIC_DELAY` lives on **`Ability`** (battle.gd aliases it) because the
delay is an ability's property and `Ability.make` is where the cap is applied. `BASIC_DELAY` is
authored once in the project. **A later batch that retunes the baseline retunes the rule with it;
a later batch that writes `1.0` has replaced the rule with a coincidence.**

**THE REASON, SO NOBODY LIFTS THE CAP AS ARBITRARY.** §0 measured the fight the game actually has:
**3.0 to 5.5 turns per hero** — trash 3.5/3.8/4.1 rounds at the three difficulty rungs, and
**elite fights are the shortest of the three kinds at every rung**. A turn spent setting up is
**20–33% of everything a hero will do**, so the ramp specs' engines never returned their cost.

### THE ELITE BEING SHORTEST IS ACCEPTED, NOT A DEFECT (STANDING, RULED AT EN §5)
> **Elites are burst checks by design. A ramp spec having least room exactly where the difficulty
> spikes is the intended tension, not a finding.**

**DO NOT RE-DISCOVER IT.** CY reported it as *"the finding nobody would have predicted"* and it has
been re-derived once already; it is ruled and it stays.
- **THE FIGURES TO QUOTE ARE EN's, NOT CY's.** Re-measured at EN over `--run 30` a rung on the live
  tree: **elite 3.4 / 3.7 / 4.0** against trash 3.9 / 4.3 / 4.4 and boss 3.8 / 4.4 / 5.4. CY's
  3.0 / 3.3 / 3.6 are superseded and DA's rung-3 row (all three kinds at 4.4) does not reproduce.
- **THE "NO LONGER HOLDS AT RUNG 3" CAVEAT IS RETIRED.** DA measured rung 3 flat and the caveat
  stood from DA to EN; **on EN's tree the elite was shortest at all three rungs again**, by
  0.4-0.5 rounds. The caveat was true when written and was not true at EN.
- **THE CONFOUNDERS RIDE WITH THE NUMBER, AS THEY DID AT CY.** The sim party EN measured was FULLY
  TALENTED (`rows=9 of 9`) and wore each tree's FIRST lane; companions are excluded from both halves of the
  ratio; n=30 runs a rung. **A rounds figure is comparable only against another rounds figure taken
  the same way.**

**THE BUFF IS NOT FREE AND MUST NOT BECOME FREE.** It still spends its resource, its cooldown and
half a swing. A free buff makes every buff strictly correct to cast and deletes the decision across
the whole category — and Anvil, Formless, Discipline, Unslaked and Spite were all priced as turns
you spend.

**THE POPULATION IS DERIVED BY WALKING `battle._resolve_special`, NEVER BY READING `damage` AND
`pressure`** — those are zero on **most of the corpus**, Feint and Kill Command among them.
`Ability.PURE_BUFFS` is the set and `check_cy.gd` re-walks it live. The criterion:

> **A PURE BUFF is an ability whose ENTIRE cast-time payload is one or more statuses (or
> status-backed flags) written to the CASTER or to LIVING ALLIES.** At cast: no damage, no Break
> damage, no heal, no resource, no Pressure, no cooldown, no initiative, no summon, no revive, no
> purge, and **nothing at all written to any enemy**.

**CAST TIME IS THE WHOLE OF IT, because the delay is paid at cast.** What the status goes on to do
— Venom Coating poisoning later hits, Tripwire springing on an enemy's turn — is what the buff IS,
not a second payload.
**FOUR POPULATIONS ARE EXCLUDED AND REPORTED, NOT CHANGED:** heals (`HEAL_SPECIALS` plus the `heal`
fields is the ONE answer to *is this a heal*), **shields** (a *consumable absorb pool or charge
count that eats incoming attacks* — percentage mitigation for N turns is NOT one), anything with a
second payload, and every enemy ability.
**HALF IS THE DESIGNER'S FIRST GUESS AND IS FLAGGED, NOT TUNED.**

### A SHIELD TAKES THE CAP; A HEAL DOES NOT (STANDING, RULED AT BATCH CZ §3)
> **A shield is played BEFORE the blow. A heal answers what just happened.**

CY reported the six shields and changed none of them; **CZ ruled they take the cap** — Divine
Shield, Interpose, Nexus Ward (Magic Barrier until GN), Mantle, Mirror Image and Vespers, all now at `BUFF_DELAY_CAP`.
**The mechanical criterion that separated them from pure buffs is still correct and is not what
decided this**: *what kind of thing is this* and *what should it cost in tempo* are two questions,
and conflating them is why they sat unruled for a batch.
- **THEY ARE A SEPARATE POPULATION AND MUST STAY ONE.** `Ability.SHIELD_SPECIALS` is a second list,
  never its names appended to `PURE_BUFFS`, so CY's table stays checkable as the thing CY derived.
  **`Ability.takes_delay_cap()` is the ONE function that unions them** — `make()` asks it, so
  the two populations can never be capped by two different rules.
- **THE HEALS KEEP THEIR FULL PRICE AND THE NEGATIVE HALF IS ASSERTED.** `check_cz.gd`
  fails if any heal its `HEALS_STAY` names is caught by the cap or sits at or under it. A rule with only its
  positive half checked would let a later batch halve every heal in the game and still pass.

### THE LADDER HAS THREE RUNGS AND EVERY ONE IS WRITTEN AGAINST THE ONE ABOVE (STANDING, CZ §4)
`BASIC_DELAY` **2.0** (a swing) → `BUFF_DELAY_CAP` **1.0** (setup, half a swing) →
`Ability.DELAY_FLOOR` **0.5** (the cheapest an UPGRADE can buy, half the cap again).
- **`up_speed`'S FLOOR WAS A LITERAL `1.0` AND CY'S CAP LANDED EXACTLY ON IT.** Swift was live on
  all 52 pure buffs one day and bought nothing at all the next, in total silence. **CR's rule, one
  rung further down: a floor is a QUOTING SITE even when it quotes a number nobody thought was
  related.** It became a quote of the cap retroactively, by collision.
- **A JUSTIFICATION FOR NOT CHECKING SOMETHING IS A THING TO RE-READ WHENEVER ITS SUBJECT MOVES.**
  `upgrade_fits` fell through to `return true` on the comment "Swift is the one that fits
  everything — every ability has a delay". True for eight batches, false overnight, and the comment
  is what stopped anyone looking. **Nothing in a diff points at a comment.**
- **ASSERT THE GENERAL PROPERTY, NEVER A LIST.** `check_cz.gd` asserts that Swift changes the delay
  of every ability `upgrade_fits` says it fits — true today and true whatever a later batch
  authors, where a list of 52 names would have rotted immediately.
- **ZERO IS DELIBERATELY NOT HERE.** Instinctive Rotation's `eff_delay = 0.0` was a talent's whole
  payload, and no node writes its `free_swap` now; an upgrade must not buy what a node would exist to grant.
- **MANA SHIELD'S `minf(eff_delay, 1.5)` IS INERT AND IS KEPT ANYWAY.** It is a CLAMP: what it does
  now is keep the discount unable to RAISE the cost, which is the exact failure CY caught it in.

## THE ENUMERATION IS `Classes.ability_corpus()` AND IT IS THE ONLY ONE (STANDING, SET AT CZ §0)
**"What are all the abilities in the game?" has exactly one answer and it lives on `Classes`, not
in a gate.** It walks the kits and the pools (the Batch CL enumeration) — the four basics that were a
lineage's override until GS §1 are on their lineages' shelves and are reached there — and resolves talent
grants through **`Talents.granted_ability`**. **The live corpus size is in `docs/state.md`, not here.**
- **DO NOT WRITE A SECOND COPY OF IT IN A GATE.** Five gates each held their own and four of them
  carried one hole for as long as they existed: **a talent node granting an ability that is in no
  pool was invisible to every one of them.**
- **IT LIVES ON THE GAME'S DATA RATHER THAN ON THE TEST**, because a gate that owns the answer is a
  second authority the game itself never consults.
- **`check_cz.gd` KEEPS THE OLD CL WALK AS A NEGATIVE CONTROL.** Its whole job is to still be
  missing what the complete walk reaches; if it ever stops being, the gap closed itself and every
  report about it is stale. **It asserts a SET IDENTITY, not an equality**, so a new class-kit card
  is covered by doing nothing — and an ability outside every kit and pool is in NEITHER walk and
  cannot hide inside the difference. **The kit-override half of that difference closed itself at GS
  §1** (the four basics are on their shelves, which the old walk reads), and the gate asserts it empty
  rather than dropping it.

## A recast that would not improve is REFUSED (STANDING, SET AT BATCH CO)
**THE RULE: a status recast that would improve neither duration nor power is refused, and the
refusal is scoped to abilities whose WHOLE PAYLOAD is the status.** `_recast_refused` is the ONE
answer and `RECAST_GATED` is the set; **its live size is in `docs/state.md`, not here.**

- **WHY IT EXISTS.** `add_status`'s DEFAULT branch resolves a re-application as `max()` on duration and
  power, so a status whose power is a **snapshot of live state** could be recast at a weaker value,
  have that value discarded by the max, and still charge full resource, a full cooldown and the turn.
- **AND FOUR STATUSES ARE NOT `max()`, WHICH THIS BLOCK SAID OF EVERY STATUS UNTIL HS §1.** Each has a
  branch of its own in `unit.add_status`: Burn ADDS its turns, Chilled adds a stack and RESETS its clock
  (so a re-application can shorten it), Poison adds a stack and resets its clock too, and Ruin adds a
  stack and leaves its permanence alone. **One `RECAST_GATED` member writes one of the four** — Glacial
  Prison's Chilled — **and it proposes that write only where no Chilled stands** (the DA §2 bullet below),
  so the refusal's reasoning above is untouched; a reader pricing what a second cast does reads the branch,
  never this block's first sentence. **An ingredient inside a conjunction runs its own branch on its own
  entry** (the conjunction block).
- **THE SCOPE LIMIT MATTERS MORE THAN THE RULE.** An ability that also deals damage, heals, or
  converts a resource **must still cast** when its buff would not improve: that half is worth the
  turn on its own, and refusing it would be a worse bug than the one being fixed.
  **FUNERAL PYRE, STABILIZE, BATTLE SHOUT, RECKLESS ABANDON and BLESSING OF ZEAL are excluded for
  exactly that reason.**
- **DERIVE MEMBERSHIP BY WALKING `_resolve_special`, NEVER BY READING `damage`/`pressure`** — CN's
  trap, and it is the same trap here: those fields are zero on Feint, Guard Change and Kill
  Command, all of which hit hard from inside their handlers.
- **NEVER GATE ON A `power` THAT IS NOT A MAGNITUDE.** Mark of the Hunt, Snare Line, Eye of the
  Storm and Vendetta store `heroes.find(attacker)` in the status power; a numeric test there
  refuses on a hero's slot number. They are excluded and must stay excluded.
- **THE TEST IS EXACT AND COMPUTED AT CAST TIME**, never read off the authored value. Refusing a
  cast that would in fact have improved something is **strictly worse** than the bug. Three things
  the arithmetic must keep: powers recomputed live; **Fleeting normalised** (the target's own
  `mod_status_turns`, as `add_status` applies it); **a negative turn count is permanence, not a
  duration**, so nothing lengthens a battle-long status.
- **RIDERS COUNT AS IMPROVEMENT.** `barrier` is SHARED and `_grant_divine_shield` stamps `divine`,
  so a Devout casting over a Mage's LARGER barrier improves it — it becomes divine, which feeds
  Faith — with neither duration nor power moving.
- **LAYERED FAITH IS NOT SUBSUMED AND MUST BE READ BY THE GATE.** BM's bespoke path pre-adds the
  standing pool, so the recast is **additive**, always improves, and is never refused.
  **Interpose is the same shape** and is the one member of the set that can never refuse.
- **ONE RULE, NOT ONE STRING PER CARD.** No ability description says anything about a second cast:
  it is stated once in the **glossary** (`recast_refused`) and carried in the moment by the tell,
  which lives in `_ability_tooltip` — the one site every surface reads.
- **AN ABILITY THAT PROPOSES NO WRITE AT ALL IS NOT THIS GATE'S QUESTION** (Alms and Divine
  Presence in a kit without Mercy): the handler already logs why, and refusing there would darken
  a button with a reason this rule cannot state.
- **A STATUS DURATION IS DECLARED TWICE AND BOTH COPIES MUST MOVE (STANDING, FOUND AT CR §3).**
  The cast handler writes it, and **`_recast_writes` declares it again** so the gate can predict
  what a recast would do. Leave the table behind and the gate proposes a longer write than the
  handler performs, reads every recast as an improvement, and stops refusing altogether.
  **ANY EDIT TO A DURATION, POWER OR RIDER ON A `RECAST_GATED` ABILITY OWES THE SAME EDIT AT
  `_recast_writes`.**
- **AND A RUNE THAT MOVES A MEMBER'S WRITE IS BUILT IN THE CAST, NOT ONLY IN THE TABLE (GM §3).** EZ built the
  Split Shield into `_recast_writes` alone: the table halved Shieldwall and covered an ally, while the cast laid the
  whole wall and covered nobody. **Shieldwall's handler reads its writes off `_recast_writes` since GM**, which
  makes the two one answer by construction — the shape to copy for any member a rune or a node can move.
- **A HANDLER THAT GUARDS ITS OWN WRITE NEEDS THE GUARD MIRRORED, NOT THE VALUE (STANDING, DA §2).**
  Every other member of the set calls `_apply_status` unconditionally and lets `add_status`'s
  `max()` discard the weaker value; **Glacial Prison does not** — it reads
  `if not target.has_status("chilled")` and never calls it at all. `_recast_writes` therefore
  proposes the Chilled half **only when it would land**, and the freeze half unconditionally.
  Get this backwards and the table reads its own optimism as an improvement.
- **AND A PROPOSAL MUST EQUAL WHAT A *GOOD* CAST WRITES.** `check_co` saturates by casting at
  grade `"good"`, so an entry proposing the PERFECT's duration improves on what is standing every
  time and the card never refuses. **A `special` carrying a POWER needs its own arm** rather than
  a `RECAST_SELF_PLAIN` row, because that table writes `power: 0`.
- **THE REFUSAL DARKENS A BUTTON, NOT A PICK, AND THAT BOUNDS WHAT IT CAN EVER BUY.** For a
  picked-target card the pool is every legal target, so the button dims only when **no** legal pick
  would improve. **That is the honest scope of the rule and not a defect in it** — a per-pick
  refusal would be a second path, which CO forbids: **one door, `_ability_usable`.**
- **`check_co.gd` IS THE ANTI-ROT PROOF AND IT IS A LIVE ONE.** It spawns **two** real battles
  (one party cannot write the whole set), casts every member onto every unit each can reach, and
  asserts the gate's prediction against what actually landed. It also asserts the excluded cards
  OUT by name.
- **FOUND HERE AND FIXED AT CP §0:** Battle Shout, Stabilize and Eye of the Storm call
  `update_status` with a *computed* power after `_apply_status`, and `update_status` **assigns**
  power where `add_status` maxes it — so on those three a weaker recast **overwrote the standing
  buff downward** until CP clamped each call site. All three carry a second payload, so the refusal cannot reach them; widening
  scope to catch them would delete a resource conversion the player wanted.
### ADDING A NAME TO A TABLE IS NOT A CHANGE UNTIL THE MACHINERY REACHES ITS SHAPE (Batch DV §3)
> **Before recording that an ability "joins `RECAST_GATED`", drive the refusal live and watch it
> fire. That table reasons about STATUS writes; a payload of any other shape passes straight
> through it and the membership does nothing at all.**

`_recast_refused` asks `_recast_targets` for a pool and `_recast_writes` for the chips a cast
would lay. **`ashes` writes an integer FIELD**, so `_recast_targets` has no arm for it and returns
`[]`, the loop never runs, and the function returns **false with the card fully armed** — measured,
not reasoned. Adding the string to the list changes no behaviour; its only visible effect would be
`check_co` reporting the card as never exercised, **which reads like coverage.**
- **THE REFUSAL STILL GOES THROUGH `_ability_usable` AND THAT IS NOT A SECOND PATH.** That function
  is the door; `_recast_refused` is one condition inside it, and a bespoke condition beside the
  others (`overcharge`, `preparation`, `reckless_abandon`) is the same door. **A second path would
  be a refusal written at resolution, or in the popup builder.**
- **DO NOT INVENT A PSEUDO-STATUS TO CARRY A FIELD INTO THAT TABLE.** It puts a name in
  `_recast_refusal_note` that `STATUS_INFO` cannot render and the player holds no chip for.
- **AND THE BESPOKE CONDITION OWES THE TOOLTIP LINE, LIKE EVERY OTHER ONE.** CO §3's rule: a
  darkened button with no reason reads as a bug. Where the refusal has two genuinely different
  causes they get two sentences — an armed phoenix is a resource still held; a spent one is gone.

### THE AUTOPLAY HEURISTIC'S REFUSAL LIST IS AN ORACLE FOR PLAYER-DOOR GAPS (Batch DV §3)
> **The bot's rotation refuses things the player's door permits. Where the bot's guard means "this
> cast would do nothing", that is a defect in the door. Where it means "this cast is a bad idea",
> it is policy and must NOT be promoted into a refusal.**

`ashes` was found by accident during an audit of something else, and **`check_co` structurally
could not have found it: it saturates the MEMBERS of `RECAST_GATED`, so it measures the list rather
than the candidates for it.** The bot's list is the other half of that question and is free.
- **THE TEST IS THE HANDLER, NOT THE GUARD'S SHAPE.** Hold Breath's bot guard reads
  `not u.has_status("held_breath")` and looks identical to a waste refusal — but the handler also
  pays **+40 Focus**, so a recast is never nothing. Snare Trap also fires `_hit_and_run`; Renewal's
  Perfect pays a burst. **Refusing any of those is the strictly-worse bug arriving through the fix
  for the first one.**
- **AND THE BOT'S GUARD IS NOT AN EXACT ORACLE EVEN WHERE IT POINTS AT A REAL GAP.** Deadfall's
  `deadfall_armed <= 0` also refuses a part-spent or DORMANT deadfall, and a recast on either
  genuinely restores charges and clears the rest. **Derive the exact condition from the handler;
  the bot only tells you where to look.**
- **AND THE OTHER DIRECTION IS A DEFECT IN THE BOT: IT PLAYS BY THE PLAYER's RULES (IL §3, the designer's).** *A sim whose
  bot can do what the player cannot produces figures that do not describe the game* — not different figures, wrong ones.
  **A card whose pick has a qualifier narrows in `battle._enemy_pick_pool`**, which the player's picker and every place the
  bot aims the card ask — the drafted hook, and for Execute the Swordmaster's rotation too — so the bot aims where the picker
  would let him and a qualifier written anywhere else is one the bot cannot see. Execute's and seven cards' since IM §3b
  (`check_im` §3b walks the corpus for any other, and `check_il` §3 holds Execute's qualifier to the door, the button, the
  pool and the hover). A card the bot could aim nowhere is skipped, never cast at a body the player could not choose.
  **And the bot pays the price the door charges (IN §3)**: every arm of the rotation and the enemy's three choices test
  `_eff_cost`, never a card's list price, so under Warded the bot never picks a card the door would not let him pay
  (`check_in` §3 drives every lineage at every resource level).
  **THE BOT MAY PLAY WORSE THAN A PLAYER. IT MAY NOT PLAY BY DIFFERENT RULES (IU §0.2, the designer's).** A POLICY — the
  bot choosing, as it chooses not to aim a support card at a companion — is a constant bias that cancels in a comparison;
  a RULE — a price, a cooldown, a cap, a door — is a different game. So the bot swaps a companion through the picker's
  own builder, `battle._swap_choice`, at the player's `SUMMON_SWAP_COST` and `SUMMON_SWAP_DELAY` under the shared
  cooldown, and **every place the bot's rules differ from the player's is one row of a census of record**
  (docs/reports/IU-bot-divergence.tsv, held by `check_iu` §4b): every RULE is a defect, and **since IV none stands** —
  IU repaired two and IV the other ten, so the census holds RULE 0, a ceiling that does not rise (`check_iv` §3b): **a
  batch that finds the bot playing by a different rule repairs it in that batch.** Every POLICY carries its reason, and
  every MODEL is named the bot standing in for the player's hands.
  **THE BOT ANSWERS WHAT A PLAYER ANSWERS, THROUGH THE SAME DOOR AND IN THE SAME ORDER (IV §1a)**: a rune cache — the
  elite's and the bargain's — through `Run.take_rune_pick`,
  the door the hero's screen commits through, after the draft; a merchant's buy asks the counter's door before the gold
  moves; the rotation's pick asks `_ability_usable` like the button.
  · **A PICK THAT CAN PRODUCE NOTHING IS REFUSED WITH A REASON. A PICK THAT PRODUCES LESS IS OFFERED (IL §0.7, the
    designer's; built at IM §3b).** `battle._pick_dud` says why a body would produce nothing — each arm asks what its
    handler asks — and `_enemy_pick_pool` offers the rest. **Firedraw, Transference and Cryoclasm** move a thing onto the
    body picked from another enemy, so the one body holding it is refused; **Cull, Requiem, Funeral Pyre and Pyre Wake**
    consume what the body carries, so a body carrying none is refused; **Hunt** strikes a clean body for the floor of 1 and
    its Break damage — its base paid — and is offered. **The door asks the pool too** (`_ability_usable`): a card that moves
    a thing from another enemy offers nobody when the last one standing holds it, and is not cast. **A weaker choice is the
    player's to make**: a game that refuses every suboptimal pick plays itself. **A card whose handler grows a case that
    produces nothing owes `_pick_dud` its arm in the batch that writes it.**

### ESTABLISH WHY A STRUCTURE IS DEAD BEFORE DELETING IT (Batch DV §1)
> **Dead code is deleted rather than zeroed — but a structure ORPHANED by a later change is a LOST
> FEATURE, and one that was never wired is scaffolding. Only the second is a deletion. The first is
> a design question, and answering it by deleting is answering it.**

**`CLASS_POOLS` was the worked example and it read exactly like scaffolding**: 61 entries no run
could reach, and `run_state.gd`'s own comment saying nothing read them. **It was live** — Batch AH's
award drew 1 from the spec pool and 2 from the class pool, and **Batch AN §4 re-pointed the award
and DELETED `roll_ability_offer`**, leaving the pools standing on purpose.
- **THE PROVENANCE IS THE TEST, NOT THE CURRENT REACHABILITY.** Both cases look identical today.
  Ask what deleted the reader, and name the batch; `test_batch_an` §1 asserting a function *absent*
  is the kind of evidence that settles it.
- **AND A DEAD STRUCTURE CAN BE THE LAST LISTING OF LIVE CONTENT.** Seven abilities were authored,
  resolving and fully implemented, and **`CLASS_POOLS` was the only list in the game that named
  them** — deleting the container would have deleted the record of the contents. **Before deleting a
  structure, ask what is reachable ONLY through it**, and count it.
- **THE WORKED EXAMPLE IS CLOSED AT BATCH DY §3, AND THE ORDER IS THE RULE IT LEAVES BEHIND.**
  **RE-HOME WHAT IS REACHABLE ONLY THROUGH A STRUCTURE BEFORE YOU DELETE THE STRUCTURE, AND IN THAT
  ORDER.** All seven went into live pools first — five draft, two boss — and the container was
  removed behind them, so `ability_corpus()` read **227 on both sides of the batch**. Deleting
  first would have dropped it to 220 mid-batch and moved the printed population of roughly fifteen
  gates for no reason at all, and every one of those movements would have had to be un-moved.
- **AND THE DELETION'S REAL COST WAS THE READERS, NOT THE CONTENTS.** Nothing in a run read
  `CLASS_POOLS`, and `pool_ability()` never consulted it — but **eighteen suites and gates did**,
  and a grep for the constant found only some of them: `class_pool()`, its accessor, had callers
  the constant's name never appears beside. **SWEEP FOR THE ACCESSOR AS WELL AS THE CONSTANT.**
  Each reader is re-pointed at the live structure that answers the same question, or inverted to
  assert the container's ABSENCE off the source (`test_batch_an`'s idiom for `roll_ability_offer`);
  **a check that survives deletion by asking an empty dict a question is worse than a red.**

## THE TRAPS — RULES THAT WERE BURIED IN BATCH BLOCKS (GATHERED AT BATCH CW §1)

**Every one of these cost a batch something.** They were stated inside a narrative and would
have been lost with it. **Live counts belong in `docs/state.md`; the rule is what is here.**
**THE INSTRUMENT HALF OF THIS SECTION IS IN `docs/instrument-rules.md`** under its own heading —
gates that pass without asking their question, the `master.html` stamp gate, the suites and the
harness, and the shell, the engine and the files. **The two below are the ones about the GAME.**

### A DOCUMENTED EXCEPTION THAT OUTLIVES ITS JUSTIFICATIONS (Batch DR §2)
**A SUSPENSION OF A STANDING RULE MUST BE DELETED WITH ITS REASONS, NOT UPDATED AROUND THEM.**
`classes.gd` carried a comment suspending *"no ability may be a strictly better version of another
in the same pool"* over one card, **for two named reasons — and both reasons were later removed by
batches that had no cause to look at that card.** The acquisition channel died at DO (the ability
it was distinguished from became draftable); the Perfect died at CR (a suite asserts the `force`
argument gone). Neither batch touched the comment, so the exception stood for two batches reading
as a live decision.
· **A DOCUMENTED EXCEPTION THAT OUTLIVES ITS JUSTIFICATIONS IS WORSE THAN AN UNDOCUMENTED ONE,
  BECAUSE IT READS AS DELIBERATE.** An undocumented one gets found by the next audit; a documented
  one gets believed.
· **THE SHAPE TO SWEEP FOR: "strictly worse, but acceptable because X and Y".** When a later batch
  deletes X or Y, nothing points back at the comment. Same species as the stale ~96 denominator CD
  swept, the `53 of 204` figure DJ pinned, and `_hold_freeze`'s header — which said THREE callers
  while there were four, and named a `force` no caller had passed since CR.
· **WHEN THE REASONS ARE DEAD, THE EXCEPTION IS DEAD.** DR deleted the comment AND retired the
  card rather than re-justifying either.
· **AND A COMMENT RECORDING A REMOVAL NAMES THE THING REMOVED**, so an absence check must strip
  comments first or the record reads exactly like the removal not having happened. `check_dr` §4
  strips, and its negative control puts the name back in a comment and confirms the gate stays
  quiet, then puts it back in code and confirms it reds.
· **AND THE MIRROR OF IT, WHICH COST BATCH DT A RED: A COMMENT EXPLAINING THAT A FILE DOES NOT DO
  X NAMES X, AND A FINGERPRINT THAT MATCHES ON X THEREFORE MATCHES THE COMMENT.** `check_ds`'s
  header set out to record that the gate does not hand-roll the ability corpus, spelled both of
  `check_da` §3's marks to say so, and `check_da` went red on the first run naming `check_ds` as a
  hand-rolled walk. **THE FIX IS NEVER THE EXEMPTION** — an exemption granted to a sentence blinds
  the rule to a real violation arriving in that file later. `check_da` solves it for its own source
  by splitting the literals at runtime; a COMMENT cannot concatenate, so the names stay out of the
  prose and the paragraph says why they are absent. **The general form: before writing a comment
  that names a banned string, ask whether anything greps for it.**

### NAMES THAT LOOK WRONG AND ARE RIGHT — NEVER "CORRECT" THEM
- **THE DEVOUT'S POOL KEY IS `inquisitor`, NOT `devout`.** `SPEC_INFO["inquisitor"]` carries the
  display name "Devout" and master.html's draft table prints "Devout", so **the docs and the code
  disagree BY DESIGN and have since the spec was named**. A `"devout":` key raises nothing,
  resolves nothing, and ships cards no hero can ever be offered — **it fails silently and costs a
  whole third of a batch**. test_batch_ce pins all three halves: the key present, `"devout"`
  absent, `SPEC_INFO` still displaying Devout.
- **THE SURVIVALIST'S SPEC ID IS `mystic` AND MUST NEVER BE RENAMED.** Saves key on it.
- **`wild_communion_step` IS THE BEASTMASTER'S; `communion_ranks` IS THE DEVOUT'S. THEY ARE
  DIFFERENT SPECS AND SHARE NO COUNTER AT ALL.** They have been crossed once already. The trap is
  asserted in BOTH directions and `test_batch_ay` §6 walks each spec's writers to prove the separation.
- **THESE `_step` FIELDS ARE FLOATS AND ARE DELIBERATELY ABSENT FROM `Runes.STAT_INT_KEYS`**
  (`wild_communion_step`, `absolute_step`, `conduit_step`). Adding one there
  coerces 1.5 to 1 **with nothing crashing** — the payload silently pays a third less.

- **AN ENEMY ABILITY'S `"target": "ally"` MEANS *OWN SIDE*, NOT "somebody else" — AND THERE IS NO
  `"self"`.** `Ability.Target` is `{ENEMY, ALLY}` and `Enemies.config` maps the literal string
  `"ally"` and nothing else, so **`"target": "self"` is silently unmapped and falls through to
  `Target.ENEMY`** — a boss authored that way wards a hero. **Every self-cast in the game is
  tagged `"ally"`**: the Hollow Crown's Regalia, the Fen Lurker's Submerge, the guards (Shield Guard, Rootguard and
  Bog Guard) and the braces (Frozen Stance and Moss Shell), the Rimehorn's Frost Fury, a slot that is never cast, and the warband's
  Malice spends — Rally, Entrench, Raise and Overrun.
  **The unit a support cast lands on is chosen in `_enemy_support_action`, and a spend's in `_warband_spend`, which
  `_declare_intent` asks (JL §1) — not in the data** — re-point a cast there, never in the JSON.
- **A PAYLOAD SHARED BY TWO ABILITIES MUST LOG `ab.display_name`, NEVER A LITERAL NAME.** The
  `enemy_shield` branch printed the string "Shielding", which was harmless while one ability used
  it and became a lie the moment a second did — the Hollow Crown announced its Regalia as the
  Shieldmaster's card. **`_resolve_special` has `ab` in scope at every branch; use it.** A message
  that names the caster twice ("X shields X!") is the same tell that a branch never expected a
  self-cast.

## Architecture (all UI built in code, no editor scenes)
- `scripts/run_state.gd` (autoload `Run`): party/items/gold/the LINE/zones,
  save (user://run_save.bin v19, auto-saved at every step onto a node, at every
  resolution, and inside a fight as each party loss lands — GH; `resume_scene` places
  a resumed run — GF), relic slots
  (max 3) and who holds each held one (KD), the offer table (MODIFIERS/REWARDS), merchant+event scheduling,
  and the ability-upgrade pool.
- `scripts/settings.gd` (autoload `Settings`): volume/fullscreen.
- `scripts/classes.gd`: hero configs, core kits, spec info/abilities, passives.
- `scripts/talents.gd`: ONE tree of 27 nodes in three tiers of nine, bought
  per CLASS (Batch FX — the twelve spec trees are deleted). {id: ranks}
  learned dicts (ranks always 1). `apply_payload` shared with shop runes, and
  the ONE read site for a payload's `condition`. Owns `ability_names`
  (Run.owned_ability_names forwards to it — autoloads don't resolve inside a
  class_name script).
- `scripts/relics.gd`: permanent unlocks (user://relics.json), 1 per boss kill.
- **THE BATTLE SCRIPT IS SIXTEEN FILES (ELEVEN SINCE LR, the designer's shape; FIVE MORE SINCE refactor/battle-resolve), ONE CHAIN OF `extends`, LOWEST FIRST**:
  `scripts/battle.gd` (every constant, variable, signal and static, the ledgers, the sim reports and the small helpers
  every layer calls) ← `battle_warband.gd` (the enemy's mind: intent, Malice and its spends, combos, the boss questions)
  ← `battle_rules.gd` (the card's door: `_ability_usable`, the recast refusal, who a card may aim at) ←
  `battle_display.gd` (the turn bar, the strips, the chips, the skill-check bar) ← `battle_statuses.gd` (the status
  door, conjunctions, holds, ticks, every engine's meter, heals) ← `battle_strike.gd` (the shared door's pieces, misses,
  damage taken and deaths, the rule engines, units entering the field, companions) ← `battle_cast.gd` (`_resolve` and
  `_resolve_special`) ← `battle_specials_warrior.gd` ← `battle_specials_mage.gd` ← `battle_specials_cleric.gd` ←
  `battle_specials_hunter.gd` ← `battle_specials_enemy.gd` (refactor/battle-resolve: each arm of `_resolve_special`'s old `match` is its own `_special_<name>`, by class pool, reached through `SPECIAL_ARMS` in
  `battle.gd`; they sit above `battle_cast.gd` because five arms call what only it holds) ← `battle_bot.gd` (the sim bot's rotation) ← `battle_end.gd` (victory, defeat, spoils) ←
  `battle_menus.gd` (the action bar, pickers, items, tooltips, windows) ← `battle_scene.gd` (the one `scenes/battle.tscn`
  attaches: the fight's start and the spawn, the turn loop, the debug menu and the keyboard). **Where a rule or a gate says `battle.gd` it means the sixteen**:
  the battle script, read as one text through `battle_source.gd` (`docs/instrument-rules.md`). **A function whose body moved into
  pieces reads as itself and its pieces** through the door (`composed_of`): `_resolve_special` is its dispatcher and every
  arm, in the old arm order; `_resolve` is itself and its stages (`_resolve_target` … `_resolve_close`, one `ResolveCtx`
  a call carrying the locals they share), in the order the cast runs.
  · **A DECLARATION IS WRITTEN IN `battle.gd` AND NOWHERE ELSE** — a constant, a variable, a signal, a static — because
    `get_script_constant_map()` lists only a file's own, and `Classes.FIGURE_SOURCES` and the figure doors read `Battle`'s
    off that one file; a static function the sim calls on the script stays there too. `check_lr` §2 holds it.
  · **A FUNCTION GOES IN THE LOWEST FILE THAT CAN SEE EVERYTHING IT CALLS**: a file cannot call a function written only in
    a file above it (Godot refuses it at parse time), so a helper a lower layer needs moves down, never up. Nothing is
    written twice (`check_lr` §3): a child's copy would override the base's in silence.
- `scripts/unit.gd`: combatant node (sheet animations, bars, status chips,
  bleed buildup meter, outline shader hover).
- Screens: main_menu → draft (pick 4 + relics) → class selection (`spec_choice.tscn`: three engine runes dealt, one taken — GK) →
  map (THE hub: the road, four hero cards, potions, burger; its first arrival hands the held relics, an event's at the next — KD) → offer (before
  every elite/mini-boss) → battle → sometimes shop and/or event → back to map.
  party.tscn is the HERO SHEET now, opened from a card.

## STANDING RULES — TALENTS ARE META PROGRESSION (Batch BM)
**A CELL BOUGHT IS A CELL WORN (Batch FX).** BM's load-bearing rule was that buying a cell
unlocks an OPTION and equipping it is a separate act — you picked ONE node per row and it locked
for the run, so owning all three cells of a row made that row a real three-way argument. **FX
RETIRED IT WITH ITS PREMISE**: the one class tree has no rows and no node in it is exclusive
(ruled by the designer), so there is nothing left to choose between, and an equip step would be
a click that can only ever say yes. **Every cell a class owns is on every hero of that class,
every run.** Do not re-add an equip step without a constraint for it to choose against — that is
a new design, not a restoration. `Talents.can_buy` and `Talents.can_refund` are the two
questions now; `can_equip`, `equipped_learned` and `Profile.equip_cell` are deleted.
· **EARNING** — 1 point per CLASS per ZONE BOSS defeated (3 a completed run; a zone-2 wipe still
  banks 1 or 2, and that partial credit is the mechanism, not a rule). Only classes that PLAYED
  earn. Points are PER CLASS and never transfer; banking is uncapped. **NOTHING IN A RUN AWARDS
  ONE** and the END BOSS awards none either — it awards a relic and opens a tier.
· **SPENDING** — a cell costs its TIER: 1, 2 or 3. **27 cells = 54 points a class = 18
  completions.** `Talents.cell_cost`, `tiers_open` and `spend_gate_met` are the ONE place any of
  it is decided.
· **RESPEC** — free, any time OUTSIDE a run, NEVER during one. The build screen's `_locked()`
  is the gate and every mutator re-checks it. A single refund that would strand the tier above
  it is refused (`Talents.can_refund`); the respec clears every tier at once.
· **A TIER HAS TWO GATES AND NEEDS BOTH (FX).** The DIFFICULTY gate is GLOBAL — tier 1 at
  difficulty 1, 2 at 2, 3 at 3, for EVERY CLASS AT ONCE (`Talents.TIERS_OPEN`, BM's `[0, 3, 6, 9]`
  read in tiers). The SPEND gate is per class: `TIER_SPEND_MIN` cells owned in the tier below open
  the next. **THE SPEND MINIMUM IS THE DESIGNER'S TO SET AND 3 IS A CANDIDATE** — `docs/reports/FX.md`
  §1 prices both ends of its 1-9 range. A fresh save has NO tiers, NO points and no talents.
· **VERSIONS** — `Profile` is **v3** (FX: the ledger keys to the CLASS) and reads a **v2 profile
  by a one-step migration** that folds its twelve spec purses into four. **Its floor,
  `MIN_VERSION`, is 2 — the oldest version this build carries a migration for** — so a v1 profile
  is REFUSED rather than silently zeroed. The run save is **v19** and **a pre-v10 save is REFUSED and
  cleared** (the final zone gained a 17th slot; a v9 map has no position after its boss).
  **v11 (CT), v12 (EG), v13 (GF), v14 (HK: the rune bag, the crest and the waiting drops), v15 (HR: the
  bag's class and core runes handed to their heroes on load), v16 (KB: two cards' names read by the save's version,
  two cores made ordinary runes), v17 (KD: who holds each held relic — a v16 save loads with its held relics owed,
  handed at the next map arrival), v18 (LC: the Decay and its ward — a v17 save loads with the Decay at 0, unwarded)
  AND v19 (the event engine: the run's flags, its returning events, the event in progress and the event a fight
  interrupted — a v18 save loads with none of them) ARE ALL TOLERANT AND NONE MOVED THE REFUSAL
  THRESHOLD** — the
  threshold is a claim about a structure this build cannot walk, and a version bump for a field
  with a sane default is not one. **DO NOT RAISE THE THRESHOLD TO MATCH THE VERSION.** **AND A SAVE FROM A NEWER
  BUILD IS REFUSED AND KEPT (HL §5, ruled — `Profile`'s shape)**: above `Run.SAVE_VERSION` `load_run` refuses, and
  `save_run` and `clear_save` are no-ops while the file is on disk (`new_run` clears through `clear_save`); the main
  menu says so, Continue dark. It guards from the next version bump on, never an older build reading a newer save, and
  the floor did not move. **HR's v15 is the first bump it guards**: an HQ build refuses a v15 save and leaves it
  byte-identical (driven at HR §1). **A bump raises `SAVE_VERSION`, the one constant `save_run` writes.** **AND A BUMP
  IS FOR A KEY AN OLDER BUILD WOULD WRITE AWAY, NOT FOR A VALUE IT WOULD READ GENEROUSLY (IB §0.2, the designer's)**:
  an older build reads every key it knows and writes back every key it knows, so nothing is lost by a value it reads
  generously — IA's third core slot, which no save carries — and the ceiling exists for the destructive case, a key an
  older build drops on its next save. **The refusal costs more than the misreading**: `save` is a no-op while refused,
  so a bump would turn a cosmetic *3 of 2 slots filled* into a session that cannot be saved. **GH MOVED NO
  VERSION**: a fight's losses are written to `hp`, `mana` and `items`, which v13 already carries, and
  to one member key, `companions_standing`, riding the party dict the way `bm_equipped` does. **Nor did LD**: a hero's
  lasting wounds are one more member key, `wounds`, guarded at the load.
· **DELETED, NOT ZEROED** (each pinned ABSENT in test_batch_bm): `Run.award_talent_points`,
  `Run.award_spec_point`, `member["talent_points"]`, `member["talent_flex"]`,
  `Talents.can_learn`, `Talents.purse_for`, `Talents.points_spent`, `MAX_PER_ROW`, the events
  verb `talent_points` and both relics' `start_talent_points` hook. **`Run.tally` never had a
  talent counter** — checked, not assumed; the brief expected one. **AND AT FX:** `LANE_TREES`
  (the twelve trees and their 324 nodes), `LANE_NAMES`, `TIER_ROWS`, `ROWS`, `CAPSTONE_ROW`,
  `LANES`, `CELLS_PER_SPEC`, the row functions, `can_equip`, `equipped_learned`,
  `Profile.talent_equipped` / `equip_cell` / `unequip_row` / `equipped_talents`, and the lane
  build `DOD_SIM_BUILDS` drove (`RunSim.builds`, `_target_lane`, `rows_built`). **The variable
  itself is still read, only to warn that it is retired**, so it is the one name on this list
  that is not absent.
· **SUPERSEDED FIGURES, NAMED AS SUPERSEDED: BK's 10.9 / 10.8 / 6.0 talent points per hero per
  run, and every "nodes owned entering a boss" reading before BM.** They measured a per-run
  purse that does not exist. Never compare a post-BM number against them. **AND EVERY SIM FIGURE
  TAKEN FULLY TALENTED BEFORE FX MEASURED A PARTY WEARING ONE LANE OF EACH SPEC TREE; A
  FULL-DEPTH SIM AFTER FX WEARS ALL TWENTY-SEVEN NODES OF THE ONE TREE.** Not the same party.
· **THE HANDOFF** is `Run.equip_spec_talents(idx)`, called from `Run.awaken`, the one door the
  class-selection screen and RunSim.start_run both use (GK). A real run reads `Profile.worn_talents` for the
  spec's CLASS; a SIM reads `Run.sim_talents`, installed by `RunSim.install_builds`. **RunSim
  CALLS Profile nowhere at all** — a sim that read the player's ledger would make every baseline
  depend on whoever ran it.

## STANDING RULE — ONE TALENT TREE, KEYED TO THE CLASS (Batch FX, ruled by the designer)
> **One tree, not four: twenty-seven nodes in three tiers of nine at 1 / 2 / 3, a 54-point tree
> every class buys into out of its own purse. A talent may not touch a rune, an ability, a
> passive or an engine — so every node is a stat payload on a field the battle already reads.**

**THE SHAPE IS THE DESIGNER'S, AND ITS REASON TRAVELS WITH IT.** FW measured that under that line
nothing left is class-specific — any two class trees would share at least 49 ideas by arithmetic —
so four trees would be one list dealt four times. **The specs still exist; only the talent layer
merged.** A Berserker wears the Warrior's cells.
· **NO TWO NODES WRITE ONE FIELD.** A node is a second magnitude of another only by sharing its
  field, and `check_fx` §1 asserts the tree holds none. That is the whole of BM's row-8 rule that
  survives the lanes.
· **A TALENT WRITTEN LATER STANDS INSIDE FIVE EDGES, AS THE TWENTY-SEVEN DO (RULED AT JZ, JY's RULING 13, THE
  DESIGNER's).** The run's setup — gold, the shop, the pouch, rewards — is a relic's, never a talent's; *a talent may not
  touch an engine* means its meter only, not the ordinary stats an engine counts; the four class passives are off-limits;
  no talent touches the basic attack; and a talent counts statuses, never reading a named one.
· **A NODE MUST PAY EVERY CLASS THAT CAN BUY IT.** The tree is one population of four classes, so a
  field read for one currency pays a whole class nothing — the project's most common shipped
  defect, a payload that attaches and pays 1.0000. **FX swapped four of its brief's twenty-seven
  out for exactly that** (regenerating resource paid no Warrior and no Mage; a Perfect paying Mana
  paid no Warrior; two had no field at all). **A node on a per-currency field writes every
  currency's field or it does not ship** — the Rage-and-Mana node is the worked example — and
  `check_fx` §4 drives every node on all four classes.
· **A NODE'S TEXT MUST BE TRUE WHEN EVERY HERO HOLDS IT (GB, ruled by the designer).** In a tree
  every hero of a class wears, the whole party holding a node is the ordinary case, not the edge.
  **A node whose payout depends on who else holds it has text that is false for some of them**: a
  re-pick onto another hero sends the blow to a second holder, and a read that takes only the first
  living holder pays the others nothing. Enemies Look Past You was retired for the first shape (FY
  §1: with all four holding it, three of the four were targeted MORE), and GA refused two
  alternates for the second. Deflection took the cell because its read site asks about the defender
  and nobody else. **Redundant is not false**: Heal More When Low and We Do Not Break stamp the best
  holder's figure on every hero, so a second holder adds nothing and both cards stay true, and both
  stay (GA). Read the full-party case off the read site before writing the card.
· **WHERE A SURVIVING NODE ALREADY SAID THE THING, ITS MAGNITUDE AND WORDING WERE TAKEN**, and the
  comment above each node in `talents.gd` names it. A node with no precedent carries a PROPOSED
  number and the reference it was priced against; each is the designer's to re-rule (FX §3).
· **TWO NODES ARE PARTY-WIDE BY THEIR READ SITE** — the Last Hope and Devoutness fields stamp the
  best holder's figure on every hero — so two holders in one party do not stack. That is the read
  site's shape and not a defect in the node.
· **AND THE NODES OTHER STANDING RULES NAME ARE GONE.** Rules throughout this file cite a deleted
  node as their worked example or as a live source. Among them:
  - BH §2's lane grid.
  - EP §4's Bared Guard refund (`sm_def_stance`).
  - FN's two zero-worth pairs (Avatar of Ruin, Overkill), and FO's `Overkill` label collision.
  - ER's Loyalty thresholds and rates (Kindred, Lone Bond, None Left Behind, Absolute Devotion,
    Ancient Pact, Wild Communion).
  - The governor table's node terms (Steadfast Bond, Wild Rotation, Deep Focus, Conduit, Soul
    Glut).
  - DR §1's cooldown callers, and CZ §4's Instinctive Rotation.
  - BR §1's Rally and Iron Will label collisions, and CK's note that the Warden talent keeps the
    name Iron Will. The `iron_will` chip keeps the name, and the node that writes the field wears
    it again — Iron Will, FX's *Mitigation per Debuff You Carry* its words' first line (IK §4, the
    designer's: the name wins).
  - FO §1's floor for Deepening Hex (`RUIN_FLOOR` 3, priced as Avatar of Ruin's 5 − 2) and FO §2's
    Wide Watch retirement (Overkill already kept Focus whole). **Both reasons went with their
    nodes, and BOTH WERE RULED AT FY** (the designer): the floor was re-derived against the live
    game to 8 (`10 - 2`), and the Wide Watch stays retired because the Shared Mark holds its place.
    The two rules below say so where they stand, and `check_fo` §1c and §2a carry both.

  **Read every such citation as the record of why the rule exists, not as a claim that the node
  is live.** The node is deleted and its field is DORMANT: the read site stands and nothing writes
  it, unless one of the twenty-seven carries the field (the comment above each node in
  `talents.gd` names its precedent). **The rules themselves stand**, for the day a tree, a rune or
  a card writes the field again. `docs/reports/FX.md` §9 counts the dormant fields.
· **THE FOLD WAS MAX, NOT SUM, AND IT HAPPENS ONCE** (ruled by the designer): a merged purse takes
  the highest of its class's three spec purses, because the tree is a third the size of the three
  it replaced. After a profile's first save at v3 the twelve purses exist only in a backup, and
  `main`'s v2 build refuses the v3 file — without deleting it — until the merge lands there.

## STANDING RULE — A RELIC SETS UP THE RUN; A TALENT CHANGES WHAT A CLASS DOES IN A FIGHT; ONLY A RUNE KNOWS THE SPEC (Batch EN §4, amended at GE §2)
> **Both are permanent meta-progression, and nothing in the project said what each was FOR.
> The read site is what separates them, and it separates them cleanly.**

**THIS IS DERIVED FROM THE CODE, NOT ASSERTED.** `relics.gd`'s own header names every hook and
where each is read, and the sites are: `new_run` (the opening purse and pouch), **battle
SPAWN** (base stats, written before turn one), the victory screen, `award_gold`, shop
prices, elite spoils, and the clearing heal for a hero left down. **NOT ONE RELIC HOOK IS READ WHILE A TURN IS RESOLVING** — swept over every
read site of `relic_add` / `relic_dict` — and since KD `hero_relic_add` / `hero_relic_dict`, read in `_spawn_units` alone —
which land in `_spawn_units`, `_check_end`,
`new_run`, `award_gold`, `claim_reward`, `victory_heal_pct`, `fallen_heal_pct`, `clearing_heal_note`, the price functions (`draft_price`,
`blacksmith_price`, `rune_price`, `decay_ward_price`, `wound_treat_price`, and the shop's and RunSim's `_price`) and RunSim's `on_battle_end`. And the header's own
*"NEEDS PLUMBING (declared out for now)"* list — on-kill and per-turn procs, revive-on-death,
enemy-side auras, DoT-tick and Break-damage multipliers — **is precisely the in-combat category.**
A talent counter, by contrast, is a `BattleUnit` field read inside `battle.gd`'s combat math, and
the one talent tree is **the only meta layer that reaches a turn as it resolves.**

**THE SECOND AXIS FOLLOWS FROM WHEN EACH IS CHOSEN.** Relics are assigned at the DRAFT, **before
specs are chosen**, so a relic *cannot* be about a spec — no relic hook reads one. *Since KD a held relic is
handed to its hero on the first map, after the classes are chosen (an event's at the next arrival), so the player knows the spec he hands it to;
the relic still reads none, and pays its holder whatever his spec.* Talents are copied off `Profile` the moment a hero is awakened and locked for
the run, **but since FX the tree keys to the CLASS**: every hero of a class wears every cell the
class has bought, whichever spec he is, and every node must pay every class that can buy it — so a
talent cannot be about a spec either.

**NO PERMANENT LAYER IS SPEC-SPECIFIC ANY MORE (RULED BY THE DESIGNER AT GE §2), AND THAT IS WHAT FX
INTENDED, NOT A GAP IT LEFT.** A relic reads no spec because it is chosen before a spec exists — it pays every hero, or since KD its holder
whatever his spec; a talent is class-wide because one tree serves every spec of every class. **THE ONE LAYER THAT CAN
STILL BE TIED TO A SPEC IS THE RUNE** — bought by one hero, for one run, scoped to his class, and tied
to a spec's ENGINE by the offer gate that withholds it from a hero whose slots do not hold the engine
it reads (the spec scope went at HC §1). Stated here so the question is closed rather than left for a
later batch to infer.

**THE RULE FOR A FUTURE AUTHOR, AND THE TELL IS THE READ SITE:**
- **If the effect must be read while a turn resolves, and pays every hero who wears it whatever his
  spec, it is a TALENT.** It costs points, it is bought per class, it is gated behind a difficulty
  rung, and it must pay every class that can buy it (FX). **An effect that must know which spec the
  hero is cannot be one** — the tree has no spec to know.
- **If it sets the run up — the purse, the pouch, the shop, the spawn line, what a victory pays,
  what an elite drops — it is a RELIC.** It is earned automatically, it pays every hero — or its holder
  alone, where its hook is a battle-spawn stat (KD, below) — and adding one on an existing hook is **pure data**.
- **If it is this run's kit rather than this account's — a stat, a resource, or the mechanics and
  values of a core ability, draft ability or passive — it is a RUNE** (the charter, Batch EM).
  Runes are the run-scoped, per-hero, bought layer between the two permanent ones. **AND IF IT MUST
  KNOW WHICH SPEC THE HERO IS, IT IS A RUNE (GE §2, ruled by the designer)**: a rune is bought by one
  hero, which is what makes it the only layer that can know — **and since HC §1 it knows by READING
  THE ENGINE**: it is scoped to his class, and `Runes.ENGINE_READ` offers it only while the engine it
  reads is slotted (the block *A RUNE IS SCOPED TO ITS CLASS* below).
- **A NEW HOOK IS A BIGGER DECISION THAN A NEW RELIC.** Every hook was built to be read at one site;
  a second read site for one hook is how the vocabulary stops being auditable, and several hooks
  already have more than one (`docs/state.md` carries the census).

**WHAT THIS RULE DOES NOT DECIDE.** It says what each layer is FOR; it does not say a relic must
stay party-wide — **AND SINCE KD A RELIC BELONGS TO ONE HERO WHERE ITS HOOK PAYS ONE** (CX's ruling; its two questions
answered at JZ, JY's ruling 12, the designer's; built at KD):
- **THE BATTLE-SPAWN STAT HOOKS PAY ONLY A RELIC's HOLDER** (`Relics.HOLDER_HOOKS`: attack, typed damage, maximum
  health, armor, Speed, crit, Constitution, resistances) and **EVERY OTHER HOOK PAYS EVERY HERO** — the four the ruling
  kept (`victory_heal_pct`, `victory_mana_pct`, `fallen_recover`, `resource_floor_pct`) and the six that set up the run.
  A relic on a holder hook is HELD (`Relics.is_held`); **no relic mixes the two kinds**, and a new hook is classified
  one or the other in the batch that writes it (`check_kd` §1).
- **A HELD RELIC IS HANDED ON THE MAP, AFTER THE CLASSES ARE CHOSEN, THROUGH ONE DOOR** (`Run.hand_relic`; the map's
  hand-out and the bot's policy both): the arrival walk opens it first, before any hero's pick, and an event's relic is
  handed at the next arrival. Until it is handed it pays nobody. `Run.relic_add` / `relic_dict` refuse a holder hook;
  the spawn reads a hero's own (`Run.hero_relic_add`).
- **THE TWELVE STAT RELICS PAY THEIR HOLDER TWICE WHAT EACH PAID EVERY HERO** (the designer's balance ruling at KD,
  *Double them*), and each says *The hero holding it*.
- *Four of KD's six readings* (all six in `docs/state.md`'s KD's RULINGS OWED): a relic that pays every hero is handed to nobody; one hero may hold several;
  a holder is kept for the run; the hand-out has no Later.

## STANDING REFERENCE — THE DIFFICULTY LADDER AND THE END BOSS (Batch BM §5/§6)
**`Run.difficulty` WAS REUSED, NOT SHADOWED** — it was already a saved String var chosen at the
draft and armable from `DOD_SIM_DIFFICULTY`, already folded into ONE multiplier at
`zone_base_mult`. What changed is the TABLE it keys into (`Run.DIFFICULTIES`). Batch Y's ids
still resolve: **"standard" maps to rung 2**, the rung it was tuned at, so every old script and
Matrix row reads. **EVERY SCALING NUMBER IS PROVISIONAL** — balance is deferred by designer
decision and the STRUCTURE is what shipped.
· **rung 1 Wanderer x0.50 (BATCH BN §2 — WAS x0.70, AND THE NEW NUMBER IS THE ONLY THING ON
  THIS LADDER CHOSEN BY MEASUREMENT).** DELIBERATELY BELOW the present balance, because this is
  the rung played with ZERO talents and it is the gate the whole meta layer sits behind. BM
  reused Batch Y's 0.70 — a float picked for the Wanderer affordance, not for this job — and an
  untalented party completed **12-13%** at it, i.e. eight attempts before the first unlock with
  nothing banked in between. **SWEPT AT n=100 A ROW, untalented (`DOD_SIM_ROWS=0`), balanced:
  x0.70 13% | x0.60 28% | x0.50 83% | x0.40 95%.** 70% (a first run won in one or two attempts)
  is the target; 0.50 is the closest of the four. **THE CURVE IS A CLIFF between 0.60 and 0.50
  — 55 points across one step — so 70% sits in an unsampled gap and 0.50 is "the nearest
  sampled value", not a number to defend to three figures.**
· **rung 2 Warden x1.00** — the present balance BYTE FOR BYTE, so every BK row still describes
  it. Twist: **the safe bargain gets less mild** — each rung names the severity band its safe slot is
  dealt from and the band its gambles are (`safe_band`, `gamble_band`; IM §1), so the guaranteed
  mild option may be severity 3.
· **rung 3 Ruin x1.30** — **no mild option at all** (its safe slot is dealt from severity 3–4, its
  gambles from 5; IM §1 — one field split the table until then, and at Ruin it saturated, so the
  hardest rung dealt the mildest bargains), plus **FIXED ENCOUNTERS CARRY A MODIFIER**
  (`Run.arm_fixed_modifier`, armed at BOTH walk sites): the mini-boss and every boss, the nodes
  a route cannot duck. It is NOT a bargain — no offer, no choice, NO REWARD — **and it draws from
  `Run.FIXED_MODIFIER_BAND`, the modifiers of severity 3–4 (eight until IX §3's scale, five at IX, seven at IY §4's grades, six at IZ's, seven at JB's), less what `opening_burst` marks, so six draw since JC, never from severity 5 (IN §1; CONFIRMED AT IO §0.4, the
  designer's)**: a modifier with no reward is not a bargain, so a severity 5 there would be pure difficulty with no
  twist bought — a difficulty slider nothing prices. **Which modifiers stand there is the grades'**: a re-grade moves the band's
  contents with it, and the batch that re-grades says what the fixed encounters and the Decay's marks draw after. **AND IT DRAWS NO BURST OPENER (JC §0.6, the
  designer's)**: a fixed encounter is a tax, not a bargain, so it draws the mildest shapes, and a free run of warband turns before the heroes act is the
  one shape that does not belong there: the opening turn matters most where the fight is hardest. **`opening_burst` is a field on the modifier and
  the band reads the field, never a name**, so the next burst card carries it and inherits the rule with no brief.
· **A NODE THAT ARMS A FIXED MODIFIER OFFERS NO BARGAIN (IR §1a, the designer's).** The mini-boss is the one node that is
  both, and the two never met: in play `accept_offer` overwrote the armed modifier, and in the sim the bargain came first
  and the arm's never-stack guard skipped it, so a Ruin mini-boss fought the bargain alone. **The meeting is removed, not
  arbitrated**: a fixed modifier is difficulty with no reward and a bargain is a twist that pays — opposite things — and a
  precedence would leave a dealt offer doing nothing. `Run.offers_bargain` is the one question the map's press, the sim and
  `resume_scene` ask; a Ruin run loses one offer for each mini-boss it reaches.
· **THE DECAY's TWIST IS A FIXED MODIFIER's SHAPE, AND IT MEETS NOTHING (LC, the designer's: *"Never two at once: a fight you
  bargained for keeps its own"*).** Past a mark of the run's clock, `Run.decay`, every ordinary fight draws one modifier with
  no reward (`Run.arm_decay_twist`, armed at both walk sites right after `arm_fixed_modifier`) from `Run.DECAY_TWIST_BANDS`,
  and it arms only where `offers_bargain` is false and nothing is pending: an elite fights the bargain it was dealt and a Ruin
  boss its fixed modifier, so a fight carries one modifier whichever door armed it. **It draws as the fixed modifier draws**
  — never severity 5 and never what `opening_burst` marks — for the reasons above: a twist with no reward is difficulty,
  not a trade. *LC's reading, not the word's letter: the bands per mark (1–2, 1–3, 1–4 for the designer's mild, medium and
  hard), and the elite's twist taken by its bargain.*
· **SEVERITY 5 IS RUIN's ALONE, AND NONE OF ITS MODIFIERS ZEROES A CLASS's KIT (IN §1, the designer's).**
  No other rung's band reaches it, so a severity-5 modifier is one Wanderer and Warden are never offered —
  `check_in` §1 asserts that over the data, not only through the means. **A modifier that makes one hero's
  whole hand dead is not harsh, it is unplayable, and that is the line severity 5 does not cross**: one
  sentence, one system each. ~~**And the four bind ONE side** (the road leaning on the heroes) where the
  twenty bind both~~ — **OVERTURNED AT IO §0.2 BY THE DESIGNER, AND RECORDED SO IT IS NOT RE-PROPOSED.**
· **A BARGAIN MAY NOT PAY THE PARTY. WHETHER THE WARBAND FEELS IT TOO IS A QUESTION OF FLAVOUR, NOT OF FAIRNESS (JB §0.1, the designer's;
  it replaces AQ's promise, whose words are kept in `docs/design-notes.md`).** A card that binds the party alone and says so is a
  difficulty slider with a measured price, which is an honest thing to deal. **A card that *reads* as binding both sides and binds one is
  the same defect as a modifier named for the opposite of what it does**, so a modifier's words are read against what it does in the batch
  that authors it, and **what the deck promises is that every modifier in it costs the party, and that the severity says how much.** The
  reason is JA's census, which found the warband with no turn-start drip, no cooldown on any of its 50 abilities and two Rage bars against
  the party's whole resource, so no re-cut of a card fixes that; only rebuilding the warband would, and that is not a bargain's to do.
  Twelve of its moves cool now (eleven by JI §1's rule, the Bellow by hand at JJ §0), so Encumbered lengthens them as it does the party's; the drip and the two Rage bars stand. AQ named *no items
  this fight* as deliberately not authored; IN built it as Famine, and IO removed it and Cruel Order (enemies carry no pouch; *both sides
  first* is incoherent) — **removed, not disabled**, their built shape and IN's measurements kept in `docs/design-notes.md`, where a batch
  reads them before it authors a rule either resembles (Ambushed, at JB, is Cruel Order's neighbour and was built fresh).
· **A RULE COSTS THE PARTY WHEN IT ADDS TO THE WARBAND's PRESSURE ON THE PARTY's HEALTH, OR TAKES FROM WHAT THE PARTY ABSORBS IT WITH. THE
  SHARE SETS HOW MUCH THE PARTY's OWN OUTPUT CLAWS BACK — NEVER THE SIGN (JB §0.2, the designer's; it replaces IP §0.2, whose sentence is
  kept in `docs/design-notes.md`).** **The reason is structural: the measurement is one-way.** What is measured is the party's health at a
  fight's end. The warband's output writes to it directly; the party's writes to it only through the fight ending sooner, and that offset is
  weak, about a tenth of a point per percent of damage (Feverish 3.15 at 25%, the Thin Veil 4.75 at 50%). **Two rules recorded paying the party
  did the reverse of this and are predicted by it**: the Hungering Dark — *whoever deals damage heals a share of it* — landed its
  payout on the party's health, so a bargain under it ended healthier than one with no modifier at all, and no figure fixes that shape, so it
  was **removed, not disabled** (IP §1a), its shape and IO's measurements beside Famine's and Cruel Order's in `docs/design-notes.md`; and Dull
  Edge at its floor took more of the warband's crits out of the party than of the party's own out. **A third paid at JB, and this rule did not
  predict it**: Inverted gave the party's slowest body, its healer, half as many turns again, and the warband's pressure on that arm was not read
  (`docs/design-notes.md`).
· **THE DECK IS CLOSED AT TWENTY-FIVE, AND A GRADE IS FOUND AFTER A MECHANIC IS BUILT, NEVER CHOSEN BEFORE IT (JC §0.1, the designer's).** Nothing
  comes off the deck and nothing more goes on. **A table of how many cards each grade should hold assumed a grade is authorable**, and JB is the
  batch that proved it is not: three of four cards landed two and three grades under the 4 they were aimed at, and not through bad building.
  The tally stands in `docs/state.md`; the shape it was first aimed at is retired, and `docs/design-notes.md` keeps it.
· **PRESSURE IS ABSORBABLE AND CAPACITY IS NOT: THE HIGH GRADES BELONG TO RULES THAT TAKE AWAY WHAT THE PARTY ABSORBS WITH (JC §0.4, the designer's).**
  The party's own recovery takes pressure back (half to two-thirds of Ambushed's at eight and nine turns; read on that arm and not proved of every
  pressure, Porous's healing having answered a fifth), so a rule that only adds to the blows or reorders them stops short of the top of the scale
  whatever its figure: Fractured 0.86 for every Break made permanent, Outpaced 1.13 for the whole turn order, Feverish 3.15 at +25%, the Thin Veil
  4.75 at +50%. **Every modifier at 4 or 5 does one of three other things**: it takes from what the party absorbs with (Rot halves the body,
  Overgrown opens it short, Wasting takes a share of its maximum every turn, Thin Air dries what pays for healing, Bloodless stops healing), it
  scales with the party's own action (Mirrorbound: the party cannot stop striking, so it cannot stop paying), or it outruns the recovery rate
  (Ambushed: a burst of eight turns arrives faster than healing answers, and one more turn is a grade). **So the axis table never showed a gap, and the deck is shaped like the game**: health, healing,
  resource and recoil reach 5 because they are the absorption axes; damage, Break, the hand, status duration, a barrier and the turn order stop
  between 1 and 3 because they are pressure or small capacity; and tempo's one 4 is the burst, not the rate.
· **NO FOURTH-GRADE CARD STANDS ON THE TURN ORDER, BREAK OR A BARRIER, AND A 4 THERE WOULD NEED A NEW SHAPE (JC §0.2, the designer's).** Fractured at 0.0
  reads a 1, Outpaced a 2, and **Porous stays a 2 at 0.4 and its range is not driven**: the values left run toward *barriers do nothing*, and
  two-fifths taxes a mechanism where zero deletes it. A 3 is not worth removing a mechanic from play for.
· **A NEW MODIFIER NAMES THE TWO SIDES' SHARES OF ITS QUANTITY BEFORE IT IS BUILT (JA §3, the designer's), READ OFF THE CENSUS OF
  RECORD, `docs/reports/JA-shares.tsv`** — every quantity a live modifier keys on and the doors' others, what each side produced, on
  the reference party and the talented incumbent; a quantity the table lacks is read the same way (JA's probe, the strike ledger, the
  status door and the resource doors) and added before the rule is. **Three rules cost a batch each to learn this — the Hungering
  Dark, Tinderbox and Dull Edge — and the census makes it a measurement.** **A share says whom a rule touches, which is the subject of JB §0.2's
  rule, and it can price a rule before the code exists (JB §3 graded two such prices)**; a quantity the warband produces none of (the
  turn-start drip; cooldowns until JI gave eleven of its moves one, and JJ the Bellow a twelfth by hand) binds the party alone however the words read. **A CENSUS PRICES THE GROSS, AND THE COST IS THE GROSS AFTER THE PARTY's HEALING — SO DIVIDE BY ABOUT TWO AND A HALF. READ THE GROSS ON THE
  POPULATION THE CARD ACTS ON, NOT ON EVERY FIGHT, AND CHECK A MULTIPLIER ON A CAPACITY AGAINST WHAT THAT CAPACITY ABSORBS (JC §0.3, the designer's).**
  Corrected for both, Ambushed at 8 grossed 18.4 points and read 6.67, at 9, 20.7 and 9.03, and Porous at 0.4, 4.8 and 2.09: 2.76, 2.29 and
  2.30. **Three readings behind one divisor, so it is written to be tested, not believed**, and it has an edge already: at 11 Ambushed read
  15.47 on 25.3, 1.64, because past what the healing can answer nothing is left to divide by.
  **THE DIVISOR IS A PRIOR FOR A VALUE THAT HAS NOT BEEN BUILT, NOT A RULE, AND IT CARRIES ITS OWN SPREAD: ×1.5 TO ×3.8 RAW, ×2.3 TO ×2.8 ONCE THE GROSS IS READ ON THE RIGHT POPULATION, AND IT
  BREAKS WHERE THE HEALING SATURATES (JD §0.4, the designer's, correcting the sentence above).** The gross less the arm's own healing is the better account of Ambushed, within 0.04 at the
  value that shipped, and Porous reads worse on it, 3.86 against 2.09. It is a post-hoc account: it needs the arm, which is the thing the price was to replace.
· **A CLASS PASSIVE OUTRANKS A MODIFIER WHERE THEY CONTRADICT (IO §0.5, the designer's).** A hero's lineage is what
  he is; a modifier is what this fight is. **The thing he is wins.** The worked example is the Tracker's opening turn,
  kept before the first round under IN's Cruel Order (withdrawn at IO) and before Ambushed's run at JB, whose card names the Hunter for
  it, and Outpaced's words say his opening turn stands for the same reason. The rule binds the next modifier that meets a class passive.
· **A SEVERITY IS A RANK BY WHAT A MODIFIER COSTS A PARTY, NOT BY HOW IT READS (IO §2, the designer's).** The deck is
  sorted by the party's health at a bargain fight's end under each modifier forced on every bargain of a Ruin run (the
  sim's forced arm — immune to the bot taking the gamble), runs completed breaking a tie, and the sorted list is cut
  into the five grades **at the counts the bands are built on** — six at 1, six at 2, four at 3, four at 4 and three at
  5 — which do not change by a lever. **THE TOP GRADE IS THE CLIFF THE MEASUREMENT SHOWS, AND IT IS THREE DEEP (IP §1b,
  the designer's)**: four at 5 stood until IP, and the count of four reached below the cliff and took a modifier that
  was never a 5 — the costliest three end a bargain fight a sixth of the party's health below the next. That one count
  moved to the measurement's own cut, and **no count moves to make a rung read harder or milder, and no band is widened
  to reach a grade it does not.** **A modifier the instrument cannot price is not ranked down**: one that reads near the
  baseline because the bot cannot use what it takes away keeps its grade, named with its reading beside the
  exemption. **A severity-5 slot belongs to whatever is hardest, never to whatever was authored for it**, and a
  modifier the sort moves leaves the bands that deal its old grade — Wanderer's and Warden's offers move with it, the
  one place they are expected to. **No grade moves by feel, and none to make a rung's mean read better.** The
  measurement and its cut are IO's report, §2, re-taken where IP's repaired instrument could move it and re-cut at IP
  §1b (IP's report); **re-measured at IW §1 on the population a screen derived, where two of the four cuts fall inside a level,
  so no grade moved and the figures are IW's** (IW's report; which party the deck is ranked by is owed a ruling, `docs/state.md`).
  **ITS RANK AND ITS COUNTS ARE SUPERSEDED AT IX §3, BY THE DESIGNER (the bullet below)**: what a grade measures — what a modifier
  costs, not how it reads — stands; the cut at fixed counts and the cliff three deep do not.
· **A MODIFIER's SEVERITY IS WHAT IT COSTS THE REFERENCE PARTY's HEALTH AT A BARGAIN FIGHT's END, AGAINST THE SAME PARTY WITH NO
  MODIFIER (IX §3, the designer's).** In points of that party's maximum health:
  no severity under 0.48; 1 to 1.78; 2 to 3.74; 3 to 6.88; 4 to 12.22; 5 from 12.22
  — a grade of about 1.0, 2.6, 4.9, 8.8 and 15.6 or more, the costs of the levels it is cut between (re-derived at IZ §1 on the
  sharper readings, the bullet below). **A POINT IS A PERCENT OF THE HEALTH OF A PARTY THAT OPENED WITH NO RELIC, AND THAT DEFAULT IS WRITTEN BESIDE THE SCALE (JF §2, the designer's).**
  `DOD_SIM_RELICS` is none unless a job says so, where a player's party opens with what it drafted: a POLICY, row DV34 of `docs/reports/IU-bot-divergence.tsv`. **Every grade is a modifier against *none* on one tree, so a shared baseline that opens with no relic is consistent and the grades stand.
  What rests on the default is the absolute scale**: three relics take Wanderer's falls from 53 to 13, so a party that finds them is playing a milder deck than the one that was graded. No grade is re-read for it. **And the bot wears the first crest rune it draws, row DV35, so that party wore one in most runs**: the same shared baseline, and the same answer.
  **THE PARTY IS PART OF THE DEFINITION AND IS WRITTEN BESIDE THE SCALE
  (IX §0.2)**: the sim's default party — the Berserker, the Cryomancer, the Devout and the Beastmaster — untalented, at Wanderer,
  the one candidate of nine whose crowd a screen could resolve (IW §1a). A grade is a cost on a named party, not a universal truth:
  a modifier whose cost swings by more than a band between parties carries that in its own words, where a player can see
  whether it hits their build *(superseded at IY §0.3, the designer's: no modifier's words carry the swing — the grade takes the
  higher cost, the bullet below)*. **The cuts are derived, never chosen** — the midpoints between the costs of IW's eight levels
  against the *none* arm — **and every grade falls out of its modifier's own reading by arithmetic**, so the counts move with
  the costs and a re-measure re-grades by the same arithmetic, never by a re-cut. **IY §0.1 and §0.3 QUALIFY THE ARITHMETIC,
  BY THE DESIGNER (the bullet below)**: the reading must pass the instrument's test, and the reading graded is the highest any
  population gave.
  **A MODIFIER THAT COSTS NOTHING HAS NO SEVERITY**: it sits in no band, so no rung deals it and no fixed encounter draws it
  until it is re-authored, and **the rung
  bands are read, never re-set to reach it or to fill one** (a rung whose band runs thin waits for the re-authored modifiers).
  The exemption above stands — one that reads near the baseline only because the bot cannot use what it takes away keeps a
  severity — and IX §2 found none of its six free modifiers that case. The derivation, the grades and what each band holds:
  IX's report §3 and `docs/state.md`.
· **A GRADE's BAND MUST BE WIDER THAN THE INSTRUMENT THAT SETS IT. A BAND NARROWER THAN TWO STANDARD ERRORS IS NOT A GRADE; IT IS
  A ROUNDING OF NOISE (IY §0.1, the designer's).** So **the test binds, not the arithmetic**: a cost a paired reading cannot tell
  from none — inside two of its standard errors — is no cost, whatever its midpoint says, and its modifier carries no severity.
  The scale stands (it is the deck's real shape, and its derivation is printed). **The answer to a band finer than the
  instrument is a sharper instrument, never a wider band**: widening grade 1 to the instrument would swallow grade 2's centre and
  leave the deck four grades where its cards show five.
  **A GRADE MAY OVERSTATE WHAT A MODIFIER COSTS. IT MAY NOT UNDERSTATE IT. THE GRADE IS THE HIGHEST COST THE PROJECT HAS MEASURED, ON ANY POPULATION (IY §0.3, the designer's)**
  *(what it was measured to cost, not what its error bar permits: the tie block's settlement in `docs/instrument-rules.md`, JC §0.5)*
  — the default four's or
  the talented incumbent's, each against its own *none* arm, each test-bound — so a modifier that costs a fuller build more is
  graded by that build, and a player who has invested is never dealt it as a milder card than it is for them. **Only a reading of
  the modifier as it stands counts**: a reading taken before its handle moved measured another modifier. **Every grade names
  the population and the batch it came from** — `Run.MODIFIERS`' `graded` field, which the scale's definition requires of every
  row — **so measuring a second population is how a modifier earns its grade**, which gives breadth a reason that is not
  resolution. **No modifier's words carry the swing**: a modifier names its mechanic, and the player's knowledge of their own
  build does the rest; the swing is a fact about builds, recorded where the project needs it. The readings, both populations,
  every grade's source: `docs/reports/IY-grades.tsv` and IY's report §4.
· **TWO READINGS OF THE SAME POPULATION ARE TWO ESTIMATES OF ONE FACT, AND THE SHARPER INSTRUMENT's REPLACES THE OTHER (IZ §0.1, the designer's).**
  IY §0.3's *the higher cost* is about populations: two populations are two facts, and the grade takes the higher. **Keeping the
  higher of two estimates of one fact is a bias, a ratchet every re-read could only raise**, so a re-measure on a sharper instrument
  replaces the blunter reading of the same population, and a grade resting on a reading the sharper instrument has re-taken is
  re-graded off it; the scale's derivation takes the sharper readings the same way and moves with them (`docs/reports/IZ-scale.tsv`).
  **TWO READINGS OF ONE QUANTITY ON ONE POPULATION, TAKEN ON THE SAME INSTRUMENT, ARE POOLED — INVERSE-VARIANCE — NOT CHOSEN BETWEEN. THE SHARPER-REPLACES RULE IS FOR A SHARPER INSTRUMENT
  (JE §0.3, the designer's)**: a refinement of the rule above, which stands for what it was written for. Neither of two arms of one instrument is the better estimate, and a tie at a cut can land
  on both sides of it. **THE POOLED MEAN IS THE GRADE's. ITS ERROR TAKES THE COVARIANCE WHERE THE ARMS SHARE SEEDS**: two arms on one seed block are largely one draw of the dice read twice, so the
  independent formula prints a sharper bar than the instrument holds (JE's report §2: Ambushed's two read r 0.77, ±1.23 where independence prints ±0.93; **that clause is correctness, so it is a batch's to write and the designer's to be told of**, JF §0.1).
  **TWO READINGS OF ONE POPULATION ON ONE SEED BLOCK ARE NAMED AS CORRELATED: WHAT MATTERS IS THE SHARED SEEDS, NOT WHOSE BATCH THEY WERE. WHERE SUCH A TIE DECIDES A GRADE, THE COVARIANCE IS COMPUTED BEFORE THE GRADE IS WRITTEN (JF §0.1, the designer's; its first words JG §0.1's, which reach Porous and Fractured, whose pair is JB's alone).** Every such tie since IY's fight seed
  was read against the sum of squares, which overstates the error where the arms correlate (r 0.77 on Ambushed's pair, the one measured). **No arm is re-read. THE GRADES WHOSE TIES WERE READ THE OLD WAY ARE AMBUSHED, POROUS, FLEETING, ENCUMBERED, FRACTURED, SLICK FOOTING, FEVERISH AND WARDED, ALL EIGHT ALREADY SETTLED**: Ambushed stays a 4 on the covariance's own error; Porous, Fractured and Fleeting each read two states of the deck, each pair in one band; Encumbered's three read one band on today's cuts, and IZ's sharper arm had taken it from 2 to 1; Slick Footing, Feverish and Warded each tie IX's reading inside one band. Outpaced's reference pair feeds no grade.
  **A MODIFIER KEYED ON SOMETHING ONLY SOME BUILDS DO IS GRADED ON A BUILD THAT DOES IT (IZ §0.3, the designer's)** — a Break rule on
  the party whose plan is Break, a fire rule on the party whose strikes carry the most fire, the population derived and named —
  **AND ONE THAT KEYS ON SOMETHING EVERY BUILD DOES AND STILL COSTS NOTHING HAS NO REACH, AND LEAVES THE DECK**, removed, not disabled,
  on the Hungering Dark's standard, its built shape and the reading that removed it kept in `docs/design-notes.md`.
  **A HANDLE WORTH 0.15 POINTS PER TEN POINTS OF ITS QUANTITY CANNOT CARRY A BARGAIN, AND CRIT IS A QUANTITY EVERY BUILD MAKES, SO NO POPULATION SAVES IT**
  — Dull Edge, the worked example; Tinderbox left by the rule's stop condition, costing nothing even on the party whose strikes carry
  the most fire. **So the deck holds no free modifier**: *a modifier that costs nothing has no severity* (above) binds the next one
  authored, until the population its rule names grades it or it leaves. Every grade's readings and source: `docs/reports/IZ-grades.tsv`.
· **THE BOT's ALLY POOLS ARE A KNOWN CONSTANT BIAS. THE BATCH THAT CHANGES THEM RE-MEASURES THE LADDER IN THE SAME BATCH, OR IT
  RETIRES THE LADDER (IS §4, the designer's).** Every bot ally pool is heroes-only where the player's picker admits a companion
  (`battle._bot_drafted_pick`, `_bot_class_kit_pick`, `_autoplay_pick_kit`), and every grade, band and band's mean above was
  measured through this bot: **a constant bias cancels in a comparison; changing it mid-ladder does not.** So the divergence is
  not a defect to fix on noticing it — the comment at the drafted pick says so where a batch would notice.
  · **SUPERSEDED IN ITS READING AT JO §0, BY THE DESIGNER's FLOOR, AND RECORDED RATHER THAN DELETED** (`docs/ways-of-working.md`: balance is
    the designer's, judged by playing, and no batch runs a balance drive): a batch that changes a bot ally pool re-measures no ladder;
    the ladder is the designer's to judge, by playing.
**THE END BOSS is a 17th slot on the FINAL ZONE'S BOARD, so a run is 49 encounters** (BK settled
on 48). `END_BOSS_SLOT` / `END_BOSS_KIND` / `total_slots()`. It is **FIXED, not composed** (the
one node whose lineup does not come out of the budget system), so it can be learned, and it
**gains stats AND MECHANICS with difficulty** — `Enemies.config(kind, rung)` drops any ability
tagged `"rung": N` below that rung, and **the end boss is the only user**; every other kind reads
identically at every rung. It awards a relic ALWAYS, no ability pick, no talent points, and
**`Profile.note_end_boss(rung)` is what opens the talent tree's tiers.** ZONE BOSSES — the
third included, which used to BE the end boss — now pay a point, a relic and an ability pick and
open what follows them.
· **A LOOP OVER THE BOARD READS THE BOARD'S OWN SIZE, NEVER `SLOTS_PER_ZONE` (GI).** Every zone
  generates `SLOTS_PER_ZONE` slots and the final board carries one more, so a count taken off the
  constant is short on exactly one board, and the slot it drops is the end boss.
  `map_screen._draw_lattice` looped the constant from BK to GI and drew no button for the
  seventeenth column: no run reached the end boss through the map, and no battery target could
  see it, because `check_fh` §8 reaches the end boss by calling the node handler and the
  map-screen gates draw zone 1, or a zone-1 board relabelled as the third. **`Run.map.size()` is
  the width of the board in front of the player; `SLOTS_PER_ZONE` is what a zone GENERATES**, and
  the tier ladder, the budget ramp and `BOSS_SLOT` rightly read the constant. **`check_gj` presses
  the end boss's own button every battery since GJ**, at the end of a whole run walked through the
  real screens, so a regression of the draw goes red where the defect did not.
· **A ZONE BOSS NODE FIELDS THE BOSS ITS ZONE NAMES (GI).** `compose("boss")` fills the escort's
  `boss` role with `boss_kind()` — `ZONE_DEFS`' one boss for the zone — and not with the roster's
  `boss`-tagged kinds. The end boss's kind carries every roster, so filling the role off the
  roster fielded it in about one zone boss in seven, in every zone, while the map's readout,
  `Profile.note_boss` and the zone itself named the zone's own. **The node's identity is the
  authority and the creature follows it**: relabelling the node to follow the creature would have
  left the end boss turning up as an ordinary zone's boss. The roster tags are content and did not
  move, and the one caller that still fills the role off the roster is `compose_test`, the
  `DOD_SIM_THEME` hook, which ignores run state by design.
· **NO RUNG DISCOUNTS THE END BOSS (GJ, ruled by the designer).** Its spawn reads one multiplier for
  health and Attack alike, `Run.end_boss_mult` — the zone ladder with the rung FLOORED AT 1.0, the
  health path's own shape — so rung 1 meets it at rung 2's health and Attack, and rungs 2 and 3
  spawn it exactly as they did. Rung 1's x0.50 reached the final fight, and **a last boss that
  cannot kill a party on the floor teaches nothing; rung 1 exists to teach.** It is keyed on the
  NODE (`encounter.type == "endboss"`), GI's authority rule, never on the creature. **A FLOOR, NOT
  A REMOVAL:** taking the rung term off outright would also take rung 3's x1.30 off the end boss,
  and the ruling came with *"rungs 2 and 3 must not move"*; which of the two readings the ruling
  meant is owed a confirmation (`docs/state.md`). **AND THE MULTIPLIER WAS NOT WHAT LET A PARTY ON
  THE FLOOR WIN:** heroes at 1 health beat the Crown at rung 1 in 7 of 7 driven runs on GJ's code and 7 of 7 on GI's, because
  it opens with Regalia, a ward, and is Broken and held before it has acted three times — its fight is decided by
  its length, not by the multiplier it takes (`docs/reports/GJ.md` §3).

### THE STARTER RUNG IS A META-PROGRESSION GATE AND MAY NOT BE REMOVED AS A BALANCE CHANGE (STANDING, EN §3)
> **Rung 1 is not the easy difficulty. It is the one door into the talent tree a fresh
> profile can walk through with nothing.**

The chain is four links and every one of them is in the code:
`battle._resolve_boss` → `Profile.note_end_boss(Run.difficulty_rung())` → `talent_tier = rung` →
`Talents.tiers_open(tier)` off **`TIERS_OPEN [0, 1, 2, 3]`** (BM's `[0, 3, 6, 9]`, read in tiers since
FX). **TIER 0 OPENS NOTHING AT ALL**, and `Talents.can_buy` refuses every locked cell with *"Locked:
beat the end boss on difficulty N"*. Beating the end boss on ANY rung opens tier 1 — `note_end_boss` sets the tier to the rung beaten, and the draft
deals all three rungs with no gate — so **rung 1 is the only door a fresh, untalented profile can walk** (EN's
measurement below), and it opens tier 1 for every class at once.
- **THE MEASUREMENT THAT DECIDES IT, TAKEN AT EN ON THE LIVE TREE** (`DOD_SIM_ROWS=0`, `--run 30` a
  rung — BN's own instrument, re-run): **untalented completion is 97% at rung 1, 3% at rung 2 and
  0% at rung 3.** Removing rung 1 moves the first meta unlock from a one-attempt clear to roughly
  a thirty-attempt one. **That is the exact state BN §2 measured at x0.70 (13%) and deliberately
  fixed by choosing x0.50.**
- **THE "IT IS BORING" CASE IS TRUE OF A POPULATION THAT IS NOT THE ONE PLAYING IT.** The 100%
  bot completion at rung 1 comes from a sim party that is **FULLY TALENTED** (`rows=9 of 9`, CY's
  own named confounder, re-confirmed at EN: 100 / 80 / 80% across the three rungs at n=20).
  **A fully-talented bot has already been through the gate the rung exists to be.**
- **RELICS ARE NOT BEHIND IT.** `Relics.unlock_random()` fires on every boss kill at every rung
  (`battle.gd` `_resolve_boss`, both halves), so the relic ladder is difficulty-independent and
  would survive a removal. **The talent ladder would not.**
- **AND A REMOVAL RENUMBERS.** `def["rung"]` IS the talent tier index — `draft_screen` advertises
  each rung's unlock as `tiers_open(rung)`, `enemies.json` tags
  two end-boss abilities `"rung": 2` and `"rung": 3`, and `Enemies.config(kind, rung)` drops
  anything above the rung played. **Re-homing an unlock is a design decision and it is not a
  batch's to take.** `run_state.gd` already refuses a pre-v10 save; **do not invent a second
  refusal path for a renumbered ladder.**

## STANDING RULE — HELD VALUE AND SPEND FREQUENCY ARE ANTAGONISTIC ON A SINGLE METER (Batch BI §1)
**A resource that both (a) pays something while HELD and (b) is CONSUMED at a threshold has two
effects reading one number and wanting opposite things from it: the spend wants it empty, the
held value wants it full.** Whatever you do to one, you pay for on the other. **DO NOT ADD A
"SECOND AXIS" TO SUCH A LANE BY GIVING A NODE THE HELD HALF: that is not a second axis, it is a
second price on the first one.**
**THIS IS THE SAME FAULT BC DIAGNOSED, ARRIVED AT FROM THE OPPOSITE SIDE.** BC found nodes all
pushing one number the SAME way and called it one node with eight prices; this is nodes pushing
one number AGAINST each other. **DIRECTION IS NOT THE TEST. SHARING THE NUMBER IS THE TEST** —
two effects that read the same term are one effect with two prices, whichever way they push it.
**THE TEST, BEFORE ADDING ANY SECOND AXIS: ask what the new axis READS.** If it reads state the
first axis mutates, it will compound or cancel and which one is only a matter of sign.
**THE REPAIR SHAPE, FOR WHEN THIS RECURS: give the second effect its own DERIVED quantity rather
than the meter.** BI's `faith_peak` is the Devout's — a high-water mark that rises with the count
and does not fall when a release empties it (Blessing of the Faithful's cast is the one site that lowers it, a
deliberate exception), so frequency and depth can both be real. **DO NOT
RE-COUPLE THEM.** Faith's held half must never read `faith_stacks` again; that is
test_batch_bi's first negative control, and the mis-write reads as a smaller number rather than
as a bug.
- **A DUMP IS PRICED AGAINST THE ORDINARY TURN, NEVER AGAINST NOTHING (HZ §2, ruled by the designer).** A card that
  pours out a whole bar at once — Boil Over since HZ — is shaped so that **a full bar beats the hero's best ordinary turn
  and does not beat two, and a cast at its floor is worse than an ordinary card**: the decision it exists to make is
  *wait, or dump now*, and a dump that is correct at its floor is not a decision. **Its floor is a fraction of the bar,
  so it scales; and where an engine multiplies the dump, the figure with the engine is the one read.** The rate is a
  tuning handle in `docs/state.md`; `check_hz` §2 prices the card against every Rage card on one board and asserts the
  shape. **NOTHING IS AUTHORED ONTO A CARD NOBODY HAS CAST (IA §0.1 and §0.5, the designer's)**: its rate stands at the
  figure it shipped with and it carries no Perfect until play says otherwise — the next change to either comes from the
  designer's hands, never from a batch's arithmetic, and the tension in the rate is recorded beside it, not tuned away.
  · **SUPERSEDED FOR BOIL OVER AT JN §0, BY THE DESIGNER's OWN HAND, AND RECORDED RATHER THAN DELETED.** The dump deals a flat
    figure a point of Rage (`Classes.BOIL_OVER_DMG_PER_RAGE`), no longer a share of the caster's Attack, so on `check_hz` §2's board
    a full bar beats two of the best ordinary turn and a cast at the floor beats an ordinary card: the shape above no longer holds of
    the one card it binds, and `check_hz` §2 prints the shape where it asserted it. **A later dump a batch authors is still shaped to
    this rule** (JN's ruling 5, accepted at JO §0: the rule stands for a later dump).

## STANDING RULE — THE ENGINE RUNE CHARTER (Batch GK, the designer's)
> **THERE ARE NO SPECS AND NO CORE ENGINES.** A hero is a CLASS. Everything that made a spec what it
> was is now an ENGINE RUNE.
>
> **AN ENGINE IS A RULE THAT CHANGES HOW A HERO FIGHTS, FOR THE WHOLE RUN.** It is **not**
> necessarily a resource. Of the engines that exist today, **Heavy Plating is a rule about block
> chance, stances are a state, and Trapper is a read of the board at the moment of a strike** —
> none of the three accrues anything. **A meter is one way to build an engine, not the definition.**
>
> **EACH CLASS HAS SIX ENGINE RUNES.** A hero only ever sees his own class's six. **A Warrior can
> never hold Burn.**
>
> **AT CLASS SELECTION, BEFORE THE FIRST BATTLE, a hero is dealt THREE of his class's six and takes
> ONE.**
>
> **A HERO MAY HOLD THREE ENGINE RUNES**, in **three dedicated slots** that do not compete with ordinary
> runes.
>
> **THE OTHERS COME FROM THE ORDINARY RUNE POOL**, mixed in with everything else — still only ever
> that class's six.
>
> **ENGINE RUNES CAN BE DROPPED AND SWAPPED, INCLUDING TO NOTHING.** A hero with no engine has no
> identity and that is the player's decision to make. **This is a game about good decisions.**
>
> **AN ENGINE BRINGS ONLY WHAT IT CANNOT RUN WITHOUT.** Loyalty with no companion is nothing, and
> every Hunter but the Sharpshooter summons one from his class kit, so Pack Bond brings nothing. **Burn
> with no way to apply Burn is nothing, so ONE card travels.** Everything else was that lineage's kit
> and **belongs in the class pool.**

**THAT CLAUSE IS GS §1's, RECORDED OVER GK's *"an engine's enabler travels with it"* — RULED BY THE DESIGNER, AND
FOUND IN PLAY: an engine that brings four cards IS choosing a spec, which is the thing the merge dissolved.** GK's
clause took `PROTECTED_CORES`' whole sixteen, and a lineage opened with its whole opening kit beside them. **What
travels still sits outside the slot count and still leaves when the engine leaves**: GS narrowed WHAT travels, not how.
**AND ITS SUMMON SENTENCE IS HB's, RECORDED OVER GS's *"so the three summons travel"* — RULED BY THE DESIGNER.** The
Beastmaster's three summons were the one stated exception to *only what it cannot run without*, and HB retired it by
putting the pet in every Hunter's CLASS KIT: an engine no longer has to bring what the class already holds. The block
*EVERY HUNTER HAS A PET* below is the rule that replaced it.
**AND ITS SLOT COUNT IS IA §2's, RECORDED OVER GK's *two* — RULED BY THE DESIGNER, TWICE, AND FOUND IN PLAY: *I was only
able to equip two*.** The count is `Run.ENGINE_SLOTS` and every reader asks it by name; no save carries it — a save
holds each core rune's `equipped` flag, never a slot count — so a save written with two slotted opens with three slots and
the third empty, and the raise moved no save version. **Whether three cores dilute the directional is watched in play,
not argued** (`docs/state.md`, with the lever — an earned third slot — recorded and unbuilt).
- **THE TEST, APPLIED PER ENGINE: WITHOUT THE CARD — WITH THE CLASS BASIC AND THE CLASS KIT EVERY HERO HOLDS — DOES
  THE ENGINE PAY ANYTHING AT ALL?** If not, ONE card travels: the one that produces what the engine reads. If so,
  nothing does. **Where several cards would each serve, which one travels is a ruling**, and a batch's derivation
  stands PROPOSED until it is ruled. `Classes.PROTECTED_CORES` carries every row and its `why`;
  `docs/reports/GS.md` §1 carries the working, and which rows were the designer's.
  · **AND AN ENGINE THAT IS A TOGGLE BRINGS THE TOGGLE (HL §1, from play).** GS sent Guard Change to the pool because
    Aggressive pays from the first blow; the designer took the Stances and could not change stance. A rule that is a
    switch nobody can press is missing, whatever it pays untouched: **the Stances bring Guard Change again**, and its
    offer row is deleted — an enabler is in no pool. **The card is RULED at HN §2 (the designer's)**: the one
    unconditional swap — the other three cost Rage and switch as a side effect, so carrying one would bring a damage card
    the engine can run without. Battle Poise's free pivot firing for every Stances holder from the first fight is
    accepted with it.
- **THE SECOND ENGINE IS FOUND IN PLAY, NEVER BOUGHT, AND WAITS UNWORN (HL §1, ruled from play; on its hero since HR §1,
  in the bag before).** The Peddler
  never offers one (`Run.peddler_rune`); a cache, the bargain and the drop still do. **A slotted engine brings its
  enablers, so `Run.hold_rune` slots an engine rune only when its caller asks, and the player's cache answer never
  asks** — nor, since IA §2, does the event verb (CONFIRMED at IB §0.4). Its grant prefers an ordinary rune but can hand
  him a core one once his ordinary pool is spent, and until IA it asked to slot that into a free core slot (a third slot
  is one more free). **So the event verb is an UNAUTHORED SOURCE OF CORE RUNES**, invisible while it slotted them: the
  fallback is kept — it beats granting nothing — and whether an ordinary pool runs dry in a run played forward is
  watched in play (`docs/state.md`), because if it does, events are the main source of core runes and nobody authored that.
  Class selection still slots the one taken, and its card names what it brings.
  **The cache's bag is CONFIRMED at HN §2 (the designer's; since HR §1 the rune waits unslotted on its hero, not in the
  bag)**: slotting on the pick is the mechanism that produced the
  defect — one choice handing over two things with no announcement — and a core rune is a directional decision the
  player makes at the panel, three slots deep since IA §2.
- **A LINEAGE OPENS WITH ITS ENGINE'S ENABLERS AND NOTHING ELSE, AND NO ENGINE REPLACES THE CLASS BASIC.**
  `Classes.lineage_opening` is the lineage's term in `Classes.opening_kit`, and `spec_abilities` is a lineage's
  DEFINITION table, not its opening kit. The four basics that were overrides (Fireball, Frostbolt, Arcane Explosion,
  Shadowrend) are defined in `Classes.basic_override_ability` and drafted by name.
- **A CARD THAT STOPS TRAVELLING LANDS ON ITS LINEAGE'S SHELF IN `SPEC_DRAFT_POOLS` IN THE SAME BATCH — NEVER
  NOWHERE.** A card that travelled and now goes nowhere is a card deleted by accident. The class pool draws it and the
  engine gate (GP's block below) decides who is offered it, **and a card entering the pool is cast both ways before it
  enters, never assumed**: of GS's 29, three were refused without their engine (Death Ray, Hymn of Hope, Resurrection)
  and became rows.

**WHAT GK BUILT, CLAUSE BY CLAUSE.**
It supersedes the class-core half of FT §1's block below: **no class has a core.**
- **BUILT (GK):** the fifteen engines that existed are engine runes — `data/runes.json` names each by
  its passive id in `engine`, scoped to its class, so a Warrior can never hold Burn. The draft of three
  at class selection (`Run.deal_engines`, frozen on the member; `Run.awaken` is the one door, the
  sim's too). Two slots in `member["engines"]` (three since IA §2), apart from the three ordinary ones. The second from the
  ordinary pool (`eligible_ids` rolls them; `Run.hold_rune` slots one). Drop and swap, to nothing
  (`Run.toggle_engine`, from the map's rune pouch). The enabler travels, leaves, and sits outside the
  slot count (`Classes.opening_kit`, the one kit builder; `Classes.lineage_slots`). **`passive_id` is
  deleted**: a unit holds `engines` and every read is `has_engine(id)`.
- **BUILT (GO): six engine runes a class** — the fifteen and the designer's nine rule engines (the GO
  block below), so every deal is three of six. **RULED, NOT BUILT: there are no specs** — the spec
  id survives as the hero's LINEAGE, set by the engine taken at class selection and read by the layers
  not yet merged (the opening kit — its engine's enablers alone since GS §1 — the stat block and the
  boss pools; the draft pools merged at GP and the runes at HC §1). A hero who takes a spine has none and opens with his basic and his class kit (the GN block below). The COST of an engine rune is
  the flat rune price's (150g since HK §3), not a set price.
- **AN ENABLER CANNOT BE A STAT, AND ONE IS**: the Warden's `block_chance` 0.10 is his lineage's stat
  block, so Heavy Plating on another Warrior climbs from zero plus its own 15% slice.
- **AN INSTRUMENT THAT SEATS A LINEAGE SEATS ITS ENGINE RUNE.** A spec no longer brings its engine: a
  member with `spec` set and no `engines` spawns a hero whose every engine read is ZERO, and nothing throws —
  GK's census found it the single largest cause of red. **Both fixtures seat it** (`Runes.engine_pouch_for_spec`,
  and `awakened`); a hand-built seat must too, and a check about a hero WITHOUT his engine says so by emptying
  `engines` after.
- **A POPULATION THAT WALKS `data/runes.json` COUNTS THE ENGINE RUNES BESIDE IT, NEVER INSIDE IT**, and an
  exemption for them is a SET — all of them, and not none — never an id list. An engine rune has no payload:
  its engine is what it does, so a payload rule that meets one exempts it by `Runes.is_engine_rune` and asserts
  the exempt population is non-empty.
- **"HAS CHOSEN" IS `awakened`, NOT A SPEC.** A hero who takes a spine at class selection has no spec and has
  chosen; a member not yet through class selection has neither. What reads the old meaning pays or offers the
  wrong member — GK's census found two such (the zone-boss bank and the two fallback draft rolls).
- **AN ENGINE'S BOUND CARDS LEAVE WHEN THE ENGINE LEAVES (GM §2, RULED BY THE DESIGNER) — AND SINCE GS §1 NO
  LINEAGE OPENS WITH ONE, SO THE RULING HOLDS BY CONSTRUCTION.**
  **A LINEAGE CARD THE DOOR REFUSES WITHOUT ITS ENGINE IS A POOL CARD, AND IT OWES A ROW IN `ENGINE_READ` IN THE SAME
  BATCH**: Death Ray and Resurrection are rows, and Kill Command is not, because an earned Call the Wilds opens its
  door with no engine — conditional on a card, GP's Battle Poise shape. **THE ROW GATES THE OFFER, NOT THE HAND**: a
  copy drafted under its engine is earned and stays the hero's when the engine is dropped — and **since GT §3 it SITS
  OUT of every fight until the engine is back** (the block below the next one).
  · **A BOUND CARD WAS NEVER AN ENABLER AND MUST NOT BE MADE ONE.** An enabler is what the engine needs; a bound
    card is what needs the engine.
  · **THE CARDS THAT HALF-WORK WITHOUT THEIR ENGINE ARE NOT GATED, AND THE EARNED CARDS THAT NEED ONE ARE NEVER
    LOST.** A card that still does something is a working card (GP's HALF-WORKS group); an earned card the door
    refuses on every board without its engine is never lost (EG) and sits out instead (GT §3). Both populations are
    in `docs/reports/GM.md` §2.
- **AND A FIGHT KEEPS WHAT IT OPENED WITH.** The battle reads the member's engines once, at the spawn, and nothing in
  `battle.gd` writes an engine's slot state; the pouch's door is on the map. A drop takes effect at the next fight,
  never inside one, so no card leaves while it is cooling down, chosen or resolving (`check_gm` §2).

## STANDING RULE — A CORE RUNE IS A DIRECTIONAL FOR ABILITY DRAFTING (Batch HL §4, the designer's)
> **A CORE RUNE IS A DIRECTIONAL FOR ABILITY DRAFTING.** It must change what a hero is optimising
> for, so that two heroes of a class holding different cores draft differently. **A core rune that
> only multiplies a turn he would have taken anyway is an ordinary rune wearing a core's slot.**
>
> **The test: name the cards it tells you to draft.** Pack Bond says companion cards; Trapper says
> breadth; Volley says multi-hit; Ambusher says long cooldowns. **A core that names nothing fails.**
>
> **A crest rune that only stamps a stat on four heroes is four copies of a hero effect wearing the
> party's slot.** It fails the same test. **A party rune has to read the party** — its composition,
> its condition, its moments together.

- **VOLLEY AND THE AMBUSHER ARE WRITTEN AND BUILT (KB, the designer's rules, written in conversation)**: Volley's Bleed
  buildup climbs arrow by arrow on one body, and the Ambusher OVERDRAWS — copies of a card's arrow, paid in initiative.
  So Volley names the cards that strike one body many times and the Ambusher the heavy single shots a copy is worth most
  on — two drafts, as the test asks (KB's reading of the ruled price; the two may sit on one Hunter). **The *long
  cooldowns* direction is superseded by overdraw (the designer's), and *no turn between* by the rules as written (KB's
  reading)**; the bullet that kept the second unbuilt is in the state archive under KB's cut.
- **OF HK's EIGHT CREST DOORS (`docs/reports/HK.md` §4b), ONE IS BUILT, BOTH HALVES**: the party's composition read at
  the spawn (HL §6) and its condition as the fight runs (HP §1; the crest block's live-door bullet). Its moments
  together, its money and its companions are still new machinery (`docs/reports/HL.md` §6 lists the doors).

## STANDING RULE — AN ENGINE RUNE SHOWS ITS ENGINE'S RULE, READ LIVE AT ONE DOOR (Batch GS §3, ruled by the designer)
> **Wherever a rune's text renders, an ENGINE rune renders its engine's rule — the words its class-selection card
> shows — and never its `desc` in `data/runes.json`.** `Runes.shown_desc` is the one door every surface asks, and
> `Runes.engine_text` is the one builder of the words.

- **ONE SOURCE, SO DIVERGENCE IS IMPOSSIBLE.** Twenty-four shop strings would be twenty-four second copies of a rule,
  the shape that produced every stale claim this project has found. **The door reads the engine at render time, never
  the instance's field**: an instance rides the save, and a desc written onto it goes on showing the day it was built.
- **AN ENGINE RUNE'S `desc` IS UNREAD, AND IT STAYS IN THE DATA (ruled: no data change).** Twelve read *"The <spec>'s
  engine."* and twelve *"A <class> engine."* — a placeholder a player met FIRST until GS, ahead of the rule GK's
  `_engine_fields` appended to it. **A surface that shows one has gone around the door.**
- **THE PLAYER CALLS IT A CORE RUNE (HL §2, ruled).** Its name wears `(core)` (pending art) and its rule shows with no
  `Engine:` prefix; `ENGINE_READ`, `has_engine` and every identifier keep *engine*. **A rune's name is the data's**:
  `Run._refresh_rune_names` gives a saved rune today's name on load, because every roll excludes by name.
- **A NEW SURFACE THAT SHOWS A RUNE'S TEXT ASKS THE DOOR**, and `check_gs` §4 drives the Peddler, the pouch, an offer
  and the kit preview (the hero sheet until IH §3 took its rune block off it) with all twenty-four and sweeps the game's
  scripts for a rune's `desc` read anywhere else.

## STANDING RULE — A CONTROL THE PLAYER NEEDS TO LEAVE NEVER MOVES WITH TEXT (Batch GT §1, ruled by the designer)
> **Text whose height depends on what it says lives inside a bounded scroller, and the control that closes or leaves
> the screen sits OUTSIDE it, where no text can move it.** Make room for the longest text first and shrink nothing
> (GQ's rule for the class-selection cards); only where the longest genuinely cannot fit, scroll the text and pin the
> button.

- **THE POUCH COULD STRAND THE PLAYER, AND THE CAUSE WAS A STACK, NOT A STRING.** Its Close, the only way out, sat at
  the foot of a fixed stack whose engine rows grew with each rule — wholly below the 720-pixel screen for four engines
  held alone, all sixty pairs of one class's engines and every class's six. **A hero can have up to all six of his
  class's engine runes to hand — three slotted since IA §2 (two until then), and the rest held unworn on him (in the bag
  from HK to HR) — and his panel
  lists every one with
  its rule**: size a screen for every combination it can hold, not the one it opens with.
- **THE PEDDLER WAS THE SAME CAUSE ON A SECOND SURFACE**: offers laid at a fixed pitch whatever their text, so a long
  rule ran under the next hero's Buy button. One shape fixed both. `check_gt` §1 opens the pouch in every
  combination and presses Close in each; §2 buys every offer through its own button.
- **SUPERSEDED AT LJ §2 (the designer's word, 11 December): THE RUNE PANEL IS THE HERO WINDOW's RUNES TAB, AND IT DOES NOT
  SCROLL.** Its slots and its held runes are cards — discrete buttons, one click each — so HU §1's pager is their rule: the
  held cards page at eight, the holding cap, so in play one page holds them, and nothing on the tab scrolls. IB §0.1's ruling
  is kept below as its record; its reasoning held for a sectioned document of rows with buttons beside them, which the tab
  no longer is.
- **SUPERSEDED IN PART AT LJ §2: *SHRINK NOTHING* HOLDS EVERYWHERE BUT THE HERO WINDOW's TILES.** A rule on a rune's tile is
  drawn at 11, the text standard's card size (the pouch drew it at 12), cut at a word to its tile, and read whole on the
  tile's hover; `check_gt` §1 holds the cut and the hover, and `check_ia` §3a's legibility floor is 11 (12 until LJ). Its way
  back, each rule whole at 12 on a taller tile, was LJ's RULINGS OWED 3, kept as built by the designer (11 December, *these
  menus are perfect*) and archived at LK. The picks screen's tiles cut a card's text the same
  way, whole in the box beside them, by the designer's sketch (*compact cards, the full text on hover*, LJ's RULINGS OWED 1).
- **THE HERO'S RUNE PANEL SCROLLS, AND IT IS SANCTIONED (IB §0.1, the designer's; a pager was weighed and not taken).
  HU §1 GOVERNS A BAR OF PEERS UNDER TIME PRESSURE; THIS RULE GOVERNS A SECTIONED DOCUMENT READ BETWEEN FIGHTS.** A
  pager pages a set of equivalent choices — the ability bar, where one card is found inside a turn and a row offers no
  affordance; a scroller scrolls continuous structured text, and the panel's three sections ARE its navigation: a page
  break inside a section cuts the player's own model of it in half. It scrolls at the holding cap and where a core slot
  is empty (`check_gt` §1 records where), Close pinned — **so it is not a layout defect, and is not re-found as one.
  The scroll must look like a scroll**: its bar is drawn where it scrolls and nowhere else (`check_ib` §4).

## STANDING RULE — A LIST OF CARDS PAGES; IT NEVER SCROLLS (Batch HU §1, ruled by the designer)
> **When a list of discrete buttons outgrows the screen it PAGES — previous, next and a marker (*1 of 3*) — and never
> scrolls.** On a row of discrete buttons a slider means hunting for a card mid-fight and finding it somewhere different each
> turn; a pager keeps a card at a fixed place on its page, so the hand that learned where it sits still finds it.

- **THE BATTLE'S ABILITIES LIST IS THE ONE THAT PAGES** (`battle.BAR_PAGE_ROWS`, `_bar_pager`; since LM §1 the list over
  *Abilities ▾* again, LL's tray gone, the pager a row of three under the page's last card). **A page is the rows the hotkeys reach**, so page one is the keyboard's page; **the pager exists only when the list overflows a page**; the list
  reopens on the page it last showed for that hero; **the keys keep their slots whatever page shows, and no key turns a page.**
  A card on page two is the same button through the same builder, so its skill check, its cooldown and its refusal read as
  they do on page one (`check_hu` §1 casts one through the real turn).
- **IN NORMAL PLAY THE LIST FITS ONE PAGE** — kit, every enabler his core runes bring (two at most whatever the slot count:
  no class has a third lineage engine that brings one) and a full slot ladder (HU's reading; `check_hu`
  §1a prints the live figure and reds the day it stops being true). **What overflowed it was the debug menu's unlock-all**,
  which held a Mage's Fireball, Frostbolt and Blizzard past every hotkey and off the top of the screen. **A crest rune that
  grants a card adds to every bar outside the slot count** (HN §3d), so it is the first thing in play that could reach a second
  page.

## STANDING RULE — A PREVIEW CHANGES NOTHING, A NAMEPLATE IS A SECOND HIT AREA, A CHIP SAYS WHAT PAYS NOW (Batch HZ §1, ruled by the designer)
> **Three surfaces show the player what the game already knows, and each is bounded by what it must not become.** The
> enemy's telegraph is a fight rule, in `docs/combat-rules.md`'s intent block.

- **FROM A DRAFT THE PREVIEW IS THE HERO WINDOW, READ-ONLY (LJ §2, the designer's word, 11 December — the flat list's
  *"one flat list"* is superseded there).** Each hero's row on the picks screen carries Kit, which opens his window over the
  screen with nothing pressable (`_open_kit_preview`, meta `hero_window_ro`): the same two tabs the player moves things on,
  so a draft and the card read one way; it frees only itself, so every choice staged under it stands. **The Peddler keeps
  the flat list below**, walking all four, because the purse is the heroes' and the shop is not the map.
- **THE KIT PREVIEW IS READ-ONLY, AN OVERLAY, AND ONE FLAT LIST** (`scripts/kit_preview.gd`). It opens
  from the Peddler on the first hero (from every draft surface too, until LJ §2), walking all four —
  the purse is the party's. **A preview that can equip is the rune panel**, and one that loses the staged choice under
  it is worse than none: it frees only itself. It reads the doors the hero sheet read, in the words the sheet's rune block
  used until IH §3 took it off — the state column (GX's sentence on the hover of a rune that sits out), the `(core)`
  suffix, HR's ✦ marker — its cards' hover is the Kit panel's, one builder (`Run.ability_hover`, IH §5), and its text
  scrolls inside a bounded frame with Close outside it (GT
  §1's shape; it lists no buttons, so HU §1's pager is not its rule). **IA §3 sectioned the hero's rune panel and left
  this list flat, keeping its state column**: the panel is where a rune is moved, the preview is read, and a read-only
  list is a different surface — the chip bullet's distinction, applied again.
- **THE NAMEPLATE IS A SECOND HIT AREA FOR THE SAME TARGET, NOT A TARGETING MODE.** A left click on a target's plate —
  on a chip or the intent line on it — during targeting is a click on its body (`BattleUnit._on_plate_input`); **outside
  targeting it does what it always did: nothing.** It changes nothing about what is targetable, and it is the other
  half of HW's click-zone fit.
- **A CHIP IS FOR A PAYOUT THAT TURNS ON AND OFF; A FLAT STAT IS THE SHEET'S AND THE PREVIEW'S.** Two states, ARMED and
  PAYING, and the first is the point: a condition seen before it fires. **A rune chip is not a status** — outlined,
  the rune glyph, the row's right end; nothing ticks, dispels or counts it — and **a party effect is ONE chip**, on the
  crest strip, never one per hero slot (HL §4's failure). **Its words read every magnitude off the payload, never off
  the rune's authored line** (`battle._refresh_rune_chips`): HQ moved Dead Air's, and a chip copying the line would
  have been wrong the batch after.
  · **TWO SURFACES, TWO JOBS (IA §0.7, the designer's). THE CREST STRIP SHOWS THE CREST THE PARTY WEARS, BECAUSE IT IS
    THE PARTY's ONE SLOT; THE CHIP's ARMED OR PAYING SAYS WHETHER IT PAYS; A HERO's PLATE TAKES A CHIP ONLY FOR A PAYOUT
    THAT TURNS ON AND OFF.** So Tithe's chip, which has no condition and reads PAYING whenever worn, is the strip's and
    breaks nothing above. Drawing it only as it pays was rejected: a chip that appears and vanishes at every Break is
    noise, on the most common event in the game.
  · **THE CLASS PASSIVE'S CHIP IS DELETED (ID §3, the designer's): a class passive is always on**, so it is the sheet's —
    its *Class:* line — and the class-selection card's, and four permanent chips in a row whose job is *what changed* is
    noise. **It was laid through `add_status`, so it was a Sanctity event and a float on every hero at every spawn**: its
    going takes four events and four dice from every battle's opening (measured at ID and reported, not compensated). **A
    display chip laid through the status door is a status to everything that counts statuses** — so a chip is drawn as
    the rune chips are (`set_rune_chips`) and never laid through that door.
  · **A CHIP IS NOT A STATUS (IE §0.2, the designer's): a chip is drawn to tell the player something; it is not an event
    in the fiction**, and Sanctity claims to count statuses. **The engine chips (★, or a count) are drawn so since IE §2a** — one a
    held engine, in `BattleUnit.engine_chips` (`set_engine_chip`, read by `engine_chip`), first in the plate's row;
    nothing ticks, dispels or counts them, and they book no Sanctity event and float no die. Up to twelve of them had
    fed a Hierophant before anyone acted; `check_ie` §2 drives them. **AND SINCE IG §1 EVERY DISPLAY CHIP IS DRAWN SO (IF's
    ruling 5, the designer's)** — the nineteen of IE's kept census (`docs/reports/IE.md` §2), nine a run reaches and ten
    dormant, in `BattleUnit.display_chips` (`set_display_chip`, read by `display_chip`), between the engine chips and the
    statuses on the row: each draws a payout a unit field holds, so nothing ticks, dispels, purges or counts one, none
    books a Sanctity event or floats a label, and a body that dies takes them with it. **Every `add_status` left in the
    game is the status door's or one of fifteen named EFFECTS a line reads back for its payout** (`check_ig` §1a), so a
    literal call nobody sorted reds: **a new chip is drawn by `set_display_chip`, never laid through the status door.**
  · **THE VOW'S CHIP SAYS WHAT IT SILENCES THAT HE HOLDS (ID §4)** — his ground's reflect, the Ruin draught his blows would
    drink, Suffering's heal — each named only while he holds what pays it, the heal figure read off his payload; IN EFFECT
    while one is live (his ground laid, a Ruined enemy standing), ARMED otherwise.
  · **A CHIP ON THE HERO SIDE SAYS WHICH WAY IT CUTS (KF §1, the designer's ask: *a distinction on the hero name plates
    between buffs and debuffs*).** On a hero's or a companion's plate a harmful chip is framed red and thicker, a helpful one
    green and thin, and its hover's first word names it. **`BattleUnit.status_cut` is the one answer, in three words**: a
    *Debuff* is what `DEBUFF_IDS` names; a *Cost* is a status a hero's own card lays on him that harms him and that no cleanse
    may lift (`PLATE_COST_IDS`); every other status is a *Buff*; a display chip cuts by its id as a status does, and none on the
    hero side is in either list; a composition cuts as the worst of its ingredients. The engine chip states a held engine and stays unframed. The frame is never a second `ColorRect`, since
    the row's readers count a chip as one, and it takes no mouse. **It is not a rune chip's border**: it wraps a status's
    coloured chip and its letters, where a rune chip is a dark chip with a thin purple or grey border bearing ✦ at the row's right end. **An enemy's plate stays
    unframed**: on that side a status the registry does not name is the enemy's own boon or the party's mark, and the unit
    cannot tell the two apart. **Every status `STATUS_INFO` holds, and every one a line lays by its literal id, has its row in KF's census of record**
    (`docs/reports/KF-cuts.tsv`), held to `status_cut` by `check_kf` §1, so a status written later reds until it is classed.

## STANDING RULE — THE SHEET SHOWS WHAT THE HERO IS; THE PANELS SHOW WHAT HE WEARS (Batch IH §0, the designer's)
> **The hero sheet holds what the hero IS: his live stats, his class passive, his lineage's own engine and his talents.
> What he WEARS is on its panel: his cards on the map's Kit panel, his runes on the Runes panel, behind a button of its
> own.** It decides where a new thing is drawn before it is drawn.

- **THE TWO PANELS ARE ONE WINDOW SINCE LJ §2 (the designer's word, 11 December: the rune and ability screens on the card
  *"feel clunky and awkward"*; *"Build all three"*).** The card's door to it is **Loadout**, and its rune slots open the
  Runes tab; Loadout opens the hero window
  (`map_screen._open_hero_window`): his name, two tabs that count what each holds, Close. **Where a rule in this file says
  *the Kit panel* it is that window's Abilities tab; *the rune panel*, *the Runes panel* or *the rune pouch*, its Runes tab; *the Runes
  button* or *the Kit button*, the Loadout button; and *the kit preview* opened from a draft, the window opened
  read-only** (`_open_kit_preview`, a `hero_window_ro` overlay) — the Peddler's preview is still `scripts/kit_preview.gd`.
  `_open_loadout_panel` and `_open_rune_panel` open the window on a tab, so every door a rule names still resolves. **One
  click is the act**: a held rune's card wears it, a worn one's takes it off, a full kind asks the swap chooser which worn
  rune it replaces, and a carried card's benches it — the refusals, the swap and the two-press Drop are the panels', moved.
- **WHAT LEFT THE SHEET AT IH §3, AND WHERE IT IS.** The ability chips → the Kit panel's rows, their hover moved with them,
  not copied (`Run.ability_hover`, read off `Run.hero_live_config` — the sheet's own prologue, moved — IH §5); the tag
  census → the Kit panel's; the rune block → the Runes panel; a worn core rune's rule that is not his lineage's own → the
  Runes panel's CORE row (`Runes.shown_desc`, GS §3's door).
- **THE STATS ARE THE BIGGEST THING ON IT (II §0.6, the designer's)** — one size up from the body text, a row a line
  (`party_screen.STAT_FONT`, `STAT_PITCH`), in the column the removed blocks freed; a row too wide for the column splits
  rather than reaching the talent board. **The talent board is not widened**: it is locked for the run and read as
  reference, so room spent on it is spent on the one thing the sheet does not do.
- **THE PASSIVE BLOCK IS THE CLASS PASSIVE AND THE LINEAGE's OWN ENGINE** (`Classes.engine_of_spec(spec)`) while its core
  rune is slotted, with no scroller. A hero awakened on his class's spine or a rule engine has no lineage, so his block
  is his class passive alone.
- **THE CARD COUNTS, THE WINDOW NAMES.** **Since LJ §3 the card's foot is two buttons: *◆ Choose — n waiting* while a pick
  is owed, and *Loadout* on every hero with a spec or awakened** — its hover counts his ability slots carried, his core runes and runes worn of both slot
  counts and the runes he holds unworn, and each tab of the window counts its own (*Abilities x / y*, *Runes x / y*). Its
  doors: Loadout; each rune slot chip (to the Runes tab). **HR §2's ✦ count is a line on the card now
  (*✦ n held, not worn*), a word and not a door.** A core rune that sits out marks Loadout — ○, amber, GX's sentence on its
  hover (HC §5's tell; confirmed at II §0.4). The button carries `loadout_button`, so a sweep of rune slots leaves it out
  (`check_gx` §3); `check_ih` drives the card, the sheet, the doors and the hover. *Until LJ the foot was `Kit n/m` beside
  `Runes n/6` (IH §2), with a badge row above them (◆ N kind) — the badges' count is Choose's now.*

## STANDING RULE — NOTHING ON A PLATE OR A CARD IS DRAWN OVER ANYTHING ELSE ON IT (Batch IH §0, the designer's)
> **A portrait reserves its own column and the text begins where it ends. The one sanctioned overlap is a value drawn
> inside its own bar — and only if the bar contains it ENTIRELY, top and bottom. A value that will not fit inside its bar
> sits beside it or under it, never across it, and a plate is as wide as its longest line or the line wraps.**

- **ASSERTED, NOT ONLY FIXED (`check_ih` §6).** Every battle plate — every class, lineage and enemy kind, as spawned, at its
  longest values, with its chip row full, with no intent, with a hero fallen — the turn strip's slots, the crest strip,
  the bargain strip at its widest name (IO §5), the Malice strip at its cap (JJ §2), the Resolve strip at its cap (LB), the skill-check bar, every map card in every state and every bargain card: no two drawn rects meet but a value inside
  its own bar (or a fill in its track), none runs past its container, no line is wider than its box. **A Label's rect is
  its LINE BOX, never its ink.** A new plate or card joins that walk, and the walk names its fullest and its emptiest.
- **THREE GODOT FACTS MADE EVERY ONE OF IH's FINDINGS, AND THEY BIND EVERY CONTROL BUILT IN CODE.** (1) A Control's theme
  overrides reach its minimum size only once it is in the tree, so **a `size` set before `add_child` is clamped to the
  default 16-px font's line and never shrinks back** — parent it, then place and size it (`BattleUnit._put`); (2) a
  TextureRect's minimum is its texture until `expand_mode` is IGNORE_SIZE — **set the expand mode before any size**;
  (3) a wrapping Label given its words before its width breaks them at every word and keeps that height — **size it, then
  give it its text**. A control a Container lays out is laid out by its minimum size and escapes all three.
- **THE PLATE, MEASURED (IH §6).** Open Sans SemiBold's line is 12 px at font 8, 13 at 9 and 16 at 11; Pirata One 11's is
  16. A plate is `BattleUnit.PLATE_W` wide, its portrait a 34-px column, each bar a font-8 value's line tall; a value too
  wide for its bar takes the next size down inside it, **AND THAT SIZE IS THE FLOOR (II §0.5, the designer's)**: a value
  still wider at `BattleUnit.PLATE_VALUE_FLOOR` drops its parenthetical, the count standing, and its hover carries the
  whole line — never a font nobody can read. A chip is as wide as its tag, and the row stops short of the rune chips with
  a last `+N` chip whose hover names EVERY ONE of the rest, whole (II §0.5; `check_ii` §0.5 drives both). The heroes' stack is pitched to its tallest plate; the
  warband's is laid by each plate's own height.
- **THE WARRIOR's PORTRAIT WAS THE ART AND THE LAYOUT BOTH (IH §6b).** The Berserker's bust and the Pyromancer's frame are
  illustrations beside ten lineages that share the Soldier sheet's small figure; the column holds any of them now, and
  which art a lineage wears is the designer's question. **ANSWERED AT II §0.3 (the designer's): ONE KIND OF FACE.** Every
  lineage wears its class sheet's shared crop on the plates, the turn strip and the cards (`Classes.class_icon`,
  `BattleUnit.portrait`) — at 44 px and 34 a bust reads as a face and the shared figure as a small man, a mismatch of
  kind. The two illustrations are KEPT, drawn nowhere as a face, for a surface that shows a portrait at size (none does
  today); busts for all twelve are the other path, and a commission.

## STANDING RULE — A CARD OR A RUNE THAT CANNOT PAY WITHOUT ITS ENGINE SITS OUT WHILE THE ENGINE IS GONE (Batch GT §3 for a card, GX §1 for a rune, ruled by the designer)
> **An earned card the usability door refuses on every board without its engine is left out of every fight while
> none of the hero's slotted engines is its own, and is seated again the moment one is. It is never destroyed**: a
> drafted card is something the player spent an offer on.

- **`ENGINE_READ` GATES THE OFFER; `Classes.SITS_OUT` GATES THE SEAT.** Each row names its engine and its `why`, and a
  card in both tables names one engine in both. **`Run.seated_ability_names` is the ONE door**: the battle spawn and
  the hero's live config (`Run.hero_live_config` — the sheet's prologue, moved at IH §5; the sheet, the Kit panel's
  hover and the kit preview read it) both ask it, so the two cannot disagree.
- **THE POPULATION IS DERIVED AT THE DOOR, NEVER FROM A FIELD OR A `why`.** Every card a hero of the class can earn —
  the draft pool and every lineage's zone-boss pool — is asked `_ability_usable` with no engine, on a board dressed
  to allow everything an engine does not give. **A card another CARD or the board can open is never a row**: Battle
  Poise and Counter Time (a drafted swap — Precision Strike, Feint or Wheeling Cut; a drafted Guard Change until HL §1
  sent it back to the Stances), Reprisal (a heal landed), Execute (a low or Broken target), Kill
  Command and the companion cards (a companion — which every Hunter but the Sharpshooter summons from his class kit
  since HB, where until then only an earned Call the Wilds gave one). `check_gt` §3 re-derives it every battery, so a new
  earnable card is sorted by the gate in the batch that adds it. **The Sharpshooter's own seat gate is the NEGATIVE
  one** — a companion card sits out while he holds the engine that dismisses the pet — and it is the block *EVERY
  HUNTER HAS A PET* below, not a row here. **No row is RULED since HF §7**: HE §2 ruled Mark of the Hunt a seat row
  keyed to Pack Bond on a premise the batch itself found half wrong (its companion's half reads no engine), and the
  designer undid it — the card now sits out only beside a dismisser, as a RULED seat of its `COMPANION_READ` row
  (`seat`, `Classes.companion_seat`; the HB block). `sits_out_ruled` stays the door that tells a ruled seat row from a
  derived one, for the next ruling, and the derivation drives a ruled row as a ruling rather than as a mistake — HD
  §1's rule for a ruled row of the offer's table.
- **A CARD WHOSE SECOND CLAUSE NEEDS ANOTHER CARD IS NOT A ROW, AND IS NOT PAID THE CLAUSE WITHOUT IT (ruled at GU).**
  Battle Poise's free Guard Change and Shatterpoint's free Overpower fire only with the named card carried; both cards
  do their own work with no engine and no other card, so neither sits out, and paying the clause to a hero who does not
  carry the card would change what the card gives.
- **NOTHING IS WRITTEN WHEN A CARD SITS OUT.** It stays in `bm_abilities` and `bm_equipped`, and the one state that
  decides it is the engine rune's own `equipped` flag. **THE SLOT STAYS COUNTED**, as GM §2 left a dropped bound
  card's, and benching it is the player's door to the slot, free and reversible (EG). **Sitting out is not
  benching**: freeing the slot would leave a kit over its cap the day the engine returns, and what happens then is a
  ruling, not a tidy-up.
- **THE SCREENS SAY WHY, IN ONE SENTENCE** (`Run.sits_out_note`): the map's Kit panel names the rune that brings it
  back, on the row and on its hover, and the kit preview greys the card as sitting out with the sentence on its hover
  (the hero sheet's chip did until IH §3 took the cards off the sheet). A card that leaves the bar with no reason reads as a bug (CO §3).
- **AND THE RUNE LAYER TAKES THE SAME ANSWER, WITH ITS OWN NOUNS (GX §1).** `Runes.ENGINE_READ` gates the OFFER;
  `Runes.sits_out` — the same predicate through the same `engine_read`, asked of a rune he already holds — gates
  whether a WORN rune pays, and `Run.sitting_out_rune_names` is the one door every surface asks. **FOUR SAY IT**: the
  pouch row and the map's rune slot, which the card layer has no counterpart for, the kit preview's line (the hero
  sheet's state column until IH §3), and the battle log's opening roll call — **a rune that sits out is still equipped, so the spawn was naming it in the log
  of a fight it paid nothing in**, where a card that sits out is simply absent. The log line takes the note's first
  sentence (`Run.note_first_sentence`; its first two lines until HL §2 gave a core rune's name a line of its own)
  rather than wording it again. **The offer surfaces get nothing**: see the bullet below. **NOTHING IS WRITTEN HERE EITHER** — the rune stays equipped, its slot stays filled and its payload is still
  applied at the spawn, because the refusal lives inside each read site where GV put it. **So a row added to the table
  by ruling rather than found by the derivation owes its read site the same refusal** (HE §1's seven): otherwise the
  sentence says it sits out while it pays.
- **THE SENTENCE IS ONE SENTENCE WITH TWO NOUN SETS, NEVER TWO SENTENCES** (`Run.rune_sits_out_note` beside
  `Run.sits_out_note`). The opening clause is byte-identical in both; a rune is WORN where a card is CARRIED, and
  UNEQUIPPING frees the slot where BENCHING does — **and an ENGINE rune that sits out (Pack Bond beside Lethal Aim, HC §5)
  takes the rune's sentence unchanged**, an engine slot being worn, filled and freed as an ordinary one is. **A second
  phrasing of one idea is a second thing to keep in step** —
  `check_gx` §5 asserts the shared clause in both and the divergent clauses apart in both directions, so collapsing
  them or rewording either reds. Both are hand-broken at 44 characters because the map's slot, the Kit panel and the kit
  preview render them as a tooltip (the sheet did until IH §3) and a tooltip does not wrap.
- **THE PEDDLER AND A CACHE GET NO TELL, AND THAT IS A RULING RATHER THAN AN OMISSION.** A gated rune cannot be
  OFFERED while the engine is out, so a tell on an offer surface could never render; a cache already says what it is
  holding back, in GV's words. **Add a tell where a rune the player ALREADY HOLDS is shown, and nowhere else.**
- **A RUNE WHOSE BRANCH NEEDS AN ENGINE IS NEVER DRAFTED DEAD, AND WORN WITHOUT IT, IT WEARS ○ (IK §0.2, the designer's).**
  `Runes.ENGINE_READ` gates the offer, so a rune that pays only through an engine's branch is offered only while that engine
  is slotted; if the engine later leaves its slot, the worn rune sits out — GX's sentence on its hover, ○ on its slot, the
  fourth glyph II §0.4 put on every slot whose rune pays nothing. **So its words describe the rune as it is drafted and as
  it pays, and a text that reads false only without its engine is not false**: IJ's census read seven that way — N010,
  N026, N027, N030, N033, N036 and N043 — and they stand as written. A census reads a rune's words beside the engine its
  row names, never bare.

## STANDING RULE — A STATUS IS SPENT WHERE IT PAYS, NEVER WHERE AN ENGINE READS IT (Batch GM §1)
> **A status, charge or bank a card lays is spent under the gate its payout is read under. Its countdown or its
> removal never sits inside a `has_engine` block, a spine switch or a talent's guard the card itself does not
> require.**

**AN ENGINE CAN BE DROPPED SINCE GK, SO A GATE ON A SPEND IS A GUARANTEE NOBODY HOLDS.** Hold Breath's countdown sat
inside the Lethal Aim block: a Sharpshooter who dropped his rune kept the card, and after one cast every damaging
attack was a guaranteed critical that ignored armor for the rest of the fight — GL drove it. The spend sits beside
the block now, under the payout's own gate, and a Lethal Aim holder's area casts, Called Volley and Drumfire, which
the block left out, spend what they were paid.
- **THE CENSUS FOUND ONE, AND ITS METHOD IS THE THING TO RE-RUN.** Every status id with a spend site and every
  charge-like unit field, read with its EFFECTIVE gates: the `if` chain, the early returns above it, and the gates
  every caller of its function carries. Hold Breath was the only status laid and paid outside the gate its spend
  sat in (`docs/reports/GM.md` §1 carries the population). **A static census finds the next one; a live drive with
  the engine gone proves it** (`check_gm` §1).
- **A CARD'S OWN PAYLOAD INSIDE AN ENGINE'S BLOCK IS THE SAME SHAPE ONE STEP ALONG, AND IT IS OPEN.** Shrapnel
  Charge, Hamstring, Pinning Shot and Called Shot apply part of what their text promises only while the engine is held
  (`docs/state.md`). BV moved Loaded Shot out of the Survivalist's block and Crossfire out of the Sharpshooter's for
  this reason: **the effect belongs to the ability, not to whoever is holding it.** **Venom Coating was the one of them
  whose WHOLE payoff sat in the block, and the designer answered it at the offer (HF §7)**: it is a RULED card-gate row
  on Trapper, offered only while Trapper is equipped at every door, and its payload stayed where it was.

## STANDING RULE — TWO AFFLICTIONS MEETING ON ONE BODY MAKE A THIRD (Batch HS §2, the designer's)
> **A CONJUNCTION: two statuses that `battle.CONJUNCTIONS` pairs, meeting on one body, become ONE status — one chip — that
> carries both. A status built from one ability is TIER 1, from two TIER 2, from three TIER 3, and each tier is stronger
> than the last. The table is the whole vocabulary: a pair not in it does nothing.**
> Rupture (Burn + Chilled), Seize (Chilled + Cripple), Marrowfire (Sunder + Burn), Foxglove (Poison + Mocked) and Reckoning
> (Ruin + Stunned) are the five that ship.

- **ON SCREEN A TIER IS A DEGREE (HT §1.6, ruled by the designer): *Rupture is a second-degree affliction.*** Every surface a
  player reads says *degree* — the chip, the log, the glossary, `docs/master.html` (`BattleUnit.tier_ordinal`) — and
  `tier_of` and every identifier keep *tier*: HL §2's split, the words move and the code does not. **Why**: the player
  already reads *tier* twice, the talent tree's and the zones', and a third meaning is one too many; and *degree* beats a
  neutral word because burns have degrees. A new surface that names a conjunction's weight says degree (`check_ht` §2).

- **IT IS ADDITIVE, AND THAT IS WHY THE DESIGNER'S FIRST SHAPE, A CANCELLATION, WAS REJECTED.** Consuming both would have
  taken Firedraw's best case, Overburn's burn-turns, one affliction off every breadth reader and Snare Line's chilled
  target — Fellowship's shape at a larger size (HR §4c). **A conjunction never removes what it is made of.**
- **ONE ENTRY CARRIES ITS INGREDIENTS WHOLE** (`BattleUnit.compose`, its `parts`): each keeps its own turns, power, tick,
  stacks and `src_name`. **COMPONENTS ARE PRESENCE**: `has_status`, `get_status`, `status_power`, `status_stacks`,
  `update_status`, `remove_status`, `set_chilled_stacks` and (since KZ) `set_ruin_stacks` find an ingredient inside a composition, and `get_status`
  hands back the ingredient's own live entry. **A reader that walks `u.statuses` itself sees the composition and not
  its ingredients** — the chip row's view and a cleanse's, and nobody else's.
- **TIER IS WEIGHT: A READER THAT COUNTS DISTINCT AFFLICTIONS COUNTS INGREDIENTS** (`base_statuses()`), so a tier-N
  counts N, the composition itself none, and the body with its chips unmerged reads the same. **Never count
  `DEBUFF_IDS` against `has_status`**: with components present that counts the composition AND its ingredients. A new
  breadth reader owes the base view (`docs/reports/HS.md` §2c holds the census).
- **NOTHING RUNS TWICE.** A composition is about what a reader SEES. The Burn inside a Rupture ticks ONCE, as the
  Rupture's (`battle._dot_pass`); the chill slows once; and what a Rupture adds is its own half, dealt at the start
  of its maker's turn (`TICK_BREAK`, `_dot_tick_rider`, `_conj_maker_tick` — JZ §1, JY's ruling 2, the designer's), or with
  the Burn's tick when no standing hero made it; what a Seize adds, it adds once, as it forms (`FORM_LAYS`, KU); what a
  Marrowfire adds is its Sunder deepened a step of Sunder's own figure, on Rupture's two timings, to the depth that leaves no
  armor (`TICK_DEEPEN`, `BattleUnit.sunder_floor_depth`, KX) — through `update_status`, which assigns the depth, so the rider
  writes only a deeper one and stops at the floor; a Sunder laid again keeps the deeper (`add_status` maxes it), so it is never
  made shallower; what a Foxglove adds is a stack on its Poison, on the same two timings, its timer left where it stands
  (`TICK_GROW`, `BattleUnit.poison_grow`, KY; Cocktail's stacks the precedent) — one writer of a Poison's ordinary words
  (`_poison_words`) for the door's re-application and the stack; and what a Reckoning adds is its Ruin primed, once, as it
  forms, whatever its count (`FORM_PRIMES`, `_conj_form_prime`, KZ) — through `_prime_ruin`, the primer's one writer, which a
  tenth stack calls too; a primer standing already is not doubled, and with no Occultist standing none is laid.
- **ITS CLOCK IS THE SHORTER INGREDIENT'S AT EVERY MOMENT, AND THE LONGER STANDS ALONE AFTER IT.** Each ingredient keeps
  its own clock and the composition's is derived (`composition_turns`, a permanent one counting as endless), so the
  window to climb closes with the shorter. When that one runs out, or a consumer eats an ingredient, the composition
  dissolves and what is left goes back on the bar as it was. **A CLEANSE TAKES IT WHOLE** — it is one status — and
  books a Sanctity event per ingredient, as unmerged chips would. **Each ingredient keeps its own clock, CONFIRMED (HT
  §1.2): one composition clock running the ingredient's rule was the brief's own reading and it was the defect** — a
  Glacial Hold's permanent chill re-applied would have reset a Rupture to permanent, an endless Burn paying endless Break,
  FC's shape; the build was right, and the difference is not drift. **The survivor stands alone with what it had left,
  CONFIRMED (HT §1.3).**
  · **AN ENEMY MENDER'S RITE READS `chilled`, SO IT THAWS THE CHILL INSIDE (HT §1.4, ruled: HS §2d applied, not a
    carve-out).** **No kind of the warband carries the rite since KJ**, whose kits took the Ritual Chanter's Cleansing Rite (the
    designer's picks); its arm (`cleanse_allies`, in `_resolve_special`) stands, and this rule binds it the day a kind carries it
    again. Its candidates are a cleanse's, and one that carries a chill is ranked and thawed by its chill through
    the chill door (`battle._rite_chill`, `set_chilled_stacks`): one stack off and the Rupture stands; at the last stack
    the chill goes as a bare one's does and the Burn stands alone. **A Rupture is never lifted by it**: taking one whole
    would overturn Batch V for precisely the targets a player spent two turns assembling — one enemy ability deleting the
    best play in the game. **A reader that takes a status through a generic cleanse door and then asks for a specific id
    is the same defect** — it asks through the lookup, or it misses the ingredient (`docs/reports/HT.md` §1b).
    **RANKED BY ITS CHILL, CONFIRMED (HT's ruling 2, recorded at HW §0)**: a Glacial Hold's permanent chill is the rite's
    first pick inside a Rupture as it is bare. **The reason is the presence rule again — the rite reads the chill, so it
    ranks by the chill**; ranking a composition by its own, shorter clock is rejected.
- **A RE-APPLIED INGREDIENT RUNS ITS OWN RULE ON ITS OWN ENTRY (HS §2g; refusing the re-application was priced and not
  taken — it makes a card dead on a target the player just improved).** Burn adds its turns, Chilled adds a stack and
  resets its clock, and the composition's clock follows as the shorter; a card that writes an ingredient's clock
  directly (Flamewave on a burning body, a skim) does the same.
- **IT IS MADE AT THE STATUS DOOR (`_apply_status` calls `_conjoin`) AND NOWHERE ELSE**, so a status laid around that
  door never meets its partner. **EVERY ROUTE BY WHICH A BURN OR A CHILL TAKES HOLD GOES THROUGH IT (derived and driven at
  HU §2):** the door's own add is the only write of either — `set_chilled_stacks` rewrites a pile that stands and writes
  nothing on a body without one — and every carrier (Downwind, Frostbind's mate, Rime's echo, Returned Burden) and rider
  (Hoarfrost Armor's, Immolate's) lays through it. **A new route that lays either around the door is this rule broken**, and
  `check_hu` §2 casts every card in the game on a burning and on a chilled board to say so. **A Cripple too, since Seize
  (KU)**: no script writes one around the door by name (`check_ku` §2). **And a Sunder, since Marrowfire (KX)** (`check_kx` §2). **And a Poison and a
  Mocked, since Foxglove (KY)** (`check_ky` §2). **And a Ruin and a Stun, since Reckoning (KZ)** (`check_kz` §2). **It applies to every body**: a hero carrying an Ashblade's Burn under the Hoarfrost
  bargain's chill is ruptured too — **CONFIRMED (HT §1.5): one rule, one body.** It is nearly unreachable today (a Scarlands
  elite under Hoarfrost with an Ashblade; HR §4g saw none in 300 runs), so it costs the player almost nothing now, and the day an
  enemy is given a chill it is already built. *(Dated: an enemy has chilled heroes since KL — the Icewrought Titan's Entomb — and a
  Seize reaches a hero wherever an enemy's Cripple meets a Chill, the Grave Totem's under Hoarfrost among them, KU; and a
  Marrowfire wherever an enemy's Sunder meets a Burn — the Ash-Wrought Tyrant lays both, KX. Nothing lays a Mocked on a hero,
  so a Foxglove forms on enemies only, KY; nor a Ruin, so a Reckoning forms on enemies only, KZ.)*
- **THE COMBAT LOG IS ITS INSTRUMENT (HS §5)** — the sim cannot price one, so the designer reads it in play: it forms, it
  ticks (the Burn and its own half apart), an ingredient is re-applied or written, and it ends and why (the clock, a
  consumer, a cleanse, the body). **Every name comes off the data** — the composed row in `STATUS_INFO`, each
  ingredient's own label — never a literal.
- **UNPRICED CONTENT SHIPS IN THE SMALLEST UNIT THAT CAN BE FELT (HS §4, the designer's).** The sim cannot price a
  conjunction — the bot casts the Mage's fire before his ice (HR §4f), and makes a Seize only where its rotation lays both by
  chance (it never casts Shadowrend, DV17) — so the designer's play is the only instrument,
  and five at once would be five unmeasured figures with no way to tell which one is wrong. **One ships, is played, is
  tuned, and the next arrive against a figure that has been felt.** **KU READS ITS ORDER AS SUPERSEDED (the designer's
  *Yes, Seize next*, 2 December, beside the deferral of every tuning until the core systems are in, 1 December — the
  designer's to confirm)**: Seize arrived with Rupture untuned, and one still ships at a time. Seize is the second, built at KU.
  Marrowfire is the third, built at KX (the designer's *Fire eats armor*, the design pass of 2–3 December).
  Foxglove is the fourth, built at KY — Contagion re-cut to Poison + Mocked (the designer's *Venom builds*, 3 December; the
  name *Foxglove* is KY's, the designer's to reverse). Reckoning is the fifth, built at KZ — Ruin + Stunned, HU's re-cut of
  HS §4's Ruin + Broken (the designer's *The bill comes due*, 3 December) — the last of HS §4's five (*Marrowfire* and
  *Contagion* replaced *Breach* and *Blight* in the record at HT §3, both failing BR §1's sweep). **The applier census is taken (`docs/reports/HT.md` §2)** — every status a
  hero lays on an enemy, by class, with its readers, its re-application rule, its duration and its `DEBUFF_IDS` row — and
  **the next conjunction, its halves and its class pair are the designer's, decided on it**.
  **The draft label naming a card's conjunction is built** (KV, the designer's *Yes, label next*): every draft card that feeds
  one shows its recipe (`Classes.conjunction_lines`) — a card that lays an ingredient where none stands, or a rider that does
  (Stalking Horse on one striker in six), or a snare whose spring does (Snare Trap's Poison, sprung by the census since KY) —
  held to a driven census (`check_kv` §2), which since KZ drives a line, a deadfall, a wound and an anointed blade the same way
  and seats the Old Gods' engine off the caster, so the Ruin it marks beside any affliction is never a card's (KV's reading 3).
- **WHAT A CONJUNCTION DOES TO ITS BODY AS IT FORMS GOES THROUGH THE STATUS DOOR (KU, Seize's lost turn).** Its own half,
  where it is a status, is laid at `_apply_status` the moment it forms (`battle.FORM_LAYS`, `_conj_form_rider`), so every
  rule that door keeps — a boss's immunity until Broken, Ironclad — holds for it with no second copy; it is the landing of the
  hero who completed it, so Downwind carries it and every hook a hero's status reaches, it reaches; it is laid once per
  forming, never again for an ingredient cast inside it; and the chip says what it did on that body.
  **A Reckoning's primer is the Ruin's own (KZ's reading)**: it is laid as a tenth stack lays it, with no source, so it is no
  hero's landing (IL §1 keeps it apart from Sanctity's term); Downwind carries it no more than a tenth stack's, since its
  carry reads afflictions (`DEBUFF_IDS`) only.
  **A trap's Reckoning blasts as it springs (KZ's reading)**: the turn start reads the primer again below the springs
  (`_spring_primer_blast`), since the Stun's lost turn would tick a one-turn primer away — on the turn its Stun costs. A
  Reckoning Suffering's drip forms blasts at once too: the drip sits above the first read. **An ingredient joins one
  conjunction**: a partner must stand alone, and where one landing could make two, `CONJUNCTIONS`' order decides. **The first
  to form keeps its ingredient (KX's reading, the designer's to confirm)**: a Burn inside a Marrowfire makes no Rupture.
- **A METER STATE IS NOT A CONJUNCTION HALF (HU, ruled by the designer).** Broken and Bleed are meters, their chips written
  around the status door with no clock and no applier, and HT §2e priced a meter half at eight costs; **item 5 decides it** — a
  cleanse would lift the chip while `broken`, `broken_pending` and the pressure stand, and Returned Burden would cast a
  meterless chip onto an enemy. Three of the four designed conjunctions named one, so **they are re-cut: a Warrior's half is a
  status he already lays** — Sunder, Stunned or Mocked, all from his kit — **and Marrowfire became Sunder + Burn, built at
  KX, Contagion Poison + Mocked, built at KY as *Foxglove*, and Reckoning Ruin + Stunned, built at KZ**. *Marrowfire* shipped as a named near-miss (HP's *Dead Air* beside *Deadfall*
  is the precedent; `check_kx` §7 holds its sweep's near-misses). **And Broken is not a debuff any count reads**: *Mitigation per
  Debuff You Carry* (`count_debuffs`) excludes it as the breadth count (`battle._status_count`) always has (HU §4, ruled).
  **The Occultist's Madness gate is not a conjunction's to open**: it is boss-gated on Broken and nothing live in his pool
  grinds the meter, which is CE §3's original ask — a Break card in his pool — owed on its own.
- **A TIER 3 MUST DO SOMETHING NO CARD CAN DO** — a Break bar emptied, a resistance inverted, a wind-up cancelled. **If a
  tier 3 is only big damage, the ladder is a damage dial with extra steps.** None is built.
- **RUPTURE'S ONE FIGURE IS `RUPTURE_BREAK_PER_TICK`, CONFIRMED (HT §1.1) AND THE DESIGNER'S TO TUNE FROM PLAY**, pinned in
  ONE place (`check_hs` §3a): a tuning pass moves the constant and that pin, never a dozen gates. **Its watch condition is
  written beside the constant, and the sim's Break is not a guide**: the bot rolls Ruptures by accident and most die with
  the body.

## STANDING RULE — EVERY CLASS OPENS WITH A KIT OF THREE, INSIDE THE SLOT COUNT (Batch GN, ruled by the designer)
> **`Classes.CLASS_KITS` names three abilities per class. Every hero of the class opens with them after his basic,
> whatever engine he takes, holds or drops; they are protected, and they count against the slot cap.** *One engine
> takes one away since HB: the Sharpshooter's Lethal Aim dismisses the Hunter's pet (the block below).*

- **ONE BUILDER, ONE DEDUPE, AND THE DEDUPE FOLLOWS THE CARD (GS §2).** `Classes.opening_kit` appends every card by
  name and skips one the hero already holds, whichever route it came by — so a Warden holding the Rune of the
  Berserker second holds Bloodlust once. `Classes.kit_slots` counts the kit less what the lineage's slots already
  count, and `Run.ability_slots_used` adds it: **every hero opens at 3**, because a lineage opens with its enablers
  alone and an enabler sits outside the count — **and a Sharpshooter at 2**, because `kit_slots` counts the kit the
  hero HOLDS and his engine dismisses the pet (HB). `protected_names` and `ability_corpus` walk the kit too.
- **THE WARRIOR'S KIT IS CRUSHING BLOW · POMMEL STRIKE · MOCKING BLOW (GS §2, RULED BY THE DESIGNER).** Bloodlust was
  a Berserker card wearing a class card's slot; it is the Berserker's enabler, so a Warrior holds it only with the Rune
  of the Berserker. Pommel Strike keeps its one definition in the Swordmaster's `spec_abilities`.
- **A KIT CARD KEEPS ITS ONE DEFINITION WHERE IT WAS** — a core in `spec_abilities`, a former class-wide card in
  `draft_ability` — and `class_kit` resolves it through `pool_ability`. **A card that exists only in a kit is defined
  in `class_kit_ability`.** Never a second copy.
- **A CARD MOVED INTO A KIT LEAVES THE CLASS DRAFT POOL, AND THAT POOL IS A SPINE-TAKER'S WHOLE SUPPLY.** Moving one
  is a cost the designer rules on, never a tidy-up. The kit is in no draft or boss pool (`check_gn` §0).
- **A KIT CARD MUST WORK FOR EVERY HERO OF ITS CLASS WITH ANY ENGINE OR NONE**, and that is proved by driving it on a
  hero who holds nothing (`check_gn` §1), never by reading it — a kit card that needs an engine is the failure the
  kit exists to prevent. **THE PET IS NOT AN EXCEPTION TO THIS**: Summon Companion needs no engine and works for
  every Hunter who holds it; the Sharpshooter does not hold it at all — an engine that dismisses a card takes the
  card away, it never leaves a dead one behind.
- **THE CLERIC'S KIT HAS NO DAMAGE CARD, AND THAT IS THE RULING.** He attacks with Smite and drafts damage if he wants
  it. Do not "complete" his kit with one.
- **A KIT CARD OWES THE BOT A CASE IN `battle._bot_class_kit_pick`**, which is consulted only where the rotation fell
  back to the basic, above the drafted hook; the drafted hook skips kit cards. Without it a sim measures a hero who
  does not use his own kit (`check_gn` §4 drives the picks and a live stretch).
- **ELEMENTAL WEAKNESS IS MAGIC BURST'S, AND IT IS A RESISTANCE, NOT A MULTIPLIER.** It lowers the victim's
  resistance to every school but physical by `ELEM_WEAK_PCT` points for `ELEM_WEAK_TURNS`, through one door,
  `_apply_elem_weak`, which never writes a standing weakness down. **Its read site is the shared door's** (`_blow_resist`),
  as Exposed's is (`_blow_ward`): a strike sees it and, since LI, so does a hero card's own blow (the arms that call
  `_special_raw`); a tick, a trap and a side blow (Arcane Arrows' fork, Arcane Echo's repeat) do not
  (`docs/reports/GN.md` §2). **It
  stays ELEMENT-BLIND by construction**: the read asks whether the blow is physical and nothing else.

## STANDING RULE — EVERY HUNTER HAS A PET, AND ONLY THE SHARPSHOOTER DISMISSES IT (Batch HB, ruled by the designer)
> **The companion is the Hunter's class identity: `Summon Companion` is his third class-kit card, ONE card that calls
> Ursus, Canis or Aguila — chosen at the cast — and every Hunter holds it but the one whose engine dismisses it. Pack
> Bond brings nothing and deepens the bond. The Sharpshooter's Lethal Aim dismisses the pet, and its slot is his for a
> drafted card.**

- **ONE CARD, THREE CALLS, AND THE SWAP RULES DID NOT MOVE.** The kit holds one card (`Classes.PET_CARD`); the battle
  builds its three calls (`battle._summon_choice`) off each companion's one definition (`Classes.companion_call`, in
  `spec_abilities("beastmaster")`) at the CARD's price — so a rune or an upgrade on the card moves all three — and under
  the call's own name, which is what keys a cooldown: **a cooldown is kept per companion, exactly as three cards kept
  it.** The player's picker and the bot build through that one helper. The swap is the three clones it always was, at
  their own price, and `_do_summon` decides what carries: Loyalty lives on the hunter, per companion, and survives; a
  companion's health and statuses do not — it returns as a fresh body. **The card itself is a menu entry, not a cast**:
  `_ability_usable` refuses a summon that names no companion.
- **A COMPANION FIGHTS FOR EVERY HUNTER, AND WHAT PACK BOND DEEPENS STAYS PACK BOND'S.** The strike-alongside in
  `_resolve` reads no engine since HB — it sat inside `has_engine("pack")` while only Pack Bond brought a pet — and the
  Loyalty that grows its blow (`_gain_loyalty`), the three boons (`_bond_reach`) and the two ghost strikes stay inside
  the engine. **A card or a rune reads A COMPANION or it reads THE BOND, and the two are gated differently**: a bond
  reader is an `ENGINE_READ` row (Pack Bond); a companion reader is offered to every Hunter who fields one.
- **THE SHARPSHOOTER'S GATE IS A NEGATIVE, AND GV'S TABLE HAS NO SLOT FOR IT.** `ENGINE_READ` holds the one engine a
  card needs; *is a pet present* is *no engine that dismisses one is equipped* (`Classes.dismisses_pet`, the one
  answer). So it is its own table at each layer — `Classes.COMPANION_READ` for cards and `Runes.COMPANION_READ` for
  runes — asked by the same doors beside the engine test: `offerable` withholds every row from a hero who has
  dismissed the pet, and `sits_out` sits out, for as long as he holds the dismisser, the card rows the door refuses
  with no companion standing (`door`, GT §3's bench) and every rune row (GX §1's tell — the payload is still applied,
  with no companion to pay into). **The bond rows are in both tables** —
  a bond needs a companion as well as the engine. **Derived by casting and read at the read site; a new Hunter card or
  rune that needs a companion owes its row in the batch that authors it.**
  · **AND IT REACHES THE ZONE BOSS'S FIRST TIER (HC §5, ruled by the designer).** The boss pools stay spec-keyed (GP),
    and `Run.roll_spec_ability_offer` asks the pet half of `offerable` — **and since HE §3 the engine half too, by
    ruling: HC's reason for leaving it off (it would move every engine's boss offer) is OVERTURNED, because the lineage
    outlives the engine it was chosen with**, so the boss went on offering cards needing an engine the hero no longer
    held. It asks the whole of `Classes.offerable`, as every other door does. **A triple rolled before the pet was
    dismissed, or the engine unslotted, is filtered at its answer** (`Run.ability_choice`), never repaired away (GV's
    rule for a state the player can undo), and the hero's screen (the pick overlay until ID §1) says what it holds back
    and which rune brings it back — the rune cache's words for an engine, the empty-offer sentence's for the pet
    (`check_hc` §5, `check_he` §4).
  · **AND AN ENGINE THAT NEEDS THE PET SITS OUT BESIDE THE ONE THAT DISMISSES IT (HC §5, ruled: LEGAL, AND VISIBLE).**
    Pack Bond slotted beside Lethal Aim (`Classes.PET_ENGINES`, `Runes.needs_companion`) is still offered, held and
    slotted, and says it sits out with GX's sentence, word for word, on GX's four surfaces — the pouch's engine row, the
    map card's Runes button (marked `○` and amber, the sentence on its hover; the card's core-rune line carried the tell
    until IH §2 took the line off), the kit preview's line (the hero sheet's state column until IH §3) and the battle
    log's roll call (`check_hc` §6). **It is not a `COMPANION_READ` row**, which the OFFER reads.
  · **AND MARK OF THE HUNT IS OFFERED TO EVERY HUNTER WITH A PET, AND SITS OUT BESIDE A DISMISSER (HF §7, ruled by the
    designer, undoing HE §2's Pack Bond gate).** Its hunter's halves (+25% on the marked prey, and the Mana his strikes on
    it restore) are read inside `has_engine("pack")` and pay only while Pack Bond is equipped; its companion's halves read
    no engine, so it HALF-works for any Hunter who fields a companion — and a card that half-works is a legitimate offer
    (GP). **It is a `COMPANION_READ` row** (the pet gate withholds it from a Sharpshooter), **its door opens (`door`
    false) and it carries a RULED seat (`seat`, `ruled`)**: beside a dismisser neither half can pay, so a copy already
    carried sits out there with the pet's sentence. `Classes.sits_out`'s clause for *a row whose engine itself sits out*
    is kept and now binds no row — it is the rule for the next one, not a patch for this card (`check_hf` §5).
  · **AND A RUNE CAN ADD A COMPANION (HF §4, ruled by the designer): Tusk and Bristle's APER.** `Classes.COMPANION_KINDS`
    stays the three every Hunter's card offers; **a kind a rune adds lives in `Classes.RUNE_COMPANION_KINDS`**, the doors
    that ask *is this a companion at all* ask `Classes.is_companion_kind`, and the one door that asks *may this hunter
    call it* is `battle._summon_choice`, which builds every call — so the picker, the swap and the bot are gated in one
    line; it asks `battle._pack_kinds` since JZ §3, as Ghostpack and Call of the Wild do. The bot's order of preference is `battle.BOT_PET_ORDER`, once, with the rune's kind first: a bot that owned
    the rune and never fielded the boar would measure a build nobody plays (GN, GS). **A card that orders a companion
    BY KIND owes a new kind its arm, or it does nothing for it** — Kill Command, Ghostpack and Call of the Wild were given
    Aper's at JZ §3 (JY's ruling 5, the designer's); Call the Wilds, Twin Hunt and Primal Surge still name the three or
    strike through `_companion_hit` (FOUND AT JZ). **Aper's rhythm is FIXED — every third strike — and
    lives on the body** (`aper_strikes`), so a swap, a fresh call and a new fight each start it over, and its chip says
    which charge stuns; a stun that tightened with the bond is what the ruling forbids.
- **THE SUMMON DOOR REFUSES A DISMISSER EVERY ROUTE**, Call the Wilds included, so *a Sharpshooter has no companion* is
  a door and not a hope. **Call of the Wild's spirits are bodiless and are not a pet**: it stays castable.
- **THE KIT A HERO OPENS WITH READS HIS SLOTTED ENGINES.** `Classes.class_kit_names_for` and `class_kit_for` are the
  class's kit less what his engines dismiss; `opening_kit` reads them and `kit_slots` counts them. **Unslotting the
  dismisser puts the card back, so the rune pouch refuses it while every slot is full** (`Run.engine_toggle_refusal`,
  the one answer, shown on the disabled button) — a cap one route can walk past is not a cap (EG), and the answer is
  the player's: bench a card first.
- **THE PITY METER IS A FIELD OF ITS OWN** (`BattleUnit.crit_pity`), never `second_resource`, which is already three
  currencies (FT). It is Heavy Plating's climb pointed at crit — `PITY_CRIT_STEP` for every ATTACK he lands without a
  crit, reset by a crit — with one writer (`battle._note_pity`), read into the same total the roll spends so EW's
  surplus sees it, and shown on the Lethal Aim chip. **IT COUNTS CASTS, NOT HITS (HC §5, RULED BY THE DESIGNER)**,
  because it mirrors Heavy Plating, which counts per incoming attack, and **the reset on a crit already bounds it, so no
  cap is written.** The strike loop RECORDS, below every source of `is_crit`, whether a counted blow of the cast landed
  and whether any critted, and the meter moves ONCE after the loop: a crit anywhere resets it, a cast that landed
  without one climbs it one step — an area attack on three enemies +5%, never +15%, and every strike of a cast rolls on
  the meter the cast opened with (`check_hc` §4). **"Landed" is still BR §1's word** (`docs/combat-rules.md`: not missed, not blocked,
  not zeroed by an absolute parry), and only a blow that deals damage counts; **BR §1's own rule is unchanged** —
  charges and on-hit effects count hits, and this meter is not one of them.
- **THE +50% CRIT MULTIPLIER IS POINTS ON LETHAL AIM'S OWN** (`BattleUnit.SHARPSHOOTER_CRIT_MULT`, added inside
  `lethal_crit_mult()`, the one implementation the strike loop, the nameplate and the sim read), so his crit opens at
  x2.5 — the unit every other term in that function is written in.

## STANDING RULE — A RULE ENGINE READS A DOOR THE GAME ALREADY HAS (Batch GO)
> **The nine rule engines (`Classes.RULE_ENGINES`) bring no lineage, no enabler and no payload, and each reads a door
> every hero already passes. A new source of what a door carries owes that door, or the engine reading it goes silent
> for that source — and nothing says so.**

- **THE DOORS.** A death is `unit._die()`, once a body until it is raised (JD §3), which calls `died_cb` BEFORE the statuses clear (the Reaver's kill, a mark
  that moves, a bond that passes). Damage is BL's `_report_taken` door, read through the attribution frame (the
  Weaver's tally, the Leech's return, the Arbiter's heal, the marks). An effect laid on an enemy is `_apply_status`
  (the Medic). A blow is `_resolve`'s strike loop (Volley's count and the Ambusher's copies, the Bastion's spend), and a companion's blow `_companion_hit`, Volley's second door. **A
  kill outside `_die()`, damage outside the two unit doors or a status written around `_apply_status` is invisible to
  the nine.**
- **THE BASTION BANKS WHAT IS BLOCKED, PARRIED OR ABSORBED, AND NOTHING ELSE (HL §3, ruled; GO banked every cut)** —
  the block roll, the parry cut and a barrier's absorb, on the body the strike loop names, whoever's work it was.
  Armor, resistance and every other `_prev` delta bank nothing. **A new guard of those three kinds owes the bank a line
  at its own site.** A miss is not a blow and banks nothing.
- **THE NINE'S ENGINE NAMES ARE INTERNAL; THE RUNE NOUN IS THE NAME (ruled).** No text a player reads carries one, in
  any inflection: the rule text, the chips, the floats and the log say *Reaver*, *Bastion*, *Weaver*. `check_go` §0
  and §12 sweep all four. The fifteen's texts open with their engine names and keep them (ruled at JZ, JY's ruling 4: words the player meets on cards and meters).
- **A REPEAT IS THE DAMAGE, NEVER THE CARD.** The Weaver's repeat lays no status, heal, summon or Break damage and
  consumes nothing twice; a card that wants its effect repeated needs a ruling, not an arm in `_echo_fire`.
- **SIX A CLASS IS `Classes.class_engines`**, the one list the deal, the pouch and the gates read.
- **THE SKIRMISHER AND THE TRACKER ARE ORDINARY RUNES, *POUNCE* AND *COMMON FOE* (ruled at HP §7, named at KA, built at
  KB once Volley's and the Ambusher's rules took their core slots).** Their rules are kept whole and their rune ids kept,
  so a save reads them by id; a saved one in a core slot leaves it on load for its hero's ordinary runes.
- **THE CHARTER'S *none of the three accrues anything* HOLDS FOR THE STANCES AND TRAPPER ONLY.** Heavy Plating's
  climb accrues, +8% an unblocked hit to +40%, and a block resets it — the Standing Wall halves it (GO §0).

## STANDING RULE — A CLASS CORE IS A LEDGER, NOT A PURSE (Batch FT §1)
**ITS CORE HALF IS SUPERSEDED BY THE ENGINE RUNE CHARTER ABOVE: NO CLASS HAS A CORE (GK).** Momentum,
Channel and Sanctity are the Rune of the Vanguard's, the Invoker's and
the Hierophant's engines (named at GK, confirmed at IW §0.1, the designer's), and Focus is the Rune of
the Sharpshooter's — held like the other twenty, never given.
**What stands is the LEDGER half**, which the rest of this block is about.

**AND ALL THREE ACCUMULATE AND PAY WHILE HELD AND ARE NEVER CONSUMED, WHICH IS BI §1's PRESCRIBED
SHAPE RATHER THAN THE ONE IT WARNS ABOUT.** BI §1's antagonism needs a meter that both pays while
HELD and is CONSUMED at a threshold — two effects reading one number and wanting opposite things
from it. **A ledger has no spend, so there is nothing to be antagonistic with**: `mana_spent`,
`momentum` and `sanctity_events` are `faith_peak`'s shape, the repair BI §1 itself prescribes.
**THE DAY A CARD OR RUNE IS AUTHORED THAT SPENDS ONE OF THE THREE, BI §1 ARRIVES WITH IT** — and
it arrives silently, because a spender reads exactly like a payer until somebody asks what the
held half is worth. That is the thing to check, and it is why this paragraph is here rather than
in a report.

**THE SWITCHES FOLLOW THE ENGINE RUNES (GK), AND `check_ft` §0 — WRITTEN TO INVERT — INVERTED.** Each
payout is guarded on its own `*_active` switch, every switch defaults false, and **its ONE writer is
`BattleUnit._sync_engine_switches`**, off the unit's held `engines` at `setup`: a hero holding the
spine's rune has that switch on and no other hero does. The gate asserts the one writer over a
comment-stripped sweep of `scripts/` and `data/`, the constructed control line, and both halves on a
driven party.

**AND A SPINE'S PAYOUT GOES WHERE THE GAME ALREADY DECIDES THAT THING ONCE.** Channel's lands in
the one general damage multiplier; Sanctity's lands beside Permafrost and Emberkeep, which already
lengthen a status scoped to the applier; Momentum's is ONE function read at THREE scheduling sites
rather than a seventh term in `effective_speed()` — that function is what every `next_time` write
divides by, so a term there compounds with Chilled, Slowed, Quick Draw and Wrath at once.
**Measured rather than argued: the control that adds one made the live delta read x0.6296 where
the engine's own arithmetic says x0.6800.**

**AND CHANNEL'S BUILD HALF IS ONE TERM, NOT TWO (FU §2).** A free cast counts as a floor value of
Mana rather than zero: every CAST books `max(net, CHANNEL_CAST_FLOOR)` at the one spend line, so
the engine keeps its shape — builds per Mana spent — and **a parallel cast-counter is what this
rules out**, because it would be a second mechanism for one question. *A cast* is that line's own
`not is_counter`, the definition the Killing Cold and the Overtone already read. **The floor's
reason is a RELATION, not a number**: it is the cheapest price a Mage can pay, so it lifts no card
he pays for, and `check_ft` §5 asserts the relation — **the day a cheaper Mage card is authored
that gate reds, and the answer is a ruling on the floor, never an exemption for the card.** It
stays element-blind: the door reads the cost, the cast flag and the floor, and never the ability.

**AND MOMENTUM'S TAKEN HALF IS A BLOW MET, NOT HEALTH LOST (FV §1).** `momentum_taken` books health
actually removed, so a blow the Warrior's defence turned — a BLOCK, an absolute PARRY, a barrier that
ate it whole — booked NOTHING, driven on HEAD before anything moved, and the spec whose kit is not
losing health was the one the meter could not see. **`note_blow_met()` is the second door: ONE call
in `_resolve`'s strike loop, below both miss rolls and above the Block roll**, so every blow that
REACHES a body books `momentum_met` and no missed blow can. **Two things bind whoever touches that
loop next.** A new defence must resolve BELOW that line — a block, parry or absorb written above it
re-opens the hole for exactly the blows it stops. And a blow that reaches a hero WITHOUT passing
that loop books only the health it removes, so **a new blow path reaches the door by passing that loop** — resolved
as a plain attack copy, as Blood Tribute and the wind-up's landing are — and never by a second call: the door is one
line, which `check_ft` §6c holds (IV §0.4: the rule and its gate disagreed, and the code decided). **A hero no blow reaches and who loses no health books NO exchange, however much he
deals** — the spine reads the exchange, not the output, and that is a stated consequence rather than
a defect: do not "fix" it with a step for dealing alone, which is CZ §1's inversion one engine
along. **It is a SECOND FIELD and not a floor on the health ledger**, the one respect in which it
differs from Channel's shape: a free cast and a costed one are one population differing in amount,
while a blow turned aside and a tick taken are two, and a count folded into `momentum_taken` would
make a health figure lie to the first thing that reads its size.

**AND THE TWO REMAINING RATES ARE SET AGAINST THE DESIGNER'S TARGETS, AND EACH CARRIES THE CONDITION
UNDER WHICH IT IS RE-READ (FV §2, §3).**
- **MOMENTUM'S RATE IS AT ITS STOP: ONE STEP AN EXCHANGE, `MOMENTUM_EXCHANGES_PER_STEP` = 1.** The
  target was roughly a third of the cap by the end of a normal fight, and one step an exchange
  already ends a normal fight around it, because an exchange books at most once a turn and in most
  spans the enemy does not reach him. **A slower rate is not a brake on this meter; it moves every
  Warrior further from the target.** If it is ever wanted faster, the lever is what counts as an
  exchange, and that is a ruling on the rule rather than a tuning of the rate. **AND ITS PAYOUT DOES
  NOT FEED ITS BUILD — MEASURED LIVE AGAINST STUBBED**: it buys turns, not exchanges, because a
  hastened turn closes a shorter span that the enemy reaches less often, so a lower cap is not the
  brake this meter needs. **A batch that makes an exchange easier to book weakens that thinning and
  re-runs the live pair in the same batch.**
  · **SUPERSEDED IN ITS READING AT JO §0, BY THE DESIGNER's FLOOR, AND RECORDED RATHER THAN DELETED** (`docs/ways-of-working.md`: balance is
    the designer's, judged by playing, and no batch runs a balance drive): a batch that makes an exchange easier to book re-runs no
    live pair; the thinning is the designer's to judge, by playing.
- **SANCTITY'S RATE IS SET AGAINST HALF A PAYOUT, AND THE BATCH THAT BUILDS THE OTHER HALF RE-MEASURES
  IT IN THE SAME BATCH.** `SANCTITY_PER_STEP` puts the three Cleric parties near half the cap with
  duration as the only payout; once potency exists a step buys more on every application that
  carries a magnitude, and a rate left alone would be set against a payout that no longer exists.
  **IG §2 re-set it on the honest count**: FV's reading was taken while display chips were statuses (a talent's chip on
  four heroes at every spawn, a companion's at every call), so with every chip drawn (IG §1) the same population — a
  Hierophant beside the default lineages, untalented, rung 1, a normal fight's end — was read again and the step moved
  back to FV's target, about half the cap. The figures are in IG's report (§2) and the handle is in `docs/state.md`;
  the designer's play confirms it, and the readout carries his steps a fight. **A rate is re-read when what it counts moves, not when what it pays moves.**
  **And the potency half is worth almost nothing to two of the three Clerics until two things change
  that are not rates**: the Devout's Divine Shield barrier carries its `src` since IL §1 but is battle-long, so the
  duration payout cannot lengthen it, and the Occultist's Ruin is battle-long and carries no magnitude at the funnel.
  · **SUPERSEDED IN ITS READING AT JO §0, BY THE DESIGNER's FLOOR, AND RECORDED RATHER THAN DELETED** (`docs/ways-of-working.md`: balance is
    the designer's, judged by playing, and no batch runs a balance drive): the batch that builds the potency half re-measures no rate;
    the rate stays set against the duration payout alone, and it is the designer's to judge, by playing.
- **THE SPREAD BETWEEN SPECS IS REPORTED AND NEVER CLOSED WITH A PER-SPEC RATE** — FU's rule for
  Channel, held for both of these. A class core with a rate per spec is a spec engine.

## STANDING DESIGN RULE — THE CONTAGION SPACE IS RESERVED (Batch BA §1)
**A future spec is planned whose fantasy is DISEASE AND VIRALITY. Nothing self-propagating
may be authored into any existing spec until that spec is built.** *(The rule also reserved the
Survivalist's TREE. FX deleted the twelve spec trees, and GC retired that clause, ruled by the
designer, rather than leave it reserving a tree that does not exist.)* Off-limits: transmission between enemies, transmission from a corpse, field-wide
infection — anything that spreads WITHOUT the hero acting. **POISON ITSELF IS NOT RESERVED
AND STAYS ENTIRELY THE SURVIVALIST'S**: poison is craft — curare, hemlock, a blade wiped on
the right leaf. The distinction to hold is *a hunter who knows which plant does what* versus
*a plague that no longer needs him.* This is recorded as a RULE rather than as four edits on
purpose: without it a later batch re-adds "spreads to another enemy" innocently and spends
the new spec's idea a second time. **BA re-specced four nodes off it** — Epidemic (capstone,
every enemy permanently Poisoned), Plague Bearer (rot leaps enemy to enemy), Creeping Death
(a corpse passes its stacks to the living) and the NAME Virulence (a pathogen term). SNARES
and GUERILLA were never disease and are untouched by the rule. **Foxglove (KY) grows a Poison within one body and spreads
nothing** — Cocktail's reading — and its name is a plant's, not a pathogen's.

## STANDING REFERENCE — THE DEBUG SURFACES, ALL OF THEM IN ONE TABLE (Batch BJ §1)
Half of these were documented only in changelog entries; this is the record. Not for deletion.
**Gate for every UI surface: `Run.debug_enabled()`** = dev build OR `DOD_DEBUG=1` (exported),
and `DOD_DEBUG=0` FORCES it shut; every use trips `Run.debug_used` → the run summary's "not a
clean data point" line — and names itself to the playtest readout (`Run.note_debug`, IH §0.2). Sims can never reach the UI surfaces (`_debug_allowed()` excludes
sim/autoplay/sim_run).
· MAP BURGER debug items (map_screen, ids 10-17/20-26): +200 Gold | Talent Points to 60 (all) — every tier's end-boss gate open,
  the spend gate still applies | Full Heal Standing Heroes | Jump to Boss Slot | Advance to Next Zone (never past the last) | Send Run to the Frozen
  Plains (`Run.debug_force_zone`: the stage the heroes stand in begins again there, and a later stage that held it takes the
  zone it replaced; nothing restored) | Reroll Specs | "All Class
  Abilities Unlocked" check = `Run.debug_grant_all`, the PRE-GRANT toggle — **the hero's CLASS
  pool and his lineage's boss pool (HJ §3, ruled by the designer; the NAME is HJ's proposal, the
  designer's to confirm)**; also armable in a sim via `DOD_SIM_GRANT_ALL=1` | Free Travel check =
  `Run.debug_free_travel` | Test-a-Node submenu: Shop / ??? Event / Fight / Elite / Mini-boss
  (in place, `Run.debug_summon` books nothing).
· BATTLE `DEBUG ▾` menu (battle.gd, dev builds, not sim/autoplay): Full Restore | Kill All
  Enemies (a switch, not a hit — on-death procs reading a killing blow do not fire) |
  Cooldowns OFF (check) | Enemy attacks OFF (check; armable headlessly via
  `DOD_ENEMIES_OFF=1`) | per-hero Turn Lock (radio).
· ENV FLAGS, sim family (defaults in parens): `DOD_SIM` (battle count, standalone),
  `DOD_SIM_SWEEP` (budgets 3/6/9/12), `DOD_SIM_RUN` (full runs), `DOD_SIM_SPECS` (party,
  warrior/mage/cleric/hunter order), `DOD_SIM_ENEMIES` (forced lineup), `DOD_SIM_ZONE` (roster)
  / `DOD_SIM_THEME` (one theme) / `DOD_SIM_BUDGET` (def 6, standalone), `DOD_SIM_TALENTS`
  (force-learn ids), `DOD_SIM_ABILITIES` (append pending/pool abilities by name),
  `DOD_SIM_GRANT_ALL`, `DOD_SIM_ROTATE` (all twelve specs), `DOD_SIM_ROUTE`
  (greedy|default|cautious|elites — one walk since AN), `DOD_SIM_SHOPS`/`DOD_SIM_ITEMS`
  (economy policies, def on), `DOD_SIM_TIERS` (tiers of the one class tree the build wears, def 3
  — FX; `DOD_SIM_ROWS` still reads as rows/3, and `DOD_SIM_BUILDS` is RETIRED with the lanes and warns if set),
  `DOD_SIM_TROPHIES`, `DOD_SIM_RELICS`, `DOD_SIM_RUNES` (full|stats|off, def full),
  `DOD_SIM_RUNE_ECON=rich` / `DOD_SIM_RUNE_POWER=<mult>` (AD experiment arms, gated on
  Run.sim_run as every sim-family flag is since IV), `DOD_SIM_DIFFICULTY` (wanderer|warden|ruin = rungs 1-3 at x0.50 / x1.00 /
  x1.30, "standard" aliases warden; **DEFAULTS TO RUNG 1** — set warden for a baseline row),
  `DOD_SIM_DEBUG` (echo the combat log in sim mode — the hang discriminator).
  **A SIM-FAMILY FLAG IS READ BY A SIM ONLY (IV §2): a player's run with one exported plays the game it drafted.**
  `DOD_SIM_RUNES` and `DOD_SIM_GRANT_ALL` were read with no gate (DV32), and the sweep of every read found three more —
  `DOD_SIM_RELICS` replaced a player's relics at every fight, and the forced lineup and theme his warbands — so each is
  gated on the sim, or on a battle outside a run; `check_iv` §2 holds every environment read in the game's scripts, one
  row each, and reds on a new one nobody sorted.
  **AND A FLAG THAT CHANGES WHAT A RUN CONTAINS IS THE SIM's, UNLESS THE PLAYER CHOOSES THAT CONTENT SOMEWHERE ELSE TOO (IW §0.3, the designer's)**:
  a player chooses his party and his build, never his zones — the run draws them — so `DOD_ZONE_ROTATION` is read by a
  run sim only, beside the five. *Until JS a player's run took each pool's first zone and the flag randomized a sim's draw,
  the player's door owed the day a pool held two (`check_iv` §2's latent arm); JS §1 built it (JS's ruling 1), and since JX §1
  every run draws three different zones of the four, one a stage, and the flag's one arm left, `=0`, holds a sim to the order's
  first three.*
· ENV FLAGS, non-sim: `DOD_AUTOPLAY` (1 debug battle, echoes "[LOG]"; never exits on its own —
  timeout/kill it), `DOD_DEBUG` (above), `DOD_ENEMIES_OFF` (above), `DOD_READOUT` (IF §1: `0` turns the playtest readout off in the player's
  game; `1` turns it on in a harness, which then writes `user://readout_harness/` — the block *THE READOUT IS A READ*).
· RETIRED, and **the record lives in `sim.sh`'s header and master.html — the sim prints no
  retired line and `scripts/` names none of them**: `DOD_SIM_MAP`, `DOD_SIM_MINIBOSS`,
  `DOD_SIM_START_RUNE`, `DOD_SIM_SPEC_OPENING` (Batch AN, with their features).

## STANDING RULE — THE READOUT IS A READ, AND IT IS THE PLAYER'S (Batch IF §1, the designer's)
> **The playtest readout (`scripts/readout.gd`) appends one JSON line a fight to `user://readout/run-<date>-<time>.jsonl` —
> beside the save, never inside it — in the player's own game, and in no other process. It may not move a figure or spend
> a die.** The five rulings it exists for are read off the designer's play, and an instrument that changes the game it
> measures measures nothing (IE's engine chips: decoration that spent a die at every spawn and moved three gates).

- **EVERY HOOK IS A READ BEHIND `if _readout != null`.** `battle.gd` holds one `_readout` (null unless
  `Run.readout_wanted()`), and each hook is one call under its null test — no status, float, log line, `randf`, or field
  written on a unit or the run. The readout is a `RefCounted` that names no autoload (the run node is handed in) and keeps
  its run-long state in `Run.readout`, which `save_run` does not name. **A hook added later obeys the same shape**:
  `check_if` §1e sweeps the readout's source for anything that spends a die or writes the game and holds every
  `_readout.` line in `battle.gd` behind its null test.
- **ON BY DEFAULT IN THE PLAYER'S GAME, OFF IN EVERY HARNESS — THE SAVE PATH DECIDES** (`Readout.wanted`, FI's split):
  the player's process is the one whose save path is the player's. `DOD_READOUT=0` turns it off; `=1` turns it on in a
  harness, which writes `user://readout_harness/`, never the player's folder. A gate that turns it on removes its file.
- **THE PROOF IS A RUN, NOT AN ARGUMENT.** `check_if` §1b fights one seeded fight off, on and off again and compares the
  combat log, every unit's figures, the run, the save and the next die; IF's own pass condition played a seeded zone through
  the real map both ways (`docs/reports/IF.md` §1). **A change to the readout re-runs that comparison, at a fixed frame
  step** (`--fixed-fps`): unfixed, a read of the save in a fight's first frames races the save that fight writes in flight
  (GH), and two arms differ for the clock's sake, not the readout's.
- **A NEW FIGURE IS A NEW KEY ON THE LINE, AND THE LINE'S OWN KEYS ARE NOT REUSED** — the frame's node kind is `encounter`
  because `kind` names the line (IF lost it to a merge once).
- **IT SAYS WHEN A FIGHT IS NOT PLAY (IH §0.2: the designer's first file was read as play for ten minutes).** A debug
  action is named the moment it is taken (`Run.note_debug`, beside each of the two `debug_used` writes): on the header
  (`debug_used`, `debug`) when it came before the run's file existed, as a `debug` line of its own after, and on the
  `debug` list of every fight it touched — on the map since the last fight, in that fight, or a switch in force as it
  opened (a pre-granted kit, a summoned node, enemy attacks off, free travel). **A fight whose list is not empty prices
  nothing.**
- **A CONJUNCTION SAYS WHY IT ENDED** (`ended`, `ended_turn`): its clock, a cleanse, a consumer, its body dying — the
  reason each of the four doors a composition leaves a body by already logs (`BattleUnit.conj_end_cb`) — or the fight
  ending with it standing. Its `break` is what its ticks put on the meter, after the body's Constitution.
- **THE LINEAGE IS `spec`, AS `Run.awaken` WROTE IT** — "" for a hero awakened on his class's spine or a rule engine —
  with `lineage_name` beside it (the Devout's key is `inquisitor`) and each core rune's `core_kind` (lineage, spine,
  rule): a census by lineage misses a spine hero.

## STANDING REFERENCE — THE UNCAPPED-METER GOVERNOR TABLE (Batch BJ §3b)
The ratcheting accumulators are below, and each governor was VERIFIED AT ITS SITE when its row
was written. No meter is ungoverned. meter | what governs it | where the governor lives:
· **Overburn's field total** (burn turns, uncapped) | **REWRITTEN AT BATCH BS, NOT AMENDED —
  ITS OLD ENTRY ASSERTED THE ASYMMETRY AS THE GOVERNOR AND THAT CLAIM IS NOW FALSE.** BJ read:
  "the BONUS caps at +40 while the DRAIN never caps — the asymmetry IS the governor,
  over-lighting is how he loses". **THERE IS NO DRAIN.** The governor is now a **PLAIN FLAT
  CAP** and nothing lifts it: +2% a burn-turn to +40%, full stop. `_overburn_capped`,
  `_overburn_drain` and `_overburn_tick` are DELETED, so a meter that keeps climbing simply
  stops paying past 20 burn-turns and costs nothing to hold. **THIS WAS THE ONLY GOVERNOR IN THE
  TABLE THAT IS A CEILING RATHER THAN A COST UNTIL BATCH FT PUT THREE MORE BESIDE IT**, and that is deliberate — the cost was the fault
  BS removed | `_overburn_mult` (the ONE place the cap is decided), OVERBURN_STEP/CAP consts.
· **Loyalty** (per beast, no ceiling) | the beast's DEATH breaks the meter (the Steadfast Bond
  read keeps a share, though nothing has written it since FX); plus BOND_MITIGATION_MAX 0.75 clamps Savage Presence so an uncapped boon can
  never heal the hunter off enemy hits | `_on_beast_death` in battle.gd; the clamp const
  beside BOND_STEP; `_loyalty_cap` returns the LOYALTY_UNCAPPED sentinel (only `wild_rotation`
  could hand it a number, and nothing has written that field since FX deleted Wild Rotation with the trees). **THE ADDRESSES WERE STALE BY TEN
  THOUSAND LINES** — the table's
  CONTENT was right throughout, and
  a citation is a claim that rots the same way a number does. **THE CONVERSION IS BUILT AT EU AND
  THIS ROW DOES NOT MOVE FOR IT** — `BOND_CONVERT` 8 changes what a stack PAYS, never how many
  there are, so the governor is still the beast's death and nothing caps it
  (Wild Rotation, the one ceiling, went with the trees at FX). `_bond_convert` beside `BOND_STEP` is the one place the split is decided.
· **Focus** (uncapped; Spray caps 50) | the FIXED-100 CONVERSION: the first 100 points buy
  crit CHANCE (saturates at +50%), everything past buys MULTIPLIER only; the Heavy Bolts rune moves the
  split point down, floor 1 (Deep Focus did, until FX deleted the node) | FOCUS_CONVERT/FOCUS_STEP + focus_convert()/focus_crit_chance()/
  focus_crit_mult()/lethal_crit_mult() in unit.gd (THE ONE PLACE THE SPLIT IS DECIDED).
· **Resonance** (uncapped both ends; **TWO EARNED CARDS REMOVE STACKS — see below, and the old
  "nothing removes stacks" is CORRECTED rather than amended**) | the uncapped DAMAGE-TAKEN cost:
  RESONANCE_TAKEN_STEP 0.75%/curve-point on the same triangular curve T(N)=N(N+1)/2, and
  NOTHING may modify that step (deliberate — Conduit and Magi's Wrath name the damage curve
  only) | unit.gd (THE ONE PLACE THE CURVE IS DECIDED), read at battle.gd's
  strike-target block. **THE TWO SPENDERS, AND NEITHER IS IN HIS OPENING KIT — BOTH MUST BE
  EARNED: STABILIZE** (boss pool, since AT) vents everything above a floor of 2 for Mana and a
  ward, and **ARCANE BOLT** (draft pool, Batch BT) pays 15% of Attack a stack and then HALVES what
  he holds. **THE SHAPES ARE DELIBERATELY DIFFERENT AND MUST STAY SO**: a vent-to-floor is a way
  OUT of the escalation, a halving is a change of SLOPE — the curve keeps compounding from where it
  lands. Two spenders with one shape would be one card with two prices (BI's rule, other door).
  **NEITHER IS A CONTRADICTION TO BE "FIXED"**: AT's "nothing removes it" described the PASSIVE
  (no decay, no cap, no reset), and an earned spender is the exception a player buys. No test ever
  asserted the absolute — checked across every suite at BT, not assumed.
· **Ruin** (uncapped, never clears but under the Open Wound rune, which decays it a stack a turn, detonates every 10th stack, or once a Reckoning primes it (KZ) — the Deepening Hex rune takes the step to
  `RUIN_FLOOR`; the Avatar of Ruin's 5 is a read nothing has written since FX, corrected at HS §1) | the
  LIFESTEAL caps at RUIN_LEECH_CAP = 0.40 of the damage dealt, whatever the stacks and
  whatever the talents (Soul Glut's read included, though nothing has written it since FX); the amplification is ALLOWED to run |
  battle.gd (const), applied at the strike-loop leech block.
· **mana_spent** (Channel, uncapped) | **a FLAT CAP on the READ, not on the ledger** —
  `channel_steps()` is `mini(mana_spent / CHANNEL_MANA_PER_STEP, CHANNEL_MAX_STEPS)`, so the
  counter goes on climbing and stops paying at the cap; **and since FU §2 a CAST books at least
  `CHANNEL_CAST_FLOOR`**, so a free cast builds. **THE BAR GOVERNS A SHORT FIGHT AND THE CAP A LONG
  ONE**: Mana starts at
  100 and caps at 100, but a Mage regenerates **22** a turn, not 12 — Evocation, the Mage class
  passive, is on every Mage — and the floor adds at most its own value a cast, so the ledger can
  outrun the cap within a normal fight's length. How often it does is measured, not argued, in
  `docs/reports/FU.md` §2 | `channel_steps()`/`channel_bonus()` in `unit.gd` (THE ONE PLACE THE
  SPLIT IS DECIDED); the ledger is written at `note_resource_spent`, the one net-off-the-bar door
  CZ §1 already books Rage through.
· **momentum** (the Warrior spine — the Rune of the Vanguard's engine since GK) | **CAPPED IN THE FIELD**, not on the read: `note_momentum_turn`
  clamps at `MOMENTUM_MAX_STEPS`, so this is the one of the three that never accumulates past its
  ceiling. **AND IT IS RATE-LIMITED BEFORE IT IS CAPPED** — at most one EXCHANGE a turn, a step on
  every `MOMENTUM_EXCHANGES_PER_STEP`-th (FV §2), and an exchange only for a turn carrying BOTH
  halves: he dealt, and the fight reached him — health lost, or a blow met (FV §1) |
  `note_momentum_turn()` and `note_blow_met()` in `unit.gd`; the one blow-met call is in
  `_resolve`'s strike loop.
· **sanctity_events** (the Cleric spine — the Rune of the Hierophant's engine since GK; uncapped, static,
  battle-scoped) | **a FLAT CAP on the READ**
  (`sanctity_steps()` is `mini(events / SANCTITY_PER_STEP, SANCTITY_MAX_STEPS)`, the constants
  named rather than copied here) **plus a DEDUPE that is the real governor**: ONE EVENT PER (TURN,
  BODY, STATUS), so churning one status on one body is worth one however many times it is done.
  **THE BATTLE RESET IS THE SECOND GOVERNOR and it is faith_peak's** —
  `BattleUnit.reset_sanctity()` is called from `battle._ready()` above `_spawn_units`, because a
  STATIC ledger without one opens the second battle in a process on the first one's tally |
  `note_status_event()`/`sanctity_steps()` in `unit.gd`.
· **faith_peak** (falls in battle only on a Jubilee cast) | the BATTLE RESET: `_reset_faith_meters()` zeroes
  count and peak together at battle start, before the opening oath; one ratchet site in
  `_gain_faith` | battle.gd.

## STANDING REFERENCE — THE COMPUTED BLOCK: ONE BUILDER FOR EVERY STATIC SURFACE, AND THE THIRD COPY THAT STAYS (Batch CK §1, IH §5)
**`Classes.computed_block(ab, attack, resource)` IS THE ONLY BUILDER OF AN ABILITY'S NUMBERS FOR
A STATIC SURFACE, AND EVERY STATIC SURFACE SHARES IT.** It emits damage (with school, Break damage and hit
count), heal, cost, cooldown, initiative and **Perfect** — and, since KV, the recipe of each conjunction the card feeds. Its callers:
- **The DRAFT CARD** (`map_screen._pk_ability_row`; since LJ §1 a card shows the block's cost and cooldown and the picks
  screen's detail box the whole of it, on hover) — passes `attack = 0`, so it prints the
  ability's **scaling percentage** ("Damage: 35% of Attack (Frost)   BD: 10").
- **The ABILITY HOVER** (`Run.ability_hover` — the hero sheet's chip tooltip until IH §3, moved at IH §5 with
  the sheet's live prologue, `Run.hero_live_config`; the map's Kit panel rows and the kit preview read it) — passes
  the hero's live Attack, so it prints the **real range**, and keeps its own `Scaling: N% of Attack` line OUTSIDE the
  block (on the draft card that line and the block's damage line would be the same figure twice). **One hover for
  every static surface that lists a hero's cards: a second copy is how a figure rots in one place and not the
  other** (`check_ih` §5 reads the Kit panel's and the preview's string for string).
- **An offered upgrade's figures** (`Run.upgrade_preview`, old → new) read the same block.
**A LATER BATCH CHANGING THE BLOCK CHANGES EVERY SURFACE. That shared path is the point.**
- **THE DRAFT CARD IS AN ARITHMETIC-ALLOWED SURFACE AND THE BENCH STEP IN THE SAME FILE IS NOT.**
  `map_screen._pick_button` (the bench step's choices) renders `description` alone BY DESIGN — it is read in the same
  breath as a fight, so the standard's mid-combat tier binds it; the rune cache's offer, on the hero's own draft screen
  since IB §2, renders a rune's text alone the same way. **`map_screen.gd` renders both tiers. Do not "make them
  consistent".** *The zone boss's and the mini-boss's offers were the picker's until ID §1 retired the pick overlay: the
  boss's cards draw through the draft card's builder now — a draft and a boss's card are one kind of thing (ID §0.5), so
  they read one way — and an offered upgrade shows its sentence and the figures it moves on its card, old → new
  (`Run.upgrade_preview`, off this block's builder).*
- **THE THIRD COPY IS `battle._ability_tooltip` AND IT IS DELIBERATELY NOT FOLDED IN.** It reads a
  live `BattleUnit`: Surge, Empower and the Resonance curve multiply its damage and it prints
  "(ready in N)" off that unit's cooldown clock. It is a mid-combat tooltip with live state in it,
  not a static card, and merging it would move numbers inside a fight. **Since HZ §1a its damage line
  is `battle._damage_line`, lifted out unchanged so the enemy's telegraph quotes the same line** — one
  copy, two readers, still not the block.
- **OWED: THE LIVE-ATTACK PROLOGUE IS WRITTEN TWICE.** The sheet's copy is `Run.hero_live_config`
  since IH §5 — moved unchanged out of `party_screen._draw_detail`, so the map screen reads it (the Kit
  panel's hover, the kit preview) without a third copy — and the battle spawn builds a hero's live
  Attack with its own sixty-line sequence (hero_config, kit overrides, passive, spec stats, tree, runes,
  upgrades, node scaling). **Folding the spawn into the one helper is its own batch**: the hero
  sheet's agreement with the battle spawn is load-bearing. **The draft card gets a real damage range by
  changing ONE ARGUMENT** — `Classes.computed_block(ab, <live attack>, res_name)`, the attack off
  `Run.hero_live_config` — and nothing else moves.
- **LAYOUT, MEASURED AT CK AND NOT PAPERED OVER.** The draft column's content went from
  313–389px to **557–671px** against a **388px** scroll viewport (+225 to +282px, 12–14 block
  lines over three cards) — and **three of the four columns were already at or over that viewport
  before CK**. Nothing is clipped: it is a `ScrollContainer` with horizontal scrolling disabled
  and autowrap on. **The cost at CK was that the column ran ~1.5 viewports where it had run ~1**, so a
  player saw about two cards at a time on the screen built for comparing three. *LJ §1 fixed the layout: no draft column stands; a card shows the block's cost
  and cooldown, and the picks screen's detail box shows the block whole on hover, with nothing that scrolls.* **The font was
  NOT shrunk and the block was NOT truncated** — if this is to be fixed, fix the layout.
- CJ's 44-character ceiling is a rule for *description* lines and
  never bound `perfect_text`, which carries no authored breaks and autowraps correctly.

## STANDING RULE — A TALENT MAY NOT GRANT AN ABILITY, NOR DEPEND ON ONE THE HERO IS NOT GUARANTEED (Batch DO, status half at DP)

> **SUPERSEDED IN ITS PERMITTED LIST AT FX, BY THE DESIGNER'S LINE: A TALENT MAY NOT TOUCH A RUNE,
> AN ABILITY, A PASSIVE OR AN ENGINE.** Of what DO permitted, the STAT and the RESOURCE survive;
> the spec's PASSIVE, its PROTECTED CORE and the cross-row conditional do not. **The protected-core
> ruling below — "worth 83 nodes", "DO NOT RE-OPEN" — is overturned by that line, and it went with
> the twelve trees whose 83 nodes it priced.** The no-grant half and the status half STAND, and the
> one tree obeys both: every node is a stat payload, none grants, none carries a condition.
> **Read *the spec* in both halves, and in the RESOURCE that survives, as every class that can buy
> the node** — a talent belongs to no spec since FX (the relic/talent block above, GE §2), so the
> resource survives only as FX's every-currency rule, and a node may read a status only if every
> hero who wears it has a guaranteed way to apply it. The text below is kept as the record of what
> was ruled, not as a rule that binds.

> **A talent may not grant an ability, and may not depend on an ability or status the hero is not
> guaranteed to have.** Talents are chosen before the run knowing nothing; abilities come from the
> draft, runes sharpen them.
> **A talent modifying the spec's PROTECTED CORE is guaranteed and permitted.**

**THE LAST SENTENCE IS THE RULING AND IT IS WORTH 83 NODES.** The charter as first written said two
different things — one clause permitting a node to be general only as a STAT or the spec's own
resource and passive, another saying a node modifying a CORE KIT ability is guaranteed. **THE
SECOND READING STANDS: the hero owns its core kit in EVERY run, so modifying it is not a bet.**
**DO NOT RE-OPEN THIS AS AN OPEN QUESTION** — `docs/talent-audit.html` §8 records it as settled.

· **WHAT IS PERMITTED, IN FULL:** a STAT; the spec's own PASSIVE; the spec's own RESOURCE; the
  spec's PROTECTED CORE (`Classes.protected_names` plus `core_enablers`); and **another node in
  the same tree** — a cross-row conditional bets on a node the player CHOOSES, not on a card they
  are DEALT.
· **WHAT IS FORBIDDEN:** granting an ability at all, and naming any ability from a draft pool, a
  spec pool or another spec — **including as a bonus clause on a node that works without it.** A
  bonus clause on a drawn card is still a bet.
· **RUNES MAY STILL GRANT.** A rune is BOUGHT with knowledge of the run in front of you, which is
  the whole distinction. **`Talents.apply_payload`'s two grant branches and `_collided` are
  therefore NOT dead and must not be deleted** even though no talent reaches them.
· **CUTTING A CLAUSE MEANS CUTTING ITS PAYLOAD TERM.** A node whose text loses a clause while its
  code keeps paying it is the defect this project has found five times — cut the field and the
  read site together, and assert the field absent from the whole of `scripts/`.
· **A RE-AUTHORED CELL KEEPS ITS ID, ITS LANE AND ITS ROW.** `Talents.cells_spent` prices each
  owned cell off the row it CURRENTLY sits in, so **a node that MOVES row mis-prices a saved
  allocation** — measured at a full ledger of −2 available points, with nothing to refuse it, clamp
  it or log it. Moving a cell owes a save migration; not moving one owes nothing.
· **THE GATE ASSERTS THE PROPERTY AND PRINTS THE COUNT, NEVER THE REVERSE.** A gate that asserted
  a NUMBER here cost a second thirty-five-minute frozen run on its own first battery.
· **NAME A RE-AUTHORED NODE SO IT CANNOT BE CONFUSED WITH THE CARD IT REPLACED.** A talent tree is
  a namespace and the matcher resolves same-tree names first — but a node named after a live draft
  card is a trap in a new place.
· **WHAT THE MOVE COSTS, RECORDED RATHER THAN HIDDEN: nine abilities lost their upgraded
  variant.** An `upgrade` arm fires only where a node's grant COLLIDES with an earned copy, and no
  node grants — so those fields are read-only-zero now. **The fields and their read sites are LEFT
  STANDING**: each reads a base beside it, deleting a branch is deleting a mechanic, and two are
  already in `runes.gd`'s coercion list against the day a rune writes them.

### THE STATUS HALF, ADDED AT DP — AND IT IS THE SAME RULE, NOT A SECOND ONE

> **A talent may not read a status the spec has no guaranteed way to apply.**
> The ability rule and the status rule are the same rule — `sm_precision` named no ability and
> was still a bet, and the ability-matching instrument could not see it.
>
> *Since FX, read* the spec *as every class that can buy the node (the note at the head of this
> block, GE §2).*

**A GUARANTEE IS WHAT EVERY HERO OF THE CLASS HOLDS WHATEVER ENGINE HE HOLDS OR DROPS — HIS CLASS BASIC
AND HIS CLASS KIT, LESS THE PET A DISMISSER LOSES (HJ, which re-keyed `check_do`'s table by class).** A
protected core is drafted since GS §1, an engine is a rune a hero can drop to nothing (GK), and the twelve
trees' nodes are deleted (FX), so none of the three is a guarantee, and the lineage-keyed table credited all
three. **A status a node of the one tree reads must be laid by every class's kit, or it is a bet for the
classes whose kits do not lay it**; `check_do` §4 asserts every row names a card every hero of the class
holds, and `check_gn` §1–§2 cast every kit card and assert what it lays.

**A RULING CAN CREATE A DEFECT WITHOUT ANYONE MAKING A MISTAKE.** Moving the only two appliers of a
status into the draft turned four tree-internal dependencies — which the charter explicitly permits
— into bets, in the same batch that wrote the charter.

· **AN INSTRUMENT THAT MATCHES ABILITY NAMES CANNOT SEE THIS CLASS OF BET AT ALL.** A node can
  name no ability whatsoever and still bet on the draw, because a STATUS has appliers and the node
  reads the status rather than the card. Sweep every node's rendered text against every status
  form and assert the PROPERTY.
· **THE RATCHET IS ASYMMETRIC.** A pair NOT in `check_dp.KNOWN_PAIRS` is an **error** — it is a
  new bet. A known pair that has GONE is a **notice** — that is a repair, and **a gate that reds on
  a repair teaches the next batch to leave the defect alone.**
· **A TEXT SWEEP CANNOT TELL A NODE READING A STATUS FROM ONE APPLYING IT**, nor an enemy's debuff
  landing on the HERO from a hero's landing on an enemy. **Every tolerated pair carries which of
  those it is**, so the next batch reads why rather than re-deriving it.
· **RE-POINTING A LANE ONTO ONE QUANTITY FLATTENS IT.** Four cells all reading one number are one
  idea repeated four times; re-point them onto four DIFFERENT quantities and assert the four are
  distinct.
· **BEFORE RE-POINTING A NODE OFF A FIELD, CHECK WHETHER A RUNE WRITES IT.** A fresh field name
  leaves that rune's clauses paying nothing, in silence — the exact dud the rune schema exists to
  prevent. **Keep the field and re-point its MEANING.** `check_dp` §4 asserts the general property:
  **every stat field any rune writes has a live read site in `scripts/`.** **BATCH EM OPENED THE
  SAME DOOR FROM THE OTHER SIDE** — a rune re-keyed off a node's field goes dead in the GUARD
  rather than in the arithmetic — and the rule for that is its own standing section below.
· **A CONSTANT QUOTED AT MORE THAN ONE SITE MOVES IN A FUNCTION, NEVER AT THE SITES**, and a gate
  asserts no caller quotes it directly, so a new site cannot be added that a node silently fails to
  reach.
· **A CONTAGION THAT MARKS THROUGH THE FUNCTION THAT MARKS IT NEEDS A RE-ENTRY GUARD.** An effect
  that always lands on one known bearer breaks its own recursion BY IDENTITY; one that lands on a
  RANDOM target has no such property and needs an explicit bound.
· **A RUNE GRANT RESOLVES THROUGH `Classes.pending_talent_ability`, NOT THROUGH THE DRAFT
  RESOLVER.** Moving a card NAME into a draft pool while its `grant_ability` DEFINITION stays put
  is the only reason granting runes still work — **had a definition moved with its name, its rune
  would grant nothing, silently.** Assert every rune grant still resolves.
· **A RUNE THAT DUPLICATES A DRAFT CARD'S GRANT IS NOT A DEAD RUNE.** Holding both collides,
  `_collided` finds no authored `upgrade` arm, so the rune owes its generic and `Run.apply_upgrades`
  turns it into an upgrade on the very card it would have granted. **A "Grants …" desc is wrong
  whenever the card was drafted**, and the honest wording already exists on one of them.


## STANDING DESIGN RULE — A SPREAD THAT **MOVES** A THRESHOLD METER IS PERPETUAL MOTION; ONE THAT **ADDS** TO IT IS NOT (Batch FC §2)

> **An effect that takes stacks off one bearer and puts them on another CONSERVES the pile, so the
> same stacks cross the threshold again and again and the board feeds itself with no further input.
> An effect that GRANTS new stacks is paid for by whatever granted them. Before shipping a spread,
> ask which of the two it is — and if it moves, bound the CHAIN, not the amount.**

**IT IS WRITTEN BESIDE THE RE-ENTRY-GUARD BULLET ABOVE BECAUSE IT IS THE CASE THAT BULLET DOES NOT
COVER, AND EVERY GUARD THAT BULLET NAMES WOULD HAVE READ CLEAN.** The Shared Ruin sends
half a detonating mark to the enemy carrying the most Ruin. There is no recursion — the jump goes
through `_gain_ruin`, which only ARMS a primer, and a primed mark detonates at its bearer's own turn
start — so nothing re-enters, an identity guard has nothing to break, and the target is
DETERMINISTIC rather than random. **The loop is not inside a call. It is across turns, and it comes
from conservation.**

- **MEASURED BEFORE IT WAS BOUNDED, AND THE FIGURE IS THE ARGUMENT.** Two enemies seeded once and
  then *never marked again*: **80 detonations over 40 rounds** with the rune, against **2** without.
  The pair reached a steady state — one body permanently primed, the other holding the remainder —
  and paid 90% of the Occultist's Attack plus a full-party heal, twice a round, forever, while the
  Occultist did nothing at all. **It is not a hang** (the turn-start check fires once per bearer per
  turn), which is precisely why no watchdog and no parse gate could ever have seen it.
- **THE TELL IS A CONSERVED TOTAL WITH A RISING EVENT COUNT.** Total Ruin was 40 before and 40
  after, in both arms. A meter that is neither growing nor shrinking while its payoff fires eighty
  times is the signature, and an instrument watching the METER reads flat.
- **THE BOUND IS A RULE, NEVER AN AMOUNT.** A mark the Occultist primed HIMSELF jumps; a mark a
  JUMP primed detonates in full and stops. Chain length is exactly two, by construction, and there
  is no number in it for a later batch to re-tune.
- **AND THE FLAG IS SET ONLY WHERE THE JUMP DID THE ARMING.** A receiver the jump merely DEEPENED
  keeps its own next detonation whole. Flagging every receiver would silently withhold the rune
  from a mark the player went on to build by hand — a cost that is invisible from the code and
  from every static check.

## STANDING RULE — A DIFFICULTY RUNG SCALES WHAT A MISTAKE COSTS, NEVER WHETHER THE QUESTION IS ASKED (Batch EO §2)

> **The rung is allowed to change enemy DAMAGE. It is not allowed to change enemy HEALTH, ability
> sets, intents, statuses, Break thresholds or encounter counts.**

**HEALTH IS NOT FORGIVENESS — IT IS THE FIGHT'S LENGTH, AND LENGTH IS WHAT LETS AN ENEMY ASK ITS
QUESTION.** The starter rung's ×0.50 used to apply to `max_hp` and `attack` together, and the
half that hit health is what made the rung boring: enemy `stability` is a flat 100 at every rung
and `ab.pressure` is flat too, so the Break gate needs the SAME number of hero turns at rung 1 as
at rung 3 — and the enemy died before the heroes got there. The same half took the 2.5–4.0 delay
telegraphs, the statuses worth cleansing and the turn of pressure an item is for. **MEASURE THIS ON ROUNDS, NOT ON COMPLETION** — a completion figure at n=30 carries a
±12-point band and the run harness prints that warning itself. A rung that forgives on damage still forgives a wrong answer; a rung that forgives on
health never poses the question.

· **THE TWO PATHS ARE `Run.zone_base_mult` (ATTACK) AND `Run.zone_base_mult_hp` (HEALTH), AND THE
  ONLY THING THEY DISAGREE ABOUT IS THE RUNG.** Both multiply the same `_zone_ladder(slot)`; the
  health path wraps the rung in `maxf(difficulty_mult(), 1.0)`. **The floor is what confines the
  change to rung 1** — rung 2's ×1.00 and rung 3's ×1.30 come back untouched, proved bit-identical
  rather than argued. A future rung BELOW 1.0 gets the same treatment for free; a rung above it is
  unaffected by construction.
· **THE END BOSS IS THE ONE ENCOUNTER THE DAMAGE DISCOUNT DOES NOT REACH (GJ, ruled).** Its spawn
  takes the health path's floor for Attack too; the BM reference block records it and why.
· **THE LADDER CARRIES EXACTLY FIVE FIELDS WITH A CONSEQUENCE**, and a sixth added without a
  reader is a field that lies: `rung` (the meta gate and the enemy-ability filter), `mult`,
  `safe_band` and `gamble_band` (the bargain's two bands — one field, the floor, did both jobs
  until IM §1) and `fixed_modifier` (rung 3's unduckable nodes). **A field that does two jobs
  saturates where one of them runs out of table, and a fallback then turns the setting into its
  opposite**: the floor at Ruin stood at the table's top, both gambles fell back to the whole table,
  and the hardest rung was the mildest (IL §2, IM §1). **No band falls back; every band is
  non-empty over `MODIFIERS` by construction, and `check_im` §1 holds it.**
  **Nothing else in the game reads the difficulty** — encounter counts, elite and boss
  composition, gold and the relic ladder are rung-independent, and `Run.difficulty` outside that
  block is display and save only.
· **THE ONE PLACE A RUNG MAY CHANGE MECHANICS IS AN ABILITY TAGGED `"rung": N` IN
  `data/enemies.json`, AND IT IS AN ADDITION ABOVE RUNG 1 RATHER THAN A REMOVAL BELOW IT.**
  `Enemies.config` defaults an untagged ability to rung 1, so the starter rung is the BASELINE
  kit and higher rungs add to it. There are exactly two such tags in the game, both on the end
  boss. **A tag that took an ability AWAY from rung 1 would break this rule**; one that gives a
  higher rung a new mechanic is what the ladder is for.
· **THE VERIFICATION IS A LIVE UNTALENTED MEASUREMENT AND NOTHING ELSE WILL DO.** `DOD_SIM_ROWS=0`
  with `--run 30` a rung. **A rung that scales a number nothing reads passes every static check
  there is** — that is exactly what a health-only change would have done to a completion sweep run
  at `rows=9`, where all three rungs already read 80–100%.

## STANDING RULE — A RUNG MAY ONLY SCALE A SYSTEM EVERY SPEC CAN PARTICIPATE IN (Batch EP §2, ruled by the designer)

> **A rung-wide multiplier on a system whose participation is UNEVEN is not a difficulty lever.
> It is a spec gate wearing one.**

**RULED AT EP: making the Break gate rung-aware is REJECTED, on its own measurement.** Raising
enemy `stability` with the rung is small, one-line, and shaped exactly like `zone_base_mult_hp` —
which is precisely why it is tempting. **But pressure is not evenly distributed across the twelve
specs**, measured at EP over the draft pools of the day: Sharpshooter **6** pressure-bearing cards, Arcanist 5,
Berserker / Swordmaster / Pyromancer / Occultist 4, Beastmaster 2, **Holy 1 (mean 6.0) and the
DEVOUT 0**. Only **76 of the 227-ability corpus** carried any pressure at all.

· **THE SPEC THAT WOULD BE LOCKED OUT IS THE ONE LEAST ABLE TO ROUTE AROUND IT.** The Devout
  (`SPEC_INFO["inquisitor"]`, archetype *Warder*) is the party's defensive anchor, built on Faith
  and absorbs, and at EP it held **zero** pressure-bearing draft cards. A rung that costs more Break
  would price a rung against a spec that cannot pay in that currency at all.
· **THE ID IS `inquisitor` AND THE NAME IS `Devout`; `mystic` IS THE `Survivalist`.** Two of the
  twelve display under a different word than their id, and a table printed by id reads as a
  different spec to whoever reads names. **Print the display name beside the id in any
  spec-by-spec figure a designer will rule on.**
· **THE TEST GENERALISES BEYOND BREAK.** Before scaling any system with the rung, count how many
  specs can participate in it. A lever every spec meets (damage taken) is a difficulty lever; a
  lever six specs meet is a gate.

## STANDING DESIGN RULE — A RUNE'S COST MAY BE BOUGHT BACK, AND PAYING FOR THAT IS THE DECISION (Batch EP §4, ruled by the designer; relabelled at ES §3)

> **A talent node that refunds a costed rune's downside is not a bug in the rune. The point,
> the lane and the row it costs ARE the trade.**

**BATCH ES §3 RETIRED THE WORD, NOT THE RULE.** This rule was written about "a Scarred rune", and
there is no Scarred label any more — the flag, the prefix and the colour are gone and every cost
clause is byte-unchanged. **The rule is about a rune that CHARGES for its upside**, which is what
`Runes.is_cost` recognises, and it reads exactly as it did.

**RULED AT EP: the Rune of the Bared Guard was KEPT, and the 80% refund ACCEPTED** — ET §1 has since
retired the rune and FX deleted the node with the twelve trees, so the case is the record of why the
rule exists. The rune's `rune_seasoned_def_bonus` −0.15 exactly cancelled Defensive Stance's 0.85
mitigation, and `sm_def_stance` — **Defensive Stance, lane Poise, row 1** — wrote 0.12 back into the
same subtraction, leaving 0.88 against a vanilla 0.85, inside the three rows a single rung-1 clear opened.
**The designer's ruling: paying a point and a lane to soften a costed rune is a decision, which is
what the cost is for.**

· **THE TWO REPAIRS THAT WERE REFUSED, NAMED SO THEY ARE NOT RE-PROPOSED**: making the rune's term
  un-refundable, and moving `sm_def_stance` deeper into the tree. Both were considered and both
  were rejected in favour of accepting the interaction.
· **ES §3 RE-DERIVED EP's 17 COSTED RUNES AND IT IS A DIFFERENT 17 FROM THE FLAG'S.** The count is the same and
  the SET is not. **`exsanguination` carried the flag and has no payload cost term at all** — its
  promise (veins open at 85) and its price (the bleedout tears 15% of max health instead of 20%)
  are two behaviours of ONE field at ONE read site, so nothing can sweep for it; it is named in
  `test_runes.COST_WITHOUT_A_TERM` and in `check_es` §3 rather than suppressed. **And `anchor`
  carries a real −10 Speed and never carried the flag**, because the old schema forbade a "scarred
  common" and it was the one common in the file — **a rarity rule was hiding a cost.**

## STANDING RULE — THE OFFERABLE RUNE POOL IS RETIRED, AND A RETIREMENT IS DECLARED PER ENTRY (Batch ET §1, ruled by the designer; the pool is REFILLED at EZ and the retirement stands)

> **The 65 entries ET retired are still retired and are still unreachable. A retired entry is
> KEPT and SAID to be kept: it keeps its name, price, payload and desc, it still resolves, and it
> carries a string naming WHAT IS LOST.**
>
> **BATCH EZ ENDED THE EMPTINESS AND NOT THE RULING.** Live runes are authored beside the retired
> ones, so the file holds both. **Everything below is about the 65 and is
> unchanged.** What is no longer true is only that the WHOLE FILE is retired — which was never
> the ruling, and `check_et` §1 asserts the sixty-five by their own count now rather than by the
> file's, so a new live rune needs no line there and an UNDONE retirement still turns it red.

**THE REASONING, RECORDED WITH THE RULING SO IT IS NEVER RECONSTRUCTED WRONGLY.** The pool was
authored to the one-rune-per-talent-lane rule, which was replaced; keyed to talent counters, which
were rebuilt at DO and DP; and re-keyed onto rune-owned fields at EM. **What survived all of that
was the magnitudes, and the magnitudes were never the interesting part.** ET's expectation was
that a pool authored to the charter of the day — threshold-gated, reading archetype tags on the
holder's DRAFTED cards — would be better than 53 patched ones; FN has since retired the threshold.

· **AND `eligible_ids` IS NOT REACHED BY EVERY OFFER — ONLY BY EVERY *ROLL* (Batch FD §1).**
  The elite cache and the bargain roll at the DROP and store the triple on the member, so the
  offer the player answers is a REPLAY of a roll that may predate a retirement by whole batches.
  ET §2's five-door drive read clean the whole time and the designer was looking at the opposite.
  **`Run.rune_choice` is the resolution door and it re-asks**; `Runes.is_retired` had ZERO callers
  in the game before FD. **When a rule is enforced at one door, check whether every offer goes
  through it or only every roll.**
· **A RETIREMENT WITH NO STRING IS A DELETION NOBODY WROTE DOWN.** `eligible_ids` reads the
  `retired` key and nothing else, so a bare `"retired": "yes"` would empty the pool exactly as
  effectively and record nothing. **The string is the only place the loss lives**, and it is what a
  future author reads before re-covering that ground. `check_et` §1 asserts every entry carries one
  naming its batch and its loss.
· **THE TWO VINTAGES ARE ONE DECISION.** EO §3 retired twelve, ET §1 the other fifty-three, and
  EO's twelve keep their existing strings unrewritten. A reader meeting a uniformly empty pool must
  not mistake the two passes for two decisions.
· **RETIRED IS NOT DELETED, AND KEPT CONTENT THAT NOTHING DRIVES IS CONTENT THAT ROTS.**
  `test_rune_battle` walks `Runes.ids()` rather than the offer pool and still reads **97 / 0**,
  retired entries included. **Do not "simplify" a suite onto
  `eligible_ids` to get a green file**; that is the silent repair, it is the smaller diff, and EO's
  own comment in that suite names it.
· **THE READ SITES ARE THE TRAP THIS SETS FOR THE NEXT BATCH.** **Most of the stat fields the
  retired pool writes have no writer in the project but a retired rune**, so their
  branches in `battle.gd` can no longer fire — and a branch that cannot fire is indistinguishable
  from dead code to every instrument here. **Deleting one is deleting a mechanic the pool is meant
  to come back to.** `check_et` §5 pins the population as an asymmetric ratchet: it may grow, and it
  may not shrink without a line changing there.
· **AN ASSERTION THAT THE POOL IS NON-EMPTY IS NOW A STATEMENT OF THIS RULING, NOT AN ALARM.**
  Three of them existed and all three were made TWO-ARMED rather than deleted — `test_runes`
  `_rich_grant` and `_start_rune_pool`, and `check_es` §2, which has since been re-pointed onto the
  retirement itself (the scope rule below). **The two in `test_runes` came back on their own once
  runes were authored again.** A one-armed repair reads green on the day the whole file stops rolling.
· **AND ONE MEASUREMENT WENT DORMANT, SAID SO, AND THEN DID NOT WAKE — WHICH IS THE HALF WORTH
  KEEPING (repaired at Batch FG §3).** `check_es` §1 measures that the offer is flat across zone
  slots; with the pool empty it was 100% at every slot BY CONSTRUCTION, the arm could not fail, and
  it printed DORMANT rather than passing quietly, on the rule that **a vacuous check prints exactly
  like a clean one**. **IT PROMISED TO WAKE WITH THE FIRST AUTHORED RUNE AND EZ AUTHORED
  TWENTY-ONE, AND IT WENT ON PRINTING DORMANT FOR FOUR MORE BATCHES** — because its sample member
  was a **Berserker**, one of the eight specs with no authored rune, so `eligible_ids` returned
  nothing and the reading was 100% for a second reason nobody had written down. **THE GATE WAS NOT
  WRONG AND ITS SAMPLE WAS.** Two things came out of the repair and both generalise: **a sample is
  part of an assertion's territory**, and **a vacuity that is only PRINTED is a vacuity nothing can
  go red on** — the arm asserts its own non-vacuity now (the sample spec must have an authored
  rune, and the sample must draw more than one distinct rune) instead of announcing it in a `print`.

## STANDING RULE — RUNE CONTENT IS WRITTEN WITH THE DESIGNER, ONE RUNE AT A TIME (Batch ES, ruled by the designer)

> **A batch may build machinery, re-scope, retire or repair. It never authors a rune, never
> re-authors one, never retunes one, and never presents rune content as options.**

Rune content is written in conversation, one rune at a time. **A batch that finds itself listing
three candidate clauses for the designer to pick from has already broken this rule** — the
listing is the authoring. What a batch owes instead is the measurement the decision needs and the
machinery the decision will land on.

· **THE TEST IS WHETHER A MAGNITUDE MOVED.** ES removed rarity, the Scarred label and the offer
  odds and moved **not one authored magnitude**: every `payload`, `price` and `desc` in
  `data/runes.json` is byte-unchanged. The one number it moved is the GENERATED stat family's,
  and only because the ×1/×2/×3 ladder was literally a rarity field.
· **THE WORDS WERE REWRITTEN ONCE, ON THE DESIGNER's ASK (Batch LH, 10 December 2026).** The designer
  asked for *"the same cleanup for runes and engines"* that LG gave the cards, so LH reworded 58 rune
  texts and 20 engine texts to say what the code does, to the text standard. By this block's own test
  nothing moved: every `payload`, `price` and name is byte-unchanged (the `desc` the ask moved is the
  only field that changed), and every figure and token in every text is kept, one existing token
  added where the review asked for a figure the code already holds. The grant was for that rewording; a new rune, a new rule or a new figure is
  still written with the designer, one rune at a time, and LH's wording calls are the designer's to
  reverse (LH's report, its RULINGS OWED).

## STANDING RULE — THERE ARE NO RUNE RARITY TIERS, AND AN OFFER IS FLAT ACROSS THE RUN (Batch ES §1, ruled by the designer)

> **Rarity is removed entirely. No tiers, no rarity odds, no zone progression in rune quality.
> A batch proposing a quality grade is proposing to overturn a ruling.**

**WHAT RARITY DID, AND WHERE EACH HALF WENT.** It *meant kind* — an authoring convention, never a
behaviour, and every rune goes on doing exactly what it did. It *drove the offer odds* — 60/30/10
at zone 1 deepening to 25/45/30 by zone 3, **the only thing that made a late offer differ from an
early one**, and measured on the live pool that put **half of every zone-1 offer** into the
generated stat family against a fifth of every zone-3 offer; **it is FLAT at every slot now** —
`check_es` §1 measures it at three zone slots every battery, and the generated family has been out
of every offer path since FM §1. It *set the price* for the generated family; authored
runes have always carried their own.

· **PRICE WAS THE OPEN QUESTION THIS RULING LEFT BEHIND, AND EZ §0 ANSWERED IT** — the price rule, the retired
  runes' prices and `TEMPLATE_PRICE` are the block *A RUNE IS 150g, FLAT*, further down this same file.
· **`Runes.is_cost` NEVER READ RARITY AND IS UNAFFECTED**, which is worth writing down because
  three reports in a row called `DOD_SIM_RUNE_POWER` "the sim's rarity lever". It is a POWER
  lever; `is_cost` reads a field name and a sign.
· **THE ZONE SLOT IS STILL IN `Runes.generate`'s SIGNATURE AND IS DELIBERATELY UNREAD** —
  `_zone_slot`, asserted by `check_es` §1. It is the hook a later batch would want if a zone is
  ever allowed to change an offer again, and a parameter nothing reads cannot break the ruling.

## STANDING RULE — A RUNE IS SCOPED TO ITS CLASS, AND THREE GATES DECIDE WHAT A HERO CAN USE (Batch HC §1/§2, ruled by the designer; ES §2's spec half SUPERSEDED)

> **Every rune declares `class:<key>` — there is no spec scope — and reaches every hero of its class. What narrows it to
> the hero who can use it is three gates, asked together at every roll (`Runes.eligible_ids`): its ENGINE slotted
> (`Runes.ENGINE_READ`), its CARD held (`requires_ability`), and its PET present (`Runes.COMPANION_READ`) — and, for a rune that feeds on a shared mechanic, a fourth: a BUILDER of it
> someone here has equipped (`Runes.MECHANIC_READ`, LP §4).** GP's pool
> merge one layer over: *re-scope to class, and let the gates decide.*

- **THE MAPPING IS BY THE CODE KEY, NEVER THE DISPLAY NAME**: `spec:inquisitor` is the Cleric's and `spec:mystic` the
  Hunter's (THE NAMES THAT LOOK WRONG AND ARE RIGHT, above). **All 110 moved — the 60 live and the 50 retired**, on FE §1's
  ruling that one vocabulary does not carry two rules; a retired entry keeps its name, price, payload, desc and string.
- **THE LINEAGE A RUNE WAS WRITTEN FOR IS HISTORY, KEPT IN `written_for`, AND THE GAME NEVER READS IT.** The scope was the
  only record of it, so the 110 carry it as `lane` carries a retired lane, for the instruments that ask about a lineage's
  authored set. **A script that read it would be the spec scope back under another name**: `test_runes` asserts none
  does, and `Runes.build` does not copy it onto an instance.
- **`_scope_ok` RESOLVES TWO BANDS AND REFUSES `spec:`** — the spec branch is deleted, not kept for a scope nothing
  carries, because a branch still reading `spec:` is a scope read as a spec after the data stopped being one.
  `test_runes` holds the data to the two bands, so a `spec:` entry reds rather than rolling for nobody. **And a third
  scope is ruled beside them at HK §4: `party`, the CREST's**, which passes for every hero because it names no class
  (the block *THE PARTY SCOPE, AND THE RUNES IT HOLDS* below); six entries carry it, five of them live.
- **NO SURFACE SHOWS A SCOPE BAND (HE §4, ruled by the designer).** From HC every rune a hero could be offered read
  `[Class]` — a hero sees only his class's runes, so the band was on every rune and told nobody anything. The word is
  gone from the Peddler's row and a cache's button, the band's tint from those and the three surfaces that tinted a
  rune with it (one tint, `Runes.RUNE_TINT`, the one every live rune already wore), and `SCOPE_INFO`, `shown_scope` and
  the instance's `scope_label` / `scope_color` are deleted. `scope_band` stays for the sim's report and the instruments,
  which show it to nobody. **A new surface that shows a rune shows no band** (`check_he` §6).
- **EVERY READER OF A SCOPE IS RE-POINTED IN THE BATCH THAT MOVES ONE** (`docs/reports/HC.md` §1 is the census). The event
  verb's `Run.grant_rune` and the sim bot's cache pick preferred `spec:<his lineage>`; read as they stood they would
  have matched nothing and handed an event's rune to an engine as often as the roll draws one, so both prefer an
  ORDINARY rune — the reading a spec rune had. The empty-offer sentence says *that class*.
- **THE GATES ARE AN AND AT THE ROLL, AND THE ANSWER RE-ASKS ALL BUT THE REQUIREMENT.** A queued cache's answer
  (`Run.rune_choice` → `_engine_seated` → `Runes.offerable`, and `Runes.mechanic_ok` since LP) re-asks the engine, the pet and
  the mechanic but never the requirement,
  because the pool a requirement reads only grows. **The one requirement that can shrink is an ENGINE'S ENABLER**, which
  leaves with the engine — so a rune whose required card only an engine brings is an `ENGINE_READ` row (Layered Aegis,
  HC §2), and the gate holds at the answer and at the seat as well as at the roll.
- **A RUNE THAT READS A STATUS OR A STANCE IS GATED ON THE ENGINE THAT AUTHORED IT (HE §1, ruled by the designer) — UNLESS IT
  FEEDS ON A SHARED MECHANIC: THEN ON A BUILDER SOMEONE HERE HAS EQUIPPED (LP §4, Bleed; `Runes.MECHANIC_READ`).**
  Long Fuse (Burn: Overburn), Killing Cold and Deep Cold (Chilled: Permafrost), Long Poison (his Poison: Trapper),
  Mirror Guard (the Defensive guard: the Stances) and Slaughterhouse (a bleedout: Blood Frenzy until LP §4, a `MECHANIC_READ`
  row since) were offered to every hero
  of the class though **no class kit lays any of the five** (HC §2); each but the Slaughterhouse is a RULED row of `Runes.ENGINE_READ` now, and
  so is Bared Plate (Heavy Plating), whose price is Block only that engine gives a Warrior. **A hero who drafts an
  applier without the engine cannot use them: that is the accepted cost** — gating on ANY source of the status was
  weighed and rejected (more accurate; a fourth gate for six runes) — overturned for Bleed's payoffs at LP §4, the
  designer's *Build it, Bleed first*. **Where no engine lays the thing read, the lineage
  the rune was written for names the engine**: Slaughterhouse was Blood Frenzy's until LP §4 moved it to Bleed's
  gate. **A ruled row's READ SITE asks its engine too** — no engine, no payout, and
  no price (GW §3) — because a row sits out without it (GX) and the sentence is true only if it pays nothing; Bared
  Plate's share moved to `rune_bared_plate_bd` so the retired runes sharing `rune_bd_bonus` keep theirs. **A new rune
  of that shape is gated the same way in the batch that authors it, unless it feeds on a shared mechanic** (`check_he` §0-§2,
  `check_gv` §1, `check_lp`).
  · **A SHARED MECHANIC IS ONE HERO's BUILD AND ANOTHER's PAYOFF, SAID ON THE CARD — BY ITS WORD, A KEYWORD, SINCE LQ (LP, the
    designer's: *"i want them to
    synergize with clearly saying it"*, then *Build it, Bleed first*).** `Classes.MECHANICS` names each one, `MECHANIC_CARDS`
    says which cards build or feed on it and `MECHANIC_ENGINES` which core runes build it; no card or tile says so since LQ
    (the designer's *we dont want to spell it out so plainly*): the word itself is the tip, a keyword (below). **The builder list is MEASURED, never read off a
    field**: `check_lp` §1 casts the whole corpus and holds the table to the cards whose cast built the mechanic, as HF §6's
    lesson says a single clean cast is not enough (primed boards, each companion standing). **A feeder counts what anyone
    built** — the meter has no owner — so its gate is `Run.party_builds()`, the seated cards and equipped core runes of every
    hero here, and every door that rolls, answers or seats a rune passes it (`check_lp` §4); a caller passing nothing is an
    instrument, never a game door. **A run modifier is not a builder**: the glossary promises a card or core rune. **A second
    mechanic is a row in each table and a census in the gate**, in the batch that adds it, one mechanic a batch.
  · **A KEYWORD IS DRAWN AT THE SCREEN, NEVER WRITTEN INTO THE TEXT (LQ, the designer's *whenever the word "Bleed" appears in
    ability text or runes make it bold and red*).** `scripts/keywords.gd` (preloaded, no `class_name`) holds each family's
    words and colour — Bleed: the word, its forms and Blood Loss, in the red its meter floats in — and every surface that shows a
    card's or a rune's own text renders through it: a label is `Keywords.rich` and `set_words`, a hover `Keywords.give_tip`. A
    new surface that shows such text joins `check_lq` §7's lists in the batch that adds it; a cut measures `Keywords.slack`
    narrower, because the bold is wider. **A gate that reads such words walks `RichTextLabel` beside `Label` and reads
    `get_parsed_text()`** (its `.text` is BBCode; its size `normal_font_size`, its tint `default_color`): LQ repaired nineteen gates
    whose walks saw Labels only, five of them blind without ever going red. A second family is a row of `FAMILIES`, the designer's to name.
  · **HF §6 TOOK LONG POISON BACK OUT, AND THE REASON IS A CENSUS'S BLIND SPOT, NOT A CHANGE OF RULE.** HC's census
    cast every card ONCE onto a clean enemy and read what it laid; Snare Trap — every Hunter's kit card — lays nothing
    at the cast and lays Poison 4 through `_apply_poison`, the Hunter its source, when the snare SPRINGS on the enemy's
    next turn. So a kit card did lay what Long Poison reads, and the row withheld a rune every Hunter could use; its read
    site asks no engine again. **Before gating a status rune on "no kit card lays it", find every kit card that lays
    the status, including one whose payload lands on a later turn** — a trap, a mark that pays on a later strike, a DoT
    laid by a spring.
- **WHAT A HERO CAN BE OFFERED IS MEASURED, NEVER WRITTEN HERE** (`docs/reports/HC.md` §3, and `check_gv` §3 prints it).
  **Since HD §3 its no-engine half is also a FLOOR per class at HC's reading** (`check_gv` §3's `RUNE_FLOOR`, ruled):
  a floor and never an equality, and **a class whose floor reads zero is OWED, not passed** — a floor of zero asserts
  nothing, so that class's row asserts instead that some engine it can slot opens a rune, which goes red the day a
  hero of it can be offered nothing.
  **No class's floor reads zero since HF §1** — fifteen runes that read no engine (the block *A NO-ENGINE RUNE*
  below) lift every class to five at spawn, the Cleric and the Mage from nothing — so no class is OWED any more; the
  floors sit at HF's reading, and the batch that thins a class's no-engine offer moves its row and says why.
- **ES §2's OTHER HALF STANDS AS RECORD**: the five universals were ruled re-scoped rather than retired, ET §1 retired
  them with the other forty-eight, and `universal` still resolves for them and for the generated stat family.
- **`check_hc` KEEPS THE DOORS, EACH NEGATIVE WITH ITS POSITIVE**: `_scope_ok` (§1), Layered Aegis at a
  cache's answer (§2), the event verb's preference (§3), and the three HB follow-ups below (§4-§6). What a class can be
  offered is `check_gv` §3's, and that the game reads no `written_for` is `test_runes`'.

## STANDING RULE — A NO-ENGINE RUNE READS ONLY WHAT EVERY HERO OF ITS CLASS HAS (Batch HF §0, ruled by the designer)
> **A rune written to read no engine may read only its class's three kit cards and its basic, its class resource, the
> statuses its own kit lays (the Mage's Elemental Weakness, the Warrior's taunt, Sunder and Stun, the Hunter's stun and
> Poison), and healing and damage in general. It may not read any engine's meter, state or status.** Fifteen are
> authored so (HF §1-§4): each is class-scoped at the flat price, written for no lineage (`written_for` absent), and on
> no `Runes.ENGINE_READ` row — `check_hf` §0 asserts all three and §1 drives every one on a hero holding no engine.

- **SEVENTEEN SINCE KB**: Common Foe and Pounce, the Tracker's and the Skirmisher's rules made ordinary. Common Foe
  reads the mark it lays itself, its own state and no engine's (KB's reading).

- **CONFIRM IT AT THE READ SITE, NEVER FROM THE NAME.** A no-engine rune that reads an engine it did not name is the
  defect this rule exists to prevent, and only the line that pays it can show one (HF §0's table in
  `docs/reports/HF.md` names each read site and what it reads).
- **"HE DEALS NO DAMAGE" IS READ OFF THE ATTRIBUTION FRAME** (Vow of Silence). `battle._deal_gate`, called from
  `unit.take_hit` and `unit.take_tick_damage` above everything either does (`deal_gate_cb`), refuses what `_dmg_frame`
  credits to a hero wearing the vow — the frame the recap and three rule engines already read — so a damage source a
  later batch adds is silenced without a list to keep. **It answers for enemies only** (a health cost he pays is not
  damage he deals, and a frame left standing from his action can never silence an enemy's blow on a hero), **and it
  leaves Break damage alone** — its own word in this game. A new damage path that sets no frame leaks past the vow as
  it leaks past the recap: BL's rule, one reader more. **And a refused blow prints and pays nothing (IA §0.6, IC §1):** a
  strike learns it is silenced before it computes and zeroes itself above every reader; the rule is the combat file's
  frame block, and the door calls outside the strike that still print their own figure are IC §2's partition.
- **A RUNE THAT ANOTHER RUNE HE WEARS CANCELS SITS OUT, VISIBLY (HF §5, on HC §5's ruling for Pack Bond beside
  Lethal Aim).** `Runes.CANCELLED_BY` is the table (Burning Ground: Vow of Silence), `Runes.cancelled_by` the one
  answer, asked by `Runes.sits_out` off the ids of the ordinary runes he has EQUIPPED (`Run.worn_rune_ids`) — never
  what he owns. Both are still offered, bought and worn; the cancelled one takes GX's sentence with a third cause
  (`Run.rune_sits_out_note`) on GX's four surfaces, and its read site refuses too, so the sentence is true. **A new
  cancelling pair is a row, and a new surface that says a rune sits out passes the worn ids.**
- **A SPELL IS A CAST WITH A MANA PRICE** (Clarity, Profligate): `ab.cost > 0`, the Mana bar, and the spend line's own
  `not is_counter`, decided at that line in `_resolve` before the price comes off. The Mage's free basic is not one.
- **A SHIELD A HEAL SPILLS ADDS TO THE BARRIER STANDING** (Abundance, through `_stat_heal`'s door, off
  `last_overheal`, once per heal — `overheal_shielded`), where every other barrier writer maxes; **the ceiling is the
  designer's** and none is written (`docs/reports/HF.md` §5 measures the rate).
- **SUNDER'S DEPTH IS ONE ANSWER** (`BattleUnit.sunder_depth`, Rending Blows): the status's power, one deep when
  nothing deepened it, and each depth takes `SUNDER_STEP` of the armor, **floored at zero** — so one Sunder is the x0.65
  it always was and three leave no armor.

## STANDING RULE — A RUNE READS ITS HOLDER'S EQUIPPED CARDS, NEVER HIS POOL (Batch ES §4, ruled by the designer)

> **A rune that keys off archetype tags counts the cards the hero is CARRYING. Thresholds are the
> default shape — hold 2+ of a tag, get the effect — mixed per rune where a rune wants otherwise.
> A SPLASH pays for BREADTH across tags where a normal rune pays for depth in one.**

**THE EQUIPPED/OWNED DISTINCTION IS LOAD-BEARING AND EG CREATED IT.** A hero's pool is everything
drafted and nothing ever leaves it, so **counting owned cards means a threshold turns on once,
late, and never off — the flat increment with a delay.** Counting the loadout keeps it a live
decision: **you can swap to switch a rune on or off, so the loadout becomes a lever.**

· **THE DOOR IS `Run.loadout_ability_names(member)` → `Classes.tag_census` / `tag_count` /
  `tag_breadth`, with `Runes.tag_threshold_met` and `Runes.breadth_met` as the two shapes a rune
  asks through.** The list is the PROTECTED CORE plus the equipped earned cards, which is what
  `battle.gd`'s spawn assembles and what the 7-to-10 slot cap counts.
· **THE `Runes` HELPERS TAKE THE NAME LIST AND NOT THE MEMBER, AND THAT IS A CONSTRAINT.** They
  are static on a `class_name` script, and **a static function cannot see an autoload** — reaching
  `Run` from there is a compile error. The split is also what keeps `run_state.gd` free of every
  tag word, which `check_ek` §3 asserts at zero for that file by name.
· **A THRESHOLD'S MAGNITUDE MUST BE CHOSEN AGAINST THE CORE-KIT BASELINE.** Before a card is
  drafted, the cores alone already meet a 2+ threshold on **BREAK for ten of the twelve specs**
  and on **DEBUFF for five**; **MARK and TEMPO are zero for all twelve** (since GS §1 a lineage's
  cores are its enablers and the class kit; five since HB, when the Beastmaster's Summon Canis became a call
  of the kit's one OFFENSE / BREAK card). A rune asking 2+ BREAK is on from the first fight for
  almost everyone and no swap turns it off. `check_es` §4 prints the per-spec table every battery run.
· **THE COUNT MUST BE VISIBLE AND MUST MOVE ON A SWAP.** A silent threshold is a stat nobody knows
  they have. It is drawn on the loadout panel, where the swap happens (on the hero sheet too until IH
  §3), and **it is driven** — `check_es` §4 through the real equip/unequip doors, `check_map_screen`
  through the real screen.
· **WHEN A RUNE FINALLY READS IT IN A FIGHT, THE PLACE IS THE SPAWN AND NOT THE STRIKE LOOP.** The
  loadout cannot change during a battle, so the count is a per-hero constant for the whole fight.
  **BUILT AT EZ AND REMOVED AT FN**: `Talents.condition_met` answered two tag keys through
  `Runes.loadout_condition_met`, and with the conditions retired the door came out with them. Both
  rune-application sites still reach `apply_payload` with the same `{learned, member}` ctx, so the
  place is unchanged and only the reader is gone. **The rule above still binds the day a rune asks
  again** — this is where it would ask, and `check_ek` §3's `TAG_CONSUMERS` is where the file that
  asks would be listed.

## STANDING RULE — A GATED RUNE AT A FLAT PRICE IS STRICTLY WORSE THAN A BARE ONE (Batch FN, ruled by the designer)

> **THRESHOLD and BREADTH are RETIRED. No rune carries a condition on a tag, and none may be
> authored. The two predicates, the one door, the primary-only arithmetic and the
> `RUNE CONDITIONS` line on both screens are removed — not zeroed.**

**THE REASON IS THE PRICE AND IT IS ONE SENTENCE.** Every rune is one flat price (150g since HK §3; the rule below), so
**a condition is pure cost with nothing bought by it** — the price does not fall to pay for the
clause, and the player is offered a strictly worse item at the same money. FK retired both
secondaries going forward; **FN took them off the eight that already carried one.**

**AND THE SHAPES WERE UNWORKABLE BESIDES, WHICH FJ MEASURED AND FN CONFIRMED PER RUNE.**
**BREAK can never carry a threshold** (zero of 227 cards hold it as a PRIMARY, FD §2);
**the Devout can never satisfy a breadth** (his whole reachable pool holds two distinct primaries
against a rule needing three); and **a condition can be live at one rung of the ladder and dead at
the next**, because the denominator moves with the slot ladder.

- **A CONDITIONED RUNE PAYS MORE THAN THE BARE EQUIVALENT (HP §5, RULED BY THE DESIGNER).** FN's finding stands — a
  gated rune at a flat price is strictly worse than an ungated one — **and the answer is the magnitude, not a ban.** A
  rune that pays only while its condition holds is authored at a figure beyond what the same field is authored at bare,
  and `check_fn` §1b asserts the RELATION rather than a number: every live rune whose payload carries a condition
  writes each of its fields strictly beyond the largest figure a BARE writer of that field carries — a live rune with
  no condition, or a node of the one tree — so a conditioned rune authored at a bare rune's figure reds. A field no
  bare writer carries has no reference, and the gate reds until the batch that authors the rune names one.
  · **HOW FAR BEYOND IS MEASURED, NOT RULED HERE.** HP measured the three crest runes' conditions before proposing
    their figures (`docs/reports/HP.md` §2): a condition that holds in a fifth of a fight's hero turns wants a figure
    about five times the bare one to be worth as much over the fight. **For a rune paid while a hero is missing the
    designer ruled the other measure, what it replaces** (HQ §1; the crest block says how), and the worth over a fight
    is then reported as the state's, not tuned to.
  · **AND IT CARRIES THE SECONDARY *CONDITIONAL* (HQ §2, ruled by the designer).** *A CONDITIONAL rune's payload is
    gated on a condition, so it pays only while that condition holds*, and the relation above binds it. **A condition
    of ANY kind earns the word** — on who stands, a node (`has_node`), a card (`owns_ability`) — and `check_fn` §1c
    asserts the `Runes.RUNE_SHAPES` label and the payload agree in both directions over every entry, live and retired:
    a rune authored with a condition carries the word in the batch that authors it. TRADEOFF and CONDITIONAL are the two
    secondaries a row carries; THRESHOLD and BREADTH stay retired words, on no row.
  · **THE RECONCILIATION RE-OPENS A CONDITION ON WHO STANDS — THE `heroes_…` KEYS — AND NOTHING ELSE.** THRESHOLD and
    BREADTH stay retired: `check_ez` §4 and `check_fn` §1b hold EZ's two tag keys at zero over every entry.
  · **THE THREE GATES THAT READ ANY CONDITION AS FN's WERE RE-POINTED EACH TO ITS OWN INTENT (HP §5)**, because they
    were never one assertion: `check_fx` §5 asks whether a rune reads a NODE (`has_node`, the tree's door), `check_ez`
    §4 whether a payload carries EZ's retired keys, and `check_fn` §1b the relation above.
- **THE TRANSFERABLE HALF: A CONDITION NEEDS A PARTITION AND A CENSUS IS NOT ONE.** `tag_count`
  counts BOTH tags on a card, deliberately, because a card that Breaks and DEBUFFs is a member of
  both populations and a SCREEN must say so. Under that count the per-tag numbers sum past the card
  count, so "a third of them" means nothing and "half" can be met by two tags at once on the same
  three cards. **EZ added `Classes.primary_tag_*` beside the originals for exactly that**, and FN
  removed them with the conditions they served. **Whoever writes the next condition of any kind
  owes the same question: does my denominator partition the thing I am counting?**
- **AND THE SECOND TRANSFERABLE HALF: A GATED RUNE CAN HAVE A SECOND GATE THAT IS NOT THE
  SECONDARY.** Bracing Line carried the retired `tag_threshold: DEFENSE` at the SPAWN **and** Heavy
  Plating standing at +32% in the FIGHT — a different file, a different moment, its own constant
  and its own measurement (EZ §2b(i): 8.98% of incoming hits). **Retiring the labelled one leaves
  the other standing**, and FN found two more of the same shape: **Deepening Hex is worth exactly
  zero to an Occultist holding Avatar of Ruin** (`mini(5, 8)` is 5), and **the Wide Watch is worth
  exactly zero to a Sharpshooter holding Overkill**, whose node text carries the rune's own clause.
  **Read every read site before assuming the label is the whole condition.**
- **WHAT THE TAGS STILL ARE.** Player-facing on the draft card, counted on the loadout panel (and
  on the hero sheet until IH §3), and read by nothing else — EK's inertness claim, restored by the retirement
  rather than re-asserted. **ES §4's absolute-count shapes (`tag_threshold_met`, `breadth_met`)
  are KEPT and are the door a future tag-reading rune comes back through.**
- **THE RULE THAT STOOD HERE IS KEPT AS THE RECORD OF WHAT WAS RETIRED, IN EZ's REPORT §0, AND ITS RETIREMENT IN FN's §2**, so a later batch
  meeting a tag and a rune in the same sentence does not re-derive EZ's arithmetic from scratch and
  re-propose it as a discovery.

## STANDING RULE — A FLOOR ON A BUDGET IS NOT A FLOOR ON A COUNT (Batch FA §2b)

> **`compose` floors elite and mini-boss encounters with `budget = maxi(budget, 6)`. That is SIX
> POINTS OF BUDGET, not six enemies. A budget of 6 buys three power-2 enemies, and it usually
> does.**

- **MEASURED, 200 COMPOSITIONS AT EACH OF SIX TIERS.** Elite and mini-boss rosters are **THREE
  enemies at tiers 1 and 4 — every single draw** — 3.12 at tier 8, 3.40 / 3.37 at tier 11, and
  they reach a mean of only **4.87 / 4.79 at tier 16.** Anything reasoning about "the big board"
  from that floor is reasoning about a board the player mostly does not meet.
- **AND THE BOARD ITSELF CAPS AT SIX.** `ENEMY_LAYOUTS[clampi(composition.size(), 1, 6)]`, so a
  seventh enemy would index past the layout array. **Six is the ceiling any AoE magnitude can ever
  be priced against**, and the composer's walk is what actually decides the count — `_theme_combos`
  lists it, and `_theme_pick` draws from it without listing (JV §1).

## STANDING RULE — A SUBTRACTION IS OPEN AT THE BOTTOM WHERE AN ASSIGNMENT IS NOT (Batch FO §1)

> **A rune that ASSIGNS a threshold cannot be composed past its own number. A rune that SUBTRACTS
> composes with everything that lowers the same number, so it needs a FLOOR — and the floor is a
> RULING about what the mechanic still is, never a guard against a division by zero.**

**DEEPENING HEX IS THE CASE.** `mini(step, 8)` paid a capstone holder exactly nothing (Avatar of
Ruin installs 5) and was CLOSED at the bottom: nothing could push the result under 5.
`maxi(step - 2, RUIN_FLOOR)` pays every build the same two stacks and is OPEN — two more effects
like it and the threshold sits on the floor.

· **THE ARITHMETIC AND THE RULING ARE DIFFERENT QUESTIONS AND THE ARITHMETIC IS THE SMALL ONE.**
  `_gain_ruin` arms on `st % step == 0` and the chip prints `int(stacks / step)`, so ZERO throws —
  **and any floor at all answers that.** A floor chosen to answer only that is 1, and **at a
  threshold of 1 every stack detonates, which is a different mechanic wearing the same name.**
  Pick the number at which the mechanic stops being itself, not the number at which the code stops
  working.
· **THE FLOOR'S REASON IS A RELATION, SO ASSERT THE TERMS TOGETHER.** FO chose 3 because `5 - 2`
  reached it exactly — the deepest the live tree could go — so it changed nothing and refused
  everything below. **FX deleted the capstone that installed 5, and FY re-derived the floor the
  same way against what is left (ruled by the designer): 8, because nothing installs a step below
  10 and `10 - 2` reaches it exactly.** `check_fo` §1c pins **10, 2 and 8 and the relation between
  them**, because a floor that no longer equals the base minus the rune is answering a question
  nobody is asking any more — which is exactly the state FX left 3 in.
· **AND A FLOOR SITTING ON THE RUNE'S OWN RESULT MEETS THE NEXT THING THAT LOWERS THE BASE AT ONCE
  (FY §2).** At 8, a base step of 9 leaves the rune one stack, 8 leaves it none, and **below 8 `maxi`
  RAISES the step** — the rune would make that holder's detonation SHALLOWER, the fault EZ's `mini`
  existed to stop. Nothing lowers the base today; `check_fo` §1c reds the day anything writes
  `avatar_ruin`, and that day the floor is owed a ruling, not an arithmetic slide.
· **AND A FLOOR RE-OPENS THE HOLE IT WAS BUILT BESIDE.** At the floor the rune is worth EXACTLY
  ZERO again — the fault FN measured, arriving by a new route. **A PROPERTY ARM CANNOT CATCH
  THAT**: *never shallower* is satisfied by `mini` itself, which pays a capstone holder nothing.
  **The arm has to be a STRICT inequality on every build**, and that is the one that goes red the
  day something else lowers the number.

## STANDING RULE — AN OFFER FROZEN AT DROP TIME IS RE-ASKED AT RESOLUTION (Batch FD §1)

> **A choice that is ROLLED at one moment and ANSWERED at another is two events, and everything
> the roll asked can have changed by the time it is answered. The door that enforces a rule at
> the roll does not enforce it at the answer. Re-ask at the answer, repair in place, and WRITE
> THE REPAIR BACK — a repair recomputed on every screen open is a reroll, which is a different
> feature.**

**IT IS WRITTEN AS A RULE BECAUSE THE PROJECT HAD ALREADY WRITTEN THE OPPOSITE DOWN AND BELIEVED
IT.** `runes.gd` said, in as many words, *"THE FILTER LIVES HERE BECAUSE THIS IS THE ONLY DOOR …
one `continue` retires a rune everywhere it could be offered"*. That was true of every roll and
false of the cache, whose triple rides `member["rune_candidates"]` into the save.

- **TWO SYMPTOMS, ONE HOLE, AND THE SECOND ONE IS MEASURABLE.** A retired rune goes on being
  offered for the life of a run; and a rune the hero already owns is offered again.
- **THE INSTRUMENT THAT COULD NOT SEE IT WAS LOOKING AT THE RIGHT THING.** `check_et` §2 drives
  five doors across twelve specs and asserts no retired entry reaches an offer. **It rolls.** The
  path the player uses replays. **A drive that exercises the producer is not a drive of the
  consumer.** THE IDIOM WAS IN THREE MORE PLACES AND ONLY ONE OF THEM WAS GUARDED, which is the
  useful half of this: `draft_candidates` IS re-asked (`take_draft_ability` refuses a card the
  hero already knows), while `bm_candidates` and `up_candidates` did not. **BATCH FE DROVE BOTH,
  FOUND THE POPULATION IS FIVE RATHER THAN FOUR, AND REPAIRED THEM** — see below.
- **AND THE DRAFT RE-ASKED OWNERSHIP ALONE UNTIL HE §3, WHICH IS FD's SHAPE AT THE LAST DOOR (ruled).** A Guard Change
  rolled with the Stances slotted was handed over after they were unslotted (HD drove it). **`Run.draft_choice` is the
  one list the hero's draft screen draws and `take_draft_ability` takes**: the head triple less what he owns and what
  `Classes.offerable` withholds from the engines slotted NOW. It FILTERS and writes nothing back (GV's rule: an engine
  is one press from back), so the card waits stored; the refusal names the rune to equip or the dismisser to
  unequip, and **the screen draws no button for a held card** — FE's dead buttons were a correct refusal left on
  screen — and says what it holds, in the rune cache's and the boss's words. Declining still refuses the whole stored
  offer, held cards with it, and the section says so (`check_he` §5).
- **THE REPAIR IS NOT A REROLL AND THE DIFFERENCE IS ASSERTED.** BATCH X's rule is that a cache
  does not reroll when a screen opens. `check_fd` §1c hands it a triple with nothing wrong with it
  and requires it back unchanged — without that arm the section passes on a function that simply
  rerolls, which satisfies every other arm and breaks the rule the cache is built on.
- **A RE-ASK FOR A STATE THE PLAYER CAN UNDO FILTERS; IT DOES NOT REPAIR (GV).** The write-back is
  for a candidate that is permanently illegal — retired, owned: a hero's pool only shrinks. A
  candidate withheld because its engine is not equipped sits out of the answer and stays stored, so
  equipping the engine brings it back; written back, one toggle before an answer would cost the
  cache for good. It is not a reroll either: nothing is drawn.
- **A REMOVAL OWES THE SAVE A GUARD, NOT A RE-ASK (IQ §4, the designer's) — A KEY THAT COMES OFF A SAVE IS A KEY THE CODE
  DID NOT CHOOSE, AND EVERY READ OF ONE IS GUARDED.** A bargain's offer is rolled once and saved (GF), and the offer screen
  read the saved ids straight into `Run.MODIFIERS`, so a save frozen on the offer before a modifier's removal took the
  screen down. **An option naming an id the deck does not hold is dropped where the save is read, the offer dealt one
  fewer; an offer left with none is dropped whole** and the screen deals a fresh one — the degenerate re-ask, and the only
  one. **No die is spent and nothing is re-rolled otherwise**: a re-roll on load changes what the player was shown while he
  was looking at it, in a path no seed covers. **The guard sits in `Run.load_run`, never at the line that draws**, so a key
  the code chose that its table lacks still fails where it is read. IQ guarded there every such read its census found that
  would crash — the pouch and its swap offers, the zone draw, the event in flight, a lineage, a saved rune's `add` (rebuilt whole since IS §2b, below), and a
  class, whose save is refused down the floor's path because a hero cannot be dropped (CONFIRMED at IR's brief §0.3, the
  designer's: a save that silently plays a different game is worse than one that refuses to load, and two reads would
  default an unknown class to the Cleric) — and **a batch that removes or renames anything a save can name owes the save
  that guard in the same batch.** A bargain already TAKEN needs nothing: `battle._active_modifier` asks the deck.
- **A RENAME THAT CROSSES THE SAVE FLOOR ADDS A ROW TO THE LOAD DOOR's RENAME MAP, IN THE BATCH THAT RENAMES (IR §2, the
  designer's).** A save carries a hero's cards BY NAME — his pool and loadout, both queued offers, the draft's refusals, the
  upgrades queued and held, a saved rune's payload — and a card renamed after BM's v10 floor reached four reads straight: a
  blank takeable button, a slot no card fills, an upgrade that never lands. **Nothing crashed, and that is the ruling's
  reason, not its comfort: an invisible wrong outlives a crash, because nobody reports it.** `Run.RENAMED_CARDS` is read in
  `load_run` beside IQ's guards — the same door, the same shape — and it is **append-only, forever**. **A rename that
  hands an old name to ANOTHER card is the one exception (KB): its row is `Run.RENAMED_CARDS_BY_VERSION`'s, read only
  for a save older than the version that made it** — Holy's *Heal* became *Greater Heal* and the kit's Ministration took
  *Heal*, and the every-load map would rename the name's new holder. **A name no row maps
  and no table holds is kept as the save holds it and said out loud**, never guessed and never dropped; a card REMOVED has no
  name today to be read by, so it is no row here — it is a row of the removal map (the bullet below).
- **A CARD REMOVED AFTER THE SAVE FLOOR ADDS A ROW TO THE LOAD DOOR's REMOVAL MAP, IN THE BATCH THAT REMOVES IT (IS §2a, the
  designer's)** — append-only forever, as the rename map is. **A removed card is a card the player no longer has either way**:
  kept, it holds a slot and shows a button that does nothing, the invisible wrong the rename map was built against — so
  `Run.REMOVED_CARDS` drops it where the save is read, from every place the rename walk reads (his pool and loadout, which frees
  the slot; both queued offers; the draft's refusals; every upgrade queued or held on it), and the map's arrival says so
  (`Run.load_notes`, the one surface a load already speaks through). **It is not the keep-and-say case, which stands**: a name in
  neither map may be a defect's, so it is kept as evidence; a name this map holds is a removal the repository can point at a
  commit for. **The five answers are one population** (`Run.LOAD_DOOR_ANSWERS`: take, translate, drop, keep, rebuild) and every
  key a save carries is sorted against them or against the guard that answers it (`check_is` §2) — **a new kind of thing a
  save can carry is sorted in the batch that adds it.**
- **A PAYLOAD TODAY's GAME CANNOT READ IS REBUILT FROM TODAY's DEFINITION, AND IT IS DERIVED, NOT MAPPED (IS §2b, the
  designer's).** HR §0's rule — a payload rides the save as built, so a rune taken weak does not turn strong under the player
  — holds for a payload the game can read. **One naming a field path today's definition does not name is rebuilt whole from
  it** (`Runes.definition`, `Runes.payload_fields` — keys, never values, so a magnitude re-tuned since is not stale) and the
  rebuild is said; a rune today's game defines nowhere is dropped and said. A field can be derived where a card's name cannot,
  so this needs no row and catches the next one with no batch remembering. **A BATCH THAT CHANGES WHAT A PAYLOAD FIELD
  *MEANS* RECORDS THAT IT DID**, in its report and beside the field, so the door's rebuild is a repair and not a surprise.

### THE POPULATION IS FIVE, BOTH REMAINING HOLES WERE REACHABLE, AND A REFUSAL IS NOT A REPAIR (FE §2)

> **A GUARD THAT REFUSES BY *RETURNING* IS NOT A REPAIR. It declines the illegal choice and
> LEAVES IT ON SCREEN — so the offer is still drawn, the button does nothing when pressed, and
> where every option is illegal the choice can never be answered at all. Remove the stale option
> from the offer; do not merely decline it.**

- **THE IDIOM'S POPULATION IS FIVE AND THREE WERE ALREADY GUARDED.** Derived off what a rolled
  offer is STORED on. The fifth is **`pending_item_offers`** — rolled at loot, saved, answered on
  the map, and it re-asks the POUCH (`if not Run.needs_slot(id)`) with a comment saying why. **The
  shop and the blacksmith are NOT in the population**: both roll into a screen-local `offers` in
  `_ready` and neither is saved, so neither can go stale.
- **REACHABILITY IS STRUCTURAL.** `MINI_SLOT` and `BOSS_SLOT` are FIXED slots — three mini-boss
  and three zone-boss awards a run, both awarding to every member, and **nothing forces the
  answer**; travel is not gated on `bm_picks_owed` or `up_picks_owed`.
- **`bm_candidates` COULD NOT PRODUCE THE DUPLICATE FD IMPLIES.** `_pick_ability` already refused
  `pool_name in member["bm_abilities"]`, and **`bm_abilities` is the only term of
  `owned_ability_names` that moves during a run** — the kit and its overrides are fixed, BM locks
  `talents` for the run, and a drafted card also lands in `bm_abilities`. **The fault was the
  refusal's SHAPE**: 604 dead buttons over 240 driven runs, and where the boss pool is smaller than
  the number of deferred picks EVERY button is dead — **the Inquisitor's pool is TWO, and three
  deferred picks stranded the third in 20 of 20 of his runs**, `bm_picks_owed` stuck at 1 for the
  rest of the run.
- **`up_candidates` HAD NO GUARD AND IT IS A BALANCE FAULT.** AP's ONCE-PER-RUN rule had exactly
  one enforcement point, the ROLL's `has_upgrade` filter, until FE re-asked it in `upgrade_choice`. Two queued triples share an
  upgrade id in **376 of 400** and the same (ability, upgrade) pair in **247 of 400** — and
  **`_stamp_upgrade` is not idempotent for six of the eight**: Honed 25 → 38 → **57**, Weighted's
  pressure ×2 → **×4**, Quickened −2 → **−4**, Widened +1 → **+2**, Piercing to a full 1.0, Swift
  compounding. Only Effortless and Certain set a constant.
- **A COLLISION RATE CAN BE A PROPERTY OF THE POOL RATHER THAN OF THE QUEUE.** `bm` read
  **400 / 400** because the boss pool is 2–5 entries and an offer is `slice(0, 3)`: at three or
  fewer, two triples are **the same set**. It stayed 240 / 240 with a whole zone of drafting in
  between, because at FE a draft came out of `spec_draft_pool` (10–13) — **a different pool**. Quote the
  pool size beside the rate or the rate reads as chance.
- **A TOP-UP MUST PRESERVE THE ROLL'S TIERING, AND MAY THEREFORE COME BACK SHORT.**
  `ability_choice` reads the tier `award_ability_pick` would read today and no further, so a
  repaired triple can hold fewer than three — which is `roll_upgrade_offer`'s own stated
  principle, *the picker shows what exists rather than padding*.

### AND A RE-ASK CAN COME BACK EMPTY ONCE THE FLOOR UNDER IT IS REMOVED (FM §3/§5)

> **A GUARD THAT REFUSES BY *RETURNING* IS STILL NOT A REPAIR WHEN THE OFFER IS EMPTY RATHER THAN
> ILLEGAL. FE removed the stale option; FM found what happens when removing them leaves NONE — the
> overlay draws its heading over nothing, the handler correctly refuses, and the owed pick can
> never be answered. AN OFFER THAT CAN COME BACK EMPTY OWES A WAY TO SPEND THE PICK, AND A
> SENTENCE SAYING WHY.**

**EVERY EMPTY BRANCH IN ALL FOUR RUNE OFFER SITES WAS UNREACHABLE IN A REAL RUN UNTIL FM, AND EACH
ONE READ AS ORDINARY CODE.** `Runes.generate` fell back to the generated stat family on an
exhausted pool, so `generate_rune` returned `{}` only under `DOD_SIM_RUNES=off` — and each site's
`if rune.is_empty()` was a runes-off guard wearing an ordinary `if`. Removing the floor made all
five reachable at once.

- **THE FLOOR IS WHAT MAKES THE BRANCHES LOOK FINE, SO REMOVING ONE IS NEVER A LOCAL CHANGE.**
  Before deleting a fallback, enumerate what its absence now reaches — not what calls it. FM's
  removal was four lines in one function; the work was five consumers, three of which paid the
  player nothing and said nothing.
- **`return []` ON THE FIRST EMPTY DRAW DISCARDS A PARTIAL OFFER.** `roll_rune_candidates` drew
  three without replacement and abandoned the whole triple on the first empty. Correct while the
  floor guaranteed three; with the floor gone it fires on a pool that is NOT empty — **a
  Pyromancer reaches three of his five at spawn, so ONE purchase left two and the next elite cache
  paid nothing, printed nothing and owed nothing.** Offer what is left. *(This is FE's own last
  bullet — "a top-up must preserve the roll's tiering, and may therefore come back short" —
  arriving at the roll instead of at the top-up.)*
- **A COUNT WRITTEN INTO A SENTENCE BECOMES A LIE THE DAY THE OFFER CAN BE SHORT.** *"may choose
  one of three"* was unconditional in two places. Read the count off the offer.
- **A RANDOM RECIPIENT MUST BE DRAWN FROM THOSE WHO CAN RECEIVE.** `party.pick_random()` was
  exhaustive while every hero could always take a rune; it can now land on the one exhausted hero
  in a party of four and throw a bought reward away. Filter first, then apply whatever preference
  the site already had — `events.gd`'s rune verb had used that shape since it was written.
- **AND THE REASON HAS CASES — TWO AT FM, THREE SINCE GV — SO IT IS DERIVED RATHER THAN WRITTEN.** A hero's pool is empty
  because he has taken everything, **or** because what is left is gated behind an ability he has
  not drafted — `Runes.kit_names` reads `bm_abilities`, so **a rune pool DEEPENS during a run.**
  At GS §1 sixteen of the sixty live runes were unreachable at spawn for that reason (ten until GS §1 took six cards they name
  out of the lineages' opening kits). Telling the Pyromancer he
  "carries every rune written for that awakening" at three-of-five is a lie (the sentence says *that class* since HC §1,
  when the runes left their specs); CO §3's rule that a
  refusal names its cause is what forces the fork. **One door — `Runes.empty_offer_reason` — because
  four sites print it.** The third cause is GV's: what is left reads an engine he has not equipped,
  and the sentence names that engine's rune.

## STANDING RULE — A STEP IN FLIGHT RIDES THE SAVE, AND A RESUME PUTS THE PARTY BACK IN IT (Batch GF)

> **The save a node writes as the party steps onto it already carries the step. Whatever the step
> started and has not finished — the encounter, the bargain rolled for it and the one taken, the
> event drawn — rides that save until it resolves, and `Run.resume_scene` is the one place a
> resumed run is placed.**

- **THE STEP STAYS AT THE CLICK.** `Run.advance` marks the node visited and moves the position the
  moment it is pressed; that is the commitment to the route, and the fight's own scaling reads the
  position. What was missing was a record of the unfinished step, not a later step — do not move
  the advance to fix a resume.
- **THE RESOLUTION IS MARKED WHERE EVERY VICTORY PASSES, BEFORE ITS FIRST SAVE.** `claim_reward`
  marks the encounter `resolved` and `resume_scene` never re-enters a resolved one, so a won fight
  can be neither fought nor paid twice. **A new victory path that saves before `claim_reward`
  re-opens that inverse**; a wipe and a forfeit clear the save outright.
- **A QUIT INSIDE A FIGHT RESTARTS IT, AGAINST A RESET WARBAND; THE PARTY'S LOSSES DO NOT RESET (GH, the
  block below).** The battle's own state is never saved, so a resumed fight opens from its beginning —
  the same warband at full strength, the same bargain — and nothing it pays is paid until it is won.
  **A RESUME WAS COSTED AT GG, AND IT IS A PROJECT, NOT A BATCH.** A battle can
  be picked up only at the top of `_run_battle`'s turn loop, because everywhere else a suspended function
  holds the fight. It must be re-entered past an opening that may not run twice, the global dice cannot be
  read back, and an open bar lives inside a suspended cast. **Do not snapshot a fight anywhere but a turn
  boundary**, and read `docs/reports/GG.md` §1 before building any of it; its §2d prices the four answers.
- **WHAT A RESUME WILL SHOW AGAIN IS FROZEN ON THE RUN, NEVER ROLLED BY THE SCREEN** — FD §1's rule,
  one door along. The bargain is rolled once per encounter (`encounter_offer`); `roll_offer` stays a
  pure roll, because the suites sample it. **The Peddler and the forge still roll in their own
  `_ready`, and that is why a resume does not re-enter them**: a quit there still loses the node.
- **THE RESUME DOES WHAT THE ABANDONED BUTTON WOULD HAVE DONE** — the merchant a bargain bought is
  visited, and a zone boss beaten on its card descends, or restores and stands on the final board — **and every branch that changes the run
  saves before it returns**, so a second quit resumes to the same place and never skips a zone.
- **A NEW THING THAT CAN BE PENDING OWES THE SAVE ITS KEY AND `resume_scene` ITS BRANCH, IN THE SAME
  BATCH.** `check_gf` quits at every branch through the real screens and presses the real Continue.
- **v13 IS TOLERANT.** A v12 save carries no record and lands where a v12 build landed it — past a
  pending fight, which nothing in the file can recover — except on a non-final zone's boss, where it
  descends rather than strands: re-fighting a boss that did fall would bank its points and its relic
  twice. An older build reading v13 ignores the four keys and loses only the record.

## STANDING RULE — A QUIT FIGHT RESTARTS, BUT THE PARTY'S LOSSES DO NOT (Batch GH, ruled by the designer)

> **The warband resets and the party does not.** A fight quit before it is won restarts from its opening,
> against the warband at full strength, and the party comes back as it stood at the quit: its health, its
> Mana, the pouch, a hero who fell still down, and a companion still standing at its health. **A quit on a
> losing fight spends everything it spent for nothing.**

- **THE LOSSES REACH THE SAVE AS THEY LAND, NOT AT A TURN'S END.** Nothing hooks a closed window, so what
  the save holds when the process goes is what comes back; saved only between turns, a quit inside an
  enemy's swing would take back the swing and the death it dealt. `battle._bank_party_losses` is called
  from every door that books a loss — BL's one damage door (below every refusal, so a hero at zero there
  has fallen), `_book_self_cost`, the spend line every cast pays at, the pouch, and a companion called
  in — and from the top of the turn loop and the battle's *Exit to Main Menu*, which take whatever else
  moved. **A NEW SOURCE OF A PARTY LOSS OWES ONE OF THOSE DOORS**, or a quit refunds it.
- **WHAT CARRIES IS WHAT OUTLIVES A FIGHT TODAY, AND THAT IS THE RULE FOR EVERY FIELD THE RULING DOES NOT
  NAME.** Health and Mana are the member fields a won fight writes, and the pouch is `Run.items`; nothing
  else a unit or a battle holds outlives a fight, so every meter, status, cooldown, one-a-fight flag and
  ledger, the turn order and the dice open as at any fight's start. **DO NOT CARRY ONE OF THEM TO MAKE A
  QUIT COSTLIER**: each is something the fight built, and carrying it hands the quitter what the
  abandoned fight earned. The ruling's two additions are a hero who fell and a companion standing.
- **RAGE IS NOT CARRIED, THOUGH THE BRIEF LISTED IT — AND THE DESIGNER HAS RULED THAT IT RESETS (recorded
  at GI).** Every fight opens Rage at nothing, plus its floors, so carrying it is that same reward.
- **WHAT A QUIT STILL BUYS IS ACCEPTED, NOT OPEN (RULED BY THE DESIGNER, RECORDED AT GI).** A quit taken before
  anything is lost rolls the opening again — the turn order and the enemies' first declared moves — and a quit
  clears the heroes' cooldowns and statuses along with the warband's. Closing either needs the fight itself
  captured, which is GG's project, and a quit already costs health, Mana, items and a death, which is the
  substance. **Do not queue either as a defect**; `docs/reports/GI.md` §4 records both as ACCEPTED with this reason.
- **A HERO WHO FELL IS A MEMBER AT 0 HEALTH**, the reading events' `revive_pct` already makes. The spawn
  keeps its floor of 1 for the opening and lays the fallen down once the field is built
  (`_lay_down_the_fallen`), so no stamp reads a hero dead that the opening read alive, and nothing of a
  death fires again. **A companion at zero is falling, not standing** — the damage door reports above
  `_die()` — and one standing returns through `_do_summon`'s `returning` path, the one door a body
  reaches the field, without the call: no announcement, no arrival gain, no arrival effect.
- **THE LAST FALL IS ON THE SAVE AS IT LANDS, SO A QUIT BEFORE THE DEFEAT SCREEN DOES NOT RESCUE THE
  FIGHT.** The resumed battle opens with no hero standing, and `_run_battle`'s first lines decide that
  defeat down the wipe's own path.
- **ABSOLUTE VALUES, NEVER DELTAS, AND NOTHING ONCE THE FIGHT IS DECIDED.** A second quit deducts nothing
  twice; a victory's save, written after its heal, is never overwritten; a wipe's cleared file is never
  re-created. The FK banks a spawn consumed go back onto the saved copy only, because the restart
  replays the fight they opened.

## STANDING RULE — A FALL STAYS INSIDE ITS FIGHT (Batch JD §0.1, ruled by the designer)
> **THE FALL DOES NOT LAST. A HERO WHO FALLS WALKS OUT AT THE 20% FLOOR. THE BASE CLEARING HEAL PASSES HIM BY, AND EVERY RELIC THAT ADDS TO IT REACHES HIM.**

**The body does not outlast its fight; what it cost does — and since LD so does a lasting wound (the last bullet).**
- **THREE REASONS, IN THE ORDER THAT DECIDED IT.** Only two of the seven things the question priced needed a fall that lasts, the Cairn and the map's Revive Potion; the other five needed a
  figure named. Those two would have cost every grade and every completion figure in the project, each measured with heroes returned after every won fight. And the rate says who a heavier
  ruling lands on: a fall is rare where a run finishes and common where it does not, so a lasting fall is a penalty aimed at parties already losing, and falls would breed falls (the floor
  itself breeds a little: JD's report §5, and JE's §5 for what the gap does).
  **Do not re-open it to make either of the two reachable**: a re-cut answered the Cairn and the potion's path is deleted (JD's report §4).
- **THE 35% WAS AN ACCIDENT, NOT A DESIGN**: the order of two lines, a floor and then a heal that read `hp > 0`. Every living document had said the floor.
- **NOTHING STANDS AT 0 HEALTH BETWEEN FIGHTS, AND NOTHING WILL**, so a thing written for *the fallen on the map* has nobody to reach. **What the map can ask is `BattleUnit.FELL_LAST_FIGHT`**,
  a member key written at the one return both victory branches pass through, and read by `Run.clearing_heal` and the Cairn. **It names a hero still down when the fight ended: a hero raised
  inside the fight stands, the heal reaches him, and no Cairn is drawn for him (ACCEPTED AT JE §0.5, the designer's): a raise is the answer to a fall, and a mark that fired anyway would charge
  him for what he already paid to fix.** Its name is looser than its meaning and stands: a rename costs a save key and two gates for a word. The readout's `fell` is not this door: a readout
  is a read, off in a sim and on no save, and it counts a hero raised.
- **THE MARK IS ONE FIGHT LONG; THE HEALTH IT COST STAYS UNTIL HEALED.** He opens the next fight behind a hero who ended at 1 health by the base clearing heal, `Run.SLOT_HEAL_PCT`, and by
  nothing else. **THE RELICS REACH THE HERO WHO FELL: A FALL MUST COST THE SAME THING EVERY TIME (JE §0.1, the designer's).** With the relics passing him by, the gap widened with every relic
  the player found, which is a penalty on earning rewards. `Run.fallen_heal_pct` is what he takes. **Do not re-open it by taking a relic off him.**
- **THE RULING STANDS AT FIFTEEN, AND WHAT THE TRACE COSTS IS WRITTEN HERE (JF §0.2, the designer's).** The reading that separates is three relics, where the gap exists: fights survived fall 1.43 ± 0.59 at Warden and 1.88 ± 0.54 at Ruin at JD's gap of 45 and tie the old rule at 15 on both
  (JE's report §5). **THE PRICE: AT FIFTEEN THE SAME HERO STILL FALLS AGAIN MORE OFTEN THAN ON THE OLD RULE, 40% AGAINST 33% AT WARDEN AND 53% AGAINST 38% AT RUIN, A TIE AT ONE RUNG AND PAST TWO ERRORS AT THE OTHER. A HERO BEHIND BY THE BASE IS A LIKELIER NEXT FALL.** That is the trace, and it is accepted.
- **ALL THREE ZONE BOSSES RESTORE, AND THE END BOSS IS FOUGHT WHOLE (JE §0.2, the designer's).** `Run.advance_zone` runs only while `has_next_zone()` holds, and that condition, not a design, put
  the whole of the carry on the fight the run is built toward. `Run.leave_zone_boss` is the one way out of a boss's card, for the card's button, the sim and a resume alike, and the mark goes
  with the wound.
- **Cairnmoss Poultice BUYS BACK THE BASE AND ADDS NOTHING OF ITS OWN**, so it is worth one fixed figure every time, which is what a common should be: a penalty you can buy your way out of is
  better than one you cannot.
- **A WEIGHT GATES FREQUENCY AND A REQUIREMENT GATES RELEVANCE. DO NOT GATE TWICE (JE §0.4, the designer's).** A boon that needs a specific thing to have just happened carries a high weight
  inside that condition. The Cairn stands at the pool's top weight for that reason: at its old weight it was drawn 3 times in 240 runs, and a beat that rare is a rumour.
  **A REQUIREMENT ABOUT THE PARTY's SHAPE IS KNOWN WHEN THE PLAYER PICKS, AND THE PLAYER CHOSE INTO IT, SO ITS WEIGHT IS DOING HONEST WORK. A REQUIREMENT ABOUT WHAT JUST HAPPENED IS NOT CHOSEN AND FIRES RARELY, AND THAT IS THE ONE *DO NOT GATE TWICE* IS FOR (JF §0.4, the designer's).** The Old Trapper's Camp and the Humming Obelisk each need a spec in the party, and both stay at 8.
- **A FALL NOW LEAVES A LASTING WOUND (LD, the designer's pick of *Lasting wounds*, 5 December).** The floor, the base
  heal passing him by, every relic reaching him and the zone bosses' restore stand. What no longer holds is that nothing of
  a fall outlasts its fight: a hero still down when a fight is won also takes one wound, drawn at `Run.wound_the_fallen`
  right after the return at both victory sites and read off `BattleUnit.FELL_LAST_FIGHT`, so a hero raised inside the fight
  takes none, as JE §0.5 rules for the mark. **So a Deep Gash he carries also lowers the maximum he opens the next fight
  against**, beside the base heal; **JE §0.1's *the same thing every time* holds for the health and not for the wound** — its
  kind is drawn, and a fourth fall draws none; and the end boss is fought whole in health, a hero carrying in what the third
  zone boss left (it treats each hero's oldest). The *wound* the restore bullet above takes with the mark is the fall's lost
  health. **Neither JD's three reasons above (two of the seven things priced needed a fall that lasts; every grade and
  completion figure was measured with heroes returned whole; a lasting fall lands on runs already losing, and falls breed
  falls) nor JE §0.1 were put to the designer when the system was picked**, so all four stand in LD's RULINGS OWED, beside the batch's provisional
  figures, for the balancing pass. The treatments (the Peddler, three events, every zone boss) are the answer LD builds;
  master §3e states the rule.

## STANDING RULE — BREAK IS A SECONDARY TAG ONLY (Batch FD §2, ruled by the designer)

> **No card carries BREAK as its PRIMARY. Every one that did reads `["OFFENSE", "BREAK"]` but Feint (below). BREAK
> is DEMOTED, never removed — a Break build stays visible on the draft card.**

**THE REASONING, RECORDED WITH THE RULING.** BREAK was the only one of the seven naming a
*mechanic* where the other six name a *role* — DEBUFF, DEFENSE, RESOURCE, OFFENSE, TEMPO and MARK
are all what a card is FOR. Demoting it makes the primary vocabulary uniform, and a straight
removal would have destroyed the one thing the word is on the card for.

- **30 ROWS LOST A SECONDARY AND THAT IS THE COST.** Two tags is the ceiling and BREAK takes the
  second slot, so 18 RESOURCE, 9 DEBUFF, 2 DEFENSE and 1 TEMPO are displaced (20 rows had no
  secondary to lose, 3 already read OFFENSE second). **It is cheap because a SECONDARY FEEDS NO
  CONDITION** — EZ §0c counted the primary only, so a displaced secondary moved a screen and
  nothing a rune asked. **Since FN nothing does**: no rune carries a condition at all.
- **FEINT IS THE ONE PER-CARD JUDGEMENT AND THE RULE LOSES TO A STANDING RULING THERE.** EL §2
  ruled that Feint carries MARK second, so the slot was already owned. FD's binding half is *no
  BREAK primary*; the retained-secondary half yields, and Feint reads `["OFFENSE", "MARK"]` —
  **the one card of the 54 where the demotion became a removal.** `check_el`'s pin was re-pointed
  from `["Feint", "BREAK"]` to `["Feint", "OFFENSE"]` in place, with its reason, and it still
  asserts the MARK half from its own side. **Where this rule meets an older ruling on the same
  slot, the older ruling keeps the slot and the card is named.**
- **A BREAK THRESHOLD IS UNMEETABLE AND MUST NOT BE AUTHORED.** No card can contribute one, and
  **no rune carries a threshold of any kind since FN.** `check_fd` §2 asserts the live pool holds
  ZERO tag conditions — those it holds since HP §5 read who stands — and names BREAK and OFFENSE
  separately — the two columns the demotion moved,
  which are the only two whose counts could have changed. **The prohibition outlives the shape**:
  it binds the day a threshold comes back, which is why it is still written here.
- **`Runes.RUNE_TAGS` FOLLOWS THE CARDS, RULED BY THE DESIGNER AT FE §1.** FD left it and pinned
  the population at five; **all five now read `["OFFENSE", "BREAK"]`** — `long_watch` and
  `bared_plate` live, `comet`, `seventh_bolt` and `shattered_guard` retired. **The retired three
  move with the live two**, because the reason for the ruling is that one vocabulary with two
  rules is the defect and a retired entry is kept precisely so it can be read.
  - **FOUR OF THE FIVE CARRIED BREAK AS THEIR ONLY TAG** and cost nothing — one tag becomes two.
    **`bared_plate` is the one per-rune judgement**: it read `["BREAK", "DEFENSE"]`, and its
    DEFENSE was recording a DRAWBACK that `RUNE_SHAPES` already records as `TRADEOFF`, so the
    displacement loses nothing written nowhere else. **It is not a Feint** — no standing ruling
    owned any of the five second slots, so BREAK is retained on all five.
  - **AND THE CHANGE IS PURELY FOR CONSISTENCY, WHICH IS STRONGER THAN "DISPLAY-ONLY".** Four
    documents called the table display-only. **`rune_tag_line` has ZERO callers** in `scripts/`
    and `scenes/` — the chain is `RUNE_TAGS` → `rune_tags()` → `rune_tag_line()` → nothing — and
    **no rune CONDITION reads it, because since FN there is none**: the two that existed counted
    `Classes.card_tag_primary` over the hero's DRAFTED CARDS and never touched this table.
    `check_fe` §1b asserts the inertness in both directions — the table populated, the condition
    census at zero — so the day a condition reads `RUNE_TAGS` the gate says so.

## STANDING RULE — THE COMPANION'S BLOW READS ELEVEN TERMS, NOT EIGHTY-FOUR, AND THE RULING SAID "EVERYTHING" (Batch EZ §4 — a DIVERGENCE, recorded)

> **The ruling on the Shared Hide was "the companion inherits EVERYTHING — the full hero
> multiplier block, not a share and NOT A NAMED LIST", because a list goes stale the day a
> thirteenth term is added. WHAT SHIPPED IS A NAMED LIST. This is that fact, written where the
> next batch will meet it.**

**WHY, STRUCTURALLY, AND IT IS NOT A JUDGEMENT CALL.** The hero multiplier block is **~84 terms
written INLINE inside `_resolve`'s strike loop**, interleaved with reads of `ab` (the
Ability), of `strike_target`, of `grade` and of local state built forty lines earlier. **There is
no function to call and no expression to reuse.** Extracting one is a refactor of `_resolve`
itself, and EZ's own charter forbids moving an ability, a magnitude or a constant. **SINCE LI THE BLOCK's GENERAL
TERMS ARE FUNCTIONS** — the shared door, `_blow_lead` to `_blow_ward`; Freezing Advance, which nothing writes, stays in the loop — which the
strike loop and a hero card's own blow call; the paragraph above was true when EZ ruled. **A CARD THAT DEALS ITS OWN BLOW PASSES THE DOOR** —
`_special_raw` before its resistance and armor, `_special_bd` on its Break, `_special_landed` after `take_hit` — and
`check_li` §2 reds on an arm that lands a damage figure without it; the companion's blow still calls none of it (below).

- **THE POPULATION THAT SHIPPED IS ONE THIS FUNCTION CAN BE COMPLETE OVER: the buffs the companion
  is ALREADY WEARING and has never read.** That is DK's measurement made actionable — Empower
  attached to a beast perfectly, chip and tooltip included, and paid exactly **1.0000**. Nine
  terms, read off the COMPANION so a party buff that missed the beast is honestly worth nothing,
  plus the hunter's two that are about a bond which already broke (Last Howl and Vengeance).
- **AND 76 OF THE BLOCK'S 78 ABSENT TERMS ARE UNREACHABLE BY SHAPE, WHICH IS WHY "EVERYTHING" WAS
  NEVER GOING TO MEAN 84.** DU §2 enumerated it: `_companion_hit` takes a float and not an
  `Ability` (26 ability-keyed terms cannot apply), a companion holds no engine
  (10 more), and a companion is never allocated a tree (20 more). **A term the beast cannot
  be given is not turned on by any rune.**
- **THE STALE-LIST TRAP IS REAL AND IS NOT AVOIDED HERE — IT IS NAMED.** `_shared_hide_mult` is
  ONE function and the list is in one place, which is the most that can be done short of the
  refactor. **A batch that extracts the hero block into a callable is the one that can honour the
  ruling**, and it should re-point this rune at it rather than growing the list. **LI extracted it and did not
  re-point the rune**: the door would hand the companion every term it carries, a figure for the designer, so the re-point
  is LI's NEEDS A RULING and the list stands until it is ruled.
- **AND EVERY SENTENCE ABOVE DESCRIBED A MULTIPLIER THAT RETURNED 1.0000 UNTIL BATCH GW §1.**
  `Talents.apply_payload` writes `rune_shared_hide` onto the HUNTER, as it writes every rune field
  onto the hero who wears it, and `_shared_hide_mult` reads it off the COMPANION — which
  `_do_summon` handed it in neither the cfg nor the hunter's-own-terms copies below it. **The field
  crosses at `_do_summon` now, beside `crit_bonus` and `companion_power`, and it is the ONLY
  `rune_` field that has to cross**: GW §1b traced all 120 to every line that reads them and this
  is the one whose read site takes a companion as its receiver. The others are read off the hunter,
  off a body a companion can be but for a rune no Hunter can hold, or behind a guard a companion
  can never satisfy — `has_engine` above all, because **a companion holds no engine**, which is the
  same fact the ten unreachable passive-keyed terms above rest on.

## STANDING RULE — A RUNE IS 150g, FLAT, AND SELLS BACK FOR A THIRD (Batch EZ §0, re-ruled at HK §3 by the designer)

> **Every authored rune costs 150 gold (100 until HK). Rarity is gone and price no longer signals power — a
> rune's worth is contextual, so the player pays for FIT rather than for magnitude.**
>
> **The Peddler buys back a rune nobody wears for a third — 50g at list** (`Run.RUNE_SELL_FRACTION`, written as the
> fraction), out of the bag or a hero's holding (HR §1): **selling is a decision rather than free money, and the Peddler is where a player fixes their luck, since
> the drop cannot be chosen.** A third where the pouch's items sell for two fifths, for the same reason made sharper.

- **THE PRICE IS READ LIVE OFF THE DATA, AT ONE DOOR** (`Runes.price_of`, and `Run.rune_price` / `rune_sell_value`
  with the relic discount on both halves, so the two can never be arbitraged — CT §2's reason): a rune instance rides
  the save, and one bought before a price moved sells at today's price, GS §3's rule for a rune's text one field over.

The
retired 67 keep their authored prices (50g ×1, 75g ×14, 100g ×43, 120g ×3, 160g ×6) unmoved, as the
record of what the old pool charged — **the breakdown was WRONG ON ARRIVAL and is corrected at
Batch FG §3**: EZ wrote `100g ×27, 120g ×6, 160g ×5`, and the file said `×41`, `×3` and `×6` on the
day it was written, so the TOTAL was measured and the split was not. FC's and FO's retirements
have since taken the total to 67, and HP §3's retirement of Fellowship, at the flat 150, to 68; the generated stat family keeps `TEMPLATE_PRICE` = 50, the
Common floor it already had. **Neither is a second pricing rule** — one is history and the other is
the absence of a rule. `check_ez` §0 asserts the flat price as an EQUALITY over its sixty, HF's fifteen and the crest's five, and `check_go` §0 over the nine rule engines — 150 since HK; the fifteen lineage and spine engine runes' price no gate asserts.

## STANDING RULE — A RUNE DROPS AFTER EVERY NORMAL FIGHT; A CLASS RUNE LIVES WITH ITS HERO, THE BAG IS THE CREST'S (Batch HK §1, ruled by the designer; the holdings split at HR §1)

> **One rune after every NORMAL fight, random and never chosen. A class rune or a core rune goes to the hero of its
> class, held UNWORN on him — `HERO_HOLD_CAP` of them, both kinds counted, his slots not — and a crest rune to the
> Crest or the BAG, which holds crest runes only (`BAG_CAP`). Equipping is its own act. A rune that lands on a full
> holding is shown beside it, and the player drops one to take it or lets it go; never lost silently, never sold.**

- **THE REASON IS THE DESIGNER'S, MET IN PLAY: *"I cannot tell whose rune this is."*** HK pooled every kind into one bag of
  twenty, and pooling is what lost the ownership; HR put the class runes back on their heroes (a partial revert of HK —
  an unworn rune lived on its hero until HK). **Do not re-pool them**: the nameplate's marker counts a hero's own
  holding, and a shared bag of class runes has no hero to mark.
- **THE NORMAL FIGHT IS THE `fight` NODE, AND NOTHING ELSE DROPS ONE.** An elite, a mini-boss and a boss each pay spoils
  of their own (`docs/reports/HK.md` §1). The one call is in `battle._check_end`'s victory branch, under
  `node_type == "fight"`; RunSim takes it through the same door.
- **ITS CLASS IS ONE THE HEROES HOLD, AND THE DRAW IS FLAT OVER RUNES.** `Run.roll_fight_drop` is the union of what every
  hero could be offered — `Runes.eligible_ids` for each, so every gate holds at the drop as at every roll — less what
  the heroes hold, deduped by id, one picked flat; a crest rune is one entry among the rest.
- **NOTHING HELD IS OFFERED AGAIN, AND `Run.party_rune_names` IS THE ONE LIST** — the bag, the crest, a rune waiting on a
  full holding, and every hero's runes and engine runes, worn or held. **A new roll door excludes it, and a new place a
  rune can sit joins it.**
- **EVERY RUNE IS PUT DOWN AT `Run.hold_rune`, ROUTED BY SCOPE**: a crest rune worn in the crest when its caller asks and
  the crest is free, else the bag; a class or core rune worn when its caller asks and a slot of its kind is free, else
  held unworn by `Run.hold_on_hero` on the hero of its class (`Run.holder_index`: the first who can wear it, with room
  first). The drop, a cache, a bargain, the Peddler's Buy and the event verb all route through it. **A rune no hero here
  can wear stays in the bag, kept, never destroyed** (`Run.bag_strays`).
- **A WORN RUNE IS IN NO COUNT.** The three slots, the core slots and the crest are not part of either cap.
- **A FULL HOLDING IS A CHOICE FOR A GRANT AND A WALL FOR A PURCHASE — CT §3's TWO WALLS.** A grant queues on
  `pending_rune_drops`, and the map's picks screen shows it as a row beside the pouch's swap offers
  (`map_screen._pk_road_row`, LK §2), its tiles the holding it is bound for (`Run.pending_holder`: a hero's unworn runes,
  or the bag) — give one up to take it, or leave it behind. **A purchase is refused** while that holding is full (`Run.buy_refusal`, its sentence on the row and
  the Buy), and the Sell rows are how the player makes room. **An unequip into a full holding is refused too, and a SWAP —
  one rune each way — is the way through.**
- **A HERO'S RUNE PANEL LISTS HIS OWN LISTS ONLY** (`Run.rune_rows`, `engine_rows`): what he wears and what he holds,
  each held rune with a Drop that asks twice; the bag's rows are the crest's (`party_rune_rows`).
  · **IN THREE SECTIONS, IN THE DESIGNER'S ORDER, EACH SEPARATED (IA §3): CORE — every core slot drawn, an empty one
    too — then WORN, then HELD, NOT WORN, core runes first** (`map_screen._open_rune_panel`). **THE SECTIONS ARE THE
    STATE**: no row prints a worn mark or *(held)*, because a list sectioned by state that also says the state on
    every row says one thing twice; and the panel counts what he holds once, in that section's head. The nameplate's
    ✦ count stays — the map's one glance at a holding, outside the panel. A rune moved by Equip, Unequip or Swap
    re-opens the panel in its new section. *Since LJ §2 the hero window's Runes tab holds them as cards under CORE RUNES,
    RUNES and HELD, NOT WORN, an empty slot a card reading — empty —, and one click moves a rune.* **The crest's bag is sectioned the same way since IF §3** — THE CREST (its one
    slot, drawn when empty) then IN THE BAG (each rune once, a crest rune's Equip beside its Drop; since LK §3 a card each,
    one click to wear or take off, its Drop on the card, in one window behind one door) — and so is the map's
    Kit panel (STARTING KIT, ENABLERS, CARRIED, BENCHED — CORE until IG §3; the Abilities tab since LJ §2, its ENABLERS
    headed FROM CORE RUNES); `check_if` §3 drives both. **AN EMPTY
    CORE SLOT IS A ROW, SO FEWER SLOTTED IS TALLER** (until LJ §2, whose slots are one row of cards): the panel is longest with every slot empty and the holding full,
    and a hero holding his six with a slot empty could scroll — GT §1's scroll, Close pinned, RULED at IB §0.1 (GT §1's
    block) until LJ §2 paged the held list instead; `check_gt` §1 walks every slot count. **An empty slot reads *— empty —*
    (IB §0.3): a slot does not repeat its section's head**, which already says CORE and counts the slots; HN §2.6's line
    stands in the first empty core slot only where he holds no core rune, because it says where one comes from.
- **THE NAMEPLATE CARRIES THE COUNT OF RUNES HE HOLDS UNWORN, READ OFF THE HOLDING AT EVERY DRAW** (`Run.held_count`): it
  clears when nothing is waiting and never because a menu was opened — *a count that lies is worse than none*. The bag's
  row carries the crest's own count. **A drop is announced on the map naming the hero** (`Run.last_drop`, read once),
  HO's rule that one choice is never two things with no announcement.
- **THE MIGRATION HANDS OUT THE BAG AND TOUCHES NOTHING WORN.** `Run._hand_out_the_bag` runs on every load — a no-op on a
  save this build wrote — and gives each class or core rune in a v14 bag to the hero of its class, unworn, in the bag's
  order; **a hero may open over his cap: nothing is dropped, sold or refused, and the cap binds at intake.** HK's `_bag_the_unworn`, which did the reverse, is
  deleted: run after the hand-out, it would undo it.
- **THE WAITING DROP RIDES THE SAVE AND THE MAP ANSWERS IT, SO A RESUME OWES IT NO BRANCH** — GF's rule.
- **`check_hk` DROVE HK's HALF AND `check_hr` DRIVES HR's ON THE REAL SCREENS** — a static check cannot see a drop land on a
  nameplate.

## STANDING RULE — NO PEDDLER, NO SMITH AND NO EVENT IN THE RUN'S FIRST THREE NODES (Batch HR §3 and HS §0, ruled by the designer)

> **The map generator deals no merchant, no blacksmith and no event into the first `Run.SHOP_GATE_NODES` columns of the
> run's FIRST zone. The reason is the gold — *the player will never have enough* — and THE RULING IS THE REASON, NOT THE
> FIGURE.**

- **IT IS THE RUN'S GATE, NOT EVERY ZONE'S** (`Run.shop_gated`: zone 0, columns 1..N): by the second zone the gold is
  there. A run opens with 60 gold; a rune and the smith's first pairing cost 150.
- **THE ZONE STILL DEALS ITS FULL COUNT** — six smiths, five merchants and five events into the eleven columns left, one
  of a kind a column; measured at HR §3 and again at HS §0, no board runs short (`check_hr` §3, `check_hs` §0).
- **AND NO EVENT STANDS THERE EITHER (HS §0, ruled on HR §3c's measurement): THE FIRST THREE NODES TEACH COMBAT BEFORE
  THEY OFFER SHOPPING** — fights and elites only (`Run.GATED_NODE_TYPES`). **That is the better of the two reasons**; the
  other is the gold: the generator placed events after the trade nodes, roomiest column first, so the gated columns took
  most of a zone's events, **an event pays no gold**, and with them kept out every run can pay 150 at its first trade node.
  A change to the placement order moves the figure that satisfies the reason.
- **THE BARGAIN'S BOUGHT MERCHANT IS GATED AT THE SAME NODES (HS §0, ruled)**: a player who traded a bargain's gold FOR a
  merchant is the lowest-gold case in the game, and a merchant he cannot shop at is no reward. `Run.roll_offer` drops the
  merchant from a severity's rewards there, so the option still comes and pays from what is left. **The merchant is an
  easy fight's reward (HW §2, ruled)** — **AND THE MERCHANT IS THE REWARD OF A RUNG's MILDEST DEALT SEVERITY, NOT OF
  SEVERITY 1 ABSOLUTELY (IN §2, the designer's)**: pinned to 1, it left Ruin — whose bands never deal a 1 — the one rung
  with no bought merchant, though it pays the most gold. It is no severity's row of `Run.REWARDS`; `Run.rewards_for`
  puts `MERCHANT_REWARD` behind the gold of the severity `Run.mildest_dealt_severity` reads off the rung's bands (1 on
  Wanderer and Warden, 3 on Ruin), never off the rung's name — at a gated elite, that severity's own reward.

## STANDING RULE — THE PARTY SCOPE, AND THE RUNES IT HOLDS; ITS SCREEN WORD IS THE CREST (Batch HK §4, ruled by the designer; the word confirmed in HL's brief; the runes HO §3's and HP §2's)

> **A rune scoped `party` is class-neutral and reaches every hero at once. It is worn in a slot of its own, the
> CREST, which takes no hero's slot — ONE slot, `Run.PARTY_RUNE_SLOTS`, the one constant every reader asks, so raising
> it is one edit.**

- **FIVE ARE LIVE: *TITHE*, THREE THAT READ WHO STANDS AS THE FIGHT RUNS (HO §3; HP §2, the designer's), AND *COMMUNION*, WHICH READS WHAT THE FOUR CARRY (JG §3, RE-KEYED AT JH §1).** *Tithe*:
  a hero's attack that lands Break heals whoever of the four is lowest — its words narrowed at HP §4 to what its read
  site pays. *Empty Pulpit*, *Dead Air* and *Dirge* pay a stat on every hero while no Cleric stands, while no Mage
  stands, and while a hero lies fallen; *Communion* pays one while every hero who stands wears two or more core runes. **Tithe writes the `rune_` half of a counter the one tree writes, summed at the
  node's own site** (`rune_blood_communion`): EM's charter binds a crest rune as it binds any rune, so HN's census says
  what a crest CAN put on all four and the charter says what it MAY write. The three and Communion write `dmg_taken_bonus` and
  `dmg_bonus`, unit math (`check_em.UNIT_MATH`). **Every magnitude but Communion's is RULED**: Tithe 30 (HP §0); Dirge 45% and Empty
  Pulpit 50% as HP proposed them, Dead Air 75% (HQ §1, the designer's; `check_hp` §2a holds each). **Communion 37% is derived from the floor below** (`check_jh` §1d), and it is a payload's figure, as Dirge's and Dead Air's are (JH §0.2, the designer's): **a figure in the payload rides the save as built, and the day the pool wants figures a re-tune reaches in a saved run, that is a change to five runes, not a difference in one.** *Fellowship* is
  RETIRED (two bullets down).
  · **TITHE PAYS FOR BREAK THAT LANDED, AND NOTHING FOR A BLOW THAT LANDED NONE (IR §1d, the designer's).** Its share is of the
    Break the meter took, and a floor of 1 on a share pays only when there is something to share: a Broken body, the Deadened
    bargain and a blow its Constitution rounds away heal nobody.
  · **A SPLIT DISTRIBUTES WHAT IT IS GIVEN AND NEVER MULTIPLIES IT. THE SHARES SUM TO WHAT IS SPLIT, FOR EVERY AMOUNT AND EVERY
    COUNT OF BOUND BODIES (IS §3a, the designer's).** Each share rounded and floored at 1 billed four bound heroes 4 for a
    1-damage blow; flooring nothing would make a blow under the bind count cost nobody anything — a gift, and the side that
    deals more small blows is the warband. **Integer-divide, then hand the remainder out deterministically** (to the body it
    fell on, then in order; never a roll): `battle._split_shares` is every split in the game — the Unity blow, its recoil and
    its bleedout, and Blowback's, which nothing writes — and `check_is` §3a asserts the invariant, never a number. A new split
    is that function.
  · **A RUNE PAID WHILE A HERO IS MISSING IS PRICED BY WHAT IT REPLACES, AND ITS WORTH OVER A FIGHT IS THE STATE'S
    (HQ §1, the designer's).** Dirge's three at 1.45 out-damage four at 1.00, and it LOWERED falls and lengthened runs
    (party A 0.74 → 0.67 a normal fight, depth 19.4 → 22.3): **a dead hero still cannot act, cannot heal, and lengthens
    the fight, so Dirge farms nothing — do not cap it as if it did.** Dead Air is that logic applied honestly: the Mage
    carries 41–46% of the damage, full replacement is 69–85%, and at 75% *the three who are left do the work of four*
    (50% half-replaced him for no reason). How often a condition holds sets what a rune is worth over a fight — Dead
    Air 0.35–0.61 of a bare 10% at 75%, no fall and no depth moved (`docs/reports/HQ.md` §1); Empty Pulpit's 2% of a
    won fight's damage taken — and that is a property of the state, not of the figure: watched, never tuned on.
  · **A CONDITIONAL EFFECT IS WORTH ITS MAGNITUDE TIMES ITS UPTIME, AND THE UPTIME IS READ ON THE POPULATION THAT FINISHES RUNS (JF §0.3, the designer's).** Dirge at 45% over 1.7% of turns is worth about eight-tenths of a percent. With no crest worn, on runs that finish, of all hero turns: the reference four at Wanderer, 55 runs of 60, Dirge 1.7%, Dead Air 0.8%, Empty Pulpit 0.3%; the incumbent at Ruin, 57 runs of 60, Dirge 0.8%, Dead Air 0.4%, Empty Pulpit 0.3%.
    On the reference four at Ruin, which finishes none of 60, the same three hold 18.0%, 9.4% and 1.8%. A hero turn of a lost run holds them four to thirteen times as often as one of a run that finishes, at Wanderer and on the incumbent at Ruin, on five lost runs and three; lost runs are few, so six to eight held turns in ten still fall in runs that finish. At Warden, where five finish, the table cannot tell them apart. **So no figure moves: no magnitude fixes an uptime that small, and the crest's cap is one, so taking one
    costs the slot.** The next crest rune is priced this way before it is authored, against the table of record, `docs/reports/JF-uptimes.tsv`, which reads every condition the pool held at JF by rung with no crest worn, `docs/reports/JG-uptimes.tsv`, which reads the cores, and `docs/reports/JH-uptimes.tsv`, which reads the shipped shape on the union a wearer rolls and on the one the pool rolls. *The product is a gross, not a price (the batch's sentence, beside the designer's rule).*
  · **PRICE A RUNE AT THE FIGHT, NOT THE RUN (JH §0.5, the designer's).** Sixty runs resolve a modifier that lands on every bargain and cannot resolve a rune that pays on nearly every hero turn, as JG's did: **the unit of the reading is the unit the thing acts on.** Each run's first fight is one node on both sides, and there the reference four wearing JG's Communion ended it 1.27 to 1.72 hero turns sooner and dealt 6 to 11% more a hero turn, each past four errors, where against the none of JG's own HEAD, whose pool did not hold it, not one of twelve readings of falls, depth or finishes passed two (`docs/reports/JG-fight.tsv`, and the run's `JG-crest.tsv`). **So a crest rune is read at the fight first, and the run is read second, for the record.** *(The batch's reading, JH §2:)* a condition no hero can meet in his first fight cannot be read there, because the arm plays it line for line as the none does; such a rune is read at the first fight it pays in, against a none whose dice match the arm's until then — for a rune already in the pool, its entry struck (`docs/instrument-rules.md`, the die shift's rule).
  · **THE POOL IS THREE PARTS INSURANCE AND ONE PART A RUNE, AND NO MAGNITUDE FIXES A CONDITION (JG §1.1, the designer's).** With no crest worn, on the reference four at Wanderer, on the 55 runs that finish, of all hero turns, and each product the batch's arithmetic off `docs/reports/JF-uptimes.tsv`:
    a blow lands Break with a hero below full, Tithe 42.7%, 13% of a Break blow at its figure and about 2.8 health a hero turn; a hero lies fallen, Dirge 1.7%, 0.77%; no Mage stands, Dead Air 0.8%, 0.6%; no Cleric stands, Empty Pulpit 0.3%, 0.16%. Tithe reads 43 to 45% over every run on that party, and 33 to 35% on the incumbent.
    **THREE OF THE FOUR KEY ON A HERO BEING DOWN, AND A HERO BEING DOWN IS RARE IN A RUN THAT FINISHES. TITHE IS THE ONE THAT WORKS, AND IT WORKS BECAUSE WHAT IT WAITS FOR IS A THING THAT HAPPENS.** So the three keep their figures, stay as insurance and stay on TO WATCH IN PLAY with their uptimes, and the pool's next rune keys on what the party does rather than on what has gone wrong.
  · **THE CAP STAYS AT ONE (JG §1.2, the designer's).** A second slot is machinery nobody has walked, the bag and the crest strip at two. **WIDEN THE SLOT WHEN THE POOL IS WORTH FILLING, NOT BEFORE.**
  · **TITHE's READ SITE WAITS ON THE TALENT's OWN BATCH (JG §1.3, the designer's).** It is *Breaking Heals a Hero*'s site, and the talent owes its own measurement first, so it is neither split nor rebalanced before that batch. No letter is assigned; FOUND AT HP in `docs/state.md` holds the item.
  · **A NEW CREST RUNE's MAGNITUDE × UPTIME CLEARS 5% ON THE POPULATION THAT FINISHES RUNS, OR THE CONDITION IS TOO RARE AND THE RUNE DOES NOT SHIP (JG §1.4, the designer's).** The floor is derived from the pool's own two ends: Tithe's product is about 13%, Dirge's 0.77%, and 5% sits between the one that works and the three that do not, reachable at 25% uptime and 20%.
    **IF THE FIGURE THE FLOOR DEMANDS IS ABOVE 75%, THE POOL's LARGEST, THE CONDITION IS TOO RARE AND THE ANSWER IS A DIFFERENT CONDITION, NOT A BIGGER NUMBER.** *(The batch's reading, JG §3:)* the population is the two rows JF's worth rule names, the reference four at Wanderer and the incumbent at Ruin, and the figure answers to the lower. The two ends are in different units, Break healed and damage dealt, so the floor is a rule of thumb between them and the product stays a gross.
    **The floor does not replace the relation above it**: a conditioned rune still pays beyond the bare writer of its effect (HP §5), so on strike damage, where the tree writes 10%, a condition that holds half the time or more has a quotient the relation refuses. **There the relation sets the figure and the floor stands beside it as a minimum (JH §0.6, the designer's)**: 25% uptime at 20% is the case both rules allow.
  · **THE TWO READINGS ABOVE — A RUNE PRICED AT THE FIGHT, AND A NEW CREST RUNE's FIVE PERCENT — ARE SUPERSEDED IN THEIR READING AT JO §0, BY THE DESIGNER's FLOOR, AND RECORDED RATHER THAN DELETED** (`docs/ways-of-working.md`:
    balance is the designer's, judged by playing, and no batch runs a balance drive): no batch takes either reading; a new crest
    rune's uptime is the designer's to judge by playing, and the five percent stands as the designer's own bar for it.
  · **COMMUNION READS WHAT THE FOUR CARRY: WHILE EVERY HERO WHO STANDS WEARS TWO OR MORE CORE RUNES (JH §0.1, the designer's: one key, one shape, authorized).** `heroes_all_hold_cores` counts the core runes each hero who stands has slotted, the list the spawn reads off the member (`Runes.held_engines`). **The condition's writers are the map's: `Run.awaken`, `Run.toggle_engine` and the swaps — and in a sim `Run.hold_rune`, whose bot asks it to slot a core it is handed — read at the spawn. A fight keeps what it opened with (GM §2), so inside one only a fall and a rise move it, and those two doors are where it is re-read.**
    **It pays every party that builds for it, and it rises through a run** — and only those: in about half the runs a hero never slots a second core and it pays nothing (the state's crest pool, JH's ruling 6, accepted at JJ §0). On the shipped key with no crest worn, on the union a party wearing it rolls (its own entry struck, the die shift's rule), on the runs that finish, 18.6% on the reference four at Wanderer and 13.5% on the incumbent at Ruin, 2.2, 9.2 and 38.2% by zone on the first (`docs/reports/JH-uptimes.tsv`). **Its figure is the worth rule's quotient on the lower row, a whole percent up**, past the bare 10% and inside the pool's range. **ITS ONE IMPURITY, NAMED BESIDE IT (JH §0.1, the designer's): IT PARTLY KEYS ON A FALL.** It switches on when the one hero short of a second core goes down, about a point of its 18.6%, 5.6% of its uptime on the row the designer read, and that is accepted; on the harder rungs, where heroes fall, it is up to a third of the uptime (the state's crest pool, JH's ruling 7, accepted at JJ §0). *Every hero holds a core* holds on every hero turn of every cell, because each takes one at class selection, and JG's named core was no party's uptime (19.6, 99.7 and 14.7% by party); `heroes_hold_core` stays a door no live rune carries.
- **A CONDITION ON THE FOUR IS READ AS THE FIGHT RUNS, BECAUSE READ AT THE SPAWN IT WAS A CONSTANT (HP §1, ruled; HO §3c
  found it).** The draft seats exactly one of each class — four picks from a roster of four — and a hero who falls in
  a fight that is WON stands again when it ends, so every fight a run played forward OPENS with one of each class, all
  standing: read once, `heroes_include_class` and `heroes_all_standing: true` always held and `heroes_lack_class`,
  `heroes_all_standing: false` and any `heroes_class_count` but one never did, and a rune on one of them paid a
  quitter and nobody else. **The standing of the four moves only inside a fight, so that is where it is read.**
  · **THE CONTINUOUS HALF WAS CHOSEN OVER THREE OTHER ANSWERS, AND THE REASON TRAVELS WITH IT (HP §0, ruled by the
    designer) — DO NOT RE-PROPOSE THEM.** It fixes all three runes rather than one, rescues HL's whole door instead of
    routing around it, and makes the runes better than they were written: *while no Cleric stands, every hero takes
    less* is a moment in a fight; *you recruited without a Cleric* was a choice in a lobby. **The three it was chosen
    over**: a roster that can leave a class out (not a batch — at least four standing rules rest on one hero a class);
    the fallen staying down between fights (a difficulty ruling of its own, answered at JD §0.1: a fall does not last; and it made only the fallen
    rune real); and leaving the runes unauthored. `docs/reports/HO.md` §3c prices all four.
  · **THE RE-READ IS LOAD-BEARING FOR THE CREST POOL, NOT A CONVENIENCE (IA §0.2, the designer's).** Three of the four
    live crest runes — Dirge, Dead Air, Empty Pulpit — are COMEBACK runes: every fight opens with all four standing, so
    each pays only after a fall, and only because the condition is read again at every death. Read once at the spawn
    they would never pay. **A batch that narrows the re-read deletes three runes in silence.**
- **THE LIVE DOOR (HP §1).** `Talents.LIVE_KEYS` are `heroes_include_class`, `heroes_lack_class`, `heroes_class_count`,
  `heroes_hold_core`, `heroes_all_hold_cores` (JH §0.1, the one key the designer authorized) and `heroes_all_standing`, both values — **every key on who stands**. **`heroes_hold_core` joined
  them at HQ §1 (ruled)**: nothing in the battle writes an engine's slot (GM §2), but the key counts the heroes who
  STAND, so read once it went on paying after its only holder fell — stale for the reason the other four were, and
  **four live keys beside one stale one is a trap for the next author**. The re-read hands each hero's slotted engines
  with his standing (`battle._live_party`), the list the spawn reads off the member: without them the key read no engine
  at any door, so the change was not the one line it was priced at. A payload whose condition carries a live key is
  LIVE: the spawn does
  not stamp it (`Talents.LIVE_DOOR` in the ctx), the battle writes it on the built heroes once the fallen are laid
  down (`battle._open_live_payloads`), and re-reads it at every death (`unit._die()` → `died_cb`) and every revive
  (`BattleUnit.revive()` → `revived_cb`). **Those are the only two writers of `dead`, so the pair is every door a
  hero's standing changes through** — a resumed fight's fallen are laid down through `_die()` and are its opening, never
  a switch. A live condition's other keys — `has_node`, `owns_ability` — are weighed once, at the spawn.
  · **THE REVERSAL RECOMPUTES, IT NEVER SUBTRACTS.** Each field a live payload touches keeps its value from before any
    live payload wrote it (`_live_base`) and is set to that base plus every live payload on it that holds now, in the
    order they were registered — so a cycle returns the figure bit for bit, where a subtraction off a relic's 0.10
    leaves 0.09999999999999998 (`check_hp` §1d). A field another writer moves between two reads keeps that move.
  · **A SWITCH MID-FIGHT OWES ITS OWN LINE IN THE LOG, BOTH DIRECTIONS** — GX's rule for a worn rune that pays nothing
    never met a rune that STARTS or STOPS paying — in the roll call's shape (`LIVE_ON_TAIL`, `LIVE_OFF_TAIL`), and the
    roll call says a live rune whose condition does not hold as the fight opens pays nothing *until it does*.
  · **THE HERO SHEET STAMPS A LIVE PAYLOAD AS THE OPENING WOULD** (it hands no `LIVE_DOOR`), so the sheet shows the
    figure the fight opens with.
- **A LIVE PAYLOAD CARRIES A STAT ON A FIELD READ FRESH AND NOTHING ELSE, AND ANYTHING ELSE IS REFUSED LOUDLY WHERE IT IS
  AUTHORED (HP §1b).** A field read fresh at its read site is reversible — change the number and the next read sees
  it — and a field consumed once is not. **`Talents.LIVE_FIELDS` and `Talents.CONSUMED_FIELDS` partition HN §3a's
  twenty-eight every-hero fields, DERIVED at the read sites** (seventeen fresh, with the four `rune_` twins summed
  beside them; eleven consumed, each carrying where — a companion's summon copies six of them — and HN's party-wide
  stamps refused beside them). `Talents.live_refusal`
  is the one answer, and it refuses a card, an ability's figures, a live condition nested in an `also` or `upgrade`,
  and a field on neither list. **It is asked where the table loads (`Runes._load`, which `push_error`s) and wherever a
  payload is applied**, so a refused payload is paid by no route and says so. **A field joins `LIVE_FIELDS` only once
  it is derived** at every line that reads or writes it (`check_hp` §1b: no line writes one after the spawn).
  · **A RUNE THE GAME CANNOT PAY IS NOT OFFERED (HR §0, ruled — left open at HQ §5).** `_load` reports a refused entry
    and KEEPS it (a save may hold one), and **`Runes.eligible_ids` skips it (`Runes.is_refused`, asking
    `Talents.live_refusal` of the entry as it stands)**, as do the three lists that say why an offer is short — so no
    drop, cache, bargain, counter or event hands one over, and none is named as waiting on a card. There is no reading
    where offering it is better: a drop, a slot or 150 gold spent on nothing. **A new roll door reaches the pool through
    `eligible_ids` and inherits it; one that does not owes it.**
  · **AND WHAT IT SAYS TO A PLAYER IS A PLAYER'S SENTENCE (HQ §1, the words ruled at HR §0).** A worn rune's payload
    rides the save as it was built, so a payload a later build refuses can still arrive with a save — the one route
    left, and **the roll call's tail (`LIVE_REFUSED_TAIL`) is its net** (*it cannot work as written, so it pays
    nothing this fight*): it speaks no word of the door's — no *payload*, no *refused* — and the reason goes to
    `push_error`, which the developer reads (`check_hp` §1c holds both).
- **A CREST RUNE THAT CLEANSES CANNOT BE WORTH THE CREST'S SLOT (HP §3, ruled by the designer; the finding outlives the
  rune).** **HERO-SIDE DEBUFF SUPPLY IS 0.296 A ROUND** (HO §3b: seven statuses from enemy abilities, two from
  bargains, no hard control able to land on a hero at all). **A crest rune that cleanses cannot be worth the crest's
  slot at any number** — four cleanses a round is thirteen times demand, and 1 is already the floor of *each hero, each
  turn*. **The cleansing layer it deletes is worth 1.9% of damage taken**, and for that it made Unburden, the Returned
  Burden rune, two talents, the Medic core rune and four cards redundant. **Fellowship is RETIRED, not re-shaped**:
  kept on ET's contract with its string, its payload and its `rune_field_medic` read site, which a saved run wearing it
  still pays; no door offers it. The shape cannot be fixed by tuning, so a cleansing crest rune is not re-proposed until
  the supply it answers is. **A SAVE THAT HELD IT LOADS WITH IT — HP's BRIEF SAID *WITHOUT*, AND THE BRIEF WAS THE ERROR
  (confirmed at HQ §1, the designer's)**: loading without it would have overturned FO §2 for this one rune and changed a
  retired entry's payload. It is not a reversal of anything, and `data/runes.json` still counts it.
- **A HOLE IN THE FOUR IS PAID IN A STAT ONLY WHERE A STAT STANDS IN FOR THE CLASS (HO §3d, the designer's).** *No
  Cleric* pays mitigation for the healing that is missing and *no Mage* pays damage for the burst, a family of two by
  intent. **A *no Warrior* and a *no Hunter* crest were designed and CUT, and are not re-proposed**: a Warrior tanks by
  being targeted and a Hunter works through marks, Focus and companions, so neither hole has a stat that substitutes
  for it, and a number standing in for a mechanic is a rune that reads nothing.
- **A RUNE THAT READS WHO STANDS SAYS WHEN IT READS IT (HO §2, ruled; re-pointed at HP §1)**: a live condition says
  *while* — *while no Cleric stands* — and a condition read once, as the fight opens, says so (*as the fight opens*,
  *enter a fight*). **Since HQ §1 every key on who stands is live, so every such rune says *while*.** `check_hp` §2e
  asks every rune that carries a key.
- **IT WEARS NO MARKER ON ITS NAME (HO §3f, ACCEPTED AT HP §0 with the words beside it, the designer's), AND EVERY
  SURFACE THAT OFFERS IT IN ONE HERO'S NAME SAYS WHOSE IT IS.** A roll asks a hero, so a crest rune reaches the
  Peddler's counter in somebody's row, a cache in somebody's triple and an event in somebody's hands: each asks
  `Run.rune_for_label` (*for the crest*), the door the victory card, the picks screen's no-room row and the Sell rows already asked,
  and a crest rune worn at a cache's pick is announced. **A new surface that offers a rune rolled against a hero asks
  that door** (`check_ho` §1).

- **"PARTY" IS RETIRED FROM PLAYER-FACING TEXT, SO THE SCOPE KEEPS ITS NAME IN CODE AND THE SCREENS SAY *CREST*** (the
  designer's word, confirmed in HL's brief). The scope string `party` is an identifier, as the event
  target the text standard's §4.9 names is, and the slot is saved under `crest` so no string a sweep reads spells it.
- **ITS PAYLOAD REACHES EVERY HERO, AND THAT IS THE ONE PARTY-LEVEL DOOR THE GAME HAS.** The battle applies a worn crest
  rune's payload to each of the four through `Talents.apply_payload`, where every rune's is applied — a live one
  through the live door above — and the hero sheet mirrors it. **HERO, NOT ALLY**: it is stamped on the four, and no
  companion exists yet at the spawn — the first structural reason (the text standard's §4.9b). **Little in the game reads the party whole** — two
  talent stamps a rune can feed, two engines' wiring and the relics' hooks, which it cannot; every card and rune reads
  one hero — so what a crest rune could read beyond a stat or a card on each hero is the census in
  `docs/reports/HK.md` §4b, and **a crest rune that needs more than that owes new machinery before it is authored.**
  **HK's third door is built, both halves**: a payload's `condition` reads the four through `ctx.party`
  (`Talents.party_condition_met` — a class present, absent or counted, a core rune carried, all standing) at the
  spawn (HL §6), and the live keys are read again at every door as the fight runs (HP §1). **The standing reading is
  CONFIRMED at HN §2 (the designer's)**: the roster reading would make `heroes_all_standing` meaningless and turn every
  key into a recruitment choice made once — so a fallen hero switches a live crest the moment he falls and back the
  moment he is raised.
- **WHAT A CREST PAYLOAD CAN WRITE IS HN §3's CENSUS (`docs/reports/HN.md` §3), AND A CREST RUNE IS AUTHORED AGAINST
  IT** — a live one against its read-fresh rows alone (the bullet above). A `stat` payload adds its value into the
  spawn's config under ANY key and checks none, so two shapes do not do what a stat says: **a key the unit does not
  declare is DROPPED** in silence, and **a party-wide stamp takes the best holder's figure ONCE** (We Do Not Break, Heal
  More When Low), so four copies pay one. **THE THIRD IS CLOSED (HO §0, ruled): A PAYLOAD ADDS TO A DEFAULT IT USED TO
  REPLACE.** A hero's config carries every numeric default the unit declares that is not zero, before any payload —
  `BattleUnit.hero_spawn_defaults`, DERIVED off the declarations and handed over in `Classes.hero_config`, never a
  second list, so a field declared later is carried by doing nothing; Holy Conduit ADDS its share where it set the
  total; and the parry sentinel is carried as the hero's baseline. **A field the spawn re-derives after the payloads
  is still overwritten** — a second resource's ceiling for the hero whose core rune installs one, health, a battle
  modifier's multiplier while one is armed. A condition's keys are ANDed and one key cannot appear twice;
  `heroes_class_count` reads a named class. A card a crest grants lands on the battle's copy of every hero, every
  fight, priced in his own resource. `check_hn` §3 and `check_ho` §4 drive each.
- **IT IS OFFERED THROUGH EVERY ROLL, TO ONE HERO AT A TIME — AND NEVER IN A HERO'S OWN PICK OF THREE (HW §1c, ruled: a
  class rune draft is not a roll).** The elite's rune cache and the bargain's rune are one hero's draft of his class, so
  `Run.roll_rune_candidates` leaves the crest's runes out by name (`Run.crest_rune_names`), `Run.rune_choice` repairs a
  triple queued holding one, and the bargain pays a hero who has a class rune left. `Runes._scope_ok` passes it for every hero, so the drop's
  union holds it once and the Peddler excludes what is already on his counter, lest two heroes be offered one rune.
  No gate withholds one and no roll reads its condition, so a crest rune is offered whether or not its condition
  could hold for these four.
- **`check_hk` §4 DRIVES EVERY DOOR WITH A FIXTURE, NEVER WRITTEN TO THE FILE** (GK's empty engine slots, GO's filling
  them), **`check_ho` §1 DRIVES THE SAME DOORS WITH TITHE, AND `check_hp` §2 DRIVES THE THREE LIVE RUNES THROUGH A REAL
  DROP, THE BAG'S OWN DOOR AND A REAL FIGHT IN WHICH THEIR HERO FALLS AND IS REVIVED.**

## STANDING RULE — LOYALTY IS GOVERNED BY A CONVERSION, NEVER BY A CEILING (Batch ER, ruled by the designer)
> **The designer has ruled that Loyalty does NOT flatten. Above nominal the meter CONVERTS: each
> stack stops adding to the term it was adding to and adds to something else, on the shape Focus
> already uses. Below nominal nothing changes and the ACCRUAL is never touched.**

**BUILT AT BATCH EU. THE CURRENCY IS THE PACK BOND BOON'S OWN GROWTH AND THE POINT IS 8.**
`BOND_CONVERT := 8` beside `BOND_STEP`; `_bond_convert()` is the one place the split is decided
(`focus_convert()`'s counterpart) and `_bond_paid` / `_bond_converted` are its two halves. **Below
the point NOTHING MOVED**; above it a stack stops adding to `_comp_dmg_mult`'s strike step and
feeds `_bond_mult` a second time. **The measurements are live in `docs/reports/EU.md` with their n
and their standard error — do not quote a figure from here, there is none.**

- **WHY 8 AND NOT THE NOMINAL 5, WHICH IS THE ONLY MAGNITUDE THIS BATCH CHOSE.** Loyalty arrives
  at 10.08 ±0.12 with the rows a single rung-1 clear opens and 6.64 ±0.09 untalented (ER §6), so a
  split at 5 converts most of a typical meter and a split at 8 bites only the tail that
  over-arrives. **AND 8 IS KINDRED'S OWN THRESHOLD**, so no point below it can put a row-8 node on
  the far side of a phase change the player never chose.
- **THE FOUR RAW-STACK READERS AND THE THREE GIFTS DO NOT CONVERT, AND THIS IS THE THING MOST
  LIKELY TO BE GOT WRONG.** Unleash, Primal Surge, Last Howl and Bring It Down COUNT stacks; the
  split changes what a stack PAYS. A batch that re-points one of them at `_bond_paid` changes the
  game's largest single Loyalty payout silently — `check_eu` §2 casts all four to stop it.
- **A FUNCTION CAN HOLD BOTH HALVES AND TWO OF THEM DO.** `_ghost_hit` reads the paid half for its
  strike step and the WHOLE meter for Aguila's armor pierce; `_companion_strike` likewise for
  Canis's Bleed. One variable serving both silently converts the gift.
- **AND THE MIRROR IS A READ SITE TOO.** `_bot_boon_worth` recomputes `_bond_mult`'s curve so the
  bot can price a swap it has not made; ER §1d's payout table omitted it and EQ §1's census caught
  it. Leaving it behind would have made the bot under-value exactly the deep bonds the conversion
  pays most for.

- **WHAT THIS RULES OUT, BY NAME.** The four shapes `docs/reports/EQ.md` §2 priced — diminishing
  above nominal, a soft cap, a hard cap at twice nominal, a hard cap AT nominal — **are all off the
  table as governors of this meter.** A later batch proposing one is proposing to overturn this.
- **WHAT MAKES THE CONVERSION SAFE WHERE A CAP IS NOT, AND IT IS THE ACCRUAL.** A conversion writes
  nothing into `_gain_loyalty` or `_loyalty_cap`, so **the thresholds Kindred read at 8, Lone Bond at 6 and None Left Behind at 5
  stand untouched** (the three nodes are deleted; their read sites stand, dormant). Every threshold reader and every raw-stack
  reader — Unleash, Primal Surge, Last Howl, Bring It Down — is untouched **by construction**, not
  by care. That is the whole reason the shape was ruled and it is the property to preserve.
- **AND THE PORT OF FOCUS'S SHAPE IS NOT A PORT OF FOCUS'S SAFETY. THIS IS THE TRAP.** Focus's
  conversion has a **zero loss column for two reasons Loyalty has neither of**: its first half
  SATURATES (crit chance stops paying at +50%, so the converted stacks were buying nothing), and
  its RATE is untouchable (`FOCUS_STEP` is a const no node modifies — **Deep Focus moves the SPLIT
  POINT, not the rate**). **Loyalty's first half does not saturate and every one of its rates had a
  node on it** — `_bond_step` was raised by Absolute Devotion, doubled by Ancient Pact and raised
  again by a rune; the strike step was raised by Wild Communion and a rune. The nodes are deleted and both runes (Deep Bond, Shared Wild) retired, so the read sites stand dormant. **So a conversion here
  DOES cost the payout readers something, and what it costs is measured rather than assumed.**
- **THE CONSEQUENCE FOR HOW IT IS BUILT: MOVE THE SPLIT POINT, NEVER THE RATE.** That is Deep
  Focus's shape and it is the half of the precedent that transfers. **A node or rune that steepens
  the converted half re-creates the over-arrival on the other side of the split**, which is what the
  ruling exists to stop.
- **NOMINAL WAS NOT A LIVE NUMBER AND `BOND_CONVERT` IS — BUT THEY ARE DIFFERENT NUMBERS AND THE
  INSTRUMENT KEPT ITS OWN.** The 5 in `battle.CY_METERS` means *where the boon reads x2*, which is
  still true and is still what every arrival figure from EQ, ER and EU is quoted against.
  **`CY_METERS` WAS DELIBERATELY NOT REPOINTED AT `BOND_CONVERT`**: re-denominating it would have
  silently broken comparability with every prior measurement of this meter, and the two numbers
  answer different questions. The header there names both so a later reader cannot conflate them.
- **THE TWO EXISTING CLAMPS ARE PART OF THE DECISION, NOT BYSTANDERS.** `BOND_MITIGATION_MAX` 0.75
  and Savage Presence's taunt clamp of 1.0 both read `_bond_mult`. **A conversion that caps
  `_bond_mult` at nominal puts both out of reach at every talent depth**, which by AR §4's rule
  makes them dead constants rather than governors; a conversion that FEEDS `_bond_mult` makes both
  bind harder. **THE SENTENCE IS OWED AND HERE IT IS: EU FEEDS `_bond_mult`, SO BOTH CLAMPS BIND
  HARDER AND NEITHER BECOMES A DEAD CONSTANT.** That is the branch ER §1f called "the clamps do
  more work rather than less", and it is the opposite of what the four flattening shapes would have
  done. **How much harder is measured, not asserted** — `docs/reports/EU.md` §4 carries the binding
  rate of each of the three limits before and after, at all three loadouts. **AND "BIND HARDER" HAS
  A FAR SIDE THE SENTENCE DID NOT CARRY: a clamp that binds on every stack has stopped governing
  and started confiscating.** Both of Ursus's are saturated at every reachable rows=9 loadout, which
  is what EV §1 exists to answer.
- **AND A CONVERTED STACK NEVER PAYS NOTHING (BATCH EV). THIS IS THE CLAUSE THE CLAMP SENTENCE
  ABOVE MADE NECESSARY.** The clamps binding harder is the good half of feeding `_bond_mult`; the
  other half is that a clamp which is already FULL takes a stack and returns nothing for it.
  **EU measured it: at rows=9 a Beastmaster fielding Ursus lost 40.2% of his companion's strike
  step and gained exactly zero.** So **when a converted stack would pay into a saturated clamp, it
  pays the strike step instead** — exactly as it would have below the split.
  · **IT LIVES BESIDE `_bond_convert`, AND THE REASON IS THE SAME ONE.** `_bond_fallback()` is the
    one place the decision is made, and **BOTH HALVES READ IT FROM ONE CALL** — the count is added
    to `_bond_paid` and subtracted from `_bond_converted` — so they stay disjoint and still sum to
    the whole meter **by construction rather than by care**. A saturation test in one half and a
    payment in the other is how a stack comes to pay both.
  · **IT IS PER STACK, NEVER PER HERO.** The clamp saturates partway up a meter, so within one
    battle the early converted stacks stay and the later ones fall back. **And the window in which
    a converted stack is worth anything is ONE STACK WIDE** at the deep boon step — a fallback one
    stack greedy takes a stack the cover was still spending, and one stack shy leaves the whole
    loss on the floor. Both look identical in the source.
  · **THE SATURATION POINT IS DERIVED FROM THE CLAMPS, NEVER WRITTEN DOWN**, and the LATER-BINDING
    clamp governs: a stack comes back only when it is worthless to EVERY consumer of that kind's
    boon, not to the first one that filled. **Only Ursus has a saturation point at all** — the
    wolf's and the eagle's boons are spent unclamped, so nothing of theirs ever falls back, and
    that is a measurement rather than an omission.
  · **AND THE SCOPE IS A SATURATED CLAMP, NOT "PAYS NOTHING".** A kind the hunter cannot reach pays
    nothing too, and **Aguila's party crit overshoots a probability ceiling harder than either of
    the bear's clamps binds** — 58.7% of live-boon rolls at rows 1–9 are already at total crit 1.0,
    and **60.3% of every point the eagle delivers there lands above the ceiling**.
    **Neither falls back**, because neither is a clamp on the boon: the eagle's ceiling is shared
    with every other crit source, so whether a stack is wasted depends on the attacker, the ability
    and the target. **Both are reported in `docs/reports/EV.md` (§1 and §2) and ruled on nowhere.**
- **AND THE CONVERSION MUST BE LEGIBLE WHERE FOCUS'S IS.** `unit.gd`'s nameplate prints both halves
  of Focus side by side (`Focus %d (+%d%% crit / x%s)`), which is why a player can see the phase
  change. **EU'S COUNTERPART IS `_stamp_loyalty_chip`'S FOURTH LINE**, which names the point at
  EVERY depth and counts the converted stacks once there are any — printed BELOW the point as well
  as above it, because a phase you only learn about by crossing it is still a surprise and Focus's
  nameplate shows its second half at zero Focus. **The chip's strike figure reads the PAID half**:
  a chip still multiplying by the whole meter would print a bonus the blow does not have, which is
  worse than the silent phase. **A silent second phase is a stat nobody knows they have.**

## STANDING RULE — A RETIRED PIECE OF CONTENT IS KEPT, AND SAID TO BE KEPT (Batch EO §3, the Melted Armor contract)

> **Retiring content means it stops being OFFERED. It does not mean the entry is deleted, and it
> does not mean the suites stop driving it.**

**THE PRECEDENT IS MELTED ARMOR**, whose `data/glossary.json` entry says outright that nothing in
the game applies it and why — `docs/text-audit.html` calls that the most honest string in the
game. EO §3 retired twelve runes on the same contract: each keeps its entry in `data/runes.json`
with a `retired` string naming **what is lost**, `Runes.config` / `build` / `display_name` all
still resolve it so a saved run holding one keeps working, and `Runes.eligible_ids` — the one
door both offer paths use — skips it.

· **THE FILTER GOES AT THE SINGLE DOOR, NOT AT THE CALLERS.** Both rune offer paths (`generate`
  and `run_state.grant_rune`) reach the authored pool through `eligible_ids`; one `continue`
  there retires a rune at every ROLL without touching either caller — a queued triple is re-asked at its answer by `Run.rune_choice`, which no roll reaches;
  `grant_rune` falls back to `generate_rune`.
· **ASSERT THE RETIREMENT IN BOTH DIRECTIONS.** `test_runes` now says a retired entry must roll
  for NOBODY and a live one must still roll for its own spec. **An exemption arm instead would
  read green on the day the whole file stopped rolling** — the same shape `check_em` §4 was
  inverted to avoid at EN §6.
· **A SUITE THAT TESTS WHETHER A CLAUSE PAYS MUST WALK `Runes.ids()`, NOT `eligible_ids`.**
  `test_rune_battle` drives every authored spec rune through a live battle; walking the offer
  pool stops driving all twelve on the day they are retired. **It does not fail silently — armed,
  the control reads 17 failures, because the clause assertions name specific runes and values.**
  **The hazard is the REPAIR:** the two ways to green are to walk the authored set, or to delete
  those twelve runes' clause assertions, and the second is silent and is the tempting one.
  **Kept content that nothing drives is content that rots**, and the whole point of keeping it is
  that a later batch can point something at it again.
· **A COUNT DERIVED FROM THE LIVE POOL SURVIVES THE NEXT RETIREMENT; A LITERAL DOES NOT.**
  `test_runes`'s grant loop asked for the literal 4 every spec was authored and read nine
  failures the moment some specs kept 2. It asks for the number that survives now.
· **AND A REPLACEMENT KEEPS THE RETIRED RUNE'S READ SITE (Batch FO §2, the Split Tongue
  precedent).** The Wide Watch was retired at FO because **Overkill already kept his Focus whole
  through a kill** — the rune sat one `elif` ABOVE the arm that clamps, so a holder of both got
  exactly nothing and the node's own log line could never print. **That node went with the twelve
  trees at FX, and FY RULED THAT THE RUNE STAYS RETIRED FOR THE REASON THAT IS LEFT: the Shared Mark
  holds its place** (the designer). **A RETIREMENT STRING RECORDS THE REASON THAT HOLDS NOW**, and a
  reason whose base was deleted is marked void in it rather than left reading as live — a stale
  reason sends the next author looking for a collision that is not there. **The entry, the payload, the
  `rune_wide_watch` field AND the arm in `_sharpshooter_focus` all stay**: a saved run holding it
  is still paid, and deleting any of the four is the tempting green on the day something reds.
  `check_fo` §2a pins all four PRESENT and pins `eligible_ids` refusing it — **the kept half is
  asserted as hard as the retired half.**
· **A GLOSSARY ENTRY IS RETIRED, NEVER ANNOTATED (Batch GG, ruled by the designer).** A player reads the
  glossary to learn what the game does, so an entry for something nothing in the game can produce is worse
  than no entry. **It keeps its `id` and its text in `data/glossary.json` and gains a `retired` string**
  naming the batch and what is lost. **`Glossary.in_category` — the one door the panel lists through — skips
  it, and the panel's see-also loop asks `Glossary.is_retired`**, so no live entry links to it. `entry()`
  and `status_short()` still resolve it, and `test_batch_ce` counts the file's entries, not the panel's. **THIS
  BLOCK'S OWN PRECEDENT IS NOW THE SHAPE THE RULING RETIRES**: Melted Armor's entry annotates itself, and so
  does Caught Fast's; whether they retire too is open (`docs/state.md`).

## STANDING RULE — A RUNE IS DISCONNECTED FROM THE TALENT TREES (Batch EM, the designer's charter)

> **A rune modifies stats and resources, and the mechanics and values of core abilities, draft
> abilities and passives. It does not write a talent node's own counter.**

**THE CHARTER IS THE DESIGNER'S AND THIS IS ITS MECHANICAL HALF.** What
remains open is design and is in `docs/state.md`: whether the lane rule is replaced with anything.

· **THE FIELD NAME IS THE RULE: `rune_X` BESIDE `X`, READ AT THE SAME SITE.** Batch AL shipped this
  three times before the charter existed (`rune_grudge_bonus`, `rune_vigil_bonus`,
  `rune_on_edge_ranks`) and the method is in the source comments at each site. **Do not invent a
  second shape.**
· **A THRESHOLD TAKES THE MAX; A PAYOUT SUMS — AND GETTING IT BACKWARDS IS SILENT.** A summed
  threshold fires early (35 + 25 = 60% is not "both effects", it is a third effect neither asked
  for) and a maxed payout underpays. Neither throws. **All 56 of EM's clauses were payouts**; On
  the Edge was the only threshold any rune shared, and it was AL's.
· **THE GUARD IS THE DANGEROUS HALF, NOT THE ARITHMETIC.** `if u.spread_ranks > 0` is FALSE for a
  hero holding the rune and not the node, so the clause pays nothing and nothing throws.
  **EVERY PRESENCE TEST ON A RE-KEYED FIELD MUST SUM THE PAIR.** Measured: with the guard reading
  the node's counter alone, a rune-only Occultist spread a mark **0 times in 400**; summed, 55–66.
  This is DP's Whispering Dark dud arriving through the repair for it.
· **`check_em` §2 IS THE INSTRUMENT AND IT WORKS ON STATEMENTS, NOT LINES.** A guard and its payout
  are two statements and an expression is often three lines. **Its first version excluded a match
  preceded by a word character OR A DOT** — and `attacker.vulture` has a dot in front of it, so it
  was blind to 80 of its 85 sites while printing a clean zero. **A control for a sweep like this
  must be armed on a DOTTED read.**
· **A TALENT NODE WRITING THE SAME FIELD DOES NOT BY ITSELF MAKE A RUNE TALENT-KEYED.**
  `crit_bonus`, `speed`, `max_hp_pct`, `parry_bonus`, `dmg_bonus`, `dmg_taken_bonus`,
  `pierce_bonus` and `armor` are the unit's own math, read in global pipelines that relics also
  write. **They are `check_em.UNIT_MATH`, asserted as an EQUALITY**, so a ninth needs a line and a
  reason. **The table follows the tree.** `armor` is on it because More Armor writes it (and the
  relic hook `hero_armor_add` writes the same field). `block_chance` and `bleed_bonus` are off it
  because no node writes either. Both fields and their read sites stand, and a row comes back the
  day a node writes its field again (FX).
· **`rune_X` INHERITS NOTHING FROM `X`.** `Runes._typed_payload` restores an int for a field ending
  `_ranks` or listed in `STAT_INT_KEYS`, so **a `rune_` int whose name does not end `_ranks` needs
  its own row there** — and a `rune_` FLOAT must be in neither, or the coercion rounds the rune
  quietly under strength (the AT `conduit_step` precedent; the Bared Guard's −0.15 would flatten to
  0 outright). `check_em` §3 derives both directions off the BattleUnit declaration.
· **THE THREE WITH NOTHING UNDERNEATH THEM WERE ANSWERED AT EN, AND THE SET IS CLOSED.**
  `divine_presence_pct`, `entropy_ranks` and `pleasure_pct` are per-turn drips that exist only as
  their node, so EM had nothing to re-point onto and priced four options rather than guessing (the
  AR §4 rule). **EN took option A: a field of its own for each, summed at the drip's EXISTING
  tick.** All 59 clauses are rune-owned now. **THERE IS NO SECOND TICK AND THERE MUST NOT BE ONE** —
  a hero holding the rune AND the node would be paid twice, which is a magnitude moving, and a
  magnitude moving is the one thing a re-key forbids.
· **ALL THREE ARE PAYOUTS AND ALL THREE GUARDS ARE PRESENCE TESTS — MEASURED, NOT ASSUMED BY
  ANALOGY.** EM's 56 had zero applications of AL's MAX rule and EN's three have zero as well, but
  each was read at its own site before the arithmetic was chosen: `divine_presence_pct` is a % of
  max HP, `entropy_ranks` a Break figure and `pleasure_pct` a % per unique debuff — three
  magnitudes, and each `> 0` beside them asks *does this hero have the effect at all*.
· **`check_em` §4 ASSERTS THE CLOSURE, NOT AN EMPTY TABLE.** EM's `NO_HOME` said "the day one is
  answered this gate reds and the answer is to delete its row" — all three were answered at once,
  and deleting the table outright would have left §4 looping over nothing and **printing exactly
  like a clean run**. It walks EN's three as a live population in BOTH directions (the rune writes
  `rune_X`; NOTHING writes the bare `X`) and prints `CHECKED n of m`.
· **THE `lane` FIELDS ARE STILL AUTHORED, NOTHING SHOWS THEM ANY MORE, AND THEY DESCRIBE HISTORY.** 36 lane
  runes and 12 splashes were built on *"worth more to a hero whose points went elsewhere"*; a rune
  with its own field is worth the same to every hero of its spec. **That was measured, not
  overlooked** — see `docs/design-notes.md`.


## STANDING REFERENCE — THE ABILITY DRAFT, THE SLOT LADDER AND THE TWELVE PROTECTED CORES (Batch BO, reach rewritten at BX, the cap and the loadout at EG)
**AN ELITE OFFERS A DRAFT TO EVERY LIVING HERO, each on a screen of his own (IB §2; one screen of four
columns from BX to IA), each hero drawing from their OWN pool and keeping their OWN no-return ledger.**

**A SECOND ABILITY SOURCE BESIDE THE BOSS PICK, AND IT IS A SEPARATE POOL ON PURPOSE.**
`Classes.SPEC_DRAFT_POOLS` / `CLASS_DRAFT_POOLS` are the SHELVES of what elites and events offer
(`Classes.draft_pool` is the pool, GP);
`SPEC_POOLS` is what a ZONE BOSS offers. **Sharing one pool would re-weight every boss offer in
the game**, which is what "the existing pick, unchanged" forbids. **A drafted ability lands in
`member["bm_abilities"]`, the SAME list a boss pick writes**, so the battle spawn, the hero's live config
(`Run.hero_live_config`, which the sheet and the Kit panel read), `Talents.ability_names`, the rune filter and the upgrade pairing all pick it up with no new
plumbing — **NO SAVE VERSION MOVED FOR THE DRAFT ITSELF** (EG moved it for the slot ladder, which
is run state rather than a member key); the member keys (`draft_candidates`, `draft_picks_owed`,
`draft_refused`, and **`bm_equipped` since EG**) ride the party dict, which is saved wholesale.
**A drafted card removes itself from the boss offer and vice versa; that one shared list is what
lets a boss pool empty below its own depth.**
· **THE CAP IS A LADDER AND IT BINDS EVERY SOURCE**, the boss pick included: a cap one pool can
  walk past is not a cap. `Run.ability_slots_used` = `Classes.lineage_slots(spec)` + `Classes.kit_slots` + the LOADOUT, and
  it is compared against **`Run.ability_slot_cap()`, never against a constant**.
· **PROTECTED = THE OPENING KIT. EARNED = BENCHABLE, NEVER LOST.** `Run.unequip_earned_ability` is
  THE ONE PLACE a card leaves the loadout and it refuses anything not in `bm_abilities` — so "a
  protected ability can never be benched" is not a branch that could be got wrong, it is the
  absence of the name from the list. `Run.hold_ability` is the ONE place a card enters the pool,
  and both pick paths call both.
· **DECLINING REFUSES THE WHOLE OFFER; TAKING ONE REFUSES NOTHING; BENCHING ONE REFUSES NOTHING.**
  `draft_refused` is the no-return ledger, per hero per run, and **`decline_draft` is its only
  writer since EG.**
· **THE OFFER FILLS SHORT rather than padding with repeats.** `Run.draft_card_is_class` was the
  one-in-four seam and **went with the GP pool merge** — one pool has no sides to weight. BO's
  reason for driving it thousands of times is kept and pointed at what replaced it: a class-wide
  card must still REACH a hero, and with no seam the only thing that can hide one is the shuffle.
· **THE UI IS ONE RENDERER, AND IT IS THE HERO'S OWN SCREEN (IB §2).** BO reused the pick overlay and BX built a
  party screen of four columns; each was the one draft renderer of its day, and there is still exactly one — **and since
  ID §1 it is the one surface for every owed pick**, the pick overlay retired.

**THE TWELVE PROTECTED CORES — `Classes.PROTECTED_CORES`, AND THE `enablers` COLUMN IS THE THING A
LATER BATCH WOULD MOST EASILY BREAK.** It is AUTHORED rather than derived, and `test_batch_bo`
asserts every named enabler is in that spec's opening kit and in NO pool. **The failure it prevents
is SILENT: a spine that stops working because its enabler became draftable.** **Since GS §1 a
lineage's protected core IS its enablers** — the minimum its engine cannot run without: one card for
six engines and none for the other six (the Stances' Guard Change the sixth since HL §1; the Beastmaster's three
summons, one bar entry since AH, were an eighth until HB made them every Hunter's class-kit card) — so `slots` is their bar entries and
`lineage_slots` is zero for every lineage. **The table itself
is in `classes.gd` with a `why` on every row — read it there rather than copying it here.** **SINCE GK
THE ENABLERS TRAVEL WITH THE ENGINE RUNE**: `Classes.engine_enablers` reads this column for an engine's
lineage, `Classes.opening_kit` hands them to any hero of the class who holds that engine and takes them
out when it is not held, and they sit OUTSIDE the slot count (`Classes.lineage_slots` is `slots` less
the enablers).

**THE DRAFT IS COMPLETE AND NOTHING IS OWED: 181 of 181, 159 spec + 22 class-wide (179 = 159 + 20 from IF §2 to JQ, 178 = 158 + 20 from HL §1 to IF §2) — FOUR POOLS OF
43 / 52 / 44 / 42 SINCE JQ** (Read the Tell joined the Warrior's class shelf and Forsake the Cleric's; Smoulder, the designer's card, joined the Pyromancer's shelf at IF §2; Guard Change left the Warrior's for the Stances at HL §1; 43 from HB) (GP's merge made them 38 / 41 / 34 / 36 of 149, GS §1 put the 29 cards
that stopped travelling with an engine on their lineages' shelves, and HB §2 put Tripwire on the
Survivalist's when Summon Companion took its class-kit slot). All twelve lineage shelves hold at least TEN; the
Warrior's class-wide shelf holds seven and the Hunter's six, the Mage's five and the Cleric's four (JQ added one to each of the
Warrior's and the Cleric's), since GN
moved five class-wide cards into the class kits.
**DO NOT RE-RECORD ANY PART OF THE DRAFT AS OWED.** In particular:
· **THE WARRIOR POOLS WERE OWED AND ARE PAID** — Berserker Blood Offering / Gut Rip, Warden
  Covering Guard / Eye of the Storm, Swordmaster Precision Strike / Feint.
· **THE CLASS-WIDE TRANCHE IS PAID IN FULL**: `CLASS_DRAFT_POOLS` meets its
  own original target, and **EVERY CLASS-WIDE CARD IS AN ORDINARY CARD OF ITS CLASS'S ONE POOL**
  since GP — the one-in-four seam that drew one went with the merge, so no offer holds a class card
  by rule and a class-wide card reaches a hero through the shuffle alone (HD §2 re-pointed this line,
  and `test_batch_br`'s pin on it, from the seam to the merge).
· **TRANCHES 2 AND 3 ARE BOTH PAID**, the four classes completing in order — the Mage first,
  **THE CLERIC SECOND**, the Hunter third and the Warrior last, and **ALL FOUR ARE COMPLETE**.
· **NEITHER HALF IS A FLAT MULTIPLE ANY MORE.** Both expectations are summed tables
  (`test_batch_cd.PER_SPEC_DEPTH` and `PER_CLASS_DEPTH`) — **do not write `12 * 8` or `4 * 6`
  again**, and do not quote the old ninety-six-card denominator, which died at CD §2.
· **THE ASSERTED FLOOR IS ONE PER CLASS, IN TWO HALVES, AT THE MEASURED READING (HD §3, ruled by the
  designer).** The per-shelf floors — eight a lineage shelf, three a class-wide one — described sixteen
  shelves and are FOLDED: a hero draws his class's one pool, so a shelf floor reds on a card moved
  between two shelves and says nothing when the gate thins what he is offered. **The floor asserts
  BOTH the whole pool (`Classes.draft_pool(k)`) and what a hero holding no engine can be offered
  (`Classes.offerable(draft_pool(k), [])`): they measure different things, and the no-engine half is
  the one that goes thin.** It is ONE helper, `suite_fixture.class_pool_floors`, which the twelve draft
  suites share, with its values in `CLASS_POOL_FLOOR` at the reading and never below it — **and a floor
  of zero is refused**, because it asserts nothing: the helper reds the day a class can be offered
  nothing. The batch that thins either half moves that one table and says why. Every draft suite
  still asserts the TOTAL, and the two tables above are still the only authoritative depths.
· **A STANDING BLOCK STATES A NUMBER ONCE.** A superseded snapshot once sat forty-nine lines below
  the line that contradicted it, inside this block, and **survived CW's split because that sweep
  was for narrative FORM and this was narrative in every way but its formatting.**
· **WHAT THE SUITES GUARD FROM HERE ON IS THE FLATNESS, NOT A DEBT.** A pool that quietly empties
  trips, where before it would have read as an old debt coming back.
· **A CONSTRUCTION THAT HAS TO RELOCATE IS HOW A PAID DEBT ANNOUNCES ITSELF; ONE THAT CAN NO
  LONGER RELOCATE IS HOW A FINISHED ONE DOES.** Write a suite's refusal setup RELATIVE TO THE LIVE
  POOL SIZE, never against a hardcoded count of the hero's own cards — the hardcoded shape stops
  measuring the fill-short rule the moment a pool deepens under it.

**CLASS-WIDE AUTHORING RULES, recorded with the arrays so they travel with the content:**
deliberately UNTIED AND GENERAL (Mirror Image, not Frostbolt — the test is whether it would read
as off-theme for ANY spec of that class).
**~~WEAKER THAN SPEC ABILITIES AND UNCONDITIONAL~~ — RETIRED AT HD §1, RULED BY THE DESIGNER. DO NOT APPLY IT.**
It read: *they feed no passive, so at equal power they would be a safe default that dilutes every
build* — the class-wide card was the FALLBACK a hero drew while his engine was not online, and a
fallback at equal power is the default everybody takes. **GP merged the pools and there is no
fallback: a class-wide card is just a card of its class's one pool.** Its companion — *verify the
"weaker" half against the live spec kits and against the free core attack* — retired with it. **The
rule is struck and kept here so that nobody re-derives it; the two suites that re-verified it
(`test_batch_bq` §2, `test_batch_br` §4) print their comparisons as the record and assert this
retirement, on the Melted Armor contract. The cards are still authored weaker, and the rebalance GP
recorded as owed stays owed** — retiring the rule removes the reason they must be weaker, not the
fact that they are.

## STANDING RULE — A PICK OWED OPENS ITSELF WHEN THE PARTY ARRIVES, AND EACH HERO DRAFTS ALONE (Batch IB §1/§2, the designer's)
> **Every pick a hero carries out of a fight or an event — the draft, the rune cache, the zone boss's ability, the
> mini-boss's upgrade — opens by itself when the party arrives at the map, one after another in the order it was
> earned. A HOLDING NEVER DOES: a rune held unworn is a standing choice, and HR's ✦ N already shows it.** A hero's draft
> and his rune cache are one screen of his own, a section each only while it is owed, under one Confirm.

- **EACH HERO DRAFTS ALONE IS SUPERSEDED AT LJ §1, AND SO IS THE CONFIRM THAT WAITED (the designer's word, 11 December:
  drafting *"just feels like burden between fights that takes too long"*; *"Build all three"*).** The arrival opens **ONE
  picks screen for every hero** (`map_screen._open_hero_draft`, z 62, meta `hero_draft` the hero it was opened for): a row
  for each hero and each kind of pick he is owed — *new ability* (a draft's or a zone boss's offer), *upgrade*, *rune* — up to three compact
  cards a row (`pick_row` meta `"<hero>:<kind>"`), five rows a page and a hero's rows never split, the whole text and the
  computed block in a box beside them on hover. **One click picks; Done takes what was chosen (`_confirm_hero_draft`,
  *Done — n of m chosen*) and every row left undecided stays owed** (a row with no room excepted: LK §2, below), while in an arrival a kind answered and still owed
  (two earned at once, or one left from an arrival before) opens the screen again at once, as the walk before LJ did — so Later is gone, nothing holds the button, and the
  card's *◆ Choose — n waiting* opens the screen on that hero's rows. **The number of picks is not moved** (balance waits).
  The rules below stand for what each row asks; where they say *his screen* or *a section* they read *his rows* and *a
  row*, the old screen's words are kept as its record, and the bullets that named its shape are amended in place.

- **A DROP WITH NO ROOM IS A ROW OF THAT SCREEN, AND DONE LEAVES AN UNDECIDED ONE ON THE ROAD (LK §2, the designer's word,
  11 December: *"clean up the rest of the menus in the game to make them sleeker and more intuative"*).** The pouch's swap
  offer and the full holding's panel each opened a window of their own on the arrival tail until LK; each is a row of the
  picks screen now (`map_screen._pk_road_row`, `pick_row` meta `pouch:<k>` or `room:<k>`), its tiles the stacks or runes it
  could replace — one click on a tile gives that one up for it, *Leave it* declines — and Done commits those rows first
  (`_commit_road`). **A ROW STILL UNDECIDED AT DONE IS LEFT ON THE ROAD, NEVER OWED**: waiting on the map would carry an item
  or a rune past its cap, which moves a count, so the row says *— left on the road unless chosen —* before Done is pressed.
  *LK's call, not the designer's words, and LK's NEEDS A RULING asks.* An offer that finds room before the screen opens is
  taken quietly (`_settle_road`); a screen with no pick on it is titled *THE POUCH IS FULL* (item rows alone) or *NO ROOM*,
  and a rune pick that lands on a full holding opens the screen again for its row.

- **AN UNMADE PICK, NEVER AN UNEQUIPPED HOLDING — THE ONE PREDICATE THAT KEEPS A REMINDER FROM BECOMING A NAG.**
  `Run.pending_picks` reads the four pick counters and nothing else; a holding that opened a screen would open it at
  every arrival for the rest of the run.
- **DISMISSING LOSES NOTHING, AND IT IS ONCE AN ARRIVAL.** Done leaves every row not chosen owed (Later did, until LJ §1),
  its offer stored and its card marked — the border and *◆ Choose — n waiting*, never HR's ✦ — and nothing left opens again
  until the heroes next arrive, but beside a kind answered and still owed, whose screen shows every row still owed. **A RETURN FROM A SCREEN THE PLAYER CHOSE TO OPEN IS NOT AN ARRIVAL (IC §0.3, the designer's)** — the
  hero sheet and the talents today (`Run.map_reentry`, set as each returns), and any screen a later batch lets him open
  from the map: a pick pushed back at a player who left on purpose is the nag the predicate above forbids, and its card
  still holds it. **A load IS an arrival** — the one moment he needs telling what is outstanding; every other way into
  the map is one by default.
- **IT NEVER COVERS ANOTHER CHOICE.** The walk starts in the map's `_ready`, after the map is drawn and behind the
  framing card, and every next step waits until no overlay is up (`map_screen._modal_open`).
  **AND THE HELD RELICS' HAND-OUT GOES FIRST (KD)** — the party's pick, not a hero's, owed from the first map — so the
  framing card, which covers that first arrival, starts the walk when it is dismissed.
- **THE ORDER IS STAMPED AS A PICK IS EARNED** (`Run.note_pick_earned`, a serial on the member's `pick_serials`), so **A
  NEW DOOR THAT AWARDS A PICK STAMPS IT, AND A NEW KIND OF PICK OWES THE WALK ITS SCREEN.** A pick with no stamp — an
  older save, a fixture — still opens, in the party's order. The stamp rides the member, which the save carries whole:
  no key an older build writes away, so no version (the VERSIONS bullet's principle).
- **EACH HERO DRAFTS ALONE, AND THAT IS A LAYOUT — SUPERSEDED AT LJ §1 (the bullet above): every hero's picks share one
  screen, each still his own offer, pool, ledger and take.** The four columns were already four picks — each hero his own offer,
  pool, ledger and take — so a screen a hero moved no reward. **A section with nothing owed is absent, not empty**, and
  the elite's looter owes both at every elite. The rules stay `run_state.gd`'s; the screen is
  `map_screen._open_hero_draft`, its rune half `_take_rune_pick`.
- **EVERY PICK HE IS OWED IS A SECTION OF THAT SCREEN, AND THE PICK OVERLAY IS RETIRED (ID §1, ruled at IC §0.1 and ID
  §0.5)**: two screens doing one job, chosen by which enemy fell, is the rot. **ABILITIES holds the draft's offer and the
  zone boss's**, two labelled offers in one section, each a column and each saying its door (*from the elite*, *from an
  event*, *from the zone boss* — `Run.pick_source`, kept with the pick's serial): a draft and a boss's card are one kind of
  decision, and two sections would teach otherwise. **UPGRADES is its own** — it changes a card he holds — naming each
  choice *card: upgrade*, its sentence and the figures it moves on that card. **RUNES is unchanged.** Done commits
  each hero's chosen rows, in the order they are drawn (one Confirm committed all four until LJ §1). **The cap is counted across the two offers in that order** (`_bench_needed`): the
  draft's card takes a free slot first, and a card one offer benches is not offered to the other; a card in both offers is
  drawn in the second dead. **A section with nothing he can take now does not hold the Confirm** — it says why and stays
  owed, as the overlay's *Not yet* left it — **while what it holds can come back: an offer with NOTHING LEFT AT ALL IS
  SPENT (IE §0.3, the designer's)**, in FM §3's shape and words (*Let it go*), which the rune cache already used.
  **◆ MAY NOT STAND ON A PICK THAT CANNOT BE ANSWERED AND CANNOT BECOME ANSWERABLE**: a mark that says a decision waits, on
  a card where none is possible for the rest of the run, is the lie the glyph rules exist to prevent. Measured before it
  was built (IE §5): an offer re-asked to nothing is written back empty and every later re-ask returns it unchanged — the
  zone boss's and the mini-boss's top up only for a candidate they drop — so neither refills; a boss offer HELD BACK for
  an engine or the pet is not empty and stays owed (`map_screen._boss_spent`, `_upgrade_spent`; `check_ie` §5). **THE SCREEN IS ROWS, AND NOTHING ON IT SCROLLS (LJ §1)**: a row's three
  cards, its actions and the detail box sit inside 1,280 px, the box's text 258 px at font 11 — the width the text standard's
  44-character line was measured in — and Done and the pager outside the rows (`check_id` §1b measures it). *Until LJ it was
  four columns, 1,220 px of 1,280, each scrolling.*
  · **THE WORDS (IC §0.2, ID §2, IE §0.4)**: the title is *THE DRAFT* whenever the draft is on the screen — the more
    specific door — and otherwise names what is, joined as the owed line joins: *THE ABILITY* (a zone boss's pick, which
    read THE DRAFT until IE), *THE UPGRADE*, *THE CACHE* — *THE ABILITY, THE UPGRADE AND THE CACHE* — **and never misnames
    its own screen**. **The title names the kinds on the screen, joined; the owed line enumerates them precisely** (IE
    §0.4, the designer's): the title is a header and the line the statement, which is not the duplication the glyph and
    count rules forbid. The owed line is what is owed as one sentence, then *One click picks a card; whatever you leave
    waits on the map.* (*Decide, then confirm.* until LJ §1); Done counts the rows chosen of the rows that can be answered
    now, in figures.
- **◆ MEANS A DECISION WAITS. ↑ NAMES AN UPGRADE. ✦ NAMES A RUNE (IE §0.1, the designer's; ◆ from IC §0.4, ↑ from ID §0.1).
  ○ — A THING YOU WEAR IS PAYING NOTHING — IS THE FOURTH (II §0.4, the designer's). Four glyphs, four meanings (three until
  II), and nothing else uses them; a holding and a pick never share a glyph** — a mark exists so the player sees at a
  glance whether he owes something. **○ stands on the way in to the thing that wants attention, as ◆ does on a card**: the
  map card's Loadout button for a slotted core rune that sits out (HC §5's tell, on the Runes button from IH §2 to LJ §3) and a rune slot whose worn
  rune sits out (GX §1's marker, older than the glyph rules); `check_id` §3a holds every ○ to those two and no line to two
  of the four.
  **↑ NAMES AN UPGRADE, WHEREVER ONE APPEARS (ID §0.1, the designer's)** — the map card's corner (↑N, IC §3), an upgraded
  ability's battle button and its row on the Kit panel (the hero sheet's chip until IH §3; IH §5 moved the chip's hover
  and its ↑ there), and the Blacksmith's offer, which is not a holding: one glyph for the thing, learned once. **Built at
  ID §3, and asserted** (`check_id` §3a): in the game's code every ◆ is a pending pick's mark (the card's Choose since LJ §3) and ↑ is drawn on those
  four surfaces and nowhere else; the class passive's ◆ chip is deleted (the chip bullet under
  *A CHIP SAYS WHAT PAYS NOW*), and a rare relic reads the word RARE on the shelf and in the picker. **✦ STAYS WHERE IT
  NAMES A RUNE** — the battle's rune chip (`RUNE_CHIP_TAG`) and a count of the runes a hero holds unworn (the nameplate's
  and the bag's `✦ N`, each labelled, and the kit preview's prose) — **AND GOES WHEREVER IT DUPLICATES A STATE THE SURFACE
  ALREADY STATES** (IA §3's rule): off the hero sheet's worn row, beside a column that says WORN, and off the Empower
  toggle, which is no rune (IE §4). Asserted (`check_id` §3a): every ✦ in the game's code is a rune's mark or a rune
  count, **with no exception left: IF §3 sectioned the loadout panel and the crest panel as IA sectioned the rune panel,
  and both marks went with the sections. THE RULE IS FINISHED — NO PANEL IN THE GAME STATES A ROW'S STATE TWICE** (IA the
  rune panel, IE the hero sheet's worn row, IF the last two); `check_if` §3c sweeps the three sectioned panels' rows for a
  state the head already gives, and `check_id` §3a holds ✦ to the four rune lines. A new panel listing things by state is
  sectioned by it from the start. **AND NO WORD NAMES TWO KINDS OF THING ON TWO PANELS (IG §3, IF's ruling 4, the
  designer's): CORE IS A CORE RUNE WHEREVER IT APPEARS** — the rune panel's section and the kit preview's state column
  (the hero sheet's too until IH §3) — so the Kit panel's first section is STARTING KIT, the cards he opened with against the ones he
  earned. The bare KIT was weighed on the real screen and not taken: the map card's own *Kit n/m* button counts the
  starting cards and the carried ones, so KIT would name the whole and one part of it, above CARRIED's Bench buttons.
  `check_if` §3c reads every panel's heads with the kind of thing each lists, and reds on a word heading runes on one
  panel and cards on another, on CORE heading anything but core runes, and on a *core* the Kit panel prints for a card.
- **THE CREST RUNE STAYS OUT OF A HERO'S PICK (HW §1c), AND A SCREEN A HERO IS WHERE IT WOULD QUIETLY RE-MERGE**: the
  RUNES section draws `Run.rune_choice`, which repairs a crest rune out of a queued triple, and the crest's bag is not
  touched by a hero's answer (`check_ib` §2d).

## STANDING RULE — ONE DRAFT POOL A CLASS, AND A CARD THAT READS AN ENGINE IS OFFERED ONLY TO ITS HOLDER (Batch GP §1/§2)
> **The three lineage shelves and the class-wide shelf of a class are ONE POOL. A hero draws from
> all of it — 43 / 52 / 44 / 42 since JQ — and `Classes.draft_pool(class_key)` is the only thing a draw may
> read.** `spec_draft_pool()` and `class_draft_pool()` return what they always returned and are
> SHELVES now: where a card was authored, not a channel it is drawn from. **A reader that takes
> `spec_draft_pool(his spec)` for "what this hero can be offered" is wrong and still passes.**
>
> **A card that READS an engine is offered only to a hero who holds it.** `Classes.ENGINE_READ` is
> the table — 41 rows, one `why` apiece: 39 the cast test found (two of them HE §3's zone-boss cards) and two the
> designer RULED (HD §1's Lunge, HF §7's Venom Coating; Guard Change's HD row went at HL §1, as it began travelling) —
> and `Classes.offerable` is the one answer, asked by the
> draft offer and by the zone-boss fallback so the two cannot disagree. *Since HB it asks a second,
> negative question beside the engine one: a card that needs a companion is not offered to a hero who
> has dismissed the pet (the block* EVERY HUNTER HAS A PET *above).*

- **THE TABLE IS AUTHORED, DERIVED AT THE READ SITE, AND DRIVEN BOTH WAYS.** A field-level test
  misjudges 137 abilities (CN); the population came from casting every one of the 149 on a hero
  holding NO engine, on a board dressed so a no-op could only be the engine's fault, and then
  casting each candidate again with the engine held — **and GS §1's 29 were cast the same way as they
  entered the pool**, which is where GP's 34 rows became 37. **`check_gp` §2 drives both arms every
  battery and carries a CONTROL** — six engine-free cards that must cast identically on both.
- **A CONTROL CARD MAY NOT BE ONE THE ENGINE BUFFS IN PASSING.** Chastise under Conviction
  separates because Faith raises every cast's damage — that is the engine reading the CARD, which
  is the thing §2 exists to tell apart from the card reading the engine.
- **THREE GROUPS AND ONLY ONE IS GATED.** CANNOT-work is gated; HALF-works is not (a card that
  still does most of its job is a legitimate offer — Drumfire and Calibrating Shot fire and bank no
  Focus; Boil Over was the example until HZ §2 made it a Rage dump that reads no engine); FEEDS an
  engine without reading it is not (it works for anyone and pre-arms an engine he might draft).
- **BUT TWO ROWS WERE RULINGS, NOT FINDINGS: THE STANCE PIECES WERE THE STANCES HOLDER'S (HD §1, ruled by
  the designer).** Guard Change and Lunge HALF-WORKED without the engine (`seasoned`) — the swap still lands
  its 15 Break damage and flips a guard only a card reads; the thrust still strikes, down its Aggressive
  branch — so the cast test leaves both in the second group, and the designer gated them anyway. **Each
  row carries `ruled` (`Classes.engine_read_ruled`), `offerable` gates it like any other, and an
  instrument that DERIVES the table drives a ruled row as a ruling** — its offer both ways, and its
  premise asserted: with no engine it is still usable and still moves the board (`check_gp` §2e,
  `check_gm` §2, `check_gs` §2), so the day it is not, the cast test has found it and `ruled` is no
  longer why it is gated — **never as a pair that should read apart.** A ruled row is no evidence for the derivation, and the derivation none against it.
  **HE §2 ruled a third, Mark of the Hunt (Pack Bond's), and HF §7 undid it** on the premise's other half (its
  companion's half pays with no engine; the HB block). **HF §7 rules Venom Coating Trapper's** — the third ruled row (the second since HL §1 deleted Guard Change's)
  now, and the first found on a boss pool rather than a shelf.
- **A CARD THAT SITS OUT WITHOUT ITS ENGINE IS A ROW HERE TOO, NAMING THE SAME ENGINE (HE §3).** The boss
  asks this table since HE, and two cards on a lineage's boss pool and no draft pool — Stabilize and Primal
  Surge — had sat out without their engines since GT and never been rows, because GP derived the table over
  the draft pools, the one door that asked it then. They are rows now, derived and not ruled; **a door that
  starts asking this table owes it the derivation over the pools it reaches** (`check_he` §0 asserts every
  `SITS_OUT` row is a row here with the same engine). HE's, over the boss-only cards, found those two and one
  more: **Venom Coating's whole payoff sits in Trapper's block** — GM §1's open shape — **and HF §7 ruled it a row**
  (gate the card; the payload stays). It is a row at the OFFER only: its cast lands with no engine, so the seat
  derivation never finds it, and a copy carried without Trapper stays seated (`docs/state.md`).
- **A ROW WHOSE PAYOUT IS A LATER STRIKE OR A LATER EVENT CANNOT BE FOUND BY A BOARD TEST.**
  Unslaked, Anvil and Recompense land and move nothing until a blow arrives; Intercession, Last
  Howl and Succession until a death or a swap. Six of GP's 34 were found by READING the site and
  are driven by their own event, not by the cast.
- **THE GATE IS THE HOLDER'S AND THE CODE'S PRODUCERS ARE PARTY-LEVEL.** They coincide because
  the party is one hero per class. **They part the day two heroes of one class can be seated.**
- **THE CLASS-WIDE CARDS LOST THEIR TIER AND ARE NOW THE WORST CARDS IN EACH POOL.**
  `CLASS_DRAFT_SHARE`, `Run.draft_card_is_class` and EH §1's third zone-boss tier are DELETED; the
  award chain is two tiers. They were authored WEAKER on purpose (EB §1, and `CLASS_DRAFT_POOLS`'
  own header), the merge removes the reason — **and the rule itself is RETIRED at HD §1** (the
  class-wide authoring rules above, struck) — **and the rebalance is OWED and not taken.**
- **BOSS POOLS ARE NOT MERGED.** `SPEC_POOLS` stays spec-keyed and `roll_spec_ability_offer` still
  reads it. The merge joined the DRAFT's two pools, not the game's three. *Its first tier asks the pet half of
  `offerable` since HC §5 and the engine half since HE §3 (the HB block): all of `offerable`.*

**BATCH FD §1 — THE MERCHANT IS NO LONGER ONE OF THE SOURCES, RULED BY THE DESIGNER.** BO §3
built four (elite, merchant, event, zone boss) and the merchant's is withdrawn: **a draft pick is
earned and never bought.** `Run.draft_price()` is KEPT with no game-side caller, on the Melted
Armor contract, and **the other three are untouched** — a ruling that took a source it did not
name would be the failure worth catching, so `check_fd` §1f asserts the three still stand in the
same breath as the removal.

## STANDING RULE — A RUNE THAT READS AN ENGINE IS OFFERED ONLY WHILE THAT ENGINE IS EQUIPPED (Batch GV)
> **GP's card gate, one layer over. `Runes.ENGINE_READ` is the table — forty-one of the eighty-five live ordinary runes (`check_gv` §0 sorts them all) (GV's
> thirty-five, HC §2's Layered Aegis and HE §1's RULED rows less Long Poison, un-gated at HF §6, and the Slaughterhouse, gated on Bleed's builders at LP §4), an engine and a `why` apiece — and `Runes.offerable` is the one answer: `Runes.eligible_ids` asks it at every roll (the
> Peddler, the elite cache, the bargain, the event verb) and `Run.rune_choice` at a queued offer's answer.** *Since HB
> it also withholds a rune that needs a companion from a hero who has dismissed the pet (`Runes.COMPANION_READ`).*

- **DERIVED AT THE READ SITE AND DRIVEN BOTH WAYS, NEVER TAKEN FROM A COUNT.** Every payload field traced to every line
  that reads it, with its guard chain, and every rune worn on a board with its engine equipped and with it merely owned
  (`check_gv` §1): a row pays equipped and moves nothing owned. GP's groups hold — a rune that HALF-works, or needs only
  a card, a status any card lays, the stance or nothing, is not gated. **FP's 43 described the game at FP**:
  thirty-three of them are rows, ten are not, and two it did not count are (`docs/reports/GV.md` §3a).
- **EQUIPPED, NEVER OWNED.** The fight, the card gate and a rune's `requires_ability` on an enabler all read the
  equipped set. *GV's second reason — a spec rune's scope was the lineage, so every hero who could be offered a row owned
  its engine and a gate on ownership would withhold nothing — went with the spec scope at HC §1*: a row reaches every
  hero of its class now, most of whom do not own its engine, and this table is what withholds it from them.
- **A QUEUED ROW SITS OUT OF THE ANSWER; IT IS NOT REPAIRED AWAY (RULED AT GW §4).** The hero's draft screen says
  what waits and on which rune (the pick overlay did until IB §2), `map_screen._take_rune_pick` finds its rune in the list the buttons were built from (through `Run.take_rune_pick`, the door the sim answers by too since IV §1a), and a cache emptied
  this way can still be let go. FD's block below carries why this is not its write-back, and `docs/master.html` carries
  the reason on the player-facing side: **a retirement can never be undone and an unequipped engine is one press from
  being undone, so a state the player can undo is not a state to destroy.**
- **AND A ROW'S COST IS GATED WITH ITS PAYOUT: NO ENGINE, NO COST AND NO PAYOUT (RULED AT GW §3).** The offer door
  withholds a row from a hero whose engine is out, and **it cannot reach a row he has already BOUGHT** — two of the
  thirty-five charged him anyway. The Martyr's refusal (`heal_amount`'s absolute block) and Thin Blood's dead tick
  (`_apply_poison`; at the status door since HW §3, which every Poison passes) were read with no engine at all while the Mercy stack and the barb are each read only under one, so
  a hero who unequipped his engine holding either was playing a strictly worse game than one wearing no rune. **Each
  price now reads its PAYOUT's own predicate** — `has_engine("mercy")` and `has_engine("trapper")`, copied rather
  than re-derived, so the two cannot come to disagree about what a rune costs and what it buys. **The other
  thirty-four need nothing and the twenty-four ungated ones need nothing** (GW §3c; HC's Layered Aegis has no price): every other price is inside its
  engine's block, reads a meter only the engine installs, or lands on a card that sits out with the engine. **HE §1's
  seven RULED rows were paid with no engine at all, so each read site asks its engine now** — Bared Plate's price and
  its payout alike (the rune-scope block above).
- **A SECOND ENGINE OPENS ITS RUNES (SINCE HC §1; GV's *"a second engine opens no other lineage's runes"* WENT WITH THE
  SPEC SCOPE).** Every row is class-scoped, so a hero who slots a second engine is offered its rows at once: a
  Berserker-lineage Warrior holding Heavy Plating second is offered the Standing Wall and the Bracing Line.
- **A NEW RUNE IS SORTED IN THE BATCH THAT AUTHORS IT.** `check_gv` §0 holds the rows and the named groups and asserts
  that together they are the live ordinary runes; a rune in neither reds.

## STANDING RULE — THE SLOT LADDER, AND THE POOL IS NOT THE LOADOUT (Batch EG)
> **ABILITY SLOTS GROW ON A ZONE BOSS: `Run.ABILITY_SLOTS_BY_BOSS` is `[7, 8, 9, 10]` and
> `Run.ability_slot_cap()` is the only reader of it. AND A HERO'S POOL AND HIS LOADOUT ARE TWO
> SETS: `bm_abilities` is everything he has earned and nothing ever leaves it; `bm_equipped` is
> what he carries, and it is what the cap binds.**

- **NEVER COMPARE AGAINST A CAP CONSTANT. ASK `Run.ability_slot_cap()`.** It is a function for the
  same reason `Run.item_slots()` is: the number moves inside a run. A suite that fills a hero "to
  the cap" writes `run.ability_slot_cap()` less the opening slots (`lineage_slots` and `kit_slots`) and never a literal — BO's
  own rule about writing a refusal setup relative to the live pool, one door along.
- **THE LADDER IS INDEXED BY ZONE BOSSES CLEARED, NOT BY `zone_idx`, AND THE TWO PART COMPANY ON
  THE THIRD BOSS.** BM §6 made the end boss a slot on the third zone's own board, so
  `has_next_zone()` is already false when the third ZONE boss dies, `advance_zone()` never runs and
  `zone_idx` stays 2. **A ladder read off `zone_idx` grants twice in a run that beats all three.**
  `Run.zone_bosses_cleared` counts the event; `Run.note_zone_boss_cleared()` is its only writer.
- **THE SLOT ARRIVES BEFORE THE AWARD, IN `battle._resolve_boss`, AND THAT ORDER IS LOAD-BEARING.**
  It is granted by the boss dying rather than by the award being offered, so a hero whose pools are
  both dry still gains it — and granting it first is what makes "a hero at cap can receive both"
  true, because the pick is resolved later against a cap that has already moved.
- **RESET IT WHERE `zone_idx` IS RESET.** A second run in one session would otherwise open every
  hero at ten.
- **WHICH SET A READER WANTS IS DECIDED BY THE QUESTION, AND THERE ARE THREE QUESTIONS (THE THIRD
  SINCE GT §3).** *What does this hero CARRY?* → the loadout (`Run.equipped_ability_names`) — the
  slot count, the Kit panel and the bench. *What will the next fight SEAT?* → the loadout less what
  sits out (`Run.seated_ability_names`) — the battle spawn and the hero's live config (`Run.hero_live_config`: the
  sheet, the Kit panel's hover and the kit preview), and nothing else.
  *What does this hero OWN, so he is not offered it again?* → the
  pool (`bm_abilities`) — `Runes.kit_names` → `Talents.ability_names` → `Run.owned_ability_names`,
  and through it the draft, the boss award and its fallback. **READING THE LOADOUT FOR THE SECOND
  QUESTION RE-OFFERS A BENCHED CARD AS IF IT WERE NEW**, which is the exact defect
  `owned_ability_names` exists to prevent.
- **A BENCH IS NOT A DROP AND MUST NOT WRITE THE LEDGER.** A benched card is blocked from being
  re-offered by OWNERSHIP, not by refusal. **`decline_draft` is the ledger's only writer**, and the
  no-return rule is unchanged: a declined offer is gone for the run.
- **A STEP THAT LISTS WHAT MAY BE BENCHED LISTS THE LOADOUT, NEVER THE POOL.** The pool holds
  benched cards, which cannot be benched again — listing them puts a button on the screen that the
  door correctly refuses and that therefore does nothing. **The bot has the same obligation**: a
  policy that names a card off `earned_ability_names` gets a refusal string back and counts a
  capped offer as an untaken one.
- **`bm_equipped` DEFAULTS TO THE WHOLE POOL AND THAT DEFAULT IS WHY NO SAVE WAS WIPED.** A member
  dict written before EG — a v11 save, and every suite fixture that stuffs `bm_abilities` — means
  exactly what it always meant: everything earned is carried. **Do not "tidy" that default away.**

## STANDING DESIGN RULE — A ZONE-BOSS AWARD ALWAYS PAYS (Batch EA §1, widened at EH §1)
> **THE AWARD IS A CHAIN OF TWO POOLS AND THE ORDER IS THE RULING: the hero's SPEC BOSS pool,
> then his CLASS's one DRAFT pool.** Each is read only when the one above
> it comes back empty. Every tier is offered three at a time and **announced exactly like any other
> award.**

- **THE BASELINE IT REPLACED WAS NOT A WEAK REWARD, IT WAS SILENCE.** `award_ability_pick` returned
  false, `battle._award_ability_picks` skipped that hero, and the victory card did not name them.
  **Whatever a fallback pays, it must be announced the way a normal award is** — the announcement is
  the half that was missing, not the grant.
- **THE MECHANISM THAT EMPTIES THESE POOLS IS THAT `bm_abilities` IS ONE LIST.** A drafted card
  removes itself from the boss offer and vice versa, so **a fallback must exclude what the hero
  holds rather than assume the pools are disjoint.**
- **WHY THIS POOL, RECORDED WITH THE RULING SO IT IS NOT RE-LITIGATED.** It is the only candidate
  that keeps a zone-boss award feeling like one. A rune returns `[]` in a runes-off run, which
  reintroduces the hole somewhere else; gold does not move the depth table at all. It stayed
  SPEC-LOCKED, so AN §4's ruling held, until the EH §1 bullet below made it class-locked.
- **THE FALLBACK POOL CANNOT BE EMPTIED BY THE LOADOUT, AND EG §2 MADE THE LOADOUT THE WRONG
  BOUND.** EA's arithmetic was that a hero holds at most `ABILITY_SLOT_CAP - core_slots(spec)`
  earned abilities against spec draft pools of ten to thirteen. **Both terms moved at EG**: the cap
  is a ladder to ten, and — decisively — **a benched card stays in the pool, so what a hero OWNS is
  every card he has ever taken and is bounded by the POOL rather than by the cap.**
  `owned_ability_names` is what the fallback filters on, so it is the pool that drains it.
  **UNDER THE LOADOUT BOUND THE FALLBACK STILL CANNOT EMPTY; UNDER THE POOL BOUND IT CAN.**
  `check_ea` §1 asserts the first and PRINTS the second, because closing the second is a design
  decision (a class-wide third tier, priced at EA and taken at EH §1, the bullet below) and **a gate encodes a ruling.**
  **The live floors are in `docs/state.md`; they are not restated here.**
- **AND "AN AWARD ALWAYS PAYS" AND "AN AWARD OFFERS THREE" ARE TWO CLAIMS.** They were one
  assertion until EG, because at a flat cap of seven the floor was six everywhere and both held.
  **The rule is the first one** (`floor >= 1`); the second is stricter, and the specs that can fill
  short are a NAMED SET in `check_ea` §1 rather than a loosened band.
- **AND `owned_ability_names` CANNOT SEE AN ABILITY A RUNE GRANTS** — the grant lands on the battle
  `cfg`, never on the member dict. That is pre-existing and shared by every channel, but it is the
  one term that can push the floor below the slot arithmetic, so **derive it off `runes.json`
  rather than assuming it is zero.**
- **BATCH EH §1 TOOK THE THIRD TIER EA PRICED, AND EA'S RULING IS OVERTURNED IN ITS SECOND TIER
  ONLY, NEVER IN ITS REASONING.** The principle stands unchanged and is the reason the chain exists:
  a zone-boss award must always pay something real, and the baseline it replaced was silence. **The
  fallback is class-locked rather than spec-locked, which is the one thing it gives up**, and
  it is NOT the thing DY §3 forbade — that rule bars re-creating the deleted `CLASS_POOLS`, and its
  own next sentence says a re-opened class draw reads `CLASS_DRAFT_POOLS`, which is what this reads.
- **BATCH GP MADE THE CHAIN TWO TIERS, AND IT ANSWERED EH's PROBLEM WITH DEPTH RATHER THAN WITH A
  TIER.** The pool merge put the spec draft pool and the class-wide pool into one, so the fallback
  reads the hero's WHOLE CLASS POOL — everything both old tiers held — and
  `roll_class_fallback_offer` is deleted rather than left as a second reader of the same names.
  **EH's requirement is unchanged and binds the tier that inherited it.**
- **AND THE FALLBACK DEEPENS THE FLOOR; IT DOES NOT REMOVE IT. DO NOT WRITE THAT IT CANNOT
  EMPTY.** EA chose the tier above it on exactly that claim, and the claim was true when written and
  false one batch later. **No SIBLING drains the class pool** — every hero filters it against what
  he himself owns — **but the hero himself can**, by taking at every offer. What holds the floor
  up is arithmetic, not structure: emptying the chain means OWNING every card he can be SHOWN, and
  an offer pays at most one. **AND SINCE GP WHAT HE CAN BE SHOWN IS NARROWER THAN THE POOL:** the
  engine gate takes out the cards that read an engine he does not hold — a Cleric holding none is
  shown 29 of his 43 — so the floor sits below the depth. **Under a fully-held LOADOUT no hero can be
  paid nothing; under a fully-held POOL every hero still can.** `check_eh` §2 asserts both
  directions and `check_gp` §2b prints the reachable count per class.

## STANDING DESIGN RULE — EVERY BOSS FIGHT HAS A STRATEGY SPECIFIC TO IT (Batch JW §0, the designer's)
> **A boss is not a bigger body of the warband. EACH BOSS FIGHT ASKS THE PARTY ONE QUESTION OF ITS OWN, and the boss's kit is
> built so that the answer is a strategy that wins that fight and no other.**

- **THE BONE SHEPHERD, THE DROWNED BARROW's BOSS, IS THE FIRST BUILT TO IT — A PURE DAMAGE CHECK: burst him down, or lose to
  attrition.** His Call the Drowned stands his fallen back up (the warband's Raise), his Soul Leech heals him half of what it
  lands, and both are paid from the warband's Malice, which the heroes' own damage and the warband's deaths fill — so a long fight fills the bar that
  pays for his healing and his raising — and his Noxious Fumes makes every hero likelier to miss for 3 turns. His zone's
  Rotfiends feed the same loop: each one's Corpse Explosion fills the bar a kill's worth, and he can stand it back up, once.
- **THE WITHERED WARDEN, THE FOREST OF OLD's BOSS, IS THE SECOND BUILT TO IT (KE; the designer's ruling, *Kill the grove
  first*) — A KILL-ORDER CHECK: cut its warband down first, then the Warden alone.** Rootbound: while any other body of its
  warband stands, it takes a share less of every damage that reaches it — a blow, a tick, a reflect. A strike is cut where
  `_resolve` computes its figure, beside Shielded; every other door call that prints or books its figure cuts it on the
  line above the door (`_rootbound_precut`), so what is floated and credited is what lands; and the unit's two damage doors
  (`BattleUnit._rootbound_cut`) cut whatever still reaches them whole. Break damage never. Alone, it takes the whole. The share is the designer's,
  held in its data (`data/enemies.json`'s `rootbound`), and no other kind carries it. Its Wild Growth tends the grove and its
  escort's menders Raise a fallen body — since KH §1 the Grave Totem alone of the Forest's, the Grove Tender holding the Orc
  Shaman's kit — which keeps it rooted, so the menders fall first. **The chip is a display chip**,
  so no dispel answers the question; only the kill order does. The bot marks past it while another body stands (DV38).
- **THE ASH-WROUGHT TYRANT, THE SCARLANDS' BOSS, IS THE THIRD BUILT TO IT (KR; the designer's ruling, *Break the Verdict*) —
  A BREAK CHECK: break it while its Verdict is declared.** Tyrant's Verdict lands on every ally, and while it is declared — a
  turn before it lands, as every move is — the Tyrant is Overheated and takes a share more of the Break damage that reaches it
  (the designer's, held in the move's data, `overheat`; raised at the Break door after Constitution, above every reducer). A
  Break throws the Verdict away and, by KR's reading of the option's *the Verdict never lands*, spends it: its cooldown starts,
  so the Tyrant cannot declare it again on the turn it lost. **The chip is a display chip**, so no dispel answers the question;
  a Break does, or the one stun that lands on an unbroken boss, which throws it away unspent. The bot marks the Overheated
  body first (DV39); `check_kr` holds it.
- **THE ICEWROUGHT TITAN, THE FROZEN PLAINS' BOSS, IS THE FOURTH BUILT TO IT (KS; the designer's ruling, *Thaw the Entombed*) —
  A THAW CHECK: keep the heroes out of the ice.** Glacier Fist lays a stack of Chilled and Entomb two (`status_stacks`), and both
  aim at the most Chilled hero (the kind's data, `cold_aim`; a taunt still wins). A hero the Titan's own chill freezes is
  Entombed: frozen until a cleanse thaws it — every cleanse that lifts a freeze, Unburden, Dispel and a Cleansing Draught among
  them — or until the Titan falls (`entombs`; the length in `_freeze_turns`, its one copy). A companion is never Entombed, and
  a hero another body freezes thaws after one turn. The bot thaws an Entombed hero first (DV40); `check_ks` holds it.
- **THE HOLLOW CROWN, THE END BOSS, IS THE FIFTH BUILT TO IT (KT; the designer's ruling, *Heed the Edict*) — A TEMPO CHECK:
  spend the cards between its Edicts.** Its Royal Edict, a move of its own on a cooldown, stands from its cast until the Crown's
  next turn, and while it stands each ability a hero uses but the basic attack costs that hero a share of its maximum health
  (the designer's, `EDICT_PCT`), paid where Branded's price is paid and, by KT's reading, never felling the hero. **The chip is
  a display chip**, so no dispel answers the question; patience does — every basic attack is free, and an item costs no turn. A
  taunt draws its blows and never holds back the Edict (KT's reading). The bot heeds it (DV41); `check_kt` holds it. A mini-boss is a composed elite fight, no boss kind, and
  not one.
- **A BOSS AUTHORED FROM NOW ON IS AUTHORED TO IT**: its record names the strategy its fight asks for, and its kit is read
  against that strategy rather than against the other bosses' figures. `check_jw` §0 reads every zone boss `Run.ZONE_DEFS` names
  and the end boss against this block — named in a bullet built to it, or in a bullet marked owed — so a zone added later reds
  until its boss is placed; `check_ke` §5 holds the Warden's.
- **WHY IT IS A VALUE AND NOT A FIGURE**: it says what a boss fight is for, and leaves the numbers to play (`docs/ways-of-working.md`,
  WHO OWNS WHAT). A strategy is the question; how hard it presses is tuning.

## STANDING DESIGN RULE — A ZONE FIELDS ITS OWN KINDS (Batch KF §2, KF's reading of the designer's word)
> **A zone written after the Forest of Old and the Scarlands fields its own kinds and takes no other zone's** — and since KH §1
> every zone does, those two included. The designer, after playing the Frozen Plains and the Drowned Barrow with the Orcs in them
> (24 November): *"enemies are not showing up in there correct zones"*; and after KG (25 November): *"lets move the orcs to
> scarlands and lets come up with enemies for the forest of old"*. The rule is KF's reading of the first; its reach to the
> Forest of Old and the Scarlands is KH's reading of the second (KH's reading 4), whose words are the designer's.

- **WHAT IT RETIRED: JS's RULING 6**, under which every kind tagged for every old roster travelled to a new one, so ten Orc kinds,
  the Orc Chief and the Hollow Crown stood in the Frozen Plains' roster from JS and in the Drowned Barrow's from JW. KF took the
  ten out of both rosters (`data/enemies.json`); each of the two fielded its own six kinds and its own boss, and since KG §1
  its own elite too, and the Barrow its own mender.
- **ONE KIND STANDS IN EVERY ROSTER, NAMED, WHILE IT IS RULED**: the Hollow Crown, the end boss, whose tags no node composes.
  **The Orc Chief stood in every roster too until KG §1**, the game's one `elite` then, without whom no elite theme composed;
  `check_kf` §2 reds on any other kind of an old zone standing in a new one, and `check_kh` §2 on any kind in two zones' rosters.
- **EACH NEW ZONE's ELITE IS ITS OWN, AND THE DROWNED BARROW's MENDER (KG §1, the designer's (a): *"Each zone's own"*).** The
  **Rimeclad Warlord** leads the Frozen Plains' elite nodes and the **Drowned Thane** the Barrow's, both written on the Orc
  Chief's figures; the **Peat Witch** is the Barrow's mender, written on the Orc Shaman's. The Chief is the Scarlands' elite
  alone since KH §1 (the Forest's own, below). With a mender of its own the Barrow composes every theme its nodes roll (`check_kg` §2 prints what
  each zone never fields).
  · **A KIND WRITTEN ON ANOTHER's FIGURES KEEPS THEM, AND ITS ZONE DRESSES IT (KG §1: the designer's (a), each kind *written
    on* its original's figures, and five answers; KH §1: the designer's answer 3, *Each copies its Orc*, "Same health, armor, speed, damage, Break
    damage and cooldowns").** Every figure of the original stands — its body, its bar, its moves in
    their order, each move's damage, Break damage, delay, cost and cooldown — and only the name, the zone, the tint, the moves'
    names, the damage type its renamed blows deal (the zone's: frost, shadow, nature) and the resists (the zone's) are its own. **A
    copy's figure the line would price otherwise is the designer's like the rest, and kept where the combat rules keep one**:
    the Maul's copies were uncooled by the designer's word (KG's answer 1, KH's answer 3), kept in `check_ji`'s `TUNED` as a record of the
    warband before KJ; **since KJ every copy is cut to its tier as its original is, and the elites' War Cry, in each Maul's place, cools at
    the designer's figure** (`check_ji`'s `KJ_RULED`), so the Witch and the Grove Tender hold no Entrench and the Bristleback no Rally.
    *Healing Wave* keeps its name, because `_enemy_support_action` finds it by it; Rally and Entrench keep
    the names every kind's spends share. `check_kg` §1 and `check_kh` §1 hold each copy to its original key by key.
- **THE ORCS STAND IN THE SCARLANDS, AND THE FOREST OF OLD FIELDS ITS OWN (KH §1, the designer's word and four answers).**
  Every Orc kind, the Wolfrider and the Ash Hurler stand in the Scarlands' roster alone, and the Rot Behemoth and the Grave Totem
  in the Forest's alone, so no two zones share a kind but the Hollow Crown. Beside the Bog Troll and the Withered Warden the
  Forest fields seven kinds of its own, each written on the Orc it replaces (the sub-bullet above), every blow nature, each
  resisting nature and soft to fire: the Thornling, the Bristleback, the Spore Lobber, the Heartwood Sentinel, the Blightcap,
  the **Grove Tender**, a mender beside the Grave Totem, and the **Antlered Huntmaster**, its elite. **A run that draws no
  Scarlands meets no Orc.**
- **A ZONE WRITTEN FROM NOW ON IS SHOWN TO COMPOSE ON ITS OWN KINDS**: a roster with no kind for a role empties every theme whose
  minimum needs that role, so the batch shows that some theme of each node composes at every budget that node can roll —
  `check_kf` §2 reads the zones off `Run.ZONE_ORDER`, asks it of every one and prints the themes each never fields, and holds
  every zone past the first two to kinds no other zone fields, and `check_kh` §2 the first two to each other — or says which
  nodes fall to `compose`'s plain fallback, and why.

## STANDING DESIGN RULE — A PASSIVE SHOWS ITSELF (Batch KL, the designer's)
> **When a passive works, the player is told three ways: a line in the combat log, a chip on the body it works through, and
> its name floating over that body.** The designer, after a playtest (28 November): *"there was no indication that blood tribute
> ever activated. when something similar to this happens, i want it to be indicated in the battle log, a chip on the respective
> enemy, as well as float text that briefly appears above the affected enemy to state it. passive traits can take the place of an
> ability for an enemy."*

- **TWO KINDS OF PASSIVE, ONE DOOR** (`scripts/battle.gd`): a KIND's own (`passives` in `data/enemies.json`; Blood Tribute, the
  Orc Bloodcaller's, the first) and the RECIPE's combo (`KJ_COMBOS`). `_kl_fired` writes the line and floats the name (a steady
  float, which draws no die); `_kl_refresh_passives` reads every chip again at the fight's start, every death and Raise and every
  turn's start. **A passive written later goes through that door, or it is the silent passive this rule retired** (KL's reading
  of *"something similar"*: every combo is a passive the warband carries; `check_kl` §2 and §3).
- **A PASSIVE TAKES A MOVE's PLACE**: a tier-N kind carries N moves and passives between them (`check_kl` §1, `check_kj` §1).

## STANDING DESIGN RULE — THE PROTECTED CORE IS THE BASELINE (Batch EB §1)
> **A protected core may be cheaper and faster than a comparable draft card. The core is the
> baseline; the draft card pays for the slot it occupies.** A measurement showing cores are cheaper
> is the design working. **Do not retune the layer on that measurement alone.**

- **THE REASONING, WHICH HAS TO TRAVEL WITH THE NUMBER.** A protected core arrives FREE with the
  spec; a draft card costs a PICK out of a capped set of slots. **A draft card paying that pick in
  initiative and in resource is the correct relationship**, not a mispricing — "cheaper to cast" is
  exactly what a designer would author on purpose if the core is the baseline the spec is built
  around.
- **AND THE COUNTER-READING, RECORDED BECAUSE NOTHING IN THE CODE DISTINGUISHES THE TWO.** EA §3
  measured **13 of 17** comparable pairs favouring the core — controlled for spec, role and
  initiative, with `PURE_BUFFS` excluded from both sides — resource cheaper 10 to 2 and cooldown
  shorter 13 to 1. **A future reader will find that same consistency and read it as a systematic
  under-pricing of the cores.** Both readings fit the same numbers. This entry is the ruling that
  the first one is intended; it is not evidence against the second, and a designer who wants to
  re-price the layer is overturning a ruling rather than fixing a bug.
- **THE 13-OF-17 IS THE INTENDED STATE AND IS NOT WHAT A GATE SHOULD CATCH.** What is worth
  catching is the INVERSION: a draft card that is cheaper on resource AND shorter on cooldown than
  a comparable core, which is a card that pays no pick and gives none back. `check_eb` §1 asserts
  it per pair, in both directions, and PRINTS the live ratio without asserting it — `check_ea` §4
  owns the aggregate direction.
- **THE UNCONTROLLED FORM OF THAT PROPERTY IS NOT A PROPERTY, AND IT IS WORTH KNOWING WHY.**
  Dropped the equal-initiative control, **21 of 96** same-spec same-role pairs already have a draft
  card cheaper AND faster — Kindled Mind at 15 Mana and initiative 1.5 against Death Ray at 55 and
  5.0. That is a cantrip beside a nuke. **At equal initiative "faster" is impossible by
  construction, so the tempo axis that survives the control is COOLDOWN**, and a gate that asserts
  the uncontrolled form reads RED the day it is written. **GU swept it over every card a hero can
  earn and holds it as a NAMED TABLE, not a property**: `check_gu` §2 names each card under a kit
  card of its class in the same role — cheaper, shorter or quicker, and dearer on none — with its
  group (the bullet below the next).
- **EVERY CROSSOVER IS NAMED RATHER THAN COUNTED, AND SINCE GU THERE ARE NONE.** EB named one — Holy's
  **Divine Plea** (0 Mana, cooldown 2) against **Renewal** (20 Mana, cooldown 3) at the same initiative in the heal
  role — and it dissolved at GS §1, because Renewal left the cores for Holy's shelf. **GS's returning cards brought three** —
  **Fireball** and **Frostbolt** (0 Mana, cooldown 0) against **Magic Missiles** (15, cooldown 2) at initiative 2.0,
  and **Aimed Shot** (20, cooldown 1) against **Powershot** (25, cooldown 2) at 3.0 — and **GT §2 RETUNED ALL THREE
  TO THE BASELINE (ruled)**: each takes the cost and cooldown of the kit card it undercut and nothing else moves.
  **A crossover's baseline is the core it undercuts, never a picked number.** **GU found a fifth the gate could not
  see**: it paired each lineage's shelf with that lineage's cores, which stopped being what a hero is offered at GP.
  **The population is every card a hero of the class can EARN — the merged pool and every boss pool — paired by CLASS
  against the kit and every engine's enablers**, and on it **Sweeping Strikes** (20 Rage, cooldown 0, a boss pick)
  inverted against the Berserker's **Bloodlust** (25, cooldown 2) at 3.0 and sat under **Crushing Blow** (20, cooldown
  2); GU §2 priced it at Crushing Blow. `check_eb` §1 asserts all five named pairs gone and no crossover at all, so the
  next inversion reds, and `check_ea` §4 pairs the same population.
- **A CARD UNDER A KIT CARD IS A FORMER BASIC ATTACK, A CARD WHOSE ADVANTAGE IS WHAT IT IS FOR, OR A GENUINE
  MISPRICING — AND ONLY THE LAST IS RETUNED (GU, ruled by the designer).** A **former basic** was free by construction
  in slot 0 until GS moved it into the pool — a category error rather than a bad price (Fireball, Frostbolt, Arcane
  Explosion, Shadowrend). A card **whose advantage is what it is for** — a swap priced a bargain on purpose, a
  cantrip, a card paid in another currency — **is not a defect: a card that is cheap because being cheap is its point
  is not one.** A **genuine mispricing** takes the cost and cooldown of the kit card it undercuts (GT's method) and
  nothing else. The first two are reported and ruled on by the designer alone. **A FORMER BASIC IS PRICED AGAINST WHAT
  IT COMPETES WITH NOW (ruled in GV's brief)**: Fireball's and Frostbolt's price is Magic Missiles' already (GT), and
  Arcane Explosion's and Shadowrend's is RULED, NOT BUILT — each is still at the price of the basic it replaced, and what
  it competes with is the pool's card of its role (`docs/reports/GU.md` §1a). **GU found a fourth shape that is none
  of the three**: a card the field role pairs with a kit card only through its catch-all bucket, whose primary tag says
  it does another job, is not the same role at all. `check_gu` §2 holds every such card as a row with its group, so a
  new one reds in the batch that adds it, and that batch sorts it.
- **THE CAP BINDING THE TWO LAYERS AT DIFFERENT RATES IS THE SAME RELATIONSHIP, NOT A SECOND
  FINDING.** `Ability.BUFF_DELAY_CAP` reaches **29.5% of the draft layer against 12.8% of the
  cores**. Under this ruling that is what a priced layer looks like beside a baseline one: the
  instrument that prices tempo reaches the side that pays. **It is not a defect and it is not a
  reason to widen `Ability.PURE_BUFFS`** — EB widened nothing and moved no magnitude.

## STANDING DESIGN RULE — THE ARRIVING-STANCE PRINCIPLE (Batch BP §3)
**EVERY STANCE ABILITY MUST BUY WHAT THE STANCE IT LEAVES HIM IN WANTS.** Cast
from Aggressive he lands in Defensive, so the ability hands him **defence**; cast from Defensive
he lands in Aggressive, so it hands him **offence**. **He is never stranded — he always arrives
holding something, and that is what makes the switch a feature rather than a tax.**
**IT IS RECORDED AS A RULE BECAUSE IT IS THE THING A LATER STANCE ABILITY WOULD MOST EASILY GET
BACKWARDS** — the intuitive authoring ("the Aggressive branch is the offensive one") produces
exactly the inverted card, and it would still read fine on the tooltip.
· **THE PIVOT IS ONE IMPLEMENTATION, `_swordmaster_switch(u)`, AND EVERY SWAP CALLS IT** (Guard
  Change, Precision Strike, Feint, Wheeling Cut, and Battle Poise's free pivot). Batch AK's Guard Change could afford to own the pivot inline while it
  was the only swap in the game; three copies of "flip it, restamp the chip, pay Pivot" drift.
· **PIVOT IS PART OF THE SWAP AND NOT PART OF GUARD CHANGE**, and that is a decision: the node's
  text reads "Switching stance grants +30% damage for 1 turn" and NAMES NO ABILITY, so a swap
  that skipped it would make a shipped tooltip false. Everything Guard Change pays BEYOND the
  pivot — its Break damage, Sunder Guard, No Quarter, the parry perfect — stays on Guard Change.
· **stance-GATED ABILITIES WERE BUILT IN BATCH BW — see its standing rule further down.** BP
  named them a future direction and deliberately did not build them; the rule they wanted is now
  written, and it is the READERS-BRANCH-AND-FLIP / GATED-REQUIRE-AND-STAY distinction.
· **"GUARD CHANGE IS THE ONLY STANCE SWAP IN THE GAME" IS NO LONGER TRUE**, and **every swap but Guard Change is
  DRAFTED**: GS §1 drafted it too, and since HL §1 it travels with the Stances as their enabler, because the designer
  took the engine and could not change stance. It is still the only UNCONDITIONAL one —
  the others cost Rage and sit on 3- and 4-turn cooldowns.
· **THE STANCES' MAGNITUDES ARE THE HEADLINE READING (HL §3, CONFIRMED AT HN §2 BY THE DESIGNER).** Aggressive +30%
  damage dealt, Defensive 15% less taken, both downsides 10%, and Formless +30% as both stances' upsides. **The other
  reading — every upside 30% and every downside 15% — is REJECTED**: under it Formless deals +30% and takes 30% less with
  no downside, and it halves what the Bared Guard's price takes back, a consequence nobody has priced. **Defensive is
  now the weaker stance; that is a playtest question, not a batch's.**

## STANDING RULE — AN ENGINE IS EXCLUSIVE, AN AXIS IS SHARED (Batch DR §1)

**TWO THINGS WERE BOTH BEING CALLED "AXIS" AND SEPARATING THEM IS WHAT MAKES THE RULE WORKABLE.**

> **An ENGINE is a rule that changes how a hero fights, for the whole run** (GK's charter) — stances,
> Loyalty, Focus, Resonance, Ruin, Faith, Mercy, Overburn, Glacial Hold, Frenzy, Block. **Exclusive to its
> class, held as a rune, three a hero at most (two until IA §2).** This is where identity lives.
>
> **An AXIS is an effect type** — single-target damage, area damage, healing, shielding,
> mitigation, control, tempo, Break, resource generation, meter manipulation. **Shared, and
> deliberately so.**
>
> **A pool is one exclusive engine plus a selection of shared axes.** A pool covering few axes
> holds one build no matter how strong its engine is.
>
> **Adding axes to a spec does not dilute its identity; the engine still gates everything.**

- **THE LIST NAMES ENGINES, AND AN ENGINE IS NOT THE STATUS IT READS (corrected at HS §1; HR §4h found it).**
  Overburn and Glacial Hold are the engines; Burn and Chilled are statuses any class's card can put on a body
  — a Hunter's Choking Smoke burns, Downwind carries either to another enemy, a Cleric's Returned Burden casts
  either back off a hero, and an Ashblade burns a hero — and the same holds for Ruin, the Old Gods' mark,
  which Downwind carries too. **What is exclusive is the RUNE that reads it.** A question about who lays a
  status is asked of the status door (`_apply_status`) and the cards, never of this list.
  · **A CARRIER CARRIES THE AFFLICTION, NEVER WHAT AN ENGINE KEEPS OF IT (HU §3a, ruled by the designer).** A Cryomancer's
    hold reaches the door as a battle-long Frozen, and Downwind's copy took that length to a second enemy — not in `_holds`,
    still on the timeline, with no limit, no charge and no release, and with the Carrion rune on every other enemy. **The copy
    is an ordinary timed freeze** (`battle.ORDINARY_FREEZE_TURNS`, the one length `_freeze_turns` gives a freeze that is not a
    hold), **chosen over leaving Frozen alone** because the card promises every affliction an ally applies; **the hold stays
    Glacial Hold's alone.**
  · **AND NEVER A CARD'S OWN BOOKKEEPING (HV §2, ruled by the designer).** *Downwind copies an affliction. It does not
    copy a status that is a card's own bookkeeping — a binding, a slot, a counter the card reads*: a copy would be a second
    instance of a thing the card counts. **Vendetta's lock and Snare Trap's snare are laid with the carry held off**
    (`battle._carry_withheld`; a card that lays its own bookkeeping through the door holds it too), and **a copy that
    skipped its original's route now takes it** — a Ruin stack through `_gain_ruin` (it primes; a Covenant takes its
    share), a poison with `_apply_poison`'s stamps. **The rule names a third, Frostbind, and the
    designer ruled its copy REFUSED, not routed (HX §0) — built (KW)**: its binding is laid with the carry held off, as the
    lock and the snare are, so a Frostbind cast beside a Downwind binds its two and no third, and Downwind's card names it
    beside them. **The Covenant half of the Ruin route is KEPT (HX §0, ruled)**: every hop is a card doing what its own text
    says and the chain is bounded — FC §2's test — so narrowing the route to the arming alone would be four lines of
    special-casing to stop two cards combining as written.

**THIS IS THE RULE POOLS ARE AUTHORED AGAINST NOW, INSTEAD OF BY FEEL.** DQ measured the
Swordmaster at ten cards making FOUR decisions — a player who had drafted four had seen everything
his pool decides — while his engine (the stance) was as strong as any in the game. **Depth of
engine is not breadth of pool, and only the second one is what a draft offer is asking about.**

### THE EXCLUSIVE AXES, AND THERE ARE TWO — NOT THREE

**ASSERTED AS PROPERTIES IN `check_dr`, NOT AS A COUNT OF EXCLUSIVES.** A count is a fact about
today; a property is the thing worth pinning.

· **COMPANION SUMMONING — THE HUNTER CLASS SINCE HB, AND NOT THE SHARPSHOOTER.** It was the Beastmaster's
  while `special: "summon"` sat on his three protected-core summons alone; HB made the pet every Hunter's class-kit
  card (`Summon Companion`, whose three calls are those three definitions), and the summon door refuses the one
  Hunter whose engine dismisses it. `_do_summon`'s other callers are Call the Wilds and a quit fight's returning
  companion. **Exclusive to a class, then, and not to an engine** — which is HA's summoning question, answered by
  the designer's ruling.
· **REVIVAL — THE CLERIC CLASS, AND WITHIN IT THE MERCY HOLDER, AMONG ABILITIES (re-pointed at HJ; it
  read *the Holy Cleric* while a hero was a lineage).** Resurrection is drafted off the Holy's shelf of the
  one Cleric pool and offered only to a hero holding Mercy (its `ENGINE_READ` row); no other class is
  handed a card carrying the special, by any pool, kit or basic (`check_dr` §2). True with a qualifier
  the gate prints rather than hides: `BattleUnit.revive()` has **four** callers, `resurrection`, the
  **REVIVE POTION**, the warband's Raise (JK) and the heroes' Rise Again (LB), and the event verb `revive_pct` is a fifth,
  which no event uses since JD. **Exclusive as an ability; not
  exclusive as a channel.**
· **COOLDOWN MANIPULATION IS *NOT* THE SWORDMASTER'S, AND THE CLAIM THAT IT WAS IS THE USEFUL
  RECORD.** `_tick_cooldowns` has **SEVEN** callers: Answering Steel and Battle Poise (his),
  **BLINK — a MAGE CLASS-WIDE DRAFT CARD whose own comment names tempo as its axis**, **BLESSING OF
  ZEAL — a draft card on the Devout's shelf** (his PROTECTED CORE until GS §1), and three node-keyed fields — `frostbound_hours`
  (which ticks EVERY hero's) and `practised_hands`, dormant since their nodes were deleted, and `follow_through`,
  which the one tree's *A Cooldown Ticks on a Crit* writes. Other sites clear a cooldown outright through `cooldowns.erase` —
  Sever on a Broken target, Hex of Ruin's perfect, Apex Predator, Overkill, Mark of the Hunt —
  plus Terminal Velocity. **What IS one implementation is the FUNCTION** (BQ extracted four
  hand-written copies); what is shared is the axis.

**BEFORE DECLARING AN AXIS EXCLUSIVE, DERIVE THE POPULATION THAT TOUCHES IT.** A one-door helper
that "only two cards call" is the shape this went wrong in: **a single implementation reads like a
single owner and is not the same thing.**

### AND THE SAME RULE POINTED THE OTHER WAY — BEFORE DECLARING AN AXIS *ABSENT*, DERIVE IT TOO (Batch DS §1)

**DR'S BRIEF WAS WRONG ABOUT AN AXIS BEING EXCLUSIVE; DS'S WAS WRONG ABOUT ONE BEING MISSING, AND
THE SECOND ERROR IS THE EASIER ONE TO SHIP.** DS's brief held that *"the Hunter class has no Break
generation anywhere"* and asked for a Beastmaster card to be the class's first. **HUNTER DRAFT CARDS
ALREADY GENERATE BREAK** — `pressure` IS Break, so a card generates it without
ever saying the word, which is exactly why an eyeball over the descriptions missed it. **UNLEASH
ALREADY LANDS BREAK ON THAT VERY POOL** and FAULT LINE is a dedicated Break card the audit scores
as one of the Sharpshooter's decisions. The proposed card would have been a second copy of a
clause already in its own pool — a BD §4 violation authored on the strength of a sentence.
· **THE MEASUREMENT IS A FIELD SWEEP, NOT A READING.** An absence claim is only as good as the
  field it was derived from; derive it from the DATA (`pressure > 0`, `heal > 0`, the `special`),
  never from the card text, because a card's payload and its prose are different populations.

### A REPEATABLE DRAFT CARD IS A LEGITIMATE SHAPE WHEN IT IS PRICED ELSEWHERE (Batch DU §1)

**PYROBLAST KEEPS COOLDOWN ZERO, AND THE REASONING IS RECORDED BESIDE THE RULING RATHER THAN LEFT
TO BE RE-DERIVED.** DQ's finding was that it is the only repeatable card in the draft; DR then gave
LUNGE a cooldown for exactly that shape. **Without the reasoning written down, the next batch reads
the two decisions as an inconsistency and "fixes" the wrong one.**

> **A cooldown is not this project's only rate limiter.** A card priced hard enough on TEMPO or on
> RESOURCE is already bounded, and a cooldown laid on top of that prices it twice.

· **DR's PRECEDENT DOES NOT TRANSFER, AND THE MEASUREMENT IS WHAT SAYS SO.** The PROVENANCE is
  identical — both were talent grants DO moved wholesale into `SPEC_DRAFT_POOLS`, and both walked
  in still carrying the cooldown a gated lane-end ability never needed. **The premise is not.** DR's
  argument was *at the end of a talent lane the price was the node, and in a pool there is no
  price*. Lunge cost 25 of a 100 bar at 3.5 delay — **ordinary on both axes**, so that was
  literally true of it. **PYROBLAST'S 6.0 DELAY IS THE LONGEST IN THE PROJECT with nothing above
  it** (three times `Ability.BASIC_DELAY`), and **its 45 mana is the SECOND-HIGHEST COST IN THE
  GAME** — the only card above it is Death Ray at 55, **which carries cooldown 3**. A full
  Pyromancer bar buys two casts with ten to spare.
· **AND COOLDOWNS TICK IN THE UNIT'S OWN TURNS.** A 6.0-delay cast has already spent three basic
  attacks' worth of tempo before a cooldown would begin counting down, so a cooldown of 3 would
  roughly HALVE the frequency of a card whose entire identity is the one enormous slow blow.
· **IF ONE IS EVER TAKEN ANYWAY IT IS ON THE UNIQUENESS ARGUMENT AND NOT THE PRICE ONE, AND IT IS
  2 RATHER THAN DR's 3** — 3 would price Pyroblast strictly above the card that is strictly
  heavier on both of the axes a cooldown is not measuring.
· **THE POPULATION IS RE-DERIVED EVERY RUN AND NOT REMEMBERED.** `check_dr` §5 prints the live
  cooldown-zero draft list on every battery. **It walks the DRAFT pools only** — their twelve lineage shelves, not the class-wide shelves — deliberately — the
  boss-pick pools are a separate census, and folding them in would make every earlier reading of
  that line incomparable. DU §5 audited them separately and ruled on nothing.

### A DEAD PLAYER CARD IS A DEAD CARD; A DEAD ENEMY DEBUFF IS AN EXPLOIT (Batch DU §2)

**THIS IS THE LINE THAT SEPARATES DU's WIDENING FROM DK's REFUSAL TO WIDEN, AND BOTH DECISIONS ARE
CORRECT UNDER IT.** DK found Empower attaching perfectly to a companion and paying nothing, and
ruled the CARD's text narrow rather than teaching `_companion_hit` to read it — because widening a
damage loop moves a balance number, which is the designer's. **DU widened it for Cripple and
Chilled.** The difference is not size and it is not confidence:

> **A player effect that lands and pays nothing costs the player a card.**
> **An ENEMY effect that lands and pays nothing costs the player nothing — it is a malus the
> player is escaping, and the chip says otherwise.** The first is a dead card; the second is an
> exploit, and only one of them is fixed by narrowing the words.

· **WHAT IT REACHED THROUGH.** `_choose_enemy_action` picks its target from `_hero_side()`, which
  holds the living companion, and `_apply_status` lands the rider on whatever was struck **with no
  companion filter** — so two enemy abilities landed a -25% that never applied. Chilled reaches one
  through the frost battle modifier, which stamps a summoned companion deliberately.
· **NARROW, AND NAMED.** `_companion_hit` reads those two statuses — and, when its hunter holds the Shared Hide rune, the
  buffs that rune names — and nothing else. **Of the hero
  strike loop's 84 multiplier terms (their general terms the shared door's since LI), 76 of the misses are unreachable BY SHAPE** — the function
  takes a float and not an `Ability`, a companion holds no engine, and every
  talent-rank field on one is always zero. **A GENERAL WIDENING WOULD HANG VISIBLE CHIPS ON A
  COMPANION THAT CHANGE NOTHING, WHICH IS WORSE THAN THE NARROW MISS BECAUSE IT READS AS WORKING.**
· **A MAGNITUDE CHANGE IS MEASURED, NOT ASSERTED, AND THE GATE IS PART OF THE RULING.**
  `check_du` §1 and §2 measure the ratios on forty seeded blows every battery run — 1.0000 before,
  0.7501 after for Cripple — because a gate that asserted the READ SITE EXISTS would have passed on
  every one of the nine statuses DT measured attaching and paying nothing.
· **AND AN EFFECT CAN BE INERT TWICE OVER.** Typed damage could be written onto a companion — the Tinderbox bargain
  wrote it until IZ §5 removed it, and nothing does now — and is still deliberately unread: **a companion's blow carries no damage type at all**, so the
  read would find nothing to apply. Fixing half of that would read as working while paying exactly
  what it pays now.

## STANDING REFERENCE — AN ENGINE, AN AXIS, AND NOW A TAG (Batch EK §1, NAMED AT EL §2)

**THREE VOCABULARIES, AND THEY ARE NOT THE SAME ONE.** DR separated the first two; EK adds the
third and it is the only one the player ever sees.

> **An ENGINE is a rule a hero holds as a rune** (GK). Exclusive to its class, three a hero at most (IA §2). Identity.
> **An AXIS is an effect type** — single-target damage, healing, control, tempo. Shared, internal
> to the design audits, and **never shown to a player**.
> **A TAG is what a card is FOR**, in seven words the player reads on the draft card:
> **DEBUFF · DEFENSE · BREAK · RESOURCE · OFFENSE · TEMPO · MARK.** Carried by every ability in
> the corpus and every authored rune, at most two a card, **the first is the primary**.

- **THE TABLES ARE `Classes.CARD_TAGS` AND `Runes.RUNE_TAGS`, AND EACH HAS EXACTLY ONE ACCESSOR.**
  `Classes.card_tags()` / `Runes.rune_tags()`, with `Classes.card_tag_line()` the ONE builder of
  the displayed string (CK §1's rule one layer down). A batch keying anything off a tag comes
  through those doors and nowhere else.
- **THEY ARE MECHANICALLY INERT AND THAT IS A RULING, NOT AN OVERSIGHT — RE-AFFIRMED AT EN §5.**
  No clause reads a tag count, no card's behaviour changes, no magnitude moves. **WHETHER RUNES
  EVER READ A TAG WAITS UNTIL THE DESIGNER HAS PLAYED WITH TAGS ON A REAL DRAFT SCREEN**, and EM
  deliberately keyed nothing to a tag while re-keying 56 clauses past them. **The game-side
  population stays where `check_ek` §3 pins it** and a batch is not owed a differential mechanism for having touched
  the rune layer. **`check_ek` §3 asserts it as a
  POPULATION** — every `.gd` in the repo is swept comment-stripped, and **EL §3 SPLIT THAT
  POPULATION IN TWO BECAUSE IT WAS TWO CLAIMS**: the files in the SHIPPED GAME that name a tag are
  pinned by name (`check_ek`'s `TAG_DEFINERS`: the files that define a tag or display one) and the
  TARGETS that check one are listed separately. **A new file in the game is the fault this
  section exists for; a new gate is not**, and rolling them into one number made writing a new
  gate indistinguishable from breaking the rule. ZERO is still asserted separately in `battle.gd`,
  `unit.gd`, `talents.gd`, `run_state.gd`, `run_sim.gd` and `ability.gd`.
- **THE VOCABULARY IS MECHANICS BECAUSE THE CORPUS DOES NOT HOLD SIX STATUS NAMES, AND THAT IS
  MEASURED RATHER THAN ASSERTED.** The six biggest status FAMILIES in the game (Burn, Frost, Bleed,
  Poison, Ruin, Mark) reached **40 of the 149 draft cards and left 109 with nothing** at GN (154 and 114 until GN moved five non-family cards into the kits). The reason is
  structural: **a status system belongs to one spec, so it does not vary inside the pool the player
  is drafting from** — the Pyromancer's shelf was 12 Burn cards of 13. The seven shipped covered **149
  of 149** at GN. Full working and the alternative set: `docs/reports/EK.md` §1.
- **SEVEN IS THE CEILING AND AN EIGHTH NEEDS AN ARGUMENT (RULED AT EL §2).** A tag only means
  something if **holding two is notable**. Every word added divides the corpus finer, and the point
  at which a pool of ten to thirteen cards stops producing a repeated combination is the point at
  which a second card on a tag stops being a signal. **Seven is where the next one starts costing
  meaning.** `check_ek` §2 pins the count as an EQUALITY so an eighth is a decision somebody made,
  and prints the spread so the claim can be re-tested rather than taken.
- **A TAG NAME IS SWEPT LIKE AN ABILITY NAME, AND THE SWEEP'S POPULATION IS WIDER THAN "EVERY
  ABILITY, NODE, STATUS AND RUNE".** EK swept those four and shipped two renames off them (WARD →
  SHELTER, TEMPO → CLOCK). **EL found three surfaces that sweep could not see** and added all
  three to `check_ek` §4: **talent and rune LANES** (`_collect_names` reads `"name"` keys, and a
  lane lives under `"lane"` — `Tempo` was the Sharpshooter's third lane in nine nodes while the
  sweep called the tag clean), **item ids and names** (`defense` is the Defense Potion, and the
  pouch button renders `Defense` on the same screen as the draft card), and **relics**. **And the
  status-LABEL arm was repaired**: it asked whether `battle.gd` contained `["Ward",` — an exact
  whole label — so it was blind to every label merely CONTAINING the word, which is why the
  `party_mark` chip reading *"Hunter's Mark"* went unseen. Every label is word-boundary matched now.
- **SOME OF THE SEVEN SHIP WITH NAMED COLLISIONS, AND THE EXEMPTION IS A LIST RATHER THAN A SKIP.**
  `check_ek` §4 compares each tag's clash set against `CLASH_EXEMPT` as an EQUALITY, so a new
  collision still trips. **MARK meets Hunter's Mark, Quarry's Mark, Mark of the Hunt, the
  `party_mark` chip and two runes (the Shared Mark and the Standing Mark) — and every one MEANS
  what the tag means**, which is not what happened to WARD
  (`Ward` meant *takes 50% less Break damage*). **DEFENSE meets the Defense Potion**, which carries
  no tag and can never render beside one on a row. **A SAME-MEANING COLLISION SHIPS AND IS NAMED; A
  DIFFERENT-MEANING ONE IS RENAMED.** That is the line EL drew, and it is the reason the two words
  the brief flagged hardest are still the words.
- **EL §1 FREED `Tempo` BY MOVING THE CHEAP SIDE, AND THE CHEAP SIDE WAS SIX STRINGS.** **THE STATUS IDS DID NOT MOVE** (`tempo`, `shattered_tempo`, `crusade_ranks`): the
  collision was the LABEL, and each declaration in `unit.gd` now names its display word so the id
  stays traceable.
- **RENAMING THE VOCABULARY COST 292 ROWS, AND THAT IS A FINDING ABOUT THE DESIGN.** `CARD_TAGS`
  and `RUNE_TAGS` hold the words as LITERALS, not as references to `TAG_ORDER` — so every row
  moved. **What did hold is the property that mattered**: no reader outside those two tables names
  a tag word, so the rename never left `classes.gd` and `runes.gd` and not one clause in the game
  had to be read. **A future rename is the same shape: two game files and a `sed`, plus the gates that pin the words
  and the documents.**
- **A TAG IS DERIVED FROM THE READ SITE, NEVER FROM THE NAME OR THE DESCRIPTION**, and on this
  corpus a field-level reading produces almost nothing: **`heal` was 0 on all 149 draft cards** at GN and
  119 of them carried a `special`. The read site of a card is its arm in `_resolve_special`, **plus
  every block keyed on its `display_name` in the hero strike loop or in the door pieces it calls (`_blow_lead` and its
  kin, since LI)** (58 abilities carry one, and
  Blood Debt's whole payload is one of them), plus the card-specific helpers those call, **plus
  whatever reads the status a setup card lays** — Aegis Wall applies `aegis_wall` and nothing else,
  and its healing is in the BLOCK handler.
- **AND THE READ SITE FOR A WHOLE TAG CAN ALREADY BE WRITTEN DOWN IN THE GAME (EL §2).** MARK's
  population is not a judgement about which cards feel like marks: **`battle.DISPEL_NEVER`'s own
  comment names them** — *"the five MARKS the party applies — covenant, quarry, snare_line,
  feinted, hunt_mark"*, with `blood_debt`, `vendetta` and `reacquire` named the same way, plus
  `party_mark` and `arcane_echo` whose card texts say *"one mark at a time"*. **That list gives TEN
  cards; EK's reading of the card texts gave six** and missed Covenant of Ash, Snare Line and Feint
  entirely. **`check_el` §1 derives the cards LIVE** out of `battle.gd`'s apply sites and requires
  the table to agree in both directions, so an eleventh mark cannot arrive with its card untagged.
- **A NEW ABILITY OR RUNE IS OWED A ROW IN THE SAME BATCH.** `check_ek` §1 walks
  `Classes.ability_corpus()` and `Runes.ids()` and requires a tag on every one, **and requires the
  tables not to outrun them either** — a row naming a card that does not exist is the shape
  `CLASS_POOLS` spent eighteen batches in.
- **`master.html` §6c IS A DERIVED TABLE NOW, NOT A TRANSCRIBED ONE (EL §2).** `check_el` §2 parses
  the section and requires its words, their order and their meanings to be `TAG_ORDER` and
  `TAG_INFO` word for word, and requires the five retired words to be absent from it. **EH proved
  that document's factual prose is asserted by nothing**; this is one part of it that is
  machine-comparable, so it is compared.

## STANDING RULE — THE THREE DOORS THAT BITE A NEW DRAFT CARD (Batch DS §2)

**ALL THREE ARE MECHANICAL, ALL THREE WENT RED ON DS'S FIRST RUN, AND ALL THREE ARE CHEAPER TO
READ HERE THAN TO REDISCOVER.**
· **A PURE BUFF ADVERTISES NO PERFECT.** `Ability.runs_skill_check()` gives a bar to damage,
  Break damage, healing, a `gated` card, and the named `DAMAGE_SPECIALS`/`HEAL_SPECIALS` — and to
  nothing else. `test_batch_bo` §5 asserts the BICONDITIONAL, so a buff carrying `perfect_text`
  trips. **Four of DS's six were authored with a Perfect and had to lose it**; SALVE kept its by
  joining `HEAL_SPECIALS`, which is honest rather than a workaround — its heal rides a status it
  applies, which is RENEWAL's shape, and that list is the answer to *"is this card a heal"*.
· **A RECAST PROPOSAL MUST EQUAL WHAT A *GOOD* CAST WRITES.** `check_co` saturates by casting at
  grade `"good"`, so `_recast_writes` proposing the PERFECT's duration improves on what is
  standing every time and the card never refuses a wasted recast. `emberkeep` looks like a
  counter-example and is not — its handler writes `EMBERKEEP_TURNS + 1` unconditionally.
  **A card whose `special` carries a POWER needs its own arm rather than a `RECAST_SELF_PLAIN`
  row**, because that table writes `power: 0`.
· **`DEBUFF_IDS` IS FOR ENEMY-SIDE AFFLICTIONS AND A HERO-SIDE BUFF MUST NEVER BE LISTED.** DS's
  brief asked for all six of its statuses there; five sit on a HERO, and listing one puts the
  party's own work inside the cleansable set for a mender's Cleansing Rite. `unit.gd`'s list names
  five existing deliberate absences for this reason. **The one that did belong is the one that
  lands on an enemy** — and being listed is what makes it feed a Survivalist's Trapper breadth. **AND EVERY AFFLICTION
  LISTED THERE HAS A GLOSSARY ENTRY AT `status_<its id>` (IR §1e)**, the id the chip's tooltip reads
  (`Glossary.status_short`): seven chips had none and Frostbind's stood under another id. Written with the status.
· **AND A FOURTH DOOR, FOUND IN PLAY: A CARD WHOSE ARM READS NO TARGET IS ON THE HERO TURN'S NO-TARGET LIST (HL §1).**
  `_player_turn` sends every other `special` to the enemy picker, so a self-cast missing from it asks for an enemy its
  handler never reads — Preparation and nine more did until HL. `check_hl` §1e derives the population every battery.
· **AND A CARD THAT FEEDS A CONJUNCTION IS NAMED IN `Classes.conj_feeds` (KV).** Its `applies_status` field names the
  ingredient, or `CONJ_FEEDS` does — a handler's write, a primed board's, a rider's; `check_kv` §2 drives every card and reds on
  one that lays an ingredient where none stands and is not named, so its draft card would hide the recipe.
· **AND EVERY STATUS THE HEROES LAY ON AN ENEMY IS IN ONE OF TWO LISTS (GM §3).** `_dispellable_buffs` is DERIVED
  from absence in both, so an enemy-side status in neither is one a Mage's Dispel strips — and Dispel's own text
  strips only BENEFICIAL effects from an enemy. An affliction goes in `DEBUFF_IDS`; a MARK, or other work of the
  heroes' that is not an affliction, goes in `battle.DISPEL_NEVER`. **Rime is tagged an affliction and stays out of `DEBUFF_IDS`,
  because that list also feeds a Survivalist's breadth and a mender's rite: a magnitude, and the designer's.**


## STANDING RULE — READERS BRANCH AND FLIP; GATED ONES REQUIRE AND STAY (Batch BW §3)
**THERE ARE NOW TWO KINDS OF STANCE CARD AND THE DISTINCTION GOVERNS EVERY FUTURE SWORDMASTER
ABILITY.** A **READER** works in either guard, does something DIFFERENT in each (BP's
arriving-stance principle decides which branch buys what), and then **SWITCHES** him — Precision
Strike, Feint and Wheeling Cut. A **GATED** card **REQUIRES** a guard: in the wrong one it is **REFUSED OUTRIGHT**
— unavailable, not a weaker branch — and casting it **MOVES NOTHING**. Sever (Aggressive) and
Battle Poise (Defensive) were the first two, and **COUNTER TIME (Defensive, Batch DR §4) is the
third**. **GETTING THE TWO CARD TYPES BACKWARDS IS THE EASIEST MISTAKE TO MAKE ON THIS SPEC**, and
both wrong versions read fine on a tooltip.
· **A GATE MUST BUY SOMETHING (Batch DR §3).** Battle Poise's Defensive requirement was pure cost
  with nothing bought by it, which is precisely why ANSWERING STEEL — cheaper, longer, ungated,
  paying the same cooldown tick plus two clauses more — held its whole payload as a subset. **A
  stance requirement with no payoff is a domination waiting to be measured.** It buys a free GUARD
  CHANGE once a turn off a parry now, which Answering Steel cannot have because it has no
  requirement to reward. **The free pivot asks `_ability_usable` about the REAL Guard Change** —
  the same door — so Formless refuses it and Guard Change's own 1-turn cooldown is respected, in
  one place rather than two that could disagree. **It is the PIVOT and not the ability**: Guard
  Change's own 15 BD, Sunder Guard's 40-to-every-enemy, No Quarter and Pivot stay on that card, or
  a Defensive build parrying twice a turn lands 80 free Break across the field every turn.
· **`_ability_usable` IS THE DOOR**, matching how Death Ray's Resonance gate and BV's nine are
  refused — so the greyed button, the bot's drafted-pick wrapper and the cast itself can never
  disagree. A gate written at resolution instead would be a different, much smaller ability.
· **FEIGNED GUARD SATISFIES THE GATE AT `_ability_usable`, AND THAT CLAUSE IS WHAT MAKES THE CARD
  WORTH A SLOT.** For its duration his ABILITIES resolve as though cast from the other stance **and
  satisfy that stance's requirement**, while he keeps the guard he is standing in. Merely changing
  the branch taken at resolution is a minor modifier; satisfying the gate is what lets an
  Aggressive build cast Battle Poise and a Defensive build cast Sever. **THOSE ARE TWO DIFFERENT
  SITES AND ONLY THE FIRST MAKES THE CARD TRUE** — test_batch_bw drives it AT THE DOOR.
· **IT DOES NOT SWITCH THE STANCE AND MUST NOT BE BUILT TO.** There is deliberately no
  `_swordmaster_switch` call in its branch and test_batch_bw asserts the absence; a later author
  adding one "for consistency with the other two stance cards" deletes the ability.
· **ONE HELPER, `_eff_stance(u)`, AND ITS SCOPE IS ABILITIES ONLY.** Callers: the stance gates in
  `_ability_usable` (Sever, Battle Poise and DR's Counter Time), the `precision_strike`, `feint`
  and `wheeling_cut` branches, and Lunge's stance-keyed wound and its Break rider.
  **SEASONED FIGHTER (the passive), KILLING EDGE, BRACING AND UNTOUCHABLE ALL KEEP READING
  `u.stance` DIRECTLY**, so an Aggressive build under a Feigned Guard keeps Aggressive's damage
  bonus the whole time — which is the synergy the card is sold on. **Widening the helper to the
  passive would delete that, silently**; test_batch_bw pins the passive's read site.


## STANDING RULE — EVERY ABILITY NAMES WHAT IT BUILDS WITH (Batch BT §1)
**FROM TRANCHE 2 ONWARD, AN ABILITY THAT CANNOT NAME ITS COMBO HAS NOT BEEN DESIGNED YET.**
Tranche 1 asked what GAP a card filled, which was the right question against a pool of two — with
the pool that thin, anything coherent was an improvement. **At five per spec that question stops
discriminating**: five cards each filling a different gap are still five cards nobody plans a run
around. So every ability authored from here on NAMES what it is meant to be played beside — which
TALENT NODE or which OTHER CARD — and the line ships in three places: the comment
above the definition in `classes.gd`, the `Builds with:` line in master.html's draft table (which
is what a player actually reads), and the changelog entry. **A CARD THAT APPEARS IN NOBODY'S BUILD
PLAN IS A CARD THAT FILLS A SLOT.**
· **IT IS AN ACCEPTANCE TEST, NOT DOCUMENTATION, and test_batch_bt makes it mechanical**: each of
  its cards must carry both an `AXIS:` and a `SYNERGY:` line in the comment above it. A tranche that
  skips the line trips.
· **IT COMPOSES WITH THE OLDER RULES RATHER THAN REPLACING THEM.** The axis line (BO §5) still
  says what the card is FOR; BD §4's "no ability may be a strictly better version of another in
  the same pool" still binds; BR §1's name sweep still runs first. The synergy line is what
  catches the card that passes all three and is still inert.
· **WHAT IT CAUGHT IMMEDIATELY, and it is why the rule earns its keep: FLASH FREEZE WAS STRICTLY
  DOMINATED BY GLACIAL PRISON on cost, initiative and cooldown.** Writing the synergy line is what
  forced the comparison, and DR retired the card.

## STANDING RULE — A CROSS-SPEC COUPLING IS NAMED IN THE CARD TEXT, AND IS A BONUS ON A CARD THAT ALREADY WORKS ALONE (Batch DH)
**A RUN FIELDS FOUR HEROES, ONE A CLASS, EACH HOLDING AT MOST THREE OF HIS CLASS'S SIX ENGINES, SO A CLAUSE THAT NEEDS A SPECIFIC PARTNER IS DEAD MOST OF THE
TIME.** The two halves of the rule are not separable:
· **NAMED IN THE CARD TEXT.** If it is not visible on the draft card the player cannot draft FOR
  it, and **the draft screen is the only place the decision happens**. A quiet synergy is a
  coincidence, not a design. Naming it is sometimes the WHOLE change: DH's Breaking Darkness clause
  is text only — the card already amplified every source of Break, including allies', and had done
  since it shipped.
· **HUB AND SPOKE, NOT PAIRS.** The clause runs ONE WAY into a spec already built to be fed
  (the Survivalist's Trapper counts statuses from any source; the Pyromancer consumes Burn
  whoever lit it). **A two-way pair is two dead cards when either partner is absent.**
· **A BONUS ON TOP, NEVER A CONDITION.** No magnitude on the existing effect moves. A lone
  Pyromancer draws exactly what he always drew; a Holy beside a healthy party gains exactly the
  4 Mercy she always gained.
· **ANY STATUS A FEEDER APPLIES MUST BE IN `DEBUFF_IDS`** — the Survivalist's breadth term and
  the Swordmaster's Overwhelm both count that curated list and nothing else, so a status outside
  it applies, logs, reads as working and feeds them **nothing**. This is silent.
· **AND CHECK THE CLAUSE AGAINST WHAT IS ALREADY SHIPPED, NOT ONLY AGAINST THE TALENT TREES.**
  DH's brief asked for "Canis's strikes apply Bleed"; `Summon Canis` has read *"attacks with you
  for 20% of your Attack, building 20 Bleed"* for many batches. **A card's own text is part of
  the roster BR §1 tells you to sweep.** The gap was the OTHER TWO companions, and the clause
  moved to the card that sends any of them.

## STANDING RULE — SWEEP A NAME AGAINST THE WHOLE ROSTER BEFORE AUTHORING IT (Batch BR §1)
**Every ability, talent node, status and rune.** An ABILITY-vs-ABILITY duplicate is a real break —
`Classes.pool_ability` is keyed on `display_name`, so two abilities sharing one make the resolver
answer the wrong question — and must be RENAMED. Everything else is a LABEL collision: a node's
name is not an ability name, nothing resolves it, so it SHIPS AS SPECIFIED AND IS FLAGGED (the BO
Second Wind / BP Precision Strike / AV Shared Vigil precedent; renaming either is the designer's
call and one string).
· **REPORTED, NOT RESOLVED — RALLY** was also a Warden talent node (Banner row 2, deleted with the twelve trees
  at FX) and a `rally` status label. The ability needs no status of its own, so nothing can overwrite anything.
· **REPORTED, NOT RESOLVED — IRON WILL was the worst collision the project had** (resolved since: CK §2
  renamed the card Ironclad, and the node is the one tree's Iron Will since IK §4). It was a Warden
  talent node (Threat row 3) AND a live status with that exact label, and it was a WARRIOR class
  card — so **same class, same spec reachable**: a Warden holding the node could draft the card.
  Worse than BP's Precision Strike (same spec, but a node against a SPEC card). Nothing breaks, and
  **the ability's status is `ironclad` with its own chip** precisely so a Warden holding both never
  sees two chips reading the same word.
· **BATCH FK SWEPT FORTY RUNE NAMES AGAINST 708 AND FOUND TEN EXACT HITS WHERE THE BRIEF NAMED
  FIVE — and the three it missed were all SAME-SPEC.** `Cold Snap` is a Cryomancer Deep Freeze
  node, `Grace` is a Holy Mercy node, and `Vigil` is the Holy's own LANE. **Sweep the LANE NAMES
  too**; they were not in this rule's list until FK and a lane is a word the player reads.
· **RENAMED THERE: the Pyromancer rune authored as BACKDRAFT is EMBER LEAP.** The
  brief called `Backdraft` a talent node in his Inferno lane; **it is a live DRAFT CARD**, which is
  a closer collision than the one named — and the rename went ahead on the order rather than on the
  reason. **A brief's account of WHAT a name collides with is a premise like any other.**
· **REPORTED, NOT RESOLVED — BLOOD DEBT is the worst of FK's nine.** A rune and a Berserker draft
  card share one name in one spec's reachable pool, and the rune attaches to a DIFFERENT card
  (`Blood Price`). **Nothing resolves a rune by name**: `config` and `build` key on the id, and the
  only name-keyed lookup is `eligible_ids`'s PER-MEMBER pouch dedupe. **That was checked rather
  than assumed, and it is what made the two `Long Watch` runes safe as well, until FK renamed the Holy's `Carried
  Mercy`** — the Warden's and the Holy's have disjoint scopes (a class apiece since HC §1) and `_scope_ok` runs before the dedupe, so no hero can ever
  hold both and the dedupe can never mis-fire.
· **CONFIRMED AT GC — THE TIER-2 NODE IS *DEFLECTION*, AND THE NAME IS NOT REVISITED (ruled by the
  designer).** GB swept it against **746 names in ten populations** — abilities, enemies, enemy
  abilities, glossary terms, items, talent nodes, relics, runes retired included, statuses by id
  and by label, and the tags — and it met **nothing: no exact, no contained and no shared-word
  hit.** It is the precedent node's own name (`sm_composure`) and the field's (`deflection`), and
  it is what the read site's log line already prints. **The designer's own label, *Parry Ranged
  Blows*, near-misses five** — the glossary's own term *Parry*, the abilities Crushing Blow and
  Mocking Blow, the node Parry More and the status Parry Up. That sweep is the reason for the name,
  and it is recorded with the ruling so the name is not revisited.
· **HP §0 RULED TWO OF HO's CREST NAMES OUT BEFORE THEY WERE AUTHORED, AND KEPT A THIRD (the designer's).** *Cold
  Hearth* sat beside Cold Iron, Cold Snap, Deep Cold and Killing Cold, and *Gravesong* beside Grave Totem, Gravelight
  Lantern and Gravewrought Coin; neither was in the file, so it was a naming decision and not a rename — they are
  *Dead Air* and *Dirge*. **Tithe holds**: its collision is a relic's id in a table nothing resolves through
  (`check_ho` §5e pins it), and a tithe is a share of what you produce given to the whole — the rule exactly.
  `check_hp` §2f swept the new names against 1,022 names in fourteen populations: *Dead Air* near-misses the
  Survivalist's zone-boss card *Deadfall*, and ships as a named near-miss.
· **A NAME THE PROJECT's OWN PROSE TOOK UP AS THE THING's NOUN HAS ALREADY PASSED THE TEST A NEW NAME WOULD HAVE TO PASS (IW §0.1, the designer's).**
  GK's three spine runes stood unconfirmed for eleven batches while the reports, the gates and the recon took their names
  up as nouns — *a Hierophant* carries 84 of its spine's 92 record rows, *a Vanguard-taker* and *an Invoker-taker* are how
  the kit recon says it (IV §4's census) — and nobody reached for a better word. **All three are confirmed**, and each fits
  its engine: a vanguard presses forward and Momentum pays for pressing, an invoker casts and Channel is paid in Mana spent,
  a hierophant keeps the mysteries and Sanctity lengthens blessings. The census swept every ability, status, relic, node,
  rune, enemy, item, zone, glossary entry and event and met no collision; *Vanguard* contains *Guard*, which bites a
  substring matcher and no reader.
· **AND SINCE HI A GATE ASKS THE ABILITY HALF OF IT OF EVERY CARD: ONE NAME, ONE DEFINITION (`check_hi`).** Nothing
  in the battery asked it before (HH's finding); the per-tranche sweeps ask it of their own nine. `pool_ability` walks
  a CHAIN of definition tables and answers the FIRST that holds the name, so a card written into two tables leaves a
  shadowed copy that every instrument reading the pools reads straight past. **`check_hi` §0 counts every place a
  name is WRITTEN, off the source** — `Gate.definition_sites()`: every literal `display_name` in the game's scripts,
  by the function that writes it, and every ability a rune's payload builds — and asserts ONE per name, **because an
  IDENTICAL second copy is invisible to every runtime comparison**: each route then hands out the same card. §1
  compares every route that hands a hero a card and §1b a real spawn's bars, which is what sees a DRIFTED copy.
  **A new definition table joins `pool_ability`'s chain, and §0 reads the chain off the resolver's own body**, so a
  table the census does not count reds at once. **A card built at the spawn under a name it does not write is the
  kit-override shape DU and DV found**: `classes.gd` builds none (asserted), and `battle.gd`'s runtime copies are
  printed. The enemy abilities are a namespace of their own, so a shared word there is a LABEL collision: §2 holds
  the one there is — Strike, the Warrior's basic and an enemy's swing — as a named set.

## STANDING RULE — A RUNE'S CLAUSE MUST BE CHECKED AGAINST THE BASE KIT, NOT ONLY AGAINST THE
## TALENT TREES AND THE CARDS (Batch FK §7)

**The Rune of the Standing Ground was authored as *"Consecrated Ground grants Faith to allies
standing in it, not only to its caster"* and that has been the BASE KIT since Batch AW §2.** The
`cons_ground` handler stamps every living non-companion hero and `_ground_faith_tick` pays whichever
hero holds it — so the rune would have installed, logged nothing and changed nothing. **BR §1's
sweep would not have caught it**: the NAME is clean, and what collided was the CLAUSE.
· **THE SECOND PREMISE WAS FALSE IN THE OPPOSITE DIRECTION AND THAT IS THE OTHER HALF OF THE
  LESSON.** The brief also said *"Fervor is the node that already extends the ground to allies"*,
  and Fervor's own `desc` says **"It grants no extra Faith at all."** So one claim said a mechanic
  exists that does not, and the other said a mechanic does not exist when it does. **Both were
  found by reading the handler, and neither was visible from the card text or the node list.**
· **WHAT TO DO ABOUT ONE, RULED HERE: DO NOT SHIP IT AND DO NOT RE-AIM IT.** A batch may not alter
  an authored rune, and a rune that ships inert is worse than one that does not ship — the two
  rules resolve to "report it, price the nearest alternatives, and let the designer choose".
· **AND THE REASON GOES IN A GATE, NOT A REPORT.** `check_fk` §6 asserts the absence AND the two
  code facts that make the rune inert, so the day a batch narrows the ground to its caster the
  gate says the rune is authorable. **A reason recorded only in prose is a reason nobody re-reads.**

## STANDING RULE — `for i in n` EVALUATES ITS RANGE ONCE, SO A CLAUSE THAT ADDS AN ITERATION FROM
## INSIDE THE BODY NEEDS A `while` (Batch FK §6)

**The rune Butcher's Bill adds a strike when a Bleed lands, and a Bleed lands INSIDE the hit
loop.** Raising `total_hits` from in there raised a number nothing read: GDScript's `for hit_i in
total_hits` builds the range at entry. **Berserk expands the same variable and needs none of this,
because it expands it BEFORE the loop** — whether a bleed landed is not knowable until the roll
inside, and that is the whole difference.
· **THE CONVERSION IS MECHANICAL AND MUST BE CHECKED FOR EXACTLY THREE THINGS**: the increment goes
  at the TOP (so a `continue` still advances — there are none at that level today), every `break`
  is unchanged, and any `hit_i == total_hits - 1` now means *"the last hit including an added
  one"*, which for a crit-on-the-last-blow clause is the correct reading and not a side effect.
· **`test_batch_br` §1 SLICES THAT LOOP BY FINDING ITS HEADER** and its own
  locator guard ("the hit loop is locatable") is what caught the change. **A suite that
  locates code by a string is a pin on that string** — re-point it, never delete it.

## STANDING RULE — A SHARED SECOND-RESOURCE CARRY NEEDS ITS OWN KEY (Batch FK §4)

`second_resource` is **Mercy, Resonance and Focus**, one field wearing three names. FK authored two
runes that carry a meter between battles — the Arcanist's Resonant Core (a tenth of it) and the
Holy's Carried Mercy (all of it) — and **they bank to two SEPARATE keys on the party member**
(`fk_resonance_carry`, `fk_mercy_carry`), tested by `second_resource_name` and never by the field.
· **ONE KEY WOULD HAVE PAID THE WRONG METER.** A Cleric and an Arcanist in one party both write
  `second_resource` at `sync_victory_state`; a shared key means whichever synced last decides what
  the other opens the next fight holding.
· **THE BANK IS WRITTEN ON VICTORY AND ERASED AS IT IS READ**, so a wipe carries nothing and a
  stale key cannot survive into a fight that did not earn it.

## STANDING RULE — A RETIRED RUNE'S NAME IS NOT FREE, AND THE LIVE POOL'S NAMES ARE BARE
## (Batch FK §2a)

**Two naming rules bind the rune pool that BR §1's roster sweep cannot see**, because they are
about the POOL'S OWN CONVENTIONS rather than about whether a name exists. FK's brief got both
wrong, and both were caught by gates that already existed.
· **A RETIRED ENTRY STILL OWNS ITS NAME.** `test_runes`' schema walk asserts no two entries share a
  `display_name`, **retired included**, and ES §1 is why it is load-bearing: `display_name` used to
  prepend a tier or the Scarred word, so two entries could share a `name` and still be distinct
  runes — **they cannot now**. A retired entry is KEPT and still resolves through `config` /
  `build` / `display_name` (EO §3), so two entries sharing a name is two resolvable runes wearing
  one word.
· **THE LIVE POOL DOES NOT WEAR `Rune of the …`.** All 21 EZ/FC runes are bare — `Deepening Hex`,
  `Standing Wall`, `Keen Focus` — and `check_fd` §3 pins the long shape as the RETIRED pool's, with
  a floor on the retired side proving the shape is really theirs. **A NAME A BRIEF WRITES IN THE LONG SHAPE SHIPS
  BARE** — FK's thirty-nine, and HN's *Rune of Forbearance* as `Forbearance`, the one-word register of `Clarity` and
  `Abundance` — unless the designer rules the long shape for that rune, which is a line in `check_fd` §3 as well as
  the data. **FORBEARANCE BARE IS CONFIRMED (HO §0), AND ITS LONG SHAPE WAS THE BRIEF'S ERROR, NEVER AN OPTION WEIGHED
  AND REJECTED**: the game never held *Rune of Forbearance* — the rune had been `Fourth Stack` since FK — so nothing
  was reversed, and the confirmation is no ruling against the long shape. **A CREST RUNE IS BARE-NAMED TOO**:
  `check_fd` §3 walks every id and reads no scope, so the `party` scope is inside it by construction.
· **THE TWO INTERACT, AND FK'S FIX WAS ONE EDIT.** Bare-naming thirty-nine runes authored as
  *"Rune of the X"* turned §3 green AND removed four duplicate names at a stroke — under the pool's
  own convention the brief's *"a retired name is free"* becomes TRUE. **Nothing RESOLVES a rune by name — and that does not make a duplicate safe**,
  because the schema refuses it regardless and the schema is what the next batch meets.
· **BATCH FO SWEPT `Shared Mark` AGAINST 1,363 LABELS — 0 EXACT, 0 CONTAINMENT, AND NINETEEN
  SHARED-WORD NEAR-MISSES WHERE THE BRIEF NAMED FOUR.** The sharpest is one the brief did not
  name: **`Quarry's Mark` is a live SHARPSHOOTER card in his own reachable pool, read by the very
  function the new rune sits beside** (`_sharpshooter_focus` doubles Focus off an enemy wearing
  `quarry`) — **same spec, same mechanic, same meter.** It SHIPS and is FLAGGED: the status id is
  `quarry` and not `mark`, so no chip reads one word twice. **SWEEP THE STATUS IDS AND THE LANE
  NAMES AS WELL AS THE LABELS** — three of these nineteen are ids no card prints.
· **REPORTED, NOT RESOLVED — `Overkill` WAS TWO LIVE TALENT NODES AT ROW 7 IN TWO TREES** until FX deleted both:
  `bz_warcry` (berserker / Warpath) and `ss_overkill` (sharpshooter / **Penetration**). A label
  collision, so it shipped. **ITS ONLY HOME WAS A COMMENT BESIDE ONE OF THE TWO NODES AND THAT
  COMMENT HAD THE LANE WRONG** — *Precision* for *Penetration* — which is why `check_fo` §3
  asserted the pair off the trees until FX deleted both nodes. **A collision recorded only where one half lives is a
  collision the other half's author never meets.**
