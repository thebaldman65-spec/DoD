# Batch LL — The Menus in a Fight

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after playing LJ's build the designer wrote **"these menus are perfect. lets
clean up the rest of the menus in the game to make them sleeker and more intuative"** (11 December), and LK's decision split
*the rest of the menus* into four batches by where the player meets them — LK after a fight, **LL in a fight**, LM the road's
shops, LN the run's start and the hero sheet. After LK landed the designer pressed **"Start LL"** (`RECORD_LL.md` in LL's work
folder, verbatim). LL took the screen a player sees every turn and made it work the way LJ's menus do: the cards in view, the
whole text one point away, one click to act, one way out (`DECISION_LL.md`). **No question was put back** (`CLAUDE.md`'s *DO NOT
ASK*), and balance stays parked by the designer's word (1 December, after KQ): **no card, price, cooldown or count moved.** LL
declares **Lane A**: it replaces the bar every fight gate drives and overturns two standing rulings.

**THE VERDICT: BUILT, AND THE RUN OF RECORD HELD EVERY LINE** — the whole battery on the frozen final tree, every target
green, `check_de` 889 / 0, the tree and the player's files unchanged after it.
- **The cards in view** (§1): the *Abilities ▾* dropdown is gone. At a hero's turn every card lies face up in a tray at the foot
  of the screen, up to seven to a row: the basic attack first, the cards in hotkey order, then Items and Resolve, and Empower or
  Overdraw for the hero who holds it. Each tile is the card's name over one line — its key, its price and, while it cools down, the turns left. One click
  casts, then asks for a target. Pointing at a tile shows its whole text in a box above the tray. A long list pages as it did.
- **One picker** (§2): Items, Resolve, a companion's call and Called Shot's spot open one panel at one place, above the tray's
  left half — a title in capitals, one line of keys (*Tab cycles · Space picks · Esc closes*), rows of one size, each row's words
  in the box beside it. Resolve and Called Shot take Tab and Space now, and Called Shot's closes by key.
- **A target line** (§3): while a target is chosen, a line where the tray stood names the card in capitals (*POWERSHOT — CHOOSE A
  TARGET*), says the keys, and holds Cancel.
