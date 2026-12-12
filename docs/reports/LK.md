# Batch LK — The Menus After a Fight

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after playing LJ's build the designer wrote **"these menus are perfect. lets
clean up the rest of the menus in the game to make them sleeker and more intuative"** (11 December; `RECORD_LK.md` in LK's work
folder, verbatim). LK read *these menus are perfect* as the designer keeping LJ's four menu rulings as built, and *the rest of the
menus* as every screen LJ did not touch. A survey of every menu in the game (32, `report/menu_survey.md.arrived` in LK's work
folder) split the rest into four batches by where the player meets them — **LK after a fight, LL in a fight, LM the road's
shops, LN the run's start and the hero sheet** — and LK is the first (`DECISION_LK.md`). **No question was put back**
(`CLAUDE.md`'s *DO NOT ASK*), and balance stays parked by the designer's word (1 December, after KQ): **no award, cap or figure
moved.** LK declares **Lane A**: it replaces two windows other work reads and overturns four standing rulings.

**THE VERDICT: BUILT, AND THE RUN OF RECORD HELD EVERY LINE** — the whole battery on the frozen final tree, every target
green, `check_de` 885 / 0, the tree and the player's files unchanged after it.
- **The victory card in rows** (§1): the gold and the recovery under the title, then each award as a short label in capitals
  beside its line, every hero named by his spec, and one line at the foot for every pick. The zone boss's card the same. Opaque.
- **No room is a row of the picks screen** (§2): an item with no slot in the pouch, and a rune with no room in a hero's holding
  or the bag, are rows beside every other pick — their tiles the stacks or runes they could replace, one click to give one up,
  *Leave it* to decline. **A row still undecided at Done is left on the road**, and the row says so before Done is pressed.
- **One door to the Crest and the bag** (§3): one button, one window of cards in the hero window's style; one click wears a crest
  rune or takes it off; Drop asks twice. The Equip, Unequip and Swap buttons are gone from the bag.
- **Restart Run asks first, and the way out has one name** (§4): on both menus; *Exit to Main Menu*; the map's menu gains
  Settings.
- **What it does not do**: no award, offer, cap or figure moved — the same calls pay the same things in the same order; the
  bargain, the settings, the relic shelf, the main menu and the talents are untouched; later batches take the menus in a fight,
  the road's shops and the run's start.

## IN PLAIN WORDS

- **After a fight** the card reads down one column: the gold and the heal at the top, then one line per thing the fight gave,
  each with a short label on the left (THE DRAFT, RUNE CACHE, RUNE DROP, LASTING WOUNDS…). Every hero is called by his spec. If
  the fight gave anyone a pick, one line at the bottom says the picks open on the map — they do, by themselves.
- **When there is no room** — the pouch is full and something gives you an item, or a hero's held runes (or the bag) are full
  and a rune drops — the choice is now a row on the same picks screen as everything else. Its tiles are what you could give up; click
  one, and it goes for the new thing when you press Done. *Leave it* says no. If you press Done without choosing, the new thing
  is left behind — the row says so in orange first. (It cannot wait for later, because that would let you hold more than the
  pouch, the hero or the bag holds.)
- **The Crest and the bag** open from one button on the map. Click a rune in the bag to put it on the Crest; click the Crest's
  rune to take it off. With the Crest full, the click asks which to swap. Drop (two presses) throws one away.
- **Restart Run** now asks first — *RESTART THIS RUN?*, with *Restart the run* and *Keep playing* — on the map and in a fight. The menus call the way out **Exit to Main Menu**,
  and the map's menu has **Settings** (volume and fullscreen) like the fight's.
- **What did not change**: what any fight gives, how much the pouch, a hero or the bag holds, and every number.

## THE RECORD's FACTS, CHECKED AT SOURCE

- **The designer's words** were said in this conversation on 11 December and are copied verbatim into `RECORD_LK.md`.
- **The victory card** (`scripts/battle.gd`, `_check_end`): at HEAD every award was a sentence joined into one string and drawn
  centred on the theme's panel over a dim (`_show_end`), its pick lines but the draft's ending *"on their card"* — *"the %s may choose
  one of %d\non their card."* for the rune cache, the hero named by class (`String(looter["key"]).capitalize()`) beside the draft's spec names. Since
  LJ §1 the map opens every pick by itself, so the clause pointed at a door the player no longer needs.
- **The pouch's swap offer** (`scripts/map_screen.gd`, `_check_item_offers`): at HEAD a window of its own on the arrival tail,
  one offer a window — the comment above it reads *"Offers are resolved ONE AT A TIME and the overlay re-opens for the next"* (CT §3).
- **The full holding's window** (`_check_rune_drops`): at HEAD a second window, chained after the pouch's, one drop at a time,
  *Drop this* on each held rune and *"Leave %s behind"* (HK §2's shape, `CLAUDE.md`'s *A FULL HOLDING IS A CHOICE FOR A GRANT*).
- **The bag** (`_draw_bag_row`, `_open_bag_panel`): at HEAD the bag's row held two buttons, *Rune bag n/6* and
  *Crest: …*, each opening one panel whose rows carried Equip, Unequip or Swap (`_crest_toggle`) beside a Drop — *"THE CREST (its one slot, drawn when
  empty) then IN THE BAG (each rune once, a crest rune's Equip beside its Drop)"* (`CLAUDE.md`, IF §3).
- **Restart Run** (`map_screen._on_burger` id 0, `battle._on_burger` id 0): at HEAD one press cleared the save and opened the draft.
  The map's ☰ read *Quit to Main Menu* where the battle's read *Exit to Main Menu*, and had no Settings.
- **The rulings LK overturns**, each named in LK's RULINGS OWED with its way back: **CT §3** (the pouch's offer in a window of its
  own, one at a time), **HK §2** (the full holding's own panel), **HK §4 with IF §3** (the bag's panel, its Equip, Unequip and
  Swap) and **the arrival walk's tail that opened those windows** (IB, KD: `_arrival_next` ended on them).

