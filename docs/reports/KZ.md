# Batch KZ — Reckoning, the Fifth Conjunction

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KY landed (`2ccc6c5`), its closing message said one conjunction is
left, Reckoning, waiting on its re-cut, and the designer answered *"Yes, Reckoning next"*. The design pass read out what exists
(Reckoning is Ruin + Broken, RULED, NOT BUILT at HS §4; Broken is a meter, so HU owed it a re-cut naming the Warrior's half) and put
one question with three options — what partners the Occultist's Ruin, and what does it do — and the designer took **The bill comes
due (Recommended)**: *"Ruin + Stunned. Every Warrior's Pommel Strike and every Hunter's Snare Trap can make it. As it forms, the
Ruin is primed whatever its stack count, so the Old Gods' blast goes off at the start of the enemy's next turn, and the stacks
stay. A boss takes a Stun only once Broken (or from a Perfect Pommel Strike), so on a boss the old Break is still in it. Same
timing as Seize, no new number, and Stunned is in no other conjunction."* (`RECORD_KZ.md` in KZ's work folder, verbatim). Balance
stays parked by the designer's word at KR (*"dont worry about balancing ,we need to get all the core systems in before we do any
balancing"*): nothing is priced. KZ declares **Lane A**: game code, a new gate.

**THE VERDICT: DONE — RECKONING, THE FIFTH AND LAST CONJUNCTION, BUILT AS THE DESIGNER's *THE BILL COMES DUE* ON THE DESIGNER's *YES, RECKONING NEXT*: A RUIN AND A STUNNED ON ONE ENEMY JOIN INTO ONE CHIP, AND AS IT FORMS THE RUIN IS PRIMED WHATEVER ITS STACK COUNT, SO THE OLD GODS' BLAST GOES OFF AT THE START OF THE ENEMY's NEXT TURN AND THE STACKS STAY; A BOSS TAKES THE STUN ONLY ONCE BROKEN (OR FROM A PERFECT POMMEL STRIKE). IT RIDES THE PATH SEIZE's FORMING ALREADY TAKES, A ONE-ROW TABLE BESIDE SEIZE's, AND THE RUIN's OWN PRIMER, EXTRACTED SO THE RUIN's GAIN AND THE FORMING SHARE ONE WRITER; A TRAP's SPRING, WHICH LAYS ITS STUN AFTER THE TURN START HAS READ THE PRIMER, READS IT AGAIN. EVERY CONJUNCTION HS §4 DESIGNED IS BUILT. `check_kz` HOLDS IT (75 CHECKS; 30 CONTROLS BIT, TEN OF THEM HEAD's COPIES OF THE GATES KZ REPAIRED, EACH RED ON WHAT IT WAS REPAIRED FOR; THE FRESH READER's TWENTY FINDINGS AND RECON 1's ONE RED REPAIRED AND REPLAYED); THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 853 / 0 OVER ITS 208 RECORDED TARGETS, EVERY LINE OF ITS PREDICTION AND OF THE READ-BACK's HELD AND EVERY STEP OF LANE A's FLOOR RUN (§4), THE BLOCKS' READER's REPLY BEFORE THE FIRST LANE EDIT; BALANCE WAITS, THE DESIGNER's WORD: NO FIGURE WAS CHOSEN. NO QUESTION IS PUT; SEVEN READINGS STAND FOR THE DESIGNER TO CONFIRM, THE CHIEF OF THEM THAT A TRAP's RECKONING BLASTS AS IT SPRINGS, SO THE TURN ITS STUN COSTS CANNOT TICK ITS ONE-TURN PRIMER AWAY.**
- **Reckoning, built** (§1): one row in the table, a one-row table of its own (`FORM_PRIMES`) beside Seize's `FORM_LAYS`, and the
  Ruin's own primer, extracted so the Ruin's gain and the forming share one writer; no figure is new. **Every conjunction HS §4
  designed is built**: Rupture, Seize, Marrowfire, Foxglove, Reckoning.
