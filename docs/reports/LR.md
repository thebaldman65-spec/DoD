# Batch LR — The Battle Script in Eleven Files

**THE RECORD**: the task came from the designer's session on 17 December: split `scripts/battle.gd` (35,739 lines, 633
functions) into several focused files with **no change in game behaviour**, the designer to approve the shape before any code
moved; commit the `.gitignore` line for `save-backups/`; do not move the test suites (that is LS, next). LR put the shape — eleven
files, one chain of `extends`, by subject — and the designer answered **"Yes, build the 11"**. No other question was put
(`CLAUDE.md`'s *DO NOT ASK*): every other reading is in NEEDS A RULING with its other way. LR declares **Lane A**: a structural
change to the game's largest script, a new gate, a new instrument door and every gate that read the script re-pointed.

**THE VERDICT: BUILT AS APPROVED, AND THE GAME PLAYS THE SAME — FIVE SEEDED WHOLE-RUN SIMS ACROSS ALL TWELVE LINEAGES AND THE
THREE RUNGS PRINT HEAD's COMBAT LOGS LINE FOR LINE (35,978 LINES); THE RUN OF RECORD READS ALL 222 TARGETS AT THEIR ROWS, `check_de` 909 / 0**
- **Eleven files** (§1): `scripts/battle.gd` keeps every constant, variable, signal and static, the ledgers, the sim reports and
  the small helpers every layer calls; ten files above it each hold one subject; `scenes/battle.tscn` attaches the top one,
  `battle_scene.gd`. No line inside a function moved and every function is written once (633).
- **One door for the instruments** (§2): `battle_source.gd` joins the eleven for every gate and suite that reads the battle
  script's text, so no pin had to name a new file; `build_pin_manifest.py` reads the same join.
- **The reads that assumed one file** (§4): seven gates and suites read a window between two functions, a needle's first
  occurrence, a part as its own file or the scene script's own constants, and the split moved those; each now reads what it
  meant. And the six standing misses of IT's positional census sat on files LR's reader swap touched, so all six are repaired.
- **A new gate** (§5): `check_lr` holds the chain, one home for every declaration, one definition a function, the door, the two
  lists' agreement and that nothing reads the script around the door.
- **The `.gitignore` line** is its own commit, `1894a76`, before LR's.

## IN PLAIN WORDS

The battle code was one enormous file. It is now eleven files, each about one thing — the enemy's mind, the status effects, a
card resolving, the bot, the menus and so on — chained so that the game sees them as one script. Nothing about how a fight plays
moved: the same seeded runs print the same logs, word for word. The test instruments read the eleven files joined back into one
text, so they did not have to be rewritten; the handful that cared about the order of functions in the old file now ask for the
function by name. The biggest of the eleven, the file that resolves a cast, is still 9,622 lines, because its two central
functions call each other and cutting them apart means changing code, which this batch does not do.

## THE RECORD's FACTS, CHECKED AT SOURCE

| claim | read at | holds |
|---|---|---|
| `battle.gd` is 35,739 lines and 633 functions | `wc -l`; a top-level `func` count | yes |
| GDScript has no partial classes; a chain of `extends` keeps `self` | Godot 4.7 probe in a scratch project | yes |
| a file cannot call a function written only in a file above it | the same probe: *Function not found in base self* at parse | yes |
| `get_script_constant_map()` lists a file's own constants only | the same probe | yes — hence the door's `constant_map` |
| `node.CONST`, `node.get("CONST")`, `Script.CONST` and a static var reach an inherited one | the same probe | yes |
| `check_da` refuses `battle.tscn` in a gate and a helper named `_spawn` | `check_da.gd` §3 | yes — `check_lr` splits the literal |
| gates and the pin manifest pin text inside `battle.gd` | `pin-manifest.json`: 2,624 pins at HEAD | yes |

## §1 — THE ELEVEN FILES

The chain, lowest first, with each file's lines and functions on the landing tree:

| file | lines | funcs | subject |
|---|---|---|---|
| `battle.gd` | 6,014 | 136 | every declaration; the ledgers; the sim reports; the small helpers every layer calls |
| `battle_warband.gd` | 1,845 | 89 | the enemy's mind: intent, Malice and its spends, combos and passives, the boss questions |
| `battle_rules.gd` | 1,080 | 18 | the card's door: `_ability_usable`, the recast refusal, who a card may aim at |
| `battle_display.gd` | 1,448 | 48 | the turn bar, the strips, the chips, the plates' places, the skill-check bar |
| `battle_statuses.gd` | 4,656 | 103 | the status door, conjunctions, holds, ticks, every engine's meter, the heals |
| `battle_strike.gd` | 3,813 | 77 | the shared door's pieces, misses and parries, damage taken and deaths, rule engines, units entering the field, companions |
| `battle_cast.gd` | 9,622 | 20 | `_resolve` and `_resolve_special` and the helpers only they use |
| `battle_bot.gd` | 1,431 | 17 | the sim bot's rotation |
| `battle_end.gd` | 730 | 10 | victory, defeat, the boss's resolution, spoils |
| `battle_menus.gd` | 1,674 | 72 | the action bar, the pickers, items and Resolve, tooltips, the windows |
| `battle_scene.gd` | 3,482 | 43 | the scene's script: the fight's start and the spawn, the turn loop, the debug menu, the keyboard |

**How a function was placed.** A call graph of the 633 (comment-stripped, string references kept) gave each function its
callees; GDScript's rule fixed the floor — a function must sit at or above every file holding something it calls — and the subject
lists put it in a file at or above that floor. A small helper (40 lines or fewer, called from more than one layer, calling only
the base) stays in `battle.gd`. `_resolve`, `_resolve_special`, `_corpse_explosion`, `_kj_strike_back` and `_try_opportunist` call
one another, so they share a file. The placement had no violation before a line was moved, and Godot's parse agrees (§3).

**What moved, and what did not.** Each function moved whole with the comment block above it; every non-blank line of HEAD's file
stands in exactly one of the eleven, checked line by line by the splitter. Each new file opens with a header naming its subject
and the chain. `scenes/battle.tscn` attaches `battle_scene.gd`.

## §2 — THE INSTRUMENTS' DOOR: `battle_source.gd`

- `get_file_as_string("res://scripts/battle.gd")` is the eleven joined, lowest first; a part's own path reads `""`, so a walker
  over `scripts/` does not read the script twice; every other path is the file. LR replaced every
  `FileAccess.get_file_as_string(` at the root with the door, one for one (759 calls in 172 files), and every
  `FileAccess.open(…, READ)` + `get_as_text()` read of a game file (23 helper reads, 6 inline; `check_parse` and `check_de`
  left, which read logs and parse errors).
- `constant_map(script)` merges the chain's constant maps, lowest first; LR re-pointed every `get_script_constant_map()` asked
  of the battle node or its script (a fixture's and sixteen gates' and suites').
- `function_text(name)` reads one function whole from the part it stands in: the reads of §4 use it.
- `build_pin_manifest.py` reads the same join (`BATTLE_PARTS`), skips the door's own path as a holder, and records the part
  each battle pin lives in (`"part"`). Its manifest has the same keys as HEAD's at the same residency, plus five pins a swapped
  read made visible (2,624 → 2,629).

## §3 — NO BEHAVIOUR MOVED

**The seeded sims.** HEAD's tree and the split, each in its own lane, ran the same whole-run sims with the global dice seeded
before the scene (`tools/seeded_lr.gd`) and `DOD_SIM_FIGHT_SEED` set; the combat logs were compared line for line. HEAD
against itself first repeated exactly (unseeded, it did not: the global dice are drawn before the fight seed).

| seed | rung | party | runs | log lines | diff |
|---|---|---|---|---|---|
| 7 | Warden | the default four | 1 | 4,497 | 0 |
| 11 | Ruin | Berserker, Cryomancer, Devout, Beastmaster | 2 | 7,687 | 0 |
| 23 | Warden | Warden, Pyromancer, Holy, Sharpshooter | 2 | 9,300 | 0 |
| 31 | Ruin | Swordmaster, Arcanist, Occultist, Survivalist | 2 | 9,053 | 0 |
| 47 | Wanderer | Warden, Arcanist, Holy, Survivalist | 2 | 5,441 | 0 |

Every lineage, every rung; no script error in either arm. **The parse**: `check_parse` reads the ten new scripts and `check_lr`
and `battle_source.gd` with no parse error (§5).

## §4 — THE READS THAT ASSUMED ONE FILE

**Recon 0** ran HEAD's gates, unmodified, on the split (lanes/r0, 'Dawn of Decay HZ recon', prediction written at 15:24:32 before
the launch): stopped at 16:14, after 117 of the battery's targets, to give the machine to the candidate's run (it had run beside two other batteries): 68 red or throwing, 47 at their rows, two cut off mid-run (`check_gw`, `check_he`). Every red read the battle script's text — a function body, a needle, a constant map — that the split moved, as predicted. Every red read the script's text where the text is now elsewhere, as predicted; no target that only drives
fights moved.

**Then the door** (§2), and a second battery on the candidate (lanes/dev2, 'Dawn of Decay IA probe6', 15:34:48): 15:34:48–16:58, 220 targets: 211 at their rows; `check_de` 905 / 8 and one NOTICE (`check_parse` 312, its two new rows not yet written). The eight reds are the eight rows below, each repaired.
The reds left were positional reads, each repaired to intent — the function it meant, read through `function_text`:

| target | the read | why it broke | the repair |
|---|---|---|---|
| `test_batch_bl` control 1 | the text from `func _intent_category` to `func _enemy_turn` | the two ends sit in two files; the window took everything between | the nine functions that stood between them, read by name |
| `test_batch_bu` | the first `has_status("anointed")` and the first `_arcane_arrow_splash(attacker` | a lower file holds an earlier `_arcane_arrow_splash(attacker` | both read inside `_resolve` |
| `test_batch_bv` | `func _player_turn` to `func _autoplay_pick` | `_autoplay_pick` is another file's | `_player_turn` read whole |
| `test_batch_bw` | the first `attacker.berserk_strikes > 0` | `_special_raw`, a lower file's, holds one now | read inside `_resolve` |
| `check_ed` §2 | a `var` holding a `"res://…"` literal is a holder | the door's own path made every swapped read a holder | the door's path is not a holder, as the generator's RES has it |
| `check_jc` §1 | its sweep counts every file in `scripts/` read | the ten upper parts read empty through the door | the ten are read inside `battle.gd`'s text and not listed apart |
| `check_kt` §2, §3 | the scene script's own constant map, `EDICT_PCT` and `BRAND_PCT` | `battle_scene.gd`'s own map is empty (the form `(s.get_script() as GDScript)` the swap did not match) | the door's `constant_map` |
| `check_iu` §5 | the six standing MISSES rows of IT's positional census, stamped with their target files' md5 | LR's reader swap touched `check_ft`, `check_ig`, `test_batch_at` and `test_batch_bt`, and the rule is that a batch touching a MISSES row's target repairs the row | all six repaired, each saying REPAIRED AT LR §4 in its source and the census: `check_ft`'s two function windows end at the first line at the margin and its signature read takes all eight parameters; `check_ig`'s door window sees `static func`; `test_batch_at`'s vacuous ACTIVE-list check asks the whole of `CLAUDE.md`; `test_batch_bt`'s block ends at the next tranche's header |

**The positional sweep.** Every literal `find`/`rfind` in a root script whose first occurrence in the joined text falls in a
different function than in HEAD's file: 35. Each read: the two that broke are above; the rest read a haystack that is not the
battle script (a log, a line, `classes.gd`), loop over every occurrence, read a declaration whose text and order did not move,
or read inside a function body already (`check_ic`'s `_resolve` window ends at `_resolve`'s end in its own file; `check_im`'s
read above `_bewitched_strike` is its own comment; `check_jr`'s 400 characters above `var malice_ledger` are byte-identical).

**A lane's user folder moves `test_batch_bl`.** In a lane named *IA docsub*, four live checks (§1 every enemy declares at battle
start, 0 of 3; §2's three ledger rows) fail on **HEAD's own code** and pass in *IA probe6* and *HZ recon*. Something that folder
holds reaches the fight the suite spawns. Not chased: LR's work does not touch it, and the run of record avoids that name.

## §5 — THE GATE: `check_lr`

79 checks: §1 the chain (each part extends the one below, `battle.gd` extends Node2D, the scene attaches the top, the loaded chain
is the eleven); §2 no part but `battle.gd` declares anything (it holds 721 declaration lines); §3 no function written twice, 633 across the
eleven; §4 the door (the join, a part reads empty, any other file is itself, the constant map is `battle.gd`'s value for value, a
function read whole from its own file); §5 the door's `PARTS` is the manifest builder's `BATTLE_PARTS`; §6 no root script but
`check_lr` and the door reads the script with `FileAccess`; §7 synthetic negative controls for every detector.

**Controls on the real tree** (a copy of the candidate): a `const LR_PROBE := 1` appended to `battle_cast.gd` reds §2 at
*`battle_cast.gd` declares nothing of its own* and §4's constant map (537 against `battle.gd`'s); `battle_cast.gd` extending
`battle_statuses.gd` reds §1 at the chain and breaks the parse. Restored, 79 / 0.

**Baselines.** `check_lr` 79 / 0, new; `check_parse` 301 → 313 (the ten new scripts, `battle_source.gd` and `check_lr`).
`test_batch_bt` 342 → 343: its repaired block (§4) says in one check that it ends at the next tranche's header. No other row moved.

## §6 — THE DOCUMENTS

`CLAUDE.md`: the Architecture block names the eleven and says `battle.gd` in a rule means the eleven; two standing bullets — a
declaration lives in `battle.gd`, a function in the lowest file that can see all it calls; the code-health line says the split
was taken; one row in the instrument index. `docs/instrument-rules.md`: the door's rule, new. `docs/changelog.html` and
`docs/design-notes.md`: LR's entries, newest first. `docs/master.html` is untouched: it says what the game is, and that did not
move. `docs/state.md`: the WHERE, LR's RULINGS OWED, FOUND AT GK's closed item archived (`DoD-archive/state-archive.md`, ARCHIVED
AT LR), FOUND AT LB's window item corrected, the index rows.

## §7 — VERIFICATION

| run | tree | what | result |
|---|---|---|---|
| sims | lanes/head and lanes/dev, the split alone | five seeded whole-run sims, each arm | 35,978 log lines, no difference (§3) |
| recon 0 | lanes/r0, HEAD + the split, HEAD's gates | the whole battery | stopped at 16:14, after 117 of the battery's targets, to give the machine to the candidate's run (it had run beside two other batteries): 68 red or throwing, 47 at their rows, two cut off mid-run (`check_gw`, `check_he`). Every red read the battle script's text — a function body, a needle, a constant map — that the split moved, as predicted |
| dev2 | lanes/dev2, + the door and the swaps | the whole battery | 15:34:48–16:58, 220 targets: 211 at their rows; `check_de` 905 / 8 and one NOTICE (`check_parse` 312, its two new rows not yet written). The eight reds are the eight rows below, each repaired |
| repairs | lanes/dev3 and lanes/q1, copies | each repaired target | `test_batch_bu` 472 / 0, `bv` 531 / 0, `bw` 528 / 0, `bl` control 1 green, `bt` 343 / 0, `at` 360 / 0, `check_ed` 18 / 0, `check_iu` 186 / 0, `check_ft` 147 / 0, `check_ig` 51 / 0, `check_jc` 70 / 0, `check_kt` 59 / 0, `check_hx` 42 / 0, `check_is` 96 / 0, `check_lr` 79 / 0 |
| run of record | lanes/rec, 'Dawn of Decay IA final', built at 17:05:02 from HEAD `1894a76`'s committed files and LR's work, frozen | the whole battery, prediction written first | `check_de` 909 / 0, no NOTICE; all 222 targets at their rows (17:05:15–18:33:25), exactly as predicted (`report/PREDICT_record.md`, written before the launch); no script or parse error in any of the 223 logs; the tree's md5 list read back unchanged after the run (1,734 files) |

## §8 — LANE A's FLOOR, STEP BY STEP

- **The push check**: the remote's `class-merge` at `4f04ad1` (LQ), the tree one ahead with `1894a76`, pushed with LR. A
  `.mcp.json` line in `.gitignore` appeared in the working tree during LR; it is not LR's and is left unstaged.
- **The routing of record** (`docs/reports/LR-routing.md`): the subjects matched against HEAD's state at 15:28; 15 rows matched,
  the core's 15. **It came after the split was built in the scratch folder and before any document edit**: the code was split
  outside the tree first, to show the designer a shape that parses.
- **The premises at source**: the table above, each probed or read.
- **A recon**: recon 0, HEAD's gates on the split.
- **A new gate**: `check_lr`, with its controls.
- **The positional reads**: the sweep of 35 (§4).
- **The controls**: §5.
- **The run of record**: §7, its prediction written before its launch.
- **Not run, said so**: no separate blocks' reader, new-text reader or fresh reader was briefed — LR read the routed blocks
  itself; no literal sweep beyond the positional one, because no player-facing text moved.
- **The landing and the two ceiling readings**: `CLAUDE.md` 554,537 B at the open, 556,511 B = 543.47 KiB at the close — 36.53 KiB under its 580 (+1,974 B); `docs/state.md` 532,314 B at the open, 532,373 B = 519.90 KiB at the close — 0.11 KiB under its 520, not raised (+59 B net: FOUND AT GK's closed item archived, the rest written tight).

## FOUND AT LR

1. **A LANE's USER FOLDER CHANGES WHAT `test_batch_bl` READS** (§4): four live checks fail on HEAD's code in *IA docsub*.
2. **`battle_cast.gd` IS 9,622 LINES** (NEEDS A RULING 2).
3. **A POSITIONAL READ THAT LANDS ON ANOTHER OCCURRENCE STILL PASSES**: the sweep found none standing today, and
   `docs/instrument-rules.md`'s new block tells the batch that moves a function between parts to re-read the reads that name it.

## NEEDS A RULING — THE SPLIT; LR's OWN CALLS

*Each is built, and its way back named; the state's LR's RULINGS OWED carries the same four. No figure moved.*

1. **Where a function sits** (§1, LR's call): the lowest file that can see all it calls, by subject where that left a choice.
   **Else**: move one by hand, nothing it calls above it.
2. **`battle_cast.gd` is 9,622 of 35,795 lines**: `_resolve` and `_resolve_special` call each other and hold every card's arm.
   **Else**: a later batch splits the card arms out of `_resolve_special` by class, with a behaviour check of its own.
3. **The instruments read the eleven as one text** (§2). **Else**: about a thousand pins re-pointed by part, each moving again
   when its function moves.
4. **The suites stay at the root** — LS moves them to `tests/`.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

None. LR's work touched the reading side of the floor, not its steps.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — LR ran Lane A's floor (§8), with the blocks' reader, the new-text reader and the fresh reader not
   briefed and the routing taken after the split was built outside the tree.
2. **What was decided, and what is out of scope** — the battle script split into the eleven files the designer approved, with no
   behaviour moved; the instruments' door; `check_lr`. **Out of scope at LR**: every figure, card, rune and rule; moving the
   suites (LS). **Still open, the designer's**: LR's RULINGS OWED; LQ's; LP's items 2–5 and 7; and every older RULINGS OWED the
   state carries.
3. **What this was written from** — the designer's session's brief of 17 December and the designer's *Yes, build the 11*;
   HEAD `1894a76`.
4. **The open questions** — LS: the suites to `tests/`, and every `res://` path a suite names moves with it (the door's own path
   included); whether `battle_cast.gd` is split further.