## §1 — THE VICTORY CARD IN ROWS

- **What it is** (`scripts/battle.gd`, `_show_spoils`): a dim over the fight, and in the middle one opaque card (`SPOILS_BACK`,
  alpha 1): the title (VICTORY, THE ZONE IS CLEANSED, …), the lead lines under it in gold — *"+%d gold · the heroes recover %d%%."*
  on every card — a rule, then a two-column grid: a label in small capitals
  (`SPOILS_LABEL_W`) beside its line (`SPOILS_TEXT_W`, wrapping). Under the grid, when any row's label is one of
  `SPOILS_PICK_LABELS` (THE DRAFT, RUNE CACHE, ABILITY UPGRADE, NEW ABILITY), one foot line: `SPOILS_PICKS_FOOT`, *"Every pick
  opens on the map."* Then the buttons and *"— Space to continue —"*; Space presses the first button (`_end_action`).
- **The rows** (`_check_end`, `_resolve_boss`): each award the fight paid, in the order it was paid — THE BARGAIN, ELITE SPOILS,
  THE DRAFT, RUNE CACHE, ABILITY UPGRADE, AHEAD, TALENTS, THE PACKS ARE RE-SLUNG, RELIC UNLOCKED, THE ROAD TEACHES, NEW ABILITY. A
  line that already begins with its own heading (the rune drop's, the wounds', the Decay's) is split at its colon into label and
  line by `_spoil_row`, so RUNE DROP, LASTING WOUNDS and THE DECAY are rows like the rest. A line that names heroes names them by
  `_hero_label` — the spec's name, as `Run.nameplate` does — and a row naming several joins them *"A, B and C"* (`_names_joined`):
  the draft's *"%s may each choose a new ability."*, the zone boss's *"%s may each choose one."* (*may choose*, for one hero:
  `_may_choose`). The rune cache's row is *"the %s
  may choose one of %d."*, its hero by `_hero_label` where HEAD named him by class. The bargain's rune line, written by the run
  (`scripts/run_state.gd`, `claim_reward`), names its hero by `nameplate` too and carries `"pick": true`, so a card whose only
  pick is the bargain's rune has the foot; its row drops the repeated *(the bargain)* beside the THE BARGAIN label.
- **What went**: the paragraph (one string of joined sentences, drawn by `_show_end` — which now draws only the standalone test
  scene's two cards; a run's loss opens `_show_run_summary`), the theme's panel it sat on, and every *on their card* — since LJ §1 the map opens every owed pick by itself, so the clause sent the player to a door they no
  longer need. **Nothing awarded moved**: the same calls, in the same order, pay the same things; only the words that report them are
  laid out differently.

## §2 — NO ROOM IS A ROW OF THE PICKS SCREEN

- **What it is** (`scripts/map_screen.gd`): `_road_rows` lists a row for each potion the pouch has no slot for
  (`Run.pending_item_offers`, `Run.needs_slot`) and each rune with no room in its holding (`Run.pending_rune_drops`); they are
  rows of LJ's one picks screen, after every hero's picks. A row (`_pk_road_row`) names what has no room (*The pouch is full*, the
  hero's spec name, or *The bag is full*), counts it (*"%d of %d kinds · new:"*, *"holds %d of %d unworn · new:"*, *"%d of %d in the bag · new:"*), names the newcomer, and says what Done will do: **ROAD_LEFT, *"— left on the road unless chosen —"***, in orange,
  until a tile is pressed. Its tiles (`_pk_road_tile`, up to four a line) are the stacks or runes it could replace, each one click
  (`_stage_road`); *Leave it* declines. The newcomer's whole text and each tile's show in the detail box on hover.
- **Done** (`_confirm_hero_draft`) takes the rows with no room first (`_commit_road`): a staged give-up swaps the stack
  (`Run.swap_item`) or drops the rune for the newcomer (`Run.take_pending_drop`); **a row left undecided, or left, leaves its newcomer
  on the road** (`Run.decline_pending_drop`; the offer dropped) — then every hero's decided picks, as at LJ. A rune pick taken into a
  holding already full makes a new row with no room, and the screen opens again for it (`if _has_road():`). An offer that has room by
  the time the screen would open is taken without asking (`_settle_road`).
- **Why an undecided row is left, not kept** — LK's call, and NEEDS A RULING asks it: a pick left waits because a hero can owe
  one; an item or a rune with no room cannot wait without the pouch or the holding holding more than its cap, which every gate of
  the caps forbids. So the row says what Done will do before Done is pressed, in the row's own words. `CLAUDE.md` holds the
  call as a standing rule, *A DROP WITH NO ROOM IS A ROW OF THAT SCREEN, AND DONE LEAVES AN UNDECIDED ONE ON THE ROAD*, marked as
  LK's call; LJ's *every row left undecided stays owed* names the exception.
- **What went**: `_check_item_offers` (the pouch's window, z 72, one offer a window — CT §3), `_check_rune_drops` (the full
  holding's window, z 74, one drop a window — HK §2), the arrival walk's tail that opened them one after another (IB, KD), and the
  map's `_take_pending_drop` / `_decline_pending_drop` buttons. The screen's title reads *THE POUCH IS FULL* when only the pouch
  has rows, *NO ROOM* when a rune does, and the kinds of picks as at LJ when picks are on it; the owed line's tail, with a row with no
  room on the screen, reads *"One click chooses. A pick you leave waits; what has no room is left on the road."*

## §3 — ONE DOOR TO THE CREST AND THE BAG

- **What it is**: one button on the map (`_draw_bag_row`, meta `bag_door`): *"Crest: <the worn rune, or — empty —>   ·   Bag n/6"*,
  with the count of crest runes waiting in the bag beside it. It opens one window (`_open_bag_panel`, meta `bag_window`) in the hero
  window's frame: opaque (`HW_BACK`), the title *The Crest and the Bag*, THE CREST's slot as a tile, then IN THE BAG, every rune a
  tile (`_hw_rune_tile`) with its rule cut on the tile and whole on hover. **One click acts**: a worn crest rune comes off into the bag;
  a crest rune in the bag goes into the crest, or — the crest filled — asks which to replace (`_open_swap_chooser`, the hero window's
  chooser). A rune no hero here can wear says so and is not pressable. **Drop** is the tile's own button, pressed twice.
- **What went**: the row's second button (*Crest: …*, beside *Rune bag n/6*, both opening the one panel), the see-through scroller whose rows drew over the first
  hero's card, and the bag's Equip, Unequip and Swap buttons (`_crest_toggle`). The doors behind the tiles are IF §3's, by `Run.party_rune_rows()`'s
  index, so what a click does to the crest and the bag is unchanged.

## §4 — RESTART ASKS FIRST, AND THE WAY OUT HAS ONE NAME

- **Restart Run** on the map's ☰ (`_on_burger`) and the fight's (`battle._on_burger`) opens a question first
  (`_open_restart_confirm`, meta `restart_confirm`): *"This run ends here, and a new one begins at the draft.\nIt cannot be undone."*,
  with *Restart the run* and *Keep playing*. Only *Restart the run* ends the run (`_do_restart`).
- **The way out** reads *Exit to Main Menu* on both menus (the map's read *Quit to Main Menu*). The map's ☰ gains **Settings** — a
  settings window drawn as the fight's is (`_open_settings_overlay`, meta `settings_window`: the master volume and fullscreen) — so
  both menus hold Settings, and the way out under one name. The map's reads Glossary, Settings, Restart Run, Exit to Main Menu,
  Quit to Desktop; the fight's Restart Run, Forfeit Run (when shown), Glossary, Settings, Exit to Main Menu, as before.

## §5 — THE GATES

*In plain words: the tests were updated to the new screens; nothing in this section needs a decision.* Every gate HEAD's
battery read red on LK's code (recon 1, §8: fourteen targets and `check_de`) was repaired to intent — `test_batch_bx` by mending LK's own game string (§7), its gate untouched — `check_hk` by P1,
`check_gs` by P2, `check_if`, `check_hr` and `check_ho` by P3, `check_ib` and `check_ic` by P4 (one lane each), the rest by the
lead — each moved row's count attributed exactly against HEAD's row. **None was deleted, no threshold moved and no arm was
inverted**; one fixed window was widened, `test_batch_bm`'s, after the positional reads (§9): every repair re-points a read from a gone window to the row, tile or door that replaced it. **No census needle
moved**; S2-125's *why* in `docs/reports/IU-rules-census.tsv` now counts sixteen door calls (below).
**One reader, not seven.** Seven gates' repairs each grew a copy of the same walk — read the victory card's two-column grid as
*LABEL: line*. They are one function now, `gate_fixture.gd`'s `card_rows` and `card_lines` (a 2-column grid's two labels a
pair, everything else in drawing order, a node queued for deletion skipped), and the helpers in `check_ea`, `check_eh`,
`check_fm`, `check_hk`, `check_ho`, `check_hr` and `check_lk` call it. The same seven runs read the same counts through it, and
the controls K4, K6, K7 and K10 read red through it as they had through the copies (§8).
**Two HEAD arms were vacuous on LK's build, and are not now**: `check_hk` §1b–§1d and §7 asked that a card *not* contain
*RUNE DROP:*, which a row's label (no colon) can never contain; and `check_if` §3c's sweep read no row from the crest's panel
and passed on the other two. Each now pairs its absence with a row that must be there (FOUND AT LK item 4).
**The new gate, `check_lk`** (69), drives the four surfaces: §1 an elite's card (opaque, its awards rows, every hero named,
no *their card*, the foot, Space), §1b the zone boss's card, §2 an arrival with a full pouch and a full holding (one row each,
a tile per stack or held rune, one press stages, Done takes the item and leaves the undecided rune), §2b room made on the way
(no screen), §2c a cache pick into a full holding (a new row; Leave it lets it go), §3 the one door and its window (one press
wears, one takes off, Drop, no Equip, Unequip or Swap), §4 Restart asks on both menus and owns the fight's keys, the way out
named once, Settings on the map's, §5 the player's files. HEAD's code reads it 27 / 12, every section red but §2b and §5.

| gate | HEAD → LK | part | what the repair re-points |
|---|---|---|---|
| `check_ea` | 396 | lead | §0's source pin reads the NEW ABILITY row (`_may_choose`); its `_label_text` reads `Gate.card_lines` |
| `check_eh` | 312 | lead | its `_label_text` reads `Gate.card_lines` (a row's label with its line) |
| `check_fm` | 84 | lead | its `_texts` reads `Gate.card_lines`, so a row reads *LABEL: line* and §2b's *RUNE CACHE: …* needles meet it |
| `check_gs` | 827 → 852 | P2 | §4's door count 15 → 16: the bag's tiles (words and hover) and the no-room row's newcomer and held tiles; +25 a held tile's arm |
| `check_hk` | 131 → 132 | P1 | §1a–§1e the card's rows; §2b–§2c the hero's no-room row (tiles bound `_stage_road`, Leave it, Done); §2h the one door; §7 every no-room row staged; +1 Leave it says *leaves it on the road* |
| `check_ho` | 180 | P3 | §1b the card's rows; §1f the bag by its door's meta, the crest rune's tile the click that wears it |
| `check_hr` | 103 | P3 | §1f the door's words (*Crest: — empty —   ·   Bag 1/6*); §2 and §2b the card read as *LABEL: line* |
| `check_ib` | 127 → 128 | P4 | §1f: a full holding's rune after the picks makes a row of the next screen; +1 its premise (Done took the cache rune and left one waiting) |
| `check_ic` | 132 | P4 | §3b: an offer with room taken silently; the no-room row (NO ROOM, the Pyromancer), Leave it and Done leave nothing |
| `check_id` | 240 | lead | §2's source pin reads the ABILITY UPGRADE row |
| `check_if` | 85 → 86 | P3 | §3b the bag's window tile by tile (worn tile bound `_toggle_party_rune`, a bagged tile `_open_swap_chooser` when full); +1 §3c every panel gives a row |
| `check_lc` | 102 | lead | §2 the Decay's line a row (`_spoil_row(rows, _decay_line)`) on the victory card, and in `_resolve_boss` beside its `boss_text` line |
| `check_lf` | 13 | lead | §1 reads the gold off the card's lead, *+N gold · the heroes recover* (HEAD's regex read the paragraph) |
| `test_batch_bm` | 800 | lead | NEGATIVE 4's victory-branch window 1,800 → 2,200, so it ends on the bargain's row again (FOUND AT LK item 12) |
| `test_batch_bx` | 165 | — | none: LK's own restart question said *the party draft*, mended in the game's words (§7) |
| `check_parse` | 292 → 293 | — | one script more to parse, `check_lk.gd` |
| `check_lk` | new: 69 | — | the four surfaces, driven (above) |

## §6 — THE STATE AND ITS ROOM

LK's RULINGS OWED opens the queue and takes the core's row: its six items are the card's rows, the no-room rows (CT §3's and
HK §2's windows overturned), **the undecided row left on the road at Done (LK's own call)**, the one door (HK §4's and IF §3's
panel overturned) and Restart's question, each with its way back, and what is not taken. **LJ's items 1–4 are closed** as *kept by the designer, 11
December, in conversation: "these menus are perfect"* and archived word for word, with the look-list's THE MENUS row; LJ's item
5 (the figures and the hero sheet) stays open. The look-list takes **AFTER A FIGHT** (`check_lk` drives an elite's and a zone boss's
card; a normal fight's card is read only for its RUNE DROP row, by `check_hk` §1a and §7, `check_hr` §2 and `check_ho` §1b). **The close-read** (§9) found no block outside the routing's cut made stale by LK; it found
the LJ and KR index rows' triggers stale (both mended) and FY §1's row's triggers archived with its block (left; FOUND AT LK
item 8), and six code comments that named the gone windows (mended, with two beside them). **Eight items are archived,
3,973 B**: LJ's items 1–4 and its look-list row, KR's item 1 (the designer's pick, built at KR §1), the SUITE REDS' fifth flake
and FOUND AT HR's document half (corrected at HS §1, HT §3 and IU §1; its short bullet stays, naming the six stale comments
§4h of HR's report lists). The supersession table takes LK's row: the gates repaired in §5, the census's S2-125 *why*, and
`check_lk` §1–§4 holding them.

## §7 — DEPARTURES FROM LANE A's FLOOR, SAID PLAINLY

- **THE ROUTING OF RECORD AND THE BLOCKS' READER RAN LATE, A SECOND BATCH RUNNING.** Lane A's floor puts the routing *before any
  edit* and the blocks' reader *before the first edit reaches a lane*. LK's game edits were written from 17:3x and first ran in a lane by
  17:42 (the restart question in `scratch/shots/lk_H01_map_restart.png`, 17:42:35); its subjects were written and matched at 18:10:21, when its state edits were being written, and the blocks'
  reader ran with the new text's reader after the candidate was built (`docs/reports/LK-routing.md` says so in its first
  paragraph). HEAD's state did not move between (no repository file changed), so the match is the one the open would have made;
  what the late reader found is in §9, each finding folded before the pre-run. LJ's report named the same departure; LK repeated
  it because the survey and the build ran in one sitting and the routing was left to the state edits — the step belongs in the
  open's first minutes, before the survey's first shot.
