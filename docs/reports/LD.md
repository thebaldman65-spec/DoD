# Batch LD — Lasting Wounds

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after LC landed (`45a320d`), its closing question was *"Start the next
system?"*, and the designer answered *"Yes, next system"*. The design pass put three systems (Front and back line, Hero team-ups,
Bounties). The designer asked *"what else is on our list"*, then *"how would the front and back line work"*, and on the answer said
*"i dont like this system"*; the pass put four again, two of them new (Bounties, Lasting wounds, Hero team-ups, THE LADDER) and the designer took
**Lasting wounds**: *"A hero who falls in a fight comes back carrying a wound (a small lasting weakness) until it's treated at
the merchant, at an event, or by beating a boss."* Four more answers followed, each the recommended option: **Still down at the
end** (*"Only a hero still down when the fight is won takes a wound. Raising a fallen hero during the fight … saves them from
it"*); **One of a few, at random** (*"less maximum health, less damage, slower turns, or less Mana/Rage/Focus to start a
fight"*); **Up to three** (*"A fourth fall adds nothing more (the hero still gets back up as today)"*); and **Merchant, events and
bosses** (*"The Peddler sells a treatment that removes one wound, a few existing events gain a choice that treats one, and
beating a zone boss treats one wound on every hero"*) — `RECORD_LD.md` in LD's work folder, verbatim, with each question as put.
**No third round was put**: `CLAUDE.md`'s *DO NOT ASK*, and balance parked by the designer's word at KR (*"dont worry about
balancing ,we need to get all the core systems in before we do any balancing"*). So the four figures and the four names are the
batch's, provisional, each laid before the designer with its options (NEEDS A RULING). LD declares **Lane A**: game code, a new
gate.

**THE VERDICT: DONE — LASTING WOUNDS, THE DESIGNER's PICK, BUILT: A HERO STILL DOWN WHEN A FIGHT IS WON TAKES ONE OF FOUR WOUNDS AT RANDOM — A DEEP GASH, A BROKEN HAND, A LAME LEG OR A CONCUSSION, EACH CUTTING ONE FIGURE (MAXIMUM HEALTH, ATTACK, SPEED, OR THE HERO's OWN MANA OR RAGE BAR) UNTIL IT IS TREATED; THREE AT MOST, A HERO RAISED INSIDE THE FIGHT TAKING NONE AND THE END BOSS DRAWING NONE. THE PEDDLER SELLS TREAT A WOUND, THREE EVENTS GAIN A CHOICE THAT TREATS ONE, AND A ZONE BOSS's FALL TREATS EVERY HERO's OLDEST — WITH A CHIP A KIND IN A FIGHT, A MARK ON THE MAP CARD, A LINE ON THE VICTORY AND THE BOSS CARD, THE SAVE STILL v18 AND THE BOT MEETING THEM THROUGH THE PLAYER's DOORS. JD §0.1's *THE FALL DOES NOT LAST* IS OVERTURNED IN PART AND ITS BLOCK EXTENDED, NOT DELETED; JD's THREE REASONS AND JE §0.1 GO BEFORE THE DESIGNER (ITEM 2).** **THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 869 / 0 OVER ITS 212 RECORDED TARGETS, EVERY LINE OF ITS PREDICTION AND OF THE READ-BACK's HELD, AND EVERY STEP OF LANE A's FLOOR RUN — THREE OUT OF THEIR ORDER, SAID FIRST (§4).** Balance waits, the designer's word: every figure and name is the batch's, provisional, laid before the designer with its options. **No question is put; five items stand for the designer's ruling and nine readings for the designer to confirm.**
- **Lasting wounds, built** (§1): a hero still down when a fight is won takes one of four wounds at random, each cutting one
  figure until it is treated; three at most; the Peddler's Treat a Wound and three events' new choices treat one, and every zone
  boss's fall one on every hero; a chip a kind in a fight, a mark on the map card, a line on the victory and the boss card; the bot meeting it
  through the player's doors. The save stays v18.
- **A standing rule overturned in part, said plainly**: JD §0.1's *the fall does not last* (`CLAUDE.md`, the fall's block) is
  extended, not deleted — the floor, the heal and the end boss at full health stand; what lasts is the wound. JD's three reasons and JE
  §0.1's *a fall must cost the same thing every time* were not in the questions put, so they go before the designer (item 2).
- **The sim tests the code** (§2): a run sim of three runs to the end boss and no script error read every wound figure 0.00 — true and empty, since no hero was down at a won fight's end (heroes fell — 0.50 and 3.00 deaths a fight at two third-zone tiers — but only a companion's fall or a hero's raised before the end, which the draw does not see) — so two harder arms were run where heroes fell: wounds were drawn (1.00 and 3.00 a run), treated at the Peddler and by a zone boss, and carried, the counts agreeing with what the heroes held; a standalone sim prints no wounds line.
- **The room**: LD wrote 11,619 B to `docs/state.md` and archived four whole blocks, 12,127 B (§3); the state closes at
  529,636 B, 2.78 KiB under its ceiling — under the 6 KiB margin again, so the next batch archives first (PROJECTED
  FOR LE).
- **What it does not do**: no figure is the designer's and no sim figure on record was re-taken (FOUND AT LD); a companion takes
  no wound (reading 13); the end boss draws none (reading 10); an event's maximum-health choice still lasts one fight, found and
  not fixed (FOUND AT LD).

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`45a320d`) before any edit (`report/premises.md`, P1–P18, in LD's work folder). Where a reader's finding moved what
was taken, the row says so.

| | The record said | At source | Taken |
|---|---|---|---|
| P1 | *"Today a fallen hero simply returns at 20% health after a won fight"* | **Holds**: `BattleUnit.sync_victory_state` returns every hero at `RETURN_FLOOR_PCT` of the saved maximum | The return untouched; the wound drawn after it |
| P2 | *"a hero still down when a fight is won … misses the after-fight heal"* | **Holds**: the same sync writes `FELL_LAST_FIGHT` on the member when `dead`; `Run.clearing_heal` gives such a hero the relics' add, not the base | A member carrying `FELL_LAST_FIGHT` after the sync is the hero *still down at the end* |
| P3 | *"Raising a fallen hero during the fight (Revive Potion, Resurrection, Rite of Return) saves them from it"* | **Holds, one item corrected** (the blocks' reader's H5): the Revive Potion, Resurrection and the heroes' Rise Again (Resolve, LB) raise a body inside the fight; **Rite of Return raises nobody** — it stops the blow that would fell its bearer | Nothing to build: the sync's `dead` is the test. The words name Rise Again among the raises and Rite of Return as *kept from falling* |
| P4 | *"Matches how the game already marks 'fell last fight'"* | **Holds**: `FELL_LAST_FIGHT`'s readers are the heal, its note, `restore_party` (which erases it) and two event doors | One door, `Run.wound_the_fallen()`, after the sync at both victory sites (`battle._check_end`, `RunSim.on_battle_end`) and before the heal |
| P5 | *"less maximum health, less damage, slower turns"* | **Holds as three fields of the spawn's config**: `max_hp`, `attack` (with the growth and the events' shift) and `speed`; every delay divides by `effective_speed()` | The cut on the config, after the growth and the shift, before the unit is made (`Run.apply_wounds`), in the run's branch only |
| P6 | *"or less Mana/Rage/Focus to start a fight"* | **FALSE for two of three**: Rage opens every fight at 0, so *less to start* costs a Warrior nothing; Focus is an engine's meter with no ceiling, which `CLAUDE.md` keeps out of a talent's reach | **Corrected** (*DO NOT ASK*'s *a premise that turns out false*): Concussion cuts the hero's own bar, `max_resource`; Focus untouched. Item 5 |
| P7 | *"Each shows as a chip on the hero in fights and on the map card"* | **Holds as two surfaces**: a display chip (`set_display_chip`, never the status door); the map card's badge row | A chip a kind carried (its count in the hover); a mark per wound on the badge row's right, badges too wide for the room left a size down. Tags `Gh`, `Bh`, `Lg`, `Cn`, free of every tag the game draws |
| P8 | *"A hero can carry up to three wounds. A fourth fall adds nothing more"* | New | `WOUND_LIMIT` 3; a fallen hero at the limit draws nothing; the return untouched |
| P9 | *"The Peddler sells a treatment that removes one wound"* | **Holds as a shape**: the Peddler already sells one service, LC's Ward the Road | `Run.treat_wound()`, the one door, `WOUND_TREAT_PRICE` 50 less the discount; `treat_refusal()` says why not; the button on the top band's left. **As often as the gold allows** — the batch's choice (reading 8). *Corrected after the blocks' reader's H3: a once-a-visit mark need not move the save* |
| P10 | *"a few existing events gain a choice that treats one"* | **Holds as a door**: the events' verbs and their `requires` | A verb `treat_wound` {target} and a condition `wounded` (a target selector); the Old Spring, the Cairn of the Fallen (target `fell`) and the Deserter's Stash (reading 9) |
| P11 | *"beating a zone boss treats one wound on every hero"* | **Holds as one door**: `Run.note_zone_boss_cleared()`, called once a zone boss by the game and the sim; `leave_zone_boss` runs again on a resume, so it is not the door | `note_zone_boss_cleared` treats each hero's oldest; the boss card says so (reading 10) |
| P12 | which wound a treatment takes | Not said | The oldest wound, always: the Peddler and the events from the hero carrying the most, the first in the line-up on a tie; a zone boss from every hero (reading 7) |
| P13 | the save | **Holds**: `save_run` writes the line-up whole, so a member key rides without a version | `member["wounds"]`, kind ids, oldest first, guarded at the load; no version moves (reading 13) |
| P14 | the draw *"at random"* | **Holds as the global dice** | `WOUND_KINDS.pick_random()`, one die a fallen hero under the limit; a seeded road re-rolls past it (FOUND AT LD) |
| P15 | companions | **Holds**: the line-up holds the four heroes; a companion is a battle unit only | No wound for a companion (reading 13) |
| P16 | a found defect on the same surface | **The verb `max_hp_pct` writes the member's maximum, which no spawn reads** | FOUND AT LD, not fixed |
| P17 | the member's maximum between fights | **Holds as a reflection**: the member's `max_hp` and `max_mana` are written by the sync and read on the map | A wound gained or treated rescales the reflection at once (`Run._rescale_wounded`, reading 11) |
| P18 | the bot | **Holds as a door the bot already uses**: `RunSim._shop_visit` wards through LC's door above `GOLD_RESERVE` | The bot treats through `run.treat_wound()` above the reserve (DV44, a POLICY, reading 14) |

## §1 — LASTING WOUNDS

**The draw** (`scripts/run_state.gd`, a block of its own): A hero still down when a fight is won takes one lasting wound, drawn at random: Deep Gash (10% less maximum health), Broken Hand (10% less Attack), Lame Leg (10% less Speed) or Concussion (20% less maximum Mana or Rage); a hero carries at most 3, and the Peddler treats the oldest wound of the hero carrying the most for 50 gold. `Run.wound_the_fallen()` runs after the sync at
both victory sites, so a hero raised inside the fight, or kept from falling, is standing at the sync and takes none; it draws
through `add_wound`, the one writer, and returns what it drew for the victory card's line (*LASTING WOUNDS:*, then a line a hero — *… takes a Deep Gash (…)*, or
*… carries 3 already and takes no more* at the limit). None at the end boss: the run ends there.

