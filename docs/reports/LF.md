# Batch LF — The Battery Fixes

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after the four audits of 5 and 6 December (LE's every ability and rune,
`docs/reports/LE.md`; the statuses, enemies and bosses; the talents, relics, items and events; the battery's health), the
designer asked *"after finishing these audits, give me recommendations to improve each"*. The answer put five battery fixes first
(*Fix the Bell line on the victory card*; *Fix `check_cm_live` so it stops failing at random on a coin flip*; *Remove the "close
enough" ranges from five tests*; *Run the slow tests at fast speed*; *Don't run the full 84-minute battery twice when nothing
changed between the runs*), with the table row *Don't run the full battery twice when nothing changed* marked *Yes* in the assistant's table *Your calls (I'll go
with my pick unless you say otherwise)*, not by the designer. Asked
*"Start the battery fixes as the next batch?"*, the designer answered **"Yes, start it"** (one of two buttons; the other, *Next system instead*) (`RECORD_LF.md` in LF's work folder,
verbatim). **No question was put back**: `CLAUDE.md`'s *DO NOT ASK*, and balance parked by the designer's word (1 December, after KQ). LF reads
the answer as the battery audit's rulings 1, 4 and 5, each taken at its recommended option, and its plain fixes; the audit's
other rulings were not put and stay open (§9). LF declares **Lane A**: game code, gates repaired, the runner changed, a floor
rule amended, a new gate.

**THE VERDICT: DONE — THE BATTERY FIXES BUILT. THE VICTORY CARD NOW COUNTS THE TOLLKEEPER's BELL, SO `check_gj` IS GREEN;
`check_cm_live` IS REPAIRED TO WHAT IT WAS FOR AND GREEN; THE FOUR BANDED COUNTS ARE ONE FIGURE EACH AND NO FAILURE IS ALLOWED OR CARRIED;
`check_fx` §4(b) RUNS AT GAME SPEED 50; THE WATCHDOG POLLS FIVE TIMES A SECOND AGAINST THE SHELL's CLOCK; AND IN LANE A A
RECON ON THE FROZEN TREE THAT LANDS, HOLDING EVERY LINE, IS THE RUN OF RECORD — ONE WHOLE RUN, NOT TWO. LF RAN THAT WAY ITSELF: the run of record held every line, `check_de` 873 / 0 over 213 targets**
- **The Bell** (§1): its coin was always paid; the card and the run's summary now say so. Nothing a player meets costs or pays
  more.
- **`check_cm_live`** (§2): it measured two bot rolls and called it the bar. It now drives the bar as the brace calls it and
  classifies every attack by the brace's own log line: 18 checks, 0 failures.
- **The rows** (§3): `test_batch_an`, `test_batch_bk`, `check_hk` and `check_iu` each read one figure; `test_rune_battle`,
  `check_gj` and `check_cm_live` carry no failure. A red in any of them now reds the run.
- **The run's time** (§4, §5, §6): `check_fx` from 366 s to 14 s on LF's build; the poll no longer rounds
  every target up to two seconds; and the second whole run of one tree is gone.
- **The room**: the state closes 10.17 KiB under its 520 KiB, LC's and LB's settled RULINGS OWED archived (§8).
- **What it does not do**: no balance figure moved; the battery audit's rulings 2, 3, 6, 7 and 8 and the three other audits'
  findings stand open, each the designer's (§9, NEEDS A RULING).

## IN PLAIN WORDS

- **The Bell.** The Tollkeeper's Bell gives 20 gold after every won fight. It always did, but the victory card left it out of the
  number it showed, and the end-of-run summary did not count it as gold earned. Both now count it.
- **A test that was wrong on purpose.** `check_cm_live` was meant to check the Warden's defensive bar, but in an automatic test
  nobody can press the bar, so it never opened and the test failed four or five times every run. It now opens the bar itself
  (the way another test, `check_fh`, already did) and tells a braced attack from an unbraced one by the game's own message.
- **Counts that could wobble.** Four tests had a "close enough" range for how many checks they run, because two walk random maps
  and two read whichever lane or user folder ran them, and a fifth was allowed one failure. Each now runs the same number of checks every time and is allowed none, so a
  missing check shows.
- **Faster runs.** One slow test now plays its fights at fifty times speed (about six minutes down to seconds), the test runner
  checks five times a second instead of every two seconds, and a batch runs the full battery once instead of twice when nothing
  changed between the two runs.

## THE RECORD's FACTS, CHECKED AT SOURCE

Every premise was read in HEAD's code (`697e079`) before the first lane edit (`report/premises.md` in LF's work folder):
- **E1–E6, the Bell**: `_check_end` pays `v_gold` (`Run.relic_add("victory_gold")`) beside `gold_gain = Run.award_gold(...)`,
  and both cards print `gold_gain` alone — the fight card's `"+%d gold. The heroes recover %d%%.%s"` and the boss card's
  `"+%d gold."` through `_resolve_boss`. Of a victory's gold, `award_gold` alone booked `gold_earned`. Routing the Bell through `award_gold` would
  multiply it by `gold_find_mult` (the Tithing Scales', the King's Ledger's), a balance change, so the coin joins the figure after. `run_sim.gd`'s Bell
  prints no card and books its own sum: untouched. `check_gj` §4's red was exactly the Bell's 20 (LD: card +175, purse +195).
- **F1–F5, `check_cm_live`**: under every gate `_nobody_can_press()` is true, so `_defensive_brace` braces on
  `randf() < DEF_BOT_PERFECT` (0.20) and logs `→ Braced` once per braced attack; the bar never opens through an attack. The
  Break half carries no roll (the grade's multiplier, a zeroed crit and parry); the damage half carries the strike's variance roll.
- **G1–G5, the counts**: each band is a loop of one `ok()` per item over something unseeded or lane-dependent; `check_iu` §8's was a branch, 2
  checks on Lane B and 18 on A and C. `check_hk`'s
  spread on one tree is §8's (the lane's user folder: KZ 168 and 170 on the same walk); §5's loop moves with content, not with
  the dice (the plan's *follows the dice*, corrected). `check_iu` §8 ran 2 checks on Lane B and 18 on A and C. Nothing reads
  `test_rune_battle`'s `flake` key.
- **B1, D1–D2, A1–A2**: `check_fx` §4(b) waits on timers at game speed 1 (the audit's P1: 366 s → 15 s, 496 / 0); the watchdog
  counts turns of a `sleep 2` loop; every target's time at LD sat under its bound by at least 1.7×, so a bound read in seconds
  fires nothing early; the floor bullet and the recon rule's parenthesis stand where the plan said, and no gate reads
  `JT-floor.tsv` (the census).

## §1 — THE BELL ON THE VICTORY CARD

**`scripts/battle.gd`, `_check_end`**: after the Bell pays, `gold_gain += v_gold` and `Run.tally_add("gold_earned", v_gold)`.
Both victory cards print `gold_gain`, so an ordinary fight's card and a boss's card say the gold that arrived, and the run's
summary (*Gold: N earned in fights, bargains and sales*) counts it. The Bell is not routed through `award_gold`: the Tithing
Scales and the King's Ledger multiply the fight's own gold, as before, and not the Bell's 20 (NEEDS A RULING, item 4).

**Held by**: `check_gj` §4 (the end boss's card, its seeded run holding the Bell) at 70 / 0, its row's `fails [1, 1]`
→ `[0, 0]`; and `check_lf` §1, which wins an ordinary fight holding the Bell and reads the card's `+N gold`, the purse and the
tally: *the card said +74 gold; the purse moved 74; the tally booked 74 earned; the Bell pays 20*. **FOUND AT GN's item closes** (archived word for word in the state archive's LF cut, with the two
bullets of THE REST).

## §2 — `check_cm_live`, REPAIRED TO INTENT

**What it was**: thirteen checks, four to five red on every run since IE. Its bar never opened, so *the bar
appeared* and *its top line names the incoming blow* were red forever; *the brace lands near x0.85* and *its Break half near
x0.75* compared two bot rolls; *a Perfect brace takes less than no brace* passed or failed on the dice (IE); and *no bar for
another hero* and *Sloppy and Good take the same blow* passed with nothing to read.

**What it is** (the battery audit's ruling 4 (a), taken on LF's reading of the designer's *Yes, start it*), 18 checks, every arm asking
a real question:
- **The bar, driven as the brace calls it**: `_run_skill_check(false, "defensive", {})`, as `check_fh` §7 drives it — it
  appears, its top line says INCOMING, it carries no Cancel, and a centred press grades Perfect. Beside it, an arm that
  `_nobody_can_press()` is true under the gate, so the measurement below is read as what it is: the bot's path.
- **Every attack classified by the brace's own log line**: 160 attacks on the Warden, each counted as braced or not by
  the `→ Braced` line `_defensive_brace` writes, read off the battle log before and after; a floor of 10 of each kind,
  so neither half is empty (read: 32 braced, 128 not; 0 of 40 on the other hero).
- **The Break half, exact**: every unbraced Break one figure, every braced Break `round(unbraced × DEF_PERFECT_BD)` —
  unbraced 20 every time, braced 15 every time (`round(20 × 0.75)`).
- **The damage half, a mean**: braced below unbraced, the ratio within 0.06 of `DEF_PERFECT_DMG` (the strike's variance roll
  stands, so the audit's *exactly* holds for the Break half only) — braced 22.84 against unbraced 27.20 a blow, ratio 0.840 ± 0.009.
- **No brace for another hero**: forty attacks on a hero without the defensive guard log no `→ Braced`, while the Warden's
  log some.
- **Sloppy and Good**: a 0.99 press and a 0.6 press both grade neither empty nor Perfect, and every assignment to `braced` in
  `_defensive_brace` is the bot's roll or `braced = grade == "perfect"`, exactly — so a press short of Perfect can never cost the
  Warden more, and a clause or a second line that braces on another grade reds it (LF's control C3). The function is read whole: the
  window opens on its header and closes on the first line after it that is neither blank nor indented, its last line the
  brace's own `return braced` (IT §3b).
- **The attacks at game speed 50**, as `check_fx` §4(b) since LF: a blow's arithmetic is read, never a timed screen element,
  so the battle's waits are only waiting; the bar is pressed at speed 1. No `ok()` sits in a sample or frame loop, so the
  count does not follow the bot's draw.
**The rules census follows it**: `docs/reports/IU-rules-census.tsv`'s S1-114 (the ×0.85 / ×0.75 rule) re-read HELD, by the repaired gate, and THE RULES A GATE COULD CHEAPLY HOLD's counts move 184 → 183 and 73 → 72.

## §3 — FOUR COUNTS MADE ONE FIGURE, ONE ALLOWED FAILURE REMOVED, AND NO RED CARRIED

| Row | Was | Now | What moved |
|---|---|---|---|
| `test_batch_an` | checks [6013, 6035] | [5,896, 5,896] | §1's rest walk: one arm a zone over every node of its map, and a floor of as many nodes as slots, summed over the three maps, in place of one arm a node of three unseeded maps |
| `test_batch_bk` | checks [129, 131] | [127, 127] | §1's two convergence loops: one arm a column over every node of it |
| `check_hk` | checks [166, 170] | [131, 131] | §5's load walk one arm over every rune, with a floor; §8 two arms over the player's three files |
| `check_iu` | checks [169, 185] | [186, 186] | §8 reads a routing of record whole on every lane: on A and C the last batch's own (its floor checked to name the routing), on B the newest in `docs/reports/` (its floor checked to exempt it) |
| `test_rune_battle` | fails [0, 1], a `flake` key | fails [0, 0] | the band and the key retired into the row's note (ruling 5 (a)); never red in about 44 batches of whole runs |
| `check_gj` | fails [1, 1] | fails [0, 0] | the Bell on the card (§1) |
| `check_cm_live` | checks 13, fails [4, 5] | [18, 18], fails [0, 0] | §2 |

Every check the bands held still runs: an arm over a loop says which item failed. **Two notes on the rows.** `check_hk`
was touched, and it carried two of the positional census's standing MISSES rows (§1e's two windows, each running on to the
next `func` line), so LF repaired them as the rule asks of a touch: each window now closes where its function does, and both
rows read *REPAIRED AT LF §3* in `docs/reports/IT-positional-census.tsv`. And FOUND AT IX's reading of `check_hk`'s band
was wrong at source: §7's road walk holds eight checks in no loop, so the walk never moved the count — §5's runes and §8's
files did; its item is closed and archived in LF's cut, word for word, its reading corrected. On Lane B, `check_iu` §8 now reads the newest routing of record against the Lane B batch's state and archive, so
a Lane B batch that deletes a block a routing matched (rather than archiving it) reds there: a new duty on Lane B, small,
and named here. Each figure was read on more than one lane name before it was written (`logs/m2/` in LF's work folder): `test_batch_an` 5,896 on four, `test_batch_bk` 127 and `check_hk` 131 on two each. `check_lf` §4 reads the
seven rows, so a band put back or a red carried again says so by name.

## §4 — `check_fx` §4(b) AT GAME SPEED 50

§4(b) drives each talent's fight through `_drive`, which waits on the battle's timers; at game speed 1 that is most of the
gate's time. LF sets `Engine.time_scale = 50` on every frame while §4(b) drives (a Break's hitstop writes 1.0 back, so once is
not enough) and sets it back to 1.0 after. HR §2 was read first: nothing §4(b) asks is a timed screen element. The count is
unmoved at 496; the time 366 s at HEAD's copy, 14 s on LF's (its log in the run of record, 17:43:04–17:43:18, 496 / 0; about 14 s in the measure of build 1 too). **Its negative control**: a
talent's payload broken still reds §4(b) at that speed (LF's control X1, a talent's `dmg_bonus` multiplied by zero in the strike: 496 / 1, the red §4b's own *tn_damage* line). The other twelve gates the audit found waiting on timers
are not touched: each owes its own proof at speed (§9).

## §5 — THE WATCHDOG READS THE CLOCK

`run_battery.sh`'s `run_one` slept two seconds a turn and counted turns, so every target was read up to two seconds late (about
three and a half minutes a run) and its bound was counted in turns of its loop. It now polls every 0.2 s and stops a target when
`SECONDS - start > limit`. The shell's clock counts whole seconds, so the test is *greater than*: with *at least* the first
build's control stopped a 3 s target at 2.84 s, early, and by construction it can stop one up to a second early; with
*greater than* a target is never stopped before its
bound, and at most a second and a poll after it. **No bound moved**: at LD every target sat under its own by at least 1.7×.
**Its control** (`tools/ctl_watchdog.sh` in LF's work folder: the runner's own `run_one`, lifted, driving a stand-in for
Godot that is the waiting process itself): a fast target read at 0.24–0.90 s (HEAD's: 2.05 s), a slow one stopped against
its 3 s bound at 3.29–3.93 s (four readings; never under its bound; HEAD's: 4.07 s), and no process of it left after either runner. `check_lf` §3 holds the poll
under a second and the clock read.

## §6 — ONE WHOLE RUN, NOT TWO

LA to LD each ran a recon on the final build and then the run of record on the same build frozen (their reports call it the acceptance): two whole runs of one tree, the
second finding nothing the first had not (the battery audit's finding 1). **The amendment** (`docs/instrument-rules.md`, a
sub-bullet of the Lane A floor, and a sentence in the recon rule; the battery audit's ruling 1 (a), taken on LF's reading of
the designer's *Yes, start it*, and the designer's to reverse): a recon launched on the frozen tree that lands, hashed before
its launch and alone on the machine, that holds every line IS the pre-run, the run of record; no second whole run of that tree
follows it. Where the recon ran on another tree, or a line did not hold, the pre-run runs as before. `check_lf` §2 reads both
places. **LF ran under it**: the recon on build 6, frozen at 17:12:14 (`lanes/b1.md5`, 1,269 files) and launched at 17:12:17 with nothing Godot beside it and its prediction written first, held every line (`check_de` 873 / 0 over 213 targets; done 18:26:19, 74 minutes), and the read-back found the tree and the player's files unmoved: it is the run of record, and no second whole run followed (§8).

## §7 — THE NEW GATE, `check_lf`

13 checks: §0's guard that the run save is not the player's, and five sections: §1 the Bell on an ordinary fight's card and in the tally, driven live (`check_gj` §4 holds the end
boss's card); §2 the floor's one-run clause, where it lives; §3 the watchdog's poll and clock; §4 the seven rows of §3 above;
§5 the player's three files, unmoved. It writes no file of the player's: its profile and relics go to scratch files, removed at
its end. In the battery after `check_ld`.

## §8 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*, with LF's own amendment, §6), every
step with its time (`PROGRESS.md` in LF's work folder and the files' own times, Pacific; the readers' launches from the
session's own record, converted from UTC). The steps that ran beside one another or more than once (the readers, the controls,
the measures, the literal sweeps, the subset pre-runs) are dated, not ordered. **What ran out of its order or without its
prediction, said first**:
- The measure of build 1 (10:58:53–11:02:47, `logs/b1m/`) had its prediction written in its launch's own second, before the
  first literal sweep (11:04:11): a measure whose figures set the rows, not a recon. **It missed four figures**: `check_lf`
  12 / 0 (read 13 / 2 — one check more than it counted, and §4's two reds, build 1 still carrying HEAD's bands and
  `check_cm_live`'s carried fails); `check_iu` 186 with one red (read 170 / 1: the red named, §8 with no routing in the tree,
  its count not); `test_batch_an` about 5,899, the census's figure (read 5,896); `check_hk` 132 (read 131).
- No prediction was written for the measure m2, `check_lf` alone on build 2 (`logs/b1n/`, 11:07:05–11:07:07), `test_batch_bm`
  alone on `lanes/b1` (`logs/bm1/`, 16:01:21–16:01:23), `check_iu` alone on build 5 (into `logs/b1p/check_iu.log`, ending
  16:15:47), the three watchdog controls, or the controls' first two passes (ctl1 and ctl1b, reconnaissance; ctl2 is the
  record, its prediction first). The quick pass's and `check_gp`'s predictions, like the measure's, were written in their
  launches' own seconds.
- The quick pass on build 4 missed one figure: `check_iu`'s located count 149, not 150 (below). The subset pre-run s1
  missed one: `check_kv` 38 on its first clone (below), the lane-keyed row KV's lesson names.
- The new text's reader, the close-read and positional reader A were stopped by the usage limit at about 11:24 and resumed by
  message at 16:00:16–16:00:19, each on the tree it was briefed on; their folds went into build 4. The new text's reader's and
  the close-read's briefs went in their launch messages, not from a file; each is saved from that message at the close
  (`report/briefs/new_text.run.md`, `close_read.run.md`).

- **The push check**: `origin/class-merge` at `697e079`, local HEAD, no tracked change, at 10:12:25 (`push_open.txt`); and
  again before the landing: `origin/class-merge` at `697e079`, local HEAD, no tracked change, at 18:27:59 (`push_close.txt`), after the read-back.
- **The readings at the open** (10:12:25): the player's 90 files by md5; 624 user-data folders; the boot time. The player's
  folder is read only for those md5s and that count: nothing written or launched there.
- **The designer's words** (`RECORD_LF.md`, 10:16:13): *"Yes, start it"* verbatim with its question and the other button, and
  LF's reading of it (the battery audit's rulings 1, 4 and 5 at their recommended options); its item 1 mended at 11:17:05 —
  the table's *Yes* was the assistant's pick, not the designer's word (the pre-edit copy kept).
- **The routing of record before any edit** (`docs/reports/LF-routing.md`): the subjects (`report/subjects.md`, S0–S4), the
  cut on HEAD's state (`route/route_cut.md`: 16 matched rows and the core's 15, 37 blocks, 124,271 B), 10:16:13–10:16:26.
- **The plan** (`report/plan.md`, 10:18:37) and **the premises at source** (`report/premises.md`, 10:24:37: E1–E6, F1–F5,
  G1–G5, B1, D1–D2, A1–A2 — G3 PARTLY: `check_hk`'s spread is §8's user folder, and §5 moves with content, not the dice).
- **The gate census** (launched 10:20:51, `report/briefs/census.md`; its reply 10:52:03, saved on arrival): **WILL RED 2** —
  W1 `check_iu` §5 (editing `check_hk.gd` at all trips its two STANDING MISSES rows, §1e's raw windows: repaired on
  `Gate.fn_body`, both rows *REPAIRED AT LF §3*), W2 `check_ed` §2 (each new literal pin needs a manifest entry: the manifest
  rebuilt with every build) — and its MAY RED list, the new gate's hazards, `check_iu` §8 on Lane B, the documents gates and
  its count predictions (`check_hk` 131, `test_batch_bk` 127, `test_batch_an` 5,899, `check_iu` 186, `check_de` 873); folded at 10:58:27.
- **The blocks' reader** (launched 10:20:53, `report/briefs/blocks.md`; its reply 10:43:35, saved on arrival): **8 HIGH,
  12 MEDIUM, 12 LOW**, folded into the edit scripts before the first lane edit (their `.pre-blk` and `.pre-blk2`
  copies, 10:45:28–10:51:57).
- **The documents replayed from HEAD**: every edit a script or source in `edits/` (`game_lf.py`, `gates_lf.py`, `rows_lf.py`,
  `docs_lf.py`, `docs_ir_lf.py`, `census_lf.py`, `state_lf.py`, `state_late_lf.py`, `fill_lf.py`, `lf_lib.py`;
  `check_cm_live.src` and `check_lf.src` through `src2gd.py`; `where_lf.md`, `rulings_lf.md`, `next_lf.md`, `rest_lf.md`;
  the routing's `tools/routing_lf.py`), each kept as it stood before a fold (`.pre-blk`, `.pre-blk2`, `.pre-census`,
  `.pre-m2`, `.pre-wd`, `.pre-c3`, `.pre-posb`, `.pre-rd`, `.pre-pin`, `.pre-fr`), every anchor asserted once, the tree made
  fresh from the repository each time behind a clean-HEAD guard (`tools/build_lf.sh`): 10:58:38 (build 1, the first lane
  edit), 11:07:01 (build 2, the rows), 11:20:40 (build 3, an interim: C3's exact check and the watchdog's `>`), 16:08:44
  (build 4, every reader's fold and the routing), 16:15:39 (build 5, IR42's words kept whole) and 16:51:49 (build 6, the fresh
  reader's folds; the lane named *Dawn of Decay IA final*).
- **A new gate**: `check_lf`, 13 checks (§7); `run_battery.sh` and `baselines.json` carry it (`check_parse` 289 → 290). Its
  first run (build 1, in the measure): 13 / 2, §4's two reds as above; 13 / 0 on build 2 (11:07:07). **Gates repaired**:
  `check_cm_live` (§2), `test_batch_an`, `test_batch_bk`, `check_hk` (§1e's windows, §5's and §8's arms) and `check_iu` (§8)
  (§3), `check_fx` §4(b) (§4), `run_battery.sh`'s `run_one` (§5), `test_batch_bm` (its window, below); `check_jp`'s list
  takes `check_lf`'s `_s1_the_bell`; comments only in `check_gj`; in `check_fh` its comments, §7's `ok()` FAIL text and two
  printed lines (*check_cm_live's four standing reds* retired). Ten rows moved or new — §3's seven, `check_fx`'s,
  `check_parse`'s and `check_lf`'s — 212 → 213.
- **The pin manifest**: rebuilt with every build, 2,584 → 2,600 pins. Build 4's first make read 2,599: C3's exact check, an
  Array compare, is a pin the builder cannot see, so a `.contains` keeps the grade's line pinned (16:08:39, `.pre-pin`).
  `tools/needles_lf.py`: 0 of 2,600 pins broken on build 5 (16:21:32) and build 6 (16:57:28).
- **The literal sweeps** (`tools/litsweep.py`): HEAD → build 1 (11:04:11, `scratch/litsweep_b1.tsv`): 32,572 literals, LOST
  41, none pinned against its file by the manifest, GAINED 464, MOVED 1,420; one composed needle met (`test_batch_aw`'s
  `'.'` and a dead field: not LF's code). HEAD → build 5 (16:21:04, `litsweep_b1n.tsv`): LOST 40, none new; GAINED 722 —
  241 of the 263 new in `LF-routing.md`, a file new at build 4, the rest the folds' own words, every gate holding one reading
  it as a label, a constant or a runtime value, none off the edited file. HEAD → build 6 (16:57:06, `litsweep_b1f.tsv`): 3
  GAINED more (the two gold relics' words in `docs/state.md`, whose holder `check_ij` reads the relics' text at runtime, and
  *final* in `project.godot`, which never lands).
- **The positional reads** (`tools/pos_select.py` … `pos_width.py` on `lanes/read1`, build 2, 11:13:04–11:13:43, `route/pos1/`): 489
  reads, 236 for readers (63 READ, 127 POPULATION, 46 FIXED WIDTH), split between two readers (`report/briefs/pos_a.run.md`
  and `pos_b.run.md`, launched 11:14:05–11:14:06; their tables saved on arrival): **B 118 — STANDS 101, IN-PLACE 9,
  LINE-SHIFT 8** (11:24:03); **A 118 — STANDS 99, IN-PLACE 14, LINE-SHIFT 5** (16:04:09); OFF-SUBJECT 0 and UNPORTED 0 in
  both. One row folded: B's `test_batch_bm` NEGATIVE 4, whose 1,400-character window LF's lines above it had pushed off HEAD's
  last four code lines — 1,800, tested at source (`logs/bm1/`, 16:01). The deltas read1 → build 4 (`route/pos2/`, 16:09:24–16:09:28)
  and read2 → build 6 (`route/pos3/`, 16:57:06–16:57:08): 489 of 489 SAME each. Build 5's one changed line (IR42's, in
  `docs/instrument-rules.md`) had no delta of its own until the closing check found the gap: read1 → build 6 (`route/pos4/`,
  18:47:34–18:47:38), 489 of 489 SAME (200 with nothing they read moved, 14 by window, 245 by hunk, 13 by occurrence, 17 at
  the newest place).
- **The new text's reader** (on read1, build 2; launched 11:08:03; its reply 16:02:27, saved on arrival): **HIGH 1 / MEDIUM 1
  / LOW 11**; **the close-read** (on read1; launched 11:08:23; its reply 16:02:52, saved on arrival): **HIGH 0 / MEDIUM 4 /
  LOW 9**, and its third list (8 NOT ROUTED, 2 optional) — each finding tested at source and folded into build 4 (the
  `.pre-rd` copies, 16:04:46–16:07:55).
- **The controls** (`tools/ctl_lf.py`, 25 arms, each on its own clone, every anchor asserted once before it is broken, the
  FAIL lines read against the words each names): ctl1 on build 2 (11:12:10–11:19:14): 20 of the 22 run bit (U1–U3 waited on
  the routing) — **C1 and C3 did not bite**: C1's want was then *less damage*, a coin flip with no brace (26.84 against
  27.20), now the ratio; C3's check was a substring the Good grade's line also holds, now the exact assignment. ctl1b on build
  3 (11:20:44–11:21:00): C1 and C3 bit. **ctl2 on build 5, after every gate's last code edit** (16:22:12–16:29:40;
  `logs/PREDICT_ctl2.md` first): **25 of 25 bit**, every want read, as predicted — among them the repairs' second arms: K1h
  (HEAD's `check_hk`, the drop's name planted in the next function's header comment) red where K1 (LF's) holds 131 / 0, and C7h (HEAD's `check_cm_live` over LF's code)
  13 / 5, its standing reds. The fresh reader's fold then edited `test_batch_an`'s comment: A1 ran again on build 6
  (17:11:56–17:12:01, its prediction in `logs/PREDICT_s2.md` first) and bit. The documents arms' anchors (L2, L2b, U1–U3) were
  asserted once each on the frozen build 6 at the close, by reading.
- **The watchdog's control** (`tools/ctl_watchdog.sh`: a fast target, and one stopped against a 3 s bound, under each runner):
  11:10:17–11:10:27, build 2's runner with `>=`: fast 0.25 s, slow 2.84 s — **under its bound**, as SECONDS counts whole seconds — so
  the test became `>`; HEAD's 2.05 s and 4.08 s. 11:21:06, build 3's: 0.46 s and 3.72 s. 16:21:32–16:21:56, build 5's, four times:
  0.90, 0.25, 0.24, 0.25 s and 3.29, 3.93, 3.90, 3.88 s; HEAD's 2.05 s and 4.07 s. No process left after any.
- **The measures** (the figures the rows took): build 1 (above); m2 (11:05:17–11:06:48, `logs/m2/`): `test_batch_an` 5,896
  on three lane names and b1's, `test_batch_bk` 127 twice, `check_hk` 131 twice — one figure each.
- **The quick pass** (`logs/b1p/`, 15 gates on build 4, 16:09:07–16:13:14; its prediction in its launch's own second): all 15 green at
  their predicted counts but one — `check_iu` located 149 of its 174, not 150: an edit to the rule had split IR42's words
  *calls it directly.* Reworded to keep them whole: build 5, 150 (`check_iu` run again alone into the same log, which now holds build 5's 150;
  build 4's 149 stands in `PROGRESS.md`, 16:15:47).
- **The subset pre-runs** (`tools/subset_lf.sh`, 132 targets on three clones of the lane — *IA probe 2*, *IA probe6*, *IA
  docsub* — read by `tools/judge_lf.py`, the runner's three tally shapes): **s1** on build 5 (16:30:19–16:44:52;
  `logs/PREDICT_s1.md` first, 16:30:14): 130 of 132 counted (`check_cl_width` and `check_map` print no count by design, each
  read at its end marker), every one at its row but one, no Parse Error or SCRIPT ERROR — **the one, `check_kv` 38 / 0
  against its [40, 40] on the first clone**: its §6 takes one arm more for each player's file present, and *IA probe 2*'s folder holds `relics.json`
  alone (listed by exact path): the lane, not LF's code, and **missed by the prediction**, which named `check_ku`'s lane, not
  `check_kv`'s. No red carried; `test_rune_battle` 97 / 0 beside two other clones. **s2** on build 6 (16:57:28–17:11:56;
  `logs/PREDICT_s2.md` first, `check_kv`'s 38 named): exactly as predicted.
- **`check_gp` alone** (on `lanes/b1`, build 5, nothing Godot beside it; its prediction in its launch's own second, 16:45:17): **439 / 0**, 201 s,
  no script error — its row, as predicted.
- **The fresh reader** (on `lanes/read2`, build 5 frozen at 16:29:53; briefed on the report as assembled at 16:30:08,
  `report/briefs/fresh.run.md`; launched 16:30:19, before the run of record; its reply 16:50:35, saved on arrival): **HIGH 1 /
  MEDIUM 3 / LOW 15**, each tested at source and folded (16:51:17–16:51:22, the `.pre-fr` copies; build 6) — H1 ruling 4's option (b)
  as the audit gives it, and its (c); M1 the banded counts' two causes; M2 steps written as done before they ran; M3 the
  windows' margins. Each fix's old words were grepped at the close in the frozen tree and this report: none left, but where a
  fix keeps them inside its new words (L4), in a gate's true comment (L11, whose finding was this report's line) and in
  closed reports (L5, L15).
- **The room** (`edits/state_lf.py`): LC's and LB's RULINGS OWED, every reading settled, moved to the state archive's LF cut,
  each under its heading as it stood, with the four items LF closed, word for word (FOUND AT GN's Bell, the two reds that were
  on purpose, FOUND AT IX's `check_hk` item); the state 529,636 B at HEAD, 522,062 B on build 6 — 10.17 KiB under its 520 KiB,
  the WHERE's own figure; the archive 1,019,876 → 1,034,323 B. The fresh reader's folds wrote 389 B after the room was first
  measured on build 5 (521,673 B): the report's figures were taken again off build 6 at the close.
- **The freeze**: build 6 on `lanes/b1` itself, named *Dawn of Decay IA final* (LD's idle lane; its user folder holds all
  three player's-file names, listed by exact path), hashed at 17:12:14 (`tools/freeze_lf.sh`, absolute paths;
  `lanes/b1.md5`, 1,269 files), every reader and control finished (A1 at 17:12:01), nothing else Godot running.
- **The run of record**: (the recon on the frozen tree that lands, §6: build 6 on `lanes/b1`, named *Dawn of Decay IA final*, frozen at 17:12:14; `logs/PREDICT_RUN.md` first, 17:12:14; launched 17:12:17, done 18:26:19; `logs/run.out`, `logs/runout/`; the battery's own runner, no bound overridden; nothing Godot beside it): **every line held** — `check_de` 873 / 0 / 0 over 213 targets; `tools/judge_lf.py` read 203 of 213 at their rows and the other ten by their own forms (seven end markers, the harness 22 / 382 / 8); no script error and no parse error in any log; **no red carried** — `check_gj` 70 / 0, `check_cm_live` 18 / 0, `test_rune_battle` 97 / 0; `check_lf` 13, `check_parse` 290, `check_iu` 186 (150 located), `check_hk` 131, `test_batch_an` 5,896, `test_batch_bk` 127, `check_fx` 496 in 14 s, `check_jp` 33, `test_batch_bm` 800; the lane-keyed rows `check_ku` 88 and `check_kv` 40; the documents' readers `check_hx` 42, `check_jr` 87, `check_is` 96, `check_iv` 119, `check_ea` 396, `check_ec` 24, `check_ed` 18, `check_gw` 76 and `check_jt` 4 (215 reports, CW to LE); the seeded roads `check_gp` 439 in 201 s, `check_go` 369, `check_fh` 168 and `check_gv` 1,072 — each as predicted, the time too (70–75 minutes predicted, 74 taken). **The read-back** (`tools/readback_lf.sh`, 18:26:43, `logs/readback.out`): the tree 1,269 files, 0 differing from its freeze; the player's 90 files by md5, 0 differing; the user-data folders 624 → 625, the one new *Dawn of Decay IA lf1*, LF's own lane name before build 6 (present by exact path; the name is in no earlier work folder); the boot the same. **So the recon is the run of record, and no second whole run followed** (§6).
- **The closing check** (a fresh reader of this section and the run's lines, written after the fresh reader; on the work folder
  and the frozen tree; `report/briefs/close_check.run.md`, launched 18:30:10; its reply 18:46:48, saved on arrival,
  `report/close_check.md`): **HIGH 0 / MEDIUM 4 / LOW 5**, each tested at source and taken — M1 the listing's result written
  before it ran, M2 a delta cited for build 5 that ran on build 4 (the gap then read, above), M3 `check_fh`'s changes called
  comments only, M4 three launches with no prediction left out of the list above, and five times or words made exact; the
  run of record's figures, the read-back and the room it found true.
- **The listing**: (`tools/listing_lf.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen tree with this report in, the copy that lands, named *Dawn of Decay IA docsub* — its folder holds all three player's-file names, by exact path; the prediction `logs/lst.pred` first; `logs/lst/`, `logs/lst.out`): its first run, on this report as it stood before the closing check's mends (18:30:22–18:34:10, its prediction first, 18:30:16), held every line: the 24 gates, each green at its run-of-record count; `check_jt` lists 216 reports, CW to LF, the newest ending on its closing block. It ran again on this copy, the one that lands, before the landing (`PROGRESS.md` records it). Its one hazard was pre-checked first: `check_jr` §2's patterns, replicated off the gate's own constants (`tools/jr2_lf.py`) and run over this report, found none, the replica's control seeing all five of the gate's planted spellings.

## §9 — THE BATTERY AUDIT's OTHER RULINGS, WITH THEIR OPTIONS

None was put to the designer; each is open, and none moves a figure a player meets. Each is given as the audit gives it
(save-backups/audit-battery/REPORT.md, its rulings), its recommended option first.
- **Ruling 2, running the battery across lanes at once** (84 minutes to about 21–28 a run): (a) **recommended**, three lanes for
  recons and subsets, the run of record alone on the machine, the lane-keyed rows (`check_ku`, `check_kv`, `check_iu`) asserted
  per lane; (b) four lanes everywhere, the acceptance too, which overturns *machine to itself* and loads `test_rune_battle`;
  (c) stay serial.
- **Ruling 3, the 24 suites that exercise 128 fields nothing writes** (retired talent payloads): (a) **recommended**, keep the
  read sites and the suites until the designer decides whether any of those mechanics come back, and mark the arms *exercises a
  retired payload*; (b) delete the injected arms (the suites shrink, their rows move); (c) delete the dead fields and their read
  sites from the game, field by field.
- **Ruling 6, the 133 quiet targets** (about 47 minutes a run): (a) **recommended**, retire none and make them cheap (rulings 1 and
  2), naming candidates per JT §1 from run data; (b) tier them, the quiet ones run only when a batch touches their subject;
  (c) retire the quietest cheap ones, which saves little.
- **Ruling 7, one shared walker for the six run-walking gates**: (a) **recommended**, not now — revisit after the core systems are
  in; (b) merge them now.
- **Ruling 8, JT §1's per-report naming**: (a) **recommended**, each report names candidates from the whole-run red history (a
  script over the runs' outputs); (b) retire the naming rule, candidates raised only by audits.
- **Not rulings, not taken**: the other twelve gates that wait on timers (each owes its own proof at game speed, as §4's did);
  the stale watchdog bounds; `check_map_screen`'s printed claims.

## FOUND AT LF

Found while LF was built, none fixed here: none moves a gate's verdict today, so each is recorded in this report and not in the state, whose room LF keeps for the next batch.
- **`check_hk` §6 reads `run_sim.gd` to the next `\nstatic func`** — the raw window shape LF repaired in §1e. Both its windows end on their own function's last line today; a header comment added above the next static function would be read as theirs (positional reader A).
- **`test_batch_bm` NEGATIVE 4 is a fixed window**: 1,800 characters (1,400 until LF widened it for its own five lines) of a victory branch of about 8,500, so a talent award written further down the branch would go unread (positional reader B).
- **Fixed windows near their ends**: `test_batch_bn` §1's `if target.dead…` needle ends 9 characters before its 700-character window does, `test_batch_ce` §4's hymn needle 26 before its own; ten characters added above `test_batch_bn`'s, or twenty-seven above `test_batch_ce`'s, reds it against correct code. Unchanged by LF (positional reader B).
- **`check_iz`'s `_s3_the_removal` scope swallows `static func turn_order`**, so the IT census's *none swallows a static func* in the cells for `check_ec` `_scopes` and `check_ed` §2 is already untrue at HEAD (positional reader A).
- **`check_gw` §2 stands at its ceiling, 96 of 96**: any new hand-set `.field =` in any battery target reds it. LF adds none (positional reader A; known since KS).
- **The room after LF**: the close-read's census found one archive candidate, KQ's RULINGS OWED (1,929 B, parked by the designer, held by nothing), and no second closed and unheld block; a batch writing at JG's rate (14,605 B) would close about 4.1 KiB over the ceiling unless it archives first, so the next batch's brief owes an archive census (`report/close_read.md` in LF's work folder, task 4).

## NEEDS A RULING — THREE OF THE BATTERY AUDIT's RULINGS TAKEN AS RECOMMENDED; FIVE NOT PUT; THE OTHER AUDITS NAMED

1. **ONE WHOLE RUN, NOT TWO (LF §6)**: the battery audit's ruling 1, option (a), taken on LF's reading of the designer's *Yes,
   start it*: the recommendations put *Yes* beside *Don't run the full battery twice when nothing changed* as the assistant's
   pick, to stand unless the designer said otherwise, and the designer's words are *Yes, start it* alone. A recon launched on the frozen tree that lands, nothing else running, that
   holds every line is the pre-run, the run of record (`docs/instrument-rules.md`, the Lane A floor's sub-bullet). **Else**:
   (b) two whole runs as LA to LD ran them — the sub-bullet struck; (c) the acceptance kept as a subset (the batch's
   targets and the gates-of-gates).
2. **`check_cm_live` REPAIRED, NOT RETIRED (LF §2)**: ruling 4, option (a) (*Fix `check_cm_live`*): the bar driven as the brace
   calls it, every attack classified by the brace's own log line. **Else**: (b) retire it, its record kept, `check_fh` §7
   extended to assert the ×0.85 and ×0.75 ratios, as the audit's (b) gives it (−81 s a run); (c) leave it red, not
   recommended.
3. **`test_rune_battle`'s ALLOWED FAILURE REMOVED (LF §3)**: ruling 5, option (a), one of the *five tests*; its `flake` key
   retired into its row's note. **Else**: (b) the band back, which `check_lf` §4 would name.
4. **THE BELL's COIN IS SHOWN, NOT MULTIPLIED (LF §1)**: it joins the card's figure after `Run.award_gold`, so the Tithing Scales
   and the King's Ledger (`gold_find_mult`) multiply the fight's own gold and not the Bell's, as before. Both relics' text (*Gold won in battles and bargains*, *battle and bargain gold*) reads as covering the
   Bell's coin, which the card now shows unmultiplied — a text question, the designer's. **Else**: through
   `award_gold`, where either would multiply it — a balance change, parked.
5. **NOT PUT, AND OPEN — THE BATTERY AUDIT's OTHER RULINGS**: 2 (sharding the battery across lanes), 3 (the 24 suites that
   exercise 128 fields nothing writes), 6 (the 133 quiet targets: retire none and make them cheap, the audit's recommendation, or tier or retire them), 7 (one shared run walker for the six road-walking gates)
   and 8 (JT §1's retirement candidates named from run data); and three plain items not taken: the other twelve gates that wait
   on timers (each owes its own proof at game speed), the stale watchdog bounds, `check_map_screen`'s printed claims. The audit's
   report stands outside the repository (save-backups/audit-battery/REPORT.md); LF's report, §9, carries each.
6. **THE OTHER AUDITS' FINDINGS, NOT TAKEN**: LE's (`docs/reports/LE.md`: four HIGH findings, each put as a ruling with a
   recommendation, under *NEEDS A RULING*; LE wrote nothing here), and the audits of the enemies and of the run's content,
   whose reports stand outside the repository (save-backups/audit-enemies/REPORT.md and
   save-backups/audit-run-content/REPORT.md). Each is the designer's to schedule; none is a figure.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** LF added `check_lf`; nothing it runs has passed ten batches. `check_cm_live`'s thirteen old arms are replaced, not
retired: the gate keeps its name and its row. **What found LF's findings, by step**: the gate census — `check_hk` §1e's two raw windows (repaired) and the manifest's rebuild; the blocks' reader — the floor clause's conditions, the attributions, the sanctioned reds' sentence, the repaired gate's samples; the new text's reader — §9's options as the audit gives them, the King's Ledger, FOUND AT IT's count; the close-read — the archive's four items, THE CROSS-TARGET SUPERSESSIONS' row, the audits' paths, the third list; positional reader B — `test_batch_bm`'s window; the controls — C3's check made exact; the watchdog's control — *at least* stopping a target early; the pin manifest's diff — the grade's pin, kept; `check_iu`'s located count — IR42's words, kept whole. The fresh reader — ruling 4's option (b) as the audit gives it and ruling 1's (c), the banded counts' two causes, the windows' margins, and steps written as done before they ran. The closing check — the build 4 → 5 delta's gap, `check_fh`'s FAIL text, and three launches with no prediction.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LF ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*), with its own amendment: the recon on the frozen tree that lands, holding every line, stands as the pre-run (§6): the run of record held every line, `check_de` 873 / 0 over 213 targets. The rest of the floor ran in its order, §8 naming what ran without its prediction: the push check; the routing of record, the gate census and the blocks' reader before the first lane edit; the literal sweep; the new text's reader, the close-read and two positional readers on a frozen build; 25 controls after the gates' last code edit (A1 again after a comment's); the subset pre-run; the fresh reader before the run.
2. **What was decided, and what is out of scope** — the battery fixes, built on LF's reading of the designer's *Yes, start
   it*: the battery audit's rulings 1, 4 and 5 at their recommended options, and its plain fixes. **Out of scope at LF**: the audit's rulings 2,
   3, 6, 7 and 8; the other twelve timer-bound gates; the stale bounds; `check_map_screen`; every finding of the three other
   audits. **Still open, the designer's**: LF's items 1–6; LD's items 1–5; KJ's RULINGS OWED items 1–8; the readings KK to LF;
   KI's item 1; the look-list rows left NOT YET. **Parked by the deferral**: KQ's three questions, KP's two, GU's two prices and
   KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LF.md`); the battery audit's report (outside the
   repository, in its work folder); every fact about the code as a file and a function (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of LF's own stands open: each of its items is taken or named with its
   options (NEEDS A RULING). **The next batch is the designer's**: LE's four rulings, the two other audits' findings, or the
   next core system (Hero team-ups and Bounties stand unpicked).
5. **The room** — the state closes 10.17 KiB under its 520 KiB (PROJECTED FOR LG, in the state's WHERE).