- **ONE OF LK's OWN STRINGS SAID *party***: the restart question read *"…a new one begins at the party draft."* in both menus;
  `test_batch_bx` §4b, which holds every player string to the word *hero*, read it red in recon 1 (its prediction named the gate).
  It reads *"…begins at the draft."* now, and the comments beside it *the hero draft*.
- **`check_lk` DOES NOT HOLD EVERY CONTROL**: K5 (Done bringing the screen back while an undecided pick is left — the bug LK
  fixed before recon 1) reads 69 / 0 in `check_lk` and is held by `check_lj` §3 (*the screen opened again after Done — what was
  left waits on the cards*), which LK did not change. Said here so `check_lk`'s count is not read as covering it.
- **THE PREDICTED REDS WERE PRE-RUN BESIDE RECON 1**, on the candidate's lane, to start their repairs before the recon reached
  them; the pre-run held off while recon 1 ran `check_gp` (`dod-check-gp-near-its-watchdog`'s rule), and recon 1's own reads of
  every gate stand as the record.
- **THE PUSH CHECK AND THE READINGS OF THE PLAYER's FILES WERE TAKEN LATE**, at 19:15 to 19:18, not at the open; LJ's tools
  for both were not carried into LK's work folder until then. What they read is the open's (§8): the repository did not move,
  and no file in the player's folder is newer than LK's open. Both are the open's first two commands, before the survey.
- **THE POSITIONAL READS WERE LEFT OUT UNTIL THE FRESH READER FOUND THEM.** Lane A's floor runs *all the positional reads*
  every batch (JF §6); LK's plan did not list them, and the fresh reader's first HIGH named the gap at 19:41. They ran on a frozen
  copy of the candidate of 19:43:47 (`scratch/read_c`), after recon 2 had started: the chain cleared 146 of the 489 reads and three
  readers took the other 343 (§9). LK moved hundreds of lines in `battle.gd` and `map_screen.gd`, which is the case they exist for.

## §8 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A*), every step with its time (`PROGRESS.md` in LK's work folder and
the files' own times, Pacific, 11 December). **What ran out of its order or missed its prediction, said first** (and §7):
- **The routing of record ran after the first lane edit** (§7): the subjects at 18:10:21; LK's code ran in a lane by 17:42:35.
- **The positional reads ran only after the fresh reader found them missing** (§7), on the candidate of 19:43:47.
- **The push check and the readings of the player's files were not taken at the open.** Both were taken at 19:14:58 to 19:18:23, before
  any landing, and both read what the open would have: `origin/class-merge`, the remote's own and local HEAD at `4aa10db`, no
  tracked change (`push_open.txt`); the player's 92 files by md5 and 625 user-data folders (`userdata_open_md5.txt`). Against
  LJ's closing reading (14:56) nine lines differ — the run save, the profile, the readout and a new Godot log — every one
  stamped 16:03 to 16:05, the designer's own play of LJ's build; no file in the player's folder is newer than 17:26, two minutes after LK's open (17:24:38).
- **Recon 1's prediction** (`report/PREDICT_recon1.md`, 17:53) named thirteen of its fifteen reds; it missed `check_eh` (the
  NEW ABILITY row's reader, beside `check_ea`'s) and `check_lf` §1, whose needle is a regular expression — *gold\\. The heroes
  recover*, a dot escaped — which the literal sweep cannot read (FOUND AT LK item 5). Twenty-one gates it listed under *RED, by name* (some marked *maybe*) read
  green; two it named, `check_cu` and `check_dn`, are not in the battery and did not run.
