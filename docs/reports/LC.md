# Batch LC — The Decay, One Clock for the Whole Run

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after LB landed (`0962e7b`), its closing question was *"Start the next
system?"*, and the designer answered *"Yes, next system"*. The design pass put the three systems LB's pass had put and the
designer had not taken (Party Resolve was built at LB; THE LADDER stays set aside, as the designer left it), and the designer took
**The Spreading Decay (Recommended)**: *"A run-wide clock named for the game. It rises with each step on the map and with fights
that drag on. At set points the road darkens (fights gain a twist, events turn grimmer), and some choices push it back."* Eight
more answers followed, each the recommended option: **Steps and long fights**; **Twists and grimmer events** (*"Past each mark,
ordinary fights carry a twist from the game's existing deck … with no reward, and events cost more or hurt more"*); **Bosses and
some choices**; **Whole run, one clock**; **Steady** (*"Holds 100, with marks at 25, 50 and 75. Each step on the map adds 2. A
fight that runs past 60 turns adds 1 more for every 10 turns after that"*); **Every fight, growing** (*"Mild ones past the first
mark, up to medium past the second, up to hard past the third. Never two at once: a fight you bargained for keeps its own"*);
**Costs and harms grow** (*"an event's gold costs and the damage it deals grow by a quarter … Its good outcomes stay the same"*);
and **Moderate** (*"Beating the mini-boss lowers it by 5 and a zone boss by 10. The merchant sells Ward the Road: lower it by 10
for 40 gold, once a visit. Three existing events gain a choice that lowers it by 10 at a cost"*) — `RECORD_LC.md` in LC's work
folder, verbatim, with each question as put. Balance stays parked by the designer's word at KR (*"dont worry about balancing ,we
need to get all the core systems in before we do any balancing"*): every figure is the designer's and provisional. LC declares
**Lane A**: game code, a new gate.

**THE VERDICT: DONE — THE DECAY, THE DESIGNER's *SPREADING DECAY*, BUILT AS ONE CLOCK FOR THE WHOLE RUN: IT HOLDS 100 WITH MARKS AT 25, 50 AND 75; EVERY STEP ON THE MAP ADDS 2, AND A WON FIGHT PAST 60 TURNS ADDS 1 FOR EVERY FULL 10 AFTER IT; BEATING THE MINI-BOSS LOWERS IT 5 AND A ZONE BOSS 10. PAST EACH MARK EVERY ORDINARY FIGHT CARRIES ONE TWIST FROM THE BARGAIN DECK WITH NO REWARD (MILD, THEN UP TO MEDIUM, THEN UP TO HARD), AND AN EVENT's GOLD COSTS AND DAMAGE GROW BY A QUARTER; THREE EVENTS GAIN A CHOICE THAT LOWERS IT 10 AT A COST, AND THE PEDDLER SELLS WARD THE ROAD (10 FOR 40 GOLD, ONCE A VISIT) — WITH A METER ON THE MAP, THE STRIP's *THE DECAY* HEAD, THE RUN SAVE AT v18 AND THE BOT MEETING IT THROUGH THE PLAYER's DOORS IN A RUN SIM.** **THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 865 / 0 OVER ITS 211 RECORDED TARGETS, EVERY LINE OF ITS PREDICTION AND OF THE READ-BACK's HELD, AND EVERY STEP OF LANE A's FLOOR RUN IN ITS ORDER (§4).** Balance waits, the designer's word: no figure of the game was chosen but the designer's. No question is put; fifteen readings stand for the designer to confirm.**
- **The Decay, built** (§1): one clock for the whole run, its step and its long fight, the push-backs, a twist on every ordinary
  fight past a mark, events' costs and harms grown, Ward the Road at the Peddler, three events' new choices, a meter on the map,
  the strip's *THE DECAY* head, the run save at v18, and the bot meeting it through the player's doors in a run sim. No figure of
  the game is new but the designer's; the three new choices' costs are ones the game already charges (reading 9).
- **The sim tests the code** (§2): a run sim, three runs to the end boss and no script error, every term of the clock run (23.7 at a run's end; twists armed 5.00 a run, wards 2.33, event push-backs 0.67, long-fight points 0.67); a standalone sim meets no Decay. One line of its prediction missed: the sim's *highest* is a reading at a run's end, not the peak.
- **The room**: LC wrote 10,242 B to `docs/state.md` and archived six whole blocks, 11,273 B (§3); the state closes at
  530,144 B, 2.28 KiB under its ceiling — under the 6 KiB margin again, so the next batch archives first (PROJECTED FOR LD).
- **What it does not do**: no figure moved and no sim figure on record was re-taken (FOUND AT LC); an elite and the mini-boss keep
  what they were dealt (a bargain, or on Ruin the mini-boss's fixed modifier) and take no twist of the Decay's (reading 5); the fight node's hover does not predict a twist
  (reading 15).

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`0962e7b`) before any edit (`report/premises.md`, P1–P17, in LC's work folder). Where a reader's finding moved
what was taken, the row says so.

| | The record said | At source | Taken |
|---|---|---|---|
| P1 | *"A run-wide clock … the one run-level pressure the game doesn't have yet"* | **Holds**: no run-level meter in `scripts/run_state.gd`; nothing named *Decay* in `scripts/` but flavour lines, a dormant status (reading 16) and Wanderer's rung blurb *"The Decay is thin here. No twist."* — false once the Decay's twist runs on every rung (the blocks' reader's H1) | `Run.decay`, an int, 0 at `new_run`, saved, never reset at `advance_zone`; Wanderer's blurb reads *"The rung lays no twist of its own."* |
| P2 | *"A run is about 49 steps"* | **Holds**: 16 slots a zone × 3 + the end boss = `total_slots()` 49 | At 2 a step a run that pushes nothing back walks 98 |
| P3 | *"Each step on the map adds 2"* | **Holds as a door**: `Run.advance(node)` is the one mover — the map's press, its debug jump and the sim's walk all call it; a blacksmith, merchant or event is a step too | `advance` adds `DECAY_PER_STEP` through the one writer, `add_decay`, held inside 0 and `DECAY_MAX` |
| P4 | *"A fight that runs past 60 turns adds 1 more for every 10 turns after that"* | **Holds**: `battle._turns_taken` counts every unit's turn, per fight | `floor((turns − 60) / 10)`: a full ten turns earns the 1 (reading 2); only a won fight books it |
| P5 | *"Beating the mini-boss lowers it by 5 and a zone boss by 10"* | **Holds as two sites**: a won fight is booked in `battle._check_end`'s victory branch and in `RunSim.on_battle_end`, each after `claim_reward` | ONE door, `Run.decay_after_victory(node_type, turns)`, called from both: the long fight first, then the push-back. The end boss pushes nothing back (reading 4) |
| P6 | *"Holds 100, with marks at 25, 50 and 75"* | New | `DECAY_MAX`, `DECAY_MARKS`; `decay_mark()` counts the marks passed (0–3) |
| P7 | *"every ordinary fight and elite carries one twist from the existing deck, with no reward"* | **Holds as a precedent**: `Run.arm_fixed_modifier` arms a modifier with no reward on Ruin's fixed nodes, at the map's step and the sim's walk | `Run.arm_decay_twist(node_type)` beside it at both sites; the encounter carries a flag, `decay_twist`, so the strip can say whose it is (the blocks' reader's M7: a flag, not a second id the load door would answer for) |
| P8 | *"Never two at once: a fight you bargained for keeps its own"* | **Decides the elite**: `roll_offer` always deals three modifiers and the offer screen has no decline, so an elite, and the mini-boss off Ruin, always fight a bargain (on Ruin the mini-boss fights its fixed modifier, IR §1a) | The twist arms only where no bargain is offered and nothing is pending; `DECAY_TWIST_NODES` holds the fight alone (the blocks' reader's L1: an elite in it could never arm). Reading 5 |
| P9 | *"Mild … up to medium … up to hard"* | **The deck**: `MODIFIERS`, 25 entries, severity 1 ×7, 2 ×7, 3 ×4, 4 ×3, 5 ×4; severity 5 is a bargain's alone; Ambushed (severity 4) carries `opening_burst` | Mark 1 draws severities 1–2 (14), mark 2 1–3 (18), mark 3 1–4 less Ambushed (20) — `DECAY_TWIST_BANDS`, reading 6 |
| P10 | *"An event's gold costs and the damage it deals grow by a quarter … Its good outcomes stay the same"* | **The verbs**: the harms are `gold` negative, `gold_pct` negative and `damage_pct`; a cost is also stated in the label and guarded by `requires.min_gold` | `Events.choice_now(run, choice)`: each harm × (1 + 0.25 × the marks passed), `min_gold` with it, the label's own figure rewritten — one door for the screen, its Escape and the bot. `max_hp_pct` and an item taken do not grow (reading 7) |
| P11 | *"Three existing events gain a choice that lowers it by 10 at a cost"* | **Holds**: no verb moves a run meter | A verb `decay`; the Withered Shrine (40 gold), the Blood Altar (every hero 15% health), the Cursed Idol (every hero 5% maximum health), each right before the walk-away (reading 9) |
| P12 | *"The merchant sells Ward the Road: lower it by 10 for 40 gold, once a visit"* | **The merchant sells items and runes only**; every listed price honours the discount | `Run.ward_the_road()`, the one door; refused at 0, short of gold, or warded at this run slot already (`decay_ward_slot`, saved — reading 10); a button on the Peddler's top band |
| P13 | *"Later zones start darker if you were slow earlier"* | Follows from P1 | No reset but `new_run` |
| P14 | (the save) | `SAVE_VERSION` 17; IB §0.2: *a bump is for a key an older build would write away* | **v18** (reading 12): `decay` and `decay_ward_slot`, read with defaults (a v17 save opens at 0, unwarded); the floor does not move |
| P15 | (the bot) | The bot takes the first open event choice and shops above a 40g reserve; a rule different is a defect, a policy a census row | Every choice read through `Events.choice_now` (a RULE, the screen's door); the ward and the Decay's choice a POLICY, DV43 (reading 13) |
| P16 | (where it shows) | The map's header holds the zone's name and the readout; its top right is clear. The strip's head reads *BARGAIN* or *IMPOSED* | A meter on the map's top right, its hover off the constants; the strip reads *THE DECAY* for the Decay's twist; the event screen says when the Decay grows its costs (reading 11) |
| P17 | (difficulty) | The rungs' bands and Ruin's fixed modifiers are the rung's | The Decay is the same on every rung (reading 14) |

## §1 — THE DECAY

**The clock** (`scripts/run_state.gd`, a block beside the fixed modifier's): The Decay holds 100, with marks at 25, 50 and 75; every step on the map adds 2, a won fight adds 1 more for every 10 turns it ran past 60, the mini-boss's fall takes off 5 and a zone boss's 10, Ward the Road takes off 10 for 40 gold, and past each mark an event's gold costs and harms grow by 25%. It is `Run.decay`, 0 at
`new_run`, held inside 0 and `DECAY_MAX` by its one writer, `add_decay`, and never reset between zones; `decay_mark()` counts
the marks passed.

**What raises it**: every step, through `advance`, the one mover the map, its debug walk and the sim's walk all call — a
merchant, a blacksmith or an event as much as a fight; and a won fight that ran long, 1 for every full 10 turns past 60, every
unit's turn counted (`battle._turns_taken`). **What lowers it**: the mini-boss's fall (5) and a zone boss's (10), through
`decay_after_victory`, the one door the battle's victory and the sim's both ask after `claim_reward` — its line, *THE DECAY: …*,
on the victory's spoils and the boss's screen; the end boss pushes nothing back (reading 4). Ward the Road at the Peddler, and
three events' new choices.

**The twist**: past a mark every ordinary fight carries one modifier from the bargain deck with no reward — `arm_decay_twist`,
asked after the encounter is set and after Ruin's fixed modifier, at the map's step and the sim's walk; never over a modifier
already pending, never where a bargain is offered. Its pool widens a mark at a time (severities 1–2, then up to 3, then up to 4;
never severity 5, never Ambushed). The battle's strip heads it **THE DECAY**, and its hover says it pays nothing.

**The events**: past a mark, every gold cost, every cut of the purse and every blow an event deals grows by a quarter a mark —
`Events.choice_now`, the choice as the Decay makes it, its label's figure, its gold requirement and its greyed reason the grown
ones; the event screen draws, applies and walks away through it, and says above the choices that the Decay presses on the road.
A good outcome stays the same. **The three new choices**, each right before the walk-away: *Tend the shrine* (40 gold, the
Withered Shrine), *Bleed into the soil* (every hero 15% of its maximum health as a blow, the Blood Altar) and *Smash it* (every hero 5% of its
maximum health, the Cursed Idol), each lowering the Decay by 10; the first two grow past a mark as every cost does.

**Ward the Road**: `Run.ward_the_road`, the one door — 40 gold less any discount, the Decay −10, once a visit (the run slot
recorded, so the button stays dark for the rest of the visit, and saved with the run; the shop saves only as it is left, so a
resumed visit comes back from before any ward bought in it, and the next zone's Peddler at the same column is a new visit — reading 10). A button
on the Peddler's top band, greyed with its reason at 0, short of gold, or warded.

**The meter**: on the map's top right, a bar with its three marks, its count out of 100, its tint changing at each mark (ochre past the first, darker past the second and third); its
hover states the rule, every figure read off a constant (`Run.decay_words`); the merchant node's hover names Ward the Road and
its price. A fight node's hover says nothing of a twist (reading 15).

**The save** is v18: `decay` and `decay_ward_slot`, read with defaults, the clock clamped; a v17 save opens at 0, unwarded.

**The bot** (`scripts/run_sim.gd`): it steps through `advance`, arms the twist beside the fixed modifier, books the victory through
`decay_after_victory`, reads every event choice through `Events.choice_now`, and — a POLICY, DV43 — wards once a visit when the
Decay stands at a mark and the purse clears its reserve after the price, and at an event past a mark takes an open choice that
lowers the Decay first. The run report prints a Decay line.

**The new gate**, `check_lc` (102 checks): §1 the figures off the constants and a new run at 0; §2 the step, the long
fight, the push-backs and the victory's doors; §3 the twist's pools, its predicate over every node and rung, the arm, and the
strip's head on a live board; §4 every event choice as the Decay makes it, the verb, the three choices, and the event screen
driven (a button and Escape each charge the grown figure once); §5 the ward's door and the Peddler's button, driven; §6 the map's
meter and its hover; §7 the save; §8 the bot's policy; §9 the one sentence in the state and the master document; §10 the player's
files, one check a file.

## §2 — THE SIM, A CODE TEST

The designer's word (KA): the sim tests the code and decides no figure; and (KR) balancing waits until the core systems are in.
`tools/sim_lc.sh` in LC's work folder, on `lanes/sk`, a clone of the candidate (build 3), the prediction written first
(`logs/sim.predict`):
- **A run sim** (3 runs, the default four, rung 1): 3 of 3 completed, every run to the end boss (depth 49), no script error. Its
  report's Decay line: **23.7 at a run's end (highest 24); twists armed 5.00 a run; wards 2.33 a run; event push-backs 0.67 a run;
  long-fight points 0.67 a run** — every term of the clock ran: the step, the long fight, the mini-boss's and the zone bosses'
  push-backs, the twist on ordinary fights past the first mark, the bot's ward at the Peddler and its event choice (DV43's policy).
  The end figure reproduces by hand: 49 steps at 2 is 98, less three mini-bosses at 5 and three zone bosses at 10 (the end boss
  none), less 2.33 wards and 0.67 event choices at 10, plus 0.67 long-fight points: 23.7.
- **A standalone sim** (20 fights, no road): no error, and no Decay line — nothing arms a twist off the map's road.
- **One line of the prediction missed**: it read the line's *highest* as the clock's peak in a run; it is the highest reading at
  a run's END, so 24 says nothing of the peak. The bot's run, with its wards, hovers about the first mark; the second and third
  marks' pools are driven by `check_lc` §3, not by this sim.

No figure is read off these: a ward count describes the bot's policy, not the ward's worth.

## §3 — WHAT ELSE MOVED

- **Gates repaired to intent** (the gate census, `report/briefs/census_reply.md`, read at source before the repairs): `check_is`
  §2 sorts the save's two new keys; `check_parse`'s row 287 → 288 and `check_de`'s battery line and row take `check_lc`; the
  stamp gates (`check_it` §5, `check_iv` §6) read the state's own restamp. Each carries its reason beside it, and `check_is` has a
  HEAD arm (§4).
- **The bot's census** (`docs/reports/IU-bot-divergence.tsv`): DV43, a POLICY with its reason; DV28's events clause and its
  player's path, and DV31's merchant clause, mended where the bot's event and shop policy moved (the blocks' reader's H3).
- **The state** (`docs/state.md`): LC's RULINGS OWED at the queue's top, the core's row passing to it and LB's taking an ordinary
  row; FOUND AT LC; THE DECAY; the look-list's and TO WATCH IN PLAY's rows; the save's keys, the bot's divergences and the sim's
  figures population rows; THE BARGAIN DECK's GRADES's bands for the Decay's twist; KQ's note; v18 in LIVE COUNTS. **The room**:
  KS's, KU's, KV's, KW's and KX's RULINGS OWED, every reading in each taken, and THE CLASS MERGE, settled and ruled, archived whole
  (11,273 B) to `DoD-archive/state-archive.md` under *ARCHIVED AT LC*, the pointers that named them re-worded (SANCTITY's STEP,
  KZ's and KY's RULINGS OWED, TO WATCH IN PLAY's Marrowfire row), and THE CROSS-TARGET SUPERSESSIONS given LC's row.
- **`docs/master.html`**: §3d, the Decay, written new; the map's fight node, the events' verbs, the strip's three heads, the
  merchant's ward, the rung table's Wanderer row, the status row of the dormant Decay and the save's version — eleven edits, the
  stamp moved.
- **`CLAUDE.md`**: five edits, +1,047 B — the run save's version (v18) in the architecture line and the versions bullet (twice), the
  fixed encounters' and the Decay's marks named where the deck is drawn, and one bullet new in the deck's block (*THE DECAY's
  TWIST IS A FIXED MODIFIER's SHAPE, AND IT MEETS NOTHING*, 938 B: the twist draws as the fixed modifier draws, and LC's reading
  of its bands). No existing rule moved.
- **`docs/changelog.html`** and **`docs/design-notes.md`**: an entry each for the Decay (what changed; why a clock, why steps
  and long fights, why no reward, why costs grow, why push-backs cost). **`scripts/readout.gd`**: the fight line carries `decay`
  and `decay_twist`.
- **The glossary** (`data/glossary.json`): the merchant's, the node types' and the events' entries name the ward, the Decay's
  twist and its growth, every figure a token; no entry added.
- **`pin-manifest.json`**: rebuilt by the tree's own tool, 2,575 → 2,581 pins.

## §4 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step with its time (`PROGRESS.md`
in LC's work folder and the files' own times; where they part, both are given) — the steps that ran beside one another or more than
once (the readers, the chain, the controls, the sim, the literal sweeps, the pre-runs) are dated, not ordered. **The floor ran in
its order this time**: the gate census's reply (10:02:16; `PROGRESS.md` 10:02:40) and the blocks' reader's (09:55:45) both came before the first lane edit
(10:07:08), and the fresh reader before recon 1.
- **The design pass**, in conversation after LB landed: LB's closing question *"Start the next system?"* answered *"Yes, next
  system"*; three systems put, The Spreading Decay taken, eight more answers, each the recommended option. `RECORD_LC.md`
  (09:26:32; `PROGRESS.md` 09:26:40) holds every answer verbatim with its question.
- **The push check**: `origin/class-merge` at `0962e7b`, local HEAD, no tracked change, at 09:26:05 (`push_open.txt`); and again
  before the landing: `origin/class-merge` at `0962e7b` after a fetch, `git ls-remote` the same, local HEAD the same on `class-merge`, no tracked change, at 14:17:55 (`push_close.txt`).
- **The readings at the open** (09:26:15): the player's 90 files by md5; 624 user-data folders; the boot time. The player's folder
  is read only for those md5s and that count: nothing written or launched there.
- **The routing of record before any edit** (`docs/reports/LC-routing.md`): the subjects (`report/subjects.md`), `route.py` on
  HEAD's state, the cut (`route/route_cut.md`: 23 matched index entries, 71 blocks, 259,621 B), 09:34:51–54.
- **The premises at source** (`report/premises.md`, P1–P17, 09:33:50) and the plan (`report/plan.md`, eleven items, 09:34:12).
- **The gate census** (an agent, launched about 09:36; `report/briefs/census_reply.md`, 10:02:16; `PROGRESS.md` 10:02:40, saved on arrival): **WILL RED 4**
  (`check_is` §2's save keys, `check_de` §2's new row, `check_it` §5's and `check_iv` §6's stamps), MAY RED 27, the new gate's
  hazards 13 — each WILL RED item read at source before its repair; its M1 (`check_gp`'s seeded road) proved below.
- **The blocks' reader** (launched about 09:36 on the cut, the plan, the premises and the subjects; its reply 09:55:45, saved on
  arrival): **4 HIGH, 14 MEDIUM, 12 LOW**, each tested at source; folded 10:03–10:06 into the edit scripts before the first build —
  H1 (the Wanderer rung's blurb), H2 (*v17* swept by hand: `CLAUDE.md` 3, master 1, state 3), H3 (DV28's and DV31's clauses, DV43
  written), H4 (the merchant's hover, the glossary, the shop's header) and the MEDIUMs and LOWs; M13 tested FALSE at source and
  left. Its *past step 13* (M1, M2, M10) was itself an error, found by the two readers after it (below).
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_lc.py`, `docs_lc.py`, `gates_lc.py`, `state_lc.py`,
  `fill_lc.py`, `where_lc.md`, `rulings_lc.md`, `next_lc.md`, `found_lc.md`, `decay_lc.md`; `check_lc.src` converted to
  `check_lc.gd`; the routing's `tools/routing_lc.py`; each kept as it stood before a fold — `.pre-blk`, `.pre-gp`, `.pre-ctl`, `.pre-ntr`,
  `.pre-cr`), every anchor asserted once, the tree built fresh from a clean clone each time (`tools/build_lc.sh`; builds 4, 6 and 7 each
  with its prediction first, `logs/build4.predict`, `build6.predict` and `build7.predict`; builds 1, 2, 3 and 5 with none): 10:07:08 (build 1), 10:16:59 (build 2, `check_lc`'s row), 10:39:15 (build 3, `check_gp`'s row re-recorded),
  10:43:00 (build 4, `check_lc` §3 strengthened), 10:51:02 (build 5, the new text's reader's fold), 10:54:30 (build 6, the
  close-read's fold and the routing's last sections), 11:24:00 (build 7, the fresh reader's fold; its prediction **MISSED two lines**, both its own figures: *the 15th step at the earliest* stands twice, in FOUND AT LC and reading 14, not once, and the state reads 530,144 B, not about 530,0xx).
- **A new gate**: `check_lc`, 102 checks in ten sections; `run_battery.sh` and `baselines.json` (its row; `check_parse` 287 → 288)
  carry it. Its standalone runs, each prediction first: the first (build 1, `logs/PREDICT_standalone1.md`) **MISSED two lines** — a parse
  failure (an untyped `want` in `check_lc.gd`), mended at source, and 102 checks where it expected 150–250; then 102 / 0 at
  10:07:58, 10:17:23, 10:43:15 and 10:54:52 (the logs' times); the second (build 2, `logs/PREDICT_standalone2.md`) **MISSED** `check_de` 865 / 0: it read
  18 / 1, as it reads a battery's log folder, so it runs after recon 1. **A gate repaired**: `check_is` §2's `SAVE_KEYS` (the two keys, the const only — its
  ok() messages are needles). **A row re-recorded**: `check_gp` 465 → 439, with its reason in the row (below).
- **`check_gp` and `check_gj`, PROVED THE DICE** — the census's M1: at the road's fifteenth step the Decay first stands at its first mark,
  so an ordinary fight past it carries the Decay's twist, and the twist's pick spends a die, so a seeded road re-rolls. `check_gp` alone on build 2: **439 / 0**, 201 s
  (10:30:39–10:34:00; `logs/PREDICT_gp.md` first: moved, direction unknown). The stub probe on a clone with `arm_decay_twist`
  arming nothing (`tools/stub_twist.py`): `check_gp` **465 / 0** (10:37:44) and `check_gj` 70 / 1, *"+166 gold and the purse moved
  186"* (10:38:36) — so the twist's die alone moves both, and `check_gj`'s carried red is the same red (its gap 20, unchanged in
  kind; on LC's tree *"+175 … 195"*). This gate's code LC did not open.
- **The literal sweep** (`tools/litsweep.py`): HEAD → build 1 (`logs/litsweep_b1.tsv`, 10:13:56, 23 files): 32,331 literals —
  MOVED 1,757, GAINED 980 (708 in `check_lc.gd`), **LOST 22**: 21 the archived blocks' literals (15 GAINED in the archive, 6 MOVED there)
  and one KU's index-row trigger (`SEIZE_STUN_TURNS`, read by `check_ku` off the source), none pinned on the state; the GAINED outside `check_lc` read at their gates. HEAD → build 6 (`logs/litsweep_b6.tsv`, 11:00:26, 24 files): MOVED 1,847, GAINED 1,267, **the same 22 LOST**; the rows new beside build 1's read — 280 in `LC-routing.md` (new to the sweep), 79 in `baselines.json` (the two new notes), the folds' few — none an absence needle on a file its holder reads. And build 6 → 7 (`logs/litsweep_b7.tsv`, 11:25:14, the four files the fold moved: `map_screen.gd`, the state, `baselines.json` and `LC-routing.md`): MOVED 18, GAINED 0, LOST 0 — common words, whose holders read other files.
- **The pre-run of the scout** (`tools/subset_lc.sh`, 51 targets on three clones, 10:18:06–10:29:43; `logs/PREDICT_subset1.md`
  first): every target as predicted — `check_gj` 70 / 1 (the carried red, moved by the dice), `check_iu` 169 / 1 (*§8: the routing
  record is not in the tree*, written at the close), every other 0 failures. **One line MISSED, a tool fault**: `check_map_screen`
  errored, *"Identifier not found: Run"* — the subset ran a SCENE target as a script; as a scene on its clone (10:30:14), *OK*.
  A second pre-run on build 6 (`logs/sub2/`, 68 targets on three clones, 11:01:36–11:11:51; `logs/PREDICT_subset2.md` first, after the build-6 sweep): **every line held** — 67 counts each inside its row (`check_flow` prints none, 0 failures), no script error, and the carried red word for word: `check_gj` 70 / 1, *"the card says +175 gold and the purse moved 195"*; `check_iu` 185 / 0 with the routing in the tree.
- **The controls** (`tools/ctl_lc.py`, each arm on its own clone, its FAIL lines read against the words it names; each pass's
  prediction first): L1–L25 on `check_lc`, H1 (HEAD's `check_is` against LC's code) and H2 (HEAD's bot census, no DV43, against
  `check_lc`). Pass 1 on build 3 (10:41:29): **25 of 27 bit**; **L9 did not** — inert, the arm's fault: an elite always offers its
  bargain, so widening the twist's node list alone changes nothing (re-aimed: the list widened and the bargain's exclusion dropped);
  **L12 bit on another check** — its want's check compared a different id, so the message claimed more than it tested (`check_lc`
  §3 strengthened: the same pending modifier with no flag is not the twist; count unchanged). Pass 2 on build 4 (10:45:19): **27 of
  27 bit**. Pass 3 on build 6, after `check_lc`'s last edit (launched 10:58, done 11:00:06; `logs/PREDICT_ctl3.md` first): **27 of 27 bit**, 0 throws.
- **The sim, a code test** (`tools/sim_lc.sh`, launched 10:39:29 — `PROGRESS.md` 10:39:33 — done 10:40:05; `logs/sim.predict` first): §2's arms, no script
  error in any. **One prediction line MISSED**: *the highest at least 26* — the sim's *highest* is a reading at a run's end, not the
  peak; the end figure reproduces by hand.
- **The new text's reader** (on `lanes/read1`, build 2 frozen at 10:26:47, launched 10:31:33; its reply 10:46–10:47, saved on
  arrival): **1 HIGH, 4 MEDIUM, 10 LOW**, each tested at source and holding — H1 *the 13th step* (a run's first twist comes from
  about the 15th: the mini-boss's fall takes 5 off at the 8th) at three sites of the state and in LC's own `check_gp` note; M1 the
  event screen's and the meter's *harm* (a maximum-health loss and an item taken do not grow) → *damage*, `check_lc`'s pin with it;
  M2 master §8's ward button; M3 master §3d's Ruin mini-boss; M4 the WHERE's *KX's*; L1–L8 and L10 taken; L9 (DV31's citation,
  headed before LC) left as the head's. Folded by `edits/fold_ntr.py`, dry-run first.
- **The close-read** (on `lanes/read1`, launched 10:31:33; its reply 10:53:21, saved on arrival): **1 HIGH, 0 MEDIUM, 6 LOW**,
  with an archive census for LD — its H1 the new text's reader's, already folded; L1, L2 and L6 already folded; L3 (KY's item 5's
  pointer), L4 (THE CROSS-TARGET SUPERSESSIONS's LC row) and L5 (*the bot's divergences*'s lives) tested at source and folded
  (`edits/fold_cr.py`). Its ROUTING paragraph is the routing record's last three sections.
- **The positional reads**: the chain on build 2 (`route/pos1/`, 10:27:54): 489 reads, 317 for the readers; readers A (167 rows:
  STANDS 94, LINE-SHIFT 53, IN-PLACE 20) and B (150: STANDS 48, LINE-SHIFT 64, IN-PLACE 38), **0 OFF-SUBJECT, 0 UNPORTED** (their
  tables 10:46, saved on arrival). The delta build 2 → 6 (`route/pos6/`, 10:57:19): 400 stand, 15 by window, 74 read — 70 cleared
  mechanically, 4 settled by hand (`check_hl` §6 and `check_ho` §5d runtime drives; `test_batch_bm` §5's and §9's finds:
  `run_state.gd` moved only in two comment lines and one string); the delta build 6 → 7 (`route/pos7/`, 11:24:36): 466 stand, 1 by window, 22 read — all 22 cleared mechanically.
- **The fresh reader** (on `lanes/read2`, build 6 frozen at 11:02:24, and the report assembled with its pending steps marked; briefed 11:02:45, `report/briefs/fresh.run.md`; its reply 11:22:47, saved on arrival): **1 HIGH, 6 MEDIUM, 5 LOW**, each tested at source and holding — H1 *the 15th step at the latest*: 15 is the earliest a twist can arm (with no long fight, and only if that step is a fight), and a zone boss's 10 at the 16th takes the clock back under the mark, so FOUND AT LC, reading 14, `check_gp`'s note, §4 and the look-list (whose *next fight* after fifteen steps was the zone boss, which takes no twist) were each mended; M1 P1's dormant status; M2 §1's ward (reading 10's reason); M3 P8's Ruin mini-boss; M4 §3's three files; M5 `CLAUDE.md`'s new bullet; M6 the prediction record (builds 1, 2, 3 and 5 had none; the first standalone run's two missed lines; `check_de`'s miss in the second); L1–L5 taken, with the meter's comment in `map_screen.gd` (*darkens* → *a new tint*). Folded by `edits/fold_fresh.py`, dry-run first (`.pre-fresh` kept); the tree rebuilt as build 7 before recon 1. Build 7's standalone runs (`logs/b7_gates.predict` first, 11:24:14): `check_parse` 288 / 0 and `check_lc` 102 / 0.
- **Recon 1** (the whole battery as reconnaissance, on `lanes/r1`, a clone of build 7 named *Dawn of Decay IA probe6*, nothing Godot beside it; `logs/PREDICT_R1.md` first, 11:25:54; launched 11:25:59, done 12:50:29; `logs/r1.out`, `logs/r1out/`): **every line held** — `check_de` 865 / 0 over 211 rows; no script error and no parse error in any log; the carried reds word for word, `check_gj` 70 / 1 (*"§4: the card says +175 gold and the purse moved 195"*) and `check_cm_live` 13 / 5 in its band; `check_lc` 102, `check_parse` 288, `check_is` 96, `check_gp` 439 (202 s of its 480), `check_iu` 185; the run-sim gates `check_ip` 48, `check_iv` 119 and `check_iy` 133; the harness 22 / 382 / 8; `check_jt` 4, with LB's report the newest.
- **The run of record** (the acceptance, on `lanes/b1` itself, named *Dawn of Decay IA final*: build 7 frozen at 12:52:06, `lanes/b1.md5`, 1,192 files, the same as the landing's dry run's; `logs/PREDICT_RUN.md` first, 12:52:26; launched 12:52:31, done 14:17:03; `logs/run.out`, `logs/runout/`, nothing Godot beside it): **every line held** — `check_de` 865 / 0 over 211 rows; no script error and no parse error in any log; the carried reds word for word, `check_gj` 70 / 1 and `check_cm_live` 13 / 5; every count recon 1's but two that moved inside their bands (`test_batch_an` 6,018, `test_batch_bk` 130); `check_gp` 439 in 203 s; the harness 22 / 382 / 8. **The read-back** (`tools/readback_lc.sh`, 14:17:20, `logs/readback.out`): the tree 1,192 files, 0 differing from its freeze; the player's 90 files by md5, 0 differing; the user-data folders 624 → 624; the boot the same. **The listing** (`tools/listing_lc.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen tree with this report in, the copy that lands; the prediction `logs/lst.pred` first; `logs/lst`, `logs/lst.out`): LB's twenty-two with `check_lc` added, each green at its run-of-record count; `check_jt` lists 213 reports, CW to LC, the newest ending on its closing block. Its one hazard was pre-checked first: `check_jr` §2's line-number patterns, run over this report, found one citation in §4, mended before the run.

## FOUND AT LC

- **NO SIM FIGURE ON RECORD MET THE DECAY, AND NONE CAN BE REPLAYED ON LC's TREE**: every recorded figure — the instrument lines
  *"no modifier laid and no crest worn"*, the grade line's paired arms, THE BASELINE IS AN ARM — was taken on a road with no
  clock, no twist on an ordinary fight and no grown event, and none was re-taken; the sim tests the code (`docs/reports/LC.md`
  §2). Since LC every whole-run sim can meet a twist on an ordinary fight from the 15th step at the earliest (the mini-boss's fall takes 5 off at the 8th, and a zone boss's 10 at the 16th takes it back under the mark until the 20th), sooner after a long fight, and a bot that wards and takes the
  events' choices by its policy (DV43), and no switch holds the Decay at 0 in a sim: a paired arm parts as soon as one arm's
  long fight moves its clock. A balance read that wants the old road builds that switch first.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); FIFTEEN OF LC's OWN READINGS, TAKEN

**None blocks anything** (`CLAUDE.md`'s *DO NOT ASK*): each reading is built, recorded in `docs/state.md`'s LC's RULINGS OWED with
the same numbers, and the designer's to reverse. **No figure of the game was chosen**: every one is the designer's; the three new
choices' costs are ones the game already charges (reading 9).

2. **A FULL TEN TURNS PAYS THE LONG FIGHT's 1**: `floor((turns - 60) / 10)`, every unit's turn counted, read at a victory (a lost
   fight ends the run). **Else**: a part of ten pays too.
3. **EVERY STEP COUNTS**, a merchant, a blacksmith or an event as much as a fight: `Run.advance` adds it, the one mover.
   **Else**: fight steps only.
4. **THE END BOSS PUSHES NOTHING BACK**: it is not a zone boss, and the run ends there. **Else**: 10, as a zone boss.
5. **AN ELITE KEEPS ITS BARGAIN, AND THE TWIST LANDS ON ORDINARY FIGHTS**: the offer has no decline, so an elite always fights
   its bargain's modifier, and the twist arms only where `offers_bargain` is false and nothing is pending (IR §1a's shape: the
   meeting removed, not arbitrated). **Else**: an elite's twist in place of its bargain, or an offer with a decline.
6. **MILD, MEDIUM AND HARD ARE SEVERITIES 1–2, UP TO 3 AND UP TO 4**, never severity 5 and never a burst opener: a twist with
   no reward is the fixed modifier's shape (IN §1, JC §0.6). **Else**: severity 5 past the third mark.
7. **A HARM IS A GOLD COST, A CUT OF THE PURSE OR A BLOW** (`gold` and `gold_pct` below zero, `damage_pct`); a loss of maximum
   health and an item taken are kept as they are, and a gold requirement grows with the cost it guards; gold rounds to the
   nearest coin. **Else**: maximum health too.
8. **THE CHOICE SHOWS THE GROWN FIGURE**: its label's figure rewritten, the event's screen saying the Decay presses on it.
   **Else**: the authored label and a note.
9. **THE THREE CHOICES' COSTS ARE ONES THE GAME ALREADY CHARGES, AND THEY GROW AS EVERY EVENT's DO**: the Withered Shrine 40
   gold (the ward's price), the Blood Altar every hero 15% of its maximum health as a blow (its own price), the Cursed Idol every hero 5% of its
   maximum health (Wormrot's); each before the walk-away. Past a mark the Shrine's and the Altar's grow (50 gold at the first
   mark, so the Shrine's parts from the ward's), and the bot takes them only there. A push-back below 10 at a lower Decay
   (clamped at 0); never greyed for the clock, which stands at 2 or more at any event (the step adds it first). **Else**: other
   costs, or a choice that lowers the Decay exempt from the growth.
10. **WARD THE ROAD IS ONCE A VISIT, BY THE NODE**: `decay_ward_slot` holds the run slot (1 to 49, so the next zone's Peddler
    is a new visit) and is saved with the run (the shop saves only as it is left, so a resumed visit comes back from before any ward bought in it); the discount applies, as on
    every listed price; greyed at a Decay of 0. **Else**: once a zone, or full price.
11. **THE METER STANDS ON THE MAP's TOP RIGHT**, and the battle's strip heads a twist the Decay laid *THE DECAY*. **Else**:
    beside the gold, or the strip's *IMPOSED*.
12. **THE RUN SAVE IS v18**: a v17 build would write the clock away (IB §0.2); a v17 save loads at 0, unwarded. **Else**: no
    bump.
13. **THE BOT MEETS THE DECAY THROUGH THE PLAYER's DOORS**, every event choice read through `Events.choice_now` (no divergence:
    the player's price), and by a POLICY (DV43) wards once at a merchant and takes an event's choice that lowers it when the
    Decay stands at a mark. **Else**: another policy.
14. **THE DECAY IS THE SAME ON EVERY RUNG**: a Ruin boss keeps its fixed modifier and takes no twist, and a Wanderer run meets
    twists like any other, from its 15th step at the earliest (sooner after a long fight; the mini-boss's fall takes 5 off at the 8th, a zone boss's 10 at the 16th). Wanderer's tooltip said *"The Decay is thin here. No twist."*; it says *"The rung lays
    no twist of its own."* now. It bears on KQ's parked question 1 (the Wanderer rung against its 70%): the Decay moves the
    figure that question stands on. **Else**: a rung's own rate, Wanderer's thinner.
15. **THE FIGHT NODE's HOVER DOES NOT PREDICT A TWIST**: the clock moves between a hover and the step (the step itself, a ward,
    a boss, a long fight), so a node would promise what its step may not lay; the meter's hover states the rule. **Else**: a
    line on the next step's fight nodes, read at the step's figure.
16. **THE CLOCK KEEPS ITS NAME BESIDE A DORMANT STATUS CALLED DECAY** (retired at GG, kept, applied by nothing): the status's
    row in `docs/master.html` says it is not the clock, and the clock takes no glossary entry of its own (the Peddler's, the
    map's and the events' entries name it). **Else**: the status renamed.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** LC added `check_lc`; nothing it runs has passed ten batches. **What found LC's findings, by step**: the premises at source (P1–P17, every round-3 figure a door); the gate census (WILL RED 4, each repaired before its run, and its M1 — `check_gp`'s seeded road — proved by a stub probe); the blocks' reader (4 HIGH, 14 MEDIUM, 12 LOW, taken before the first build, one tested false); the first parse (an untyped `want` in `check_lc`); the standalone runs (the first MISSED two lines, a parse failure and a count; the second MISSED `check_de`, which reads a battery's log folder); the first subset pre-run (the routing record not yet in the tree; a SCENE target run as a script, a tool fault); the controls (L9 inert, L12 on another check: `check_lc` §3 strengthened); the sim (a prediction line MISSED: its *highest* is an end reading); the new text's reader (its H1, *the 13th step*, at three sites and in LC's own `check_gp` note; M1–M4); the close-read (H1 the same; L3–L5 new); the positional reads (nothing off its subject); the fresh reader (its H1, *the 15th step at the latest*, which is the earliest, the zone boss's 10 taking the clock back under the mark; M1–M6, M6 the prediction record); build 7's prediction (two of its own figures MISSED); recon 1 and the run of record (nothing: every line of each held).

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LC ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): game code, a new gate, every step (§4) — the gate census and the blocks' reader both answered
   before the first lane edit.
2. **What was decided, and what is out of scope** — the Decay, one clock for the whole run, built as the designer's nine answers
   on the designer's *Yes, next system*. **Out of scope at LC**: every figure, which stays the designer's and provisional; a
   twist on an elite or the mini-boss (they keep what they were dealt); THE LADDER, which stays ruled C or C+D, unbuilt. **Still open,
   the designer's**: KJ's RULINGS OWED items 1–8; the readings KK to LC; KI's item 1; the look-list rows left NOT YET. **Parked by
   the deferral**: KQ's three questions, KP's two (FOUND AT KP), the Edict's wait, GU's two prices, and the balance items KR's
   RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_LC.md`); the design pass's questions and their
   options; every fact about the code as a file and a function (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of LC's own stands open; its fifteen readings are taken and stay the
   designer's to confirm (NEEDS A RULING). **The next core system is the designer's**: THE LADDER's C (or C+D) stands ruled
   elsewhere, and two systems the design pass put stand unpicked (Hero team-ups, Front and back line).
5. **The room comes first at LD** — the state closes 2.28 KiB under its 520 KiB. LC's close-read lists four whole blocks LD can move byte for byte, none held by a gate, a census row or a pin, and none carrying a line-number citation: **KY's and KZ's RULINGS OWED** (High: each built and every reading taken; 6,588 B off the state with their pointers' mends), **LA's** (Medium: built, but its readings' reasoning stands only in `docs/reports/LA.md`; 3,991 B) and **KT's** (Low: its item 2, the Edict's parked wait, stands nowhere else, so it is carried to KR's item 0 first; 2,379 B). The High pair alone leaves about 8.7 KiB; all four about 14.9 KiB. The census, with each block's mends and the archive's heading form, is `report/close_read.md` in LC's work folder (*THE ROOM*).