- **Esc cancels, as on every other screen** (§4): it closes a picker, backs out of a target, cancels a skill check, and closes
  the ☰ menu's windows. X still works; every label says Esc. **The fight's Settings window now holds the keys**: a card's
  hotkey no longer casts under it (a gap LK's report found).
- **What it does not do**: no card's words, price, cooldown or count moved — the tile holds the very text the old list's button
  built; the turn bar, the plates, the log, the skill check's bar (but its Cancel, which says Esc now), the orientation cards and
  the card after a fight are untouched; the road's shops and the run's start come next, in batches of their own.

## IN PLAIN WORDS

- **On a hero's turn** the cards are laid out at the bottom of the screen, like a hand. Each shows its name, and under it the
  key that casts it, what it costs and, while it cools down, the turns left. Click one, then click a target. Rest the mouse on a card to read all of
  it in a box just above. A card you cannot use right now (too costly, cooling down, or refused)
  is dimmed.
- **Items, Resolve, a companion and Called Shot's spot** all open the same small panel in the same place. Tab moves down it,
  Space picks, Esc closes; the row you are on is gold and its words show beside it.
- **When the game wants a target**, a line at the bottom says which card is waiting and how: *POWERSHOT — CHOOSE A TARGET*.
- **Esc backs out** of a picker, a target, a skill check or a ☰ window, the same as on the map and the menus. X still works for anyone used to it.
- **Settings in a fight** no longer lets a key press reach the fight behind it.
- **What did not change**: what any card does or costs, the turn order, the plates, the log and the skill check itself.

## THE RECORD's FACTS, CHECKED AT SOURCE

- **The designer's words** were said in this conversation on 11 December and are copied verbatim into `RECORD_LL.md`.
- **The bar** (`scripts/battle.gd`, `_show_actions`): at HEAD the basic attack's button, then a button reading *"Abilities ▾"*
  (`menu_btn.text = "Abilities ▾"`) that opened a list in a `PopupPanel` upward from itself (`_open_ability_popup`, HU §1), then
  *[Alt] Items* and *Resolve*. A card's words lived only in its button's tooltip, which Godot draws without wrapping.
- **The four pickers**: Summon (`_open_summon_picker`), Called Shot (`_open_called_picker`, `_called_picker.position =
  Vector2(480, 430)`, *"CALLED SHOT — pick your spot"*), Items (`_open_item_picker`, *"ITEMS —  Tab cycles · Space uses · X
  closes"*) and Resolve (`_open_resolve_picker`, *"RESOLVE %d of %d —  one call a turn · X closes"*) — three places, two title
  sizes; Resolve's and Called Shot's took no Tab or Space, and the X handler in `_input` closed no Called Shot picker.
- **The target step** (`_pick_target`): a lone button, *"✕ Cancel (X)"*, at `Vector2(588, 568)`, and nothing saying what the
  click was for.
- **The cancel key**: X since Batch 7 (*"X-cancel"*, 2026-07-11, `DoD-archive/changelog-archive.html`); every other screen
  takes `ui_cancel`, Esc.
- **The Settings gap** (FOUND AT LK item 1): `_modal_open` asked about the hint, the glossary, the forfeit's question and the
  restart question; `_open_settings_overlay` drew a dim and a panel no member held, so the keys acted under it.
- **The rulings LL overturns**, each named in LL's RULINGS OWED with its way back: **HU §1's list that opens upward from its
  button** (its pager kept: `CLAUDE.md`'s *A LIST OF CARDS PAGES; IT NEVER SCROLLS* stands) and **Batch 7's X as the fight's
  cancel key** in its labels (the key itself kept beside Esc).

## §1 — THE CARDS IN VIEW

**What was built** (`scripts/battle.gd`): `_show_actions` no longer builds a list to open. It lays every entry of the page as a
tile in `action_box`, now a `GridContainer` of at most `CARD_COLS` (7) columns, its rows kept even (`_place_tray`: eight tiles lie four and four), and centres the tray with its foot at `TRAY_FOOT` (712)
(`_place_tray`, `_tray_top`). The order is the list's: the basic attack first, every row of the page in hotkey order (the
companion's call on W for a Hunter who has one), the pager's three tiles when the list overflows a page, then **Items** and
**Resolve**, and **Empower** or **Overdraw** for the hero who holds it.

- **A tile is the old button, laid differently.** Each card's tile is the button `_ability_popup_button` builds — the one builder
  every surface of the list used — handed to `_card_tile`, which draws its own name (12) and a foot line (10) over it and sets
  its text clear. So a card's gate lines, its price through `_eff_cost`, its cooldown, its greyed state and its refusal are the
  builder's, unchanged; `_ability_popup_button`'s body moved only its signature (`_popup = null`) and its press, which goes
  straight to `_on_ability_button`. **The foot line** (`_card_foot`) is the key (`_hotkey_name`), the price and, while the card cools
  down, *CD n*, joined by *·*: *E · 25 Mana*. A tile is `CARD_W` × `CARD_H` (118 × 40); a dark one is drawn at `CARD_DARK_ALPHA`.
- **The words one point away.** `_card_tile` moves the button's tooltip into the meta `card_text` and empties the tooltip, so no
  native tooltip (which does not wrap) is drawn; pointing at a tile shows its name and that text in **the detail box**
  (`_build_card_detail`, `_card_detail_show`): a panel at `DETAIL_X` (648), its text `DETAIL_TEXT_W` (316) wide and wrapped,
  its foot `DETAIL_GAP` (8) above the tray's top — so it covers no tile; while it shows it stands over the field's right half,
  where an enemy may stand. **It is as tall as its words**: `_detail_lines_h` takes each label's own wrapped lines at its line
  height and line spacing (a font's string size left the spacing out, and a long card's last lines ran past the box — the
  outside reader's M4), and its top never leaves the screen. `_card_text(c)` is the reader door for gates that read a tile's words.
- **The tray clears the plates.** At most seven tiles lie in a row (862 wide, between the heroes' plates, which end at 180, and
  the enemies', which begin at 1074), and the rows are kept even — a row of eight, 984 wide, ran under both (the reader's M5).
- **One click.** A tile's press is the card's: `_on_ability_button`, which hides the detail box, names the card for the target
  line (`_target_what`) and hands it to the turn. The tray hides, as the bar did.
- **Paging stands** (HU §1, `CLAUDE.md`'s *A LIST OF CARDS PAGES; IT NEVER SCROLLS*): `BAR_PAGE_ROWS` and `_bar_pages` are
  as they were, and `_turn_bar_page` keeps its paging and no longer reopens a list; `_bar_pager` returns three tiles (*◂ Prev*, *n of m*, *Next ▸*) where it returned a row, and
  the tray reopens on the page it last showed for that hero. In normal play the cards fit one page.
- **The companion's tile reads *Summon ▸* or *Swap ▸*** with the foot *W · a companion* — *Summon Companion ▸* does not fit a
  118-wide tile (LL's call, LL's RULINGS OWED 5).

**Seen** in LL's pictures of the finished build (`scratch/shots/n2_*.png` in LL's work folder, taken after the outside
reader's fixes): a Hunter's turn with a companion to call, six tiles in one row (*Quick Shot*, *Summon ▸*, *Powershot*, *Snare Trap*, *Items*,
*Resolve*); the detail box over Snare Trap, the longest words, inside its padding; each picker with its first row lit; the
target line. The first pictures (`n1_*`) show the build before those fixes.

## §2 — ONE PICKER

**What was built**: `_picker_panel(title, color)` makes the one panel — `PICKER_W` (280) wide, a title in capitals, the line
`PICKER_KEYS` (*Tab cycles · Space picks · Esc closes*), then the rows — placed by its own `resized` so its right edge is
`PICKER_RIGHT` (632) and its foot is the detail box's (the tray's top less `DETAIL_GAP`), above the tray's left half, never under
the detail box. `_picker_row` makes every row `PICKER_ROW_W` × `PICKER_ROW_H` (256 × 30) at 13, moves its tooltip into
`card_text` and wires its hover to the detail box. `_cycle_rows` lights the next live row gold and reads it in the box.

- **Items** (*ITEMS — USING ONE DOES NOT END THE TURN*), **Resolve** (*RESOLVE n OF 150 — ONE CALL A TURN*, in Resolve's colour),
  **Summon** or **Swap**, and **Called Shot** (*CALLED SHOT — PICK YOUR SPOT*) each open through it.
- **Every picker takes the same keys.** Tab cycles (`_on_tab_pressed`: Items, Summon, Resolve, Called Shot, then targets), Space
  picks (`_confirm_resolve_idx` and `_confirm_called_idx` are new beside the summon's and the item's), Esc or X closes — Called
  Shot's picker had no key to close it at HEAD.
- **One open at a time, and they open alike.** Each picker's door closes the other three (the four stand on one place; two open
  at once let the keys reach the one underneath — the reader's M2; FOUND AT LL item 2 says what HEAD's doors closed); each opens with its
  first live row lit and read, as Items and the companion's call always did; and the row's words leave the detail box with the
  picker, however it closes (M3).
- **Called Shot's spot**: a card pressed while its panel stands closes it (the reader's H1 — left open, it took Tab and Space from
  the target, and Space stored a spot the next Called Shot fired without asking), and a spot chosen and then backed out of at its
  target is forgotten when the tray is laid again (`called_mode` cleared in `_show_actions`), so the next Called Shot asks again.
- **What a row does is unchanged**: the item's use, the Resolve call's price and refusal, the summon's cost and greyed state, the
  Called Shot spot's mode — each row's press is the call it was.

## §3 — A TARGET LINE

**What was built**: `_pick_target` puts up `_target_line()` where the tray stood — a panel centred on the screen with its foot at
`TRAY_FOOT`: the title *POWERSHOT — CHOOSE A TARGET* (the card, item or call in capitals from `_target_what`, or *CHOOSE A
TARGET* alone where nothing named it), the keys `TARGET_KEYS` (*Click one, or Tab and Space · Esc cancels*), and *✕ Cancel
(Esc)*. It is freed when the target is chosen or cancelled. `_target_what` is set where `_player_turn` receives its card (both of its `await _ability_picked`), by
`_on_ability_button`, `_use_item` and the Resolve call that asks for a hero (Rise Again), and cleared when the tray is laid
again (`_show_actions`) — so a card that asks two or three targets keeps its name on each, and the eleven callers of
`_pick_target` changed nothing.

## §4 — ESC CANCELS, AND THE FIGHT's SETTINGS HOLDS THE KEYS

**What was built** (`_input`): the cancel branch takes `ui_cancel` (Esc) beside `KEY_X`, and closes, in order, Called Shot's
picker, Resolve's, the item's, the summon's, a cancellable skill check, then a target. **Before** the `_modal_open` return, Esc
closes the ☰ menu's open window through `_close_menu_window` — the restart question, the forfeit, Settings, the glossary, each by
its own way back — so under a window Esc is that window's Back and reaches nothing behind it. The once-ever orientation cards
close by their own button, as before.

- **Every label says Esc**: the skill check's *✕ Cancel (Esc)* (108 wide), the target line's, the pickers' key line, the item
  tile's hover (*Alt opens · Tab cycles · Space picks · Esc closes* — one verb for Space in every picker's key line; the companion tile's own
  words still say *Space summons*, left for LM). The comments that
  named X say Esc.
- **The fight's Settings window holds the keys** (FOUND AT LK item 1; the code's *BATCH LL §5*, `check_ll` §5): `_open_settings_overlay` keeps its panel and dim in
  `_settings_panel` and `_settings_dim`, its close frees them, and `_modal_open` asks about `_settings_panel` — so under it no
  hotkey casts and Space presses nothing behind it.
- **Tab no longer opens a list** — there is none; its other duties stand.

## §5 — THE GATES

*In plain words: the tests were updated to the new screen; nothing in this section needs a decision.* Every gate HEAD's
battery read red on LL's code (the pre-run and recon 1, §8) was repaired to intent — `check_hu` §1 and `check_lb` §4 re-pointed
from the gone list to the tray and the one picker, `check_id` by fixing LL's own game (a second line wrote the upgrade's mark) — each
row's count unchanged against HEAD's. **None was deleted, no threshold moved and no arm was inverted.**

