# Batch KT — The Hollow Crown, Built to Its Strategy: Heed the Edict

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KS landed (`50ff7e0`), its closing message recommended the next core
system: the Hollow Crown's boss strategy, the last boss owed one, its options put before anything was built. The next-step box
asked *"Build the Hollow Crown's boss strategy next?"*, and the designer answered *"Yes, Crown next"*. `CLAUDE.md`'s boss block
(JW §0) named the end boss owed; a boss's strategy is the designer's, so it was put with three options before any edit (KE's way,
KR's, KS's), each option's claims checked at source first (`report/options_checked.md` in KT's work folder); the designer picked
*"Heed the Edict (Recommended)"*. Their words and the option's preview as selected are kept verbatim in `RECORD_KT.md` (KT's work
folder). Balance stays parked by the designer's word at KR (*"dont worry about balancing ,we need to get all the core systems in
before we do any balancing"*). KT declares **Lane A**: a new mechanic and a new gate.

**THE VERDICT: DONE — THE DESIGNER's PICK BUILT: THE HOLLOW CROWN's ROYAL EDICT, COOLING 3, STANDS FROM ITS CAST UNTIL THE CROWN's NEXT TURN, AND WHILE IT STANDS EVERY ABILITY A HERO USES BUT THE BASIC ATTACK COSTS THAT HERO 15% OF ITS MAXIMUM HEALTH, A PRICE THAT NEVER FELLS A HERO (KT's READING); A DISPLAY CHIP NO DISPEL LIFTS SHOWS IT, THE CROWN's OTHER SIX MOVES ARE KEPT, AND THE BOT's HEROES ANSWER IT WITH THEIR BASIC ATTACK; `check_kt` HOLDS IT (59 CHECKS); THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 829 / 0 OVER ITS 202 RECORDED TARGETS, AND EVERY STEP OF LANE A's FLOOR RUN (§5). EVERY BOSS IS NOW BUILT TO ITS STRATEGY. BALANCE WAITS, THE DESIGNER's WORD: THE TOLL AND THE COOLDOWN ARE THE DESIGNER's FIGURES AND THE EDICT's WAIT A FIGURE PARKED UNTIL BALANCING; NO OTHER FIGURE MOVED, AND NO BALANCE QUESTION OPENS.**
- **The Crown's question, built** (§1): the end boss's new move, **Royal Edict** (cooling 3, the designer's figure), stands from
  its cast until the Crown's next turn, and while it stands each ability a hero uses but the basic attack costs that hero 15% of
  its maximum health (the designer's figure), a price that never fells a hero (KT's reading 4). A display chip shows it; no
  dispel lifts it. It comes first whenever it is ready (KT's reading 7), and under a taunt too (KT's reading 3). The Crown's six other moves are as they stood.
- **The bot answers** (§2): while an Edict stands, every hero the bot drives uses its basic attack — a POLICY, DV41 in the bot
  census — so its Cleric heals nobody then.
- **`check_kt` holds it** (new, 59 checks): the data, the Edict laid, the toll driven, the lapse, the choice, the bot's policy,
  `CLAUDE.md`'s record, and the player's files. Its 25 controls — three of them HEAD's own copies of the three gates KT repaired, red on KT's tree — each red it, or the gate
they hold, with the FAIL line they name (§5).
- **The sim tests the code, not the figures** (§3): four arms of the Crown's own fight, 300 fights each — HEAD, KT, KT without the bot's heed, KT with no toll — every fight won and no
error in any arm; the Crown opens with its Edict and issues it about once a fight, every Edict ends on time, and the heroes pay the
toll only where the bot's policy is taken out (2,020 tolls in 300 fights). The sim tests that the code does what it says; the
question's difficulty waits for balancing.
- **Every boss is built to its strategy**: the Bone Shepherd, the Withered Warden, the Ash-Wrought Tyrant, the Icewrought Titan
  and now the Hollow Crown; `CLAUDE.md`'s owed marker is off, everywhere it stood.

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`50ff7e0`): the option's claims before the question was put (`report/options_checked.md`), the plan's after the
pick and before any edit (`report/premises.md`, P1–P15, both in KT's work folder), with the rows the blocks' reader settled.

| Claim (the option's, or the plan's) | At source | Holds |
|---|---|---|
| The Crown is fought alone, one fixed fight after the final zone's boss | `run_state._compose_warbands`: an `endboss` node's enemies are `[END_BOSS_KIND]` — *FIXED, not composed … so it can be learned* | yes |
| Its kit: Crown of Thorns, Hollow Wail, Regalia, Sundering Decree (rung 2), The Long Dark (rung 3), Entrench | `data/enemies.json` `hollow_crown`; `Enemies.config` drops a move tagged above the rung played | yes |
| *declared a turn ahead, as every move is* | the intent store (`_declare_intent`, `_refresh_intent_plate`) | yes |
| *every basic attack is free* | Strike, Magic Bolt, Smite, Quick Shot: `"cost": 0`, no cooldown | yes |
| *items cost no turn* | `battle.gd`: *Items are shared by the party and never consume the turn* | yes — and a hero has no pass action |
| *unlike Silenced, it forbids nothing* | Silenced: one hero, its next turn, every ability but the basic dark (the Orc Hexer's Choking Hex, the Stillwrought's Stillness) | yes |
| A health price on an ability, the basic exempt, already exists | Branded (Rot Brand), in `_resolve` beside the cast's price: *the basic attack is no ability, and the price never fells* | yes — the toll is built beside it, by the same definition of a cast |
| A chip nothing dispels | a display chip (IG §1): *nothing ticks, dispels, cleanses or counts one*; KR's Overheated | yes |
| A support move is chosen by name when ready; a taunt skips the support half | `_enemy_support_action` (`_find_ready(u, "Regalia", …)`); `_choose_enemy_action`: *if not is_mocked* | yes — so a Warrior's Mocking Blow would stop every Edict (the blocks' reader's H5): KT issues the Edict above the skip (KT's reading 3) |
| A Break throws a declared move away | `_discard_intent`: only a move that overheats is spent (KR) | yes — a declared Edict is thrown away unspent (KT's reading 6) |
| The turn-start block clears per-turn state a short turn cannot miss | BATCH FK's block: *neither can be missed by a turn that ends early (a stun, a freeze, a death)* | yes — the lapse lives there |
| The designer deferred every balance decision until the core systems are in | the designer's words, `RECORD_KR.md` item 1 (KR) | yes |

## §1 — THE ROYAL EDICT: THE CROWN's QUESTION

**The question the option asks**: *when do you spend your cards?* The Crown issues an Edict; while it stands, every card but the
basic attack costs its caster health. Play the basics and the items through it, and the cards in the turns between.

- **The data** (`data/enemies.json`): a seventh move after Regalia — *Royal Edict*, `special: royal_edict`, cooling 3, cast on its
  own side, its wait Regalia's 3.0 — the initiative the move costs, which sets how long the Edict stands before the Crown's next
  turn (a figure no answer gave, parked: KT's RULINGS OWED, item 2) — no rung tag (KT's reading 9); its words *The Crown
  issues an Edict: until its next turn, each ability a hero uses, but the basic attack, costs that hero {=Battle.EDICT_PCT*100}%
  of its maximum health.*, each line inside the 44-character ceiling once the token reads 15.
- **The figure** (`scripts/battle.gd`): `EDICT_PCT := 0.15`, on its own line — the option's 15%.
- **The field** (`scripts/unit.gd`): `edict_standing` — the Edict's clock, a display chip's owner's field (IG §1).
- **The cast** (`_resolve_special`, `"royal_edict"`): the field set, the chip laid (`_sync_edict`: *Royal Edict*, tag *Ed*, its
  words reading the figure off the constant), a message and a log line naming the price.
- **The choice** (`_choose_enemy_action` → `_edict_issue`): whenever it is ready and none of the Crown's stands, ahead of every
  support and above a taunt's skip of the support half — KL's shape for Blood in the Water — so the Crown opens with it.
- **The toll** (`_resolve`, beside Branded's): a hero — never a companion — using an ability other than its basic, not as a
  counter, while `_edict_stands()`, pays `EDICT_PCT` of its maximum health (at least 1), never felled (floor 1), booked through
  `_book_self_cost`, floated and logged. A Branded hero pays both.
- **The lapse** (`_edict_lapse`): at the start of the Crown's next turn, in the turn-start block above the lost-turn branches, so
  a stun or a freeze still ends it; and with the Crown's fall (`_on_unit_died`).
- **What it leaves alone**: the Crown's six other moves and their figures; every other kind.
- **One code fix the close-read found** (`_edict_issue`): under the Long Silence a spent Edict, once its cooldown passed, was
  declared again every turn and fell back to the basic; it asks the Long Silence now, so the Crown chooses among its other moves
  (`check_kt` §5). The support half asks none, so a spent, unwarded Regalia still falls back to the basic every turn, as before KT
  (FOUND AT KT).

## §2 — THE BOT HEEDS THE EDICT (DV41)

`_bot_edict_pick`, asked at the top of `_autoplay_pick` after Redoubt's pick and the thaw: while an Edict stands, each hero the bot
drives uses its basic attack at its mark (`_bot_mark_pool`, a Broken body first), paying no toll. A POLICY, not a repair: the door
and the toll are the player's; a sim whose bot cast its cards into every Edict would measure a party that never reads the chip.
**Its cost, said**: under an Edict the bot's Cleric heals nobody, where a player may judge a heal worth the price; its one item, a
Health Potion under 35% of the drinker's health (DV14), costs no turn and no toll. Row DV41 in `docs/reports/IU-bot-divergence.tsv`; DV38's and DV39's mark sites are six since KT.

## §3 — THE SIM, A CODE TEST

**A code test, never a balance reading** (KA's word: the sim tests the batch's code and decides no figure). `tools/sim_kt.sh`:
the Crown's own fight, standalone — the data at `Enemies.MAX_RUNG` (every move), unseeded, the reference four (Berserker,
Cryomancer, Devout, Beastmaster), the battle log on (`DOD_SIM_DEBUG=1`, which prints every line and moves no die) — four arms of
300 fights, each on its own lane (`logs/sim/`; the prediction `logs/PREDICT_SIM.md`):

| arm | the tree | Edicts issued | lapsed / ended with the fall | tolls paid | won | hero falls a fight | rounds a hero |
|---|---|---|---|---|---|---|---|
| head | HEAD | 0 | — | 0 | 300 | 0.00 | 6.9 |
| kt | KT's candidate | 301 | 300 / 1 | 0 | 300 | 0.00 | 6.5 |
| nobot | KT without the bot's heed (K13) | 300 | 300 / 0 | 2,020 | 300 | 0.00 | 6.9 |
| notoll | KT with no toll (K4) | 302 | 300 / 2 | 0 | 300 | 0.00 | 6.6 |

**What it shows**: no `SCRIPT ERROR` or `Parse Error` in any arm; the Crown opens with its Edict and, in a fight this short, issues
it about once; every Edict ends at the Crown's next turn or with its fall; under the bot's policy no hero pays the toll, and with the
policy taken out the heroes pay it about seven times a fight — the toll is the door every cast passes (`nobot` is the toll's
reading: with the policy on, no cast reaches the toll line, so `notoll`'s zero shows only that the code runs without it). **What it
cannot show**: the question's difficulty. The reference four win every fight against the Crown alone and none falls; the standalone
Crown spawns unscaled — no end-boss multiplier, not met by a tired party at the end of a road — so the sim measures no difficulty,
and the toll and the cooldown wait for balancing.

## §4 — WHAT ELSE MOVED

- **`CLAUDE.md`**: the boss block's Crown bullet — *IS THE FIFTH BUILT TO IT (KT; …) — A TEMPO CHECK*, the Edict, the toll paid
  where Branded's is and never felling, the display chip, a taunt, the bot's heed — naming no figure (the block's own rule) and
  carrying no owed marker: every boss is built, so no bullet of the block says RULED, NOT BUILT.
- **`docs/combat-rules.md`**: a bullet in KL's and KS's shape under the intent block — *KT MOVED WHICH MOVE ONE KIND PREFERS* —
  worded apart from `CLAUDE.md` (`check_hx` §1b: no twelve-word run shared).
- **`docs/master.html`**: a paragraph, *The end: Heed the Edict*; the end boss's row of the zone table (its Edict at every rung);
  the cooling moves' list names the Royal Edict (`check_ji` §1f); §13's *PLACEHOLDER* line now says the end boss's figures are
  first guesses; the general taunt sentence of the enemy's choice and the Mocked row each gain the Crown's exception; the stamp.
  No bestiary row: the document says the end boss has none. **`docs/changelog.html`**,
  **`docs/design-notes.md`**: KT's entries.
- **`docs/state.md`**: KT's RULINGS OWED first (the core's row passes to it; KS's takes an ordinary row); FOUND AT KT; THE WARBAND's
  COOLDOWNS' *Royal Edict 0.00 (3)*; RULED AND NOT BUILT's end-boss bullet archived (every boss built); FOUND AT GJ's two Crown lines;
  THE LADDER's count (106); TO WATCH IN PLAY and the look-list; the bot population (DV41); a CROSS-TARGET SUPERSESSIONS row; the
  rules tally (HELD 328); KQ's re-take line; the WHERE. **Archived** to `DoD-archive/state-archive.md`, under *ARCHIVED AT KT*:
  thirteen closed items — RULED AND NOT BUILT's end-boss bullet, built, and twelve of FOUND AT KJ (two), KH (five) and KG (five),
  process records repaired or named, records that ask nothing, superseded re-roll figures and names the designer gave — each word
  for word with what closed it, held by no pin.
- **The censuses of record**: `IU-rules-census.tsv` (JW-003 re-read: no boss owed; KT-001, the Crown built, HELD);
  `IU-bot-divergence.tsv` (DV41; DV38's and DV39's mark sites six); `JW-picks.tsv` (the two new lines that read the warband, R
  and P).
- **Gates repaired to intent** (each with a HEAD arm in the controls; §5): `check_jw` §0's `BUILT_BOSSES` gains the Crown and its
  third needle moves from the owed marker to *A BOSS AUTHORED FROM NOW ON IS AUTHORED TO IT*; `check_ji` holds the Edict in
  `TUNED` at 3, drives it as a support cast (`SUPPORT_CASTS`), and holds it standing in §1c's taunted arms; `test_batch_bm` §6's
  rungs meet four, five and six. **Rows**: `check_parse` 278 → 279; `check_kt` new, 59. No other row moved: recon 1 read every target at its row but `check_iu`, whose §8 waited on the close-read (§5); `check_gj`'s carried red reads at its row's count, its draw moved by the Edict's declaration (FOUND AT KT). The pin manifest
  regenerated (2,484 pins).

## §5 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step, in the order the work
folder's times bear out (`PROGRESS.md` and the files' own times):
- **The push check**: `origin/class-merge` at `50ff7e0`, local HEAD, no tracked change, at 21:16:26 (`push_open.txt`);
  and again before the landing: `origin/class-merge` at `50ff7e0`, local HEAD, at 02:17:54, after the run of record and its
read-back, no tracked file changed (`logs/push_preland.txt`).
- **The readings at the open** (21:16:27, `tools/readings_kt.sh open` — one command for the open and the read-back): the player's
  90 files by md5 (`userdata_open_md5.txt`, as at KS's read-back), 623 user-data folders, the boot time (`boottime_open.txt`). The
  player's folder is read only for those md5s and that count: nothing written or launched there.
- **The options checked at source before the question was put** (`report/options_checked.md`, 21:21:03); the designer's pick
  recorded word for word with its preview (`RECORD_KT.md`, 21:38).
- **The routing of record before any edit** (`docs/reports/KT-routing.md`): the subjects (`report/subjects.md`), `route.py` on
  HEAD's state, taken 21:39:16 (`route/.taken`) — 24 rows and two population rows matched by a trigger, 9 blocks named by the
  record, the core's 15, 69 blocks cut (`route/route_cut.md`); the first lane edit at 22:21:29 (`logs/.first_lane_edit`).
- **The premises at source** (THE RECORD's FACTS above; `report/premises.md`, P1–P15).
- **The blocks' reader before the first lane edit** (`report/blocks_reader.md`): **6 HIGH, 12 MEDIUM, 16 LOW**, each checked at
  source and taken or named before an edit reached a lane (`report/plan.md`, REVISION 1). Its HIGHs: H1–H3 `check_ji` three ways
  (the Edict's cooldown the line prices at none, its support drive, the two texts that name every cooling move); H4 `check_jw` §4's
  census of the battle's warband reads; H5 a taunt that would switch the Edict off — taken as KT's reading 3, KL's shape; H6 the
  state's room — twelve closed items archived (a thirteenth, the end-boss bullet, at the readers' word, below).
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_kt.py`, `gates_kt.py`, `docs_kt.py`,
  `state_kt.py`, `fill_kt.py`; `check_kt.gd` itself; the readers' mends kept as scripts — `mend_ntr_kt.py` and the state's),
  every anchor asserted once, the tree built fresh from a clean clone each time (`tools/build_kt.sh`); the landing behind the hash
  guard (below).
- **A new gate**: `check_kt`, 59 checks in eight sections; `run_battery.sh`, `baselines.json` (its row; `check_parse` 278 → 279)
  carry it.
- **The first pre-run** (`logs/PREDICT_P1.md` 22:22:13, `logs/p1/`, 55 gates each alone on three clones, to 22:26:56): `check_parse`
  279, `check_kt` 58 / 0, `check_ji` 109, `check_jw` 62, `test_batch_bm` 800 and every other target green but two — `check_is` §5
  (FOUND AT KG's re-worded row held one trigger of the three it needs; repaired, and `check_is`, `check_it` and `check_iv` green alone, `logs/p2/`) and
  `check_iu` §8 (the routing record's close list, a placeholder until the close-read).
- **The new text's reader** (`report/new_text_reader.md`): **1 HIGH, 5 MEDIUM, 10 LOW**; **the close-read** (`report/close_read.md`,
  the 104 blocks KT did not open and the blocks it edited): **2 HIGH, 5 MEDIUM, 10 LOW**. The close-read's two HIGHs: the taunt
  sentence written in `CLAUDE.md`, `master.html` and `check_kt`'s note before REVISION 1 took the opposite reading (the new text's
  reader's one HIGH too), and the end-boss bullet of RULED AND NOT BUILT deleted rather than archived (its M3) — both mended. Every
  other MEDIUM and LOW taken but the close-read's further archive candidates (the room holds); one was code — under the Long Silence
  a spent Edict, once its cooldown passed, was declared again every turn and fell back to the basic, so `_edict_issue` asks the Long
  Silence, held by `check_kt` §5 (59 checks); the support half asks none, so a spent, unwarded Regalia still falls back (FOUND AT KT).
  **REVISION 1 was written into `plan.md` at 22:22:32**, after the first lane edit (22:21:29); the scripts it records were revised
  before that edit (their `.r0` copies, 22:14 to 22:16). **The rebuild of 00:03:58** carried every mend; **P5** (`logs/p5/`) read
  `check_kt` 59 / 0, `check_is`, `check_it` and `check_iv` green.
- **Recon 1** (`logs/r1.out`, `logs/r1out`; the prediction `logs/PREDICT_R1.md`): the whole battery on the build of 22:28:54, before the readers' mends, to 23:51:41, exit 0. **Green but the two carried and the one red named before the run**: `check_cm_live` 13 / 5, its FAIL lines KS's run of record's word for word; `check_gj` 70 / 1, the same defect — the card 20 short of the purse — at *+170 gold and the purse moved 190* where KS read +166 / 186, **not predicted**: the end boss now declares its Edict where it declared Regalia, and the draws after the fight moved (the positional reader A's rows 98–99; probed below); and `check_iu` 185 / 1, §8, the routing record's close list a placeholder until the close-read, as P1 read it — with it `check_de` 829 / 1 (825 and check_kt's row's four), its one check_iu's, 202 of 202 recorded targets swept. As predicted: `check_kt` 58, `check_parse` 279, `check_ji` 109, `check_jw` 62, `test_batch_bm` 800, `check_gw` 76 at 96 sites in 10 targets; the seeded roads at KS's counts — `check_gp` 441, `check_go` 369 (§12's Pack Bond stretch 100 frames to KS's 140, inside the 0 to 140 the earlier logs hold), `check_gf` 104, `check_gv` 1,072, `check_fh` 168 — and the live Crown fights green (`check_fh`, `check_jq` 67); the unseeded inside their bands (`test_batch_an` 6,021, `test_batch_bk` 131, `check_hk` 168); the harness 22 / 382 / 8; no `SCRIPT ERROR` or `Parse Error`. **The pre-run on the mended candidate** (`logs/PREDICT_P3.md`, `logs/p3/`, 45 gates on three clones, and `logs/p4/`): `check_kt` 59 / 0 and every target green but `check_iu` §8, two of the close list's lines naming no ROUTED / NOT ROUTED — marked, and `check_iu` 185 / 0 alone (`logs/p4/`).
- **The controls** (`tools/ctl_kt.py` and `ctl_kt.sh`, each arm on its own clone of the candidate; every anchor dry-checked on it; `logs/PREDICT_CTL.md`, `logs/ctl/`): **25 of 25 bit**, each gate red with the words its arm names — K1 the toll's figure moved, K2 the cooldown moved, K3 a rung tag, K4 the toll gone, K5 the basic tolled, K6 the floor gone, K7 a counter tolled, K8 the lapse's call gone, K9 the fall not ending it, K10 a taunt holding it back, K11 a second Edict while one stands, K12 a Break spending it, K13 the bot's heed gone, K14 the Crown's bullet marked owed, K15 the cast setting no field, K22 the Long Silence not asked; K16 and K17 `check_ji` (§1a's disagreement and §1f's record; §1c's *never chosen*); K18–K20 `check_jw` (§0's needle, the Crown not named built, §4's unclassified site); K21 `test_batch_bm` (*rung 1 meets four*); and **H1–H3, HEAD's own copies of `check_jw`, `check_ji` and `test_batch_bm` on KT's tree, each red where its repair answers** — the second arm of every repair. K2 bit on its line first as *cools 2.0*, the data's number read as a float, where its want said *cools 2*: the gate prints the cooldown whole now, and K2 bit again with its want (`logs/ctl2/`). **And the probe** (`tools/gjprobe_kt.sh`, `logs/PREDICT_GJ.md`, `logs/gj/`): `check_gj` on a clone of the candidate with Royal Edict taken out of the Crown's data reads KS's *+166 gold and the purse moved 186* — so recon 1's +170 / 190 is the Edict's declaration moving the draws, the defect the same.
- **The sim** (§3): four arms of the Crown's own fight, 300 fights each (`logs/sim/`, `logs/PREDICT_SIM.md`): every fight won and no error in any arm; the Edict issued about once a fight and ended on time in every arm that holds it; no toll under the bot's heed, 2,020 with it taken out, none with the toll taken out — as predicted. The mechanic is held by `check_kt`, which drives each step.
- **The literal sweep** (`tools/litsweep.py`, IU's) on the candidate over the 21 files it changes (`logs/litsweep_b1.tsv`,
  `logs/landing_files_b1.txt`): 31,150 literals; **LOST 17** — the archived items' names and process words in the state, and
  *five* in the bot census (DV38's and DV39's mark sites, six since KT) — none read from those files by a holder that recon 1 found
  red; GAINED 789. On the final candidate, after every mend (`logs/litsweep_final.tsv`, `logs/litsweep_final.out`, the same 21 files): 31,150
literals, **LOST 17** — the first sweep's, the same — and GAINED 789; every holder of a lost literal green in recon 1, s1 and s2.
- **The positional reads** (`tools/pos_*.py`, KM's; `route/pos/`): 489 → 489 NEED; 10 SAME BY WINDOW and 5 LINE-SHIFT BY WINDOW;
  240 SAME BY HUNK outright; 3 SAME BY OCCURRENCE; the reader's list 342 (READ 231, POPULATION 98, FIXED WIDTH 13) split A 171 /
  B 171, two readers on `lanes/read2` (a copy of the candidate at 22:49:22) against the repository (`route/positional_kt_a.tsv`,
  `_b.tsv`; each reply saved on arrival): **A STANDS 85, LINE-SHIFT 68, IN-PLACE 18; B STANDS 54, LINE-SHIFT 83, IN-PLACE 34;
  OFF-SUBJECT 0, UNPORTED 0.** Soft spots named: `check_gw` §2 at its ceiling; `test_batch_bn` §1's window nine characters past its
  needle (as at KS); three index rows at 399 or 400 B; `check_gj`'s two draws after an end-boss fight whose declarations moved.
  a second delta pass from `read2` to the final candidate (the readers' and the fresh reader's mends: two comment lines in
`battle.gd`, the gate's comment and message, the state's lines, the census row): 248 read nothing that moved, 12 hold by window,
204 by hunk, 25 HIT — a needle (*heroes*, *strike*, *support*) on the one re-worded comment line, where it already stood, and the
state's edited lines — each settled by its gate's run on the final tree in s2 (below), every one at s1's verdict.
- **The subset s1** on the final candidate: (`logs/s1/`, `logs/s1.out`, `logs/s1_targets.txt`; the prediction `logs/PREDICT_S1.md`, born before the launch): 196 targets —
the battery less `check_gp`, `check_de`, the two scene targets and the run harness — on three clones of the candidate built at
00:03:58, to 00:39:01. **Every target at recon 1's count and verdict but three**: `check_iu` 185 / 1 → 185 / 0 (§8's list filled),
`check_kt` 58 → 59 (the Long Silence arm), and one unseeded inside its band, `check_hk` 168 → 170. The carried two at recon 1's
FAIL text word for word (`check_gj` +170 / 190); no `SCRIPT ERROR` or `Parse Error`; every line of the prediction held. After the
fresh reader's mends, **s2** replayed 64 targets — the positional delta's hit gates and every gate that opens the state, the
archive, the censuses or the routing record, with `check_kt`, `check_ji` and `check_jw` — on the rebuilt candidate (`logs/s2/`,
`logs/s2_targets.txt`, `logs/PREDICT_S2.md`), to 00:48:46: every one at s1's count and verdict, and `check_gp`, which s1 leaves
out, at recon 1's 441; no error. Every line of the prediction held.
- **The fresh reader of this report** (`report/fresh_brief.md`): (`report/fresh_read.md`; it read `lanes/read3`, a copy of the candidate built at 00:03:58, and this report as it stood then,
`report/KT_fresh_input.md`): **2 HIGH, 11 MEDIUM, 11 LOW**, each tested at source before it was taken. **Its two HIGHs held**:
`check_kt`'s count was stale in the verdict and §4 (58, where the Long Silence arm made it 59); and *asks the Long Silence as every
pick does* was false — the support half and the attacks ask none, so a spent, unwarded Regalia still falls back to the basic under
the Long Silence (said, in FOUND AT KT; not widened), and the two comments that said it are re-worded. **Its MEDIUMs**: §2's item
(the Health Potion, as DV41 says), the archive's count (thirteen), the readers' HIGHs' account, the `notoll` arm (no cast reaches
the toll under the bot's heed, so `nobot` is the toll's reading), the standalone Crown unscaled, the wait explained (here and in the
state), the verdict's readings marked, reading 3's reversal, REVISION 1's time, and `_choose_enemy_action`'s header comment — each
mended. **All 11 LOWs taken**: the times, the counts, the brief saved (`report/fresh_brief.md`), P5 and the rebuild named, the
gate's parked-figure message, JW-003's anchor moved off JW-004's, master's two taunt edits listed.
- **The run of record** (`lane.sh battery` on `lanes/b1`; `logs/run.out`, `logs/rout`; the prediction `logs/PREDICT_RUN.md`, born 00:55:00, before the
freeze and the launch; read target by target against recon 1, `logs/r1.out`, and against s1 and s2): **green but for the two
carried**, as predicted: `check_cm_live` 13 / 5, its FAIL lines KS's run of record's word for word, and `check_gj` 70 / 1, *the
card says +170 gold and the purse moved 190*, recon 1's and s1's word for word. Every target at recon 1's count but recon 1's red,
mended before the run — `check_iu` 185 / 1 → 185 / 0 (§8: 59 matched rows, 15 core, 9 misses at the close) and with it `check_de`
829 / 1 → 829 / 0 — `check_kt` 58 → 59 (the Long Silence arm), and two unseeded inside their bands: `test_batch_an` 6,021 → 6,018,
`check_hk` 168 → 170 (s1's); each of s1's 196 logs and s2's 64 at the run's count and verdict but `test_batch_an`, unseeded
(s1 6,021, s2 6,016). `check_kt` 59, `check_parse` 279, `check_ji` 109, `check_jw` 62, `test_batch_bm` 800, `check_is` 96 (§5 172
blocks, 15 in the core, 157 rows), `check_hx` 42 and `check_gw` 76 (96 sites in 10 targets, its ceiling), each with no failure;
the seeded roads at recon 1's counts — `check_gp` 441, `check_go` 369 (§12's Pack Bond stretch 140 frames, KS's, where recon 1
read 100), `check_gf` 104, `check_gv` 1,072, `check_fh` 168; `check_jq` 67; `test_batch_bk` 131 and `test_batch_bg` 43; the run
harness's three gates 22 / 382 / 8; `check_map_screen` complete and `check_ct_map` 83; no `SCRIPT ERROR` or `Parse Error` in any
of its 203 logs; **`check_de` 829 / 0, 0 notices, 202 of 202 recorded targets at their rows**. The tree frozen 00:55:01
(`lanes/b1.md5`, 882 files), launched after it, done 02:17:24, exit 0, nothing else loading the game beside it; every line the
prediction gave held.
- **The read-back** after the run (`tools/readback_kt.sh`, 02:17:50 — `readings_kt.sh after`, the open's one command): the frozen tree at its 882
md5s, none differing (`logs/b1_after_run.md5`); the player's 90 files at the md5s read at the open, none differing, both lists in
one path form; 623 user-data folders, as at the open; no reboot — the boot time as at the open.
- **The listing**: (`tools/listing_kt.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen
  tree with this report in): the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`: the fourteen
  gates KS's listing ran but `check_ks`, and `check_kt`, on a clone of the run of record's tree with this report in, byte for
  byte as it lands — every one green at its run-of-record count: `check_jt` reads 204 reports, CW to KT, the newest ending on
  its closing block; `check_jr` §2's line-number ceilings held (the report carries none of its spellings, grepped before the
  launch).
- **The landing** (`tools/land_kt.py`, behind the hash guard): every file of the frozen tree's diff, copied only where the
  repository held HEAD's bytes and the tree held the bytes the freeze recorded; `project.godot` never; the report from the work
  folder after its landing check.

## FOUND AT KT

- **NO SIM FIGURE ON RECORD MET THE EDICT**: every whole-run figure met the Crown before KT (THE SIM's RECORDED FIGURES), and
  `_book_self_cost` books nothing in a sim, so the toll stands in no sim ledger.
- **THE PLATE FILES THE EDICT AS A BUFF**: `_intent_category` reads a move aimed at its own side as *bolster*, so the plate shows
  a blue ▲ for a move that taxes the heroes; the chip and the move's words say what it does.
- **FOUR RULES REACH IT AS THEY REACH EVERY MOVE**: Heads Down makes a declared Edict fall back to the basic; the Long Silence lets
  it come once a fight (a spent, unwarded Regalia still falls back to the basic every turn, the support half asking no silence); a Broken, maddened Crown's turn may go to its psychotic support; Encumbered cools it longer.
- **THE BOT WAITS OUT EVERY EDICT (DV41)**: its Cleric heals nobody under one, where a player may pay the toll for a heal.
- **THE MOCKED CHIP SAYS *Must attack the taunter***, and a taunted Crown still issues its Edict (KT's reading 3).
- **THE SEEDED ROADS HELD; `check_gj`'s DRAW MOVED** (recon 1): `check_gp`, `check_go`, `check_gf`, `check_gv` and `check_fh` read at
  KS's counts; `check_gj`'s carried red reads +170 / 190 where KS's read +166 / 186 — the end boss declares its Edict, and with the
  Edict out of the data it reads KS's (`logs/gj/` in KT's work folder).
- **BRANDED AND AN EDICT NEVER MEET IN PLAY**: Branded comes only from the Blightcap and the Crown fights alone, so `check_kt`
  §3's arm is a built case.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); SEVEN OF KT's OWN READINGS, TAKEN, AND ONE FIGURE PARKED

0. **BALANCE WAITS UNTIL THE CORE SYSTEMS ARE IN** (the designer's, 1 December, recorded at KR): no balance question opens at KT;
   the toll and the cooldown are the option's figures, left for tuning; the sim tests the code.
1. **Answered and built: THE HOLLOW CROWN's QUESTION** (the designer's pick of three, *"Heed the Edict (Recommended)"*): Royal
   Edict, cooling 3, stands from its cast until the Crown's next turn; under it each ability a hero uses but the basic attack
   costs that hero 15% of its maximum health; a display chip no dispel lifts.
2. **Parked, a figure no answer gave: THE EDICT's WAIT.** The option named no delay — the initiative the move costs, which sets how long the Edict stands before the Crown's next turn; Regalia's 3.0, its sibling self-cast's, is
   taken to build, and waits with the rest of the figures until balancing opens (KG's rule: a figure no answer gave is a
   question, not a credit). **Where it lives**: the move's `delay` in `data/enemies.json`.

**KT's own readings, seven, each taken and each the designer's to reverse:**
3. **A TAUNT DOES NOT HOLD IT BACK**: the Crown issues its Edict under a taunt, ahead of every support — KL's shape for Blood in
   the Water, the designer's — so a taunt answers its blows and not its question. **The alternative**: the support half's rule,
   a taunted Crown strikes — and a Warrior's Mocking Blow, free and cooling 1, would stop every Edict. **Reversing it**:
   `battle._edict_issue`'s call, moved below the taunt's skip in `_choose_enemy_action`.
4. **THE PRICE NEVER FELLS A HERO** (Branded's idiom): a hero with less health than the price pays down to 1. **The
   alternative**: the toll can fell its payer. **Reversing it**: the floor in `_resolve`'s Edict line.
5. **A CAST IS BRANDED's CAST**: a counter, a free copy, a gated Sloppy and an item pay nothing; Twin Hunt's and Snap Shot's free
   casts pay; the Sharpshooter's presses are his basic; a companion pays nothing; a Branded hero pays both.
6. **A BREAK OR A STUN THROWS A DECLARED EDICT AWAY UNSPENT**, unlike the Tyrant's Verdict: it is declared again at once; a
   standing Edict ends only at the Crown's next turn or its fall. **The alternative**: KR's spend. **Reversing it**:
   `_discard_intent`.
7. **IT COMES FIRST**: issued whenever it is ready and none stands, ahead of Regalia, so the Crown opens with it.
8. **THE BOT HEEDS IT** (§2; a POLICY, DV41): its basic attack at its mark while an Edict stands, so its Cleric heals nobody
   then. **The alternative**: the kit's Heal still cast on an ally under half health, paying the toll.
9. **IT COMES AT EVERY RUNG**: the option named no rung, so the Edict carries no rung tag and the Crown meets it at rungs 1, 2 and
   3. **The alternative**: a rung tag, as Sundering Decree's and The Long Dark's. **Reversing it**: the move's `rung` in
   `data/enemies.json`.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KT added `check_kt`; nothing it runs has passed ten batches. **What found KT's findings, by step**: the options'
check at source found a hero has no pass action and the Warrior's kit all strikes, so the toll spares the basic attack; the
premises found Branded already prices an ability in health at the cast's one line; the blocks' reader found two gates the build
reds four ways (`check_ji` three, `check_jw` §4), a taunt that would switch the Edict off, a Break that throws it away unspent, the
marker standing in six places, and twelve closed items to archive for room; the first pre-run found an index row two triggers
short; it and recon 1 found the routing record's close list waiting on the close-read, and the third pre-run two of its lines naming no
ROUTED / NOT ROUTED; the new text's reader and the close-read found the taunt sentence written before REVISION 1 took the opposite
reading, the end-boss bullet deleted rather than archived, and a spent Edict under the Long Silence declared again every turn;
recon 1 found `check_gj`'s draw moved, and the probe found the Edict's declaration moving it; the controls found K2's want read
against a cooldown printed *2.0*; the sim found no toll paid under the bot's heed and about seven a fight without it; the
positional readers found nothing off its subject; the literal sweep found seventeen literals gone, none from a file its holder
reads; the fresh reader found `check_kt`'s count stale and *as every pick does* false, and eleven MEDIUMs; the subsets, the run of
record and the listing found nothing — each read what its prediction said it would; the read-back found nothing.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KT ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): a new mechanic, a new gate, every step (§5).
2. **What was decided, and what is out of scope** — the Hollow Crown's *Heed the Edict*, the designer's pick of three (*Brace for
   the Long Dark* and *Protect the Crowned* not picked). **Out of scope at KT**: every figure (the toll and the cooldown were the
   option's; the wait is parked); the plate's buff arrow (FOUND AT KT). **Still open, the designer's**: KJ's RULINGS OWED items
   1–8; the readings KK to KT; KI's item 1; the two look-list rows left NOT YET (FOUND AT KF). **Parked by the deferral**: KQ's
   three questions, KP's two, the Edict's wait, and the balance items KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_KT.md`, the option's preview as selected);
   `CLAUDE.md`'s boss block (JW §0); `docs/combat-rules.md`'s intent block; Branded's toll (the price's shape) and KR's Overheated
   (the display chip's); every fact about the code as a file and a function, with a quoted line where one decides it (THE
   RECORD's FACTS).
4. **The open questions, both branches decided** — none of KT's own stands open; its seven readings are taken and stay the
   designer's to confirm (NEEDS A RULING), each with its alternative and, where it lives in the code, the function. **Every boss
   is built**: the next core system is the designer's to pick, among those RULED AND NOT BUILT and THE FOUR OTHER CONJUNCTIONS.
5. **Not to get wrong**: **the toll is charged at the cast's one line, beside Branded's**, by the same definition of a cast; **the
   Edict is issued above a taunt's skip**, so a test of a taunted Crown's blows holds the Edict standing (`check_ji` §1c); **its
   clock is a field, not a status**, so nothing dispels or ticks it; **the toll and the cooldown are figures** and wait with the
   rest; and **`docs/state.md` stands 6.26 KiB under its 520 KiB** — the next batch archives what is closed before it writes.
