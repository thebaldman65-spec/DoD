# Batch KQ — A Fresh Balance Read: The Game As Played, Re-taken on the Tree KP Left

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KP landed (`044223d`), its closing message laid two balance questions
before the designer with options — a one-turn status on a Fleeting fight fading before its bearer acts, and Ember Debt's refund
— and recommended a fresh balance read, *the simulator's recorded numbers are from before the class rework*. The next-step box
put two buttons, **Fresh balance read** and **Fleeting floor ruling**. The designer answered *"Fresh balance read"*. Their words
are kept verbatim in `RECORD_KQ.md` (KQ's work folder). KP's two questions are not answered by them and stay open (FOUND AT KP).
The designer's words name no lane; KQ declares **Lane C** — a reading and its record, no line of the game moved (§5) — and the
record's *Lane C* is that declaration.

**THE VERDICT: DONE — A READING AND ITS RECORD, NO LINE OF THE GAME MOVED: NINE SIM ARMS ON THE TREE KP LEFT, READ BESIDE JN's; THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 817 / 0 OVER ITS 199 RECORDED TARGETS, AND EVERY STEP OF LANE C's FLOOR RUN, WITH STEPS BEYOND IT (§5). THE RATES ARE THE BOT's, NEVER A PLAYER's; THREE BALANCE QUESTIONS GO TO THE DESIGNER WITH OPTIONS, NONE ANSWERED, NOTHING BUILT.**
- **The first rung is far below its target** (§1): `CLAUDE.md` sets the Wanderer rung's target at 70% (*a first run won in one or
  two attempts*); no talent can be bought before its end boss first falls, and the bot finishes 29.2% of its runs untalented.
- **The Warden rung is harder than JN measured it** (§2): on the sixty run seeds both trees drew, the bot with tier 1 whole
  finishes 18.3% where JN's tree finished 35.0%, and with tiers 1 and 2 50.0% where it finished 68.3% — each past two errors.
  Over 120 runs, 11.7% and 47.5%.
- **Runs end in ordinary fights and at the mini-boss, rarely at a boss** (§3): of the 106 Warden runs with tier 1 that ended, 75
  ended in a zone's late fights and 19 at a mini-boss, 8 at a zone boss; on JN's tree 1 of 39 ended at a mini-boss.
- **The specs spread** (§4): at the Warden rung with tier 1, completion with a spec in the party runs from 3.8% (Occultist) to
  25.0% (Devout), and the Occultist's own Ruin detonates 0.00 times a battle in the sim, rounded.