- **`check_lk`'s HEAD arm missed its prediction and threw**: written for the 67-check gate (25 / 10, 17:59), the 69-check gate
  read 21 / 7 and a SCRIPT ERROR on HEAD's code at 19:2x — the words arm read `String(null)` where HEAD declares no restart
  question. Mended (FOUND AT LK item 7): 27 / 12 on HEAD's code, no throw, every section red but §2b and §5.
- **The mended gate's HEAD arm** read every FAIL its prediction named and one more, §4's keys arm (27 / 12).
- **K6's prediction missed one red**: `check_ea` §0, the source pin on the very line K6 rewrites, read red beside §2A's four
  (396 / 5, not 4).

- **The designer's words** (`RECORD_LK.md`, 17:24:38): *"these menus are perfect. lets clean up the rest of the menus in the
  game to make them sleeker and more intuative"*.
- **The survey** (17:26 to 17:32:40): fourteen screenshots of the menus outside the fight's end (A01–E02, 17:26) and eight of
  HEAD's after-fight menus (F01–F04, G00–G03, 17:32; `scratch/shots/`), and a reader's inventory of every menu in the game, 32
  (`report/menu_survey.md.arrived`, 17:30:51), its claims checked at source; the split into LK,
  LL, LM and LN (`DECISION_LK.md`, 17:33:31).