**The new gate, `check_ll`** (63), drives the fight's menus on a real battle at a hero's turn: §1 no list to open anywhere in the
fight's interface and every card of the page a tile in hotkey order — the basic first, wearing Q, then Items and Resolve —
`CARD_W` × `CARD_H`, no tooltip, each holding the very text, lit state and name `_ability_popup_button` gives it, the tray's foot
at `TRAY_FOOT`, a full row of `CARD_COLS` clear of both sides' plates and the rows kept even; §1b pointing at the tile with the
longest words reads its name and whole text in the detail box above the tray, which covers no tile, the words inside the box by
the label's own measure, and leaving hides it; §1c one press hands the card to the turn and the tray hides; §3 the target line names the card in capitals,
says its keys and Esc, stands at the tray's foot, and Esc backs out to the cards; §2 Items, Resolve, Summon and Called Shot each
open the one picker — its head a title in capitals over the line of keys, rows of one size with their words in the detail box,
all four at one place — Tab lights a row and reads it, Esc (X for Summon) closes and the row's words leave with it, Space pays a
Resolve call; §2b each picker's door shuts the other three, in all twelve orders; §2c a card clicked shuts Called Shot's panel
with no spot chosen, and a spot chosen and backed out of is forgotten; §4 Esc closes the
restart question, Settings, the glossary and, where the fight allows one, the forfeit, and then no window holds the keys; §5 under the fight's Settings a
card's hotkey casts nothing (its premise first: no window held the keys before it opened); §6 the player's files. **HEAD's code
reads it 54 / 46, every section red but §6.** Thirteen controls (K1–K7, K10–K15, §8) each red it by the FAIL text predicted.

**The repaired gates.** Two gates read the retired list and were re-pointed to intent, each at its row; a third caught a defect
of LL's own, fixed in the game. One row moved for the new gate, not a repair: `check_parse` 293 → 294. Each repair is proved by a control with two arms (§8: the same defect injected into LL's game
with the repaired gate, and into HEAD's game with HEAD's gate, reds the same lines).

