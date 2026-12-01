# Batch KP — A Fleeting Fight's Turns, Counted in the Battle Log

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KO landed (`e85f3a2`), its closing message recommended a fresh balance
read and named a smaller option, the next Fleeting wording fix — FOUND AT KO's first item, *the battle log still prints the
unshortened turns on a Fleeting fight*. The next-step box put the two as buttons. The designer answered *"Fleeting log fix"*. Their
words are kept verbatim in `RECORD_KP.md` (KP's work folder). The designer's words name no lane; KP declares **Lane B** by KO's
reading of it (§5), and the record's *Lane B* is that declaration.

**THE VERDICT: DONE — GREEN BUT FOR THE TWO CARRIED REDS: THE RUN OF RECORD ON THE LANDING TREE, AFTER REPAIR ROUND 3's MENDS, `check_de` 817 / 0 OVER ITS 199 RECORDED TARGETS, WITH NO REPAIR AFTER IT; THE GROWN GATE TWO-ARMED, FOUR CONTROLS EACH BITING (BEFORE ROUND 3, WHICH MOVED ITS COMMENTS ALONE), AND EVERY STEP OF LANE B's FLOOR RUN, WITH STEPS BEYOND IT, A FRESH READER OF THIS REPORT AMONG THEM, ITS MENDS IN THE TREE RUN IN FULL AGAIN (§5). THE LOG's LINES ARE READ BY THE GATE AS THE GAME WRITES THEM; NO PERSON HAS READ THEM IN A FLEETING FIGHT YET.**
- **Every log line that gives a status's turns as a count now counts a Fleeting fight's cut** (§1). FOUND AT KO named five
  lines; the census found 120 log calls that state a count of turns in figures or words, and 96 of them say the turns a status
  is laid for by the figure they asked the door for — on a Fleeting fight *Warcry — 4 heroes deal 20% more damage for 4 turns*
  where the fight lays it for one — as do the status door's own line and Poison's. All 98 now count the cut: *for 1 turn*.
  Lines that promise a buff's *next turn* or *a turn* give no count, and are FOUND AT KP.
- **One count, at the door** (§2): `BattleUnit.laid_turns` is the cut — Fleeting's, never under one, a battle-long status
  untouched. `add_status` lays by it, the log counts by it, and the recast refusal's own copy (`_status_write_improves`) reads
  it. A lengthening a source adds at the door — a Sanctity's turns, Emberkeep's double — reaches only the lines the door writes (its
  own, Burn's), not a cast's (FOUND AT KP).
- **`check_km` holds it** (§10 new, 78 → 87): a census of every log call that states turns; the door's count against what
  `add_status` lays, written out; and on a fight laid Fleeting, every card with a special the twelve specs hold cast (159 of
  159) and every enemy move's status laid and own-side move cast, each turn count the lines state a clock that cast laid. HEAD's
  code reds six of the nine, and four controls each red what they break.
- **Back to the designer: no balance question opens at KP, and one is found.** On a Fleeting fight a status laid for one turn
  fades before a body that has not acted gets to act, so a one-turn Warcry pays nothing on its
  bearers' own turns (FOUND AT KP's first item); Fleeting's
  floor is the designer's. Two of KP's own readings are taken (NEEDS A RULING).

## THE RECORD's FACTS, CHECKED AT SOURCE

| Claim (the record's, or the plan's) | At source | Holds |
|---|---|---|
| FOUND AT KO: on a Fleeting fight the line any status lays, Poison's, a Rally's, an Entrench's and a Submerge's print the figure before the cut | HEAD's code driven by the grown gate on a HEAD lane (`logs/head_km3.log`): *Mocked on Orc Raider (3 turns)* where the fight laid one; *Rally on Antlered Huntmaster (3 turns)*, laid one | yes |
| Those five are the lines to fix | the census over `scripts/` (`tools/log_census.py`, `logs/log_census_head.tsv`, and `check_km` §10's, which reads a count in words too): 120 log calls state a count of turns — 96 the figure a status call above them asked (the 120 less the 22 named and the two clock reads; paired by `tools/plan_edits.py` in `logs/plan_head.tsv` before the new text's reader, who found Snare Line's and Hold the Line's counts in words, and Choking Smoke's Burn count, its call already paired, with no *turn*), two a clock, 22 something else; and the door's own line and Poison's print a span the census does not match | **no — 98 lines** (KP's reading 1) |
| Fleeting cuts at the status door | `unit.gd` `add_status`: `if turns > 0:` / `turns = maxi(turns + mod_status_turns, 1)` | yes |
| The door's own line printed the figure laid off a Fleeting fight | `_apply_status`: `var span := "battle" if turns < 0 else "%d turns" % turns` — the argument, not `eff_turns`, so a Sanctity's turns never reached it | **no — fixed with the cut** |
| A status's clock ticks at the start of its bearer's turn, before it acts | `battle.gd` `_run_battle`: `u.tick_statuses()` above `await _player_turn(u)` and `await _enemy_turn(u)` | yes — so a one-turn status on a body that has not acted fades first (FOUND AT KP) |
| A companion summoned mid-fight takes the fight's bargain | `battle.gd`, where a companion arrives: `_stamp_modifier(comp, comp_mod, true)` | yes |
| Chilled's and Burn's lines read the clock | `_apply_status`: `int(pile.get("turns", 3))`; `int(bstat.get("turns", turns))` | yes — Burn's now in words (*1 turn*) |

## §1 — EVERY LINE THAT SAYS A STATUS's TURNS SAYS THE TURNS LAID

Each of the 95 lines a handler writes — a card's, a talent's, a rune's or a
passive's — prints, in place of the figure it asked the door for, `_laid_words(u, figure)`: Fleeting's cut of it
by the door's own count, in words — *1 turn*, *3 turns*, or *the battle* (98 figures in 95 lines). The figure is the one passed
to the status call above the line (paired by the census, every pair read by hand: 78 edited by one rule and 17 by hand — two of
those after the new text's reader, which also had Choking Smoke's Burn count edited by hand inside a line the rule edits); `unit.gd`'s Unrelenting Assault counts `laid_turns(3)`; and the status door's own line and
Poison's, in `_apply_status`, count `target.laid_turns(eff_turns)` — the figure after a Sanctity's turns (Burn's own line reads
the clock, Emberkeep's double in it) — so a lengthening a source adds reaches the door's own lines, and a cast's line counts
Fleeting's cut alone (FOUND AT KP). A line that names several bodies reads the count off the caster: Fleeting stamps every body alike,
a companion included as it arrives. **Twenty-two lines count something else and keep their figures** — turns of Burn consumed or
taken off a body (Firedraw's *pulled*, where Chain Ignition's and the Ember Leap's *passes to* and *jumps to* count what lands),
a cooldown's, turns held, unstruck or past, the Break meter held, a clock set without the door, Chilled's clock read — each named in
`check_km` §10. Two clock reads are now in words (Burn's total, the Open Line's). **And one line printed a stray % on
every fight**: the Perfect's *+10%% max health* had no format operator, so the log showed both percent signs; it reads *+10%* now.
**And off a Fleeting fight a few lines say something new**: the door's line and Poison's count a Sanctity's turns, Bestial
Wrath's counts a Devoted Fury's (its words typed *3*), and Hold the Line's names the turns of both its statuses — upgraded, its
*two turns* had named one where the other lasts three.

## §2 — ONE COUNT, AT THE DOOR

`BattleUnit.laid_turns(turns)` holds the cut `add_status` applied inline, its very line — `if turns > 0:` / `turns =
maxi(turns + mod_status_turns, 1)` — so JP's kept readout (`docs/reports/JP-answers.md`, which `check_jp` §2 reads at source)
names that door now. `add_status` lays by it, the battle log counts by it (`_laid_words`, `BattleUnit.turns_words`), and the recast refusal's own
copy of the cut (`_status_write_improves`) reads it. KO's intent hover keeps its own, read off the fight's bargain, because the
hover names no body (HZ §1a). **A cast's line says what it laid, not the clock
standing** (KP's reading 2): a cast landing on a longer clock logs its own laying; the chip shows the clock. Burn's total,
Chilled's reset and the Open Line read the clock, as their words say.

## WHAT ELSE MOVED

- **The documents**: `master.html` (its stamp; §4.10's log sentence), `changelog.html` (KP's entry), `design-notes.md` (KP's why),
  `docs/state.md` (KP's rulings and findings, the WHERE, a look-list row, the WHERE's sim line, the index) and
  `DoD-archive/state-archive.md` (FOUND AT KO whole, its first item closed by KP and its second carried into FOUND AT KP; and THE
  DRAFT AUDIT's census item, closed at DU §4, its live count in LIVE COUNTS).
- **The gates**: `check_km` §10 (new); `check_ij` §2e, three rows re-pointed to IJ's repaired clauses as they stand in the log
  lines KP changed (a stale assertion repaired to intent, its false clauses unchanged).
- **`docs/reports/JP-answers.md`**: its row for the one duration term names `laid_turns`, where the line stands since KP.
- **`baselines.json`**: `check_km` 78 → 87. **`pin-manifest.json`** regenerated (2,471 pins, the same pins as HEAD's).
- **Nothing else**: no figure, aim, roll, kind or rule; no rune, glossary or data file.

*No §3 or §4 at KP: its change is two sections, and §5 keeps the number KO's report gives its verification.*

## §5 — VERIFICATION

**Lane B's floor, by KO's reading of it** (`docs/instrument-rules.md`, *LANE B, CONTENT*): the words a surface shows of rules
already in the tree — no kind added, no rule moved, no figure, aim or roll moved — and `check_km` grown rather than a gate made
new. **What Lane B's sentence does not name, said here**: KP's words ride code — `laid_turns` is the cut `add_status` now lays
by, on a path every status takes — so KP took steps beyond the floor: the census of the log's calls, the premises at source (by
the grown gate's HEAD arm), four controls, `check_ed` on HEAD's manifest before it was regenerated, the literal sweep (four times), the
new text's reader, a subset recon, the read-back, the listing, and a fresh reader of this report. It parses, it runs, the
existing gates pass, the count, the push check, the landing and the two ceiling readings are the floor's own:
- **The push check**: `origin/class-merge` at `e85f3a2`, local HEAD, at 13:33:20 (`logs/push_open.txt`), and again before the
  landing: `origin/class-merge` at `e85f3a2`, local HEAD, at 18:27:41, after run a2, no tracked file changed (`logs/push_preland.txt`).
- **The census** (`tools/log_census.py` over `scripts/`, `logs/log_census_head.tsv`; the pairing `tools/plan_edits.py`,
  `logs/plan_head.tsv`, each pair read by hand): 114 log calls that state a count of turns in figures at HEAD, and with a count
  in words (`check_km` §10's, since the new text's reader) 120 — 96 the figure a status call above them asked, two a clock, 22
  counts of something else; on the built tree none that states, in figures or number words, the turns a status is laid for without counting by the
  door's cut (§10's census below; *a turn* and *next turn* it cannot read, FOUND AT KP).
- **The premises at source** (THE RECORD's FACTS): the grown gate on a HEAD lane (`logs/head_km1.log` to `logs/head_km5.log`; from `head_km3` on it casts every hero card
  with a special, the first two 125 of the 159) drives the hero cards and every enemy move on a Fleeting fight, which is FOUND
  AT KO's first item read off the game, and the census's population with it.
- **The documents replayed from HEAD** by `edits/rebuild.sh` and `edits/build_final.sh`, every anchor asserted once, the tree
  built fresh each time; the landing behind the hash guard (below).
- **It parses**: `check_parse` 276 / 0 on every build — round 1b's first excepted, where it caught the type the move needed
  (that log overwritten by the rerun) — and in both runs, no `Parse Error` or `SCRIPT ERROR` in its stream.
- **The grown gate, two-armed**: `check_km` 87 / 0 on the final build (`logs/r3_check_km.log`, after the fresh reader's comment mends;
  `logs/r1b_check_km.log` on the repair rounds' build and `logs/d2_km.log` before them read the same: the census reads 817 log
  calls — another 817 than `check_de`'s checks — 98 counting by the door's cut or reading a clock, which the gate's print calls
  *reading the door's count*: the 95 handler lines and Unrelenting Assault's by the cut, Burn's total and the Open Line's clock
  in words; and 22 named; the
  heroes' sweep casts 159 of 159 specials across three parties holding the twelve specs and reads 204 turn counts (212 on the
  build before the repair rounds, whose sweep picked each card's caster by the pools it walked); the enemies'
  sweep lays 37 statuses through the door, casts 32 own-side moves and reads 120). On HEAD's code it reads 87 / 6
  (`logs/head_km5.log`, the final gate; `head_km4` before it), every FAIL §10's — the census's population and its 98 unsettled lines, both door checks (the count
  absent), the heroes' 193 counts off their clocks and the enemies' 116. **Four controls** on copies of the built tree (before round 3, whose
  mends to the gate touch its header comment alone): `_laid_words` uncut reds the two sweeps (87 / 2); Warcry's line put back reds the
  census and the heroes' sweep (87 / 2); *1 turns* reds the words check alone (87 / 1); the status door's line put back to the
  figure asked reds the two sweeps (87 / 2) — four rounds, each predicted: the final (`logs/ctl_laid.log`, `ctl_figure.log`,
  `ctl_words.log`, `ctl_door.log`, on the gate after the repair rounds; `logs/r2.pred`), the third (the `_r3` logs, on the build
  after the new text's reader) and the second (`logs/arms2.pred`, the `_r2` logs) as predicted; the first (`logs/arms.pred`,
  the `_first` logs) read Warcry's control 87 / 1 against two — the heroes' sweep walked no class pool
  and never cast it, and was widened to the class kits and pools, the spec shelves and pools and the lineages. The first
  build's §10 read 87 / 2 (`logs/d_km1.log`): its census floor guessed 1,000 calls where the scripts hold 817, and the heroes'
  sweep read no companion's clock (Guardian's Roar on a summoned Ursus); both mended in the gate.
- **`check_ed` on HEAD's manifest**: 18 / 0 on the first full build before the manifest was regenerated
  (`logs/d_ed_headman.log`), and 18 / 0 after (`logs/d_ed_regen.log`), on the build before the repair rounds (`logs/d2_ed.log`) and on the final build
  (`logs/r3_check_ed.log`, its regenerated manifest the same as run a1's tree's, pin for pin and line for line); the final
  manifest holds the same 2,471 pins as HEAD's, none lost or new (compared by gate, file, needle and read).
- **The literal sweep** (`../KO-work/tools/litsweep.py`): first on the ten files the full build changed (`logs/litsweep_D.tsv`,
  HEAD against that build): 30,914 literals on the full build of 13:59: **LOST 9** — three of them `check_ij` §2e's repaired clauses, which stand in three log lines whose count KP re-pointed (*a boss shrugs it off after*, Venom Coating's *for … every attack Poisons*, the Open Line's *holds BOTH guards for*): each row re-pointed to the clause as it stands, a stale assertion repaired to intent, its false clause unchanged, `check_ij` 53 / 0 since; and six benign — four figures (*for 4 turns*, *4 turns*, *for 5 turns*, *(3 turns)*) held against a card's words, never the log, and the archived census item's *failure count* and *perfect_text*, held by gates that never read the state for them; GAINED 204, MOVED 670. Then on the eleven files the build before the repair rounds changed (`logs/litsweep_D2.tsv`, 30,920 literals): **LOST 10** — the same six and four of `check_ij.gd`'s own row words, held by gates that read other files (the three clauses GAINED as they now stand); GAINED 237, MOVED 738; the subset recon read every holder. Then, after each run, on the files the landing carries, HEAD against the frozen tree
  (`logs/litsweep_E_a1.tsv` on run a1's, `logs/litsweep_E.tsv` on the run of record's): 30,920 literals over the twelve files, on each tree: **LOST 10** both times, the final build's ten, every holder green in both runs; GAINED 237 and MOVED 746 on run a1's tree (eight more moved than on the build before the repair rounds: six in `docs/reports/JP-answers.md`, the twelfth file, and two in `check_km.gd`), GAINED 238 and MOVED 754 on the run of record's — the one more GAINED is *on its bearer*, now in FOUND AT KP's first item, a needle `check_is` reads in the glossary's Faith, not in the state.
- **The new text's reader** (`report/kp_diff.patch` and frozen copies in `report/read1/`, on the full build; its reply
  `report/newtext_read.md`, saved as it arrived): **2 HIGH, 9 MEDIUM, 9 LOW** and a gate gap. Its HIGHs: three lines the census could not see — Snare Line's and Hold the Line's turns in words, and Choking Smoke's Burn with no *turn* — re-pointed, the census reading a count in words since and four lines of words that count turns past or the Break held named; and the claim that the log says the door's count, where a cast's line counts Fleeting's cut alone and a Sanctity's turns reach the door's own line only (Emberkeep's double the Burn line, the fresh reader's correction) — reworded in the code's comments, master, the changelog, the design note, the state and this report, and FOUND AT KP. Its MEDIUMs: FOUND AT KP's lists (the lengthenings; Creeping Death's and Seeding's clocks added to `update_status`'s; six chips named); moved Burn counted two ways (the changelog says *taken off a body*); Ember Debt's refund (FOUND AT KP); *for 1 turn* misread — a one-turn status on a body that has not acted fades before it acts, read at source and FOUND AT KP's first item, master's sentence saying the count is the clock (reworded again after the fresh reader); ruling 2's three clock reads named; §10's live sweeps said to reach more than they do (its header names what the census alone holds); and the changelog's *the cut lives in one place*, where KO's hover keeps its own. Its LOWs, all mended: the line count (98, with the door's and Poison's), the design note's *everything*, the changelog's battle-long aside, two comments (*one turn less*, *below*), the door line's comment, the baseline note's separator, `_status_write_improves` named `_recast_writes`, Suffering's *next 1 turn*, and the lines that changed off a Fleeting fight (said in the changelog and §1). The gate gap: the door's count was checked against itself; it is checked against the cut written out since, and the arms were run again on the final gate.
- **The subset recon s1** (`logs/s1`, three clones of the rebuilt tree; the prediction `logs/s1.pred`): the battery's targets less `check_de`, which reads a battery's logs, the two scene targets `check_map_screen` and `check_ct_map` (set aside by name this time — KO's s1 kept the second and it threw) and the run harness's three — 194, 14:25 to 14:59. **No red but the two carried** (their FAIL lines KO's word for word) **and three past the prediction**: `check_da` 42 / 2 — §10's heroes' sweep walked the class and spec pools itself, both of §3's marks, where `Classes.ability_corpus()` is the one walk: rewritten to start from it and ask each spec whether it holds a card; `check_jp` 33 / 2 — JP's kept readout (`docs/reports/JP-answers.md`) quotes `add_status`'s cut line, which KP moved into `laid_turns`: the line kept there word for word and the readout's door re-pointed, as KI re-pointed this readout before; and `test_batch_bg` 43 / 1 — §2's Communion rate, an unseeded roll KP's code does not touch, drew 36.0% against 30 ± 6: four reruns, two on each tree, read 30.7% and 30.0% on the built tree and 32.0% and 32.5% on HEAD's, every one 43 / 0 (`logs/r1_bg_*.log`). Every other target at KO's run-of-record count — `check_km` 87 and `test_batch_an` 6,017 inside its band, as predicted (`logs/s1/summary.txt`; `test_batch_an`'s from its log, its summary row blank). **Repair round 1** (`logs/r1.pred`): `check_jp` 33 / 0 and `check_km` 87 / 0, but `check_da` 42 / 2 again — §3b reads a function that returns a value built from two or more of the pool families as a walk, and the rewrite's membership helper returned one; **round 1b** moved those reads inside the sweep, which returns nothing — §3b's own distinction — and `check_da` read 41 / 0 (`logs/r1b_*.log`; a type the move needed was caught by `check_parse` first). **Round 2** (`logs/r2.pred`): the 24 gates that read other gates' sources, the reports, or the words the sweep listed, replayed on the repaired tree — every one at its s1 count (`logs/r2`); and the arms on the gate after the repair rounds as predicted (`logs/head_km5.log` 87 / 6; the controls 2, 2, 1, 2).
- **The first run, a1** (`logs/a1.out`, `logs/a1out`; the prediction `logs/a1.pred`, written before the launch): **green but for the two carried**, as predicted: `check_cm_live` 13 / 5 and `check_gj` 70 / 1, their FAIL lines KO's run of record's word for word; every target at KO's run-of-record count but three — `check_km` 78 → 87, and `test_batch_an` 6,016 → 6,021 and `test_batch_bk` 130 → 131 (unseeded, inside their bands); `check_parse` 276, `check_ed` 18, `check_da` 41, `check_jp` 33, `check_ij` 53 and `check_iu` 169, each with no failure; `check_hk` 170 and `test_batch_bg` 43 / 0 (the Communion roll s1 drew wide, inside its band here); the run harness's three gates 22 / 382 / 8; `check_map_screen` complete and `check_ct_map` 83; no `SCRIPT ERROR` or `Parse Error` in any of its 200 logs; **`check_de` 817 / 0, 0 notices, 199 of 199 recorded targets at their rows**. The prediction born 15:14:29, the tree frozen 15:14:29 to 15:14:31 (`lanes/E_a1.md5`, 9,695 files), launched 15:14:35, done 16:36:24, exit 0.
- **The read-back after a1** (`tools/readback_kp.sh`, chained after the run; `logs/readback_a1.txt`, 16:36:30): the frozen tree at its 9,695 md5s, none differing; the player's 90 files at the md5s read at the open (`userdata_open_md5.txt`, 13:33:21), none differing; 623 user-data folders, as at the open; no reboot — the boot time, read whole, as at the open.
- **The fresh reader of this report** (on the report as first assembled, after run a1, read-only, its brief barring the player's folder: `report/fresh_brief.md`; its reply `report/fresh_read.md`, saved as it arrived): **3 HIGH, 6 MEDIUM, 14 LOW**. Its HIGHs: the HEAD arm's heroes' count, 193 in `head_km5` where this report gave `head_km4`'s 199; the Communion reruns' two trees swapped, here and in `PROGRESS.md`; and FOUND AT KP's lengthenings missing The Whole Room's and Eternal Ground's permanences — read at source, the two fields have no writer in the game since FX, so FOUND AT KP names them as having none rather than as lines a player meets. Its MEDIUMs: *every log line* overclaimed beside Arcane Surge's *next turn* and Pivot's and Seeding Embers' *a turn*, words the census cannot read (named in FOUND AT KP's first item and in §10's header; the lines are left as they are written — a one-turn buff paying nothing is Fleeting's floor, the designer's); a one-turn Warcry said to pay *no blow*, where a counter on the enemy's turn still carries it (reworded here and in the state); *98 reading the door's count*, naming two sets (said which, and the gate's header and baseline note reworded); master §4.10's *the count is the status's clock*, against KP's own second reading (master now says when a status's turns count down, and nothing about which count a line gives); *`check_parse` 276 / 0 on every build*, where round 1b's first run caught a type (said); and THE RECORD's FACTS' first row quoting a line the HEAD arm never printed (re-quoted from `head_km3`). Its LOWs, each mended here, in the tree at round 3 or in the work folder: the HEAD arm's first two logs casting 125 of the 159; the 96's arithmetic; the s1 summary's blank row; *final build* naming two trees; Creeping Death's clock written straight, not through `update_status`; Emberkeep's double reaching the Burn line, not the door's (here, in the state, the design note and three of KP's comments); the stray *%*; the lines a talent, a rune or a passive writes; Choking Smoke's edit; the gate's garbled header; two of HEAD's comments naming `add_status` where `laid_turns` now reads Fleeting's term; `PROGRESS.md`'s `_recast_writes`; the designer's words, *answered*; the changelog's Warcry quote; the two 817s told apart; and `logs/land.out`, which the landing writes. It disclosed one `git status` in the repository, outside its brief's list — the repository, not a lane, which read clean after it.
- **Repair round 3** (`logs/r3.pred`, `logs/r3.out`, `logs/r3_*.log`): the build lane D rebuilt at 17:03:07 from the edit scripts with the fresh reader's mends — comments alone in `scripts/unit.gd`, `scripts/battle.gd` and `check_km.gd`; `baselines.json`'s `check_km` note; master §4.10's last sentence; the changelog's Warcry quote; the design note's lengthening sentence; and FOUND AT KP's first, fourth and fifth items in the state (531,947 B, 396 B more than run a1's tree). No code line moved, and the regenerated manifest holds the same 2,471 pins at the same lines. Six gates, as predicted: `check_parse` 276, `check_km` 87 (817, 98 and 22; 159 of 159 and 204; 37, 32 and 120), `check_ed` 18, `check_ij` 53, `check_jp` 33 and `check_da` 41, each with no failure, 17:03:46 to 17:04:21. The tree re-cloned from it as `lanes/E` (run a1's freeze kept as `lanes/E_a1.md5`); the two frozen trees differ in those eight landing files and nothing else the landing carries.
- **The run of record, a2** (`logs/a2.out`, `logs/a2out`; the prediction `logs/a2.pred`, written before the launch): **green but for the two carried**, as predicted: `check_cm_live` 13 / 5 and `check_gj` 70 / 1, their FAIL lines run a1's and KO's run of record's word for word; every target at run a1's count but one — `test_batch_an` 6,021 → 6,022 (unseeded, inside its band of 6,013 to 6,035); `check_km` 87, `check_parse` 276, `check_ed` 18, `check_da` 41, `check_jp` 33, `check_ij` 53 and `check_iu` 169, each with no failure; `check_hk` 170, `test_batch_bk` 131 and `test_batch_bg` 43 / 0 (its Communion roll 29.3%, run a1's 32.2%); the run harness's three gates 22 / 382 / 8; `check_map_screen` complete and `check_ct_map` 83; no `SCRIPT ERROR` or `Parse Error` in any of its 200 logs; **`check_de` 817 / 0, 0 notices, 199 of 199 recorded targets at their rows**. The prediction born 17:04:59, the tree frozen 17:04:59 to 17:05:01 (`lanes/E.md5`, 9,695 files), launched 17:05:06, done 18:26:57, exit 0.
- **The read-back after a2** (`tools/readback_kp.sh`, chained after the run; `logs/readback_a2.txt`, 18:27:03): the frozen tree at its 9,695 md5s, none differing; the player's 90 files at the md5s read at the open (`userdata_open_md5.txt`, 13:33:21), none differing; 623 user-data folders, as at the open; no reboot — the boot time, read whole, as at the open.
- **The listing** (`tools/listing_kp.sh`; the prediction `logs/lst.pred`, born 16:38:45, its note on run a2's tree added before the launch; `logs/lst`, `logs/lst.out`, its finishing time there): the fourteen gates that list `docs/reports` or read the newest report, on a clone of the run of record's tree with this report in, byte for byte as it lands — every one green at its run-of-record count: `check_jt` reads 200 reports, CW to KP, the newest ending on its closing block; `check_jr` §2's line-number ceilings held (the report carries none of its spellings, grepped before the launch).
- **The two ceiling readings**: `CLAUDE.md` 530,945 B at the open and at the close (KP wrote no rule there), 61.50 KiB under its
  580; `docs/state.md` 532,348 B at the open and 531,947 B at the close (−401: 2,839 B archived and 2,438
  written), **0.52 KiB under its 520**, not raised — FOUND AT KO and THE DRAFT AUDIT's census item archived.
- **The landing**: `tools/land_kp.py`, behind IW's hash guard: the 12 files of the landing tree's own diff from HEAD (`lanes/E`, frozen 17:04:59 to 17:05:01, `lanes/E.md5`; `tools/land_list_kp.txt`, `project.godot` aside, asserted equal to the diff), each copied only where the repository held HEAD's bytes and the tree's bytes were those the freeze recorded; its rows in `logs/land.out`; no gate's code names this report by its path; and this report last, after its landing check — no unsubstituted token, the last heading WHAT THE NEXT DECISION RECORD OWES, the four sections named.

## FOUND AT KP

- **ON A FLEETING FIGHT A ONE-TURN STATUS FADES BEFORE A BODY THAT HAS NOT ACTED ACTS** (the new text's reader; read at source,
  THE RECORD's FACTS): a clock ticks at the start of its bearer's turn, so a Warcry laid for one turn has gone before any of its
  bearers acts again (a blow struck off its bearer's turn, a counter's, can still carry it), and a one-turn Bewitch before its
  body acts. Lines that promise a buff's *next turn* or *a turn* — Arcane Surge's, Pivot's, Seeding Embers' — promise what a
  two-turn clock pays, and pay nothing here; `check_km` §10's census reads counts in figures and number words, not *a turn* or
  *next turn* (the fresh reader of this report). The log, like the chip, says the clock, *for 1 turn*. Whether
  Fleeting's floor should leave a status a turn to work is the designer's (a figure's rule); KP built only the words.
- **A HERO's OWN CARD STATES THE DATA's TURNS ON A FLEETING FIGHT, WITH NOTHING AFTER IT** (FOUND AT KO's second item, carried).
- **A CHIP's WORDS A CAST WRITES STATE THE TURNS ASKED**: the status words their handlers write — Reckless Abandon's, Berserk's,
  Battle Shout's, Shieldwall's, Split Shield's and Formless's among them — say the card's turns on a Fleeting fight (Berserk's
  *for 3 turns* where the fight lays one). Not fixed: KP's ask was the log.
- **A CAST's OWN LINE COUNTS FLEETING's CUT ALONE**: a Sanctity's turns reach the status door's own line, and Emberkeep's double
  the Burn line, which reads the clock; neither reaches a cast's own line. Two more lengthenings the door reads — The Whole
  Room's and Eternal Ground's permanences — have no writer in the game since the class trees went at FX.
- **A CLOCK SET WITHOUT THE DOOR IS NOT CUT**: Flamewave, Backdraft, Explosive Force, Stoke and Seeding Embers lengthen or
  refresh a clock past Fleeting through `update_status`, and Creeping Death reopens a wound to its uncut figure, written straight
  to its clock — a rule, not a word; the log says
  what they add.
- **EMBER DEBT's REFUND PAYS THE TURNS ASKED**: on a Fleeting fight the body burns 9, and Overburn refunds — and the Ember Leap
  halves — the 12 asked (`_overburn_refund(attacker, ed_turns)`). A figure's rule, the designer's.

## NEEDS A RULING — NO BALANCE QUESTION OPENS; TWO OF KP's OWN READINGS, TAKEN, NONE A FIGURE

0. **Answered and built: THE FLEETING LOG FIX** (the designer's pick of the two put, *"Fleeting log fix"*).
1. **EVERY LOG LINE THAT SAYS A STATUS's TURNS COUNTS FLEETING's CUT** (`laid_turns`): 98 lines, where FOUND AT KO named five.
   **The alternative**: the five. **Reversing it**: `_laid_words` returning the figure asked.
2. **A CAST's LINE SAYS WHAT IT LAID, NOT THE CLOCK STANDING** (Burn's total, Chilled's reset and the Open Line read the clock).
   **The alternative**: the body's clock. **Reversing it**: `_laid_words` reading the status's clock.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KP ran Lane B's floor. **What found KP's findings, by step**: the census found 98 lines where FOUND AT KO named five (KP's reading 1); the grown gate's HEAD arm read FOUND AT KO's first item off the game, the premises at source; the gate's first build found its own census floor guessed and a companion's clock unread, both mended in the gate; the first round of controls found Warcry never cast — the heroes' sweep walked no class pool, and was widened; the literal sweep found three of `check_ij` §2e's rows holding clauses KP changed, re-pointed; the new text's reader found three lines the census could not see, the door's count overclaimed, and a one-turn status fading before its bearer acts — FOUND AT KP's first item; the subset s1 found `check_da`'s two marks in the sweep, `check_jp`'s readout quoting the line KP moved, and an unseeded Communion roll drawn wide; the repair rounds found `check_da` §3b's returning helper and a type `check_parse` caught; the first run, a1, found nothing — its two reds KO's, their lines word for word; the fresh reader of this report found three claims HIGH, all this report's own, and six MEDIUM — the census blind to *a turn* and *next turn*, a one-turn Warcry's counter and master's sentence against KP's own reading among them — whose mends in the tree were built as round 3 and run in full again; and the run of record a2 found nothing — its two reds KO's and run a1's, their lines word for word.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KP ran Lane B's floor by KO's reading of it
   (`docs/instrument-rules.md`, *LANE B, CONTENT*): the log's words, no figure, aim or roll, `check_km` grown, with steps beyond
   the floor (§5).
2. **What was decided, and what is out of scope** — the Fleeting log fix, the designer's pick. **Out of scope at KP**: every
   figure; Fleeting's floor, a hero's own cards, a chip's words, a cast's line under a Sanctity, a clock set without the door,
   Ember Debt's refund (FOUND AT KP); the fresh balance read,
   put again as the recommendation at KP's close. **Still open, the designer's**: KJ's RULINGS OWED items 1–8; the readings KK
   to KP; KI's item 1; the two look-list rows left NOT YET (FOUND AT KF).
3. **What it was written from** — the designer's words in conversation (`RECORD_KP.md`); FOUND AT KO; `docs/reports/KO.md`; the
   census of the log's calls (`logs/log_census_head.tsv`); every fact about the code as a file and a function, with a quoted
   line where one decides it (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of KP's own stands open; its two readings are taken by KP and stay the
   designer's to confirm (NEEDS A RULING).
5. **Not to get wrong**: **a duration's count is `laid_turns`** — a new line that says a status's turns reads it, and `check_km`
   §10's census reds one that states its count in figures or number words and does not (a bare count with no *turn*, and *a
   turn* or *next turn*, it cannot see); **a summary line reads the caster**, which is right only while Fleeting stamps every body
   alike; and **`docs/state.md` stands under a KiB below its 520 KiB** — the next batch archives what is closed before it writes.