- **The routing of record** (18:10:21, late — §7): 13 matched rows, 8 names, 35 blocks cut (`docs/reports/LK-routing.md`).
- **The literal sweeps**: before recon 1 (`logs/litsweep_dev.tsv`, 17:52: 29 LOST, 9 GAINED) and on the candidate
  (`logs/litsweep_c3.tsv`, 19:12: the literals of 32 edited files, 43 LOST, 1,006 GAINED — 268 of them the routing record's own
  words); every LOST row read at its holder: a gate repaired in §5, a holder computing its own label (`check_fh`'s *the
  full-bag panel*, a name it gives where a rune landed), or an absence pin. **The pin sweep** read 2,607 pins: four rows, three
  the repaired gates' HEAD pins and `test_batch_bg`'s `var keep`, whose slice (`_gain_faith` to `_conviction_growth`) does not
  reach the restart question's button.
- **Recon 1** (HEAD's whole battery on LK's game edit, `lanes/dev` frozen first, 17:53:36 to 19:09:22): fourteen red targets
  and `check_de` 881 / 16, the dev freeze held (1,466 files, none differing); every red repaired to intent (§5).
- **The four repairs** (P1–P4, launched 18:34:56 to 18:42:04, arrived 18:46:43 to 18:55:30), each on its own lane, each lane's
  game scripts hashed to the candidate's.
- **The new gate**: `check_lk` 67 / 0 (17:59), then 69 / 0 with §4's keys arm (the reader's H1) and its words arm (18:34:12), and 69 / 0 on the final
  build; HEAD's code 27 / 12.
- **The controls** (`tools/ctl_final_lk.sh`, `logs/ctl_final/`): ten, each an injection on its own clone of the final candidate,
  each read by its FAIL text — K1 Done keeping an undecided rune, K2 the bag's window see-through, K3 the map's Restart at one
  press, K4 the cache row's *on their card*, K5 Done reopening for an undecided pick (held by `check_lj` §3, not `check_lk`: §7),
  K6 the NEW ABILITY row naming nobody, K7 the empty cache row unlabelled, K8 the fight's question letting keys through, K9 the
  two questions' words apart, K10 the fight's rune drop paid with no row. All ten read red as their prediction said, at 19:29:02 on the candidate of 19:24:44 — K1 `check_lk` 69 / 3, K2 69 / 1, K3
  67 / 1 (two arms after it skipped), K4 69 / 1, K5 `check_lk` 69 / 0 and `check_lj` 112 / 2 (§3, §3b), K6 `check_ea` 396 / 5 and
  `check_eh` 312 / 12, K7 `check_fm` 84 / 1, K8 and K9 69 / 1 each, K10 `check_hk` 132 / 4, `check_hr` 103 / 2 and `check_ho` 180 / 1.