- **KQ set no figure** (KA, the designer's): three balance questions go before the designer with options (NEEDS A RULING).

## §1 — THE LADDER, AS THE BOT PLAYS IT

**The instrument.** The sim's own run report (`scripts/run_sim.gd`, `DOD_SIM_RUN`), sim.sh's command line, on six lane copies
of the tree KP left (`044223d`), each patched by KQ's env-gated probe (`tools/kq_probe.py` in KQ's work folder; it seeds each run
and swaps the relic list, and prints both): a run seed per run off block 38 (IV's formula) and three relics a run drawn as JM
drew them (`DOD_SIM_RELICS=draw3`, JM's formula) — the two patches JN's reading of the game as played wore — and the fight seed
38 (`DOD_SIM_FIGHT_SEED`, the sim's own). So each arm's first sixty runs draw JN's run seeds and JN's relics (KQ's run 0:
*seed 3800114*, *frostsigil, waystone, runedplate*, as JN's; all sixty match in every arm). The reference four — Berserker,
Cryomancer, Devout, Beastmaster — the bargains dealt and taken, the crest worn, as the bot plays them. **The bot cannot choose
talents**: it wears every talent of the first N tiers (`DOD_SIM_TIERS`; a tier is nine talents). 120 runs an arm; a rate's error
is its binomial standard error.

**What a player holds at each rung** (`Profile.note_end_boss`, `Talents.TIERS_OPEN`, `Talents.TIER_SPEND_MIN`,
`Run.bank_zone_boss_points`): beating a rung's end boss opens the tier of its number — the Wanderer rung's tier 1; the Warden
rung's tier 2, once three tier-1 talents are owned; the Ruin rung's tier 3, once three of tier 2's are — and a talent costs its
tier in points, one point a class at every zone boss killed, on any run, finished or not. **So a fresh save plays the Wanderer
rung untalented until its first clear**; it banks a point a class at every zone boss killed — three at that clear, and one or two at each failed attempt — so at the
bot's Wanderer rate about six points by a first clear — and fills tier 1 within a few Warden runs. **A
player at the Warden rung holds at most tier 1; at the Ruin rung, at most tiers 1 and 2.**

| arm | rung | talents | completion | depth (of 49) |
|---|---|---|---|---|
| B1 | Wanderer (enemies ×0.50) | none — every first clear is played so | **29.2%** (35 of 120) ± 4.1 | 37.91 ± 1.03 |
| B1t1 | Wanderer | tier 1 — a replay after the first clear | **93.3%** (112 of 120) ± 2.3 | 48.65 ± 0.18 |
| A0 | Warden (×1.00) | none | **0.0%** (0 of 120) | 13.12 ± 0.58 |
| A1 | Warden | tier 1 — the most a player holds before Warden's end boss | **11.7%** (14 of 120) ± 2.9 | 35.54 ± 0.87 |
| A2 | Warden | tiers 1 and 2 — a replay after Warden's end boss | **47.5%** (57 of 120) ± 4.6 | 43.78 ± 0.67 |
| A3 | Warden | all three tiers — after Ruin's end boss | **97.5%** (117 of 120) ± 1.4 | 48.88 ± 0.08 |
| B3 | Ruin (×1.30) | tiers 1 and 2 — the most a player holds before Ruin's end boss | **8.3%** (10 of 120) ± 2.5 | 32.57 ± 1.02 |
| B3t3 | Ruin | all three tiers — a replay after the game is beaten | **71.7%** (86 of 120) ± 4.1 | 46.59 ± 0.49 |

**Read plainly**: the bot clears the Wanderer rung about one run in three and a half before it may buy a talent, and nearly
always once tier 1 is bought; at the Warden rung it clears about one run in eight with tier 1 — all a player can hold there —
and half its runs once a clear has opened tier 2; at the Ruin rung, one run in twelve with tiers 1 and 2. **The target**:
`CLAUDE.md`'s ladder block sets the Wanderer rung's at **70%, a first run won in one or two attempts**, and BN chose ×0.50 by a sweep that read 83% there. KQ's 29.2% is far below both, on an instrument that
differs from theirs (three relics drawn, the bargains taken, the crest worn, and twenty-eight batches of game since JN alone),
so KQ names the gap and attributes it to nothing. No other rung carries a completion target on record.

**The bot is not a player**, and these are the bot's rates, comparable with the bot's: it never runs a skill bar (it rolls a grade off fixed odds, one roll a press of the Sharpshooter's chain); on the `balanced` route it takes an
elite unless a blacksmith or a merchant stands beside it (6.2 elites a run, of the 7.4 steps that offered one, at A1); and it
plays each spec by its own rotation. **The one player reading on record** (THE FIRST CLEAN PLAYTHROUGH, in the state: 18 October,
the Warden rung, no talents, no relics) cleared zone one through its boss — where the untalented bot ends 96 of its 120 runs
inside zone 1. That run was on a tree before KJ and was one run, so it says only that the bot can play worse than a player.

## §2 — AGAINST JN's READING, SEED FOR SEED

JN read the game as played on its own tree (`docs/reports/JN-played.tsv`; the state's WHAT THE RAISE DID, AND THE GAME WITH
TALENTS), sixty runs an arm, block 38, fight seed 38, three relics drawn. KQ's first sixty runs draw the same seeds, so run *i*
of each arm starts the same run on two trees; the difference is paired run by run.

| arm | JN's tree (60) | the tree KP left, first 60 | paired, KP's tree − JN's | all 120 |
|---|---|---|---|---|
| Warden, untalented | 0.0% (0 of 60) | 0.0% (0 of 60) | 0.000 | 0.0% |
| Warden, tier 1 | 35.0% (21 of 60) ± 6.2 | 18.3% (11 of 60) ± 5.0 | **−0.167 ± 0.072 (z −2.32)** | 11.7% ± 2.9 |
| Warden, tiers 1 and 2 | 68.3% (41 of 60) ± 6.0 | 50.0% (30 of 60) ± 6.5 | **−0.183 ± 0.084 (z −2.18)** | 47.5% ± 4.6 |

**Both talented arms read harder, past two errors.** KQ attributes the move to nothing: twenty-eight batches lie between JN's
tree and KP's (JO to KP), among them KJ's replaced warband and its combos, the Frozen Plains' and the Drowned Barrow's kinds and
the stages that field them, KD's relics held by a hero, KE's Rootbound and KM's Focus Fire. **The sim's power table moved the
other way**: its hero-to-warband ratio reads higher — easier — on KP's tree in nearly every row (zone 2's tier-2 fights 1.33
against JN's 1.12, zone 3's tier-3 1.16 against 0.87, zone 1's tier-10 1.25 against 1.10; A1 against JN's tier-1 arm). That table
reads raw attack, health and armor (FOUND AT KE), so what made the fights harder is what it does not read — a combo, a guard, an
aim, a spend. **And the 120-run figure is the reading**: A1's first sixty finished 11, its second sixty 3, a split chance
explains across seven arms; the pairing is over the sixty JN ran.

## §3 — WHERE THE RUNS END

Read off each run's own line (*run i/n — wiped z<zone> t<slot>*), never off the run report's wipe table, which is banded for a
twelve-slot zone and books slots 11 to 16 as the boss (THE RUN REPORT'S WIPE TABLE, in the state). A zone is sixteen slots: 1–7
branch, **8 is the mini-boss** every path meets (`run_state.gd`, `MINI_SLOT`), 9–15 branch again, **16 is the zone boss**, and
zone 3's 17 the end boss.

| where a run ended | the Warden rung, tier 1, KP's tree (106 of 120 runs) | the same, JN's tree (39 of 60) |
|---|---|---|
| slots 1–7 | 4 | 1 |
| **the mini-boss (8)** | **19** (zone 2: 11, zone 3: 8) | **1** (zone 3) |
| slots 9–15 | 75 (zone 1: 4, zone 2: 37, zone 3: 34) | 30 (zone 1: 2, zone 2: 19, zone 3: 9) |
| the zone boss (16) | 8 (zone 1: 1, zone 2: 6, zone 3: 1) | 7 (zone 1: 3, zone 3: 4) |
| the end boss | 0 | 0 |

**The mini-boss is a wall where the party is weak**: untalented at the Warden rung, 29 of 120 runs end at zone 1's (the first
mini-boss a run meets) and 96 of 120 inside zone 1; at the Ruin rung with tiers 1 and 2, 22 end at zone 2's and zone 3's. With
more talents the late fights take over (with tiers 1 and 2, slot 15 ends 11 runs to slot 8's 10). **The end boss stops nobody**:
it was met 464 times across the nine arms and stopped 0, the Ruin rung included — FOUND AT GJ's *the end boss's fight is too short to
test a party*, still true. **What the run report cannot say is who won**: it prints no line naming the warband a lost fight met,
so which kinds and which recipes end runs is not read here (FOUND AT KQ; questions 1 and 2, option a).

**Fights are shorter than on JN's tree**: the rounds to resolution (turns a living hero) read trash 5.7, elite 4.9, boss 8.1 at
A1 against JN's 6.4, 5.8 and 8.6; the elite is shortest at every arm but B3 (the Ruin rung with tiers 1 and 2), where elite and trash tie at 6.0 —
EN's ruling (*elites are burst checks by design*) still describes the game.

## §4 — THE TWELVE SPECS

`DOD_SIM_ROTATE=1` at the Warden rung with tier 1, 240 runs: each run fields one spec of each class, cycling with a drift
(`Classes.rotated_specs`, ported in `tools/kq_read.py` and checked against the file), so every spec plays 80 runs, in 27 parties,
its partners balanced. **A spec's completion is the share of its own 80 runs finished**; a class's three specs play disjoint
runs, so within a class they compare cleanly.

| class | spec | completion (80 runs) | damage share | healing a battle | damage prevented a battle |
|---|---|---|---|---|---|
| Cleric | Devout | **25.0%** ± 4.8 | 8% | 142 | 117 |
| Cleric | Holy | 12.5% ± 3.7 | 8% | 151 | 43 |
| Cleric | Occultist | **3.8%** ± 2.1 | 15% | 66 | 23 |
| Warrior | Warden (the spec) | **23.8%** ± 4.8 | 25% | 7 | 98 |
| Warrior | Berserker | 11.2% ± 3.5 | 28% | 3 | 47 |
| Warrior | Swordmaster | **6.2%** ± 2.7 | 29% | 4 | 53 |
| Mage | Pyromancer | 18.8% ± 4.4 | 40% | 3 | 30 |
| Mage | Cryomancer | 15.0% ± 4.0 | 34% | 4 | 34 |
| Mage | Arcanist | 7.5% ± 2.9 | 38% | 2 | 38 |
| Hunter | Beastmaster | 15.0% ± 4.0 | 25% | 9 | 26 |
| Hunter | Survivalist | 15.0% ± 4.0 | 24% | 5 | 22 |
| Hunter | Sharpshooter | 11.2% ± 3.5 | 29% | 7 | 17 |

**Within a class**: the Devout over the Occultist +21.2 points ± 5.3 (z 4.0) and the Warden spec over the Swordmaster +17.5 ± 5.5
(z 3.2) stand past three errors; the Pyromancer over the Arcanist, the Devout over the Holy, the Warden over the Berserker and the
Holy over the Occultist just past two (z 2.1 each); the Hunter's three are a tie. **The two specs that finish most prevent the
most damage** (117 and 98 a battle); damage share does not predict it (the Arcanist deals 38% and finishes 7.5%).

**The signature lines do not track completion** (`logs/drive/C.log`): a strong spec's own engine fires rarely too — the
Pyromancer's Detonations 0.02 a trash battle and 0.04 a boss while he finishes second among the mages, the Berserker's bleedouts
0.03 and 0.17, the Holy's Resurrections 0.02 and 0.03 — and the Swordmaster's Guard Change, 0.40 and 0.51, fires more than any
of them; the Arcanist's Death Ray reads 0.00 and 0.02. **The one engine that reads nothing is the Occultist's**: his Ruin
detonates 0.00 times a battle, rounded, trash and boss, though its marks reached 14 and 11. The state already records **the Occultist's hole** — a Break card owed to his pool, waiting on the
designer's shape (THE FOUR OTHER CONJUNCTIONS and THE PLAYTEST'S OTHER FINDINGS; JY's ruling 11) — and TO WATCH IN PLAY flags the
Swordmaster's Defensive stance as the weaker one. **Whether a weak spec is the bot's play or the cards is not read here**: the bot
may play a spec worse than a player, never by other rules (IU §0.2), and it cannot cast most of its drafted cards outside its
rotations (FOUND AT GS).

## §5 — VERIFICATION

**Lane C's floor, by KQ's reading of it** (`docs/instrument-rules.md`, *LANE C, RECORD*): the push check; the routing of record;
the close-read; the documents replayed from HEAD; the new text's reader; the two ceiling readings; the landing — and *no
recon, no new game gate and no count: no line a fight runs through moves*, and KQ moved none. **What Lane C's sentence does not
name, said here**: KQ's work is a measurement, so the sim's arms are the batch's own step, run on lane copies with an env-gated
probe, never on the repository; and KQ took steps beyond the floor — a pre-run of every gate that reads the state, its archive
or the reports, the battery's count on the tree that lands, the listing, a fresh reader of this report and the read-back.

- **The push check**: `origin/class-merge` at `044223d`, local HEAD, at 20:31:25 (`logs/push_open.txt`), and again before the
  landing: `origin/class-merge` at `044223d`, local HEAD, at 23:09:35, after the run of record, no tracked file changed (`logs/push_preland.txt`).
- **The player's files**: 90, their md5s read at the open (`userdata_open_md5.txt`, 20:31:25) and never opened otherwise; 623
  user-data folders at the open and after every drive. Every lane runs under a project name an earlier batch's lane used
  (`Dawn of Decay IA pre3`, `IA final`, `IA probe`, `IA probe 2`, `IA probe6`, `IA docsub`), so the sims made no new folder.
- **The sims**: the timing probe `logs/t0.log` (two runs, 20:32:56 to 20:33:08, its prediction `logs/t0.pred`); the drive
  (`tools/drive_kq.sh`, six lanes, 20:34:07 to 21:01:13, `logs/drive/`, its prediction `logs/drive.pred` written before the
  launch) and the second the first asked for (`tools/drive_kq2.sh`, two lanes, 21:02:26 to 21:19:44, `logs/drive2/`, `logs/drive2.pred`); every arm to
  its run report and Matrix row, **no `SCRIPT ERROR` or `Parse Error` in any of the ten logs**; each arm read by `tools/kq_read.py`
  (`logs/kq_read.json`, `logs/kq_read2.json`). Every ordering the predictions gave held. *drive2.pred's premise for B1t1 — a
  player who plays Wanderer again to bank points — was wrong: no talent can be bought before the first clear (the close-read).*
- **The routing of record** (`docs/reports/KQ-routing.md`): the subjects (`report/subjects.md`, 20:38:38, before any document
  edit) matched against HEAD's index: two population rows (*the sim's recorded figures*, *the bot's divergences*) and seven
  rows, beside the core and the blocks the record names — 46 blocks, 195,162 B of the state's 531,947.
- **The close-read** (on the 46 blocks against KQ's finished work and its first draft, read-only, its brief barring the player's
  folder; its reply `report/close_read.md`, saved as it arrived): **4 HIGH, 7 MEDIUM, 5 LOW**. Its HIGHs: WHAT THE RAISE DID's
  *since JO no batch re-reads them*, false once KQ re-took Arm B — mended in the state, with THE BARGAIN DECK's GRADES' and THE
  SIM's FIGURES, RE-TAKEN AT IW's *none re-taken*; the first draft's option to lower Warden's multiplier put without saying it is
  EP's option A, which THE LADDER's ruling avoids — said, here and in the state; the first draft's *about three* talents, false
  where failed runs bank points — re-derived (§1); and the Wanderer rung's 70% target, unasked — question 1. Its MEDIUMs, each
  taken: the seed-matched 18.3% against 35.0%; the end boss stopping nobody (FOUND AT GJ); the first clean playthrough; the
  Occultist's hole and the engines' lines; TO WATCH IN PLAY's Swordmaster row; the multiplier's reach (enemy damage only below
  1.0); the wipe band, 11 to 16. Its LOWs: the §2 citations; FOUND AT IE's and GS's bot rows; FOUND AT KE's raw stats; FOUND AT
  JF's dated heading (left); the archive's IQ entry, which says the section stays in the state (left as IQ's record; KQ's cut says
  where it went).
- **The documents replayed from HEAD**: `edits/state_kq.py` and `edits/fill_kq.py` on a clone of HEAD (`lanes/D`,
  `tools/build_d.sh`), the index re-stamped by the tree's own `index_stamp.py`, every anchor asserted once; the landing tree a
  clone of it.
- **The new text's reader and the fresh reader of this report**: one reader for both, on the first draft and KQ's state text,
  read-only, its brief barring the player's folder (its reply `report/fresh_read.md`, saved as it arrived): **2 HIGH, 7 MEDIUM,
  7 LOW**. Its HIGHs: option (d)'s reason, tier 2's 47.5%, which no player holds before Warden's end boss; and the bot's rates
  given as a player's. Its MEDIUMs: the seed-matched comparison; *about three* a floor; the multiplier's reach; EP's ladder (C is
  authoring, D is code, and neither eases Warden); the elite route; the power table moving toward the heroes, its *boss* row slot
  11; fights shorter than JN's. Its LOWs: the mini-boss *at every arm*; the band 11 to 16; the 60-run claim; *print-only*; the
  section citations; the log count; four wording slips. **And it read NEEDS A RULING as a beginner would**: not reliably
  answerable — no question asked as one, no target, the jargon, *Warden* the rung and the spec. The section was rewritten in plain
  words (below). Every finding was taken before the freeze; then its re-read of the rewritten draft and state text (round 2 in `report/fresh_read.md`): all sixteen fixed, **0 HIGH, 4 MEDIUM, 6 LOW** — the WHERE's tier-1 Wanderer figure read off a log still writing (92.7%, where the finished log says 93.3%), the Next line's *two questions*, FOUND AT GS overstated, and the engines' rates set without a strong spec's beside them; and six LOWs (*never detonates*, a rounded 0.00; the points a zone boss banks; *your target*, which BN recorded; the closing block's branches; the routing's bytes; two claims on thin support). Every one taken before the freeze.
- **The pre-run**: the 83 targets that open the state, its archive or the reports (`tools/readers_kq.txt`; `check_de` aside, which reads a battery's logs), on three clones of `lanes/D` as built at 21:21:27 (`logs/pre.pred`, born 21:21:41; `logs/pre/`), 21:21:52 to 21:44:23: **every one green**, no `SCRIPT ERROR` or `Parse Error`, every count at KP's run of record's but `check_iu` 169 → 185 — its baselines row's band for a Lane A or C batch, §8 reading KQ's routing — and `test_batch_an` 6,019 (unseeded, inside its band). The round-2 mends were then built into `lanes/D` (21:44:52) and the fifteen gates that read the WHERE, the index, the archive or the ceiling replayed on it, each at its pre-run count (`logs/pre2.pred`, `logs/pre2/`, done 21:46:41).
- **The run of record**: (`logs/run.out`, `logs/rout`; the prediction `logs/run.pred`, written before the freeze and the launch; read target by target against KP's run of record by `tools/compare_kq.py`): **green but for the two carried**, as predicted: `check_cm_live` 13 / 5 and `check_gj` 70 / 1, their FAIL lines KP's run of record's word for word; every target at KP's run-of-record count but `check_iu` 169 → 185 (the Lane C band its baselines row holds, as in the pre-run) and two unseeded inside their bands — `test_batch_an` 6,022 → 6,020 and `test_batch_bk` 131 → 130; `check_km` 87, `check_parse` 276, `check_ed` 18, `check_da` 41, `check_jp` 33 and `check_ij` 53, each with no failure; `check_hk` 170 and `test_batch_bg` 43 / 0 (its Communion roll 25.8%); the run harness's three gates 22 / 382 / 8; `check_map_screen` complete and `check_ct_map` 83; no `SCRIPT ERROR` or `Parse Error` in any of its 200 logs; **`check_de` 817 / 0, 0 notices, 199 of 199 recorded targets at their rows**. The prediction born 21:46:59, the tree frozen 21:47:04 (`lanes/E.md5`, 9,716 files), launched 21:47:08, done 23:08:52, exit 0; every line the prediction gave held.
- **The read-back after the run** (`tools/readback_kq.sh`, chained after it; `logs/readback.txt`, 23:08:58): the frozen tree at its 9,716 md5s, none differing; the player's 90 files at the md5s read at the open (`userdata_open_md5.txt`, 20:31:25), none differing; 623 user-data folders, as at the open; no reboot — the boot time, read whole, as at the open.
- **The listing** (`tools/listing_kq.sh`; the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`, its finishing time there): the fourteen gates that list `docs/reports` or read the newest report, on a clone of the run of record's tree with this report in, byte for byte as it lands — every one green at its run-of-record count: `check_jt` reads 201 reports, CW to KQ, the newest ending on its closing block; `check_jr` §2's line-number ceilings held (the report carries none of its spellings, grepped before the launch).
- **The two ceiling readings**: `CLAUDE.md` 530,945 B at the open and at the close (KQ wrote no rule there), 61.50 KiB under its
  580; `docs/state.md` 531,947 B at the open and 532,072 B at the close (+125: 1,406 B archived and 1,531
  written), **0.40 KiB under its 520**, not raised — THE TALENT CHARTER archived, settled at DO and DP.
- **The landing**: `tools/land_kq.py`, behind IW's hash guard: the 3 files of the landing tree's own diff from HEAD (`lanes/E`, frozen 21:47:04, `lanes/E.md5`; `tools/land_list_kq.txt`, `project.godot` aside, asserted equal to the diff), each copied only where the repository held HEAD's bytes and the tree's bytes were those the freeze recorded; its rows in `logs/land.out`; no gate's code names this report by its path; and this report last, after its landing check — no unsubstituted token, the last heading WHAT THE NEXT DECISION RECORD OWES, the four sections named.

## WHAT ELSE MOVED

**THE TREE THAT LANDS** differs from HEAD in three files and this report: `docs/state.md` (KQ's RULINGS OWED, the WHERE, the
population row *the sim's recorded figures* told of KQ's re-take, three lines its re-take made stale, KP's block given its own
row, THE TALENT CHARTER archived), `DoD-archive/state-archive.md` (the KQ cut) and `docs/reports/KQ-routing.md` (the routing of
record). **No game file, no gate, no rule, no figure.** `docs/master.html`, `docs/changelog.html` and `docs/design-notes.md`
describe the game, and the game did not change.

## FOUND AT KQ

- **THE SIM NAMES NO WARBAND A RUN LOST TO**: its run line names the zone and the slot, its report the slot bands, and nothing
  names the kinds or the recipe a lost fight met. Which warbands end runs needs a probe (questions 1 and 2, option a).
- **THE SIM FIELDS WHOLE TIERS ONLY**: `DOD_SIM_TIERS` wears every talent of the first N tiers, so a player part-way through tier
  1 is not measured; at the bot's Wanderer rate a player reaches the Warden rung holding about six of its nine (§1).
- **THE WANDERER RUNG's TARGET AND ITS READING HAVE PARTED**: `CLAUDE.md`'s 70% against the bot's 29.2% (question 1).

## NEEDS A RULING — THREE BALANCE QUESTIONS (THE DESIGNER's; NOTHING IS BUILT ON ANY)

**How to read the figures**: they are the sim's bot playing the game, never a player — it may play worse than a careful player (§1), so compare a figure with another bot figure, never with how a run felt. *Tier 1* is the first nine talents; *the Warden
rung* is difficulty 2, and *the Warden spec* the Warrior's. Each question's first option is KQ's recommendation.

0. **Answered and read: THE FRESH BALANCE READ** (the designer's pick of the two put, *"Fresh balance read"*).
1. **IS THE WANDERER RUNG WHERE YOU WANT IT?** The target BN recorded in `CLAUDE.md` when it set the rung's enemies to ×0.50:
   **70% — a first run won in one or two attempts** (BN's bot then won 83% at ×0.50; every scaling number there is marked
   provisional). A new save cannot buy a talent until it beats Wanderer's end boss once, so that first win is played
   with no talents — and the bot wins **29.2%** of such runs, about one in three and a half. After the first win, with tier 1
   bought, the bot wins **93.3%**.
   - **(a) Find out what ends the runs first** *(recommended)*: one sim read that names the enemy group in every fight a run
     lost, so any change aims at the fights that actually kill. Nothing changes for the player yet. *Cost*: a batch.
   - **(b) Make Wanderer's enemies weaker** (×0.50 today): the next batch sims two or three values and you pick one. Below full
     strength the rung lowers enemy **damage only** — health and the end boss stay at full. *Cost*: every Wanderer fight moves.
   - **(c) Change the target**: if 29% feels right for a first win, the 70% in `CLAUDE.md` is rewritten to your number (a one-line
     record change, no game change).
   - **(d) Leave it** and see how it plays.
2. **IS THE WARDEN RUNG WHERE YOU WANT IT?** No target is recorded for it. A player there holds at most tier 1, and with tier 1
   the bot wins **11.7%** (about one in eight); on the same sixty runs the last read measured, **18.3% now against 35.0% then** —
   harder since JN, though nothing KQ can name says why (§2). Runs end in zones 2 and 3's ordinary late fights and at the
   mini-boss, rarely at a boss (§3).
   - **(a) The same look as 1 (a)** *(recommended)*: one read answers both.
   - **(b) Build the ladder you ruled after EP and never built** (THE LADDER in the state): moves only Warden's enemies use
     (writing new enemy moves) and wider fights (a change to how fights are put together). It makes Warden **different, and
     harder**, unless paired with an easing.
   - **(c) Make Warden's enemies weaker** (×1.00 today; enemy damage only below full) — this is the option you ruled *the one to
     avoid* after EP (option A), listed so the choice is complete.
   - **(d) Leave it**: Warden is climbed by replaying it as tier 1 fills; tier 2 (47.5%) opens only after its end boss falls.
3. **ARE THE TWELVE SPECS CLOSE ENOUGH?** At the Warden rung with tier 1, a party with the Occultist wins **3.8%**, with the
   Devout **25.0%**; inside the Cleric and the Warrior the gaps are larger than chance. The Occultist's own Ruin — the mark his cards build up —
   pays off 0.00 times a battle in the sim, rounded (§4).
   - **(a) Look closer first** *(recommended)*: drive the weakest three — the Occultist, the Swordmaster, the Arcanist — and read
     why their own mechanics do not fire: the bot's play, or the cards. *Cost*: a batch.
   - **(b) Make the weakest stronger**: which cards and by how much are yours; the next batch sims candidates.
   - **(c) Give the Occultist his owed Break card first** — a card that fills an enemy's Break meter, which his pool lacks; the
     shape is yours (JY's ruling 11).
   - **(d) Leave it.**

**KP's two questions stay open** (FOUND AT KP; KP's closing message): a one-turn status on a Fleeting fight fades before its
bearer acts — (a) leave it, (b) a floor of two turns, (c) short buffs ignore Fleeting — and Ember Debt's refund on a Fleeting
fight — (a) leave it, (b) refund on the turns laid.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KQ ran Lane C's floor and added no gate. **What found KQ's findings, by step**: the sims found everything §1 to §4
reads; the routing named THE LADDER and the talent layer's spend gate to the questions; the close-read found three lines in the
state KQ's re-take made stale, the Wanderer rung's target unasked, a ruled-against option re-put, the talent count false, and
the end boss, the playthrough and the Occultist's hole unread; the fresh reader found the rates read as a player's, an option's
reason false, and NEEDS A RULING unanswerable as first written; its re-read found the WHERE's tier-1 Wanderer figure read off a log still writing, the questions miscounted, FOUND AT GS overstated and the engines' rates set alone; the pre-run, the run of record, the read-back and the listing found nothing — each read what its prediction said it would.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KQ ran Lane C's floor by its own reading
   (`docs/instrument-rules.md`, *LANE C, RECORD*): a reading and its record, no line of the game moved, with steps beyond the
   floor (§5).
2. **What was decided, and what is out of scope** — the fresh balance read, the designer's pick. **Out of scope at KQ**: every
   figure; which warbands end runs (questions 1 and 2, (a)); a part of a tier; a player's skill bar. **Still open, the
   designer's**: KQ's three questions; KP's two; KJ's RULINGS OWED items 1–8; the readings KK to KP; KI's item 1; the two
   look-list rows left NOT YET (FOUND AT KF).
3. **What it was written from** — the designer's words in conversation (`RECORD_KQ.md`); `docs/reports/JN.md` and
   `docs/reports/JN-played.tsv` (the reading KQ repeats); `docs/reports/KJ.md` §4 (why none was re-taken); `CLAUDE.md`'s ladder
   block (the Wanderer rung's target); the state's population row *the sim's recorded figures*, THE LADDER and THE FIRST CLEAN
   PLAYTHROUGH; the sim's own run report, its arms' logs in KQ's work folder.
4. **The open questions, both branches decided** — KQ's three wait on the designer (NEEDS A RULING). If (a) is taken for any, the
   next batch is a reading, Lane C again, and changes nothing a player meets; if a figure is to move (1 (b), 2 (c), 3 (b)), the next batch sims the candidates the designer asks for and builds the
   designer's pick, Lane B; if content is to be written (2 (b), 3 (c)), the designer writes its shape and the batch builds it;
   if the target moves (1 (c)), it is a one-line record change; if (d), nothing is owed.
5. **Not to get wrong**: **the bot's rates are the bot's** — compare them with the bot's, never with a player's; **the run
   report's wipe table is banded for a twelve-slot zone** — read the run lines; **a paired difference is paired only on the
   seeds both trees drew** (block 38, the first sixty); **a rung below full strength lowers enemy damage only**; and
   **`docs/state.md` stands under a KiB below its 520 KiB** — the next batch archives what is closed before it writes.