**The cut**: `apply_wounds(cfg, member)` in `battle._spawn_units`' run branch, after the growth and the events' Attack shift: each
kind takes its share off the figure it weakens, one less the cut times the count (`wound_factor`) — a Deep Gash 10% of maximum
health, a Broken Hand 10% of Attack, a Lame Leg 10% of Speed, a Concussion 20% of the hero's own Mana or Rage bar. The hero sheet
reads the same cut (`hero_live_config`), so its wound cut is the fight's (where its other figures part, FOUND AT LD). A wound gained or treated moves the member's maximum
health and Mana bar on the map at once (reading 11).

**The treatments** each take the oldest wound, through one remover (`treat_one`): the Peddler and the events from the hero
carrying the most, the first in the line-up on a tie (`wound_to_treat`), and a zone boss from every hero. **The Peddler** sells *Treat a Wound*: `Run.treat_wound()`, the one
door, 50 gold less the discount every listed price honours, as often as the gold allows; a button on the top band's left naming
the wound before it is pressed, greyed with its reason while no hero carries one or the gold is short. **Three events** gain a
choice in place of what they give, greyed until a hero it reaches carries one: the Old Spring, the Cairn of the Fallen (its pool
the heroes the last fight left down) and the Deserter's Stash — the `Events` verb `treat_wound` and the condition `wounded`.
**A zone boss's fall** treats every hero's oldest wound at `note_zone_boss_cleared`, the door the game and the sim each call once a
zone boss, after the draw (reading 10); the boss card says what it treated.