- **The HEAD arms** (`lanes/head_rp`, HEAD's game code by md5): each repaired pin reads red on HEAD — `check_id` 240 / 1 §2,
  `check_lc` 102 / 2, `check_ea` 396 / 1 §0, `check_lf` 13 / 1 §1 (*says +-1 gold*), and `check_lk` 27 / 12.
- **Recon 2** (the whole battery on the build of 19:17:34, `lanes/r2` named as recon 1's lane, frozen first; predicted at
  19:17, `report/PREDICT_recon2.md`): 20:32:50: every target green but `check_iu` §8 — LK's routing record said its third list was empty in
  prose and never with the word *NONE* (*neither a list nor said to be empty*), a risk its prediction named; the list opens
  **NONE.** now, as JG's did, and `check_iu` read 186 / 0 on the build of 20:33:40. `check_de` 885 / 1 (that one); `check_lk` 69,
  `check_ku` 88 and `check_kv` 40 on recon 1's user folder; `check_ct_map` 83 / 0; the freeze held (1,468 files, none differing). Its tree predates FOUND AT LK items 7, 11 and 12, the fresh reader's mends
  and the routing's *NONE*; subset 3 and the run of record are the first batteries over them.
- **Subset 3** (every battery target but `check_de` and the harness runs, 213, dealt over three clones of the build of 20:33:40;
  its prediction `report/PREDICT_subset3.md`, last written 20:33:54, before the first target at 20:33:59): 213 of 213 targets green at their rows, no Parse Error or SCRIPT ERROR (20:33:59
  to 21:08:52) — as predicted; `check_ku` 88 and `check_kv` 40 on the two clones whose user folders hold all three files.
- **The run of record**: `lanes/b1` (*Dawn of Decay IA final*, built 21:09:35, frozen to `lanes/b1.md5`, 1,468 files),
  21:09:51 to 22:24:49, `logs/run.out`: every suite and gate green with no throw, the run harness 22 / 382 / 8, `check_map_screen`
  complete, `check_ct_map` 83 / 0, `check_lk` 69 / 0, `check_iu` 186 / 0, `test_batch_bm` 800 / 0, `check_kv` 40, and **`check_de`
  885 / 0** — as its prediction (`report/PREDICT_RUN.md`, written before the launch) said.
- **The read-back**: (`tools/readback_lk.sh`, 22:25:02): the tree 1,468 files frozen, 1,468 after, none differing; the player's
  files 92, none differing; the user folders 625 → 625; the boot the same.
- **The listing**: `tools/listing_lk.sh` (its prediction first, `logs/lst.pred`), on a clone of the frozen tree with this report in,
  named *HZ recon*: the 46 gates that list `docs/reports` or read the newest report (LJ's population; `check_lk` names it only in
  a comment), each at its run-of-record count, 0 failures, no Parse Error or SCRIPT ERROR; `check_jt` lists 221 reports, the newest
  this one, and `check_jr` holds 296 documents at zero.

## §9 — THE READERS

- **The blocks' reader and the new text's reader, one reader** (`report/reader.md.arrived`, 18:27:57; late — §7): the routing's
  35 blocks read whole, and every sentence LK wrote, on `lanes/shot` as the brief of 18:11:38 left it. Its blocks: LJ's WHERE and RULINGS OWED stale (mended
  in the state edits), `check_parse`'s row owed (293), the look-list's THE MENUS answered. Its new text: **2 HIGH, 10 MEDIUM and
  16 LOW**, each tested at source. The HIGHs: the fight's restart question let the keys through to the fight behind it (FOUND
  AT LK item 1), and the bargain's rune named the class and gave the card no foot (item 2). Mended: every MEDIUM (M10 by moving
  `_award_ability_picks`' own doc comment back above its function, past the LK §1 block that had split them), and every LOW
  but three: L11 is answered by this report's NEEDS A RULING, and two were left — L14 (the restart words copied in two files;
  `check_lk` §4 and K9 hold them equal) and L16 (`CLAUDE.md`'s *which the arrival tail opens for it* holds: the walk opens the
  screen that carries the row). L8 was true on the tree it read and mended after its reply (the Lantern's line joined with a
  line break, and joins with *;* now; `check_lk` §1 holds that no row breaks); L3 was mended whole (both *(the bargain)* tags go).
- **The close-read** (`report/close_read.md.arrived`, 19:00:13): LK's candidate state against HEAD's and LK's finished work.
  The third list **0 / 0 / 0**: no block outside the routing's cut made stale by the menus. Outside the lists, six code comments
  naming the gone windows (`map_screen.gd`, `run_sim.gd` three times, `events.gd`, `runes.gd`), mended with two beside them;
  `runes.gd`'s *both SCREEN DRAWS (the loadout panel and the hero sheet)* is left for LN (FOUND AT LK item 9). The archive
  census: five blocks movable of fourteen read (7,003 B), against the 0.6 KiB LK's supersession row needed; LK moved one,
  FOUND AT HR's first bullet (1,098 B; a short one stands in its place), and left four for the next batch, two with a hold to weigh first — GM's RULINGS OWED is
  named by a record a gate may read (`JT-floor-catches.tsv`), and *Carried, with measurements attached* by an index row
  `check_iv` §6 holds. The index:
  188 stamps recomputed, none stale; LJ's row's triggers (MEDIUM) and KR's (LOW) mended; FY §1's (LOW, before LK) left (item 8).
- **The repairers** (P1–P4, `report/repairs/`): each reported its count attributed against HEAD's row, its census needles
  unmoved, its arms not inverted, and each ran its own control; P1 and P3 found the two vacuous HEAD arms (item 4) and P3 the
  copied card reader (item 6). P4 noted that Done reopening for a no-room row brings back a pick left undecided on the first
  screen — as the code's comment says, and as LJ's walk does for every pick.
- **The positional readers** (A, B and C, `route/positional_lk_a.tsv`, `_b.tsv` and `_c.tsv`; *they checked that every test which
  reads a fixed spot in the code still reads the right thing*): the chain (`pos_select` to `pos_width`, LJ's tools, on `scratch/read_c`, the candidate of
  19:43:47) cleared 146 of the 489 reads — 16 by window, 235 by hunk, 12 by occurrence — and sent 343 to three readers (115,
  115 and 113; `route/pos1/reader_a.tsv` to `_c.tsv`), each emulating its reads on HEAD's tree and LK's: **144 STANDS, 143
  LINE-SHIFT, 55 IN-PLACE, 1 OFF-SUBJECT and 0 UNPORTED**. The line shifts are LK's blocks pushing what follows them (`battle.gd`
  +64 after the restart question, +202 after the card's block; `master.html` +5); the in-place reads now meet LK's own text (the
  stamp, the newest heading and archive cut, `check_lk` in the populations). The OFF-SUBJECT read is `test_batch_bm`'s NEGATIVE
  4, repaired (FOUND AT LK item 12); the soft spots the three named are item 13.
