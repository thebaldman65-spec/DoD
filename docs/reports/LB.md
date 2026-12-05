# Batch LB — Resolve, the Heroes' Pool

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after LA landed (`cc47beb`), its closing question was *"Shall I start the
design pass for the next core system?"*, and the designer answered *"Yes, next system"*. The design pass read the state's queue
and put THE LADDER (ruled C or C+D, unbuilt) as three questions; the designer answered none of them and wrote instead *"lets think
of a new system"*. Four new systems were put, and the designer took **Party Resolve (Recommended)**: *"The heroes' answer to the
warband's Malice. One shared pool for the whole party, filled by what the heroes pull off (a Break, a kill, a Perfect press) and
spent on a few party-wide moves any hero can call once a fight. Today the enemies share a pool with four spends; the heroes share
nothing."* Six more answers followed, each the recommended option: **The heroes' feats** (*"A Break, a kill and a Perfect press
each add Resolve. The party is paid for playing well, not for getting hurt."*); **Three moves** (*"Stand Together: every hero
takes less damage for a short while. Press On: every hero's next turn comes sooner. Second Wind: one fallen hero stands back up,
once a fight."*); **Free beside its action** (*"Any hero can call one on its own turn without spending the turn, one call a turn,
the way the warband buys its spends."*); **Empty at each fight's start** (*"Like Malice: every fight starts at zero, nothing
carries, and a quit fight restarts it."*); **Malice's own figures** (*"Holds 150, like Malice. A kill adds 25 (Malice's kill
worth), a Break 25, a Perfect press 10. A fight with four kills and one Break fills 125 before any Perfects."*); and **Mirror the warband's** (*"Stand Together: every hero takes 25% less damage from
blows for 3 turns (the Hollow Crown's Regalia figure), 40 Resolve. Press On: every hero's next turn comes half a basic swing
sooner, 30. Second Wind: a fallen hero stands up at 40% health (the warband's Raise figure), once a fight, 90."*) —
`RECORD_LB.md` in LB's work folder, verbatim, with each question as put. Balance stays parked by the designer's word at KR
(*"dont worry about balancing ,we need to get all the core systems in before we do any balancing"*): every figure is the
designer's and provisional. LB declares **Lane A**: game code, a new gate.

**THE VERDICT: DONE — RESOLVE, THE HEROES' ONE SHARED POOL, BUILT AS THE DESIGNER's *PARTY RESOLVE*: IT FILLS BY A KILL (25, ANY BODY OF THE
WARBAND FALLING), A BREAK (25) AND A PERFECT PRESS (10, A CAST GRADED PERFECT OR A PERFECT BRACE), HOLDS 150 AND OPENS EVERY FIGHT
EMPTY; ANY HERO CALLS ONE MOVE A TURN, FREE BESIDE ITS ACTION, THROUGH ONE DOOR — STAND TOGETHER (EVERY HERO TAKES 25% LESS DAMAGE
FROM BLOWS FOR 3 TURNS, 40), PRESS ON (EVERY HERO's NEXT TURN HALF A BASIC SWING SOONER, 30) AND RISE AGAIN (A FALLEN HERO STANDS
UP AT 40% OF ITS MAXIMUM HEALTH, ONCE A FIGHT, 90; THE DESIGNER's *SECOND WIND*, WHICH IS THE HOLY's CARD's NAME) — WITH A BUTTON
AND A PICKER ON THE ACTION BAR, A BAR ABOVE THE HEROES' PLATES, AND THE BOT CALLING THROUGH THE PLAYER's DOOR IN A RUN SIM.**
**THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 861 / 0 OVER ITS 210 RECORDED TARGETS, EVERY
LINE OF ITS PREDICTION AND OF THE READ-BACK's HELD AND EVERY STEP OF LANE A's FLOOR RUN, TWO OF THEM LATE (§4); BALANCE WAITS, THE DESIGNER's WORD: NO FIGURE OF THE GAME WAS CHOSEN BUT THE DESIGNER's. NO QUESTION IS PUT; TWELVE READINGS
STAND FOR THE DESIGNER TO CONFIRM, TWO OF THEM NAMES (RISE AGAIN; RESOLVE BESIDE *SACRED RESOLVE*).**
- **Resolve, built** (§1): one pool for the heroes, three fill doors, three moves through one door, a button and a picker on the
  action bar, a bar above the heroes' plates, and the bot calling through the player's door in a run sim. No figure of the game is new but the designer's; the bot's *half its health* (`RESOLVE_BOT_HURT`) is LB's, a policy (reading 13).
- **The sim tests the code** (§2): the run sims' bot called all three moves between them (Rise Again only at Ruin), with no script error; a standalone sim called none.
- **The room**: LB wrote 10,083 B to `docs/state.md` and archived three whole blocks, 3,255 B (§3); the state closes at
  531,175 B, 1.27 KiB under its ceiling — under the 6 KiB margin LA and KZ worked to, so the next batch archives first (PROJECTED FOR LC).
- **What it does not do**: no figure moved and no sim figure on record was re-taken; the companions take no move (a companion has
  no turn of its own, and the words say *hero*); the designer's *Second Wind* is built as **Rise Again**, the name the Holy's card
  holds (NEEDS A RULING).

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`cc47beb`) before any edit (`report/premises.md`, P1–P13, in LB's work folder).

| | The record said | At source | Taken |
|---|---|---|---|
| P1 | *"Today the enemies share a pool with four spends; the heroes share nothing"* | **Holds**: `MALICE_SPENDS` holds four; no hero-side pool, no `RESOLVE_` name, no *Rise Again*, *Stand Together* or *Press On* in `scripts/`, `data/` or `docs/master.html` (an event's choice label reads *Press on*, `data/events.json`) | A pool for the heroes beside Malice, built as Malice is: a battle var, one fill door, one pay door, a ledger |
| P2 | *Holds 150, like Malice. A kill adds 25 (Malice's kill worth)* | **Holds**: `MALICE_CAP := 150`, `MALICE_PER_KILL := 25` | `RESOLVE_CAP := 150`, `RESOLVE_PER_KILL := 25` — constants of their own (IT §2a: a re-tune of one need not move the other) |
| P3 | *A kill* | **Holds as a door**: every death passes `_die()` → `died_cb` → `_on_unit_died`, where Malice's kill term fills *whoever dealt it* | A body of the warband falling fills Resolve at the same door, whoever dealt it; a Forsaken death too (Forsaken guards Malice only) |
| P4 | *a Break 25* | **A door to add**: a Break is written on one line, `unit.take_hit` (`broken = true`); no callback reports it | `broke_cb`, stamped in `_make_unit` beside `died_cb`, called on that line; the battle fills Resolve when the body is the warband's |
| P5 | *a Perfect press 10* | **Holds as two sites**: a cast's grade is decided in `_player_turn` (the bar, or the bot's roll; a cast with no bar resolves at Good), read before `_resolve`; a brace's Perfect is `_defensive_brace`'s `braced` | Both fill: a cast graded Perfect (a Sharpshooter's chain once, by its first press) and a Perfect brace |
| P6 | *Empty at each fight's start ... a quit fight restarts it* | **Holds as Malice's shape**: a battle var, nothing in the save | `var resolve := 0` on the battle; no key, no version |
| P7 | *Any hero can call one on its own turn without spending the turn, one call a turn* | **Holds as the items' shape**: one item a hero a turn (`item_used`, reset at `_player_turn`'s top), the Items button and its picker | `resolve_used`, reset beside `item_used`; a Resolve button beside Items, a picker of the three moves; the action bar comes back after a call |
| P8 | *Stand Together: 25% less damage from blows for 3 turns (the Regalia figure), 40* | **Holds**: Shielded (the Regalia) cuts strike damage by a quarter, read in the strike loop | A status of its own, `stand_together` (chip `Tg`, no other status's), read beside Shielded |
| P9 | *Press On: every hero's next turn half a basic swing sooner, 30* | **Holds as a shape**: a turn is `next_time`; Watchtower pulls one forward, clamped at `_clock`; every write divides by `effective_speed()` (`test_batch_as` §0) | Each standing hero's turn pulled by half its own basic swing, never before now; the caller's own pull paid once its action has set its next turn |
| P10 | *Second Wind: a fallen hero stands up at 40% health (the Raise figure), once a fight, 90* | **Holds**: `MALICE_RAISE_PCT := 0.40`; `unit.revive(pct)`; the Revive Potion stands a hero up a basic swing after the one who uses it. **The name is the Holy's card** (`SECOND_WIND_CAP_PCT`) | Built as **Rise Again** (a premise taken by the recommendation, NEEDS A RULING 2) |
| P11 | *every hero* | **Holds**: `heroes` holds the four, not the companions (DJ §1) | The three moves reach `heroes` only |
| P12 | The bot plays by the player's rules (IU §0.2) | **Holds**: the bot drinks the player's potion, at the player's figure (`Run.health_potion_heal`), on a path of its own in a run sim (IP §2; DV14, a POLICY); every divergence is a census row (`check_iu` §4b) | The bot calls through `_resolve_call` at the player's prices, one a turn, before acting; its choice a POLICY (DV42) |
| P13 | A pool the player can see | **Holds as Malice's shape**: Malice stands in a column at the right edge, a row above it, its hover read off the constants; a sim draws nothing | A RESOLVE row and a bar above the heroes' plates, on the left; its hover the rule off the constants |

## §1 — RESOLVE

**The pool** (`scripts/battle.gd`, a block at the file's end): `RESOLVE_CAP` 150; `RESOLVE_PER_KILL` 25, `RESOLVE_PER_BREAK` 25,
`RESOLVE_PER_PERFECT` 10; `var resolve := 0`, so every fight opens empty and a quit fight restarts it; `_resolve_fill`, the one
way in (what the cap refuses is counted as wasted in `resolve_ledger`), and `_resolve_pay`, the one way out.

**The doors**: a body of the warband falling fills a kill's worth at `_on_unit_died`, beside Malice's kill term, whoever dealt it
and a Forsaken body too; a hero falling fills nothing. A Break fills at `unit.take_hit`'s one Break line through `broke_cb`
(`_on_unit_broke`), a body of the warband's only, once — a Broken body struck again fills nothing. A Perfect press fills at two
sites: a cast graded Perfect, between the grade and `_resolve` in `_player_turn`, and a Perfect brace in `_defensive_brace`.

**The moves**, through one door, `_resolve_call`, which pays, resolves, logs and counts; `_resolve_refusal` is the one answer to
*can it be called*, asked by the button, the picker, the bot and the door alike:
- **Stand Together** (40): `stand_together` on every standing hero for 3 turns through the status door, its source the caller
  (so a Fleeting fight lays it shorter and a caller's Sanctity longer, as any status);
  the strike loop cuts a blow by `RESOLVE_STAND_CUT` beside Shielded — a tick of damage over time is not a blow. Greyed while every
  standing hero already holds it for as long as a call would lay it.
- **Press On** (30): every standing hero's `next_time` pulled by `BASIC_DELAY * RESOLVE_PRESS_SWING` in its own speed, never before
  now; the caller's own pull is owed (`_resolve_press_owed`) and paid by `_resolve_press_settle` once its action has set its next
  turn, and the turn bar's preview (`_rebuild_turn_bar`) takes it off the caller's next turn before then.
- **Rise Again** (90): the fallen hero stands up at `RESOLVE_RISE_PCT` of its health, its first turn a basic swing after the
  caller's (the Revive Potion's line), once a fight (`_resolve_rose`); with two down the player picks through `_pick_target`, the
  bot the first in the order.

**The call**: `resolve_used`, one call a turn, reset where `item_used` is; the **Resolve** button in the action bar beside Items
(`_build_resolve_menu`), dark with its reason when nothing can be called; its picker (`_open_resolve_picker`) lists the three
moves with their prices, each dark with its reason when refused, each hover the move's words off the constants; a move pressed is
called and the action bar comes back. The item picker closes it, as it closes the item picker: the two stand at one place. The
bar with the button in it measures 391 px at its widest, of the screen's 1,280.

**The bar**: RESOLVE and its count on a row, the bar under it filling from the left, at `HERO_PLATE_X` above the heroes' plates,
below the turn strip and the forfeit line and above the crest strip; it flashes on a change, and its hover states the rule, every
figure off its constant. A sim draws nothing.

**The bot** (`_bot_resolve`, asked in `_player_turn` after the potion and before the pick, in a run sim only): Rise Again while a
hero is down and Rise Again is unspent (and nothing else while it waits for the price); else Stand Together while no standing hero
holds it and one is below half its health; else Press On at a full pool. A POLICY through the player's door: the census's DV42.

**The status**: `STATUS_INFO["stand_together"]`, *Stand Together*, chip `Tg`, its words read off the cut.

**The words**: `docs/master.html` (§4.11 the heroes' Resolve, with the one sentence; the glossary's entry beside Malice; the status
roster's row; the action bar's Resolve button; §10's battle screen naming the bar), `data/glossary.json`'s *fallen* (Rise Again
among the ways back, its figure through the door), `docs/changelog.html`, `docs/design-notes.md` (five *why*s), and `docs/state.md`
(LB's RULINGS OWED, FOUND AT LB, THE HEROES' RESOLVE with the same sentence, the look-list's row and TO WATCH IN PLAY's). The
sentence both state, held by `check_lb` §7 off the constants: *Resolve fills by 25 when a body of the warband falls, by 25 when one is Broken and by 10 for a Perfect press, and holds 150; Stand Together cuts the damage every hero takes from blows by 25% for 3 turns, for 40 Resolve; Press On brings every hero's next turn 50% of a basic swing sooner, for 30; Rise Again stands a fallen hero up at 40% of its maximum health, once a fight, for 90.*

**The gate**: `check_lb`, 62 checks in eight sections (`run_battery.sh` and its `baselines.json` row; `check_parse`
286 → 287).

## §2 — THE SIM, A CODE TEST

The designer's word (KA): the sim tests the code and decides no figure. `tools/sim_lb.sh` in LB's work folder, on `lanes/sk`, a
clone of the candidate, the battle log on (`DOD_SIM_DEBUG=1`), the prediction written first (`logs/sim.predict`):
- **A run sim** (3 runs, the default four, rung 1): 3 of 3 completed, no script error; the bot called **Stand Together 4, Press On 75, Rise Again 0** — no hero fell.
- **A second arm**, meant for the hardest rung: `DOD_SIM_DIFFICULTY=3` is not a rung's name, so it ran at rung 1 again — no
  error; Stand Together 10, Press On 67, Rise Again 0 (no hero fell).
- **A third arm** at Ruin with no talents (`DOD_SIM_DIFFICULTY=ruin DOD_SIM_TIERS=0`, 3 runs): every run wiped, no error; Stand
  Together 5, Press On 0, **Rise Again 2** — the risen Berserker acted seven log lines later. Press On never fires there: it wants a full pool (150), and none stood full at a hero's turn — every run wiped early, and
  Stand Together spent the pool first (the fresh reader's count off the log: a fight's pool peaks near 110–135). The policy's
  wait for Rise Again holds only below its price of 90, so it is not what held Press On back.
- **A standalone sim** (20 fights): no error, and no Resolve line at all — the bot calls only in a run sim (DV42).

No figure is read off these: a call count describes the bot's policy, not the move's worth.

## §3 — WHAT ELSE MOVED

- **Gates repaired to intent** (the gate census, `report/briefs/census_reply.md`, read at source before the repairs): `check_js`
  §2 and `check_jp` §3 set `stand_together` aside as a status authored since; `check_kf` §1's census (`docs/reports/KF-cuts.tsv`)
  classes it a buff; `check_di` §1's `_apply_status(` population 231 → 232; `check_dr` §2's `.revive(` callers 3 → 4, with what
  that means (FOUND AT LB). Each carries its reason beside it, and each has a HEAD arm (§4).
- **A gate extended**: `check_ih` §6's walk holds the Resolve strip at its cap beside the Malice strip, its floor 4 (IH §0: a new
  strip joins the walk; the blocks' reader's M3). A control moved the strip over the forfeit line and the walk caught it; HEAD's
  `check_ih` beside the same move stayed green (§4).
- **The bot's census** (`docs/reports/IU-bot-divergence.tsv`): DV42, a POLICY with its reason.
- **The state** (`docs/state.md`): LB's RULINGS OWED at the queue's top, the core's row passing to it and LA's taking an ordinary
  row; FOUND AT LB; THE HEROES' RESOLVE after THE WARBAND's HEXES; the look-list's and TO WATCH IN PLAY's rows; the sim's figures
  population row, KQ's note and the WHERE's SIM line naming Resolve; and four sentences Resolve made false, which the blocks'
  reader found — THE WARBAND's SPENDS's RAISE (*the two hero revivals*, now three), FOUND AT JK's two items on a raised body,
  FOUND AT FW's tick kill (the death door sees it). **The room**: KP's, KO's and KN's RULINGS OWED, every reading
  in each taken, archived whole (3,255 B) to `DoD-archive/state-archive.md` under *ARCHIVED AT LB*. The state closes 1.27 KiB
  under its 520 KiB: LB writes more than one archive cut buys, and took no more.
- **`CLAUDE.md`**: two edits, one line and two lines made three. IH §0's walk names the Resolve strip, and the REVIVAL bullet counts `BattleUnit.revive()`'s four
  callers — it said two, though the warband's Raise had made three at JK; `check_dr` §2 counts four. No rule moved.
- **`pin-manifest.json`**: rebuilt by the tree's own tool (`build_pin_manifest.py`), 2,570 → 2,575 pins. The readers' diff left it
  out (`tools/readcopy_lb.sh` excludes it), so this line is the fresh reader's LOW 6.

## §4 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step with its time (`PROGRESS.md`
in LB's work folder and the files' own times; where they part, both are given) — the steps that ran beside one another or more than
once (the readers, the chain, the controls, the sim, the literal sweeps, the pre-runs) are dated, not ordered. **Two steps ran out
of the floor's order, said here first**: the first lane edit (17:24:58, a compile check of the game edits on a scratch build) came
before the gate census's reply (17:38:56) and before any blocks' reader; the census still came before every gate repair, and the
blocks' reader, missed at the open and found missing at 17:48:47, ran late, reading the edits already written as the plan.
- **The design pass**, in conversation after LA landed: the state's queue read, THE LADDER put as three questions and set aside by
  the designer for *lets think of a new system*; four new systems put, Party Resolve taken, six more answers, each the recommended
  option. `RECORD_LB.md` (17:11:50) holds every answer verbatim with its question.
- **The push check**: `origin/class-merge` at `cc47beb`, local HEAD, no tracked change, at 17:12:07 (`push_open.txt`); and again
  before the landing: after the run of record and its read-back, the same: `cc47beb` local, on `origin/class-merge` and by `ls-remote`, no tracked change, at 22:00:50 (`push_close.txt`).
- **The readings at the open** (17:12:07): the player's 90 files by md5; 624 user-data folders; the boot time. The player's folder
  is read only for those md5s and that count: nothing written or launched there.
- **The routing of record before any edit** (`docs/reports/LB-routing.md`): the subjects (`report/subjects.md`, 17:19:26 in
  `PROGRESS.md`; the file's own time is 18:33:57, after the new text's reader's L3 struck *check_ki* from S4 — its earlier copy,
  `subjects.md.pre-ntr`, keeps the first), `route.py` on HEAD's state, the cut (`route/route_cut.md`, 17:19:26).
- **The premises at source** (`report/premises.md`, P1–P13, 17:18:41) and the plan (`report/plan.md`, 17:19:00).
- **The gate census** (an agent, launched about 17:20; `report/briefs/census_reply.md`, 17:38:56, saved on arrival): every gate a
  new status, a fourth `.revive(` caller and the bot's new call would move, each WILL RED item read at source before its repair.
- **The blocks' reader, late** (briefed 17:48:40 on a frozen read copy of b1's documents, code and data; its reply 18:06:49, saved
  on arrival): **1 HIGH, 9 MEDIUM, 10 LOW**, all twenty tested at source and holding. H1 (THE WARBAND's SPENDS's *two hero
  revivals*), M1 (the glossary's *fallen*), M2 (master §10's layout), M3 (`check_ih` §6's walk, IH §0's standing rule), M4 and M9
  (Sanctity and a killing Break, named in readings 8 and 5), M5 (the turn bar's preview), M6 (the item picker), M7 (the look-list's
  *one look*), M8 (`CLAUDE.md`'s *two* callers), and L2, L4–L7, L10 were taken into the edits; L1 (master's Bomb row, held by four
  gates and loose before LB), L3 (a sims-only readout term) and L8 (true as written) were left; L9 was already mended.
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_lb.py`, `docs_lb.py`, `gates_lb.py`,
  `state_lb.py`, `fill_lb.py`, `where_lb.md`, `rulings_lb.md`, `next_lb.md`, `found_lb.md`, `resolve_lb.md`; `check_lb.src`
  converted to `check_lb.gd`; the routing's `tools/routing_lb.py`; each kept as it stood before a fold — `.pre-ctl`, `.pre-blk`,
  `.pre-ntr`, `.pre-close`, `.pre-pos`, `.pre-fresh`), every anchor asserted once, the tree built fresh from a clean clone each time (`tools/build_lb.sh`,
  each build's prediction first but build 2's, a re-build after typing two values): 17:24:58 (build 1, the game alone: two `:=` on an untyped hero could not infer) and 17:25:26;
  17:45:35 (the documents, the gates and the state); about 17:50 (build 4, `logs/build4.predict` 17:50:01); 18:00:04 (check_lb's
  companion and its settle pin); 18:04:01 (§4's measured fit); 18:15:19 (the blocks' reader's fold — the routing stopped once on
  four touches it had no reason for, a reason written and the routing re-run by hand); 18:40:08 (the new text's reader's and the
  close-read's folds, the routing's two last sections filled); 18:47:56 (FOUND AT LB's fourth item, from the positional readers); 19:08:18 (build 10, the fresh reader's LOW 10: `check_dr` §2's printed record names the heroes' three ways back that are no ability — the Revive Potion, Rise Again and the `revive_pct` map event — where it named two; `logs/build10.predict` first, every file but `check_dr.gd` byte for byte build 9's); the landing behind the hash guard.
- **A new gate**: `check_lb`, 62 checks in eight sections; `run_battery.sh` and `baselines.json` (its row; `check_parse` 286 →
  287) carry it. Its standalone runs: 55 / 4 at 17:35:31 (two Press On arms written in the wrong units, §7 with no documents yet,
  as predicted); 55 / 0 at 17:46:01; 57 / 0 at 18:00:18; 58 / 0 at 18:04:05; 60 / 0 at 18:15:37 (its run's GATES DONE 18:16:25); 62 / 0 at 18:40:16 (18:42:15). **A gate
  extended**: `check_ih` §6 (106 / 0 at 18:15:48 and 18:41:35, *resolve strip* 8 configurations beside *malice strip* 8).
- **The literal sweep** (`tools/litsweep.py`): HEAD → build 4 (`logs/litsweep_b4.tsv`, written 17:57:35, logged 18:01, judged 18:05): MOVED 1,161, GAINED
  722, **LOST 5** — five names the archived KN's to KP's blocks held (`_intent_hover_text`, `add_status`, `_overrun_holds`,
  `_overrun_kind`, `laid_turns`), every holder reading them as a call or off a script, none off the state; HEAD → build 7
  (`logs/litsweep_b7.tsv`, 18:22:33, 20 files): MOVED 1,230, GAINED 1,019, the same five LOST; the 378 rows new beside build 4's
  read — 231 in `LB-routing.md` (new to the sweep), 42 `check_lb`'s own, the rest the mends' — none absence-shaped in a holder that
  reads the file.
- **The controls** (`tools/ctl_lb.py`, each arm on its own clone, its FAIL lines read against the words it names; each run's prediction first but the 18:00:42 re-run's, whose arms carried their wants): L1–L25 at 17:54:36, **22 bit and 3 did not** — L11 (the settle's call site unheld: the gate drove
  `_resolve_press_settle` by hand), L13 (its want mis-aimed: the gate sets the flag itself), L16 (no companion on the board, so *a companion is not refused a call* had nobody to ask); the gate mended (§5's line, §3's companion), L11's want moved to §5's new line and L13's re-aimed, and the three re-run at 18:00:42,
  each bit. The HEAD arms (a repaired gate's HEAD copy against LB's code) H1–H5 bit at 18:01:02–18:01:37 (H6's log 18:01:45) (`check_js`, `check_jp`,
  `check_di`, `check_dr`, `check_kf`'s census); **H6 did not bite** — HEAD's bot census, with no DV42, beside LB's code leaves
  `check_iu` §4b green: FOUND AT LB's third item. L26–L28 and L28H at 18:17:51: the item picker, the turn bar's preview, the Resolve
  strip moved over the forfeit line (`check_ih` §6 red), and HEAD's `check_ih` beside the same move green (106 / 0) — the walk LB
  extended is what holds it. L29 and L30 (the summon picker, the master's roster row) and every arm again on the final build:
  `logs/ctl4.out`, every arm on build 9 (launched 18:47:56, done 18:51:42; `logs/ctl4.predict` first): L1–L30 each BIT on its own FAIL words (L21 reads 56 checks, §6's last six never reached with the strip gone, as at 17:54:36's 49 of 55), L28H 106 / 0, H1–H5 BIT (H4's line prints no count because `check_dr` prints *87 checks, 1 failures*; its log holds the want), H6 DID NOT BITE as at 18:01:45. Every line of the prediction held; no throws.
- **The sim, a code test** (`tools/sim_lb.sh`, launched 17:47:42; `logs/sim.predict` first): §2's four arms, no script error in
  any.
- **The new text's reader** (on `lanes/read1`, build 7 frozen at 18:16:49, launched 18:17; its reply 18:32:38): **0 HIGH, 1 MEDIUM,
  7 LOW**, each tested at source and holding — M1 (DV42's bot path), L1, L3–L6 taken (the index row's *readings*, *check_ki*, the
  master's roster row held by `check_lb` §7, *of its maximum health*, the summon picker); L2 the close-read's fill; L7 (the dark
  button's one reason) left as worded.
- **The close-read** (the same tree; its reply 18:37:32): **0 HIGH, 1 MEDIUM, 5 LOW**; every figure of the WHERE and the index's
  (187 entries, 0 stale) holds; M1 (the population row *the bot's divergences* given DV42) and L1–L5 taken. **Its archive census**:
  eight closed matters, 12,133 B, none held by a gate, a census table or a pin — KS's, KU's, KV's and KW's RULINGS OWED and THE
  CLASS MERGE at Medium (10,180 B), three FOUND items at Low (1,953 B). LB takes none of them (WHAT THE NEXT DECISION RECORD OWES).
- **The positional re-run** (`tools/pos_*.py`): all 489 reads on build 7 (`route/pos7/`, 18:23:49) — 140 cleared mechanically, 349
  to two readers. Reader B (166 reads; 18:42:19): **STANDS 45, LINE-SHIFT 84, IN-PLACE 37, OFF-SUBJECT 0, UNPORTED 0**. Reader A
  (183 reads): **STANDS 105, LINE-SHIFT 62, IN-PLACE 14, OFF-SUBJECT 2, UNPORTED 0** (18:45:48) — both OFF-SUBJECT rows an overrun HEAD already had, now holding LB's lines, no result moved: `check_ft` §4 and `check_hy` §6 read a function to the next `func`, so `_break_impact` now carries the Resolve block's declarations and `sanctity_turn_bonus` `var broke_cb` (FOUND AT LB's fourth item). Its soft spots: `check_gw` §2 at 96 of its ceiling 96 (`check_lb` adds none); the runtime log reads, which hold because a Resolve line comes only from a call — a pressed button, or the bot in a run sim. Build 7 → 8 (`route/pos8/`, 18:43:34): 484 of 489 cleared by window, hunk, sequence and line, five
  settled by hand (`delta_settled.tsv`: four runtime drives STAND, `test_batch_br` §1's hit-loop slice a LINE-SHIFT). Soft spots
  the readers named: `test_batch_ce` §4's 700-character window (26 to spare); `check_in` §1e's and `check_ip` §2's drink windows,
  which end just before the bot's Resolve call; `test_batch_cp` §2's first *else:* after the Anvil.
- **The scout pre-run** (`tools/subset_lb.sh`, 181 targets — LA's 180 and `check_lb` — on three clones of build 7;
  `logs/PREDICT_P1a.md` first): 181 targets, 18:24 to 18:46:52 — no parse error and no script error in any log; every tally on its `baselines.json` row but two, both build 7's and both answered on build 8: `check_iu` 185 / 1 (§8, the routing's third list, then unfilled; 185 / 0 on build 8 at 18:42:15) and `check_lb`'s 60 checks (62 on build 8); `check_gj` 70 / 1, the carried red, word for word on its row (*the card says +166 gold and the purse moved 186*); 26 targets print their own verdict lines, each read: 0 failures, three report-only. **Its prediction missed the carried red**: it named only `check_iu` §8, its figures not read off LA's run.
- **The fresh reader**: on `lanes/read2` (build 9, frozen 18:48:18; `report/briefs/fresh.run.md`, launched 18:48:46 before the run of record; its reply 19:05:27, saved `.arrived`): **HIGH 0 / MEDIUM 2 / LOW 13**, each tested at source and holding. Taken: MEDIUM 1 (§2's Ruin arm: Press On never fired because no full pool stood at a hero's turn, not the policy's wait, which holds only below Rise Again's 90); MEDIUM 2 (P12: the bot drinks the player's potion on a path of its own, DV14, not through the player's door); LOWs 1–9 and 11–13 in this report's words (`tools/mend_fresh_lb.py`, `.pre-fresh` copies kept: the sims' words, the times of §4, the copies, the pin manifest, the bot's one figure of LB's own, the margin, the controls' wants, *Press on*, the figures answer whole, CLAUDE.md's edits); LOW 10 in the tree — `check_dr` §2's printed record named two ways back that are no ability, and LB's Rise Again is a third — mended at build 10 (19:08:18). Recon 1 had started on build 9 at 18:56:03; it was stopped at 19:06:27 after 27 targets, every one green (`logs/r1_b9_stopped.out`), and run again on build 10 after `check_dr` and the gates that read gate sources (g7, 19:10:10, all at their rows), the literal sweep 9 → 10 (two gained, `check_dr`'s own print) and the positional delta 7 → 10 (489 reads, 484 cleared, the same five as build 8's settled: `battle.gd` is build 8's byte for byte).
- **Recon 1, the run of record, the read-back and the listing**: **recon 1** (`logs/PREDICT_R1.md` first; `lanes/r1`, a clone of build 10 named *Dawn of Decay IA probe6*; `logs/r1.out`,
  19:11:12 → 20:35:26, 84 minutes; a first launch on build 9 at 18:56:03, stopped at 19:06:27 for the fresh reader's tree mend,
  27 targets all green, `logs/r1_b9_stopped.out`): every count at its row — 207 read against `baselines.json` by
  `tools/rows_lb.py`, none off, and `check_de`, which has none — and no SCRIPT ERROR or Parse Error in any of its 211 logs. The
  carried reds word for word: `check_gj` 70 / 1 (*the card says +166 gold and the purse moved 186*) and `check_cm_live` 13 / 5, in
  its band. LB's own at the prediction: `check_lb` 62, `check_parse` 287, `check_ih` 106, `check_dr` 87, `check_js` 81, `check_jp`
  33, `check_di` 44, `check_kf` 60, `check_iu` 185, all / 0; the run-sim gates `check_ip` 48, `check_iv` 119, `check_iy` 133; the
  seeded roads at their counts (`check_gp` 465, `check_go` 369, `check_fh` 168, `check_gf` 104, `check_gv` 1,072, `check_ct_map`
  83); the bands `test_batch_an` 6,018, `test_batch_bk` 131, `check_hk` 170; the harness 22 / 382 / 8; `check_jt` 4 / 0;
  **`check_de` 861 / 0 / 0** over its 210 targets. Every line of the prediction held; **the run of record** (`logs/PREDICT_RUN.md` 20:36:06, written after recon 1 was read and before the freeze; the freeze
  20:36:06, `lanes/b1.md5`, 1,160 files — build 10, equal line for line to `scratch/b10_pre.md5` but the clone's `.git/index`,
  whose stat cache the positional tools' git reads refreshed; `logs/run.out`, `logs/runout/`): the whole battery on the frozen
  tree, nothing loaded beside it, 20:36:11 to 22:00:19, exit 0. **Every line of its prediction held**: every count at its row
  (`tools/rows_lb.py`, 207 counts and `check_de`), each equal to recon 1's but `test_batch_an` 6,017 and `test_batch_bk` 130, each
  in its band; `check_lb` 62 / 0, `check_parse` 287, `check_ih` 106, `check_dr` 87, `check_iu` 185; the seeded roads at recon 1's
  counts; the harness 22 / 382 / 8; `check_jt` 4 / 0; no SCRIPT ERROR or Parse Error in any of its 211 logs; the two carried reds
  word for word (`check_cm_live` 13 / 5; `check_gj` 70 / 1, *the card says +166 gold and the purse moved 186*); **`check_de` 861
  checks / 0 failures / 0 notices**; **the read-back** (`tools/readback_lb.sh` 22:00:41, the open's one command through
  `tools/readings_lb.sh`): the tree at its 1,160 frozen md5s, 0 differing; the player's 90 files by md5, 0 differing; user-data
  folders 624 → 624; the boot time the same; **the listing** (`tools/listing_lb.sh`, the gates that list `docs/reports` or read
  the newest report, on a clone of the frozen tree with this report in; the prediction `logs/lst.pred` first; `logs/lst`,
  `logs/lst.out`): LA's twenty-one with `check_lb` added, each green at its run-of-record count; `check_jt` lists 212 reports, CW
  to LB, the newest ending on its closing block.

## FOUND AT LB

- **NO SIM FIGURE ON RECORD MET THE HEROES' RESOLVE**: every recorded figure was taken with no pool to fill or spend, and none
  was re-taken; the sim tests the code (`docs/reports/LB.md` §2). A figure read off a run sim since LB reads a bot that spends
  the pool by its policy (DV42).
- **A THIRD WAY BACK FOR A FALLEN HERO, BESIDE RESURRECTION AND THE REVIVE POTION**: Rise Again is the fourth `.revive(` caller
  (`check_dr` §2, moved to four with its reason), a move of the pool any hero calls; among the heroes' abilities Resurrection
  still stands alone. The Cleric's draft and the Revive Potion's worth are the designer's to read in play.
- **NO GATE HOLDS THE BOT's DIVERGENCE CENSUS COMPLETE**: LB's control H6 put HEAD's census (`docs/reports/IU-bot-divergence.tsv`,
  no DV42) back beside LB's code, and `check_iu` stayed green on §4b: the gates read each row's sort and its reason, never that a
  choice the bot makes in the code has a row. DV42 stands because LB wrote it. A gate that walks the bot's policy functions against
  the census's rows would hold it.
- **TWO GATES READ A FUNCTION TO THE NEXT `func`, AND LB's DECLARATIONS NOW SIT IN TWO SUCH WINDOWS** (the positional reader's
  two OFF-SUBJECT rows): `check_ft` §4 and `check_hy` §6 slice a function from its header to the next top-level `func`, so the
  members declared after it read as its body — at HEAD already. Since LB `_break_impact`, `battle.gd`'s last function at HEAD,
  carries the Resolve block's constants and vars, and `unit.gd`'s `sanctity_turn_bonus` carries `var broke_cb`. No result moves:
  no needle of either stands in those lines. A member's initializer naming one would be read as the function's.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); TWELVE OF LB's OWN READINGS, TAKEN

**None blocks anything** (`CLAUDE.md`'s *DO NOT ASK*): each reading is built, recorded in `docs/state.md`'s LB's RULINGS OWED with
the same numbers, and the designer's to reverse. **No figure of the game was chosen**: every one is the designer's; the bot's *half its health* is LB's policy (reading 13).

2. **RISE AGAIN, NOT *SECOND WIND***: the designer's name for the third move is the Holy's card, and two things under one name
   are what the roster sweep stops. **Else**: another name, or the card renamed.
3. **THE POOL IS CALLED RESOLVE** beside the Devout's card Sacred Resolve; no gate or door reads the word, so nothing collides
   but the ear. **Else**: another name for the pool.
4. **A KILL IS ANY BODY OF THE WARBAND FALLING**, whoever dealt it — a companion's blow, a tick, a Forsaken body, which fills no
   Malice — read where Malice's kill term is; a hero falling fills nothing. **Else**: a hero's own blow only.
5. **A BREAK FILLS ONCE, WHEN THE METER FILLS**, a body of the warband's alone; a Broken body struck again fills nothing, and a
   blow that Breaks and kills pays both, a Break's and a kill's. **Else**: a hero's Break too, or a killing Break a kill alone.
6. **A PERFECT PRESS IS A CAST GRADED PERFECT OR A PERFECT BRACE**, the bar's or the bot's roll; a Sharpshooter's chain fills
   once, by its first press, which sets its grade; a cast with no bar resolves at Good and fills nothing. **Else**: every press
   of a chain.
7. **ONE CALL A TURN, BEFORE THE ACTION, FROM THE ACTION BAR's RESOLVE BUTTON**, as an item is used; a move the pool cannot pay,
   or one that would change nothing, is greyed with its reason. **Else**: a call after the action, or one call a round.
8. **STAND TOGETHER CUTS BLOWS, NOT TICKS**, on every standing hero, its turns through the status door (a Fleeting fight's cut
   counts, and a caller's Sanctity lengthens it as any status the caller lays); greyed while every standing hero holds it as long
   as a call would lay it, read without the caller's Sanctity. **Else**: every source of damage.
9. **PRESS ON PULLS EACH HERO BY HALF ITS OWN BASIC SWING, NEVER EARLIER THAN NOW**, and the caller's pull is paid once its
   action has set its next turn. **Else**: one flat figure on the timeline for every hero.
10. **RISE AGAIN's HERO ACTS A BASIC SWING AFTER THE CALLER**, the Revive Potion's line; with two down the player picks and the
   bot stands up the first in the order. **Else**: at the back of the turn order.
11. **THE MOVES REACH THE FOUR HEROES, NEVER A COMPANION**: a companion has no turn of its own, and the words say hero. **Else**:
   the companions cut, pulled and stood up too.
12. **THE BAR STANDS ABOVE THE HEROES' PLATES**, at the left under the turn bar, the warband's Malice its mirror on the right.
   **Else**: beside the action bar.
13. **THE BOT CALLS IN A RUN SIM ONLY**, after its potion, by a policy (DV42): Rise Again while a hero is down (and nothing else until the pool pays it), Stand Together
   while none holds it and one is below half its health, Press On at a full pool. **Else**: in every sim, or another policy.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** LB added `check_lb`; nothing it runs has passed ten batches. **What found LB's findings, by step**: the premises at source found no
callback reporting a Break (P4: `broke_cb` added beside `died_cb`) and a Perfect press decided at two sites, a cast's grade and a
brace's (P5); the gate census found `check_js` §2, `check_jp` §3, `check_kf` §1, `check_di` §1 and `check_dr` §2 holding what
Resolve moves; `check_parse` on the first build found two `:=` on an untyped value; `check_lb`'s first run found two Press On arms
written in the wrong units; the sim found `DOD_SIM_DIFFICULTY=3` no rung's name, and the bot meeting all three moves; the controls
found L11's settle unheld at its call site and L13's want mis-aimed, and H6 that no gate holds the bot's census complete (FOUND AT
LB); the second gate run found the routing record not yet in the tree (`check_iu` §8) and a gate named in the subjects that does not
exist; the blocks' reader, run late, found the third hero revival unnamed, the glossary's *fallen*, master §10's layout, the strip
outside `check_ih`'s walk, Sanctity in ruling 8, the turn bar's preview, the item picker, the look-list's *One look*, CLAUDE.md's
revival callers and a killing Break; the routing's upkeep found four touched blocks with no reason; the new text's reader found the
bot's path with a hero down, the summon picker, the master's Stand Together row unheld and *of its maximum health*; the close-read
found the bot's population row, the supersessions and ruling 13, and eight closed matters for LC's room; the literal sweeps found
five literals gone with the archived blocks, none read from the file that lost it; the positional readers found nothing off its
subject from LB, two overruns HEAD already had, and the reads that hold today and would break on a small move; the scout pre-run
found the two carried reds my prediction left out; the fresh reader found the Ruin arm's reason for no Press On wrong, the bot's potion said to pass the player's door, and thirteen LOWs — one in the tree, `check_dr`'s printed record, which stopped recon 1 on build 9 and moved it to build 10; the literal sweep 9 → 10 and the positional delta 7 → 10 found nothing a gate reads moved; recon 1 found nothing new; the run of record, the read-back and the listing held every line of their predictions.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LB ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): game code, a new gate, every step (§4) — the blocks' reader late, after the first lane edit.
2. **What was decided, and what is out of scope** — Resolve, the heroes' pool, built as the designer's seven answers on the
   designer's *Yes, next system* and *lets think of a new system*. **Out of scope at LB**: every figure, which stays the designer's
   and provisional; the companions; THE LADDER, which stays ruled C or C+D, unbuilt. **Still open, the designer's**: KJ's
   RULINGS OWED items 1–8; the readings KK to LB; KI's item 1; the look-list rows left NOT YET. **Parked by the deferral**: KQ's
   three questions, KP's two (FOUND AT KP), the Edict's wait, GU's two prices, and the balance items KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_LB.md`); the design pass's questions and their
   options; every fact about the code as a file and a function (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of LB's own stands open; its twelve readings are taken and stay the
   designer's to confirm (NEEDS A RULING). **The next core system is the designer's**: THE LADDER's C (or C+D) stands ruled
   elsewhere, and three systems the design pass put stand unpicked (Front and back line, The Spreading Decay, Hero team-ups).
5. **The room comes first at LC** — the state closes 1.27 KiB under its 520 KiB. The close-read's census (`report/close_read.md`
   in LB's work folder) lists eight closed matters, 12,133 B, none held by a gate, a census table or a pin: KS's, KU's, KV's and
   KW's RULINGS OWED (8,022 B with the WHERE's pointer) and THE CLASS MERGE (2,158 B with SANCTITY's) at Medium; three FOUND items
   at Low (1,953 B). Each is to be read again on LC's tree before it moves.
