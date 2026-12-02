# Batch KR — The Ash-Wrought Tyrant, Built to Its Strategy: Break the Verdict

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KQ landed (`39f2dce`), its closing message laid KQ's three balance
questions before the designer. The designer answered *"dont worry about balancing ,we need to get all the core
systems in before we do any balancing"*. A survey of the systems ruled and not built recommended boss strategies, and the
next-step box put two buttons; the designer answered *"Boss strategies"*. `CLAUDE.md`'s boss block (JW §0) names the
Ash-Wrought Tyrant first among the bosses owed, and a boss's strategy is the designer's, so it was put with options before any
edit, KE's way; the designer picked *"Break the Verdict (Recommended)"*. Their words, and the option's preview as selected, are
kept verbatim in `RECORD_KR.md` (KR's work folder). KR declares **Lane A**: a new mechanic and a new gate.

**THE VERDICT: DONE — THE DESIGNER's PICK BUILT: THE ASH-WROUGHT TYRANT's VERDICT STRIKES EVERY ALLY, HE IS OVERHEATED WHILE IT IS DECLARED AND TAKES 50% MORE BREAK DAMAGE, AND A BREAK SPENDS IT; `check_kr` HOLDS IT (58 CHECKS); THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 821 / 0 OVER ITS 200 RECORDED TARGETS, AND EVERY STEP OF LANE A's FLOOR RUN (§5). BALANCE WAITS, THE DESIGNER's WORD: NO FIGURE MOVED BUT THE ONE THE DESIGNER PICKED, AND NO BALANCE QUESTION OPENS.**
- **The Tyrant's question, built** (§1): Tyrant's Verdict lands on every ally — each hero and each companion, the game's area blow for the
  option's *every hero* (KR's reading 9) — and while it is declared the Tyrant is **Overheated**, a display chip, and takes 50% more Break damage (the designer's figure). A Break throws
  the Verdict away, as it throws away any declared move, and **spends it**: its cooldown starts and its cost is not paid, so the
  Tyrant cannot declare it again on the turn it lost. Its damage, Break damage, cooldown, cost and Sunder are as they stood.
- **The bot answers** (§2): its mark takes an Overheated body first where one is pickable — a POLICY, DV39 in the bot census.
- **`check_kr` holds it** (new, 58 checks): the data, the Break door driven, the chip at the one funnel, the spend, the blow on
  every living ally, the bot's mark, `CLAUDE.md`'s record, and the player's files. Sixteen controls each red what they break,
  and HEAD's copies of the two gates KR repaired red on KR's tree.
- **Balance waits until the core systems are in** — the designer's word, recorded in `CLAUDE.md`'s DO NOT ASK block (inside KA's
  bullet) and in `docs/state.md` (KR's RULINGS OWED, item 0): KQ's three questions and KP's two are parked, not owed, and every
  other balance item the state called owed with them.
- **The sim tests the code, not the figures** (§3): no script error in 1,200 battles over four arms; the Verdict on every ally doubles the heroes' falls with the Tyrant forced beside two escorts, and with it back on one ally every figure returns to HEAD's. Whether the Breaks the warband takes moved is inside what 300 unseeded battles an arm can see.

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`39f2dce`) before any edit (`report/premises.md` in KR's work folder), with the rows the readers settled after it (the wind-up, the amplifier's copies, the Raise's clear).

| Claim (the record's, or the plan's) | At source | Holds |
|---|---|---|
| The Tyrant is the Scarlands' boss: 370 health, a damage boss, four moves — Cinder Cleave, Immolating Wave, Tyrant's Verdict, Rally — and no strategy of its own | `scripts/run_state.gd` `ZONE_DEFS`: *"scarlands": {"name": "The Scarlands", "boss": "ash_tyrant", "roster": 2}*; `data/enemies.json` `ash_tyrant` | yes |
| JW §0's block names it owed | `CLAUDE.md`: *THE ASH-WROUGHT TYRANT AND THE ICEWROUGHT TITAN ARE TO BE REVISITED THE SAME WAY — RULED, NOT BUILT.* | yes |
| The Verdict strikes one hero: 44 damage, 40 Break damage, Sunder for 2 turns at 70%, cooldown 2, 20 Rage, delay 4.0, no description | `data/enemies.json` `ash_tyrant`'s third move | yes |
| A Break costs the body its next turn and throws away the move it declared, then it declares again (the option's *KEPT* line) | `scripts/battle.gd` the turn loop: *if u.broken_pending: … _discard_intent(u, "broken") / _declare_intent(u)* | yes |
| The option's window is Batch V's wind-up (the plan's first reading: `special` *windup*, a raise turn and a landing turn) | the option's own mechanism line: *"Like every move, it shows in his intent a turn before it lands"* — the ordinary declaration; Batch V's would add a turn, double the move's delay and stretch Overheated over two gaps (the blocks' reader, H1) | **no — built as an ordinary declaration** (KR's reading 2) |
| Hard control lands on a boss only once it is Broken | `docs/combat-rules.md` *HARD CONTROL LANDS ON A BOSS ONLY ONCE IT IS BROKEN* (CR §1); Pommel Strike's Perfect stun is its one exception | yes — so a stun can throw the Verdict away too, unspent (KR's reading 4) |
| Every Break damage a body takes passes one door: `take_hit`'s `pressure_add`, scaled by 100 / Constitution, then Breaking Darkness, then the reducers (Ward, Devoutness, Hold the Line, Muffled, Bulwark, Deadened, Immovable) | `scripts/unit.gd` `take_hit`; the meter's only `+=` is *pressure += pressure_add* | yes — of the reducers only Muffled and Deadened ever reach an enemy |
| Breaking Darkness is the one amplifier of the Break a body takes | four copies at HEAD: `unit.gd` *THE ONE PLACE BREAK DAMAGE IS EVER AMPLIFIED*; `battle.gd`, on its constant, *THE ONE PLACE BREAK IS EVER AMPLIFIED*; `classes.gd`, a comment above the card, *NOTHING IN THE GAME HAS EVER AMPLIFIED BREAK DAMAGE*; master's row, *the one effect in the game that makes an enemy take Break damage harder* | **true at HEAD, made false by KR** — the four reworded (§4) |
| The Tyrant's Constitution is 160 | `data/enemies.json` `ash_tyrant.constitution` | yes — a blow carrying 40 Break damage lays 25, and 38 Overheated |
| Every write of a declaration reaches `_refresh_intent_plate` | `battle.gd` `_declare_intent` (each branch), `_discard_intent`, the wind-up's cast and landing | **all but one** — the Raise's arm (`malice_raise`) clears a fallen body's declaration with *target.intent = {}* and no refresh; no Overheated body meets it (the fresh reader) |
| A new ability field must be declared: `Ability.make` sets each key with `set()`, which drops one the class does not declare | `scripts/ability.gd` `make`: *for key in d: a.set(key, d[key])* | yes |
| A card reads its figures through tokens, `@path` its own fields | `scripts/classes.gd` `resolve_figures`, `figure_value` | yes |
| A display chip is not a status: nothing ticks, dispels, cleanses or counts it | `unit.gd` IG §1; KE's Rootbound chip | yes |
| The bot's mark — Broken first, then lowest health — passes through `_bot_mark_pool` | `battle.gd` `_bot_mark_pool` (KE, DV38) | yes |
| Cooldowns tick at the top of a body's turn, before the Broken branch | `battle.gd` the turn loop: *u.tick_cooldowns()* above *if u.broken_pending:* | yes — so a cooldown started in the Broken branch counts from the next turn, as a cast's does |
| The designer deferred every balance decision until the core systems are in | the designer's words, `RECORD_KR.md` item 1 | yes |

## §1 — OVERHEATED: THE TYRANT's QUESTION

**The question the option asks**: *when do you spend your Break damage?* The Verdict is the Tyrant's big blow; it shows in his
intent a turn before it lands, and in that window he is easier to Break. Save Break damage for the window, Break him, and the
Verdict never lands. Spend it early, or ignore his intent, and it lands on everyone.

- **The data** (`data/enemies.json`): the Verdict gains `"aoe": true` (an enemy's area blow strikes every ally, the companions
  with the heroes), `"overheat": 0.5`, and a description read through a token: *While it is declared, the Tyrant is Overheated
  and takes {=@overheat\*100}% more Break damage. Breaking the Tyrant throws the Verdict away until it is ready again.* No
  `special`: it is declared and resolved as every move is.
- **The field** (`scripts/ability.gd`): `var overheat := 0.0` — the share more Break damage the move's body takes while the move
  is declared. 0 on every move but the Verdict.
- **The door** (`scripts/unit.gd` `take_hit`): after Constitution and after Breaking Darkness, above every reducer —
  *var oh_share := overheat_share()* / *if pressure_add > 0 and oh_share > 0.0:* / *pressure_add += int(round(pressure_add \*
  oh_share))*. `overheat_share()` reads the declared move off the one declaration store, `intent`, and is 0 for a hero. The two
  raises compound, each rounded where it is applied; Muffled and Deadened still answer it. It is not booked through
  `_credit_bd`, as Breaking Darkness's is not.
- **The chip** (`battle.gd` `_sync_overheat`, called at the top of `_refresh_intent_plate`, the one funnel every write of a
  declaration passes, above its sim and empty-declaration returns): a display chip *Overheated*, its tag the move's own figure
  (*+50%*), its words naming the move and the figure, laid as the move is declared and lifted as the declaration is re-read on
  the Tyrant's turn, thrown away or replaced. A change is logged once. Re-validation clears the declaration at the top of the
  body's turn, so Overheated never covers the blow itself.
- **The spend** (`battle.gd` `_discard_intent`): *if cause == "broken" and dc_ab is Ability and (dc_ab as Ability).overheat > 0.0
  and not debug_cooldowns_off:* / *u.start_cooldown(dc_ab)* — the turn's own tick has already run, so the cooldown counts from
  the next turn as a cast's does; the cost is not paid. The log says *Tyrant's Verdict is thrown away (Broken) — it waits until it
  is ready again*. A stun throws it away unspent, as any declared move; a stun or freeze on the Broken Tyrant takes its turn
  before the Broken one (the turn loop's stunned and frozen branches stand above it), so he may declare the Verdict again
  there, and the Broken turn spends it — it still does not land.
- **What did not move**: the Verdict's damage 44, Break damage 40, Sunder 2 turns at 70%, cooldown 2, cost 20 Rage and delay 4.0;
  the Tyrant's other three moves; every other body. On every ally JI's line reads the Verdict at 4.11 where it read 1.03 on one,
  its band held at 2 — a figure, parked with the deferral (KR's RULINGS OWED, item 8).

## §2 — THE BOT ANSWERS (DV39)

`battle._bot_mark_pool` narrowed the bot's mark to the bodies not held by Rootbound (KE); it now narrows that pool again to an
Overheated body where one is pickable — *var hot := pool.filter(func(e): return e.overheat_share() > 0.0)* / *return hot if not
hot.is_empty() else pool* — read off the body, never off the chip. A player reading the chip would Break the Tyrant before his
move comes, so the bot does: a POLICY, one row of the bot census (`docs/reports/IU-bot-divergence.tsv`, DV39). Its reach is the
mark's only: a drafted card's own aim reads the lowest-health body, an Overheated body outranks a Broken escort, and the bot
never holds its Break back for a declaration (FOUND AT KR).

## §3 — THE SIM, A CODE TEST

**A code test, never a figure** (`CLAUDE.md`, KA's bullet: the sim tests the batch's code and decides no figure; balance is
parked). `tools/sim_kr.sh` in KR's work folder, its prediction `logs/PREDICT_SIM.md` written 13:47:45 before the launch: 300
standalone battles an arm, the Tyrant forced beside two Scarlands escorts (`DOD_SIM_ENEMIES=ash_tyrant,shaman,ashblade`) — a forced
lineup carries no combo, so not the Boss Escort's Loyal Retinue, which the plan's theme run would have drawn (the blocks' reader's L6),
and the theme run would have drawn the Hollow Crown beside the Tyrant from the same roster;
the standard party (Berserker, Cryomancer, Devout, Beastmaster), the Warden rung, unseeded — so each figure carries its own noise,
and the gaps are read, not the levels. Four arms, one after another, 13:51:37 to 13:57:21 (`logs/sim.out`, `logs/sim/`):
**head**, HEAD on a clean clone; **kr**, KR's candidate; **nobot**, KR less the bot's mark (control K12's patch); **noaoe**, KR with
the Verdict on one ally again (control K2's patch).

| arm | won | rounds a battle | heroes' falls a battle | survivors' health | damage the warband deals a battle | Breaks on the warband a battle | Breaks on the heroes a battle | declarations thrown away by a Break |
|---|---|---|---|---|---|---|---|---|
| head | 300 of 300 | 10.2 | 0.61 | 85% | 537 | 1.22 | 2.40 | 16 of 5,514 |
| kr | 298 of 300 | 10.7 | 1.21 | 68% | 778 | 1.36 | 5.14 | 18 of 6,256 |
| nobot | 300 of 300 | 10.6 | 1.15 | 67% | 778 | 1.32 | 5.09 | 11 of 6,177 |
| noaoe | 300 of 300 | 10.2 | 0.57 | 86% | 524 | 1.26 | 2.25 | 13 of 5,438 |

- **The code does what it says, and breaks nothing the sim can see**: no `SCRIPT ERROR` or `Parse Error` in any arm's log, no
  stalemate. The prediction's direction held for the area blow (the warband's damage and the heroes' falls up) and for noaoe
  (each back to HEAD's); it gave none for the heroes' Breaks.
- **The area blow is what moves the fight.** On every ally the Verdict lifts the warband's damage 537 → 778 a battle, the heroes'
  falls 0.61 → 1.21 and the Breaks they take 2.40 → 5.14 (its 40 Break damage now lands on each ally); with the Verdict on one ally
  again every one of those is back at HEAD's (524, 0.57, 2.25).
- **Overheated, the spend and the bot's mark cannot be seen here.** The prediction called the Breaks on the warband UP from
  head to kr and DOWN from kr to nobot, and they moved that way — 1.22, 1.26 (noaoe), 1.32 (nobot), 1.36 (kr) — but read as a
  count whose spread is its mean, one arm's figure carries a standard error of about 0.07 a battle and a gap between two about
  0.09, so the largest gap, 0.14, is about one and a half: a tie (IP §0.4), and the sim confirms neither. A declaration thrown
  away by a Break is rare in this fight in every arm, 11 to 18 in 300 battles, so the spend fires seldom; `check_kr` §4 drives it
  directly, and `check_gp`'s live walk in recon 1 met it once — six Verdicts declared, one Broken, *…Tyrant's Verdict is broken
  off — it waits until it is ready again* (recon 1's wording, since *… is thrown away (Broken) …*).
- **A balance reading this is not**: 298 of 300 won and the falls doubled are figures for the designer once balancing opens
  (TO WATCH IN PLAY's Verdict row carries them).


## §4 — WHAT ELSE MOVED

- **`CLAUDE.md`**: the boss block's Tyrant bullet — *IS THE THIRD BUILT TO IT (KR; …) — A BREAK CHECK*, every ally, the spend
  credited as KR's reading; the owed bullet now *THE ICEWROUGHT TITAN IS TO BE REVISITED THE SAME WAY — RULED, NOT BUILT*, with
  the Hollow Crown; and the deferral, folded into KA's bullet in DO NOT ASK as continuation lines (a new last bullet would have
  broken the three *the last bullet below* pointers above it — the new text's reader).
- **Breaking Darkness's claim, four copies**, false since KR: `unit.gd`'s comment now reads *ONE OF THE TWO PLACES THE BREAK A BODY
  TAKES IS AMPLIFIED — Overheated, below, is the other, a body's own (KR); You Break Harder raises what a hero deals, before
  this door*; `battle.gd`'s, on the constant, *ONE OF THE TWO PLACES THE BREAK A BODY TAKES IS AMPLIFIED (Overheated, a body's
  own, is the other: KR)*; `classes.gd`'s comment above the card credits the claim to CE, *CE's READING WAS THAT NOTHING IN THE
  GAME AMPLIFIED BREAK DAMAGE (the Tyrant's Overheated came at KR)*; and master's row, *the one effect a hero lays that makes an
  enemy take Break damage harder … the Ash-Wrought Tyrant's own Overheated aside*.
- **`docs/master.html`**: the Tyrant's row; a paragraph, *The Scarlands: Break the Verdict*; §4.4's Break sentence; Breaking
  Darkness's row; the stamp. **`docs/changelog.html`**, **`docs/design-notes.md`**: KR's entries.
- **`docs/state.md`**: KR's RULINGS OWED first, with the deferral as item 0; FOUND AT KR; KQ's and KP's questions parked, with
  GP's, GU's, HP's and JZ's balance items; RULED AND NOT BUILT's boss bullet; TO WATCH IN PLAY and the look-list; the bot
  population (DV39); a CROSS-TARGET SUPERSESSIONS row (`check_jq` §5); COOLDOWNS' Verdict line; the twenty-fourth display chip;
  the rules tally (HELD 326, NONE 282); the WHERE. **Archived** to `DoD-archive/state-archive.md`, under *ARCHIVED AT KR*: KD's,
  KF's and KG's RULINGS OWED, struck, 10,991 B — in the archive's own words, *KD's six readings taken and its structure and figures
  ruled by the designer; KF's and KG's item 0 answered by the designer and built …, every reading taken*.
- **The censuses of record**: `IU-rules-census.tsv` (JW-003 re-read; KR-001, the Tyrant built, HELD; KR-002, the deferral,
  NONE); `IU-bot-divergence.tsv` (DV39); `JO-held.tsv` (the Verdict's row).
- **Gates repaired to intent** (each two-armed, §5): `check_jw` §0's `BUILT_BOSSES` gains the Tyrant; `check_jq` §5's field
  digest sets `overheat` aside, the one new field and no blind spot (a second still reds). **Rows**: `check_parse` 276 → 277;
  `check_kr` new; **`check_gp` 452 → 441** — its seeded road meets the Tyrant in zone 2 and reads as KQ's, entry for entry, until
  the first blow on the Overheated Tyrant, so every die after that fight moves: its no-engine arm was offered 45 cards where KQ's
  was offered 56, one check a card. `check_gj`'s carried red keeps its meaning with new figures (*the card says +166 gold and the
  purse moved 186*, where KQ's said 179 and 199). The pin manifest regenerated (2,475 pins).

## §5 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step, in the order the work
folder's times bear out (`PROGRESS.md` and the files' own times):
- **The push check**: `origin/class-merge` at `39f2dce`, local HEAD, no tracked change, at 11:26:44 (`push_open.txt`);
  and again before the landing: `origin/class-merge` at `39f2dce`, local HEAD, at 15:58:56, after the run of record and its read-back, no tracked file changed (`logs/push_preland.txt`).
- **The readings at the open** (11:26:45): the player's 90 files by md5 (`userdata_open_md5.txt`), 623 user-data folders, the
  boot time (`boottime_open.txt`). The player's folder is read only for those md5s and that count: nothing written or launched
  there.
- **The routing of record before any edit** (`docs/reports/KR-routing.md`): the subjects (`report/subjects.md`), `route.py` on
  HEAD's state at 11:29:08, taken 11:29:29 (`route/.taken`) — 28 matched rows, 14 blocks named by the record, 15 core, 54 blocks
  cut, 232,928 B of the state's 532,072 (`route/route_cut.md`, 232,953 B with its header line); the first lane edit at 11:59:16 (`logs/.first_lane_edit`). The index's upkeep: 19 of
  179 rows touched, two new, three gone with the archive.
- **The premises at source** (THE RECORD's FACTS above; `report/premises.md`, 11:31:09).
- **The blocks' reader before the first lane edit** (`report/blocks_reader.md`, 11:56:17): **5 HIGH, 9 MEDIUM, 11 LOW**. Its
  HIGHs, each taken before a line reached a lane (`report/plan.md`, REVISION 1): H1 the wind-up was not the option's mechanism —
  built as an ordinary declaration; H2 the chip's sync at the top of the funnel, above the sim's return; H3 and L1 fell with H1;
  H4 four copies of *the one place Break is amplified*; H5 the state's room measured and an archive named. Its MEDIUMs and LOWs
  are taken or in FOUND AT KR, but one: L6, the sim on the Boss Escort's theme — the sim forced its lineup instead (§3 says
  what that leaves out).
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_kr.py`, `gates_kr.py`, `docs_kr.py`, `state_kr.py`,
  `fill_kr.py` and the fragments), every anchor asserted once, the tree built fresh from a clean clone each time
  (`tools/build_kr.sh`); the landing behind the hash guard (below).
- **A new gate**: `check_kr`, 58 checks in eight sections; `run_battery.sh`, `baselines.json` and `check_parse`'s row carry it.
- **The new text's reader** (`report/new_text_reader.md`, 12:28:38): **2 HIGH, 6 MEDIUM, 10 LOW**, all taken into the scripts.
  Its HIGHs: *every hero* where an enemy's area blow strikes every ally, companions too (the card, the gate's §5 and the
  documents re-worded, the card cut to its rule); and the deferral written as a new last bullet of DO NOT ASK, which broke the
  three *the last bullet below* pointers above it (folded into KA's bullet). Its MEDIUMs: FOUND AT KR's direction and sim
  figures, the spend credited as KR's reading, the spend's log line, the archive's reason.
- **The close-read** (`report/close_read.md`, 12:32:25, the 116 blocks KR did not open, against KR's finished work): **1 HIGH,
  4 MEDIUM, 8 LOW**. Its HIGH: the first archive took THE TEST TREE AS OF EF, whose instructions are live — kept, and KD's RULINGS
  OWED archived instead. Its MEDIUMs: Called Shot's Break printed before the door is live (FOUND AT KR's first item), every recorded sim
  figure predating KR's Verdict (FOUND AT KR's second), the other balance items the state called owed now named parked, two
  index rows not routed, DV39 in the bot population. Its LOWs: the
  twenty-fourth display chip, the rules tally, RULED AND NOT BUILT's KL clause, Immovable, the sim's reading in TO WATCH (taken
  after the sim), a seeded road owed a FOUND line (taken after recon 1), the preamble's *Last rewritten* line, left —
  `check_jb` reads it; and `KR.md` absent from the frozen tree its citations name, which lands with the report. The routing record's third list carries the blocks it found.
- **The literal sweep** (`tools/litsweep.py`, IU's): first on b2 before the readers (`logs/litsweep_b2.tsv`): LOST 9, all from
  the state's first archive, none read from the state; then on the rebuilt candidate over the 21 files it changes
  (`logs/litsweep_b1.tsv`, `logs/landing_files_b1.txt`): 30,993 literals, **LOST 4** — *Overcharge*, *resume_scene*,
  *scarlands*, *Avalanche Maul*, each from the three archived blocks, and no holder reads any of them from the state (card and
  kind names, `run_state.gd`'s body, runtime zone ids); GAINED 721 (419 in `check_kr.gd`, 256 in the routing record), and the
  five new since b2's sweep each benign — `check_ir` §1b's absence of *ally* reads hero cards' descriptions, not the table KR
  touched. On the final tree (`logs/litsweep_final.tsv`, 14:28:41): LOST the same 4; GAINED 722, the one new
  string the state's *EVERY ALLY*, which `check_ir` holds only as a card description's words; and the routing record re-written
  after it (`logs/litsweep_routing.tsv`) gains *found*, a dictionary key or a message's word in each of its five holders.
- **Recon 1** (`logs/r1.out`, `logs/r1out`; the prediction `logs/PREDICT_R1.md`, born 12:21:05, before the readers' mends): the
  whole battery on the first full build, 12:21:05 to 13:42:52, exit 0. **Green but the two carried and two reds**: `check_gp`,
  named at risk, FELL 452 → 441 with no failure — its seeded road meets the Tyrant in zone 2 (FOUND AT KR), its row moved; and
  `check_iu` §8, predicted green and not — that tree's routing record predated the close-read's list, so its third list was
  empty, and the rebuild carries it. `check_cm_live` 13 / 5 and `check_gj` 70 / 1, the carried two: `check_cm_live`'s FAIL lines KQ's word
  for word, `check_gj`'s the same failure with new figures (+166 / 186 where KQ's read +179 / 199 — predicted, its Bell on a
  road through the Scarlands). As predicted: `check_parse` 277, `check_kr` 58 / 0, `check_jw` 62, `check_jq` 67, `check_ji` 109,
  `check_jo` 54; `check_go` 369, at KQ's (it was named only as able to move); `check_iu` 185 with its one red; `check_de` 821 / 2,
  the two — where the prediction gave about 817 + 4 and no failure unless a recorded row fell. No `SCRIPT ERROR` or `Parse Error` in any log.
- **The controls** (`tools/ctl_kr.py` and `ctl_kr.sh`, each arm on its own clone): **round 1** on an earlier build of `lanes/r1`,
  before recon 1's (`logs/ctl/`, `logs/PREDICT_CTL.md`, 12:16:34; the arms 12:16:39 to 12:19:30): 15 of 16 bit; K3 — the field undeclared — threw in `check_kr` §1, which read
  the field directly; §1 now reads it with `get`. **Round 2** on the rebuilt candidate (`logs/ctl2/`, `logs/ctl2.out`,
  `logs/PREDICT_CTL2.md`, 13:45:50 to 13:50:31): **18 of 18 bit**, each gate red with the words its arm names — K1 the share
  moved, K2 the area off, K3 the field undeclared, K4 the door's raise gone, K5 the raise below Muffled, K6 a hero taking the
  share, K7 the sync below the sim's return, K8 the chip never lifted, K9 the tag a literal, K10 a Break not spending, K11 a stun
  spending, K12 the bot's mark ignoring the chip, K13 the Tyrant back in the owed bullet, K14 `check_jw`'s repair (the bullet no
  longer saying built), K15 `check_jq`'s repair (a second new field still reds), K16 the Sunder's chance set to 0; and **the
  two HEAD arms**: HEAD's `check_jw` on KR's tree reds *Ash-Wrought Tyrant (not in a bullet marked RULED, NOT BUILT)*, and
  HEAD's `check_jq` reds *§5: a field was added to Ability* — each repair is what keeps its gate green. The prediction missed
  one thing: K3's 56 throws, from the game's own reads of the removed field (`unit.gd`'s `overheat_share`, `battle.gd`'s
  `_discard_intent`) and the gate's own, a read in §2 and a write in §3; its §1 reds by its words, without a throw. **Round 3** on the final tree (`logs/ctl3/`, `logs/ctl3.out`,
  `logs/PREDICT_CTL3.md`, to 14:27:43): 18 of 18 bit, every count round 2's, K3's 56 throws as predicted.
- **The sim** (§3).
- **All the positional reads** (`tools/pos_*.py`, KM's; `route/pos/`): 489 — the passes cleared 160 on the rebuilt candidate
  (SAME BY HUNK 146 after the strict pass, SAME BY WINDOW 6, LINE-SHIFT BY WINDOW 5, SAME BY OCCURRENCE 3) and sent 329 to two
  readers on a frozen copy (`lanes/read1`) against HEAD (`route/pos/reader_a.tsv`, 165; `reader_b.tsv`, 164):
  **STANDS 196, LINE-SHIFT 90, IN-PLACE 43, OFF-SUBJECT 0,
  UNPORTED 0** (`route/positional_kr_a.tsv`: 103, 43, 19; `_b.tsv`: 93, 47, 24; their replies saved as they arrived beside
  them). The IN-PLACE are the master stamp windows reading KR, the newest changelog entry, design note and archive cut now KR's,
  `check_is` §5's index with KR's rows, and the sweeps that now also walk `check_kr.gd` — each still asking its question there;
  the runtime reads (105) were cleared from their writers, not run: no fixture but `check_hz` §1a's census declares the
  Verdict, and that hover still opens on the move's name. **Soft spots the readers named**, each on its subject today:
  `check_gw` §2 at its shape ceiling (96 of 96, `check_kr` adds none); two index rows at exactly 400 B; `check_hu` §4a's
  counter regex matching the Overheated tag, dropped only for its leading *+*; `check_hz` §1a's line 0; and `test_batch_bl`'s
  intent slice, which now holds `_discard_intent`'s spend — a figure written there later would read as intent arithmetic.
  **From the readers' tree to the final one** (`docs/state.md` and the routing record moved): 481 read nothing that moved,
  1 stood by window, 5 by hunk, 1 by occurrence and 1 by its own needle — none left for a reader
  (`route/pos_final_verdict.md`).
- **The subset s1** (`tools/subset_kr.sh`, three clones of the candidate built at 13:58:42 — the code the run of record
  runs, the final tree differing from it in `docs/state.md` and the routing record alone; `logs/s1/`, `logs/s1.out`; the prediction `logs/PREDICT_S1.md`): the battery's targets less
  `check_gp`, `check_de`, the two scene targets and the run harness — 198, to 14:34:27. Every count recon 1's (168 from the
  summary, 30 read from their logs, the summary missing two count forms), `test_batch_an` 6,023 inside its band, the two carried
  as recon 1's, no `SCRIPT ERROR` or `Parse Error` — **and one red the prediction did not name**: `check_iu` §8, a line of the
  routing record's third list (THE TEST TREE) carrying no ROUTED / NOT ROUTED. The routing had matched that block's row (*new
  gate*), so the line says ROUTED; `check_iu` on the final tree read 185 / 0 (`logs/iu1.log`).
- **The fresh reader of the assembled report** (`report/fresh_brief.md`; its reply `report/fresh_read.md`): **4 HIGH, 5 MEDIUM, 12 LOW**, read on the report as first assembled and
  its frozen tree (`lanes/read2`), before the run of record; each checked at source and mended before the final build. Its
  HIGHs: FOUND AT KR's last item was false — a dead body's display chips go with it (`unit.gd` `_die`: *display_chips.clear()*),
  and recon 1's log shows no lift line — so the item is gone from the report and the state; recon 1's second red was called
  *named at risk* where the prediction had it green; reading 5's alternative claimed a larger raise where the door's steps only
  multiply, so the raise's place moves rounding alone; and the boot-time reading cited at a path the read-back would also have
  read empty — both re-pointed. Its MEDIUMs: a stun or freeze on the Broken Tyrant takes its turn first (said in reading 4 — he
  may declare the Verdict again there, and the Broken turn spends it); the option's *every hero* built as every ally (reading 9,
  in the report and the state); the sim's forced lineup carries no combo (§3, TO WATCH); the cut's size given three ways; and the
  player's folder *not opened* where its md5s are read. Its twelve LOWs are mended: each copy of the amplifier claim quoted as it
  stands, K3's throws, the first controls' tree, KP's questions not in the record, the readings' count, the spend's own read, the
  Raise's unrefreshed clear, two close-read items unlisted, the archive's reason in its own words, the sim's prediction, Called
  Shot's line (in the state too), and K16.
- **The pre-run, the run of record** (`lane.sh battery`): (`logs/run.out`, `logs/rout`; the prediction `logs/PREDICT_RUN.md`, born 14:36:12, before the freeze and the launch; read target by target against recon 1, `logs/r1.out`): **green but for the two carried**, as predicted: `check_cm_live` 13 / 5, its FAIL lines KQ's run of record's word for word, and `check_gj` 70 / 1, *the card says +166 gold and the purse moved 186*, recon 1's word for word (KQ's read 179 and 199; FOUND AT KR). Every target at recon 1's count but recon 1's two reds, both mended before the run — `check_iu` 185 / 1 → 185 / 0 (§8: the routing record's 28 matched rows, 15 core, 9 misses) and `check_de` 821 / 2 → 821 / 0 — and three unseeded inside their bands: `test_batch_an` 6,015 → 6,022, `test_batch_bk` 130 → 131, `check_hk` 168 → 170. `check_gp` 441 (its moved row), `check_kr` 58, `check_parse` 277, `check_jw` 62, `check_jq` 67, `check_ji` 109, `check_jo` 54 and `check_go` 369, each with no failure; `test_batch_bg` 43 / 0; the run harness's three gates 22 / 382 / 8; `check_map_screen` complete and `check_ct_map` 83; no `SCRIPT ERROR` or `Parse Error` in any of its 201 logs; **`check_de` 821 / 0, 0 notices, 200 of 200 recorded targets at their rows**. The prediction born 14:36:12, the tree frozen 14:36:18 (`lanes/b1.md5`, 9,728 files), launched 14:36:21, done 15:58:07, exit 0; every line the prediction gave held.
- **The read-back after the run** (`tools/readback_kr.sh`): chained after it (`logs/readback.txt`, 15:58:13): the frozen tree at its 9,728 md5s, none differing; the player's 90 files at the md5s read at the open (`userdata_open_md5.txt`), none differing — the tool's own line printed *differing: 180*, its two lists written in two path forms (the open's from inside the folder, the read-back's whole), and set side by side in one form the 90 paths and every md5 are the open's (`logs/readback_note.txt`); 623 user-data folders, as at the open; no reboot — the boot time, read whole, as at the open.
- **The listing** (`tools/listing_kr.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen
  tree with this report in): the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`, its finishing time there: the fourteen gates KQ's listing ran, and `check_kr`, on a clone of the run of record's tree with this report in, byte for byte as it lands — every one green at its run-of-record count: `check_jt` reads 202 reports, CW to KR, the newest ending on its closing block; `check_jr` §2's line-number ceilings held (the report carries none of its spellings, grepped before the launch).
- **The two ceiling readings**: `CLAUDE.md` 530,945 B at the open and 532,461 B at the close, under its 580 KiB;
  `docs/state.md` 532,072 B at the open and 528,977 B at the close, 3.42 KiB under its 520 KiB, not raised — KD's, KF's and
  KG's RULINGS OWED archived (10,991 B) and 7,896 B written.
- **The landing** (`tools/land_kr.py`, behind IW's hash guard): the 21 files of the frozen tree's own diff from HEAD (`lanes/b1`, frozen 14:36:18, `lanes/b1.md5`; `tools/land_list_kr.txt`, `project.godot` aside, asserted equal to the diff), each copied only where the repository held HEAD's bytes and the tree's bytes were those the freeze recorded; its rows in `logs/land.out`; no gate's code names this report by its path; and this report last, after its landing check — no unsubstituted token, the last heading WHAT THE NEXT DECISION RECORD OWES, the four sections named.


## FOUND AT KR

- **CALLED SHOT's BREAK PRINTS THE BREAK IT SENDS, NOT WHAT LANDS**: its float reads the figure handed to `take_hit`
  rather than its `bd`, and the `_stat_bd` ledger books what is sent — the shape IA §0.6 rules out, Constitution's since before
  KR: on the Tyrant 30 prints where 19 lands, 29 Overheated. Bruising Guard, Sundering, Spite and the Bone Breaker trap print the
  same way and are dormant (no writer).
- **EVERY WHOLE-RUN SIM FIGURE ON RECORD MET THE SINGLE-TARGET VERDICT**, KQ's re-take among them: the Scarlands' boss fight
  changed at KR, so a run figure taken before reads a different fight there. Balance, parked with the deferral.
- **A WIND-UP's PLATE SAYS IT LANDS IN ONE TURN AT ITS DECLARATION**, and it lands two of its body's turns later — Skullsplitter's
  and Siege Stone's since before KR (the blocks' reader); the Verdict is no wind-up.
- **FEINT ON AN AREA BLOW**: an enemy's area blow strikes every ally whatever its aim, so a Feint against the Verdict is spent and
  its line says it found another body; before KR it turned the single-target Verdict onto the escort.
- **OVERPRESSURE WOULD READ THE RAISED FIGURE**: its field has no writer, so it is dormant; written, its overflow would read the
  Break Overheated raised.
- **DV39 IS THE MARK's ONLY**: a drafted card's own aim reads the lowest-health body, an Overheated body outranks a Broken escort
  body, and the bot never holds its Break back for a declaration.
- **ON RUIN A ZONE BOSS FIGHTS UNDER A FIXED MODIFIER**: under Deadened no Break lands, so the question has no answer; under the
  Long Silence the Verdict comes once. Balance, parked with the deferral (KR's RULINGS OWED, item 0).
- **EVERY SEEDED ROAD THAT MEETS THE SCARLANDS' BOSS RE-ROLLED** (KR's recon 1, `logs/r1out` in KR's work folder): the Verdict
  strikes every ally and the Tyrant is Overheated while it is declared, so every die after the first Tyrant fight a road meets
  moves. `check_gp`'s row fell 452 → 441 (its road reads as KQ's, entry for entry, until the first blow on the Overheated Tyrant;
  its no-engine arm walked 31 battles where KQ's walked 29 and was offered 45 cards where KQ's was offered 56, one check a card;
  both arms to zone 3 slot 17, no failure); `check_gj`'s carried red reads +166 / 186 where KQ's read +179 / 199, the Bell still
  on its road; `check_go` and `check_cm_live` read as KQ's.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); EIGHT OF KR's OWN READINGS AND ITS READING OF THE DEFERRAL, TAKEN, NONE A FIGURE

0. **BALANCE WAITS UNTIL THE CORE SYSTEMS ARE IN** (the designer's, 1 December, after KQ): *"dont worry about balancing ,we need to
   get all the core systems in before we do any balancing"*. Recorded in `CLAUDE.md` (inside KA's bullet) and `docs/state.md`;
   KQ's three questions and KP's two are parked, not owed, with GP's class-wide rebalance, GU's former basics' prices, FOUND AT
   HP's Tithe and FOUND AT JZ's blow rate. *KR's reading, not the word's letter*: a figure a new system cannot be built without is
   put with the system's own options, as the 50% was, and left for tuning; the sim still tests the code.
1. **Answered and built: THE ASH-WROUGHT TYRANT's QUESTION** (the designer's pick of three, *"Break the Verdict
   (Recommended)"*): the Verdict lands on every ally; while it is declared the Tyrant is Overheated and takes 50% more Break
   damage; a Break throws it away.

**KR's own readings, eight, each taken and each the designer's to reverse — none a figure:**
2. **AN ORDINARY DECLARATION, NOT BATCH V's WIND-UP.** The option's mechanism line says *"Like every move, it shows in his intent
   a turn before it lands"*; its other lines call that window *the wind-up*. **The alternative**: Batch V's wind-up (a raise turn,
   then a landing turn). **Reversing it**: `"special": "windup"` on the move — it would add a turn and double the move's delay.
3. **OVERHEATED SPANS THE DECLARATION**: laid as the move is chosen, lifted as its turn re-reads it, so it never covers the blow.
   **The alternative**: through the blow. **Reversing it**: the sync's lift.
4. **A BREAK SPENDS IT**: its cooldown starts, its cost unpaid, so the Tyrant cannot declare it again on the turn it lost — KR's
   reading of the option's *the Verdict never lands*; the throw-away was the game's already. A stun (Pommel Strike's Perfect
   lands on an unbroken boss) throws it away unspent, as any declared move; a stun or freeze on the Broken Tyrant takes its turn
   before the Broken one, so he may declare it again there, and the Broken turn spends it. **The alternative**: the throw-away
   alone, and the Tyrant may declare it again at once. **Reversing it**: the arm in `battle._discard_intent`.
5. **THE RAISE SITS AFTER CONSTITUTION AND BREAKING DARKNESS, ABOVE EVERY REDUCER**: the two raises compound, each rounded where it
   is applied; Muffled and Deadened still answer it. Every step at the door multiplies the figure or zeroes it, so the raise's
   place changes only rounding (the Verdict's 40 lays 38 Overheated before Constitution or after it; Called Shot's 30, 28 before
   against 29 after) and what Overpressure, a field nothing writes, would read. **The alternative**: none of substance.
6. **THE CHIP IS A DISPLAY CHIP**: nothing dispels, cleanses or counts it. **The alternative**: a status.
7. **THE BOT ANSWERS**: its mark takes an Overheated body first (§2; a POLICY, DV39). **The alternative**: the mark as it stood.
8. **NO FIGURE MOVED BUT THE DESIGNER's**: the Verdict's damage, Break damage, cooldown, cost and Sunder stand. On every ally JI's
   line reads it at 4.11 (1.03 on one), its band held at 2, and the sim's heroes fall twice as often in its fight (§3) — figures,
   parked with the deferral.
9. **EVERY HERO, BUILT AS EVERY ALLY**: the option's *it strikes EVERY hero*, built as the game's area blow, which strikes every
   ally, companions too. **The alternative**: heroes only, an area no enemy blow has. **Reversing it**: a reach that skips the
   companions.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KR added `check_kr`; nothing it runs has passed ten batches. **What found KR's findings, by step**: the premises
at source found the record's mechanism already in the game (a Break throws a declared move away) and the claim of *one place
Break is amplified* about to go false; the blocks' reader found the plan's wind-up not the picked option, and the archive's
room; the new text's reader found *every hero* where the blow strikes companions too, and the deferral breaking three pointers;
the close-read found the first archive taking live instructions, Called Shot's Break printed before the door, and the parked
items unnamed; recon 1 found `check_gp`'s road re-rolled through the Tyrant and the routing record's empty third list; the
first controls found `check_kr` §1 throwing on the field it checks; the literal sweep found four strings the archive moved, none
read from the state; the sim found the area blow moving the fight and the Break-side change too small to see; the positional readers found nothing off its subject; the subset s1 found the routing record's TEST TREE line unmarked; the fresh reader found a FOUND item false, two claims overstated, a cited path wrong, and the stun and the companions unsaid; the run of record and the listing found nothing — each read what its prediction said it would; the read-back found its own two lists of the player's md5s written in two path forms, the tool's fault, the files unchanged.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KR ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): a new mechanic, a new gate, every step (§5).
2. **What was decided, and what is out of scope** — boss strategies, the designer's pick of the core systems, and the
   Ash-Wrought Tyrant's *Break the Verdict*, the designer's pick of three; the deferral of every balance decision until the core
   systems are in. **Out of scope at KR**: every figure (the 50% was the option's); the Icewrought Titan's and the Hollow Crown's
   strategies, owed (RULED AND NOT BUILT); a wind-up's plate, Called Shot's printed Break, Feint on an area blow, DV39's reach
   (FOUND AT KR). **Still open, the designer's**: KJ's RULINGS OWED items 1–8; the readings KK to KR; KI's item 1; the two
   look-list rows left NOT YET (FOUND AT KF). **Parked by the deferral**: KQ's three questions, KP's two, and the balance items
   KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_KR.md`, the option's preview as selected);
   `CLAUDE.md`'s boss block (JW §0) and KA's bullet; `docs/combat-rules.md`'s intent and hard-control blocks; KE's Rootbound (the
   display chip, the bot's mark pool); every fact about the code as a file and a function, with a quoted line where one decides
   it (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of KR's own stands open; its eight readings are taken and stay the
   designer's to confirm (NEEDS A RULING). If the designer keeps them, the next boss is built the same way (the Icewrought
   Titan, then the Hollow Crown, each its strategy put with options first); if one is reversed, it is one line each, named there.
5. **Not to get wrong**: **Overheated is read off the declaration, never off the chip** — `BattleUnit.overheat_share()` is the
   answer the door, the bot and the chip each ask, and the spend reads the declared move's own field off the same store; **an enemy's area blow strikes every ally, companions too**, and
   says *ally*; **the share is a figure** and waits with the rest; and **`docs/state.md` stands 3.42 KiB under its 520 KiB**
   — the next batch archives what is closed before it writes.