- **The fresh reader** on the assembled report: `report/fresh_reader.md.arrived`, 19:41:54, on draft 1 (`report/LK.fresh_read_copy.md`): **3 HIGH, 13 MEDIUM and 15 LOW**,
  each tested at source and mended. Its HIGHs: the positional reads were missing (§7 — run since); §9 misrecorded two of the
  first reader's LOWs (L8 was true on the tree it read, L3 mended whole); and the survey's fourteen shots were not of the menus
  after a fight — probe 2's eight were. Its MEDIUMs included a quoted string the candidate no longer has (*crest runes*, now
  *in the bag*), a function that does not exist (`battle._on_menu`), the dim §1 said was gone, the first lane edit (by 17:42,
  not 17:49), recon 2's tree predating the last mends, the rulings' count (six, not five), a normal fight's card *not driven*
  where three gates read its drop row, `check_gs`'s baseline note (*stay sixteen*), the state's own list of what LK archived
  (seven of eight), and `CLAUDE.md`'s new rule for LK's call, unnamed here and unqualified in LJ's bullet. The state, the
  archive, `baselines.json`, `CLAUDE.md` and the routing record took their mends in the build of 19:43:47.

## FOUND AT LK

Each was found by LK's own work — its readers, sweeps, repairs and controls, or HEAD's gates run on its code — and each is
fixed in this batch unless it says otherwise.

1. **THE FIGHT's RESTART QUESTION LET THE KEYS THROUGH** (the reader's H1). `battle._modal_open()` asked about the hint, the
   glossary and the forfeit's question, not LK's new restart question, so under it a hotkey cast, and after a won fight Space
   pressed the card's button behind it. It holds `_restart_panel` now; `check_lk` §4 reads a key under the question, and K8,
   which takes the question out of `_modal_open`, reds it. **The fight's settings window has the same gap, at HEAD and here**:
   it is drawn as a dim and a panel that no member holds, so `_modal_open` cannot see it, and the keys act under it (the dim
   stops the mouse). Not fixed: it is a menu in a fight, LL's. The map has no key handler, so its new Settings window has no
   such gap.
2. **THE BARGAIN's RUNE NAMED THE CLASS AND GAVE THE CARD NO FOOT** (the reader's H2). `Run.claim_reward`'s rune line named
   its hero by `String(looter["key"]).capitalize()` and did not count as a pick, so a card whose only pick was the bargain's
   rune named a class where every other line names a spec and never said the pick opens on the map. It names him by `nameplate`
   and carries `"pick": true`.
3. **THE ZONE BOSS's CARD HAD NO RECOVERY LINE** (the reader's M1): `Run.clearing_heal()` ran and the card did not say so. Every
   card's lead is *"+N gold · the heroes recover N%."* now.
4. **TWO HEAD ARMS COULD NOT FAIL ON LK's BUILD** (P1, P3). `check_hk` §1b–§1d asked that a card *not* contain *RUNE DROP:* —
   a row's label has no colon, so the absence held whatever the card said; §7's elite and boss counts read the same way; and
   `check_if` §3c's sweep read no row from the crest's panel and passed on the other two. Each absence is paired now with a row
   that must be there (RUNE CACHE, *The way is open.* with ABILITY UPGRADE, NEW ABILITY; ten of ten cards found; every panel a row).
5. **A NEEDLE THE LITERAL SWEEP CANNOT READ** (recon 1's unpredicted red): `check_lf` §1 found the card's gold with a regular
   expression, *\\+(\\d+) gold\\. The heroes recover*, whose escaped dot matches no literal in the code, so the sweep that
   predicts which pins a text change moves never saw it. It reads the new lead now. Any gate that finds player text by a
   pattern is outside the sweep's reach; the battery found this one.
6. **ONE CARD READER, WRITTEN SEVEN TIMES** (P3's note): reading the card's grid as *LABEL: line* was written into the
   repairs of `check_ea`, `check_eh`, `check_fm`, `check_hk`, `check_ho` and `check_hr` and into `check_lk` — the *helper
   copied between gates* `docs/instrument-rules.md` warns of. `gate_fixture.gd` holds it once (`card_rows`,
   `card_lines`) and the seven call it. One of the copies, mine in `check_ea` and `check_eh`, joined a line to the next row's
   label; the shared one pairs only a grid's own two cells.
7. **`check_lk` THREW ON HEAD's CODE**: its words arm read `String(_screen.get("RESTART_TITLE"))`, and HEAD declares no
   restart question, so the gate stopped at §4 with a SCRIPT ERROR and printed none of §4's reds. `_const` returns an empty
   string for a constant a screen lacks — not `str()`, which reads *<null>* on both sides and would pass. HEAD's code reads
   27 / 12 now.
8. **FY §1's INDEX ROW NAMES WORDS ITS BLOCK NO LONGER HOLDS** (the close-read's LOW, before LK): *Deflection, Enemies Look
   Past You, name sweep, RUIN_FLOOR 8, Ruin step, avatar_ruin* were archived with the block's matter. A search on them finds the
   row and not the text. Not fixed: no batch's subject meets it, and the row's other triggers still find the block.
9. **A CALLER CLAIM NOBODY HAS CHECKED** (the close-read): `scripts/runes.gd` says *both SCREEN DRAWS (the loadout panel and the
   hero sheet)* call one helper; since LJ the loadout panel is the hero window. Not fixed: the hero sheet is LN's, and LN reads
   the callers.
10. **S2-125's *why* COUNTED FIFTEEN** where `check_gs` §4 counts sixteen door calls now (the bag's tiles ask twice, the no-room
    row's newcomer once and its held tiles twice). The needle stands; the *why* in `IU-rules-census.tsv` is mended.
11. **THE STATE's *GAME FILES THAT MOVED* LEFT OUT A CODE CHANGE** (found in assembling this report): it said *two comments in
    `scripts/run_state.gd`*, where item 2 changed `claim_reward`'s code and the close-read's mends touched three more files.
    It names all six now.
12. **A FIXED WINDOW STOPPED SHORT OF THE CARD's FIRST ROW** (positional reader C, read 394): `test_batch_bm`'s NEGATIVE 4 reads
    1,800 characters of the victory branch from `var node_type := …` and asks that no code line says *talent*. At HEAD the slice
    ended on the bargain's award; LK's card build put `var rows`, a comment and the bargain's row below it, and the slice ended
    at `var merchant_owed` — green, and blind to the award it was widened (at LF) to read. It reads 2,200 now and ends on the
    bargain's row again; with *talent* planted in that row's code, LK's copy reads red and HEAD's green (800 / 1 and 800 / 0).
13. **WHERE THE READS ARE THIN** (*places where a test could be fooled by a later change; none fails today*): the positional
    readers' soft spots, none fixed. **`check_gw` §2 stands at its ceiling, 96 of 96**, so the next gate that hand-sets a hero
    field reds it; two of the state's index rows are exactly 400 B against `check_is` §5's *> 400*; `test_batch_bn`'s 700-
    character window has 9 to spare and `test_batch_ce`'s 26, `test_batch_bo`'s 2,600 now 442, `test_batch_bt`'s slice 3,750 of
    its 4,000; to-next-function windows now take in LK's constants (`_show_end` the `SPOILS_*`, `_on_burger` the `RESTART_*`,
    `check_ir`'s `_on_node_pressed` LK's restart block), none holding a needle; `check_hk` §1e's pin carries the code's exact
    indentation; `check_gs`'s new `_road_foot` reads a tile's second label (a third makes it fail loudly, not misread); in
    `check_if`, the scroller reader `_sequence` is reached only through a fallback no panel takes, and the new head-note skip
    also leaves the Runes tab's two head notes out of its sections (§3c's capitals filter dropped them at HEAD too); and the
    census of record's descriptions are stale for some twenty reads re-pointed since IT, which the readers judged by the
    gates' current code.

