# Batch KX — Marrowfire, the Third Conjunction

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KW landed (`dcde032`), its closing message said the next conjunction,
Marrowfire, *waits on its design pass, which needs your input too*, and recommended that pass next. The next-step box asked
*"Start Marrowfire's design pass next?"*, and the designer answered *"Yes, Marrowfire next"*. The design pass put one question with
four options — what Marrowfire does while it stands — and the designer took **Fire eats armor (Recommended)**: *"At the start of
each turn of the hero who made it, the Sunder deepens one step: 35% more of the enemy's armor is gone, down to none after two
turns. Uses Sunder's own number, so no new figure. It times like Rupture's Break: it pays each turn the fire keeps burning."*
(`RECORD_KX.md` in KX's work folder, verbatim). Balance stays parked by the designer's word at KR (*"dont worry about balancing ,we
need to get all the core systems in before we do any balancing"*): nothing is priced. KX declares **Lane A**: game code, a new
gate.

**THE VERDICT: DONE — MARROWFIRE, THE THIRD CONJUNCTION, BUILT AS THE DESIGNER's *FIRE EATS ARMOR* ON THE DESIGNER's *YES, MARROWFIRE NEXT*: A SUNDER AND A BURN ON ONE ENEMY JOIN INTO ONE CHIP, AND AT THE START OF EACH TURN OF THE HERO WHO MADE THE MARROWFIRE THE SUNDER INSIDE DEEPENS ONE STEP OF SUNDER's OWN, TO THE DEPTH THAT LEAVES NO ARMOR; WHERE NO STANDING HERO MADE IT, IT DEEPENS ON ITS BEARER's OWN TURN, AND A COMPANION's NEVER. IT RIDES THE PATH RUPTURE's BREAK ALREADY TAKES, WIDENED TO A SECOND KIND OF HALF: THE MAKER's WALK READS EITHER TABLE, AND THE STEP RUNS BEFORE THE BREAK's RETURNS. `check_kx` HOLDS IT (76 CHECKS; NINE CONTROLS AND SIX ARMS OF HEAD's COPIES, EACH BITING ON ITS OWN WORDS); THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 845 / 0 OVER ITS 206 RECORDED TARGETS, EVERY LINE OF ITS PREDICTION HELD BUT THE READ-BACK's FOLDER COUNT — ONE NEW USER-DATA FOLDER, THE 10:40 PROBES', NOT THE RUN's — AND EVERY STEP OF LANE A's FLOOR RUN (§4), THE BLOCKS' READER's REPLY BEFORE THE FIRST LANE EDIT; BALANCE WAITS, THE DESIGNER's WORD: NO FIGURE WAS CHOSEN. NO QUESTION IS PUT; SEVEN READINGS STAND FOR THE DESIGNER TO CONFIRM, THE CHIEF OF THEM THAT THE FIRST CONJUNCTION TO FORM KEEPS ITS INGREDIENT, SO A MARROWFIRE TAKES THE BURN A LATER RUPTURE NEEDED.**
- **Marrowfire, built** (§1): one row in the table, one in `TICK_DEEPEN`, a block in the rider Rupture's Break already runs; no
  figure is new — the step is Sunder's own, the floor Sunder's.
- **The sim tests the code** (§2): the step seen on its maker's turn in a scratch arm (21 steps, each by the log's own words) and on
  its bearer's own pass under the Ash-Wrought Tyrant's kit (14); the kx arm met none, by the fight's shape.
- **The room**: nine closed matters archived; `docs/state.md` closes 6.98 KiB under its ceiling, above the 6 KiB margin.
- **What it does not do**: no figure moved, and no sim figure on record was re-taken; Contagion and Reckoning stay designed, each
  waiting on its re-cut; Mass Hysteria feeds nothing; a hero can carry a Marrowfire under the Tyrant's own kit (TO WATCH IN PLAY).

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`dcde032`) before any edit (`report/premises.md`, P1–P8, in KX's work folder), with the rows the blocks' reader
settled.

| | The record said | At source | Taken |
|---|---|---|---|
| P1 | Marrowfire is Sunder + Burn, RULED, NOT BUILT; HS §4 designed its recipe and never its effect | **Holds**: `CLAUDE.md`'s block, the state's THE FOUR OTHER CONJUNCTIONS, HS §4's table; the design pass settled the effect (*Fire eats armor*) | Built (§1); the marker off |
| P2 | A Sunder takes `SUNDER_STEP` of the armor a depth, to none at depth 3; Crushing Blow, Called Shot and a Perfect Sever lay it; enemies lay it on heroes (*Sundering Strike*, the Decree) | **Holds in its mechanics**, loose twice: the depth is `maxi(power, 1)`, not the power (the blocks' reader's M9a — `check_kx` §3 reads `sunder_depth()`); *Sundering Strike* is the Orc Raider's `Slash` since KJ (H3) | Read the depth through its door; the appliers corrected |
| P3 | A composition keeps its two parts whole; its half runs on its maker's turn (`_conj_maker_tick`) or on the bearer's own pass | **Holds as a description**, but the path was keyed to `TICK_BREAK` three ways (H1): a `TICK_DEEPEN` row beside it would have been skipped by the maker's walk and the pass, and run twice if placed after | The walk's filter reads either table; the deepen block runs before the Break's returns (`check_kx` §1, §3; X1, X5) |
| P4 | A row after Seize *yields to both* | **True only at a tie** (H2): in sequence the first to form keeps its ingredient — a Marrowfire takes the Burn a later Rupture needed | KX's reading 2 (the first to form keeps it); `check_kx` §6 holds the tie |
| P5 | `DEBUFF_IDS`, the free chip `Mf`, the glossary, `check_kv`'s census read off the table | **Holds**; the census's primed boards owed a Sunder (KV's own sentence) | All four built; the census primes a Sunder last |
| P6 | Nine sites in eight gates hold today's table, each owing a repair | **True for seven of the eight**: `check_jg`'s `RESERVED` is a record, not an assertion that would red (L1); `check_kf`'s repair is its table's row (`KF-cuts.tsv`); and `check_ku` owed six repairs, not two (M1) | Each repaired to intent with its reason, `check_kf` by its row; six HEAD-copy arms (§4) |
| P7 | A hero can carry it, as a Seize — an enemy's Sunder and an Ashblade's Burn | **The mechanism holds; the example is false** (H3): no Ashblade lays a Burn. The reach is the **Ash-Wrought Tyrant's own kit** — Cinder Cleave and Immolating Wave burn heroes, the Tyrant's Verdict strikes every hero with a 70% Sunder | KX's reading 3 (one rule, one body); TO WATCH IN PLAY |
| P8 | No figure moves | **True of figures**; *no constant is new* is false of the step table (L2): `TICK_DEEPEN` is new and holds Sunder's step count, 1 | Pinned (`check_kx` §1); parked as a tuning handle (KX's reading 6) |

**And one the plan made, which the blocks' reader caught before any edit (H4)**: *the chip `D2`, `D3`* is never drawn while a
Marrowfire stands — its chip is the composition's. The composition's Sunder line reads the cut instead (*Sunder -70% armor*), so
the player sees how much armor is gone (KX's reading 7).

## §1 — MARROWFIRE

**What a player sees**: a Sunder and a Burn on one enemy now join into one chip, *Marrowfire* (`Mf`). At the start of each
turn of the hero who made the Marrowfire, the Sunder inside deepens one step — 35% more of the enemy's armor gone — until none is left — two
steps past a plain Sunder's depth, where its clock lasts that long; there the log says no armor is left to take. Where no standing hero made it (an enemy's
Sunder and Burn on a hero, or its maker fallen), it deepens on its bearer's own turn instead, after its Burn ticks. The Burn still
ticks once a turn, as it always did. It ends when the shorter of its two halves would. The chip's text, the combat log (*the Sunder
deepens to 2 (70% of its armor gone)*), the glossary and the draft label (*Conjunction: Marrowfire (Sunder + Burn)* on every card
that lays either half) say so.

**How**: one row in `CONJUNCTIONS` (`"marrowfire": ["sunder", "burn"]`, after Seize, so the table's order gives a Burn on a Chill
and a Sunder to Rupture), one in `TICK_DEEPEN` (`{"marrowfire": 1}`: one step of Sunder's own `SUNDER_STEP` a tick), and a block
in `_dot_tick_rider`, the half Rupture's Break already runs on its maker's turn: the Sunder is deepened through `update_status`, as
the Rending Blows rune deepens one, to `BattleUnit.sunder_floor_depth()` — the first depth that leaves no armor. `update_status`
assigns the depth, so the rider writes only a deeper one and stops at the floor; a Sunder laid again keeps the deeper
(`add_status` maxes it), so it is never made shallower. **No figure is new.** A Broken body, a boss and an Ironclad body deepen like any other: a Sunder is not hard control.
A companion's never deepens where no standing hero made it — it has no turn of its own — and its chip and the log say so.

**Held by `check_kx`**: the row, the chip, the lists and the glossary (§1); forming, both ways (§2); the
rider driven on the maker's turn — one step, a second, then the floor, the armor read through `effective_armor` each time (§3); with no maker standing, on the bearer's own pass, and a companion's never (§4); a boss and a Broken body
(§5); the table's order beside a Rupture (§6); the draft label's feeds (§7); the documents (§8); the player's files (§9).

## §2 — THE SIM, A CODE TEST

**The sim tests the code and reads no figure** (KA's word; balance parked at KR). Each arm 100 fights on `lanes/sk`, a clone of
the build the controls ran on (10:46:43), the lineup Swordmaster, Pyromancer, Holy and Survivalist, the battle log on
(`DOD_SIM_DEBUG=1`, which moves no die); each arm's prediction written before its launch (`logs/PREDICT_SIM.md`,
`logs/PREDICT_SIM2.md`; `tools/sim_kx.sh`, `tools/sim2_kx.sh`):
- **tyrant** (the Ash-Wrought Tyrant): no error; **14 Marrowfires formed and 14 deepened**, every one on the Swordmaster — the
  Tyrant's Burn landing on the Sunder its Verdict laid — so each deepened on its bearer's own pass, no hero having made it; each
  to depth 2, each ended on the clock. The Verdict strikes every hero, a Sunder at 70%, and Immolating Wave every hero, a Burn at 80%; a replay of the log,
  each hero's Sunder tracked through its fades, lifts and forms, finds **no Burn that landed on a standing Sunder without forming
  one** — the other heroes' Sunders had faded on their own turns, or Holy's Unburden had lifted them, before the Wave.
- **kx** (two Orc Raiders and an Orc Archer): no error; **6 formed, none deepened — the prediction's *deepens > 0* missed.** All six
  ended before their maker acted again: four bodies died, and two Burns ran out (four of the six formed for one turn, the Burn
  the shorter half). No live fight there reached the maker's turn.
- **warden** (the Withered Warden alone, a scratch arm written to reach that turn): no error; **none formed — missed too**: against
  one body the Pyromancer's bot never casts Flamewave (none in its 1,041 lines of the log, a Magic Missiles bolt a line), its only Burn in this lineup, so the 108 Sunders
  the Swordmaster laid met no Burn. A bot policy, not the mechanic.
- **brutes** (two Orc Brutes and an Orc Archer, the second scratch arm): no error; **97 formed** (77 the Swordmaster's Sunder on a
  Burn, 20 the Pyromancer's Burn on a Sunder) **and 21 deepened, every one on its maker's turn** by the log's own *(on X's turn)* —
  15 the Swordmaster's, 6 the Pyromancer's, one at the start of a Broken Swordmaster's turn, as Rupture's half already pays; each
  to depth 2. 61 ended with the body, 36 on the clock.

**What the sim does not show**: the floor in a live fight — no Marrowfire lived three of its maker's turns; `check_kx` §3 drives
it, and the controls X2 and X3 bite there. **No figure is read and no comparison drawn**; no figure on record met a Marrowfire
(FOUND AT KX).

## §3 — WHAT ELSE MOVED

**The game files**: `scripts/battle.gd` (the row in `CONJUNCTIONS`, `TICK_DEEPEN`, `STATUS_INFO["marrowfire"]`, the rider line
in `_conjunction_rider`, the companion's line in `_conj_form_rider`, the maker's walk in `_conj_maker_tick` reading
`TICK_BREAK` or `TICK_DEEPEN`, and the deepen block in `_dot_tick_rider` before the Break's returns); `scripts/unit.gd`
(`DEBUFF_IDS` gains `marrowfire`, `sunder_floor_depth()` reads the floor off `SUNDER_STEP`, and a Sunder inside a composition
shows its cut on the chip — *Sunder -70% armor*); `scripts/classes.gd` (`CONJ_FEEDS` names Called Shot and Sever, which lay a
Sunder in their own cast where no field says so); `scripts/readout.gd` (a conjunction row books `deepened`, the steps its
Sunder took, and its key note says so); `data/glossary.json` (`status_marrowfire`; the `conjunctions` entry: *THREE ARE KNOWN
SO FAR*).

**Seven gates repaired to intent, each with its reason beside it and HEAD's copy run against KX's tree (§4's controls, and for
`check_ek` the first pre-run)**:
`check_ht` §3 (the built rows are Rupture, Seize and Marrowfire, the designed two hold nothing); `check_ku` §1 (Rupture then
Seize, first and second), its glossary needle (*ARE KNOWN SO FAR*), §9 (*are in the game*; *Contagion and Reckoning are*) and
its `DESIGNED` list; `check_kv` §1 (Fireball, a Burn, reads both recipes it feeds) and its census, which primes a Sunder last, seats both of the Hunter's engines and clears a fallen caster's cooldowns;
`check_jp` §3 and `check_js` §2 (the statuses authored since each landed gain `marrowfire`); `test_batch_ce` (the glossary 121
→ 122); `check_ek` §3's `TAG_CHECKERS` (`check_kx` joins the gates that read the tags, with its paragraph). **Three records tidied, no assertion moved**: `check_jg`'s `RESERVED` (Marrowfire leaves the designed names, as Seize
did at KU), and the descriptions in `check_hy`'s and `check_is`'s function tables (`_dot_tick_rider` and `_conj_maker_tick`
name both halves now).

**The new gate and its records**: `check_kx.gd` (76 checks); its row in `run_battery.sh`'s list and in `baselines.json`
(`check_kx` 76, after `check_kw`'s); `check_parse` 282 → 283, one file more; `pin-manifest.json` rebuilt with it;
`docs/reports/IU-rules-census.tsv` (KX-001, Marrowfire built, HELD by `check_kx`; S2-174's *every route* names a Sunder, S2-177's anchor moved with the block, S2-178 names `check_kx` §1's pin, and S2-174's and S2-178's line columns read off the final `CLAUDE.md`); `docs/reports/KF-cuts.tsv` (`marrowfire`, a debuff in `DEBUFF_IDS`); `docs/reports/KX-routing.md`, the routing of record.

**The documents**: `docs/master.html` (the status table's Marrowfire row and Sunder's; the conjunction block: *Three are in the
game*, Marrowfire's half; the stamp); `docs/changelog.html` (KX's entry, newest first); `docs/design-notes.md` (why the fire
eats armor and why its step is Sunder's own — at the top); `CLAUDE.md` (the conjunction block: Marrowfire built, the marker
off, *the three that ship*; Contagion and Reckoning still designed); `docs/state.md` (KX's RULINGS OWED and FOUND AT KX with
their rows; THE FOUR OTHER CONJUNCTIONS, its name and `check_ku` §9's needle kept; the look-list's KX row; the population row
*the sim's recorded figures*; the WHERE; the Next line) and `DoD-archive/state-archive.md` (nine closed matters, 5,337 B word for word: FOUND AT KH's, KF's, JY's, JV's, JS's and JF's records, IX's two, and THE FOUR OTHER CONJUNCTIONS' Marrowfire bullet — the eight before it the close-read's archive census, taken at High and Medium, each item's literals grepped over the gates that open the state or the archive, none held from the state).

## §4 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step with its time, in the order
the work folder's times bear out (`PROGRESS.md` and the files' own times; where they part, both are given):
- **The design pass** (2 December, after KW landed; `report/marrowfire_recon.md`, 22:51:11 that day): what Marrowfire does while it
  stands, one question and four options, read against the code; the designer took *Fire eats armor*.
- **The readings at the open** (09:18:11, `tools/readings_kx.sh open` — one command for the open and the read-back): the player's
  90 files by md5, equal to KW's read-back's; 623 user-data folders; the boot time. The player's folder is read only for those
  md5s and that count: nothing written or launched there.
- **The push check**: `origin/class-merge` at `dcde032`, local HEAD, no tracked change, at 09:18:12 (`push_open.txt`); and
  again before the landing, after the run of record and its read-back: the same, at 13:59:37 (`logs/push_preland.txt`).
- **The record** (`RECORD_KX.md`, 09:18:21): the designer's *Yes, Marrowfire next* and *Fire eats armor*, verbatim, with the
  question each answered.
- **The routing of record before any edit** (`docs/reports/KX-routing.md`): the subjects (`report/subjects.md`), `route.py` on
  HEAD's state at 09:18:49 — 21 rows matched by a trigger, 9 blocks named by the record, the core's 15 read whole — the cut
  (`route/route_cut.md`, 09:19:14).
- **The premises at source** (THE RECORD's FACTS above; `report/premises.md`, P1–P8) and the plan (`report/plan.md`), both
  09:20:29.
- **The blocks' reader** (`report/blocks_reader.md`, 09:40:35; 09:41:27 by `PROGRESS.md`): **4 HIGH, 9 MEDIUM, 16 LOW**. **Its reply
  came before any lane edit** (the first, b1's first build, 10:02:05): Lane A's order kept. Every finding taken in the edit scripts before the first build but L16, a hole no card opens today (FOUND AT KX): H1 the path keyed to `TICK_BREAK` three ways (the walk's filter reads either
  table; the deepen block above the Break's returns), H2 the first to form keeps its ingredient (KX's reading 2), H3 the Tyrant's
  reach (reading 3), H4 the chip the player never sees (reading 7); M1 `check_ku`'s six repairs; M2 the name sweep (`check_kx` §7);
  M3 the readout's fixed keys (`deepened`, three edits); M4 a companion's Marrowfire (reading 4); M5 the live-fight gates predicted
  and the new gate's rows; M6 Mass Hysteria (reading 5); M7 the comments the plan made false; M8 the state's sentences; M9 four
  ways `check_kx` §3 could be vacuous, each closed; the LOWs as wording, a placement or a pin kept — the code inside the two
  functions the positional pins name.
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_kx.py`, `docs_kx.py`, `gates_kx.py`, `state_kx.py`,
  `fill_kx.py`; `check_kx.gd` itself; each kept as it stood before a revision — `.r0`, `.r1`, `.r2`, `.r3`, `.pre_mend1`; the
  routing's `tools/routing_kx.py` and the mends' `tools/mend1_kx.py` and `tools/mend2_kx.py` beside them), every anchor asserted
  once, the tree built fresh from a clean clone each time (`tools/build_kx.sh`, the documents before the instruments: builds at
  10:02:05, which stopped at the routing step; 10:03:24, whose routing step's failure a pipe hid, so it carried no routing record;
  10:12:26, the pipe gone; 10:43:29; 10:46:43; 11:06:22, REVISION 2; 12:23:08, REVISION 3); the landing behind the hash guard.
- **A new gate**: `check_kx`, 76 checks in nine sections; `run_battery.sh` and `baselines.json` (its row; `check_parse` 282 → 283)
  carry it. Its standalone run on the first build (`logs/s0/`, 10:02): 76 / 0.
- **The literal sweep** on the build of 10:03:24 (`logs/litsweep_r1.tsv`, `.out`, 10:09:42, before the first pre-run's
  prediction): 31,524 literals, **LOST 5**, none a needle a gate reads from the file that lost it — the old *pending the design
  pass* words in `CLAUDE.md` and the state, which `check_kx` holds to assert them gone; `marrowfire` from `check_ku`'s `DESIGNED`
  list, held by four other gates, none of which reads `check_ku.gd`; *Breach* from the state, held by `check_jg`'s `RESERVED` list,
  a population it sweeps for a name, never a needle on the state; and *10.9* from the state, which `test_batch_bm` reads in
  `scripts/run_sim.gd`.
- **The first pre-run** (`logs/PREDICT_P1.md`, 10:12:56; `logs/p1/`, 177 targets — KW's 175, `check_kx` and `check_gj` — on three
  clones of the build of 10:12:26, 10:13 to 10:39:54): `check_kx` 76 / 0, `check_parse` 283, `check_kw` 21, `check_ht` 78,
  `check_ku` 86 (its §10 reads the clone's own user folder), `check_hu` 107, `check_hv` 45, `check_ec` 24, `check_kj` 65, `check_jp`
  33, `check_js` 81, `test_batch_ce` 934; every target green but five — `check_iu` §8, the routing's close list then a placeholder,
  as predicted; `check_gj` §4, the carried red (*the card says +170 gold and the purse moved 190*); and **three the prediction did
  not name**: `check_ek` §3 (`check_kx` §7's name sweep reads the tags, so it owed `check_ek`'s list of tag readers — added),
  `check_kv` §2 (its census landed no Sunder from Called Shot or Sever — the probes below), and `check_hx` §1d (`CLAUDE.md` pointed at
  this report, not yet landed — REVISION 2 points it at `check_kx` §7). The suites' own count lines read by hand; no `SCRIPT ERROR`
  or `Parse Error`. It left out `check_de`, the two scene targets and the harness, which a subset cannot run.
- **The new text's reader** (`report/new_text_reader.md`, 10:31:42; on `lanes/read1`, a frozen copy of the build of 10:12:26):
  **1 HIGH, 6 MEDIUM, 12 LOW**. Its H1: `CLAUDE.md` gave a false reason for *never shallower* — `update_status` assigns the depth
  and `add_status` maxes it, so the rider writes only a deeper one and a Sunder laid again keeps the deeper (mended there and in §1; the state's reading 6 never gave the reason). Its MEDIUMs, each taken: the routing record's head, its italic and its upkeep were KW's (M1–M3, `routing_kx.py`
  now writes KX's); the archive's header claimed a room cut that had not happened (M4 — the close-read's census then found eight matters to archive, and with the Marrowfire bullet the header names nine); master's draft-label paragraph named three ingredients (M5, four); the player's *the hero who
  made it* read as the Sunder (M6, *the hero who made the Marrowfire*). Its LOWs taken but L8, whose line went to the archive with
  FOUND AT JY's record, and L12, the landing's dependencies — the routing's placeholders filled, and `CLAUDE.md` cites this report
  nowhere since REVISION 2.
- **The close-read** (`report/close_read.md`, 10:32:59; the blocks KX did not open, and the blocks it edited): **0 HIGH, 2 MEDIUM,
  3 LOW**, its M1 and M2 the routing record's head and upkeep (the new text's reader's M1 and M3), L1 a heading's count, L2 FOUND
  AT JY's *Marrowfire … owed* (archived), L3 two census rows' line columns — each taken, L3 only in REVISION 3 (the fresh reader found it left). **Its archive census** — each candidate's
  literals grepped over the gates that open the state or the archive — **taken whole at High and Medium**: eight matters, which with KX's own Marrowfire bullet make the cut's nine, 5,337 B word for word (§3).
- **The positional readers** (A's `route/positional_kx_a.tsv` 10:30:25, B's `_b.tsv` 10:37:27, its reply 10:42 by `PROGRESS.md`;
  163 and 162 reads of `lanes/read1`, every source and document read emulated on both trees): **A — 72 STANDS, 67 LINE-SHIFT, 24
  IN-PLACE, 0 OFF-SUBJECT, 0 UNPORTED; B — 70, 68, 24, 0, 0.**
- **Two probes on a scratch lane** (`logs/kvprobe/`, 10:40:37 and 10:41:41, `lanes/kvp`; measurements only): Called Shot lays its
  Sunder only from a hero holding Lethal Aim, and with the Sharpshooter's engine seated it lands; the census's Warden had fallen to
  the strike-backs, so his cooldowns stood — Sever cast at Good and was refused at Perfect, where its Sunder is. The census seats
  both of the Hunter's engines now, and its cast clears a fallen caster's cooldowns; the fallen caster itself is FOUND AT KX.
- **REVISION 1** (the readers' findings but the close-read's L3, `tools/mend1_kx.py`; the census repair and two FOUND entries): the builds of 10:43:29
  and 10:46:43 — the state 525,089 B, 7.22 KiB under its ceiling.
- **The literal sweep** on the build of 10:46:43 (`logs/litsweep_r2.tsv`, `.out`; a first launch at 10:43:56 on the build of 10:43:29, stopped at 10:46:30 when the census repair moved the tree — the `.out` keeps that birth; relaunched at 10:46:48, to 10:52:44, before recon 1's prediction): 31,525 literals, **LOST 8** — the first sweep's five, and three from the state's archived matters (`bog_troll`, an
  enemy id five gates drive, never a needle on the state; *pays the party*, a verdict `check_ix` compares with its table's column;
  `standin_`, a key prefix `check_jv` writes). None is read from the file that lost it.
- **The controls** on it (`tools/ctl_kx.py`; `logs/PREDICT_CTL.md`, born 10:21:24 and amended 10:47:21, its text stamped *10:50* (and `PREDICT_SIM.md`'s *10:48*, its file 10:47:06) — written ahead of the clock, left as written; `logs/ctl/`, 10:49:05 to 10:51:50, each arm on its own clone, its FAIL lines
  read against the words the arm names): **15 of 15 bit**. X1 the walk's filter keyed to `TICK_BREAK` alone — §1 and §3; X2 the
  depth read off the raw power — §3; X3 `>` for `>=` at the floor — §3; X4 a Broken body excepted — §5; X5 the bearer's pass
  dealing the half while its maker stands — §3; X6 Called Shot's feed dropped — §7; X7 `DEBUFF_IDS` without it — §1; X8 Marrowfire
  first in the table — §1 and §6; X9 a companion's words dropped — §4. Beyond the prediction, each from the same break: X1 also §5,
  X2 also §4 and §5, X5 also §4, X8 also §7. **HEAD's copy of each repaired gate run against KX's tree** (XH1–XH6): `check_ht` §3,
  `check_kv` §1 and §2, `test_batch_ce`'s glossary count, `check_jp` §3, `check_js` §2, `check_ku` §1 (three lines) and §9 — each red
  on exactly what it was repaired for; `check_ek`'s is the copy the first pre-run ran, red on §3. The three tidies (`check_jg`'s `RESERVED`, `check_hy`'s and `check_is`'s descriptions) move
  no assertion, so no arm is owed.
- **The sim** (`logs/PREDICT_SIM.md` 10:47:06; `logs/sim/`, 10:50:21 to 10:50:55; two scratch arms, `logs/PREDICT_SIM2.md` born
  10:52:04 and amended 10:53:03, each before its launch, 10:52:07 and 10:53:09): §2.
- **Recon 1** (`logs/PREDICT_R1.md` 10:55:54; launched 10:56 on `lanes/r1`, a clone of the build of 10:46:43 — REVISION 1, before
  REVISION 2's mends; `logs/r1.out`, `logs/r1out/`, 10:55:58 to 12:19:15, exit 0): the whole battery, as reconnaissance. **Every line of its prediction held**: `check_kx` 76 / 0;
  `check_parse` 283; the repaired since the first pre-run green — `check_ek` 47, `check_kv` 30 (every feed lands its ingredient:
  the census's two repairs), `check_iu` 185 (§8's close list filled); `check_ht` 78, `check_ku` 88, `check_jp` 33, `check_js` 81,
  `test_batch_ce` 934, `check_hu` 107, `check_hv` 45, `check_ec` 24, `check_kj` 65, `check_kw` 21, each / 0; **`check_hx` 42 / 2**,
  red as predicted — §1d and §1d(c), `CLAUDE.md`'s pointer at this report, which REVISION 2 points at `check_kx` §7; **`check_de`
  845 / 1 / 0 notices** — its one failure that same `check_hx` *went REDDER*, 2 against 0 — 206 of 206 recorded targets swept, 1
  off its line; the two carried reds word for word KW's run of record (`check_cm_live` 13 / 5; `check_gj` 70 / 1, *the card says
  +170 gold and the purse moved 190*); the seeded roads at KW's counts (`check_gp` 441, `check_go` 369, `check_gf` 104, `check_gv`
  1,072, `check_fh` 168, `check_jq` 67, `check_ct_map` 83) — no road met a Marrowfire; the unseeded in their bands
  (`test_batch_an` 6,016, `test_batch_bk` 131, `check_hk` 170); the harness 22 / 382 / 8; no `SCRIPT ERROR` or `Parse Error` in its
  207 logs.
- **REVISION 2** (`tools/mend2_kx.py`, the edit scripts kept as `*.r3`): FOUND AT KX's and ruling 2's *a Warrior or a
  Sharpshooter* (Called Shot is the Sharpshooter's), and `CLAUDE.md`'s pointer at `check_kx` §7 in place of this report — the
  build of 11:06:22, the state 525,125 B, 7.18 KiB under.
- **The fresh reader** (`report/fresh_brief.md`, ~11:08; `report/fresh_read.md`, its reply ~12:20, saved by it; on the report
  assembled before its run of record, `report/KX_for_fresh.md`, and the read copy `lanes/read2`, the build of 11:06:22):
  **1 HIGH, 7 MEDIUM, 11 LOW**, each tested at source and each taken. Its HIGH: the retirement paragraph credited the premises
  with the depth and *Sundering Strike*, which P2 marked as holding — the blocks' reader found both (mended above). Its MEDIUMs:
  §3 left `check_ek` and the routing record out (both named since 11:2x); *1,041 actions* were the log's lines; the close-read's
  L3 was reported taken and was not (taken in REVISION 3, the two columns read off the final `CLAUDE.md`); the close-read's
  census found eight matters, the ninth KX's own bullet; §1 credited `check_kx` §3 with *the Burn ticking once*, which no check
  asserts (struck); §4's bullets stood out of the files' order (re-ordered; the second sweep's first launch named); and FOUND AT KX
  stated two results nothing had measured — recon 1's `check_kv` 30 / 0 now reads the first, and the second is said unmeasured.
  Its LOWs taken: PREDICT_SIM's *10:48*; four arms, not five; nine sites in eight gates, `check_kf`'s repair a row; the Tyrant's
  70% Sunder and 80% Burn, here and in the state's reading 3; the first lane edit's 10:02:05; when the blocks' reader's findings
  were taken; H1's mend sites; the maker's-turn deepen; S2-178's pin named; and ruling 8 beside KV's reading 3.
- **REVISION 3** (`tools/mend3_kx.py`, the edit scripts kept as `*.r4`): the build of 12:23:08, the tree that lands — the state
  525,332 B, 6.98 KiB under its ceiling, above the 6 KiB margin; `CLAUDE.md` 536,678 B, 55.90 KiB under its 580.
- **The literal sweep on the tree that lands** (`logs/litsweep_r3.tsv`, `.out`, 12:23:16 to 12:29:05, before the third pre-run's
  prediction and the run of record's): 31,525 literals, **LOST 8**, the same eight as the second sweep's, none a needle a gate
  reads from the file that lost it.
- **The third pre-run** on it (`logs/PREDICT_P3.md` 12:29:30; `logs/p3/`, the 57 gates and suites that read the state, the archive
  or the routing record — KW's 24 and every other whose source names one — on three clones of the build of 12:23:08, 12:29:33 to
  12:35:05): **57 of 57 green at their recorded counts, every line of its prediction held** — `check_kx` 76, `check_iu` 185,
  `check_hx` 42 / 0, green again, `check_ek` 47, `check_jr` 87, `check_is` 96, `check_it` 42, `check_iv` 119, `check_jh` 264,
  `check_ku` 86 (its §10 counts the clone's own user folder: the name P1's ran under, as predicted), `test_batch_aj` 213 and
  `test_batch_an` 6,019 read by hand; no `SCRIPT ERROR` or `Parse Error`.
- **The run of record** (`logs/PREDICT_RUN.md` 12:35:52, written after the tree's last literal sweep and its third pre-run; the
  freeze 12:35:52, `lanes/b1.md5`, 1,003 files — the build of 12:23:08, REVISION 3; `logs/run.out`, `logs/rout/`): the whole
  battery on the frozen tree, nothing loaded beside it, 12:35:56 to 13:59:16, exit 0. **Every line of the battery's prediction
  held**: `check_kx` 76 / 0; `check_parse` 283; `check_hx` 42 / 0, green again; `check_ek` 47; `check_kv` 30; `check_iu` 185;
  `check_ht` 78; `check_ku` 88; `check_jp` 33; `check_js` 81; `test_batch_ce` 934; `check_hu` 107; `check_hv` 45; `check_ec` 24;
  `check_kj` 65; `check_kw` 21; **`check_de` 845 checks / 0 failures / 0 notices, 206 of 206 recorded targets swept, 0 off their
  recorded line**; the two carried reds word for word recon 1's and KW's run of record (`check_cm_live` 13 / 5; `check_gj` 70 / 1,
  *the card says +170 gold and the purse moved 190*); the seeded roads at recon 1's counts (`check_gp` 441, `check_go` 369,
  `check_gf` 104, `check_gv` 1,072, `check_fh` 168, `check_jq` 67, `check_ct_map` 83); the unseeded in their bands
  (`test_batch_an` 6,019, `test_batch_bk` 131, `check_hk` 170); the harness 22 / 382 / 8; no `SCRIPT ERROR` or `Parse Error` in
  its 207 logs.
- **The read-back** (`logs/readback.txt`, 13:59:37, `tools/readback_kx.sh` — the open's command, never re-typed): the frozen tree
  1,003 files, 1,003 now, 0 differing; the player's 90 files by md5, 0 differing; the boot unchanged; **user-data folders 623 →
  624 — the one line of the run's prediction that did not hold.** The new folder is *Dawn of Decay IA kvprobe*, born 10:40:03:
  the two probes' scratch lane (above), not the run of record — found by the folders' birth times, the player's folder left out
  and none opened. The prediction wrote *unchanged* off the open's count, never counted again after the probes; a probe on an
  idle lane's folder would have made none. It falls under `lane.sh`'s spent patterns, so the close's clearing names it.
- **The listing** (`tools/listing_kx.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen
  tree with this report in): the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`: KW's eighteen
  with `check_kx` in `check_kw`'s seat, on a clone of the run of record's tree with this report in, byte for byte as it lands —
  every one green at its run-of-record count: `check_jt` reads 208 reports, CW to KX, the newest ending on its closing block;
  `check_jr` §2's ceilings held (the report carries none of its spellings, grepped before the launch).

## FOUND AT KX

- **NO SIM FIGURE ON RECORD MET A MARROWFIRE**: every figure taken with a Warrior or a Sharpshooter beside a fire hero met their Sunder and Burn
  apart, and none was re-taken; the sim tests the code (`docs/reports/KX.md` §2).
- **`check_hu` §2b HAS ONE HOLE A CARD COULD OPEN**: a card laying a Sunder and a Chill on a burning body would leave the Chill
  alone (the Burn inside a Marrowfire) and red its census; none does today (the blocks' reader's L16).
- **`check_kv` §2's CENSUS CASTS FROM A FALLEN WARDEN**: the foes' strike-backs fell him before his cards are cast, and the wipe
  between casts skips the fallen, so his cooldowns stood and a card with one was cast once — KX's pre-run found Sever's Perfect,
  its Sunder, refused. KX clears the caster's cooldowns and leaves him fallen: KX's recon read every feed so (`check_kv` 30 / 0); raising him would move his casts, which nothing measured (`docs/reports/KX.md` §4).
- **CALLED SHOT LAYS ITS SUNDER ONLY FROM A HERO HOLDING LETHAL AIM**: its spot is chosen inside the engine's block of the strike.
  It is the Sharpshooter's pool's, so its label holds wherever it is drafted, and `check_kv`'s census seats the engine since KX; a
  card moved to another pool would be labelled a Sunder its holder cannot lay.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); SEVEN OF KX's OWN READINGS, TAKEN

**None blocks anything** (`CLAUDE.md`'s *DO NOT ASK*): each reading below is built, recorded in `docs/state.md`'s KX's RULINGS
OWED with the same numbers, and the designer's to reverse. **No figure was chosen**: the step is Sunder's own.

1. **Marrowfire, built** (§1) — the designer's *Fire eats armor*, on the design pass the designer's *Yes, Marrowfire next* opened.
2. **The first to form keeps its ingredient** (KU's reading 4; the blocks' reader's H2). A Burn inside a Marrowfire makes no
   Rupture when a Chill lands, nor a Burn inside a Rupture a Marrowfire when a Sunder lands; where one landing could make two, the
   table's order decides, Rupture first (`check_kx` §6). With a Warrior or a Sharpshooter beside a fire hero, Ruptures form less
   often. **The alternative**: a later pair re-decides by the table, tearing the first down.
3. **One rule, one body** (HT §1.5). A hero forms one where an enemy's Sunder meets a Burn, and it deepens on the hero's own pass:
   the Ash-Wrought Tyrant lays both — its Verdict strikes every hero with a 70% Sunder, Cinder Cleave burns two heroes and Immolating Wave every hero at 80% — and the sim's
   tyrant arm formed fourteen (§2). A Hallowed hero's still deepens: the step is `update_status`, not the status door.
   **The alternative**: heroes left out at the rider; TO WATCH IN PLAY carries the case for the designer's eye.
4. **A companion's never deepens**: it has no pass of its own, so one no standing hero made only counts down; its chip and the
   log say so (KU's reading 6's twin, for Seize). **The alternative**: a turn to deepen on, which a companion does not have.
5. **Mass Hysteria feeds nothing** (KV's reading 3): its Sunder is the hysterical enemy's own blow, not the card's cast, so the
   card is not labelled. **The alternative**: label it, and drive the next enemy turn in `check_kv`'s census.
6. **Sunder's step, to Sunder's floor**: one step of `SUNDER_STEP` a tick (`TICK_DEEPEN`, pinned in `check_kx` §1), to the first
   depth that leaves no armor (`sunder_floor_depth`), where the log says so; a Sunder laid again never makes it shallower. A tuning
   handle, parked by the deferral. **The alternative**: the designer's figure, when balancing opens.
7. **The chip shows the cut**: inside a composition the Sunder's line reads its cut (*Sunder -70% armor*); its own `D2` short is
   never drawn there. **The alternative**: a rider line rewritten each step.
8. **The label**: Called Shot (its default spot, from a hero holding Lethal Aim) and Sever (on a Perfect) feed it, as Crushing Blow does by its field; the Judgement talent's Sunder is no card's. Called Shot's spot is the card's own condition, its code inside Lethal Aim's block by placement — KX's reading, not an engine's addition in KV's reading 3's sense (FOUND AT KX). **The alternative**: label by the field alone — Crushing
   Blow only, and a player drafting Called Shot or Sever is not told.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KX added `check_kx`; nothing it runs has passed ten batches. **What found KX's findings, by step**: the premises at source found nothing false — P2 marked the depth and the appliers as holding; the blocks' reader found the depth read through `maxi(power, 1)`, *Sundering Strike* gone since KJ, the rider's path keyed to `TICK_BREAK` three ways, the first-to-form reading, the Tyrant's reach, the chip the player never sees, and six
repairs `check_ku` owed, not two; `check_kx`'s own standalone run on the first build found nothing; the first pre-run found
`check_ek` §3 owed its list (`check_kx` §7's name sweep reads the tags), `check_kv` §2's census landing no Sunder from Called Shot
or Sever, and `check_hx` §1d reading `CLAUDE.md`'s pointer at a report not yet landed; the two probes on a scratch lane found why —
Called Shot lays its Sunder only from a hero holding Lethal Aim, and the census casts from a fallen Warden; the new text's reader
found the false reason for *never shallower*, the routing record's head and upkeep copied from KW's, and the player's *it*; the
close-read found the routing record's two lines and eight closed matters to archive, which with KX's own Marrowfire bullet made the cut's nine; the positional readers found nothing off its
subject; the controls found every arm biting, four of them beyond the sections they were aimed at; the sim found the maker's-turn deepen only where the fight's shape let a maker act again, and the bot that never casts Flamewave at one body; the literal sweeps found five
literals gone, then eight, none from a file its holder reads; recon 1 found nothing its prediction had not named — `check_hx` §1d's two reds, the pointer REVISION 2
moved; the fresh reader found the retirement paragraph crediting the premises with what the blocks' reader found, §3 leaving out
`check_ek` and the routing record, *actions* that were the log's lines, the close-read's L3 reported taken and not, the census's
eight matters counted as nine, §1 crediting a check with the Burn's single tick, §4's bullets out of the files' order, and two
FOUND results nothing had measured; the third literal sweep and the third pre-run found nothing new — the same eight literals, 57
of 57; the run of record and the listing found nothing — each read what its prediction said it would; the read-back found one
user-data folder the prediction had not counted, the probes' (*Dawn of Decay IA kvprobe*, 10:40:03).

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KX ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): game code, a new gate, every step (§4), the blocks' reader before the first lane edit.
2. **What was decided, and what is out of scope** — Marrowfire, the third conjunction, built as the designer's *Fire eats armor*
   on the designer's *Yes, Marrowfire next*. **Out of scope at KX**: every figure — the step is Sunder's own and the floor
   Sunder's; Contagion and Reckoning, still designed, each waiting on its re-cut. **Still open, the designer's**: KJ's RULINGS OWED
   items 1–8; the readings KK to KX; KI's item 1; the two look-list rows left NOT YET (FOUND AT KF). **Parked by the deferral**:
   KQ's three questions, KP's two, the Edict's wait, and the balance items KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_KX.md`); the design pass's one question and its
   four options; `CLAUDE.md`'s conjunction block and HS §4's recipe; every fact about the code as a file and a function (THE
   RECORD's FACTS).
4. **The open questions, both branches decided** — none of KX's own stands open; its seven readings are taken and stay the
   designer's to confirm (NEEDS A RULING). **Two conjunctions are left, each the designer's content first**: Contagion's and
   Reckoning's re-cuts — each names a meter half today — and THE LADDER's C (or C+D), GU's two prices and the Overrun stand ruled
   elsewhere: the next core system is the designer's.
5. **Not to get wrong**: **a conjunction's own half is dealt in `_dot_tick_rider`** — on its maker's turn through `_conj_maker_tick`,
   whose walk lets through a row of `TICK_BREAK` or `TICK_DEEPEN`, or on its bearer's own pass when no standing hero made it — so
   a third kind of half owes the walk's filter its table, the rider its block above the Break's two returns (`bd <= 0`, and a
   Broken body's) and `_conjunction_rider` its chip line: keyed to `TICK_BREAK` alone, the path skipped a `TICK_DEEPEN` row three
   ways, and a step written in the walk as well as the rider would run twice (the blocks' reader's H1); **a card that lays an ingredient inside its own cast owes `CONJ_FEEDS` its row and
   `check_kv`'s census a seat for what it needs** (Called Shot needs Lethal Aim); **`check_kv`'s census casts from a fallen
   Warden** (FOUND AT KX); and **`docs/state.md` stands 6.98 KiB under its 520 KiB** — the next batch archives what is closed
   before it writes.
