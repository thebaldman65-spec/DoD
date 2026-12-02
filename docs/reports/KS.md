# Batch KS — The Icewrought Titan, Built to Its Strategy: Thaw the Entombed

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KR landed (`ebcf888`), its closing message recommended the next core
system: the Icewrought Titan's boss strategy, its options put before anything was built. The next-step box asked *"Build the
Icewrought Titan's boss strategy next?"*, and the designer answered *"Yes, Titan next"*. `CLAUDE.md`'s boss block (JW §0) named
the Titan owed; a boss's strategy is the designer's, so it was put with three options before any edit (KE's way, KR's), each
option's claims checked at source first (`report/options_checked.md` in KS's work folder); the designer picked *"Thaw the
Entombed (Recommended)"*. Their words and the option's preview as selected are kept verbatim in `RECORD_KS.md` (KS's work
folder). Balance stays parked by the designer's word at KR (*"dont worry about balancing ,we need to get all the core systems in
before we do any balancing"*). KS declares **Lane A**: a new mechanic and a new gate.

**THE VERDICT: DONE — THE DESIGNER's PICK BUILT: THE ICEWROUGHT TITAN's GLACIER FIST LAYS A STACK OF CHILLED AND ENTOMB TWO, BOTH AIM AT THE MOST CHILLED HERO, AND A HERO HIS OWN CHILL FREEZES IS ENTOMBED — FROZEN UNTIL A CLEANSE THAWS THEM OR HE FALLS; `check_ks` HOLDS IT (58 CHECKS); THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 825 / 0 OVER ITS 201 RECORDED TARGETS, AND EVERY STEP OF LANE A's FLOOR RUN (§5). BALANCE WAITS, THE DESIGNER's WORD: NO FIGURE MOVED BUT THE TWO THE DESIGNER PICKED, AND NO BALANCE QUESTION OPENS.**
- **The Titan's question, built** (§1): Glacier Fist lays a stack of Chilled and Entomb two (the designer's figures), and both
  aim at the most Chilled hero. Four stacks freeze a hero, as before; a hero the Titan's own chill freezes is now **Entombed** —
  frozen until a cleanse thaws the ice, or until the Titan falls. A hero any other body freezes still thaws after one turn, and
  a companion is never Entombed (KS's reading 4). The two blows' damage, Break damage and cooldowns are as they stood.
- **The bot answers** (§2): a hero holding a castable Unburden or Dispel casts it on an Entombed hero before anything else — a
  POLICY, DV40 in the bot census. The bot never drinks a Cleansing Draught (DV14), so a sim party with neither card never casts a
  thaw, and its Entombed wait for the Titan's fall.
- **`check_ks` holds it** (new, 58 checks): the data, the stacks driven, the aim driven, the Entombed freeze driven, each thaw,
  Returned Burden's carry, the bot's thaw, `CLAUDE.md`'s record, and the player's files. Its 23 controls each red it, or the gate they repair, with the FAIL line they name, and HEAD's copies of the four gates KS
repaired red on KS's tree; a control round found §2 reading the dice, and §2 now takes them out, held on five seeds (§5).
- **The sim tests the code, not the figures** (§3): four arms of the Titan's own fight, 300 fights each — HEAD, KS, KS without the bot's thaw, KS with the one-turn freeze — every
fight won and no error in any arm; and with the battle log on, **no hero was Entombed in any arm**: the Titan lays three stacks a
fight at most, and the bot's Cleric lifts nearly every pile with Unburden at once. The sim tests that nothing else
moved; the Titan's question and the bot's thaw are held by `check_ks`, which drives each step, not by the sim.

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`ebcf888`): the option's claims before the question was put (`report/options_checked.md`), the plan's after the
pick and before any edit (`report/premises.md`, both in KS's work folder), with the rows the blocks' reader settled after them.

| Claim (the option's, or the plan's) | At source | Holds |
|---|---|---|
| The Titan is the Frozen Plains' boss: a tank, 460 health, armour 0.32, speed 75, three moves — Glacier Fist, Entomb, Entrench — and no strategy of its own | `scripts/run_state.gd` `ZONE_DEFS`: *"frozen_plains": {"name": "The Frozen Plains", "boss": "icewrought_titan"*; `data/enemies.json` `icewrought_titan` | yes |
| JW §0's block names it owed | `CLAUDE.md`: *THE ICEWROUGHT TITAN IS TO BE REVISITED THE SAME WAY — RULED, NOT BUILT.* | yes |
| *Glacier Fist lays … (now: none)*; *Entomb lays 2 (now: 1)* | Glacier Fist carries no `applies_status`; Entomb carries Chilled for 3 turns, and a landing lays its status with one call of the status door | yes |
| *4 stacks of Chilled freeze a hero, and the stacks slow them first* | `unit.gd` `CHILLED_FREEZE_STACKS := 4`; the status table's words: *1 = -25% speed, 2 = -50%, 3 = also -15% damage* | yes |
| *now: a freeze lasts one turn* | `battle._freeze_turns`: `ORDINARY_FREEZE_TURNS` (1) for any hero — `_freeze_holds` is false for a hero; the hero drops to one stack | yes |
| A frozen hero loses its turn | the turn loop's frozen branch, for every body: *is frozen solid and loses their turn* | yes |
| *every Cleric's Unburden* | `classes.CLASS_KITS["cleric"]` = Heal, Unburden, Consecration; Unburden's purge takes every harmful status but Broken and the sticky | yes |
| *the Mage's Dispel* | a Mage class-wide card, drafted (`CLASS_DRAFT_POOLS["mage"]`); on a hero it strips three harmful effects | yes — **drafted, not dealt** (FOUND AT KS) |
| *a Cleansing Draught (shop or loot, 4 to a stack)* | `run_state.ITEM_INFO["cleanse"]`, `ITEM_PRICES` 35, once in `LOOT_POOL`, `ITEM_STACK_CAPS` 4; `_use_item("cleanse")` removes `_cleansable_debuffs` | yes |
| The enemy's aim | `_choose_enemy_action`: a taunt, then a combo's aim (Singled Out first), then support, then a Broken hero at lowest health, then 40% lowest health and 60% a threat pick; then Savage Presence, Stalking Horse and evasion may pull it | yes |
| Entrench deals no damage, so no aim reads it | Entrench: `target: ally`, `special: malice_entrench`; the action's pool takes `a.damage > 0` | yes |
| The bot never drinks a Draught | DV14: a Health Potion alone, in run sims with items on | yes — the bot's thaw is a card |
| The bot's Cleric casts Unburden | `_autoplay_pick`: the spec's rotation first, the class kit when the rotation came back with the basic; the kit's Cleric pick (`_bot_class_kit_pick`): *Heal* on a hero under half health, then *Unburden* on the lowest-health hero carrying any cleansable effect, a chill pile included (premise P11) | yes — about once a fight in the sim (§3), but never first on an Entombed hero: so the thaw sits at the top of `_autoplay_pick` (the blocks' reader's M9) |
| A companion is a hero to the code | companions are built `"is_hero": true`; a companion takes no turn of its own (`_companion_strike` reads no freeze) | yes — so Entombed is the four's (the blocks' reader's H7) |
| A lifted status goes back whole under Returned Burden | `_return_burden`: *var rb_turns := int(rb.get("turns", 1))* — an Entombed freeze reads −1 | yes — so KS caps a carried freeze at one turn (the blocks' reader's H5) |
| An indefinite status never thaws on its own | `unit.tick_statuses` decrements only `turns > 0` | yes |
| The designer deferred every balance decision until the core systems are in | the designer's words, `RECORD_KR.md` item 1 (KR) | yes |

## §1 — ENTOMBED: THE TITAN's QUESTION

**The question the option asks**: *who do you thaw, and when?* The Titan presses the cold onto one hero at a time; the chill
chips on the heroes show whom he aims at as he declares his next blow. Thaw the pressed hero, and everyone keeps acting; leave a hero frozen, and the
ice holds until a cleanse lifts it or the Titan falls.

- **The data** (`data/enemies.json`): Glacier Fist gains Chilled for 3 turns and the description *Lays a stack of Chilled on the
  most Chilled hero.*; Entomb gains `"status_stacks": 2` and the description *Lays {=@status_stacks} stacks of Chilled on the
  most Chilled hero. A hero Frozen by the Titan stays Frozen until cleansed, or until the Titan falls.*; the kind gains
  `"cold_aim": true` and `"entombs": true`.
- **The field** (`scripts/ability.gd`): `var status_stacks := 1` — the applications a landing lays of its status; 1 on every move
  but Entomb. The enemy loader reads it as a whole number (`scripts/enemies.gd` `AB_INT_KEYS`).
- **The stacks** (`battle._resolve`, its one status site): each stack after the first is one more call of the status door, so
  each adds a stack and resets the clock — until a stack freezes the body, which ends the landing (a hero already frozen takes
  both, KS's reading 6). Static Charge's area copy (`_kj_area_copy`) carries the stacks: the same blow.
- **The aim** (`battle._choose_enemy_action`, `_cold_aim_pool`): a body carrying `cold_aim` narrows the heroes it may strike to
  those with the most Chilled stacks, beneath a taunt and Singled Out and ahead of the Broken branch; a companion is aimed at only
  while no hero is Chilled, and Savage Presence still draws a blow to the bear; Stalking Horse and evasion still draw from the
  whole pool (`ks_aim_all`). The aim is read as the
  move is declared, as every enemy's is; the hover names no target.
- **Entombed** (`battle._freeze_turns`, the freeze's one authored length, and `_hold_freeze`): a hero — one of the four — frozen
  by the chill of a living body carrying `entombs` freezes with no end (−1); the freeze is marked with that body, its hover
  reads *Entombed by the Icewrought Titan: frozen solid until cleansed, or until the Icewrought Titan falls.*, a float says
  ENTOMBED and the log says so; the chill drops to one stack, as every hero's freeze does. It keeps its place in the turn order
  and loses each turn in the frozen branch.
- **The thaw**: every cleanse that lifts a freeze lifts it — Unburden, Dispel and the Draught among them, unchanged (KS's
  reading 5); and the Titan's fall thaws every hero he Entombed (`_on_unit_died` → `_thaw_entombed`, a float and a log line).
- **Returned Burden** (`_return_burden`): a lifted freeze goes back for one turn at most (`ORDINARY_FREEZE_TURNS`), Downwind's
  rule for a copied freeze — never a fight-long freeze on a Broken Titan (the blocks' reader's H5).
- **What the player reads**: Entomb's description (above), read through its door, so its *two* is `status_stacks`; the Frozen chip
  of an Entombed hero hovers the line above; the glossary's Frozen says what a freeze by the Titan's own chill is (§4). The intent
  hover's effect line still gives no stack count (FOUND AT KS).
- **Four comments that the build made stale say what is true now** (`battle.gd`): `ORDINARY_FREEZE_TURNS`' header names
  Returned Burden's carry as its third reader; the turn loop's frozen branch names the Entombed hero, who loses each turn there and
  never thaws there; `_choose_enemy_action`'s header names the cold aim; and `_return_burden`'s names the one-turn carry.

## §2 — THE BOT THAWS FIRST (DV40)

`_bot_thaw_pick`, asked at the top of `_autoplay_pick` after Redoubt's pick: a hero holding a castable Unburden (every Cleric's
kit) or Dispel (drafted) casts it on the lowest-health Entombed hero before any other pick. A POLICY, not a repair: the card,
the target and the door are the player's; a sim whose bot left a hero in the ice would measure a party that never answers the
question. It never drinks a Draught (DV14). **Before the fourth stack the bot's Cleric already cleanses**: the class kit's pick
casts Unburden on the lowest-health hero carrying any cleansable effect, a chill pile included, after Heal on a hero under half
health — about once a fight in the sim, where it ends nearly every pile (§3). Row DV40 in `docs/reports/IU-bot-divergence.tsv`.

## §3 — THE SIM, A CODE TEST

**A code test, never a balance reading** (the designer's KA word; balance parked at KR). `tools/sim_ks.sh` in KS's work folder:
the Titan's own fight, forced — the Icewrought Titan, the Icebound Bulwark and the Sleetveil Matron (`hoarfrost_warden`) — against
a Berserker, a Cryomancer, a Devout (a Cleric: Unburden is in the kit) and a Beastmaster, a standalone fight at the data's own
figures (`Enemies.MAX_RUNG`; `DOD_SIM_DIFFICULTY` is read only by the whole-run sim, so no rung applies), 300 fights an arm, four
arms one after another: **head** (a clean clone of `ebcf888`), **ks** (the candidate), **nobot** (the candidate less the bot's thaw,
control K15's patch) and **noentomb** (the candidate with the Titan's freeze one turn again, control K10's patch).

| arm | won | rounds | hero deaths / fight | enemy damage / fight | Breaks on enemies / heroes | Unburden / fight |
|---|---|---|---|---|---|---|
| head | 300 / 300 | 13.4 | 0.02 | 264 | 2.17 / 1.09 | 0.9 |
| ks | 300 / 300 | 13.2 | 0.02 | 263 | 2.15 / 1.07 | 1.1 |
| nobot | 300 / 300 | 13.2 | 0.01 | 261 | 2.07 / 1.08 | 1.1 |
| noentomb | 300 / 300 | 13.3 | 0.00 | 263 | 2.08 / 1.09 | 1.1 |

(`logs/sim/`, 18:44:15 to 18:49:47; the prediction `logs/PREDICT_SIM.md`, which held but for its *ks* line: it expected ENTOMBED
floats and the bot's thaw, and the first run prints no log to show either.) **No `SCRIPT ERROR` or `Parse Error` in any arm,
and every fight ended.** The sim is not seeded — a second run of the same four arms reads Breaks up to 0.08 and enemy damage up to
4 a fight apart — so only the gap that holds across both runs is read: **Unburden rises from 0.9 to 1.1 a fight in every KS
arm**, the two patched arms included: Glacier Fist's new stack gives the Cleric's kit pick a Chilled hero to cleanse; it is not
the thaw.

**The sim prints no battle log, so the first run could not say whether anyone was Entombed.** The second ran the same four arms with
`DOD_SIM_DEBUG=1`, which prints every combat-log line and draws no dice (`logs/sim2/`, 18:51:37 to 18:57:14; `logs/PREDICT_SIM2.md`,
whose *ks* and *nobot* lines missed: it expected ENTOMBED): **no `is ENTOMBED` line in any arm.** In KS's arm the Titan cast Entomb
300 times in 300 fights — once a fight — and Glacier Fist 98 times, and lost a turn stunned or frozen 254 times; and of the 373
chill piles laid on heroes, **326 were ended by the Devout's Unburden** — the class kit's pick, on the lowest-health hero carrying
any cleansable effect — and the other 47 faded (at HEAD, 282 of 282; a count over the log that sets fight boundaries aside). No
pile passed two stacks. A second pair (`tools/sim_ruin_ks.sh`, 200 fights, ks and nobot, `logs/ruin/`; `logs/PREDICT_RUIN.md`,
which missed: it set `DOD_SIM_DIFFICULTY=ruin` and expected a longer fight, and the standalone fight never reads it) read the same:
Entomb 200 times in 200 fights, no hero past two stacks, none Entombed. **So no hero reaches four in the sim: the Titan lays three
stacks a fight at most — one Entomb and, in a third of fights, a Glacier Fist — and the bot's Cleric lifts the pile at once.** The
sim never asks his question; what it tests is that KS moved nothing else — every fight won in every arm, no error, KS's figures
beside HEAD's. The mechanic and the bot's thaw are held by `check_ks` §2–§6, which drive each step, and by the controls that break
each (§5). What keeps the pile low in play — a Cleric who lifts every stack, how often the Titan strikes — is the designer's to
see, and it is balance, parked (TO WATCH IN PLAY).

## §4 — WHAT ELSE MOVED

- **`CLAUDE.md`**: the boss block's Titan bullet — *IS THE FOURTH BUILT TO IT (KS; …) — A THAW CHECK*, the aim, Entombed, every
  cleanse that lifts a freeze, heroes only, the bot's thaw; the owed bullet now the Hollow Crown's alone, keeping `check_jw` §0's
  needle *TO BE REVISITED THE SAME WAY — RULED, NOT BUILT* and naming none of the four built.
- **`docs/combat-rules.md`**: a bullet in KL's shape under the intent block — *KS MOVED WHOM ONE KIND STRIKES* — worded apart from
  `CLAUDE.md` (`check_hx` §1b: no twelve-word run shared).
- **`data/glossary.json`**: Frozen gains *A hero frozen by the Icewrought Titan's own chill is ENTOMBED: frozen until a cleanse
  thaws the ice, or until the Titan falls.* — `check_ij` §2e's two phrases on Frozen kept.
- **`docs/master.html`**: the Titan's row; a paragraph, *The Frozen Plains: Thaw the Entombed*; the stamp.
  **`docs/changelog.html`**, **`docs/design-notes.md`**: KS's entries.
- **`docs/state.md`**: KS's RULINGS OWED first (the core's row passes to it; KR's takes an ordinary row); FOUND AT KS; THE FROZEN
  PLAINS' Titan; RULED AND NOT BUILT's boss bullet (the Hollow Crown alone owed); TO WATCH IN PLAY and the look-list; the bot
  population (DV40); a CROSS-TARGET SUPERSESSIONS row (`check_jq` §5); the rules tally (HELD 327); the close-read's repairs (KQ's
  and KL's RULINGS OWED, FOUND AT JL, JO and IU told of KS; seven index rows' triggers); the WHERE; the preamble's stamp.
  **Archived** to `DoD-archive/state-archive.md`, under *ARCHIVED AT KS*: KE's and KC's RULINGS OWED, struck — KE's strategy ruled
  by the designer and built, KC's ceiling ruled by the designer, every reading of each taken — and five closed items and two copies of FOUND AT KF's open one, each word
  for word with what closed it: FOUND AT KL's first (closed by the designer's pick), FOUND AT KH's five and FOUND AT KG's one.
- **The censuses of record**: `IU-rules-census.tsv` (JW-003 re-read; KS-001, the Titan built, HELD); `IU-bot-divergence.tsv`
  (DV40).
- **Gates repaired to intent** (each with a HEAD arm in the controls but `check_js`, whose repair is two comments; §5): `check_jw` §0's `BUILT_BOSSES` gains the Titan; `check_jq` §5's field digest
  sets `status_stacks` aside (it rides a blow and moves no Malice; C16's purpose stands in §5's `_malice_pay(` counts), and its
  header's C16 line says *no Malice field*; `check_kl` §6 wants Entomb's two stacks; `check_di` §1's call sites 229 → 230 (the
  stacks' second call, with its source); `check_js`' two comments that said one stack. **Rows**: `check_parse` 277 → 278;
  `check_ks` new, 58. No other row moved: recon 1 read every target at its row but `check_gw`, which KS's own gate had moved and KS repaired (§5); the seeded roads that field the Titan read as at KR (FOUND AT KS). The pin manifest regenerated (2,477 pins).

## §5 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step, in the order the work
folder's times bear out (`PROGRESS.md` and the files' own times):
- **The push check**: `origin/class-merge` at `ebcf888`, local HEAD, no tracked change, at 16:15:36 (`push_open.txt`);
  and again before the landing: `origin/class-merge` at `ebcf888`, local HEAD, at 21:09:40, after the run of record and its
read-back, no tracked file changed (`logs/push_preland.txt`).
- **The readings at the open** (16:15:37, `tools/readings_ks.sh open` — one command for the open and the read-back): the player's
  90 files by md5 (`userdata_open_md5.txt`), 623 user-data folders, the boot time (`boottime_open.txt`). The player's folder is
  read only for those md5s and that count: nothing written or launched there.
- **The options checked at source before the question was put** (`report/options_checked.md`, 16:20:00); the designer's pick
  recorded word for word with its preview (`RECORD_KS.md`, 16:31:03).
- **The routing of record before any edit** (`docs/reports/KS-routing.md`): the subjects (`report/subjects.md`), `route.py` on
  HEAD's state, taken 16:31:59 (`route/.taken`) — 54 rows matched by a trigger, 5 blocks named by the record, the core's 15, 63
  blocks cut, 256,995 B of the state's 528,977 (`route/route_cut.md`, 257,020 B with its header line); the first lane edit at 17:02:13 (`logs/.first_lane_edit`).
  The index's upkeep: 24 of 179 entries touched, two new, two struck with their blocks.
- **The premises at source** (THE RECORD's FACTS above; `report/premises.md`, 16:35:02, P1–P15).
- **The blocks' reader before the first lane edit** (`report/blocks_reader.md`, 16:59:08): **7 HIGH, 15 MEDIUM, 11 LOW**, each
  checked at source and taken or named before an edit reached a lane (`report/plan.md`, REVISION 1). Its HIGHs: H1 and H2 the two
  gates the stacks red (`check_kl` §6, `check_di` §1); H3 a new reader of the hero side — none added, the bot's
  pool stays the four; H7 a companion counted as a hero — Entombed, the aim and the thaw are the four's; H4 `check_jw` §0's needle, kept on the Hollow Crown's bullet; H5 Returned Burden carrying a fight-long freeze — capped
  at one turn; H6 Stalking Horse narrowed by the aim — it reads the whole pool. Its MEDIUMs and LOWs are built, written as KS's
  readings, or in FOUND AT KS (REVISION 1 places each).
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_ks.py`, `gates_ks.py`, `docs_ks.py`,
  `state_ks.py`, `fill_ks.py`; `check_ks.gd` itself, with its three repairs kept as scripts — `fix_gw_ks.py`, `fix_dice_ks.py`,
  `fix_hp_ks.py`), every anchor asserted once, the tree built fresh from a clean clone each time (`tools/build_ks.sh`); the landing
  behind the hash guard (below).
- **A new gate**: `check_ks`, 58 checks in eight sections; `run_battery.sh`, `baselines.json` (its row; `check_parse` 277 → 278)
  carry it.
- **Two pre-runs, each gate alone, each with its prediction first**: P1 on the game and the gates before the documents
  (`logs/PREDICT_P1.md` 17:02:52, `logs/p1.out` to 17:05:30) — `check_parse` 278, `check_ks` 58 / 2 at §7 and `check_jw` 62 / 1
  at §0, each red only because `CLAUDE.md` did not yet name the Titan built, as predicted; `check_kl` 47, `check_di` 44,
  `check_jq` 67 and `check_js` 81 green. P2 on the whole build (`logs/PREDICT_P2.md` 17:09:26, `logs/p2.out` to 17:10:30):
  `check_ks` 58 / 0, `check_jw` 62, `check_iu` 185 (§8: 54 matched, 15 core, 2 misses), `check_hx` 42, `check_ij` 53, `check_ke`
  53, `check_kr` 58, each with no failure.
- **The new text's reader** (`report/new_text_reader.md`, 17:26:19): **0 HIGH, 5 MEDIUM, 13 LOW**, all taken into the scripts but
  L4 — the Entombed chip still reads *Fz* (FOUND AT KS) —; among them *any other freeze lasts one turn*, said of every body where a Cryomancer's hold on the escort never thaws (written
  of heroes), the cleanse lists written as if complete, four stale comments, the Entombed hero left in the aim with a pile an aimed
  cleanse leaves (FOUND AT KS). Each claim it made was tested at source before it was written (Field Dressing dropped: it reaches
  only its caster, and a frozen hero cannot cast).
- **The close-read** (`report/close_read.md`, 17:28:52, the 108 blocks KS did not open and the blocks it edited, against KS's
  finished work): **0 HIGH, 3 MEDIUM, 14 LOW**. Its MEDIUMs: the WHERE's sim-figures clause false at source (re-written, and
  FOUND AT KS's run-figures item), FOUND AT KL's first item closed by the pick (archived), the bot's Unburden item in FOUND AT JL
  false since DV40 (told). Its LOWs are taken; the blocks it found bearing on the work are the routing record's *FOUND AT THE CLOSE* list; the seeded-roads item it owed waited for recon 1.
- **Recon 1** (`logs/r1.out`, `logs/r1out`; the prediction `logs/PREDICT_R1.md`, born 17:11:01): the whole battery on the build
  of 17:09:14, before the readers' mends, 17:11 to 18:32:57, exit 0. **Green but the two carried and one red**: `check_cm_live`
  13 / 5 and `check_gj` 70 / 1, the carried two, each FAIL line KR's run of record's word for word; and **`check_gw` §2, *the
  shape GREW to 98 sites against a ceiling of 96***, not predicted — `check_ks` §5 set the Cleric's `rune_returned_burden` by hand
  and put it back, two sites. **Repaired by construction** (`fix_gw_ks.py`): the arm takes a fight of its own, the rune put down
  on the Cleric's member through `Run.hold_rune` and applied by the spawn, its premise in the FAIL text; P3 (18:34:27) read
  `check_ks` 58 / 0 and `check_gw` 76 / 0 at 96 sites in 10 targets. As predicted: `check_parse` 278, `check_ks` 58, `check_kl`
  47, `check_di` 44, `check_jq` 67, `check_js` 81, `check_jw` 62, `check_iu` 185, `check_hx` 42, `check_ij` 53, `check_ke` 53,
  `check_kr` 58; the unseeded inside their bands (`check_hk` 168, `test_batch_an` 6,020); the harness 22 / 382 / 8; and every
  seeded road the prediction named at risk at KR's count (FOUND AT KS: the Titan never acts on them); `check_go` §12's Pack Bond stretch 140 frames to KR's 100,
  inside the 0 to 140 the work folders' earlier logs hold. **`check_de` 825 / 1 — the one, `check_gw`'s** — where the prediction
  gave 822: a new row adds four checks, not one, which KR's own note said; the prediction's slip, not the gate's.
- **The controls** (`tools/ctl_ks.py` and `ctl_ks.sh`, each arm on its own clone of the candidate; every anchor dry-checked on
  it): **round 1** (`logs/ctl/`, `logs/PREDICT_CTL.md` 18:36:14, to 18:44:13): **27 of 27 bit**, each gate red with the words its
  arm names — K1 Entomb's figure moved, K2 Glacier Fist laying nothing, K3 the field undeclared (§1's three lines, then a throw
  in §2, which reads the field as a property: 52 checks counted), K4 another kind carrying the aim, K5 the second stack never laid, K6 a freezing stack not ending the
  landing, K7 a frozen hero taking one, K8 the aim off, K9 every enemy's aim narrowed, K10 the freeze one turn again, K11 a
  companion Entombed, K12 a fallen Titan's chill Entombing, K13 the fall not thawing, K14 Returned Burden carrying the freeze whole,
  K15 the bot's thaw gone, K16 the thaw holding Unburden alone, K17 the Titan's bullet unmarked built; K18 and K19 `check_jw` §0's
  repair and its needle; K20 `check_jq` §5 reddening on a second new field; K21 `check_kl` §6 on one stack; K22 `check_di` §1 on
  229 call sites; **H1–H4, HEAD's own copies of `check_jw`, `check_jq`, `check_kl` and `check_di` on KS's tree, each red where the
  repair answers** — the second arm of every repair; and K23, the re-seated Returned Burden arm on a rune paying nothing. **K23
  also redded §2** — *Entomb on a hero at 2 stacks left frozen false* — and so, beside their own lines, did K4, K5 and K7, with
  §2 lines no want names: §2 read the dice. The Titan's single strikes roll the base miss and the struck hero's block, and neither
  `check_ks` nor the fixture seeds them, so every earlier green of §2 was a coin that landed (HR §6). **Repaired by
  construction** (`fix_dice_ks.py`): §2's Titan cannot miss (`no_cover`, the game's own bypass of the miss roll and the mirror's
  dodge) and the Warrior cannot block, the premise printed (neither field counts for `check_gw` §2). On that build (P4) the sure blows killed the Warrior on two in a
  row — *left 0 stacks* — while **round 2** (`logs/ctl2/`) bit K5, K6, K7 and K23; so he stands at full health before each blow
  (`fix_hp_ks.py`). P5 on the rebuilt candidate: `check_ks` 58 / 0, `check_gw` 76 / 0; **round 3** (`logs/ctl3/`): K5, K6 and K7
  bit on §2's own lines, the Warrior standing; K23 on §5 alone; and **a dice probe** (`tools/dice_ks.sh`, `logs/dice/`): `seed(k)` put first in §2 for five seeds,
  `check_ks` 58 / 0 on each — §2 reads the door, not the dice.
- **The sim** (§3): every fight won in every arm, no error; no hero Entombed in it, so the mechanic is held by `check_ks`, not by
  the sim.
- **The literal sweep** (`tools/litsweep.py`, IU's) on the candidate over the 25 files it changes (`logs/litsweep_b1.tsv`,
  `logs/landing_files_b1.txt`, 18:42:06): **LOST 6** — `check_kl.gd`'s *s one* (`check_jb` builds its phrase for
  the living documents, not that gate) and five from the archived blocks (`_hold_freeze`, `_rootbound_holds`, *Choking Spores*,
  *Wilting Curse*, *10.9*), none of whose holders opens `docs/state.md`; GAINED 820 (435 in `check_ks.gd`, 257 in the routing
  record, the rest KS's own words). On the final candidate, after the fresh reader's mends (`logs/litsweep_final2.tsv`, `logs/litsweep_final2.out`): 31,073 literals,
**LOST 5** — the first sweep's but `_hold_freeze`, which the state keeps — and GAINED 834; new against the first sweep, `check_ks`'s
§2 repair words and DV40's *afflict*, held by `check_kj` and `test_batch_bl`, neither of which opens the census.
- **The positional reads** (`tools/pos_*.py`, KM's; `route/pos/`): 489 → 489 NEED; 10 SAME BY WINDOW and 5 LINE-SHIFT BY WINDOW;
  341 SAME BY HUNK, 250 standing the stricter pass; 3 SAME BY OCCURRENCE; the reader's list 332 (READ 221, POPULATION 98, FIXED
  WIDTH 13) split A 166 / B 166, two readers on `lanes/read2` (a copy of the candidate at 18:34:38) against the repository
  (`route/positional_ks_a.tsv`, `_b.tsv`; each reply saved on arrival): **A STANDS 78, LINE-SHIFT 64, IN-PLACE 24; B STANDS 79,
  LINE-SHIFT 61, IN-PLACE 26; OFF-SUBJECT 0, UNPORTED 0.** Soft spots named: `_resolve`'s status-site call now stands twice and
  `test_batch_bn` §1's window ends nine past its needle (FOUND AT KS); `check_gw` §2 at its ceiling and two index rows at 400 B,
  as at KR. **A delta pass** from `read2` to the final candidate (`tools/pos_delta.py`, `pos_delta_hunks.py`; `route/pos/delta.tsv`,
  `dhunks.tsv`), over `check_ks.gd`'s repairs, the state's later lines and the manifest: 481 read nothing that moved, 1 holds by
  window, 3 by hunk; the four left (`check_hx` §2, `check_is` §5's three) read the whole state's sections or its index, and their gates print on the
final candidate what the readers found on `read2`: `check_is` §5 170 blocks, 15 in the core, 155 rows; `check_hx` §2 166 live
sections, none struck, 439 in the archive, none in both.
- **The subset s1** on the final candidate: (`logs/s1/`, `logs/s1.out`, `logs/s1_targets.txt`; the prediction `logs/PREDICT_S1.md`, born before the launch): 195 targets —
the battery less `check_gp`, `check_de`, the two scene targets and the run harness — on three clones of the candidate built at
19:06:23, to 19:39:19. **Every target at recon 1's count and verdict but three**: `check_gw` 76 / 1 → 76 / 0, the repair; and two
unseeded inside their bands, `check_hk` 168 → 170 and `test_batch_an` 6,020 → 6,018. The carried two at recon 1's FAIL text word
for word; no `SCRIPT ERROR` or `Parse Error`; every line of the prediction held. After the fresh reader's mends, **s2** replayed
the 50 battery gates whose source opens the state, its archive or the bot census — the three files the mends moved — on the
rebuilt candidate (`logs/s2/`, `logs/s2_targets.txt`, `logs/PREDICT_S2.md`): every one of the 49 gates at s1's count and verdict, 19:41 to 19:45:30, and no error — `check_is` §5 still 170 blocks, 15 in
the core, 155 rows; `check_hx` §2 still 166 live sections and 439 in the archive. The list's grep took in `check_de`, the battery's
post-pass, which reds alone outside a battery as it must (*the battery wrote a manifest … WITHOUT IT THE DIFFER READS NOTHING*).
Every line of the prediction held.
- **The fresh reader of this report** (`report/fresh_brief.md`): (`report/fresh_read.md`, 19:28; it read `lanes/read3`, a copy of the candidate built at 19:06:23, and this report as it stood
then, `report/KS_fresh_input.md`): **4 HIGH, 9 MEDIUM, 19 LOW**, each HIGH and MEDIUM tested at source before it was taken.
**Its four HIGHs held**: the sim ran at no rung — `DOD_SIM_DIFFICULTY` is read only by the whole-run sim, and a standalone fight
takes the data at `Enemies.MAX_RUNG` (§3 says so now); §3 gave the wrong reason no hero reached four — the bot's Cleric lifts the
pile with Unburden (counted again here: 326 of 373 piles in KS's arm, 282 of 282 at HEAD); §2 and DV40's evidence said the bot
never cleanses before the fourth stack, and its Cleric's kit pick does; and *the Cleric rarely reaches Unburden*, in the facts
table, reading 9 and the retirement section, was never measured. **Its MEDIUMs**: the companion line (Savage Presence), the
one-turn freeze said of every body, *never thaws* for a party with neither card, the new text's reader's L4 left untaken (now in
FOUND AT KS), §2's dice in round 1's K4, K5 and K7 as well and an unseeded gate (§5 says so), two archived items copies rather than
closed (the archive's line and §4 say so), OWES's *one line each*, the landing tool still KR's (re-pointed; its list written from
the frozen tree), `check_ij` §2e's two phrases — each true at source but the archive's, true in part, and each mended. **All 19
LOWs taken.** The reader's one breach of its brief: three scratch copies of HEAD files written to its own scratchpad and deleted
before it replied; nothing in the work folder, the lanes or the repository was touched.
- **The run of record** (`lane.sh battery` on `lanes/b1`; `logs/run.out`, `logs/rout`; the prediction `logs/PREDICT_RUN.md`, born 19:46:00, before the
freeze and the launch; read target by target against recon 1, `logs/r1.out`, and against s1 and s2): **green but for the two
carried**, as predicted: `check_cm_live` 13 / 5 and `check_gj` 70 / 1, each FAIL line recon 1's word for word. Every target at
recon 1's count but recon 1's red, mended before the run — `check_gw` 76 / 1 → 76 / 0 (96 sites in 10 targets, its ceiling) and
with it `check_de` 825 / 1 → 825 / 0 — and three unseeded inside their bands: `test_batch_an` 6,020 → 6,022, `test_batch_bk`
131 → 130, `check_hk` 168 → 170; each of s1's 195 logs at the run's count and verdict, and s2's 49 gates (its `check_de` a
post-pass over its own 50 logs). `check_ks` 58, `check_parse` 278, `check_kl` 47, `check_di` 44, `check_jq` 67, `check_js` 81,
`check_jw` 62, `check_iu` 185 (§8: 54 matched rows, 15 core, 11 misses at the close, s1's), `check_hx` 42, `check_ij` 53,
`check_ke` 53 and `check_kr` 58, each with no failure; `check_is` §5 170 blocks, 155 rows; the seeded roads at recon 1's counts
— `check_gp` 441, `check_go` 369 (§12's Pack Bond stretch 140 frames, recon 1's), `check_gf` 104, `check_gv` 1,072, `check_fh`
168; `test_batch_bg` 43; the run harness's three gates 22 / 382 / 8; `check_map_screen` complete and `check_ct_map` 83; no
`SCRIPT ERROR` or `Parse Error` in any of its 202 logs; **`check_de` 825 / 0, 0 notices, 201 of 201 recorded targets at their
rows**. The tree frozen 19:46:20 (`lanes/b1.md5`, 9,760 files), launched after it, done 21:08:38, exit 0, nothing else loading
the game beside it; every line the prediction gave held.
- **The read-back** after the run (`tools/readback_ks.sh`, 21:09:36 — `readings_ks.sh after`, the open's one command): the frozen tree at its 9,760
md5s, none differing (`logs/b1_after_run.md5`); the player's 90 files at the md5s read at the open, none differing, both lists in
one path form; 623 user-data folders, as at the open; no reboot — the boot time as at the open.
- **The listing**: (`tools/listing_ks.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen
  tree with this report in): the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`: the fourteen
  gates KR's listing ran but `check_kr`, and `check_ks`, on a clone of the run of record's tree with this report in, byte for
  byte as it lands — every one green at its run-of-record count: `check_jt` reads 203 reports, CW to KS, the newest ending on
  its closing block; `check_jr` §2's line-number ceilings held (the report carries none of its spellings, grepped before the
  launch).
- **The landing** (`tools/land_ks.py`, behind the hash guard): every file of the frozen tree's diff, copied only where the
  repository held HEAD's bytes and the tree held the bytes the freeze recorded; `project.godot` never; the report from the work
  folder after its landing check.

## FOUND AT KS

- **AN ENTOMBED HERO STAYS IN THE TITAN's AIM, AND AN AIMED CLEANSE LEAVES ITS PILE**: the freeze leaves one stack, the aim does
  not pass a frozen hero, so while that hero is the most Chilled the Titan's blows refill it to four; a cleanse that takes one
  effect (a talent's, a rune's) lifts the freeze and leaves the pile, and the next stack Entombs again. Unburden and a Draught
  clear both, and Dispel's three effects do while the hero carries no more. The designer's to weigh with the figures.
- **THE HOVER's EFFECT LINE GIVES NO STACK COUNT**: Entomb's reads *Applies Chilled for 3 turns*; its description says two. And
  **an Entombed hero's chip still reads *Fz***, as a one-turn freeze does, until hovered (Glacial Hold's reads *HELD*).
- **GLACIER FIST NOW DECLARES AS AN AFFLICTION** (`_intent_category`: a blow at or under the kind's heaviest that lays a status);
  Entomb, its heaviest blow, stays a strike.
- **THREE PLACES LAY ONE STACK OF A MOVE THAT LAYS MORE**: `_corpse_explosion`'s and `_free_copy`'s copies, which never reach the
  Titan, and Umbral Mirror's rebound, which lays one of Entomb's two back on him; the brace strike's copy lays no status at all.
- **TWO MODIFIERS PRESS THE TITAN's QUESTION**: under the Long Silence each thaw card comes once a fight, and Hoarfrost opens a
  fight with a stack of Chilled on everyone. Balance, parked.
- **`CLAUDE.md`'s CREST BLOCK SAYS NO HARD CONTROL CAN LAND ON A HERO**: the Entombed freeze is one; its words are the designer's
  to re-read.
- **DISPEL IS DRAFTED, NOT DEALT**: the option's *the Mage's Dispel* holds only when drafted, so a party leans on Draughts more
  often than *no Cleric or Mage* says, and the bot never drinks one (DV14).
- **EVERY WHOLE-RUN SIM FIGURE ON RECORD MET THE TITAN BEFORE KS**: none before JS met a Titan, JS's to KL's met a one-turn
  freeze, KL's to KR's a single stack; a run figure taken before KS reads a different Frozen Plains boss fight. Balance, parked.
- **TWO GATE ITEMS LEFT AS THEY STAND**: `check_is` §4 lists two of the bot's four ally pools (S2-087's *add `_autoplay_pick_kit`*
  not taken; KS's thaw reads the four heroes by construction); FOUND AT JY's *Lane A* arm in `check_jw` §0, beside KS's edit.
- **THE SEEDED ROADS THAT FIELD THE TITAN DID NOT RE-ROLL, BECAUSE HE NEVER ACTED ON THEM**: `check_gp`'s and `check_gv`'s logs
  name him and read as at KR's run of record but for leak counts and runtimes, and neither holds a Glacier Fist or an Entomb;
  `check_gj`'s and `check_cm_live`'s carried reds read KR's FAIL text. A road on which he strikes would re-deal.
- **`_resolve` HOLDS ITS STATUS SITE's CALL TWICE**: KS's stacks loop repeats `_apply_status(strike_target, ab.applies_status["id"],
  turns, status_meta,` eight lines below the first; no gate pins it today, and a later first-find or count-of-one pin lands on both
  (the positional readers). And `test_batch_bn` §1's 700-character window from `func _hold_freeze(` ends nine past its needle.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); EIGHT OF KS's OWN READINGS, TAKEN, NONE A FIGURE

0. **BALANCE WAITS UNTIL THE CORE SYSTEMS ARE IN** (the designer's, 1 December, recorded at KR): no balance question opens at KS;
   the stacks are the option's figures, left for tuning; the sim tests the code.
1. **Answered and built: THE ICEWROUGHT TITAN's QUESTION** (the designer's pick of three, *"Thaw the Entombed (Recommended)"*):
   Glacier Fist lays a stack of Chilled and Entomb two; his blows aim at the most Chilled hero; a hero he freezes stays Frozen
   until a cleanse thaws it, or until he falls.

**KS's own readings, eight, each taken and each the designer's to reverse — none a figure:**
2. **HIS BLOWS ARE HIS TWO DAMAGING MOVES**: Entrench, a support move, aims at no one. **The alternative**: none of substance.
3. **THE MOST CHILLED HERO IS ONE OF THE FOUR**: a companion is aimed at only while no hero is Chilled; a tie goes to the game's
   own pick among them; a taunt and Singled Out still win; Savage Presence, Stalking Horse and evasion still turn a blow; a Broken
   hero is exploited only among the most Chilled, so one outside them is passed over; an Entombed hero stays in the aim (FOUND AT
   KS). **The alternative**: the hero side, companions with the heroes; or the aim beneath the Broken branch. **Reversing it**:
   `battle._cold_aim_pool` and its place in `_choose_enemy_action`.
4. **ENTOMBED REACHES THE FOUR HEROES, AND ONLY THE TITAN's OWN CHILL**: a companion takes no turn of its own, so a frozen one
   would lose nothing (the text standard keeps *hero* for the four); *a hero he freezes* is a fourth stack his own chill lays while
   he stands; a hero any other body freezes thaws after one turn, as before. **The alternative**: every ally; or any freeze in
   his fight. **Reversing it**: `battle._entombs`.
5. **EVERY CLEANSE THAT LIFTS A FREEZE THAWS IT**: the option's three — Unburden, Dispel, a Cleansing Draught — and the aimed
   cleanses talents and runes cast on a hero (Cleanse Debuffs Each Turn, the Rune of the Medic among them), whose pick takes the
   freeze first after any hex and leaves the pile; Hallowed refuses the chill and Ironclad the freeze. **The alternative**: the
   option's three alone, which would need a guard in every other cleanse.
6. **A LANDING LAYS ITS STACKS UNTIL ONE FREEZES THE BODY**: a hero already frozen takes both; Static Charge's area copy carries
   the two. **The alternative**: both stacks always, so the freeze's own drop to one stack is followed by a second. **Reversing
   it**: the loop at `_resolve`'s status site.
7. **RETURNED BURDEN SENDS A LIFTED FREEZE BACK FOR ONE TURN**, Downwind's rule for a copied freeze — never a fight-long freeze on
   a Broken boss. **The alternative**: the freeze back whole. **Reversing it**: `_return_burden`'s cap.
8. **THE AIM IS READ AS THE MOVE IS DECLARED**, as every enemy's is; a target gone by the blow is re-aimed at random
   (`_revalidate_intent`); the hover names no target. **The alternative**: the aim taken again as the blow goes, as Blood in the
   Water's is.
9. **THE BOT THAWS FIRST** (§2; a POLICY, DV40): Unburden or Dispel on an Entombed hero, ahead of every pick but Redoubt's.
   **The alternative**: the bot's rotations as they stood, where the Cleric's kit casts Unburden on the lowest-health afflicted
   hero, never first on an Entombed one.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KS added `check_ks`; nothing it runs has passed ten batches. **What found KS's findings, by step**: the options'
check at source found the Draught, Unburden and Dispel each lift a freeze, Dispel drafted and not dealt, and the one fire rune
retired; the premises found the bot never drinks a Draught and its Cleric's kit heals an ally under half health first, then casts Unburden on the lowest-health afflicted ally; the blocks' reader found two
gates the stacks red (`check_kl`, `check_di`), the companions a frozen body loses nothing as, Returned Burden's fight-long carry,
Stalking Horse narrowed, and the freeze's length authored twice; the new text's reader found the Entombed hero left in the aim
and an aimed cleanse leaving the pile, the cleanse lists written as complete, and four comments gone stale; the close-read found
FOUND AT KL's first item closed by the pick, the bot's Unburden item false since DV40, seven routing misses, and six more items to
archive — four closed, two copies of FOUND AT KF's open one; recon 1 found `check_ks` §5 setting a rune field by hand, past `check_gw` §2's ceiling; the controls found §2 reading the dice,
and P4 the Warrior falling to two sure blows; the dice probe found §2 holding on five seeds; the sim found no hero Entombed in
any arm, the bot's Cleric lifting the pile first; the positional readers found nothing off its subject, and the status site's
call standing twice; the literal sweep found five literals gone, none from a file its holder reads; the fresh reader found the sim's
rung, its reason, the bot's cleanse before the fourth stack and an unmeasured *rarely* each false or unsupported; the subsets,
the run of record and the listing found nothing — each read what its prediction said it would; the read-back found nothing.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KS ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): a new mechanic, a new gate, every step (§5).
2. **What was decided, and what is out of scope** — the Icewrought Titan's *Thaw the Entombed*, the designer's pick of three
   (*Crack the Shell* and *Melt the ice* not picked). **Out of scope at KS**: every figure (the stacks were the option's); the
   Hollow Crown's strategy, owed (RULED AND NOT BUILT); the hover's stack count, the copies that lay one stack, the crest block's
   words (FOUND AT KS). **Still open, the designer's**: KJ's RULINGS OWED items 1–8; the readings KK to KS; KI's item 1; the two
   look-list rows left NOT YET (FOUND AT KF). **Parked by the deferral**: KQ's three questions, KP's two, and the balance items
   KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_KS.md`, the option's preview as selected);
   `CLAUDE.md`'s boss block (JW §0); `docs/combat-rules.md`'s intent block; KR's Tyrant (the gate's shape, the bot's policy);
   every fact about the code as a file and a function, with a quoted line where one decides it (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of KS's own stands open; its eight readings are taken and stay the
   designer's to confirm (NEEDS A RULING). If the designer keeps them, the Hollow Crown is built the same way, its strategy put
   with options first; if one is reversed, its alternative is named there, and where it lives in the code, the function.
5. **Not to get wrong**: **Entombed is the four heroes'**, never a companion's, and only the Titan's own chill entombs — any other
   freeze of a hero lasts one turn; **the length lives in `_freeze_turns`**, its one authored copy; **the aim narrows to the most
   Chilled hero and an Entombed hero stays in it**; **the stacks are a figure** and wait with the rest; and **`docs/state.md`
   stands 4.04 KiB under its 520 KiB** — the next batch archives what is closed before it writes.