**The marks**: in a fight a display chip a kind carried, tagged `Gh`, `Bh`, `Lg` or `Cn`, its hover the wound, its count and
*until treated*, drawn as a cost (`BattleUnit.PLATE_WOUND_IDS`, KF §1's red frame); on the map card a mark per wound on the
badge row's right, its hover naming each (`Run.wound_words`), badges too wide for the room left a size down (IH §6). The glossary holds
one entry new, *Lasting wounds*, every cut, the limit and the price a token (the kinds' count a word, beside the four it names), and the zone tiers' entry says a zone boss's fall treats one.

**The save** stays v18: `member["wounds"]` rides the line-up as `fell_last_fight` does, guarded at the load (a kind this build
lacks is dropped, the list held to the limit, an empty list erased); a save without it loads with none.

**The bot** (`scripts/run_sim.gd`): it draws at the sim's victory through the same door, and — a POLICY, DV44 — treats at the
Peddler before a potion while the purse clears its reserve after the price; at an event it takes the first open choice, so a
treatment, which stands after the gift, is never its pick. The run report prints a wounds line (taken, at the limit, treated by
each door, carried at a run's end).

**The new gate**, `check_ld` (119 checks): §1 the four kinds, their cuts, the limit and the price off the constants,
the chips' tags free of every status tag; §2 the draw driven — the fallen, evenly, the limit, the reflection, none at the end
boss — and both victories' doors at their lines; §3 the cut on a config and on two live boards, the chips drawn as costs, and the
hero sheet's figures; §4 the one rule, the Peddler's door and button driven, the event verb and condition and the three choices,
a zone boss's fall and its card; §5 the map card's mark, its hover and its room; §6 the save and its load guard; §7 the bot's
treatment (DV44); §8 the one sentence in the state and the master document; §9 the player's files, one check a file.

## §2 — THE SIM, A CODE TEST

The designer's word (KA): the sim tests the code and decides no figure; and (KR) balancing waits until the core systems are in.
`tools/sim_ld.sh` and `tools/sim_ld_stress.sh` in LD's work folder, on `lanes/sk`, a clone of the candidate (build 4), each
with its prediction (`logs/sim.predict` at 18:55:21, six seconds after the run sim launched; `logs/sim2.predict` 18:57:43, first):
- **A run sim** (3 runs, the default four, rung 1, the whole tree): 3 of 3 completed, every run to the end boss (depth 49), no
  script error. Its report's wounds line read **0.00 in every term — and that is true and says nothing**: the same report's draw read
  0.00, so no hero was down at a won fight's end and no draw or treatment ran. Heroes did fall: its deaths a fight read 0.50 at
  z3 t4 and 3.00 at z3 t9 (0.00 at every other tier), a column that counts a companion's fall and a hero's raised before the
  fight ended — falls the draw does not see. A clean zero from a
  path that never ran prints like a clean zero from a path that works, so the second sim was taken.
- **A standalone sim** (20 fights, no road): no error, and no wounds line — the report that prints it is the run report.
- **Two harder run arms** (4 runs each, all four wiped — a wipe is a lost fight, which draws nothing): **Ruin, no talents** — taken
  1.00 a run, treated 0.25 (the Peddler), carried at a run's end 0.75; **Warden, one tier** — taken 3.00 a run, treated 1.00 (the
  Peddler 0.50, the zone bosses 0.50), carried 2.00. No script error. Every door but the events ran: the draw at a won fight's
  end, the Peddler's Treat a Wound through the bot's policy (DV44), and a zone boss's fall. **The events' treatment read 0 in all
  three, by construction**: the bot takes the first open choice, and each treatment stands after an open gift (DV44); `check_ld`
  §4 drives all three choices. **At the limit read 0 in all three**: no hero carrying three fell again; `check_ld` §2 drives it.
- **The figures cross-check**: taken less treated equals carried in both arms (1.00 − 0.25 = 0.75; 3.00 − 1.00 = 2.00), and the
  carried figure is read off `Run.wounds_of` at a run's end, apart from the counters the doors feed.

No figure is read off these: a wound count describes the bot's falls and its policy, not a wound's worth.

## §3 — WHAT ELSE MOVED

- **Gates repaired to intent** (the gate census, `report/briefs/census_reply.md`, read at source before the repairs):
  `check_jd` §4a reads the Cairn's three choices, the walk-away last; `check_jd`'s and `check_je`'s fixtures seat the hero who
  falls at the wounds' limit (three Broken Hands), so no draw moves the floor they read; `check_is` §2 sorts the member key
  `wounds` and reads it off `Run.WOUNDS` (its source sweep sees only a write keyed by a literal, so the census's *WILL RED* there
  was false — §4); `test_batch_ce` counts the glossary's 125 entries; `check_parse`'s row 288 → 289; and `run_battery.sh`'s line and a new
  `baselines.json` row, both of which `check_de` reads, take `check_ld`. Each carries its reason beside it, and each has a HEAD arm (§4; `check_is`'s is the blind one).
- **The bot's census** (`docs/reports/IU-bot-divergence.tsv`): DV44, a POLICY with its reason; DV31's merchant clause mended
  where the bot's shop policy grew.
- **`scripts/unit.gd`**: `PLATE_WOUND_IDS`, so `status_cut` reads a wound's chip as a cost.
- **`scripts/relics.gd`**: one word of the hook vocabulary's comment — `shop_discount` is read at seven price functions, not five
  (LC's ward made six, LD's treatment seven; the new text reader's find).
- **The state** (`docs/state.md`): LD's RULINGS OWED at the queue's top, the core's row passing to it and LC's taking an ordinary
  row; FOUND AT LD; LASTING WOUNDS after THE DECAY; the look-list's and TO WATCH IN PLAY's rows; the save's keys, the bot's
  divergences and the sim's figures population rows; FOUND AT JI's chip census; KQ's note; the no-version line in LIVE COUNTS.
  **The room**: LA's, KZ's, KY's and KT's RULINGS OWED, every reading in each taken, archived whole (12,127 B) to
  `DoD-archive/state-archive.md` under *ARCHIVED AT LD*, KT's parked Edict wait carried into KR's item 0, the pointers that named
  them re-worded (THE WARBAND's SPENDS, FOUND AT KY, FOUND AT KT), and THE CROSS-TARGET SUPERSESSIONS given LD's row.
- **`docs/master.html`**: §3e, lasting wounds, written new; the fall's line, the Cairn's, the events' verbs and conditions, the
  zone bosses' restore, the map card's badge row and the Peddler's Treat a Wound — seven edits, the stamp moved.
- **`CLAUDE.md`**: four edits, +1,728 B — the save's no-version line (*Nor did LD*); the relic hooks' list of price
  functions, which now names LC's `decay_ward_price` and LD's `wound_treat_price` (the close-read's L4); one bullet new in the fall's block
  (*A FALL NOW LEAVES A LASTING WOUND*): what of JD §0.1 stands, what the pick overturned, and that JD's three reasons and JE §0.1 go
  before the designer (item 2); and the line under the block's blockquote, which now points at that bullet (the heading and the
  blockquote, each pinned, stand verbatim).
- **`docs/changelog.html`** and **`docs/design-notes.md`**: an entry each (what changed; why still down at the end, why at random,
  why a limit, why three doors back, why the oldest).
- **`data/events.json`**: three choices; **`data/glossary.json`**: one entry new (*Lasting wounds*) and a sentence in each of
  four (the fall's, the zone tiers', the node types' and the merchant's).
- **`pin-manifest.json`**: rebuilt by the tree's own tool, 2,581 → 2,584 pins.

## §4 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step with its time (`PROGRESS.md`
in LD's work folder and the files' own times, Pacific; where they part, both are given) — the steps that ran beside one another or
more than once (the readers, the controls, the sims, the literal sweeps, the pre-runs) are dated, not ordered. **Three steps ran out
of their order, said first**: the gate census's reply came in two parts — its partial file (W1–W3, M1–M10) was read and folded at
17:56:53, before the first lane edit (build 1, 18:08:21), and its whole reply (18:12:31) came after it; its W4 (`test_batch_ce`'s
glossary count) went into build 3. The blocks' reader's reply (17:58:28) was in and folded (18:03:23) before the first lane edit.
The run sim's prediction (`logs/sim.predict`, 18:55:21) was written six seconds after the sim launched (18:55:15), and the control
D17's (`logs/PREDICT_ctl_d17.md`, 18:24:27) after it ran (18:24:09–18:24:21); every other prediction stood before its launch.
- **The design pass**, in conversation after LC landed: LC's closing question *"Start the next system?"* answered *"Yes, next
  system"*; five systems put over two rounds (seven options), Lasting wounds taken, four more answers, each the recommended option.
  `RECORD_LD.md` (17:32:51; `PROGRESS.md` 17:34:05) holds every answer verbatim with its question, its times converted from the
  conversation's UTC to Pacific at 17:50:04 (the pre-edit copy kept).
- **The push check**: `origin/class-merge` at `45a320d`, local HEAD, no tracked change, at 17:31:37 (`push_open.txt`); and again
  before the landing: `origin/class-merge` at `45a320d`, local HEAD, no tracked change, at 22:46:47 (`push_close.txt`), after the read-back.
- **The readings at the open** (17:31:37): the player's 90 files by md5; 624 user-data folders; the boot time. The player's folder
  is read only for those md5s and that count: nothing written or launched there.
- **The routing of record before any edit** (`docs/reports/LD-routing.md`): the subjects (`report/subjects.md`), `route.py` on
  HEAD's state, the cut (`route/route_cut.md`: 29 matched index entries (26 rows, 3 populations) and the core's 15, 82 blocks, 289,916 B), 17:35:20–25.
- **The premises at source** (`report/premises.md`, P1–P18, 17:34:45 — P6 FALSE: Rage opens a fight at 0 and Focus is an engine
  meter, so Concussion cuts the bar; P16 a found defect, FOUND AT LD) and the plan (`report/plan.md`, ten items, 17:35:02).
- **The gate census** (an agent, launched 17:37:49; `report/briefs/census_reply.md`, its whole reply 18:12:31, saved on arrival):
  **WILL RED 4** — W1 `check_jd` §4a (the Cairn's choices, two → three, the walk-away last), W2 `check_jd`'s and `check_je`'s
  fixtures (their fallen Mage now draws a wound in every `_fought`: seated at three hands, so a Deep Gash cannot move the floor they
  read), W3 `check_is` §2 (the member key), W4 `test_batch_ce` (the glossary's count, 124 → 125) — each read at source before its
  repair; MAY RED 12, the new gate's hazards 13, docs gates 10, each checked at source. **W3 was false as the census put it**: the
  controls showed HEAD's `check_is` blind to the key (below).
- **The blocks' reader** (launched 17:37:49 on the cut, the plan, the premises and the subjects; its reply 17:58:28, saved on
  arrival): **5 HIGH, 10 MEDIUM, 9 LOW**, each tested at source and folded 18:03:23 — H1 (the fall block's new bullet: JE §0.1
  named, the end boss whole in health only), H2 (a wound chip drawn as a cost, `PLATE_WOUND_IDS`), H3 (a member key needs no
  version), H4 (the hero sheet's live config takes the cut), H5 (Rise Again and Rite of Return), M4 (the load guard, and its
  `check_ld` §6 arm), L5 (no draw at the end boss, and its `check_ld` §2 pair) and the rest into the state and this report; **M6
  tested FALSE at source** (the Awakening runs at class selection, before any fight: no wound can stand then) and left.
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_ld.py`, `docs_ld.py`, `gates_ld.py`, `state_ld.py`,
  `fill_ld.py`, `mend_ntr.py`, `mend_ntr2.py`, `mend_cr.py`, `mend_fr.py`, `where_ld.md`, `wounds_ld.md`, `rulings_ld.md`,
  `found_ld.md`, `next_ld.md`; `check_ld.src` converted to
  `check_ld.gd`; the routing's `tools/routing_ld.py`; each kept as it stood before a fold — `.pre-census`, `.pre-blk`, `.pre-plain`, `.pre-w4`, `.pre-h1`, `.pre-ntr`, `.pre-cr`,
  `.pre-fr`), every anchor
  asserted once, the tree built fresh from a clean clone each time (`tools/build_ld.sh`): 18:08:21 (build 1), 18:09:45 (build 2,
  `check_ld`'s row), 18:13:23 (build 3, the census's W4), 18:45:24 (build 4, the new text's reader's fold and `check_is` §2's
  repair), 19:23:19 (build 5, the close-read's four LOWs and the routing's close sections), 19:50:14 (build 6, the fresh reader's fold, `edits/mend_fr.py`; `logs/build6.predict` first, every line held) and 19:52:08 (build 7, one phrase of build 6's new FOUND AT LD bullet made exact; `logs/build7.predict` first, held but one figure — the state's +17 B, predicted +21, my arithmetic).
- **A new gate**: `check_ld`, 119 checks in nine sections; `run_battery.sh` and `baselines.json` (its row; `check_parse` 288 →
  289) carry it. Its first run on build 1 (18:08:41) **failed to parse** — `plain` declared twice in §3 — mended at source; then
  119 / 0 at 18:09:18 (`report/predictions.md`'s first entry). **Gates repaired**: `check_jd` §4a and its fixture, `check_je`'s
  fixture, `check_is` §2 (the `MEMBER_KEYS` row and `Run.WOUNDS` beside `BattleUnit.FELL_LAST_FIGHT`), `test_batch_ce`'s glossary
  count; no other row moved.
- **The literal sweep** (`tools/litsweep.py`): HEAD → build 3 (`logs/litsweep_b3.tsv`, 18:19:20): **LOST 18**, every one in
  `docs/state.md`, seventeen the four archived blocks' and one (`scripts/event_screen.gd`) LC's WHERE, replaced; GAINED 847; read at the pin manifest's needles, 530 of its 602 absence pins
  checkable (a file named) and none newly present, 1,746 of its 1,982 presence pins and none lost. HEAD → build 4 (18:51:34): GAINED 853, MOVED 1,865 (a count that moved and neither left nor reached zero), the manifest's needles 0 of
  2,276 broken; **one LOST beyond build 3's eighteen**, *five* in `scripts/relics.gd` (the comment the new text's reader mended), a number word no gate reads
  off that file. HEAD → build 5 (19:29:41, `logs/litsweep_b5.tsv`): the same nineteen LOST rows, word for word; GAINED 1,141 — of the 288 new, 285 in `docs/reports/LD-routing.md`, a file new at build 5, and three the close-read's mends wrote (`decay_ward_price` and `wound_treat_price` in `CLAUDE.md`, `shop_discount` in `docs/state.md`); MOVED 1,872, seven more, the same mends'; the manifest's needles 0 of 2,276 broken. Build 5 → 7 (`logs/litsweep_b7.tsv`, the five files that moved): GAINED 2 — `toughness_ranks` in `docs/state.md` (held by `test_batch_al`'s fixture of a retired node, which reads no document) and *after it* in the routing (`check_km`'s own print label) — LOST 0, MOVED 79, common words; the needles 0 of 2,276 broken.
- **The controls** (`tools/ctl_ld.py`, each arm on its own clone, its FAIL lines read against the words it names; each pass's
  prediction first): D1–D17 on LD's gates, H1–H4 HEAD's own gates against LD's code and H5 LD's `check_ld` against HEAD's bot census (H2 and H3 with the die rigged to a Deep Gash,
  so the red is not a coin flip). Pass 1 on build 3 (18:20:51; `logs/PREDICT_ctl1.md` first): D1–D16 and H2–H5 bit; **H1 did not
  bite** — HEAD's `check_is` §2 stays green against LD's code: its source sweep reads only a member write keyed by a literal,
  `member[WOUNDS] = w` is keyed by a constant, and a fresh run's member carries no wounds. So §2 now takes the key off
  `Run.WOUNDS` as it takes `BattleUnit.FELL_LAST_FIGHT`'s, and a new arm D17 (LD's `check_is` with the sorted row removed) bit
  (18:24:21; its prediction written after it, 18:24:27): *"§2: a member carries a key nobody sorted"*, naming `wounds`. H1 is kept as the blind arm — the two arms prove the
  repair. Pass 2 on build 4, after `check_ld`'s last edit (18:54:48; `logs/PREDICT_ctl2.md` first): **D1–D17 and H2–H5 bit, H1
  did not, as predicted**. Pass 3 on build 5 (19:27:09; `logs/PREDICT_ctl3.md` first): the same verdicts as pass 2, line for line — D1–D17 and H2–H5 bit, H1 did not. Pass 4 on build 7, after `check_ld`'s last edit (a comment; 19:57:03; `logs/PREDICT_ctl4.md` first): the same verdicts again, line for line.
- **The new text's reader** (on `lanes/read1`, build 3 frozen at 18:18:58; briefed 18:19:26, `report/briefs/new_text.run.md`; its
  reply 18:41:55, saved on arrival): **0 HIGH, 6 MEDIUM, 14 LOW**, each tested at source and TRUE — M1 (the chips' function sat
  inside an older comment), M2 (a zone boss treats every hero's oldest wound, not the oldest of the hero carrying the most: LD's
  documents said the second), M3 (only the Peddler's button names the wound before it is bought), M4 (the fall block's line under
  its pinned blockquote), M5 (the design note's *health side whole*: a Deep Gash lowers the maximum a hero opens against), M6 (the
  end card's subtitle is a Label with no autowrap, so its wound lines now break per hero) and the fourteen LOWs; folded by
  `edits/mend_ntr.py` and `mend_ntr2.py` into build 4, and every quoted phrase of the reply grepped in the built tree to 0 hits.
- **The sim, a code test** (§2): `tools/sim_ld.sh` (18:55:15–18:55:47; `logs/sim.predict` at 18:55:21, six seconds after the launch) and `tools/sim_ld_stress.sh`
  (18:57:44–18:58:12; `logs/sim2.predict` first, written when the first arm's zeros were read as vacuous), no script error in any.
- **The subset pre-run** (`tools/subset_ld.sh`, 75 targets on three clones of build 4, 18:54:57–19:01:53; its prediction first in `report/predictions.md`, 18:55, after the literal sweep): no Parse Error or SCRIPT ERROR in any log; every count at its row (`tools/rows_ld.py`, and the four suites that print their own form read by hand) but two; the carried reds word for word — `check_gj` 70 / 1, *"§4: the card says +175 gold and the purse moved 195"*, and `check_cm_live` 13 / 5 inside its 4–5; LD's own as predicted (`check_ld` 119 / 0, `check_is` 96 / 0, `check_jd` 131 / 0, `check_je` 251 / 0, `test_batch_ce` 934 / 0). **Two lines MISSED, neither LD's code**: `check_iu` 169 / 1, *"§8: docs/reports/LD-routing.md is not in the tree"* — the routing's close is written at the close-read, and LC's scout prediction had named the same red; and `check_ku` 86 / 0 against its 88 — its §10 asks one check a player's file and a second where the file stood at both reads, and that clone's own user folder held one of the three files where the run of record's lane holds all three (listed by exact path). A second pre-run on build 5 (`logs/sub2/`, the same 75 targets, 19:31:02–19:37:53; its prediction first, 19:30, after the build-5 sweep): **every line held** — `check_iu` 185 / 0 with the routing in the tree, `check_ku` 86 / 0 on the same clone's folder, the carried reds word for word, every other count sub1's, no script error.
- **`check_gp` alone** (on `lanes/b1`, build 4, nothing Godot beside it; its prediction first, 19:03:40): **439 / 0**, 200.4 s (19:03:43–19:07:03), no script error — its row, as predicted.
- **The close-read** (on `lanes/read2`, build 4 frozen at 18:58:52; briefed about 18:59, `report/briefs/close_read.run.md`, the three events' titles corrected by a message after launch; its reply saved on arrival, `report/close_read.md`): **0 HIGH, 0 MEDIUM, 4 LOW**, each tested at source and taken (`edits/mend_cr.py`, build 5) — L1 the look-list's PLATES' FRAMES (a wound's chip framed as a cost), L2 the design notes' pointer to KT's RULINGS OWED (archived at LD), L3 the WHERE's game files (`scripts/relics.gd`), L4 `CLAUDE.md`'s list of the price functions that read a relic hook (LC's `decay_ward_price` and LD's `wound_treat_price` joined; `IU-claims.tsv`'s IQ2 quotes the sentence and its gone words stay gone). Every figure it checked held; the archive's LD cut is byte for byte HEAD's four blocks, 12,127 B. Its archive census is the closing block's item 5, and its ROUTING paragraph the routing's third list.
- **The positional reads** (`tools/pos_select.py` … `pos_width.py` on build 4, 19:02:15, `route/pos1/`): 489 reads, 318 for readers (160 READ, 110 POPULATION, 48 FIXED WIDTH on a changed haystack), split between two readers on `lanes/read2` (briefed about 19:04, `report/briefs/pos_a.run.md` and `pos_b.run.md`; their tables saved on arrival, `route/positional_ld_a.tsv` and `_b.tsv`, counted off the files): **A 159 — STANDS 87, LINE-SHIFT 56, IN-PLACE 16; B 159 — STANDS 80, LINE-SHIFT 47, IN-PLACE 32; OFF-SUBJECT 0 and UNPORTED 0 in both**. Their soft spots are in `route/positional_ld_replies.md`: none bites on LD's tree. The delta build 4 → 5 (`route/pos5/`, 19:24:06–19:24:23): 458 stand (nothing they read moved), 2 by window, 29 read — 28 cleared mechanically (20 by hunk, 7 by occurrence, 1 newest place), one settled by emulation (`check_is` §6's moved-reasoning section in the design notes: byte for byte the same, 16 B later; `route/pos5/delta_settled.tsv`). The delta build 5 → 7 (`route/pos7/`, 19:53:34): 423 stand, 7 by window, 59 read — 56 cleared mechanically (53 by hunk, 2 by occurrence, 1 by line needle), three settled by emulation (`check_hn` §1's ceiling block byte for byte the same; `check_hx` §1d's backticked names in `CLAUDE.md` the same 1,509; `check_is` §5's headings and row keys the same, the two moved rows 330 and 332 B, under its 400; `route/pos7/delta_settled.tsv`).
- **The fresh reader** (on `lanes/read3`, build 5 frozen at 19:23:38; briefed on the report as assembled at 19:24:29, `report/briefs/fresh.run.md`; its reply 19:45:13, saved on arrival): **2 HIGH, 5 MEDIUM, 9 LOW**, each tested at source and TRUE, every one taken (`edits/mend_fr.py`, builds 6 and 7) — **H1** the run sim's zero: its draw read 0, but its deaths a fight read 0.50 and 3.00 at two third-zone tiers, falls the draw does not see (§2 says so now); **H2** the routing's opening sentence said both replies were in before the first edit (it names the census's partial file and 18:12:31 now); M1 build 4's sweep figures (mended at 19:30:38, before its reply); M2 one of build 3's eighteen LOST from LC's WHERE, not an archived block; M3 two predictions written after their launch (said first above); M4 the room LE would have, re-taken on build 7's state; M5 *JD's reasons* named one of three — `CLAUDE.md`'s bullet, the state's item 2 and this report name all three now, and *all four stand*; L1–L6, L8 and L9 times, counts and words in this report; L7 *the sheet's figures are the fight's* overclaimed in this report, the state, a game comment and `check_ld`'s comment — the wound cut is the fight's, and the sheet's missing event Attack shift is FOUND AT LD. Every old phrase it quoted grepped in the built tree: 0 hits (LC's own routing keeps its sentence). Builds 6 and 7 were swept, read at the needles and given the positional delta (above), `check_parse` 289 / 0 and `check_ld` 119 / 0 standalone on build 7, and the controls re-run after `check_ld`'s comment moved.
- **Recon 1** (the whole battery as reconnaissance, on `lanes/r1`, a clone of build 7 named *Dawn of Decay IA probe6*, its folder holding all three player's-file names, nothing Godot beside it; `logs/PREDICT_R1.md` first, 19:57:23; launched 19:57:26, done 21:21:29; `logs/r1.out`, `logs/r1out/`): **every line held** — `check_de` 869 / 0 over 212 rows, 0 off their line; no script error and no parse error in any log; the carried reds word for word, `check_gj` 70 / 1 (*"§4: the card says +175 gold and the purse moved 195"*) and `check_cm_live` 13 / 5 in its band; `check_ld` 119, `check_parse` 289, `check_is` 96, `check_jd` 131, `check_je` 251, `test_batch_ce` 934, `check_iu` 185, `check_ku` 88, `check_gp` 439 (201 s of its 480); the run-sim gates `check_ip` 48, `check_iv` 119, `check_iy` 133 and `check_lc` 102; the harness 22 / 382 / 8; `check_jt` 4, with LC's report the newest.
- **The run of record** (the acceptance, on `lanes/b1` itself, named *Dawn of Decay IA final*: build 7 frozen at 21:22:01, `lanes/b1.md5`, 1,226 files; `logs/PREDICT_RUN.md` first, 21:22:18; launched 21:22:23, done 22:46:23; `logs/run.out`, `logs/runout/`, nothing Godot beside it): **every line held** — `check_de` 869 / 0 over 212 rows, 0 off their line; no script error and no parse error in any log; the carried reds word for word, `check_gj` 70 / 1 and `check_cm_live` 13 / 5, its five lines recon 1's; every count recon 1's, the bands included (`test_batch_an` 6,018, `test_batch_bk` 131, `check_hk` 170); `check_gp` 439 in 200 s; the harness 22 / 382 / 8. One slip, said here: a `git status` ran in the lane after the freeze (21:22) — `.git/index` kept its freeze md5, and a whole-tree re-hash before the launch differed in 0 files. **The read-back** (`tools/readback_ld.sh`, 22:46:33, `logs/readback.out`): the tree 1,226 files, 0 differing from its freeze; the player's 90 files by md5, 0 differing; the user-data folders 624 → 624; the boot the same. **The listing** (`tools/listing_ld.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen tree with this report in, the copy that lands; the prediction `logs/lst.pred` first; `logs/lst`, `logs/lst.out`): the 24 gates (LC's twenty-three and `check_ld`), each green at its run-of-record count; `check_jt` lists 214 reports, CW to LD, the newest ending on its closing block. Its one hazard was pre-checked first: `check_jr` §2's line-number patterns, replicated off the gate's own constants and run over this report, found none (the replica's control caught five of five planted).

## FOUND AT LD

- **AN EVENT's MAXIMUM-HEALTH SHIFT LASTS ONE FIGHT, NOT THE RUN**: the verb `max_hp_pct` writes the member's maximum, which no
  spawn reads (the spawn builds it from the class, the nodes and the growth), and the next won fight's return writes the unit's
  own back over it. It carries the Cursed Idol's three choices and the Wormrot bane; `events.gd`'s header calls it
  *permanent-for-run*, and LC's reading 9 priced the Idol's push-back at *every hero 5% of its maximum health* on that word. The
  owner is the verb, and the fix an `event_max_hp_pct` read at the spawn as `event_attack_pct` is. Found reading the wound's cut.
- **NO SIM FIGURE ON RECORD MET A LASTING WOUND**: every recorded figure was taken on a road where a fall lasted one fight; since
  LD a whole-run sim's fallen heroes carry wounds and its bot treats at the Peddler (DV44), and no switch holds them off. The
  draw spends a die off the global dice wherever a won fight short of the end boss leaves a hero under the limit down, so a seeded road re-rolls past it (`check_fh`'s
  drive: its figures move, its asserts hold).
- **THE HERO SHEET TAKES NO EVENT's ATTACK SHIFT**: `Run.hero_live_config` builds the sheet's figures and the spawn builds the
  fight's (IH §5's split, CK §1's owed helper, FOUND AT IH); both take the wounds' cut since LD, but only the spawn reads
  `event_attack_pct`, so a hero an event moved shows the old Attack on the sheet. The sheet's Toughness also reads 0.05 a rank
  against the spawn's 0.25, dormant: no talent, rune or relic writes `toughness_ranks`. The owner is the sheet's builder, and the fix the
  spawn's shift read there. Found by LD's fresh reader.

## NEEDS A RULING — THE PICK BUILT, A STANDING RULE OVERTURNED IN PART, THE FIGURES PARKED; NINE OF LD's OWN READINGS, TAKEN

**None blocks anything** (`CLAUDE.md`'s *DO NOT ASK*): each is built, recorded in `docs/state.md`'s LD's RULINGS OWED with the same
numbers, and the designer's to reverse. **No figure of the game is the designer's**: the cuts, the limit's 3 (the designer's
*up to three* aside) and the price are the batch's, parked with their options (item 3).

1. **LASTING WOUNDS, BUILT (LD §1)**: a hero still down when a fight is won takes one wound, drawn at random from four, each
   weakening one thing until it is treated; three at most, a fourth fall adding nothing; the Peddler, three events and every zone
   boss's fall treat one. The designer's four answers, each the recommended option (*still down at the end*, *one of a few, at
   random*, *up to three*, *merchant, events and bosses*). **The front and back line is off the list** (the designer's, 5
   December: *"i dont like this system"*); hero team-ups and bounties stand unpicked.
2. **A STANDING RULE OVERTURNED IN PART, ITS REASONS NOT PUT**: JD §0.1's *the fall does not last* (`CLAUDE.md`, the fall's block,
   extended at LD). JD's three reasons — only two of the seven things priced needed a fall that lasts, every grade and completion
   figure was measured with heroes returned whole, and a lasting fall lands on runs already losing and falls breed falls — and
   JE §0.1's *a fall must
   cost the same thing every time* (the kind is drawn, and a fourth fall draws none) were not in the question. **Options**, the
   designer's when balancing opens: as built; softer (a wound fades after some won fights, or only a zone's last fight wounds);
   or none (the system taken out at `Run.wound_the_fallen`'s two calls).
3. **THE FIGURES, PARKED WITH THEIR OPTIONS** (no third round was put: DO NOT ASK, and balance waits): the cuts — maximum health,
   Attack and Speed 10%, the Mana or Rage bar 20% (`WOUND_CUTS`); the limit 3 (`WOUND_LIMIT`); the price 50 (`WOUND_TREAT_PRICE`).
   **Options**: as built; lighter (5% and 10%); a price that grows by zone. Three Concussions leave a 100 bar at 40, under
   Pyroblast's 45 and Death Ray's 55 until one is treated (options: as built, two of a kind at most, a 15% cut). They move KQ's
   parked question 1 (the Wanderer rung against its 70%), as the Decay did.
4. **THE FOUR NAMES AND TAGS ARE THE BATCH's**: Deep Gash `Gh`, Broken Hand `Bh`, Lame Leg `Lg`, Concussion `Cn` — the designer's
   to rename. *Wound* already names Bloodletting's opening and two runes, and *the most wounded* is a pick (the lowest health),
   beside which the event condition `wounded` (a target selector) now stands.
5. **A PREMISE CORRECTED, CONCUSSION** (DO NOT ASK's *a premise that turns out false*): *less Mana/Rage/Focus to start a fight* is
   false for two of three — Rage opens every fight at 0, and Focus has no ceiling and is an engine's meter — so the wound cuts
   the hero's own bar. **Else**: Focus too, past `CLAUDE.md`'s engine line.

LD's readings, each the designer's to reverse:

6. **A REPEAT COUNTS AGAIN** (one less the cut times the count), and the draw is even, one die a fallen hero under the limit off the global dice.
   **Else**: a repeat drawn again.
7. **ONE RULE FOR WHOM A TREATMENT REACHES**: the oldest wound of the hero carrying the most, the first in the line-up on a tie,
   named on the Peddler's button before it is bought (an event's choice and a zone boss's fall name none beforehand; the
   boss treats every hero's oldest). **Else**: the player picks.
8. **THE PEDDLER TREATS AS OFTEN AS THE GOLD ALLOWS**, the shop's discount applied. **Else**: once a visit, by a key on the
   shop's own node, which needs no save version.
9. **THE THREE EVENTS**: the Old Spring, the Cairn of the Fallen (its pool the heroes the last fight left down) and the
   Deserter's Stash, each choice between the gift and the walk-away, in place of the gift, greyed until a hero it reaches
   carries one. **Else**: other events, or a treatment beside the gift.
10. **A ZONE BOSS's FALL TREATS AFTER THE DRAW**: a hero down at that fight takes a wound and then loses his oldest — the new one,
    if he carried none. **Else**: treat first, so that fight's wound stays. **The end boss draws none**: the run ends there.
11. **THE CUT TAKES THE WHOLE FIGURE** — the run's growth, relics and talents included — on the spawn's config and the hero
    sheet's alike; a gain or a treatment moves the member's maximum health and Mana bar at once, rounded once a move, so a wound
    taken and treated between two fights may leave it one off until the next won fight writes it. **Else**: the base only.
12. **THE MARKS**: a chip a kind in a fight, drawn as a cost (KF §1's red frame); the tags on the right of the map card's badge
    row, badges too wide for the room left a size down (IH §6); no hero sheet line; the readout counts no wounds (the sim's tallies
    do). **Else**: a sheet line, a readout key.
13. **COMPANIONS TAKE NONE, AND THE SAVE DOES NOT MOVE** (v18): a member key, guarded at the load. **Else**: a bump.
14. **THE BOT TREATS AT THE PEDDLER BEFORE A POTION, ABOVE ITS RESERVE** (DV44, a POLICY), and never at an event: each treatment
    stands after an open gift, and its event door takes the first open choice. **Else**: another policy.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** LD added `check_ld`; nothing it runs has passed ten batches. **What found LD's findings, by step**: the premises at source (P1–P18: P6 FALSE, Rage opens a fight at 0 and Focus is an engine's meter, so a Concussion cuts the hero's own bar; P16 a found defect, an event's maximum health lasting one fight); the gate census (WILL RED 4, each repaired before its run; its W3 false as put, HEAD's `check_is` blind to the key); the blocks' reader (5 HIGH, 10 MEDIUM, 9 LOW, taken before the first lane edit, M6 tested false); the first parse (`plain` declared twice in `check_ld` §3); the controls (H1 did not bite: `check_is` §2 now takes the key off `Run.WOUNDS`, and D17 proves the repair); the new text's reader (6 MEDIUM, 14 LOW); the first subset pre-run (the routing not yet in the tree; `check_ku` 86, the clone's own folder); the sim (its first arm's zero vacuous, so a stress arm); `check_gp` alone (nothing); the close-read (4 LOW); the positional reads (nothing off its subject); the fresh reader (2 HIGH, 5 MEDIUM, 9 LOW — the sim's zero read as no falls, the routing's opening sentence, two predictions after their launch, and the sheet's missing event Attack shift, FOUND AT LD); build 5's and build 7's predictions (a line of the first MISSED, a figure of the second); the second subset pre-run (nothing); recon 1 and the run of record (nothing: every line of each held); the read-back and the listing (nothing).

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LD ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): game code, a new gate, every step (§4) — the blocks' reader answered before the first lane edit, and the gate census's
   partial file was folded before it; its whole reply came after build 1 — and two predictions were written after their launch, the
   run sim's and the control D17's (§4 says all three first).
2. **What was decided, and what is out of scope** — lasting wounds, built as the designer's pick and four answers on the
   designer's *Yes, next system*; the front and back line taken off the list (*"i dont like this system"*). **Out of scope at
   LD**: every figure and the four names, which stay the batch's and provisional; a wound on a companion; THE LADDER, which stays
   ruled C or C+D, unbuilt. **Still open, the designer's**: LD's items 1–5 (above all item 2, the standing rule); KJ's RULINGS OWED
   items 1–8; the readings KK to LD; KI's item 1; the look-list rows left NOT YET. **Parked by the deferral**: KQ's three
   questions, KP's two (FOUND AT KP), GU's two prices, and the balance items KR's RULINGS OWED item 0 names, the Edict's wait
   among them now.
3. **What it was written from** — the designer's words in conversation (`RECORD_LD.md`); the design pass's questions and their
   options; every fact about the code as a file and a function (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of LD's own stands open; its nine readings are taken and its five items
   built or parked, each the designer's to confirm (NEEDS A RULING). **The next core system is the designer's**: two systems the
   design pass put stand unpicked (Hero team-ups, Bounties), and THE LADDER's C (or C+D) stands ruled elsewhere.
5. **The room comes first at LE** — the state closes 2.78 KiB under its 520 KiB. LD's close-read lists two whole blocks LE can move byte for byte, none held by a gate, a census row or a pin, and neither carrying a line-number citation: **LB's RULINGS OWED** (High: Resolve built and every reading taken; 4,074 B off the state with its row) and **LC's** (Medium: the Decay built and every reading taken, but its reading 9 rests on the premise FOUND AT LD found false; 5,800 B) — 9,877 B together, which would leave 12.42 KiB of room on build 7's 529,636 B (the close-read's 13.36 was taken on build 4's state) (`report/close_read.md` in LD's work folder, its archive census).