| gate | HEAD → LL | part | what the repair re-points |
|---|---|---|---|
| `check_hu` | 107 → 107 | §1 | its instruments read the tray, not the list that opened upward: the page's rows are the tiles after the basic's whose press hands `_on_ability_button` a card (or opens the summons), the pager its three tiles bound to `_turn_bar_page` with the marker between, a row's place its own rect on the screen, a refused card's words the detail box's (`_card_text`); every assertion and message stands |
| `check_lb` | 62 → 62 | §4 | a Resolve row's words read through `_card_text` (the detail box's), where its tooltip held them |
| `check_id` | 240 → 240 | — | unchanged: §3a counts the lines of `battle.gd` that write ↑ — `_card_tile` wrote it in a second line (the player saw one mark: the button's own text is drawn clear). **The game was fixed**: the tile reads the two characters `_mark_upgraded` put on the button, which stays the one line that draws it (ID §3) |
| `check_ll` | new, 63 | §1–§6 | the new gate (above) |
| `check_parse` | 293 → 294 | — | one script more to parse, `check_ll.gd` (the row a new gate moves the same day) |

## §6 — THE STATE AND ITS ROOM

LL's RULINGS OWED opens the queue and takes the core's row: its six items are the cards in view (HU §1's dropdown overturned,
its pager kept), the one picker, the target line, Esc (Batch 7's X overturned in its labels, the key kept), **the companion's
tile named *Summon ▸* or *Swap ▸* (LL's own call)**, and what is not taken, each with its way back. **LK's RULINGS OWED keeps all
six items open** — the designer's *Start LL* said nothing of them — and takes a row of its own (triggers from its own words:
*victory card, no room, Crest and the bag, Restart Run asks, Exit to Main Menu, left on the road*); its item 6 no longer names LL
as next. The look-list takes **IN A FIGHT** above LK's row. **For room, three closed pieces are archived word for word, 2,758 B**
(the close-read's census at LK named them): THE CLERIC's MANA RATE's paragraph on the first clean playthrough (its bars
re-taken at IW, its dry figures not, JN §0's cut answering it; a one-line stub stands), GU's item 1's two readings *as GU left them* (ruled in GV's
brief; the ruling stands, and now names the two cards and `docs/reports/GU.md` §1a, so its row's triggers stand),
and GM's RULINGS OWED whole (its one item settled for the eight and kept, in its head's own word; its row goes, and FOUND AT
GL's first bullet, which pointed at it, says GL's five stay open and GM's ruling 1 is in the archive since LL; GL's row takes
GM's trigger *cards leaving with an engine*). LK's report left GM's block with a hold to weigh — a record a gate may read names it
(`docs/reports/JT-floor-catches.tsv`): no gate at HEAD reads that file (a search of every gate for its name finds none), so it
moved. The supersession table takes LL's row: `check_hu` §1 (the list that opens upward from *Abilities ▾*, its rows, pager and marker) and
`check_lb` §4 (a Resolve row's words its tooltip) read the tray's tiles and the detail box's words now, held by `check_ll` §1–§5
and proved by LL's controls.
**The room**: `docs/state.md` 532,079 B, **0.39 KiB under its 520 KiB** (2,758 B archived); `CLAUDE.md`
551,511 B, 41.42 KiB under its 580 KiB (one sentence in the HU §1 rule's bullet: the list that pages is a tray of
tiles since LL §1). **The close-read** (§9) found no block outside the routing's cut made stale by LL; it found
FOUND AT GL's first bullet reading as if GM's ruling had settled GL's five, and GL's index row's triggers short of GM's ruling
(both mended), seven LOWs in LL's text and the blocks it touched (mended), and five code comments that named the gone list (mended; FOUND
AT LL item 9). It took no archive census (*WHAT THE NEXT DECISION RECORD OWES*, 5).

## §7 — DEPARTURES FROM LANE A's FLOOR, SAID PLAINLY

- **The routing ran after the first game edit.** LL's opening readings were taken first (22:55, `userdata_open_md5.txt`, the
  push check), then the survey (22:59) and the edits (23:01:01); the subjects were written at 23:2x and the routing's cut taken at
  23:25:57 (`route/taken.txt`), so the blocks' reader read the cut against a candidate already built, as LK's did. Its findings
  were folded before recon 2 (§9).
- **Fourteen reds recon 1's prediction named stayed green; two are worth saying why.** `report/PREDICT_recon1.md` named `test_batch_au` (its
  `_ability_popup_button` read, and *Basic* LOST from `battle.gd`) and `test_batch_ah_battle` (`_menu_entries`, `_pick_target`);
  both read their rows (181, 71): the tile is the builder's own button, `_menu_entries` kept its shape, and neither reads the
  word the sweep lost. In all, it named seventeen red and three were — `check_hu`, `check_id` and `check_lb`, the pre-run's
  three; no red went unnamed. The twelve others it named (`check_jf`, `check_lc`, `check_ld`, `check_in`, `check_gn`, `check_hf`,
  `check_io`, `check_iu`, `check_ij`, `check_ie`, `check_ct`, `check_hz`) read green too: they drive the pickers through their
  doors and read words the tile keeps.
- **A guard was added writing §3, after the first controls ran**: nothing cleared `_target_what`, the name the target line
  reads, so a name could in principle outlive its turn. No wrong name was reachable — every way a card reaches the turn passes
  `_on_ability_button` (the companion's call and Called Shot's spot included), which names it, and the item and the Resolve
  call name theirs — but it is now cleared when the tray is laid and set again where `_player_turn` receives its card; a reset
  at the end of `_pick_target`, written first and withdrawn within a minute, would have dropped the name from a card's second
  and third targets. The controls were run again on the final candidate (§8).
- **Two places the decision named moved.** `DECISION_LL.md` §1 said *8 to a row*: the tray holds at most seven, its rows kept
  even, because a row of eight ran under the heroes' and the enemies' plates (the outside reader's M5; §1). §2 said the picker
  stands *centered above the tray*: it stands above the tray's left half, so the detail box beside it reads the lit row without
  covering it — built so from the first, and said here only because the reader found it unsaid (L7).
- **The pre-run's prediction** (`report/PREDICT_pre.md`) named fifteen of its twenty gates red; three were (`check_hu`, `check_id`,
  `check_lb`), and two of those for a reason it did not name — `check_id` §3a counted a second line writing ↑ (the tile wrote the
  upgrade's mark in a line of its own, a defect of LL's, fixed in the game), and `check_lb` §4 read a Resolve row's tooltip. The other twelve read
  green: the gates it feared for read the pickers through their doors, not their old windows.
- **The outside reader's HIGH and five MEDIUMs were found after recon 1 had launched** on the build of 23:09, so recon 1 read a
  game without their fixes; recon 2 and the run of record are the batteries over them (§8).
- **Recon 2 read the tree before the fresh reader's mends and the GL row's fix**: launched at 00:12 on the build of
  00:00:21, it ran while the fresh reader read draft 1. Its mends (one code comment, *three places* in the changelog and the notes,
  the archive's sub-lead, WHERE's pointer, `check_ll`'s note in `baselines.json`) and the GL row's fix are read by pre-runs 3 and
  4 and the run of record (§8).
- **A red no prediction named**: pre-run 3 found `check_is` §5 red — GL's index row at 401 B (FOUND AT LL item 10). No sweep
  reads a row's length; `report/PREDICT_recon2.md` did not name it, and recon 2's tree carries it.
- **The run of record was launched once too early and stopped**: launched at 01:06 beside recon 2's tail, it was stopped at
  01:28:43, 77 targets in (`check_ed` cut short, `check_eg` just begun), when recon 2's count differ showed the row `check_parse` owed — a new gate moves it the same
  day, and `report/PREDICT_recon2.md` had said *check_parse green* without moving it. The row was moved and proved, the lane
  rebuilt and frozen again, and the run launched afresh at 01:29:54 (§8); the stopped run's logs are kept apart
  (`logs/run_stopped_0128/`).

## §8 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A*), every step with its time (`PROGRESS.md` in LL's work folder and
the files' own times, Pacific, 11 and 12 December). **What ran out of its order or missed its prediction, said first** (and §7):
- **The routing of record ran after the first game edit** (§7): the subjects at 23:25:39 and the cut at 23:25:57; LL's edits
  began at 23:01:01 and were in a lane by 23:09:25.
- **The pre-run's prediction** named fifteen red of twenty; three were, two for reasons it did not name (§7).
- **Recon 1's prediction**: `report/PREDICT_recon1.md` (23:11) named seventeen targets red; the three that were are among
  them, and fourteen read green (§7).
- **The outside reader's fixes came after recon 1's launch** (§7): recon 1 read the build of 23:09:25; recon 2 and the run of
  record read the fixes.
- **Pre-run 3's prediction** said every target green; `check_is` read red (§7; FOUND AT LL item 10).
- **Recon 2's prediction** said `check_de` 889 / 0; it read 889 / 1 with a notice — `check_is`, and the row `check_parse` owed,
  neither named (§7).
- **The run of record was launched once too early** (01:06) and stopped at 01:28:43 to move that row (§7).
- **Two late changes had no reader before the run of record**: the row's change was proved by `check_parse` and `check_de`
  alone (ten other gates read `baselines.json`), and the positional reads ran on the build of 00:00:21, before the fresh
  reader's mends (one comment line more in `_try_ability_hotkey`, the documents' *three places*). The run of record is the
  first whole reading of both.

- **The opening readings, taken first** (22:55:00 and 22:55:01): the player's 92 files by md5 (`userdata_open_md5.txt`) and 625
  user-data folders (`userdata_count_open.txt`), and the push check — `origin/class-merge`, the remote's own and local HEAD at `039b106`, no
  tracked change (`logs/push_open.txt`).
- **The designer's words** (`RECORD_LL.md`): *"these menus are perfect. lets clean up the rest of the menus in the game to
  make them sleeker and more intuative"*, and the click *Start LL*.
- **The survey** (22:59:14 to 22:59:16): seven pictures of HEAD's fight menus (`scratch/shots/h_*`: the bar, the list, each
  picker, the target step); the decision (`DECISION_LL.md`, 23:01:01). LL's first build was pictured at 23:08:50 (`n1_*`) and
  the finished one at 23:52:25 (`n2_*`), the one §1 cites.