## NEEDS A RULING — THE MENUS AFTER A FIGHT; FOUR RULINGS OVERTURNED AND ONE CALL OF LK's OWN

None is a figure. Each was built as the designer's *clean up the rest of the menus* asked; its way back is in LK's RULINGS
OWED, numbered as the state numbers them:
1. The victory card in rows, every hero by his spec, one foot line for every pick — or the paragraph back.
2. No room is a row of the picks screen, **overturning CT §3** (the pouch's offer in its own window, one at a time), **HK §2**
   (the full holding's own window) and **the arrival walk's tail that opened them** (IB, KD) — or the two windows back.
3. **LK's own call: a no-room row still undecided at Done is left on the road**, the row saying so in orange before Done is
   pressed. A pick left waits because a hero can owe one; a potion or rune with no room cannot wait without the pouch or the
   holding holding more than its cap. The other branches: Done waits until every no-room row is decided, or the newcomer waits
   on the map — which moves a cap, and caps are balance, parked. Either way back amends `CLAUDE.md`'s *A DROP WITH NO ROOM IS A ROW
   OF THAT SCREEN, AND DONE LEAVES AN UNDECIDED ONE ON THE ROAD* and the exception it puts on LJ's *every row left undecided stays owed*.
4. One door to the Crest and the bag, one click to wear or take off, **overturning HK §4 with IF §3** (the bag's panel, its
   Equip, Unequip and Swap) — or the panel back.
5. Restart Run asks first, *Exit to Main Menu* on both menus, Settings on the map's — or one click.
6. Not taken, and open: the bargain, the settings, the relic shelf, the main menu and the talents; LL, LM and LN next.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

No gate. No arm is retired: the vacuous arms of FOUND AT LK item 4 are paired, not removed, and every gate that read the
gone windows is re-pinned to what replaced them (§5).

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LK ran Lane A's floor (`docs/instrument-rules.md`), the
   routing of record, the push check and the opening readings late (§7, §8): the routing of record, the blocks' reader, the
   premises read at source, the literal sweep, the documents replayed from HEAD behind a hash guard, the new text's reader and
   the close-read, two recons, a new gate (`check_lk`), the positional reads (late, §7), the controls, the fresh reader on the assembled report, the pre-run,
   the landing and the two ceiling readings.
2. **What was decided, and what is out of scope** — the menus after a fight cleaned up as the designer's *clean up the rest of
   the menus* asked (the card in rows, no room a row, one door to the Crest and the bag, Restart asks), overturning CT §3, HK
   §2, HK §4 with IF §3 and the arrival walk's tail; LJ's four rulings kept (*these menus are perfect*). **Out of scope at LK**:
   every figure (balance parked); the menus in a fight (LL), the road's shops (LM), the run's start and the hero sheet (LN).
   **Still open, the designer's**: LK's RULINGS OWED (each overturn's way back, and item 3, LK's own call); LJ's item 5; LH's
   items 4 and 5; LG's items 2 and 5; LF's items 1–6; LD's items 1–5 (bounties); KJ's RULINGS OWED items 1–8; the readings KK to
   LD and LF's to LK's (their RULINGS OWED); the look-list rows open, AFTER A FIGHT among them. **Parked by the deferral**: KQ's three questions,
   KP's two, GU's two prices and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LK.md`); the survey's shots and inventory (LK's
   work folder, `scratch/shots/`, `report/menu_survey.md.arrived`); the four repair reports and the two readers (LK's work
   folder); every fact about the code as a file and a function (THE RECORD's FACTS, §1–§4).
4. **The open questions, both branches decided** — LK's item 3 is decided both ways in NEEDS A RULING; every overturn is built
   and its way back named. **The next batch is LL**, the menus in a fight (the fight's settings window and its keys among them,
   FOUND AT LK item 1), then LM and LN, unless the designer's play of LK says otherwise.
5. **The room** — `CLAUDE.md` 551,425 B, 41.50 KiB under its 580 KiB; `docs/state.md` 531,917 B, **0.55 KiB
   under its 520 KiB** (LK archived 3,973 B). The next batch archives before it writes: the close-read's four other movable
   blocks (`report/close_read.md.arrived` in LK's work folder, list 2) are where it starts.