- **The sim tests the code** (§2): no error in 200 fights; 96 Reckonings against the warband and 12 against the Ash-Wrought Tyrant (every one after it BREAKS), every one primed as it formed, every primer blasting or its bearer falling first, and every trap's Reckoning (30) blasting in the turn start its spring fired; replayed on the readers' build (00:15:02), a fresh draw, with the same outcome (96 and 12 formed, every one primed, 43 trap Reckonings each blasting as it sprang); no figure read.
- **The room**: Reckoning's bullet, FOUND AT HT's rite read, two closed matters and four whole blocks archived, 6,101 B (§3); `docs/state.md` closes at 524,815 B, 1,347 B under KY's close and 7.49 KiB under its ceiling, above the 6 KiB margin.
- **What it does not do**: no figure moved, and no sim figure on record was re-taken; Transference still leaves a primer on the
  body it empties (FOUND AT KZ); nothing lays a Ruin on a hero, so a hero carries no Reckoning today.

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`2ccc6c5`) before any edit (`report/premises.md`, P1–P9, in KZ's work folder), with the rows the blocks' reader
settled.

| | The record said | At source | Taken |
|---|---|---|---|
| P1 | Reckoning is Ruin + Broken, RULED, NOT BUILT (HS §4); a re-cut is owed because Broken is a meter (HU), naming the Warrior's half — Sunder, Stunned or Mocked | **Holds**: Sunder is Marrowfire's half (KX), Mocked Foxglove's (KY); Stunned is in no row | The design pass settled recipe and effect (*The bill comes due*) |
| P2 | Ruin is the Occultist's: battle-long, no ceiling, primed at every tenth stack; the primer blasts at its bearer's next turn, and the stacks stay | **Holds**: `_gain_ruin` is the one gain site and lays nothing with no Occultist standing; the blast fires in the turn start above the Stun's branch, so a Stunned bearer still blasts, then loses the turn | The primer's writer extracted (`_prime_ruin`), the gain and the forming its two callers |
| P3 | Pommel Strike Stuns; Snare Trap's spring Stuns; a boss resists a Stun until Broken | **Holds, and wider**: Counter Time's own cast, Snare Line, Deadfall, the Aper's third charge and Seize's forming Stun lay one too; the boss door refuses an unforced Stun on an unbroken boss, and a Perfect Pommel Strike forces it | The label is the census's (`check_kv` §2) |
| P4 | `FORM_LAYS` is how a conjunction acts as it forms | **Holds, and Stun-shaped**: its every row lays a Stun, its log and readout key say a turn lost | A table of its own (`FORM_PRIMES`) and a branch of the forming rider; `check_ku` §1's `FORM_LAYS` asserts untouched, its designed list repaired (the blocks' reader's H3) |
| P5 | The readout's conjunction row writes fixed keys (KU) | **Holds** | A `primed` key and `conj_form_primed` (primed, already, none) |
| P6 | `set_ruin_stacks` and the rite look at the top level only (FOUND AT HS, FOUND AT HT) | **Holds**: Transference's set would find no Ruin inside a Reckoning; the rite asks `ruin` alone (dormant since KJ) | Both re-pointed to the Ruin wherever it stands |
| P7 | Ruin rides every Occultist affliction (the Wrath of the Old Gods) | **Holds**: the Wrath marks wherever its holder lands an affliction; handlers lay their own | The census seats the engine off the caster (KV's reading 3), both arms proved (`check_kv` §2d) |
| P8 | A status a conjunction lays as it forms meets the door, so it can complete another | **Holds**: a Seize forming on a lone Ruin makes a Reckoning too | One rule; the gate drives it (`check_kz` §3) |
| P9 | The name *Reckoning* is clean (HS §3's sweep) | **Holds** | Kept; `check_kz` §7 sweeps its near-misses |

## §1 — RECKONING

**What a player sees**: a Ruin and a Stunned on one enemy join into one chip, *Reckoning* (`Rn`). As it forms, its Ruin is primed
whatever its count — one stack or nine — so the Old Gods' blast goes off at the start of the enemy's next turn, before the Stun
takes that turn, and every stack stays. The Reckoning ends with its Stun, and the Ruin stands alone at its stacks. A body primed
already takes no second primer (one blast); with no Occultist standing nothing is primed, as a Ruin is laid by nobody then. **A
Reckoning a trap forms blasts as it springs**: a snare, a line or a deadfall springs at its victim's turn start, after the blast
was read, and the Stun's lost turn would tick a one-turn primer away — so the turn start reads the primer again below the
springs, and the blast lands on the turn the Stun costs. One Suffering's drip forms blasts at once too: the drip sits above the
first read. A boss takes the Stun only once Broken, or from a Perfect Pommel Strike.
The chip's text, the combat log (*its Ruin is primed — the blast comes as its turn begins, and the stacks stay*), the glossary and
the draft label (*Conjunction: Reckoning (Ruin + Stunned)* on every card whose own cast, spring or called beast lays either half)
say so.

**How**: one row in `CONJUNCTIONS` (`"reckoning": ["ruin", "stunned"]`, fifth), one in `FORM_PRIMES`, and a branch of the
forming rider (`_conj_form_prime`) that calls the Ruin's own primer (`_prime_ruin`, the writer `_gain_ruin` already used, now a
function both call) with no source: it is no hero's landing, as a tenth stack's is not (and Downwind, whose carry reads afflictions only, carries
neither). **No figure is new**: the blast is the
Ruin's own, at 0.90 of the Occultist's attack (a tenth either way), whatever its count. A turn-start line below the springs (`_spring_primer_blast`,
above the Stun's branch) fires a primer a spring's Reckoning laid in that same pass — Suffering's reason (BU), a status that
lands after the turn start read it. The readout books the forming's outcome (`primed`). `set_ruin_stacks` finds a Ruin inside a
composition, so Transference moves stacks onto and out of one, and onto a Stunned body makes one; the rite takes a Reckoning
whole, primer and all.

**Held by `check_kz`**: the table's five rows in order, the row and its chip, the half tables, the primer's one writer and both
its callers, the glossary (§1); forming both ways, a Pommel Strike and a sprung Snare Trap making one, no Ruin or Stun written
around the door (§2); the primer at one stack and at nine, once, none with no Occultist, a boss refusing and a Broken one primed,
a Perfect Pommel Strike, a Seize's Stun completing one (§3); the turn start's order, the blast driven, the stacks kept, a trap's
Reckoning blasting as it springs (§4); the depth writer, the Shared Ruin and Transference inside one (§5); the rite (§6); the
draft label and the name's sweep (§7); the documents (§8); the player's files (§9).

## §2 — THE SIM, A CODE TEST

**The sim tests the code and reads no figure** (KA's word; balance parked at KR). Each arm 100 fights on `lanes/sk`, a clone of
the build of 23:47:57, the lineup Berserker, Pyromancer, Occultist and Survivalist (`DOD_SIM_SPECS` in slot order: warrior, mage,
cleric, hunter), the battle log on (`DOD_SIM_DEBUG=1`, which moves no die); the prediction written before the launch
(`logs/PREDICT_SIM.md`; `tools/sim_kz.sh`):
- **kz** (two Orc Raiders and an Orc Archer): no error; **96 Reckonings formed** — 68 the Berserker's Pommel Strike landing its
  Stun on a Ruin, 27 the Survivalist's snare springing on one, 1 the Occultist's Ruin landing on a Stunned body — **every one
  primed** (none primed already, none with no Occultist). Of the 96 primers, **85 blasted and 11 bearers fell first** (7 to a Burn's or a Poison's tick at their own turn start, 4 to a hero's blow before it) — the sim's own count, `blasts=85` — none lost; **all 27 trap Reckonings blasted in the turn start their spring fired**.
- **tyrant** (the Ash-Wrought Tyrant alone): no error; **94 Stuns refused** before a Break, and **12 Reckonings formed, every one
  after the Tyrant BREAKS** (9 a Pommel Strike, one of them Perfect on a Tyrant already Broken, 3 a sprung snare; no Perfect forced one on an unbroken Tyrant); 5 blasted, 7 Tyrants fell to a blow first (six a hero's, one Canis's); all 3
  trap Reckonings blasted as they sprang.
- **The prediction missed one line**: it wrote *blasts at least the primed* beside its own hedge *unless the bearer falls first*;
  the fates above account for every primer. They were first booked 84 and 12: `scratch/primer_fate.py` keyed a body by its name, and the warband fields two Orc Raiders, so one Raider's death read as the other's (the fresh reader's F18); `scratch/sim_read.py` now books a death only where its bearer's Reckoning ends with it, and reads the sims' own counters back.
- **Replayed on the readers' build** (`logs/sim2/`; `lanes/sk` remade from the build of 00:15:02, after the readers' folds moved the forming's chip and log words; the final build, 01:53:50, moved three texts in the game and one in the routing since, and no mechanism; the sim unseeded, so a fresh draw; `scratch/sim_read.py`, mended as above): **kz** no error, 96 Reckonings (57 a Pommel Strike's, 39 a sprung snare's), every one primed, 82 primers blasted and 14 bearers fell first (8 to a tick, 6 to a blow; `blasts=82`), all 39 trap Reckonings blasted in the turn start their spring fired; **tyrant** no error, 96 Stuns
  refused before a Break, 12 Reckonings (8 and 4), every one after the Tyrant BREAKS, 5 blasted and 7 Tyrants fell first, all 4 trap
  Reckonings blasted as they sprang. Every line of its prediction (`logs/PREDICT_SIM2.md`) held.

**What the sim does not show**: a body primed already (none met one) — `check_kz` §3 drives it, and the control Z2 bites there;
no Occultist standing — §3, Z3. **No figure is read and no comparison drawn**; no figure on record met a Reckoning (FOUND AT KZ).

## §3 — WHAT ELSE MOVED

**The game files**: `scripts/battle.gd` (the conjunctions header: Reckoning built, the fifth; the row in `CONJUNCTIONS`;
`STATUS_INFO["reckoning"]`, chip `Rn`, its words *as this body's turn begins*; `FORM_PRIMES`, its one row, and the chip line for its half; the forming rider asking it
before `FORM_LAYS`; `_conj_form_prime`, the three outcomes — primed, primed already, no Occultist — said on the chip and in the
log and booked; `_prime_ruin`, the primer's one writer, taken out of `_gain_ruin` so both call it;
`_spring_primer_blast` and its line in `_run_battle`'s turn start below the springs and above the Stun's branch; the rite's pick
taking a composition that holds a Ruin, primer and all; the primer's own row, *as this unit's turn begins* (HEAD's *when this unit next acts*); the forming's chip and log, *as its turn begins*;
Transference's comment, a Stunned body's Reckoning); `scripts/unit.gd` (`DEBUFF_IDS` gains `reckoning`; `set_ruin_stacks` sets
the Ruin where it stands, inside a composition too); `scripts/classes.gd` (`CONJ_FEEDS` names Snare Trap's Stun beside its
Poison, and Counter Time, Deadfall, Snare Line and Savage Sweep for a Stun, Bewitch, Covenant of Ash, Suffering, Transference and
Anointing for a Ruin; its header a trap's, a wound's, a blade's and a companion's lay, and the Old Gods' mark fed by no card);
`scripts/readout.gd` (a conjunction row books `primed`, `conj_form_primed`, and its key note says so); `data/glossary.json`
(`status_reckoning`; the `conjunctions` entry names five; the Ruin and Stunned entries name it).

**Eleven gates repaired to intent, each with its reason beside it, and HEAD's copy of the ten it reds run against KZ's tree (§4's controls; `check_jg`'s edit is the convention's, which reds nothing)**:
`check_ht` §3 (the built rows read five; Contagion's old id stays unwritten) and its header; `check_ku` §1 (Reckoning leaves the
designed list) and §9 (*Reckoning is the fifth, built at KZ*); `check_kx` (STILL_DESIGNED loses Reckoning; §8's needle follows
the block) and its header; `check_ky` (the table five, Foxglove still fourth; the entry names five; nothing stays designed;
Snare Trap's label reads two lines; §8's needles), its header, its constant's comment and its print; `check_kv` §2 (the census
primes a Ruin and a Stun, drives a line, a deadfall and a wound before it counts, strikes an anointed blade forward, and seats the
Old Gods' engine off the caster — §2d proves the hold with both arms on its own board; 36 → 40 checks, its row moved with the
reason); `check_il` §1a (the primer's sourceless lay moved into `_prime_ruin`); `check_jg` (Reckoning leaves the reserved names);
`check_jp` §3 and `check_js` §2 (the statuses authored since each landed gain `reckoning`); `test_batch_ce` (the glossary
123 → 124); `check_ek` §3's `TAG_CHECKERS` (`check_kz` joins the gates that read the tags, with its paragraph, listed before the
pre-run).

**The new gate and its records**: `check_kz.gd` (75 checks); its row in `run_battery.sh`'s list and in `baselines.json`
(`check_kz` 75, after `check_ky`'s); `check_kv`'s row 36 → 40, with its reason; `pin-manifest.json` rebuilt with it;
`docs/reports/IU-rules-census.tsv` (KZ-001, Reckoning's half, HELD by `check_kz`; S2-174, S2-177 and S2-178 re-read for a Ruin
and a Stun at the door and the table five; KU-001 re-read for a sourceless primer; KX-001's and KY-001's lines re-pointed);
`docs/reports/KF-cuts.tsv` (`reckoning`, a debuff in `DEBUFF_IDS`); `docs/reports/KZ-routing.md`, the routing of record.

**The documents**: `docs/master.html` (the status table's Reckoning row, Stunned's, and Ruin's and its primer's: *detonates at the start of
its bearer's next turn*, at once where a trap's spring or Suffering's drip forms it; the conjunction block: *Five are in the game*, Reckoning's paragraph;
the log, label and readout sentences, the label's trap and companion; the stamp); `docs/changelog.html` (KZ's entry,
newest first); `docs/design-notes.md` (why the bill comes due as it forms, and why a sprung Reckoning blasts at once — at the
top); `CLAUDE.md` (the conjunction block: Reckoning built, the fifth, none left designed; the form door's two readings, the
primer the Ruin's own and a trap's Reckoning blasting as it springs; the presence list names `set_ruin_stacks`; the Ruin's line;
the RESERVED block's line); `docs/state.md` (KZ's RULINGS OWED and FOUND AT KZ with their rows, KY's row beside them; THE FOUR OTHER CONJUNCTIONS,
Reckoning's bullet archived and its heading's first words kept for the gates that read it; FOUND AT HS's `set_ruin_stacks` reader closed (its `log_bleed_chip` stays, Bleed no ingredient) and FOUND AT HT's rite read, closed; the record's sentences KZ made false; THE CROSS-TARGET SUPERSESSIONS' row; TO WATCH IN PLAY; the tally;
the sim's recorded figures' row; KQ's note on what its re-take met; the look-list's KZ row; the WHERE) and
`DoD-archive/state-archive.md` (Reckoning's bullet out of THE FOUR OTHER CONJUNCTIONS, re-cut and built; FOUND AT HT's rite read, closed by KZ's reading 7; and
what the close-read's archive census took for room at High and Medium — FOUND AT KH's Forest item (the designer's *Play it as
built*) and FOUND AT GN's Tripwire item (GN-4 accepted as built at JZ), each word for word, and four whole blocks in KR's
struck-heading form: GO's RULINGS OWED (its one item a record, so DV19's pointer in `docs/reports/IU-bot-divergence.tsv` follows it
into the archive), THE SKILL CHECK'S DIFFICULTY IS RULED AND BUILT, THE DRAFT AUDIT and THE THREE PRICING QUESTIONS — 6,101 B of text by the build's own count, Reckoning's bullet and the rite read included and no index row (the census put High and Medium at 6,684 B off the state, their index rows included). The census screened every candidate against every string literal of the root
gates and suites, every pin of `pin-manifest.json` and every field of every census TSV, and grepped each High and Medium one
phrase by phrase (none carries a line citation); the second literal sweep read every literal that left (§4): `check_jr` §3's two OWED rows for the
archived blocks take its archived path, and print it).

## §4 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step with its time (`PROGRESS.md` and the files' own times; where they part, both are given) — the steps that ran beside one another (the readers, the chain, the pre-run) are dated, not ordered:
- **The design pass**, in conversation after KY landed: what a re-cut Reckoning does, read against the code (HS §4's recipe, HU's
  re-cut rule, the Warrior's three halves and the two already taken), one question and three options; the designer took *The bill
  comes due*. `RECORD_KZ.md` (22:43:46) holds both words verbatim, with the question each answered.
- **The readings at the open** (22:44:25, `tools/readings_kz.sh open`): the player's 90 files by md5; 624 user-data folders; the
  boot time. The player's folder is read only for those md5s and that count: nothing written or launched there.
- **The push check**: `origin/class-merge` at `2ccc6c5`, local HEAD, no tracked change, at 22:44:28 (`push_open.txt`); and again before the landing, after the run of record and its read-back: the same, at 03:30:07 (`push_close.txt`).
- **The routing of record before any edit** (`docs/reports/KZ-routing.md`): the subjects (`report/subjects.md`, 22:44:44),
  `route.py` on HEAD's state, the cut (`route/route_cut.md`, 22:45:01).
- **The premises at source** (`report/premises.md`, P1–P9, 22:49:18) and the plan (`report/plan.md`, written 22:49, kept with
  the blocks' reader's findings at 23:28:11).
- **The blocks' reader** (`report/blocks_reader.md`, 23:18:44): **3 HIGH, 7 MEDIUM, 10 LOW**. **Its reply came before any lane
  edit** (the first, b1's first build, 23:27:29): Lane A's order kept. H1 a Reckoning a spring makes never blasted — its one-turn
  primer ran out in the turn the Stun costs — so the turn start reads the primer again below the springs (`_spring_primer_blast`,
  KZ's reading 5); H2 `check_il` §1a re-pointed at the primer's one writer; H3 `check_ku` §1 repaired with §9; M1 the census seats
  the Old Gods' engine off the caster and §2d proves the hold both ways; M2 `set_ruin_stacks`' three callers read; M4 and M5
  `CLAUDE.md`'s conjunction block and the Ruin's and the primer's own words; M6 the rules census's rows; M7 FOUND AT HS's and HT's
  bullets closed, not their blocks; L1 `Rn` (reading 2); L3–L6 as wording or a pin; L8, the rite ranking a Reckoning by its Stun's one-turn clock, FOUND AT KZ's third item. M3 — Transference out of a
  primed Reckoning leaves the primer behind — is FOUND AT KZ, not built.
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_kz.py`, `docs_kz.py`, `gates_kz.py` and
  `gates_kv_kz.py`, `state_kz.py`, `where_kz.md`, `rulings_kz.md`, `found_kz.md`; `check_kz.src` converted to `check_kz.gd`; the
  routing's `tools/routing_kz.py`; each kept as it stood before a fold — `.pre-gw`, `.pre-ntr`), every anchor asserted once, the tree
  built fresh from a clean clone each time (`tools/build_kz.sh`, the documents before the instruments: builds at 23:27:29, the game,
  documents and gates; 23:35:15, the feeds and the labels; 23:47:57, the first controls' repairs; 23:53:44, the `check_gw` repair;
  00:07:50, the new text's reader's fold; 00:15:02, the close-read's fold and the archive — its state written then, its end printed 00:15:06; 01:03:10, the fresh reader's fold); the landing behind the hash guard.
- **A new gate**: `check_kz`, 74 checks on the first builds and 75 since the `check_gw` repair, in nine sections; `run_battery.sh`
  and `baselines.json` (its row; `check_parse` 284 → 285) carry it. Its standalone runs: 74 / 4 at 23:27:49 on the first build, as
  `logs/census1.predict` named for §7 (Snare Trap and Covenant of Ash before the feeds) and §8 (the state not yet written), and one
  it did not name — §3's readout check at nine stacks, a fault in the gate's own reading of the readout's rows; 74 / 1 at 23:35:27
  (that check); 74 / 0 at 23:36:57, the gate mended and nothing rebuilt between; 75 / 0 at 23:53:50, 00:07:57 and 00:15:12.
- **`check_kv`'s census on the first builds**: 40 / 1 at 23:28:39 — Snare Trap's, Counter Time's, Deadfall's, Snare Line's and Savage Sweep's Stun, and Bewitch's, Covenant of Ash's, Suffering's and Transference's Ruin, landed and not yet named (Anointing's Ruin landed once its drive was repaired, for the second census) (the feeds were written from the
  census, KZ's reading 8); 40 / 0 at 23:36:17, and at every build since.
- **The literal sweep** on the build of 23:35:15 (`logs/litsweep_r1.tsv`, 23:44, before the first prediction that read it):
  31,802 literals over 30 files, **LOST 12**, none a needle a gate reads from the file that lost it — *Reckoning is designed* from six files, which `check_kz` holds to assert it gone; `reckoning` in `check_ku`, `check_kx` and `check_ky`, and `foxglove` and
  `status_foxglove` in the state, held as keys of the game's tables and glossary, never as needles on those files; *Four* in
  `check_ky`, held by suites that open neither it nor the manifest.
- **The controls** on it (`tools/ctl_kz.py`, each arm on its own clone, its FAIL lines read against the words it names;
  `logs/ctl1.predict`, `logs/ctl1/`, 23:38:12 to 23:44:51): **27 of 30 bit**. Z14 did not: `check_kz` §1 read the tag off a list
  that held Black Rot's `Rk` under its own id, so a second status wearing Reckoning's tag passed — the gate mended to read the tag
  off Reckoning's own row and compare every other status's; ZH2's want was wrong (HEAD's copy of `check_kv` seats the engine on a
  fallen Occultist, so no Ruin lands and the red is the other half's); Z19 found a check (`check_kv`'s K7) that guarded no driven
  case on its board, and the check was dropped rather than kept vacuous. `logs/ctl2/` (23:50:00): Z14 and ZH2 bit.
- **The sim** (`logs/PREDICT_SIM.md` 23:49:06; `logs/sim/`, 23:49:07 to 23:49:39, `lanes/sk` a clone of the build of 23:47:57):
  §2's first reading.
- **A pre-check of `check_gw` by grep, before any battery** (~23:53, `edits/check_kz.src.pre-gw` 23:53:13): HEAD reads its
  ceiling of 96 exactly, and `check_kz` §5 wrote `occ.rune_shared_ruin` by hand twice — 98, a red. Repaired before P1: §5's Shared
  Ruin arm stands on its own board, the rune worn through the spawn, its premise asserted (75 checks); on the build of 23:53:44
  `check_gw` 76 / 0 at 96 sites (23:55:24), and the repair's arm bit (`logs/ctl3/`: Z21, the rune's payload zeroed, 75 / 2; Z4
  beside it, 75 / 5).
- **The first pre-run** (`logs/PREDICT_P1.md` 23:54:12; `logs/p1/`, 179 targets on three clones of the build of 23:53:44,
  23:55:45 to 00:18:22): **every count at its row but two reds, both named**: `check_iu` §8, the routing's close lists then
  PROVISIONAL; `check_gj` §4, the carried red, *the card says +166 gold and the purse moved 186*, KY's words. 26 targets that print no
  tally the summary reads, read by hand, each at its row; no SCRIPT ERROR or Parse Error. One line of its prediction missed:
  `check_parse` 285 is the row's, where the prediction quoted HEAD's 284.
- **The positional chain** on the build of 23:47:57 (`tools/pos_select.py` → window → hunks → strict → seq → width, 23:49:15
  to 23:49:53): 489 reads selected, 344 for the readers — 214 to read, 98 population reads, 32 fixed widths.
- **The positional readers** (`report/briefs/pos_a.md` and `pos_b.md` 23:51:46, the player's folder off limits in each; 172 reads
  each of `lanes/read2`, a frozen copy of the build of 23:47:57; A's reply `report/pos_a_reply.md` 00:11:22, B's
  `pos_b_reply.md` 00:13:28): **A — 86 STANDS, 60 LINE-SHIFT, 26 IN-PLACE, 0 OFF-SUBJECT, 0 UNPORTED; B — 65, 87, 20, 0, 0.** A's
  one red was the `check_gw` count on `read2`, the repair already on b1 (its emulation reads 96 there).
- **The new text's reader** (`report/briefs/new_text.md` 23:44:51; on `lanes/read1`, a frozen copy of the build of 23:35:15; its
  reply `report/new_text_reader.md`, 00:03:24 by its arrival, 00:03:55 the file): **1 HIGH, 3 MEDIUM, 10 LOW**, each tested at
  source and found true. H1 Counter Time takes no stance: its own cast lays its Stun (`battle.gd`'s handler) — master's and the
  glossary's *a stance that answers a blow* struck, the classes header re-worded; M1 a Reckoning formed in its body's own turn start
  blasts in it, so *at its next turn* became *as its turn begins* on the chip's line, in the log and in the glossary (the two status rows, Reckoning's and the primer's, kept *next turn* until the fresh reader's F17); M2 Downwind's carry
  reads `DEBUFF_IDS` and the primer is not there, so the reason in four places and reading 4 re-written; M3 a Reckoning Suffering's
  drip forms blasts at once too (the drip sits above the first read), named beside the trap's in the texts, and `check_kz` §4's
  order now asserts the drip above the read; L1 *FOUND AT HT*; the rest wording and a plural. `edits/fold7_reader.py` (00:06:59, its
  `.pre-ntr` copies taken then; 35 anchors, each at its count); on the build of 00:07:50 `check_kz` 75 / 0 (00:07:57) and `check_kv` 40 / 0 (00:08:50), the state 531,406 B — 1.05 KiB under its ceiling before the archive.
- **The close-read** (`report/briefs/close_read.md` 23:44:51; its reply `report/close_read.md`, 00:12:00; the blocks KZ did not
  open, and the blocks it edited): **0 HIGH, 1 MEDIUM, 2 LOW**, five notes. M1 FOUND AT KV's refused list counted seven, and the
  census prints five in every KZ run (Transference and Requiem cast on KZ's boards); L1 FOUND AT KZ's row did not name its third item
  (the rite's Stun clock); L2 the supersession row; N1 the WHERE's `CLAUDE.md` line; N5 DV19's pointer would follow GO's block into
  the archive. Each tested at source and taken. **Its archive census, taken at High and Medium** (§3), 6,684 B.
  `edits/fold8_close.py` (00:14:08; every anchor asserted once); the build of 00:15:02 (`logs/build7.predict` 00:15:01): the
  state 524,813 B, **7.49 KiB under its ceiling** (predicted about 524,780); `check_kz` 75 / 0 (00:15:12), `check_kv` 40 / 0
  (00:16:02). `lanes/read3`, a frozen copy of it (00:15:06).
- **The positional delta**, the readers' copy against the build of 00:15:02 (`lanes/read2` → `lanes/read3`, 00:16:51): the chain's 489
  reads again — 275 the same by hunk, 35 by occurrence, 10 by a line's needle, 113 reading nothing that moved, 16 by window, and
  **40 read by hand by 00:21:22** (`route/pos/delta_settled.tsv`): ten reads of `battle.gd` name none of the three runtime strings
  the new text's fold moved (the reads are runtime state or a log tail's needle — `check_ic` §2's *Suffering* is the log's, and the
  new one a comment); `check_is` §5's core names none of the archived headings, and the newest RULINGS OWED is KZ's; 29 reads of the
  changelog, the archive and the stamp find the archive's path at the same offset once, the first `<h2` KZ's and the second KY's,
  the stamp's 60-character window reading *(Batch KZ*, the state archive's cuts KZ then KY.
- **The literal sweep** on the build of 00:15:02 (`logs/litsweep_r2.tsv`, 00:16:39 to 00:22:40, judged by 00:24:47, before the recon's prediction, 00:26:23; the controls' own, 00:22:27, came first, read off the build itself): 31,806 literals, **LOST 26** — the first sweep's twelve, and fourteen from the archived blocks and DV19's pointer, none
  read from the file that lost it: `check_jr` §3's four (two headings and their triggers) skip a row gone with its archived block,
  and print it; `check_is`'s *'s RULINGS OWED* reads the state's blocks and `check_iu`'s *OWED* reads RULE rows only (DV19 is a
  POLICY row); `check_ij`'s *docs/reports/DY.md* reads the archive's struck line, which stands there once, and *which is exactly* the
  glossary; `check_it`'s *docs/reports/EA.md* is the file its row reads; *Sweeping Strikes*, *Draft*, *redoubt*, *Bastion* and *redo*
  are game names their holders read off the data and the scenes, and none opens the state but in a comment. `check_jr` §2's archive count: 738 line citations by a replica of its `_citations` (and P1's print), HEAD's figure, **at its ceiling of 738** — KZ's cut carries none, and the next line citation any batch carries into the archive reds §2.
- **The controls** on the build of 00:15:02 (`logs/ctl4.predict` 00:22:27, every anchor dry-checked on the build first — Z12's had gone
  stale on the primer log's new plural and was re-pointed, `tools/ctl_kz.py.pre-z12` kept; `logs/ctl4/`, each arm on its own clone,
  00:22:27 to 00:28:42): **30 of 30 bit**, no want missing, no throw. The arms on `check_kz`: Z1 the forming primes nothing (19 failures: §2 three, §3 fourteen, §5 and §6 one each); Z2 a body primed already primed again, and Z3 a primer laid with no Occultist standing (§3); Z4 the
  Ruin's depth set at the top level only, and Z21 the Shared Ruin's payload zeroed (§5); Z5 the rite's pick asking the top level
  only (§6); Z7 `reckoning` out of `DEBUFF_IDS`; Z8 the table's order, Reckoning before Foxglove; Z10 the readout booking no primer;
  Z11 the chip not saying its half; Z12 the primer's log; Z13 a second writer of the primer; Z14 Reckoning's chip wearing Black
  Rot's `Rk`; Z15 the boss door losing the Stun; Z6 Snare Trap's Stun out of the feeds (`check_kz` §7), and Z6b the same read by
  `check_kv` §2's census; Z16 the second read below the springs removed, and Z17 the second read blasting nothing (§2 and §4); Z18
  `check_kv`'s census striking the anointed blade from the fallen caster alone (§2d); Z20 `CLAUDE.md`'s trap sentence (§8). **HEAD's copy of each repaired gate but `check_jg` (its edit reds nothing) run against KZ's tree** (ZH1–ZH10): `check_ht` §3, `test_batch_ce`'s glossary count (934 / 1, read by
  hand: the suite prints its own tally), `check_jp` §3, `check_js` §2, `check_ku` §1 and §9, `check_kx` §1 and §8, `check_ky` §1,
  §7 and §8, `check_ek`'s `TAG_CHECKERS`, `check_kv` §2 and `check_il` §1a — each red on what it was repaired for.
- **The sim again** (`logs/PREDICT_SIM2.md` 00:26:31; `logs/sim2/`, 00:28:50 to 00:29:19; `lanes/sk` remade from the build of
  00:15:02): §2's replay, every line of its prediction held.
- **Recon 1, the whole battery as reconnaissance** (`logs/PREDICT_R1.md` 00:26:23; `lanes/r1`, a clone of the build of
  00:15:02 named for a folder that holds the player's-files sections' three files; `logs/r1out/`, 00:29:37 to 01:52:58, nothing
  of Godot beside it): every count read against its row (`tools/rows_kz.py`, 206 counts) — **every one at its row but
  `check_iu`, 185 / 1 on §8**: *2 misses carry no ROUTED / NOT ROUTED*, the routing's third list as the close-read's fold wrote it
  (FOUND AT GN *routed* in lower case, FOUND AT KH and DV19's pointer unlabelled); the prediction's *185 / 0* missed it, and its
  *733 of 738* for `check_jr` §2's archive (the gate printed 738 of 738 — the fresh reader's F7). Every other line held: the
  carried reds at their rows and in their words (`check_gj` 70 / 1, *the card says +166 gold and the purse moved 186*;
  `check_cm_live` 13 / 5, in its band); `check_kz` 75, `check_kv` 40, `check_ku` 88, `check_gw` 76 at 96 sites, `check_parse` 285;
  the seeded roads (`check_gp` 465, `check_go` 369, `check_fh` 168, `check_jq` 67, `check_gf` 104, `check_gv` 1,072,
  `check_ct_map` 83); the bands (`test_batch_an` 6,022, `test_batch_bk` 131, `check_hk` 170); the harness 22 / 382 / 8;
  `check_jt` 4 / 0; no SCRIPT ERROR or Parse Error; `check_de` 853 / 1 / 0, its one red `check_iu` going redder. **Repaired**
  after the fresh reader's fold: each miss labelled in the gate's word — GN ROUTED, KH and DV19 NOT ROUTED
  (`edits/fold10_recon.py`, `report/routing_fills.json.pre-r1` kept); **the final build, 01:53:50** (`logs/build_b1_10.out`), the
  fold's build and the routing's two lines; the fourth literal sweep (`logs/litsweep_r4.tsv`, the readers' build → the final, four
  files): **LOST 0, GAINED 1** — *both*, `check_hf`'s name for an arm, which opens no report; the controls' 20 anchors each once on
  it again.
- **The fresh reader** (`report/briefs/fresh.md` 00:33:24, the player's folder off limits; on `lanes/read3` and the report as
  assembled at 00:32:03, `report/KZ_for_fresh.md`, its steps not yet run marked PENDING; its reply `report/fresh_read.md`, 00:55:35,
  `.arrived` kept): **1 HIGH, 11 MEDIUM, 8 LOW**, each tested at source and found true. The HIGH, F7: `check_jr` §2's archive count
  stands at its ceiling, 738, not five under it. Two were the tree's: F20, the glossary's *A cleanse lifts the whole Reckoning as
  one status, its primer with it* — Cull and Harvest go through `purge_debuffs`, which takes `DEBUFF_IDS` alone, and the primer is
  none, so it stays and blasts (FOUND AT HT, FOUND AT KZ) — the clause dropped, as master's *A cleanse lifts it whole*; F17,
  Reckoning's and the primer's own `STATUS_INFO` rows kept *next turn* — both re-worded *as … turn begins*, and the state's TO
  WATCH line with them (`edits/fold9_fresh.py`). F18: the sims' fates were booked by name across two Orc Raiders — 85 and 11, 82
  and 14, the sims' own counters (§2). The rest were counts, times and wordings in the report, each mended
  (`tools/mend_fresh_kz.py`, the sources' `.pre-fresh` copies kept). **The fold's build**, 01:03:10 (`logs/build8.predict`;
  `logs/build_b1_8.out`, then `build_b1_9.out` with the primer's row): three files from the readers' build — the glossary,
  `battle.gd`'s two rows, the state (its TO WATCH line, its closing size 524,815 B, two index stamps); `KZ-routing.md` and the
  manifest's 2,569 pins unmoved. The third literal sweep (`logs/litsweep_r3.tsv`, the readers' build → the fold's, the three files): 31,806 literals, **MOVED 10, LOST 0, GAINED 0**, each a count within a file no holder counts. The controls' 20 anchors
  each found once on it, and the ten HEAD copies differ from it.
- **The replay on the final build** (`logs/PREDICT_P2.md`, written before it; `logs/p2/`, 72 targets on three clones of the build
  of 01:53:50, 01:56:16 to 02:05:10): the gates that open `docs/state.md` or `data/glossary.json`, and `check_hz` (the hover renders
  the rows), `check_kz`, `check_kv`, `check_js`, `check_ht`, `check_jp`, `check_iu` and `check_ku`. **Every line of its prediction
  held**: every count at its row — the ten suites whose tallies the summary prints blank read by hand — `check_iu` 185 / 0,
  `check_kz` 75 / 0, `check_kv` 40 / 0, `check_ku` 88 / 0, `check_jr` 87 with its archive at 738 of 738; no SCRIPT ERROR or Parse
  Error in 72 logs.
- **The run of record** (`logs/PREDICT_RUN.md`, written after the replay was read and before the freeze; the freeze 02:05:54,
  `lanes/b1.md5`, 1,083 files — the build of 01:53:50; `logs/run.out`, `logs/runout/`): the whole battery on the frozen tree,
  nothing loaded beside it, 02:06:05 to 03:29:41, exit 0. **Every line of its prediction held**: every count at its row
  (`tools/rows_kz.py`, 206 counts); `check_iu` 185 / 0; `check_kz` 75 / 0; `check_kv` 40 and `check_ku` 88, this lane's folder
  holding all three files; `check_gw` 76 at 96 sites; `check_parse` 285; `check_jr` 87, its archive 738 of 738; `test_batch_ce`
  934; the seeded roads at recon 1's counts (`check_gp` 465, `check_go` 369, `check_fh` 168, `check_jq` 67, `check_gf` 104,
  `check_gv` 1,072, `check_ct_map` 83); `test_batch_an` 6,017, `test_batch_bk` 131 and `check_hk` 170, each in its band; the
  harness 22 / 382 / 8; `check_jt` 4 / 0; no SCRIPT ERROR or Parse Error in any of its 209 logs; the two carried reds word for word
  (`check_cm_live` 13 / 5; `check_gj` 70 / 1, *the card says +166 gold and the purse moved 186*); **`check_de` 853 checks / 0
  failures / 0 notices**.
- **The read-back** (`tools/readback_kz.sh` 03:29:52, the open's one command through `tools/readings_kz.sh`): the tree at its
  1,083 frozen md5s, 0 differing; the player's 90 files by md5, 0 differing; user-data folders 624 → 624; the boot time the same.
- **The listing** (`tools/listing_kz.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen
  tree with this report in): the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`: KY's nineteen
  with `check_kz` added, each green at its run-of-record count; `check_jt` lists 210 reports, CW to KZ, the newest ending on its
  closing block.

## FOUND AT KZ

- **NO SIM FIGURE ON RECORD MET A RECKONING**: every figure whose party laid a Ruin and a Stun met them apart, and none was
  re-taken; the sim tests the code (`docs/reports/KZ.md` §2).
- **TRANSFERENCE LEAVES ITS SOURCE's PRIMER**: moving a primed body's Ruin away leaves the primer on a body with no Ruin, which
  still blasts at its next turn (HT §2f's *a primed body emptied of Ruin still detonates*); a Reckoning's primer reaches it too.
  Moving or lifting the primer is a rule change, not taken.
- **THE RITE RANKS A RECKONING BY ITS STUN's CLOCK**: it aims the harmful status with the most turns left, and a Reckoning carries
  its Stun's one turn where a lone Ruin is battle-long. Dormant: no kind casts the rite since KJ.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); SEVEN OF KZ's OWN READINGS, TAKEN

**None blocks anything** (`CLAUDE.md`'s *DO NOT ASK*): each reading below is built, recorded in `docs/state.md`'s KZ's RULINGS
OWED with the same numbers, and the designer's to reverse. **No figure was chosen**: the blast is the Ruin's own.

1. **Reckoning, built** (§1) — the designer's *The bill comes due*, on the design pass the designer's *Yes, Reckoning next*
   opened: every Warrior's Pommel Strike and every Hunter's Snare Trap make it. HS §4's five are all built.
2. **The chip is `Rn`**: the plan's `Rk` is Black Rot's (HU §4: no two statuses share letters). **The alternative**: the
   designer's letters.
3. **Once, as it forms**: a Ruin primed already is not primed again, nor a Reckoning's at its tenth stack (one primer, one
   blast), and with no Occultist standing none is laid. **The alternative**: lay it anyway, so a revived Occultist's blast still
   comes.
4. **The primer is the Ruin's own**: laid as a tenth stack lays it, with no source, so it is no hero's landing and Sanctity does
   not lengthen it (the new text's reader's M2: Downwind carries no primer either way — its carry reads afflictions only).
   **The alternative**: the completing hero's landing, which Sanctity then lengthens.
5. **A trap's Reckoning blasts as it springs** (the blocks' reader's H1): without the second read the lost turn ticks the
   one-turn primer away, and a trap's Reckoning would never blast; one Suffering's drip forms, above the first read, blasts
   there too (the new text's reader's M3). **The alternative**: the primer outlives the lost turn and
   blasts at the next.
6. **One rule, every Stun**: a Seize's Stun on a lone Ruin makes a Reckoning too, and Transference onto a Stunned body makes a
   primed one. Nothing lays a Ruin on a hero, so only an enemy carries one.
7. **The rite takes it whole, primer and all** (FOUND AT HT's *second id read*, closed). Dormant: no kind casts the rite since KJ.
8. **The label**: Pommel Strike (its field), Counter Time, Snare Trap (beside Foxglove), Snare Line, Deadfall and Savage Sweep
   (an Aper's third charge) for its Stun; Bewitch, Covenant of Ash, Suffering, Transference and Anointing for its Ruin — held by
   `check_kv` §2's census. The Ruin Wrath of the Old Gods marks beside every affliction is the engine's, not a card's (KV's
   reading 3). **The alternative**: label every card an Occultist holding the engine casts.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KZ added `check_kz`; nothing it runs has passed ten batches. **What found KZ's findings, by step**: the premises at
source found nothing false, and two wider or sharper than the record said — more cards lay a Stun than Pommel Strike and Snare Trap (P3), and `FORM_LAYS` is Stun-shaped (P4); the blocks' reader found a spring's Reckoning never blasting, its
one-turn primer ticked away by the turn the Stun costs, `check_il` §1a and `check_ku` §1 red where the plan named neither, the
census's engine hold contradicting the record, `set_ruin_stacks`' three callers, Transference leaving a primer behind and the rite ranking a Reckoning by its Stun's clock (FOUND AT KZ), the conjunction block's and the Ruin's own words, two rules-census rows, FOUND AT HS's and HT's bullets closed rather than their
blocks, and Black Rot's `Rk`; `check_kz`'s first standalone run found Snare Trap and Covenant of Ash unlabelled before the feeds, and
a fault in its own reading of the readout; `check_kv`'s census on the first build found five cards' Stun and four cards' Ruin landing unnamed, and Anointing's drive landing nothing; the first literal sweep found twelve literals gone, none a needle read from the file that lost it; the first controls found
Z14 not biting — the gate read Reckoning's tag off a list that held Black Rot's — ZH2's want written wrong, and Z19 a check guarding
no driven case; the first sim found every primer blasting or its bearer falling, and its prediction's line contradicting its own
hedge; a pre-check by grep found `check_gw` §2 at 98 of 96, `check_kz`'s own rune writes; the first pre-run found its two named reds
and a prediction quoting HEAD's `check_parse`; the positional readers found nothing off its subject, and A found the `check_gw` count
on the older copy; the new text's reader found Counter Time's stance, *at its next turn* false for a Reckoning formed in its body's
own turn start, Downwind's reason, and Suffering's drip forming one that blasts at once; the close-read found FOUND AT KV's seven
refused cards (five), FOUND AT KZ's row, the supersession row, the WHERE's line, DV19's pointer, and the matters to archive; the
positional delta found forty reads to read by hand, each standing; the second literal sweep found fourteen literals the archive
took, none read from the file that lost it; the controls' dry-check found Z12's anchor stale on the primer log's plural, and the
controls found all thirty arms biting; the sim replayed on the readers' build found nothing new; the fresh reader found the archive's citation count at its ceiling, not under it, the glossary's cleanse promising the primer gone, two status rows keeping *next turn*, the sims' fates read by name across two Orc Raiders, and sixteen counts, times and wordings (F1–F20); the controls' dry-check on the final build found every anchor once; recon 1 found the routing's third list leaving two misses unlabelled (`check_iu` §8); the replay on the final build found nothing new; the run of record, the read-back and the listing found nothing — each read what its prediction said it would.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KZ ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): game code, a new gate, every step (§4), the blocks' reader before the first lane edit.
2. **What was decided, and what is out of scope** — Reckoning, the fifth conjunction, built as the designer's *The bill comes
   due* on the designer's *Yes, Reckoning next*. **Out of scope at KZ**: every figure — the blast is the Ruin's own; Transference's
   primer left behind (FOUND AT KZ). **Still open, the designer's**: KJ's RULINGS OWED items 1–8; the readings KK to KZ; KI's item 1;
   the two look-list rows left NOT YET (FOUND AT KF). **Parked by the deferral**: KQ's three questions, KP's two, the Edict's wait,
   and the balance items KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_KZ.md`); the design pass's one question and its
   three options; `CLAUDE.md`'s conjunction block, HS §4's recipe and HU's re-cut rule; every fact about the code as a file and a
   function (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of KZ's own stands open; its seven readings are taken and stay the
   designer's to confirm (NEEDS A RULING). **No designed conjunction is left**: the next core system is the designer's — THE
   LADDER's C (or C+D), GU's two prices and the Overrun stand ruled elsewhere.