- **The routing of record** (23:25:57, late — §7): 12 matched rows, 8 names, 15 core, 31 blocks cut (`docs/reports/LL-routing.md`).
- **The literal sweeps**: before recon 1 (`logs/litsweep_dev.tsv`, 23:11: 5 LOST, 4 GAINED); on the test build of 23:39:53
  (`logs/litsweep_rp.tsv`: 16 LOST, 694 GAINED); on the candidate of 00:00:21 (`logs/litsweep_c2.tsv`, the literals of 14
  edited files: 16 LOST — the same sixteen — 757 GAINED). Every LOST row read at its holder: a gate repaired in §5
  (`check_hu`'s own words), an absence `check_ll` asks for (*PopupPanel*), or a holder reading other text (a card's name, a
  path, `check_iq`'s *11.5% of* a card's words, `test_batch_au`'s *Basic* an ability it makes). **The pin sweeps** read 2,607
  pins each time: no row.
- **Recon 1** (HEAD's whole battery on LL's game edit, `lanes/dev` frozen first, 23:11:31 to 00:26:54): three red targets, the pre-run's three — `check_hu` 91 / 10 with twelve
  throws, `check_id` 240 / 1 (§3a), `check_lb` 62 / 1 (§4) — and `check_de` 885 / 5 (those three); every other target at its
  row, the run harness 22 / 382 / 8, `check_ct_map` 83 / 0; the dev freeze held (1,509 files, none differing). Each red was
  already repaired (the pre-run, below).
- **The pre-run** (twenty gates the sweep and the census named, on the candidate in `lanes/shot`, 23:28 to 23:35:00): three red —
  `check_hu` 91 / 10 around twelve SCRIPT ERRORs, `check_id` 240 / 1 (§3a), `check_lb` 62 / 1 (§4); seventeen at their rows. Each red
  repaired (§5; FOUND AT LL items 6 and 8) and read at its row on `lanes/rp`: `check_hu` 107 / 0, `check_lb` 62 / 0,
  `check_id` 240 / 0.
- **The new gate**: `check_ll` 54 / 0 at 23:14:30 (52 and 53 at its first two tries), and 63 / 0 with the outside reader's arms
  (23:50, `logs/check_ll_try5.log`); HEAD's code reads 54 / 46, every section red but §6, no SCRIPT ERROR (23:51:57).
- **The controls** (each an injection on its own clone, one at a time on the control lanes, each read by its FAIL text): K1–K7
  (23:21:40): K1 the fight's Settings not holding the keys, K2 Esc not cancelling, K3 Esc not closing a ☰ window, K4 a tile
  keeping its tooltip, K5 the target line unnamed, K6 leaving a tile leaving its words up, K7 Space not picking a Resolve call; K8 and
  K9 two-armed (23:36:36): the repaired `check_hu` marker and `check_lb` row words, each red on LL's code and on HEAD's; K10–K15
  (23:51:33), one for each of the outside reader's fixes (FOUND AT LL items 1–5). Each read red exactly as its prediction
  (`report/PREDICT_controls.md`) said. **All fifteen ran again on the final candidate** (built 00:52:10, its game and gates byte for byte the run of
  record's; `tools/ctl_final_ll.sh`,
  `logs/ctl_final/`, 00:56:42 to 00:57:55, one reused control lane laid afresh from the candidate for each) and read red as
  predicted: K1 `check_ll` 63 / 2, K2 50 / 9 (§3's Esc, the §2 closes that hang on it, and the §2b,
  §2c and §5 arms after them), K3 63 / 4, K4–K7 and K10–K15 63 / 1
  each, K8 `check_hu` 107 / 3, K9 `check_lb` 62 / 1.
- **Pre-run 2** (the twenty and `check_ll` on the candidate with the reader's fixes, `lanes/rp`, 23:53:10 to 00:00:04,
  `report/PREDICT_pre2.md` first): all twenty-one at their rows, `check_ll` 63 / 0 — as predicted.
- **Pre-run 3** (`check_ll`, the readers of the changelog, the state and the archive, and the holders of 16 of the 21 literals
  the fresh reader's mends moved — none lost or gained: 34 targets on the build of 00:52:10, `lanes/rp`, 00:56:34 to 01:03:39,
  `report/PREDICT_pre3.md` first, which called the subset every holder; it was not — the other 70 holders of *pressed*,
  *ability*, *summon*, *pick* and *other*, each moved by one in `_try_ability_hotkey`'s comment, were left to the run of
  record): 31 at their rows, `test_batch_cb` among them (2,136 / 0, in its own form); `check_ku` 86 against its 88 — this lane's
  own user folder holds one of the three files it counts, as its prediction said; `check_dn`, a holder outside the battery,
  prints no count; and `check_is` 96 / 1, §5 — GL's index row at 401 B, a red no prediction named
  (FOUND AT LL item 10, §7). **Pre-run 4** on the build of 01:04:44 with the row at 386 B: `check_is` 96 / 0, `check_iu` 186,
  `check_ij` 53, `check_hx` 42, `check_jf` 245, `check_ll` 63 — as predicted.
- **Recon 2**: the whole battery on the build of 00:00:21 (`lanes/c2`, frozen first; `report/PREDICT_recon2.md`),
  00:12:57 to 01:28:17: every target at its row but `check_is` 96 / 1 (§5, GL's index row — found by pre-run 3 meanwhile and
  fixed at 01:04), and `check_de` 889 / 1 (that one) with one notice, **`check_parse` rose 293 → 294** — `check_ll.gd` is one
  script more to parse, and the row was owed (§7). `check_ll` 63 / 0, `check_hu` 107, `check_lb` 62, `check_id` 240, the run
  harness 22 / 382 / 8, `check_ct_map` 83 / 0, `check_ku` 88, `check_kv` 40; the freeze held (1,511 files, none differing). Its
  tree predates the fresh reader's mends, the GL row's fix and the `check_parse` row; pre-runs 3 and 4 and the run of record read
  them.
- **The row `check_parse` owed** (recon 2's notice, above): 293 → 294, one script more to parse (`edits/rows_ll.py`); proved on the
  build of 01:29:13 before the run (`report/PREDICT_rows.md`): `check_parse` 294 / 0 standalone, and `check_de` run alone over
  recon 2's logs read 889 / 1 — `check_is` only — with no notice.
- **The run of record**: `lanes/b1` (*Dawn of Decay IA final*, built 01:29:39, frozen to `lanes/b1.md5`, 1,511 files),
  01:29:54 to 02:45:02, `logs/run.out`: every suite and gate green with no throw, the run harness 22 / 382 / 8, `check_map_screen`
  complete, `check_ct_map` 83 / 0, `check_ll` 63 / 0, `check_hu` 107 / 0, `check_lb` 62 / 0, `check_id` 240 / 0, `check_is` 96 / 0,
  `check_parse` 294 / 0, `check_ku` 88 and `check_kv` 40, and **`check_de` 889 / 0, no notice** — as its prediction
  (`report/PREDICT_RUN.md`, written before the launch; its clause for `check_ku` and `check_kv` read against 88 and 40, the note
  beneath it) said.
- **The read-back**: (`tools/readback_ll.sh`, 02:45:12, `logs/readback.pred` first): the tree 1,511 files frozen, 1,511 after,
  none differing; the player's files 92, none differing; the user folders 625 → 625; the boot the same.
- **The listing**: `tools/listing_ll.sh` (its prediction first, `logs/lst.pred`), on a clone of the frozen tree with this report in,
  named *HZ recon*: the 46 gates that list `docs/reports` or read the newest report (LJ's population; `check_ll` names it only in
  a comment), each at its run-of-record count, 0 failures, no Parse Error or SCRIPT ERROR; `check_jt` lists 222 reports, the newest
  this one, and `check_jr` holds 298 documents at zero.

## §9 — THE READERS

- **The blocks' reader and the close-read, one reader** (`report/close_read.md.arrived`, 23:37:06; late — §7): the routing's 31
  blocks and LL's candidate state against HEAD's. **0 HIGH, 1 MEDIUM, 7 LOW** and one LOW on the index, each tested at source
  and mended: the MEDIUM, GL's bullet, which read as if GM's ruling had settled GL's five (it settled GM's eight; GL's five, a
  different cut, stay open); the LOWs, a pointer to a block LL archived (GU's), the record's file name, the pager and Empower in
  item 1, the look-list's heroes, LB's look and TO WATCH rows (the Resolve button is a tile now), WHERE's pointer to LK's item 1,
  GL's index row's triggers, and the archive cut's lead lines (the
  Cleric's paragraph: its bars re-taken at IW, its dry figures not). **The third list: NONE** — no block outside the routing's cut made stale by the menus. Outside
  the lists, five code comments naming the gone list (FOUND AT LL item 9).
- **The new text's reader** (`report/reader.md.arrived`, 23:44:06): every sentence LL wrote and the candidate's game code, on
  `lanes/c1`, the build of 23:24:42. **1 HIGH, 5 MEDIUM, 6 LOW**, each tested at source, and every one mended — its tenth
  LOW in two steps, *both call sites* at 23:51 and its *open picker* clause only after the fresh reader found it standing: the HIGH and the first four
  MEDIUMs are FOUND AT LL items 1–5; the fifth MEDIUM, *covers no tile, or a body*, was half false (the box stands over the
  field's right half, where an enemy may stand) and §1 and the notes say so now (the master says only *a box above the tray*). The LOWs: the picker's place
  unsaid (§7), the pickers opening in different states (Resolve and Called Shot open with their first row lit now), *Space
  uses* against *Space picks* (one verb now in every picker's key line; the companion tile's words still say *Space summons*), stale comments (item 9), `check_ll`'s thin arms (six added, 54 → 63 checks), and
  §1's pictures, taken before the fixes (retaken, `n2_*`).
- **The positional readers** (A, B and C, `route/positional_ll_a.tsv`, `_b.tsv` and `_c.tsv`; *they checked that every test which
  reads a fixed spot in the code still reads the right thing*): the chain (`pos_select` to `pos_width`, LJ's tools, on `scratch/read_c`, a frozen copy of
  the candidate of 00:00:21) cleared 165 of the 489 reads by window, hunk and occurrence and sent 324 (217 to read, 98
  populations, 9 fixed widths on a changed file) to three readers (108, 113 and 103; `route/pos2/reader_a.tsv` to `_c.tsv`), each emulating its
  reads on HEAD's tree and LL's: **148 STANDS, 131 LINE-SHIFT, 45 IN-PLACE, 0 OFF-SUBJECT and 0 UNPORTED**. The line shifts
  come from LL's blocks in `battle.gd` (+16 to +343 lines); the IN-PLACE reads are populations LL joins (`check_ll` among the
  gates, LL's changelog entry, the archive's new first cut, the master's stamp naming Batch LL). Their soft spots are FOUND AT LL
  item 11.
- **The fresh reader** on the assembled report: `report/fresh_reader.md.arrived`, 00:43:28, on draft 1 (`report/LL.fresh_read_copy.md`, 00:27:53): **4 HIGH,
  7 MEDIUM and 9 LOW**, each tested at source and mended. Its HIGHs: FOUND AT LL item 7 described a wrong-card path that never
  existed (every card passes `_on_ability_button`, which names it — re-headed as a guard); item 2 had HEAD's picker doors
  backwards; §8 misdescribed K6; and `check_hu` did not stop at its SCRIPT ERRORs but read 91 / 10 around twelve. Its MEDIUMs:
  HEAD's pickers stood at three places, not four (here, in the changelog and in the notes); the pre-run's prediction named
  fifteen, not sixteen; §7's final controls had not yet run (they have, §8); the gone list's comments were eight, not five —
  and checking them, `_try_ability_hotkey`'s header was found still claiming an open picker fenced its keys off — the new
  text's reader's tenth LOW had named it, and the fold at 23:51 mended only *both call sites* (a key closes the picker and casts;
  re-worded now, item 9); the Cleric paragraph's dry figures were not re-taken at IW (here and in the archive's
  sub-lead); the upgrade's second ↑ was a second line of code, not a second mark on screen; and `baselines.json`'s note for
  `check_ll` said X closes Items (it closes Summon). Its LOWs were mended too, the plain words among them (a dimmed card is one
  that cannot be used now, not only one too costly) and WHERE's pointer (§1–§4). It disclosed a search that opened files under
  `lanes/` to read them; it wrote nothing.
- **The closing check** on draft 2 (`report/LL.closing_read_copy.md`, 01:31; its reply `report/closing_check.md.arrived`, 01:47,
  while the run of record ran): **0 HIGH, 8 MEDIUM, 12 LOW**, each tested at source. Mended here: pre-run 3 named as a subset
  of the holders, its count (31 at their rows, `check_ku` 86 against its 88); the new text's reader's build (`lanes/c1`) and its
  tenth LOW mended in two steps; the stopped run's 77 targets; four misses missing from this section's head; the soft spots
  item 11 dropped; and twelve LOWs of wording, direction and citation. It found `report/PREDICT_RUN.md`'s clause for `check_ku`
  and `check_kv` loose — *86–88 and 38–40, as their rows allow*; the rows allow 88 and 40 alone, and *IA final*'s folder holds
  all three files (LK's run read 88 and 40) — and its body still dated to the first launch; a note marked as written after the
  launch says so beneath it, and the run is read against 88 and 40. **Left for LM**, because the run of record was reading the
  frozen tree: a ninth comment naming the gone list (FOUND AT LL item 9); the companion tile's *Space summons* beside every
  picker's *Space picks*, in the game and in the master; and the master's *an unaffordable card is greyed* (WHAT THE NEXT
  DECISION RECORD OWES, 4).

## FOUND AT LL

Each was found by LL's own work — its readers, sweeps and controls, or HEAD's gates run on its code — and each is fixed in
this batch unless it says otherwise.

1. **CALLED SHOT's PANEL OUTLIVED ITS TURN, AND ITS SPOT OUTLIVED A CANCEL** (the outside reader's H1; at HEAD too).
   `battle._on_ability_button` closed the summon, item and Resolve pickers and not Called Shot's, so a card clicked while
   Called Shot's panel stood left it standing through the next target; and a spot chosen and then backed out of at its target
   stayed in `called_mode`, which HEAD clears only when the shot lands, so the next Called Shot fired at the old spot without
   asking. LL made the first worse: its panel takes Tab and Space now, so the keys meant for the target reached the panel, and
   Space stored a spot. `_on_ability_button` closes it now and `_show_actions` clears the spot; `check_ll` §2c reads both, and
   K10 and K14, each undoing one, red it.
2. **TWO PICKERS COULD STAND ON ONE PLACE** (the reader's M2; in part at HEAD). At HEAD the Items and Resolve doors closed
   each other and the summon's; the summon's closed only Resolve's; Called Shot's closed none. LL stood the four on one place
   and gave them keys, so Summon over Items (Alt, then W: Space used an item the player could not see) and anything over
   Called Shot stood one on the other, and the keys reached the one beneath. Each door closes the other three now; `check_ll` §2b opens all twelve orders, and K15
   reds it.
3. **THE ROW's WORDS STAYED UP AFTER ITS PICKER CLOSED BY KEY** (the reader's M3, LL's own): only a mouse leaving a row hid the
   detail box. Every picker's close hides it now (`check_ll` §2; K11).
4. **A LONG CARD's WORDS RAN PAST THE DETAIL BOX** (the reader's M4, LL's own): the box was sized by the font's measure of the
   string, which leaves out the label's line spacing, so Snare Trap's last lines fell below its foot. It is sized by the label's
   own wrapped lines now (`_detail_lines_h`), and its top never leaves the screen (`check_ll` §1b on the tile with the longest
   words; K12).
5. **A ROW OF EIGHT RAN UNDER THE PLATES** (the reader's M5; the decision's own figure): eight tiles are 984 wide, past the
   heroes' plates (which end at 180) and the enemies' (which begin at 1,074). Seven to a row, the rows kept even (`check_ll` §1;
   K13). A departure from `DECISION_LL.md` (§7).
6. **A SECOND LINE WROTE THE UPGRADE's MARK** (HEAD's `check_id` §3a, red at the pre-run): LL's tile wrote ↑ on its name in a
   line of its own, where `_mark_upgraded` is the one line that may (ID §3). The player saw one mark — the button's own text,
   which carries `_mark_upgraded`'s, is drawn clear. The tile reads the mark off the button now; `check_id` reads its row (240)
   unchanged.
7. **A NAME THAT COULD HAVE OUTLIVED ITS TURN** (found writing §3; a guard, never reached): nothing cleared `_target_what`.
   Every way a card reaches the turn names it (`_on_ability_button`, the companion's call and Called Shot's spot included;
   the item and the Resolve call name theirs), so no wrong name was shown; it is cleared when the tray is laid now and set
   again where `_player_turn` receives its card, so a card's second and third targets keep it (§3, §7).
8. **HEAD's `check_hu` THREW ON LL's BUILD** (the pre-run): its §1 called the gone list (`_open_ability_popup`) twelve times,
   each a SCRIPT ERROR, and read 91 / 10 around them; §2 to §9 ran. It reads the tray now (§5), and K8, on both LL's code and HEAD's,
   proves the repaired marker arm can fail.
9. **NINE CODE COMMENTS STILL NAMED THE GONE LIST; EIGHT RE-WORDED** (the close-read's five, the reader's L10 and one more): in `scripts/battle.gd`, the
   headers of `_ability_popup_button`, `_bar_pages` (*HOW MANY PAGES THE ABILITIES LIST TAKES*), `_on_tab_pressed` and
   `_try_ability_hotkey` (*both call sites*, and *fenced off during … an open picker* — a key pressed while a picker stands
   closes it and casts), the page memory, `_ability_tooltip`, `_input`'s lead line, and `_show_actions`' companion entry.
   Re-worded; `_input`'s *nothing here may fire* stands, with LL's Esc block under it saying it is the one key that does.
   **The ninth stands**, found by the closing check while the run of record read the frozen tree: the header above
   `BAR_PAGE_ROWS` (*The list opens upward from its button*, *a page with its pager row*), and `check_hu`'s own header (*a full
   page with its pager row*). No pin holds either; left for LM.
10. **A TRIGGER ADDED IN A FOLD RAN AN INDEX ROW PAST ITS CEILING** (pre-run 3, `check_is` §5): mending the close-read's LOW,
    GL's index row took *GM's ruling 1, cards leaving with an engine* and grew to 401 B, past the 400 B every row is held to;
    no sweep reads a row's length, and the gate was not among those pre-run before recon 2, which read the tree with it (§8).
    The row keeps GM's own trigger, *cards leaving with an engine*, and drops the label (386 B).
11. **WHERE THE READS ARE THIN** (*places where a test could be fooled by a later change; none fails today*): the positional readers' soft spots, none fixed. **`check_io` §4 passes because `_card_foot`'s read of the price
    is a *> 0* test** (printing `ab.cost` would red it, as meant). **Seven of the state's index rows stand at 398–400 B** against
    `check_is` §5's 400 — FOUND AT JK and THE SHARE CENSUS at 400, THE CROSS-TARGET SUPERSESSIONS, a table LL writes to, at 399 —
    item 10's shape; LL's build now refuses any row past 400. **`check_gw` §2 stands at its ceiling, 96
    of 96**, as at LK, so the next gate that hand-sets a hero field reds it. New at LL: `check_gj` §4 collects every label's
    text, hidden ones too, and the detail box is now the interface's last child, so the walk meets it first — it holds because
    no card's, item's or Resolve call's words hold *+N gold.* or *RELIC UNLOCKED:*. To-next-function windows now take in LL's
    declarations (`_cycle_rows` the tray's constants, `_target_line` `TARGET_KEYS`, `_close_settings_overlay` the settings
    panel, `_ability_popup_button` running to `_bar_pages`), none read by a gate today; `check_in` §1e's and `check_ip` §2's
    fixed windows from the bot's drink end 538 and 418 characters short of LL's `_target_what` line; `check_ht`'s
    CONJUNCTIONS block stops two lines above a line LL edited in `docs/master.html`; `check_fg` §1 holds while LL's entry is the
    changelog's first. `check_ij` §0.2 counts struck headings by *begins_with* over the whole archive; `check_ez` §5's
    requiem window ends at the next *penance*; `check_dj` cuts a comment at a bare `#`; `check_el` reads status ids on
    continuation lines; the `br` and `cp` census shapes slice their hit loops short of the loop's end. LK's list stands: `test_batch_bn`'s window 9 characters to spare, `test_batch_ce`'s 26, `test_batch_bm`'s
    23 past the bargain row, `test_batch_bo`'s 2,600 of 3,940, `test_batch_bt`'s 3,750 of its 4,000; `check_es` §4's 200-
    character windows shorter than their sentence; `check_eh` §3's 700 of `_sharpshooter_focus`.

## NEEDS A RULING — THE MENUS IN A FIGHT; TWO RULINGS OVERTURNED AND ONE CALL OF LL's OWN

None is a figure. Each was built as the designer's *clean up the rest of the menus* asked; its way back is in LL's RULINGS
OWED, numbered as the state numbers them:
1. The cards face up in a tray, up to seven to a row, the words one point away, **overturning HU §1's list that opens upward
   from *Abilities ▾*** (its pager kept) — or the dropdown back.
2. One picker for Items, Resolve, a companion's call and Called Shot's spot — or the four windows back.
3. A target line naming the card — or the bare Cancel.
4. Esc cancels everywhere in a fight, X kept beside it, **overturning Batch 7's X as the fight's one cancel key** in its labels
   — or X alone again.
5. **LL's own call: the companion's tile reads *Summon ▸* or *Swap ▸***, because *Summon Companion ▸* does not fit a tile — or a
   wider tile, or the long name cut.
6. Not taken, and open: the turn strip, the plates, the log, the skill check's bar and the orientation cards; LM and LN next.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

No gate. No arm is retired: `check_hu` §1 and `check_lb` §4 read the tray and the one picker where they read the gone list
and its tooltips (§5), and the supersession table names what moved.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LL ran Lane A's floor (`docs/instrument-rules.md`), the
   routing of record late (§7): the routing of record, the blocks' reader (the close-read), the premises read at source, the
   literal sweeps, the documents replayed from HEAD behind a hash guard, the new text's reader, two recons, a new gate
   (`check_ll`), the pre-runs, the positional reads, the controls, the fresh reader on the assembled report, the closing check on its second draft, the run of record,
   the landing and the two ceiling readings.
2. **What was decided, and what is out of scope** — the menus in a fight cleaned up as the designer's *clean up the rest of the
   menus* asked (the cards in view, one picker, a target line, Esc cancels), overturning HU §1's dropdown and Batch 7's X; LK's
   and LJ's rulings kept. **Out of scope at LL**: every figure (balance parked); the road's shops (LM), the run's start and the
   hero sheet (LN). **Still open, the designer's**: LL's RULINGS OWED (each overturn's way back, and item 5, LL's own call);
   LK's RULINGS OWED; LJ's item 5; LH's items 4 and 5; LG's items 2 and 5; LF's items 1–6; LD's items 1–5 (bounties); KJ's
   RULINGS OWED items 1–8; the readings KK to LD and LF's to LL's (their RULINGS OWED); the look-list rows open, IN A FIGHT
   among them. **Parked by the deferral**: KQ's three questions, KP's two, GU's two prices and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LL.md`); the survey's pictures (LL's work
   folder, `scratch/shots/`: HEAD's `h_*`, LL's first build `n1_*`, the finished build `n2_*`); the two readers (LL's work
   folder); every fact about the code as a file and a function (THE RECORD's FACTS, §1–§4).
4. **The open questions, both branches decided** — LL's item 5 is decided both ways in NEEDS A RULING; every overturn is built
   and its way back named. **The next batch is LM**, the road's shops, then LN, unless the designer's play of LL says otherwise.
   **LM takes first three small things LL left**, each found by the closing check while the run of record read the frozen tree,
   none a figure: the header above `BAR_PAGE_ROWS` in `scripts/battle.gd` and `check_hu`'s own header still describe the gone
   list (FOUND AT LL item 9); the companion tile's words (`_show_actions`) and the master's Summon bullet say *Space summons*
   where every picker's key line says *Space picks*; and the master's tray bullet says *an unaffordable card is greyed* (a
   dimmed card is one that cannot be used now).
5. **The room** — `CLAUDE.md` 551,511 B, 41.42 KiB under its 580 KiB; `docs/state.md` 532,079 B, **0.39 KiB
   under its 520 KiB** (LL archived 2,758 B). **The next batch archives before it writes.** LL's close-read took no archive
   census; LK's (`report/close_read.md.arrived` in LK's work folder, list 2) named blocks LL did not take — *Carried, with
   measurements attached* (2,283 B) and THE FIRST CLEAN PLAYTHROUGH (1,601 B), each with a note to weigh first, and FOUND AT
   IS's *items IR closed and left standing here* (769 B) — measured at LK's open, so they are re-tested before they move.
