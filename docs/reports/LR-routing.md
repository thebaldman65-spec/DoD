# LR — THE ROUTING OF RECORD

Part of LR's report (`docs/reports/LR.md`). The subjects, matched against HEAD's state (`1894a76`'s, unchanged from `4f04ad1`'s) at 15:28:11 on 2026-12-17 — **after the split was built and parsed in LR's scratch and work folders (to show the designer a shape that parses, before the designer's yes), and before any document edit or any gate re-point**. Lane A's floor puts the routing before the first edit; the code was the first edit, outside the tree, and this record says so.

## THE BRIEF'S SUBJECTS

*The brief's (the designer's session, 17 December) and the designer's yes on the shape, LR's reading of what they settle (`report/subjects.md` in LR's work folder).*

- **S0** the record: the designer's approval of the split's shape (17 December); split battle.gd; the eleven files; no change in game behaviour; the .gitignore's save-backups line; the tests move to tests/ next (LS, out of scope)
- **S1** the build: battle.gd; battle.tscn; extends; the chain; get_script_constant_map; FIGURE_SOURCES; Battle constants; static func report lines; _hotkey_name; _resolve; _resolve_special; _spawn_units; _run_battle; the status door; the shared door; the enemy's intent; the bot; the menus; the debug menu
- **S2** the instruments: build_pin_manifest.py; pin-manifest.json; check_ed; check_parse; baselines.json; the battery; run_battery.sh GATES; new gate; gate_fixture; suite_fixture; FileAccess.get_file_as_string; the seeded sim; DOD_SIM_FIGHT_SEED; line-number citation; function window
- **S3** the words: CLAUDE.md — the Architecture block, battle.gd's code-health line, the instrument index; docs/instrument-rules.md; docs/state.md — the WHERE, the room; docs/changelog.html; docs/design-notes.md; docs/master.html
- **S4** the verification, Lane A's floor: the push check; the routing of record; the premises at source; a recon of HEAD's gates on the split; the seeded comparison; the run of record; the new gate; the landing; the two ceiling readings

## THE ROWS THE TRIGGERS MATCHED — 15

*Each trigger verbatim from its row.*

| block | subjects | the triggers that matched (verbatim from its row) |
|---|---|---|
| `` ### LI's RULINGS OWED `` | S1 | shared door |
| `` ### KQ's RULINGS OWED `` | S1 | shared door |
| `` ### KJ's RULINGS OWED `` | S1 | shared door |
| `` ### FOUND AT LB AND NOT FIXED `` | S2 | function window |
| `` ### FOUND AT JR AND NOT FIXED `` | S2 S3 | line-number citation, the WHERE |
| `` ### FOUND AT JA AND NOT FIXED `` | S1 | _resolve_special |
| `` ### FOUND AT IH AND NOT FIXED `` | S1 | _spawn_units |
| `` ### FOUND AT ID AND NOT FIXED `` | S1 | _resolve_special |
| `` ### FOUND AT HL AND NOT FIXED `` | S2 | line-number citation |
| `` ### GW's RULINGS OWED `` | S2 S4 | new gate |
| `` ### FOUND AT GK AND NOT FIXED `` | S0 | .gitignore |
| `` ### TWO SMALL DOC REPAIRS FR FOUND AND DID NOT TAKE `` | S2 | line-number citation |
| `` ### THE PIN MANIFEST IS BLIND TO A GATE THAT HOLDS ITS PATH IN A `const` `` | S2 S4 | build_pin_manifest.py, pin-manifest.json, check_ed, new gate |
| `` ### THE TEST TREE, AS OF EF `` | S2 S4 | run_battery.sh GATES, new gate |
| `` ### FIVE MORE THINGS FH FOUND AND DID NOT FIX `` | S2 S4 | new gate |

## THE CORE — 15, READ WHOLE

- `` ## WHERE THE PROJECT IS ``
- `` ## THE OPEN QUEUE ``
- `` ### LQ's RULINGS OWED ``
- `` ### THE CLERIC's MANA RATE ``
- `` ### SANCTITY's STEP ``
- `` ### BOIL OVER'S RATE ``
- `` ### THE CREST POOL ``
- `` ### FOUND AT IA AND NOT FIXED ``
- `` ### RULED AND NOT BUILT ``
- `` ### FOUND AT HX AND NOT FIXED ``
- `` ### THE PLAYTEST'S OTHER FINDINGS ``
- `` ### THE FOUR OTHER CONJUNCTIONS ``
- `` ### THE SKIRMISHER AND THE TRACKER ``
- `` ### THE SHAPE RECON ON `CLAUDE.md` ``
- `` ### TO WATCH IN PLAY ``
## THE LIST, AND ITS SIZE

**15 matched by a trigger**, **the core's 15** — 30 blocks (`route/route_cut.md` in LR's work folder: the 15 matched blocks, 26,246 B; the core read in place).

## OPENED

The 15 matched blocks cut from HEAD's state, read by LR itself; the core read in place; from `CLAUDE.md` the Architecture block, the repo-weight block and the instrument index; `docs/instrument-rules.md`'s index-hazard and positional-read blocks.

## NEEDED

Of the opened blocks, these bore on the work. The WHERE was rewritten for LR. The open queue got LR's RULINGS OWED, new, and LQ's passes out of the core with a row of its own. FOUND AT GK: its `.gitignore` item closed by `1894a76` and archived; its comment item re-pointed at the file the two comments stand in now. FOUND AT LB: its function-window item corrected — the Resolve block's declarations now stand above every function in `battle.gd`, so no window reaches them. Kept true by the build and left as they stand: LI's, KQ's and KJ's RULINGS OWED (the shared door is the same code in `battle_strike.gd`); FOUND AT JR (no line-number citation was written; `check_jr` §2 reads the documents, not the script); FOUND AT JA, ID and IH (their functions moved whole); FOUND AT HL and TWO SMALL DOC REPAIRS (no line citation touched); GW's RULINGS OWED and FIVE MORE THINGS FH FOUND (a new gate is written, `check_lr`, no older one touched); THE PIN MANIFEST IS BLIND (the builder now reads the battle script's eleven, and the `const`-path blindness stands as found); THE TEST TREE, AS OF EF (one gate joins `GATES`, `check_parse`'s row moves with it).

## FOUND AT THE CLOSE TO HAVE BORNE ON THE WORK AND NOT OPENED

LR swept HEAD's state for every block the routing left closed that holds one of the subjects' words (`battle.gd`, `battle.tscn`, `get_script_constant_map`, `FIGURE_SOURCES`, `_hotkey_name`, a function window, a first occurrence): 23 do, each naming `battle.gd` as the battle script, where a function or a table stands. Since LR `CLAUDE.md` says `battle.gd` in a rule or a record means the eleven, so each stays true; the three that state a fact about the file's shape were read:

- `` ### FOUND AT IT AND NOT FIXED `` — read, **NOT ROUTED**: its `const` naming a `BattleUnit` constant still does not parse under the battle/unit cycle; every constant stays in `battle.gd`.
- `` ### LN's RULINGS OWED `` — read, **NOT ROUTED**: `battle.gd` keeps LM's copy of the look, in the battle script.
- `` ## LIVE COUNTS AND CONSTANTS WORTH HAVING AT HAND `` — read, **NOT ROUTED**: its names three tables in `battle.gd`, all three in the battle script.

## THE INDEX's UPKEEP

**5 of 194 entries touched**: new — `` ### LR's RULINGS OWED `` (the core's by role); `` ### LQ's RULINGS OWED `` passes out of the core with a row; FOUND AT GK re-worded and re-stamped (its closed item archived); FOUND AT LB re-stamped (its window item corrected); the WHERE re-stamped (`index_stamp.py --write`).
