# Batch LM — The Menus in a Fight, as the Designer Played Them

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after playing LL's build the designer wrote, verbatim, **"i want the battle
controls returned to how they were with the drop down menus, but keep the sleek appearance, it made it easier to use the
hotkeys. i want the hero select, relic select, difficulty select, and starting core rune draft screens to be cleaner like the
hero nameplates you made. move the reslove bar to be behind the heros nameplates in batter to mirror the malice bar. make the UI
on the battle screen, the peddler, and the blacksmith screens look sleek and clean like you did for the nameplate menus."**
(12 December; `RECORD_LM.md` in LM's work folder). LM's record (`RECORD_LM.md`) reads *the nameplate menus* as LJ's hero
window, opened from the map's nameplate, and LJ's picks screen, and its decision (`DECISION_LM.md`) splits the message into three batches, each committed before
the next: **LM, the fight** (this one); LN, the Peddler and the Blacksmith; LO, the hero, relic and difficulty picks and the core
rune draft. **No question was put back** (`CLAUDE.md`'s *DO NOT ASK*), and balance stays parked by the designer's word
(1 December, after KQ): **no card, price, cooldown or count moved.** LM declares **Lane A**: it replaces the bar every fight gate
drives, moves the heroes' plates, and overturns LL's tray and LB's bar.

**THE VERDICT: BUILT AS ASKED — THE DROPDOWN BACK IN LL's LOOK, THE RESOLVE COLUMN MALICE's MIRROR, ONE LOOK FOR THE WHOLE
FIGHT; AND THE RUN OF RECORD HELD EVERY LINE**
- **The dropdown is back, in LL's look** (§1): the bar at the foot of the screen holds the basic attack, *Abilities ▾*, Items and
  Resolve again, and Empower or Overdraw for the hero who holds it. *Abilities ▾* opens the hero's cards in a list straight up
  from the button, a row a card in hotkey order (*[E] Powershot   25 Mana*). One click on a row casts; a card's key casts it with
  the list open or shut; Tab, Esc or a second press shuts it, and Tab opens it, as before LL. Pointing at a row shows the card's
  whole text in a box beside the list. A long list pages as it did.
- **Each picker over its own button** (§1): Items opens over Items, Resolve over Resolve, and a companion's call and Called
  Shot's spot over *Abilities ▾*, where the list stood — in LL's one shape. One list stands at a time.
- **The Resolve column** (§2): the heroes' pool, a bar above their plates since LB, is a column at the screen's left edge beside
  the heroes' stack, filling from its foot, RESOLVE and its count on a row above it — Malice's mirror. The heroes' plates moved
  right by its width and gap.
- **One look for the fight** (§3): the bar, the lists, the boxes, the log, the turn strip, the plates and every hover's box
  wear LJ's hero window's look — a dark fill, a one-pixel edge, corners rounded 6, gold for what is chosen — through one theme,
  which changes how things look and not the size of anything laid on the screen, so the theme itself moves
  nothing there.
- **LL's three leftovers** (§4), words only: the companion's row says *Space picks*; the design page's rule for a dimmed card is
  the true one; the code comments LL's closing check found read true again.
- **What it does not do**: no card's words, price, cooldown or count moved; the turn order, the skill check, the target line
  and Esc work as LL left them (in the new look where the fight draws them); the orientation cards and the cards at a fight's end keep
  their words and places (they wear the look where nothing styled them by hand; the victory card keeps LK's opaque ground); the shops and the run's start come next, in LN and LO.

## IN PLAIN WORDS

- **On a hero's turn** the bar at the bottom has the basic attack, an *Abilities ▾* button, Items and Resolve, as before LL.
  Click *Abilities ▾* (or press Tab) and the hero's cards open in a list above it, one row each with its key, its name and its
  cost. Click a row, or press its key, then pick a target. Rest the mouse on a row to read the whole card beside the list.
- **Items and Resolve** each open their small panel right above their own button; a companion's call and Called Shot's spot
  open above *Abilities ▾*, where the cards' list stands.
- **The Resolve meter** is now a tall column at the left edge, beside the heroes, the same shape as the enemies' Malice column on
  the right. The heroes' nameplates sit a little further right to make room.
- **Almost everything in the fight** has the same dark, rounded look as the hero window on the map; a few things keep the
  colours they had (the victory card's dark ground, the bargain chip, the two columns' bars and the rows above them).
- **What did not change**: what any card does or costs, the turn order, the target line, Esc, and the skill check.

## THE RECORD's FACTS, CHECKED AT SOURCE

- **The designer's words** were said in this conversation on 12 December and are copied verbatim into `RECORD_LM.md`.
- **The bar at HEAD** (`scripts/battle.gd`, LL's): a tray of tiles, `const CARD_COLS := 7`, its foot `const TRAY_FOOT := 712.0`;
  no list to open (LL §1). **The pickers at HEAD**: one place, `p.position = Vector2(PICKER_RIGHT - p.size.x, _tray_top() -
  DETAIL_GAP - p.size.y)`, `const PICKER_RIGHT := 632.0`. **Tab at HEAD** (`_on_tab_pressed`): *"It toggled the Abilities list
  until LL; the cards lie open now, so there is nothing for it to open."*
- **The bar before LL** (`039b106`'s `battle.gd`): the basic's button, *"Abilities ▾"* opening a list upward from itself, *[Alt]
  Items*, *Resolve* — the dropdown the designer asked back.
- **The Resolve bar at HEAD** (`_draw_resolve_strip`, LB): its row at `const RESOLVE_HEAD_Y := 112.0`, its bar under it at
  `RESOLVE_BAR_Y`, at `HERO_PLATE_X` a plate wide (`const HERO_PLATE_X := 8.0`), filling from the left.
- **Malice at HEAD** (KI): a column at the right edge, `const MALICE_BAR_X := 1280.0 - 8.0 - MALICE_BAR_W`, `const MALICE_BAR_W :=
  22.0`, `const MALICE_BAR_GAP := 4.0`, down the warband's plates, filling from its foot, MALICE and its count on a row above.
- **The look the designer named** (`scripts/map_screen.gd`, `_pk_box`, LJ): `sb.set_corner_radius_all(6)` over a dark fill and a
  border of `width`, on an opaque ground; gold for what is chosen. **The plates at HEAD** (`scripts/unit.gd`, `build_plate`):
  `_plate_style.set_corner_radius_all(4)`, `_plate_style.bg_color = Color(0.08, 0.06, 0.10, 0.88)`.
- **The rulings LM overturns**, each named in LM's RULINGS OWED with its way back: **LL's tray** (LL's RULINGS OWED item 1,
  whose own *Else* was *the dropdown back*), **LL's one place for the pickers** (its item 2, in part) and **LB's bar above the
  plates**. LL's RULINGS OWED, ruled by the message, moves to the state archive.

## §1 — THE DROPDOWN BACK, IN LL's LOOK

*In plain words: the bar and its dropdown list are back, styled like the map's hero window; each small panel opens over its own
button.* **Needs a ruling**: it overturns LL's tray and LL's one place (LM's RULINGS OWED 1–3).

**The bar** (`scripts/battle.gd`, `_show_actions`): at a hero's turn `action_box` (an `HBoxContainer` again) holds the basic
attack's own button (`_ability_popup_button(u, basic, null, 0)`, wearing Q), **Abilities ▾** (`_abilities_btn`, a toggle,
dark when the hero has no card past the basic), **[Alt] Items** (`_items_btn`) and **Resolve** (`_resolve_btn`), then Empower or
Overdraw for its holder. Every button is `BAR_BTN_H` (34) tall and takes no focus; the bar's panel (`_bar_box()`, the look's
fill and edge) stands centred with its foot at `BAR_FOOT` (712, the foot LL's tray had), between the heroes' and the
enemies' plates. A bar button keeps no tooltip: its words go to the detail box (`_bar_button` moves them into the
`card_text` and `card_name` metas, as LL's tile did).

**The cards' list** (`_list_panel("ABILITIES", PICKER_TITLE_COLOR, _abilities_btn, LIST_KEYS)`): built with the bar, a child of
*Abilities ▾* with `top_level = true`, and kept shut — so every gate that searches the bar's subtree still finds every card's
button, and a list that stands is placed on the screen, not inside the bar's row. Its head is **ABILITIES** over one line of
keys (`LIST_KEYS`: *Press a card's key, or click it · Esc closes*); its rows are the page's entries in hotkey order, each the
very button the card's one builder gives (`_ability_popup_button`: its key, its price, its gate lines, its lit state), at
`PICKER_ROW_W` × `PICKER_ROW_H`, its words in the detail box (`_picker_row`). The companion's row reads *[W] Summon Companion ▸*
(*Swap Companion ▸* at capacity), as before LL. When the list overflows a page, a row of three under the last card — *◂ Prev*,
the page (*1 of 3*), *Next ▸* (`_bar_pager`) — turns it, and the list stays open on the new page (`_turn_bar_page`).
**It opens** from *Abilities ▾* or Tab (`_toggle_ability_list`), straight up from the button (`_place_list`: its left edge at
the button's, kept `LIST_EDGE` from the screen's sides, its foot `LIST_GAP` above the bar), the button lit gold while it
stands; **it shuts** on a second press, Tab, Esc, a card chosen (`_on_ability_button` calls `_close_ability_list`), a picker
opened, or the bar laid again. A card's key casts it with the list open or shut (`_try_ability_hotkey`, unchanged).

**Tab** (`_on_tab_pressed`): it cycles an open picker and a target, as LL made it, and with neither, it opens and shuts the
list again, as it did before LL — LM's call (RULINGS OWED 3), because the designer asked for the controls *as they were*.

**The detail box** (`_card_detail_show(head, body, near)`, placed by `_detail_spot`): beside the open list — on its right
while that clears the warband's plates, else on its left while that clears the heroes', else above it — or, for a bar button
while no list stands, above the bar at the button's edge (`check_ll` §1b reads both places since the fresh reader's
M9, FOUND AT LM). On a Beastmaster's turn the list stands at *Abilities ▾* in the bar's middle, so the box
goes left (its right would cross the warband's plates); LM's pictures show it (`scratch/shots/d1_*.png` in LM's work folder).

**The pickers, each over its button** (`_picker_panel(title, color, anchor)`): Items over `_items_btn`, Resolve over
`_resolve_btn`, a companion's call (`_open_summon_picker`) and Called Shot's spot (`_open_called_picker`) over
`_abilities_btn`, where the list stood — each placed by the same `_place_list`, in the list's own shape (LL's: a title in
capitals, *Tab cycles · Space picks · Esc closes*, rows of one size, each row's words in the detail box). **One list stands at
a time**: each picker's door shuts the other three and the list (`_close_ability_list()` at each door), and the list's door
shuts the four. LL's one place (`PICKER_RIGHT`) is gone with the tray.

**What went with the tray** (asserted absent by the edit script, `edits/scripts/lm_battle.py`): `_tray_box`, `_tray_top`, `_tray_rect`, `_tray_holder`,
`_place_tray`, `_card_tile`, `_card_foot`, `_overdraw_foot`, the `CARD_*` constants, `TRAY_PAD`, `TRAY_FOOT`, `DETAIL_X`,
`PICKER_RIGHT` and `DETAIL_GAP`.

## §2 — THE RESOLVE COLUMN, MALICE's MIRROR

*In plain words: the heroes' Resolve meter is a tall column at the left edge now, like the enemies' Malice column on the right.*
**Needs a ruling**: it overturns LB's bar above the plates (LM's RULINGS OWED 4).

`_draw_resolve_strip` draws a column at `RESOLVE_BAR_X` (8, as far from the left edge as Malice's from the right), `RESOLVE_BAR_W`
wide (= `MALICE_BAR_W`, 22), from the heroes' plates' top (`PLATE_TOP`) to the lowest hero plate's foot
(`_hero_stack_span()`), never shorter than Malice's floor (`MALICE_BAR_MIN_H`); its fill rises from the foot
(`_refresh_resolve_strip`), as Malice's does. RESOLVE and its count stand on a row above it at `RESOLVE_HEAD_Y` (`PLATE_TOP`
less the crest strip's 16 and a gap of 2, less the row's 17: 135), below the turn strip and the forfeit line, above the crest
strip. Its hovers (the row and the column) state the rule, unchanged (`_resolve_words`). **The heroes' plates moved right**:
`HERO_PLATE_X := RESOLVE_BAR_X + RESOLVE_BAR_W + RESOLVE_BAR_GAP` — 34 where it was 8 — the gap `MALICE_BAR_GAP` (4), as the
warband's plates stand a gap from Malice. Nothing else on the heroes' side moved: every reader of `HERO_PLATE_X` follows it,
and `check_ih`'s layout read holds every plate and strip in its place (§5).

## §3 — ONE LOOK FOR THE FIGHT

*In plain words: every panel, button, list and plate in the fight wears the hero window's dark, rounded look.* **Needs a
ruling**: LM's RULINGS OWED 5.

`_fight_theme()` builds one `Theme`, once: buttons in the look's fill and a one-pixel edge, corners `LOOK_CORNER` (6, LJ's
`_pk_box`), lit gold (`UPGRADE_GOLD`) when pressed, dimmed when disabled; `PanelContainer` and `Panel` in the look's panel
fill; the `PopupMenu` (the ☰ menu) and the tooltips likewise. **It keeps Godot's own margins on what is laid on the screen**, read
off Godot's default theme by a probe (§8): a button's content margin 4, a panel's 0, a `CheckBox` an empty box of 4, so no
laid control changes size and nothing on the screen moves; a `CheckButton` is given the same empty box of 4, where Godot's is 6
at the sides, and none is laid anywhere in the game. The ☰ menu's box keeps Godot's 4; the tooltip's has its own (8 at the
sides, 6 above and below, where Godot's is 2), and it stands outside the screen's layout. It reaches every Control through two doors: `ui.child_entered_tree` hands each Control
laid on the fight's screen the theme (`_take_fight_theme`), and a theme passes down through Controls, so a control nobody
styled by hand takes it, and its tooltip (a child of its owner) does too; and the fight's own `child_entered_tree`
(`_take_fight_theme_on`) hands it to each Control laid on the strips the fight lays on itself — the Resolve and Malice
columns, the combo row, the crest and bargain strips, the plates — which a theme cannot reach through their `Node2D` (FOUND
AT LM item 1); a unit's body is left as it is. **The plates** (`scripts/unit.gd`, `build_plate`):
their own box is the look's — `PLATE_FILL`, `PLATE_EDGE`, `PLATE_CORNER` (6) — gold while the hero acts, as before; their
panel holds the theme for its hover (`u._plate_panel.theme = _fight_theme()`). No plate changes size.

## §4 — LL's THREE LEFTOVERS

LL's closing check left three small things for LM (`docs/reports/LL.md`, its §9 and FOUND AT LL item 9), each mended:
- **The gone list's comments**: the header above `BAR_PAGE_ROWS` (*The list opens upward from its button*, *a page with its pager
  row*) and `check_hu`'s own header (*a full page with its pager row*) read true again, because the list is back. The comments
  LL had re-worded for its tray were re-worded once more (`_ability_popup_button`'s head, the page memory, `_ability_tooltip`'s
  one site, the target line's, `_on_tab_pressed`'s); no comment in `battle.gd` now calls the tray present (each that names it
  speaks of it as LL's).
- **Space picks**: the companion's row's words said *Tab cycles the options, Space summons.* beside every picker's *Space
  picks*; they say *Space picks.* now, and so does the master's Summon bullet.
- **The master's *greyed***: *an unaffordable card is greyed* becomes the true rule — *A row is dimmed when its card cannot be
  cast now — too costly, cooling down, or refused — and its words say why* (the builder disables it in each case).

## §5 — THE GATES

*In plain words: the tests were updated to the new screen and proved to catch breakage; nothing here needs a decision.* HEAD's
gates read LM's code red in four places (subset 1, §8): `check_ll` 59 / 13 (its tray), `check_hu` 91 / 10 (its instruments read
the tray's tiles), `check_lb` 62 / 2 (§6, the bar above the plates) and `check_ih` 118 / 1 (§6, the Resolve strip's container
the old bar's). Each was repaired to intent. **No threshold moved and no arm was inverted**; two arms of HEAD's `check_ll` went with what
LM overturned (THE CHECKS THIS REPORT NAMES FOR RETIREMENT); two rows moved, each up.

| gate | HEAD → LM | part | what the repair re-points |
|---|---|---|---|
| `check_ll` | 63 → 78 | §1–§2, §7 | §1 the bar (the basic wearing Q with its words in the detail box, *Abilities ▾*, Items, Resolve, in order; every button `BAR_BTN_H` tall, no focus; the bar's foot at `BAR_FOOT` between the plates), the list built shut under *Abilities ▾*, its rows the builder's buttons in hotkey order at the list's row size with no tooltip, the companion's words *Space picks*, the list opening straight up from its button with its head and keys, lit, and shutting on a second press, on Tab (which opens it too) and on Esc; §1b the detail box beside or above the open list, its words inside it by the label's own measure, gone on leaving, and, with the list shut, a bar button's words above the bar at the button (the bar's button farthest from a centred box's place — the fresh reader's M9: the arm read it with the list open, where the box stands beside the list; K18); §1c one press on a row casts and the bar and list hide; §1d a card's key with the list open casts it and shuts the list; §2 each picker straight up from its own button; §2b one list at a time in twenty orders (the four pickers and the list); §2c Called Shot's other card read off the list's rows; §3 the target line at `BAR_FOOT`; **§7, new**: one theme on every Control laid on the fight's screen (CHECKED 9 of 9), the look itself (fill, one-pixel edge, corner, gold, Godot's margins), the turn strip's panel unstyled in it, every plate holding it with the look's corner (CHECKED 7 of 7), and every Control laid on the fight's own strips (the Resolve and Malice columns among them) holding it, so their tooltips wear it (the close-read's first finding, FOUND AT LM). §4, §5 and §6 stand as LL wrote them. |
| `check_lb` | 62 → 64 | §6 (and §4's words) | the bar above the plates became the column: its frame at `RESOLVE_BAR_X` from the heroes' stack's top, as tall as the stack, `RESOLVE_BAR_W` wide (read off the plates themselves); Malice's mirror — its width Malice's, its edge as far from the left as Malice's from the right, the plates `RESOLVE_BAR_GAP` (= `MALICE_BAR_GAP`) to its right, every hero's plate at `HERO_PLATE_X`; the RESOLVE row over it; the fill rising from the foot (its height, its foot on the track's, its width the track's). Three lines where one stood. §4's header, a comment and a FAIL text said the item and Resolve pickers stand at one place; the header and the comment say one list at a time now, and the FAIL text names the Resolve picker left open beside the item picker (the close-read's second finding); the arm unchanged. |
| `check_hu` | 107 → 107 | §1's instruments | they read LM's list: `_open_bar` lays the bar and opens the list; the rows are the list's buttons that hand a card or open the summons; the pager is the list's row of three (the arrows bound to `_turn_bar_page`, the marker a `Label` between). Every assertion and message stands; its header reads true again (§4). |
| `check_ih` | 118 → 118 | §6 | the Resolve strip's container is the screen's left edge to the plates' far side, from the forfeit line's foot to the screen's foot (the column and its row), where it was the old bar's plate-wide band above the plates. |

**The controls** (§8): eighteen injections into LM's game, each on its own clone, each red at the FAIL text predicted — the list
built standing (K1), every list centred (K2), a cast leaving the list (K3), Esc leaving it (K4), Resolve's picker over Items
(K5), the column off its mirror (K6), the fill hung from the top (K7), the pager's marker a page behind (K8), no theme on the
screen (K9), a plate's hover unthemed (K10, re-pointed when the strips' door came: it clears the theme after it is laid), the plates' corner off (K11), the detail box over the list (K12), the list's door
leaving a picker (K13), the Resolve count pushed right of the plates' column (K14), *Space summons* back (K15), Tab not opening the list (K16), the strips left unthemed (K17), a bar button's box centred with no list open (K18).
Three carry a second arm: K8 on HEAD's `check_hu` reads 91 / 10, the same ten as unarmed (its instruments read no list), and K14
on HEAD's `check_ih` 118 / 1, its count as unarmed (its container the old bar's), though its FAIL text grew from 32 rects to 40,
the moved count among them — so HEAD's `check_hu` could not tell its defect from the design and HEAD's `check_ih` told it only in
its list; the repaired ones can. K18's second arm is LM's own `check_ll` as it stood before the fresh reader's M9: 78 / 0, blind.
Each control's build is §8's.

## §6 — THE STATE AND ITS ROOM

LM's RULINGS OWED opens the queue and takes the core's row: its seven items are the dropdown back in LL's look (LL's item 1
ruled its other way), each picker over its own button (LL's item 2 in part), Tab opening the list again (LM's call), the
Resolve column (LB's bar overturned), one look, what LM kept from LL (the target line, Esc), and what is not taken (LN and LO
named, the hero sheet in neither), each with its way back. **LL's RULINGS OWED moves whole to the state archive**, ruled by the
designer's message: its item 1 its other way, its item 2 in part, its items 3 and 4 carried into LM's item 6, its item 5 gone
with the tray, its item 6 superseded. **LJ's RULINGS OWED moves whole too**, with its row — its four kept and archived at LK;
its item 5's figures are KR's item 0's and its hero sheet LM's item 7's. LK's item 6 names LN and LO as next and LL and LM as
built. The look-list's IN A FIGHT row is LM's (LL's tray, played by the designer and undone); LB's look row and its watch line
name the column and the Resolve button; THE HEROES' RESOLVE's bar line is THE COLUMN. The supersession table takes LM's row.
**For room, eleven closed pieces more** (the archive census, `report/archive_census.arrived.md` in LM's work folder, its
eleven High rows; its five Medium rows, each a reading the designer may still reverse or a live caveat, left): LI's RULINGS
OWED items 1–3 (the designer's pick, built at LI) and LD's item 1 (built at LD), each with a one-line pointer; four answered
clauses of THE PLAYTEST'S OTHER FINDINGS (Rupture's reach, Marrowfire, the Tracker, Profligate) and the answered hero-sheet and
thin-pool bullets of THE ARCHETYPE TAGS and THE BOSS-PICK POOLS, their headings re-worded; two changelog records of GZ's and
IZ's cuts, whose method `docs/instrument-rules.md` keeps; and one of FH's sub-bullets. Each was read for gate phrases, lost
literals, pins and report cells first (none lost a pin or a cell); FOUND AT JY's citation of the hero-sheet bullet says where it
is now, and LI's and the boss-pick pools' rows were re-worded. **My own hook first undid the cut** (FOUND AT LM).
**The room**: `docs/state.md` 524,979 B, **7.33 KiB under its 520 KiB** (10,701 B archived); `CLAUDE.md`
551,544 B, 41.38 KiB under its 580 KiB (one sentence in the HU §1 rule's bullet: the list that pages is over
*Abilities ▾* again since LM §1).

## §7 — DEPARTURES FROM LANE A's FLOOR, SAID PLAINLY

- **The routing ran after the first game edit.** The designer's words were recorded at 08:36:52 (`RECORD_LM.md`), the decision
  written at 08:38:38 (`DECISION_LM.md`) and LM's opening readings taken at 08:38:54 and 08:38:55 (`userdata_open_md5.txt`, the
  push check); LM's game was in a lane at 08:50:10; the routing's matches were taken at 09:13:50 and its names at 09:14:03
  (`route/matches.json`, `route/names.txt`), so the blocks' reader read the cut against a candidate already built, as LJ's,
  LK's and LL's did. Its findings were folded before the run of record (§9).
- **Tab was restored after the first controls ran**: the first fifteen controls ran on a game whose Tab did not open the list.
  Restoring it is LM's call (RULINGS OWED 3); `check_ll` took a check for it (76 → 77) and K16 proved it; K1–K15 had run on the build
  of 08:50:10, before it, and all eighteen ran again on the final candidate (§8).
- **The first gate prediction missed two counts**: `report/PREDICT_gates1.md` said `check_lb` 63 — it read 64, §6 holding three
  lines where it held one, not two — and `check_ll` *about 66*; it read 76.
- **The literal sweep ran after four predictions** (§8): its place is before any (IE §0.5); it ran at 09:20:33, after subset
  1's, the two gate predictions' and the controls', and before recon 1's.
- **Two predictions were edited after the runs they predict**: recon 1's heading (§8), and `report/PREDICT_controls.md`, whose
  K16 line was appended at 09:08:54, after K1–K15 ran (09:02:08 to 09:04:09) — its file's time cannot show that their lines came
  first. Subset 1's prediction was written in its launch's own second (08:52:51), its heading's *09:0x* wrong.
- **The positional readers read the candidate of 09:14:18**, before the close-read's and the census's mends (§9).
- **The close-read's brief asked for no third list**; LM swept the state outside the routed blocks itself (§9).
- **The archive census ran two read-only git commands in the repository**, against its brief (§9).
- **A gate moved after subset 2**: the fresh reader's M9 re-formed `check_ll` §1b (FOUND AT LM); subsets 3 and 4 and K18 read it.

## §8 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A*), every step with its time (`PROGRESS.md` in LM's work folder and
the files' own times, Pacific, 12 December). **What ran out of its order or missed its prediction, said first** (and §7):
- **The routing of record ran after the first game edit** (§7): the matches at 09:13:50, the names and the cut at 09:14:03; LM's game was in a lane at 08:50:10.
- **The literal sweep ran after four predictions** (`report/PREDICT_sub1.md` 08:52:51, `_gates1` 08:58:52, `_gates2` 09:07:45,
  `_controls` 09:08:54); it ran at 09:20:33, before recon 1's (§7).
- **The first gate prediction missed two counts** (§7): `check_lb` 64, not 63; `check_ll` 76, not *about 66*.
- **`report/PREDICT_controls.md` was appended after K1–K15 ran** (§7), and subset 1's was written in its launch's second.
- **Recon 1's prediction was edited after its launch**: written at 09:22:53, its heading's time corrected at 09:23:10, the launch
  at 09:22:55 — no prediction in it changed, and a note beneath it says so.
- **Subset 2's prediction named `check_hx` red** (the state backticks `docs/reports/LM.md`, absent from the tree); it read 42 / 0
  — its §1d resolves the backticks of the four rule files, not the state's. Recon 1's prediction carried the same premise.
- **Recon 1's prediction missed a red**: `check_iu` 170 / 1, *docs/reports/LM-routing.md is not in the tree* — the build recon 1
  read (09:14:18) came before the routing record was first built (09:51:47, once its fills were written at 09:48:11), and §8 stops
  there, 170 of its 186 checks; on every build since, `check_iu` 186 / 0 (subsets 2, 3 and 4).
- **K1 read three fails in the final controls, not four**: §1's *a second press on Abilities ▾ did not shut the list* no longer
  reds under it — the M9 form of §1b opens the list again for its caller, so that press meets a list §1b opened, not the one K1
  left. K1 stays caught at §1 (*not built shut*, the open place) and §1b; a press that failed to shut an open list still reds there.
- **The final controls' first launch misfired** (10:45:57): with no list of controls named, the runner's default — zsh's
  `${@:-K1 … K18}` — was one word, so it made one clone named for all eighteen (`lanes/ctl_ZK1 K2 … K18`, *IC ctlA*, an existing
  name), refused at its gate's lookup, and ran no Godot. The default was mended and the eighteen named; the clone stays (a batch
  deletes no lane).
- **Subset 1 held at the gate, not line for line**: its four reds and eight greens as predicted, but `check_ll` §1b, predicted red,
  held; `check_lb`'s two fails are both §6 (its Resolve tile was predicted red too); `check_ih` went red on the Resolve strip's
  container, not on the plates' x, which it does not pin; no gate threw, as it allowed.
- **K18's first arm was inert** (10:18:17, 78 / 0, `report/PREDICT_fr1.md`, which allowed it): the bar's basic stood at x 479 and
  a centred box falls at 480. The check was re-formed to read the bar's button farthest from 480, the gap part of it, and K18
  read red (below).

- **The opening readings, taken first** (08:38:54 and 08:38:55): the player's 93 files by md5 (`userdata_open_md5.txt`) and 625
  user-data folders (`userdata_count_open.txt`), and the push check — `origin/class-merge`, the remote's own and local HEAD at
  `a3b5523`, no tracked change (`logs/push_open.txt`).
- **The designer's words** (`RECORD_LM.md`, 08:36:52): *"i want the battle controls returned to how they were with the drop down
  menus, but keep the sleek appearance"*, with the rest of the message; the decision (`DECISION_LM.md`, 08:38:38).
- **The pictures** (08:51:16 to 08:51:20, of the build of 08:50:10, `scratch/shots/d1_*`, nine): the bar, a bar button's words, the list, the list with a
  card's words beside it, each of the four pickers, and the target line with the Resolve column at the left edge.
- **The routing of record** (09:13:50 to 09:14:03, late — §7): 12 matched rows, 6 names, 15 core, 31 blocks cut (`docs/reports/LM-routing.md`).
- **The literal sweep** (09:20:33, `logs/litsweep_1.tsv`, the literals of 15 edited files): 37 LOST, 193 GAINED, 1,093 MOVED.
  Each LOST row's holders were run: recon 1 ran every battery target among them, and none of the 37 is held outside
  the battery. **A second sweep** (09:49, `logs/litsweep_2.tsv`, on the build of 09:44:17, whose game, gates and documents
  are the build of 09:51:47's — that build added the routing record): 46 LOST — the census's cut took eleven literals more out
  of the state (card names, `_blow_ward`, *Strike Damage*, a log form). Of their holders four open the state (`check_iq`,
  `check_ir`, `check_ij`, `check_it`), each green in subset 2; the rest read the game's own files, and `check_cv`, outside the
  battery, asserts nothing and opens no document (its header: a read-only instrument), so no LOST row can red it. **The pin sweep** (09:20:59, `logs/pin_sweep_1.out`): no row.
- **Subset 1** (HEAD's gates on LM's game edit, `lanes/dev`, 08:52:51 to 08:54:02, `report/PREDICT_sub1.md` first): twelve
  targets; four red — `check_ll` 59 / 13 (its tray), `check_hu` 91 / 10 (its tiles), `check_lb` 62 / 2 (§6's bar), `check_ih`
  118 / 1 (§6's container) — and eight at their rows, as predicted at the gate (not line for line, above). Each red repaired
  (§5).
- **LM's gates** on the edit (08:58:56 to 08:59:34, `report/PREDICT_gates1.md` first): `check_ll` 76 / 0, `check_lb` 64 / 0
  (predicted 63, §7), `check_ih` 118 / 0, `check_hu` 107 / 0; with Tab restored (09:07:57, `report/PREDICT_gates2.md` first):
  `check_parse` 294 / 0, `check_ll` 77 / 0, `check_lb` 64 / 0, `check_ih` 118 / 0, `check_hu` 107 / 0 — as predicted.
  `check_ll`'s CHECKED lines: 3 of 3 rows, 4 of 4 pickers, 20 of 20 orders, 4 of 4 windows, 9 of 9 Controls, 7 of 7 plates.
- **The controls** (each an injection on its own clone, `lanes/ctl_K<n>`, *IC ctlA*, one at a time, each read by its FAIL
  text; `report/PREDICT_controls.md`, its heading saying before; its K16 line appended after K1–K15): K1–K15 09:02:08 to 09:04:09 on the build of 08:50:10,
  K16 09:08:59 on the build of 09:07:37; each red at the text predicted, no script
  error: K1 4 fails (built standing, and what follows), K2 5 (every picker), K3 3 (§1c, §3, §1d), K4–K7 and K9–K16 at their own
  lines; K8 `check_hu` 107 / 3 on LM's gate and 91 / 10 on HEAD's, K14 `check_ih` 118 / 1 on both, HEAD's FAIL text 40 rects to the
  unarmed 32 (§5). **The final controls** (all eighteen on clones of the final candidate's build of
  10:44:08, `lanes/ctl_YK<n>`, 10:46:41 to 10:48:58 by their logs, `report/PREDICT_controls_final.md` first; its first launch
  misfired, above): each red at its first run's FAIL text, no script error, each gate at its row (`check_ll` 78, `check_lb` 64,
  `check_hu` 107, `check_ih` 118) — K1 3 (one fewer than predicted, above), K2 5, K3 3, K4–K7 and K9–K17 at their lines, K8 B 91 / 10,
  K14 B 118 / 1 with 40 rects to LM's gate's 8, K18 A 78 / 1 and B 78 / 0.
- **Recon 1** (the whole battery on `lanes/r1`, *IA final*, the candidate of 09:14:18 frozen, `logs/r1_recon1_before.md5`; 09:22:55
  to 10:38:29, `report/PREDICT_recon1.md` first): 215 targets and the run harness (its three gates PASS, 22, 382 and 8); every
  target at its row — seven COMPLETE with no count, by design — but `check_iu` 170 / 1, the routing record absent from that build
  (the misses, above), and `check_de` 889 / 2, both its lines `check_iu`'s. `check_ll` 77, `check_lb` 64, `check_hu` 107,
  `check_ih` 118, `check_gp` 439, `check_hx` 42 / 0 (predicted red, above). It read the code and the gates before the
  close-read's and the census's mends and the fresh reader's M9; those were read by subsets 2 to 4, and the run of record reads
  them all.
- **K10 re-pointed and K17** (09:54:07 and 09:54:12, on clones of the build of 09:51:47, `report/PREDICT_controls2.md` first):
  K10 `check_ll` 78 / 2 (*0 of 7 plates hold the look*; the strips naming the seven plates' panels), K17 78 / 1 (the strips, the
  columns' Controls named, no plate's panel) — as predicted.
- **Subset 2** (64 targets on clones of the build of 09:51:47 — every gate that opens the state or the archive but `check_de`
  and `check_ku`, LM's four, `check_parse`, `check_ed`, `check_ea`, `test_batch_ah` and `check_ie`; launched once `check_gp` had
  passed in recon 1; 10:01:53 to 10:07:28, `report/PREDICT_sub2.md` first, after the literal sweep of 09:49): **all 64 at their
  rows, no script error** — `check_ll` 78 / 0 (CHECKED 23 of 23 Controls on the fight's strips), `check_is` 96, `check_iu` 186,
  `check_jr` 87, `check_jh` 264; `check_hx` 42 / 0, which its prediction named red (above).
- **The margins, read by a probe of Godot's running default theme** (`probe_margins.gd` on `lanes/ctl_GK18`, *IC ctlA*, for
  the fresh reader's L12; first at 10:21:54, again with the ☰ menu's `MenuButton` at 10:43:51, `logs/probe_margins.out`): a button
  4, a panel and a `PanelContainer` 0, a `CheckBox` 4, a `CheckButton` 6 at the sides and 4 above and below, the tooltip 8 and 2,
  the `PopupMenu` 4, a `MenuButton` 4 (the ☰ menu takes the theme's button entries, 4) — LM's theme matches each but the
  `CheckButton`'s and the tooltip's (§3).
- **The fresh reader's M9 mend** (`check_ll` §1b reads a bar button with the list shut; dev rebuilt 10:17:37, then 10:19:13, by the build script's own prints — only `check_ll.gd` moved): K18 (10:18:17, inert, above; again, its arms finishing at 10:19:17 and 10:19:21, `report/PREDICT_fr1b.md` first) A 78 / 1,
  *pointing at the bar's Resolve 0 (at x 733, a centred box's 480) with no list open did not read its words above the bar at the
  button*, B (the gate before M9) 78 / 0; **subset 3** (the first form, its logs finishing 10:18:17 to 10:19:09) and **subset 4** (the second, 10:19:38 to
  10:20:30): `check_ll` 78, `check_iu` 186, `check_ed` 18, `check_ea` 396, `check_gw` 76 (96 sites, at its ceiling of 96),
  `check_parse` 294, each 0 fails and no script error; the box at x 733, its button's.
- **Subset 5** (the closing check's M1: `check_ll` §1b's header re-worded, dev rebuilt 10:44:08; its logs finishing 10:44:26 to
  10:45:16, `report/PREDICT_sub5.md` first): the same six at the same rows, 0 fails, no script error.
- **The run of record**: `lanes/b1` (*Dawn of Decay IA final*, built 10:49:50, frozen to `lanes/b1.md5`, 1,533 files),
  11:11:15 to 12:26:36, `logs/run.out`: every target at its row with no throw — seven COMPLETE with no count, by design — the run
  harness 22 / 382 / 8, `check_ll` 78 / 0, `check_lb` 64 / 0, `check_hu` 107 / 0, `check_ih` 118 / 0, `check_iu` 186 / 0 (recon 1's
  one red gone, the routing record in the tree), `check_gp` 439, `check_hx` 42, `check_is` 96, `check_jr` 87, `check_parse` 294,
  `check_ku` 88 and `check_kv` 40, and **`check_de` 889 / 0, no notice** — as its prediction (`report/PREDICT_RUN.md`, written
  11:11:08, before the launch) said.
- **The read-back** (`tools/readback_lm.sh`, 12:26:53, `logs/readback.out`, its prediction in `report/PREDICT_RUN.md`): the tree
  1,533 files frozen, 1,533 after, none differing; the player's files 93, none differing; the user folders 625 → 625; the boot the
  same.
- **The listing**: `tools/listing_lm.sh` (its prediction first, `report/PREDICT_listing.md`), on a clone of the frozen tree with this
  report in, named *HZ recon*: the 46 gates that list `docs/reports` or read the newest report (LJ's population), each at its
  run-of-record count, 0 failures, no Parse Error or SCRIPT ERROR; `check_jt` lists 223 reports, the newest this one, and `check_jr`
  holds 300 documents at zero.

## §9 — THE READERS

- **The blocks' reader and the close-read, one reader** (`report/close_read.md.arrived`, 09:35; late — §7): the routing's 31
  blocks, LM's new text in every document, the gates' headers and comments, against HEAD's tree and LM's candidate of 09:14:18.
  **0 HIGH, 3 MEDIUM, 13 LOW**, each tested at source and mended in the edit scripts: the MEDIUMs are FOUND AT LM items 1 and 4
  and the design notes' reason for LL's one place (the tray had Items and Resolve tiles; LL put the four in one place to be
  learned once and never cover the detail box). The LOWs: the WHERE's *Next* missing LJ's and LL's blocks; a bar button's words
  *above the bar* (beside the open list while one stands); *Q, W, E, R* (the list starts at W); a garbled changelog sentence;
  *Swap Companion* at capacity, not with a companion out; LB's look row's *never seen* (LM's pictures show it); the index row's
  *the bar*; LL's supersession row's *now*; `check_ll` §1b's header; *three batches the message asked for* (LM's decision made
  them); the tooltip's margins, which are not Godot's (said so now; its figure for Godot's own was from memory; Godot's own now comes from a probe, above); *under* *Abilities ▾* (over); the orientation cards, which wear the look. Its brief asked for no third list;
  LM swept the state outside the routed blocks itself (`docs/reports/LM-routing.md`, FOUND AT THE CLOSE): none.
- **The archive census** (`report/archive_census.arrived.md`, 09:36): sixteen closed pieces; LM took its eleven High rows (§6).
  It disclosed two read-only git commands it ran in the repository (`git check-ignore`, `git status`): the index unchanged,
  the `.git` folder's time moved; the repository is not a frozen tree, and the landing checks HEAD and a clean status.
- **The positional readers** (A, B and C, `route/positional_lm_a.tsv`, `_b.tsv` and `_c.tsv`; *they checked that every test which
  reads a fixed spot in the code still reads the right thing*): the chain (`pos_select` to `pos_width`, on `scratch/read_c`, a
  frozen copy of the candidate of 09:14:18) cleared 149 of the 489 reads by window, hunk and occurrence and sent 340 (228 to
  read, 98 populations, 14 fixed widths on a changed file) to three readers (113, 113 and 114), each emulating its reads on
  HEAD's tree and LM's: **STANDS 165, LINE-SHIFT 135, IN-PLACE 40, OFF-SUBJECT 0, UNPORTED 0** (A 54 / 52 / 7, B 84 / 17 / 12, C 27 / 66 / 21). The line shifts come from LM's blocks in `battle.gd` (+4 to +111 lines), `unit.gd`
  (+6), the archive (+33) and the design notes (+19); the IN-PLACE reads are populations and newest entries LM joins (the
  master's stamp naming Batch LM, the archive's first cut, LM's RULINGS OWED among the index's rows, LM's functions in the
  damage census). Their soft spots are FOUND AT LM item 5. **The delta** (the candidate moved after they read it: the close-read's and
  the census's mends, the strips' door, the fresh reader's M9): the same chain run with the read copy of 09:14:18 standing for
  HEAD (`scratch/dgit`, its commit that copy, its files the candidate of 10:24:33; `route/posd`) sent 247 of the 489 reads to a
  fourth reader (`route/positional_lm_d.tsv`): **CARRIES 239, IN-PLACE 7, LINE-SHIFT 1, OFF-SUBJECT 0, UNPORTED 0** — the
  IN-PLACE reads are `_take_fight_theme_on` joining the function walks of `check_ht` §2, `check_hy` §6 and `check_is` §4 (none
  of whose questions it answers), `check_ll`'s 78th check in `check_de`'s two reads, LM's changelog entry grown, and three index
  rows re-worded under `check_is` §5; the shift is `check_ij` §0.2's four struck headings in the archive, 94 lines down, the
  region byte for byte. The candidate of record differs from that one in `check_ll` §1b's header alone (the closing check's
  M1), which the gates that read gate text read in subset 5. Its soft spots join FOUND AT LM item 5.
- **The fresh reader** on the assembled report (`report/fresh_read_1.md.arrived`, on the draft of 09:55 and the candidate of
  09:51:47): **1 HIGH, 9 MEDIUM, 13 LOW**, each tested at source and mended. The HIGH (the orientation cards and the card after a
  fight called untouched, when they wear the look) was mended in the verdict after the draft was copied; its plain words
  (*Everything in the fight*) were mended after it. The MEDIUMs: one a gate's blind spot, `check_ll` §1b reading a bar button with
  the list open (M9, FOUND AT LM item 6, K18); five the record's own order and predictions (M2–M6: the opening's times, subset
  1 held at the gate only, the first gate prediction's second miss, each control's build, the controls' prediction appended
  after its runs — §7, §8); K14's second arm overclaimed (M7, §5); two of HEAD's `check_ll` arms gone with the tray and the one
  place, unnamed (M8, THE CHECKS THIS REPORT NAMES FOR RETIREMENT); LM's item 7 not in the state's words (M1). The LOWs were
  mended where they stood: L2 by naming `DETAIL_GAP` in the edit script's list of the gone, L12 by a probe of Godot's default
  theme (above), L9 by the state's own figures (LD's items 2–14; LL's report had carried *items 1–5 (bounties)*). Its aside — a
  SCRIPT ERROR in `logs/parse_dev.err` at `RunSim.begin(Run, …)`, a line unchanged from HEAD — is a standalone load without the
  game's autoloads; `check_parse` read the tree clean.
- **The closing check** on the fold (`report/closing_check.md.arrived`, on the fold's diff, the draft of 10:25:09 and the
  candidate of 10:24:33): **0 HIGH, 2 MEDIUM, 12 LOW**, each tested at source and mended. The MEDIUMs: `check_ll` §1b's header
  still described the gate's first form (re-worded; dev rebuilt 10:44:08, only that header moved; subset 5 below), and §7 wrote
  the final controls as run before they ran (they ran then, §8). The LOWs were mended where they stood — among them the cards'
  word box, which takes the look's corner and was named among the things keeping their colours, the bargain chip missing from
  them, the picture called a witness to a place it shows no better than K18's first arm, and the probe re-run with the ☰ menu's
  `MenuButton` and saved. It found the gate change not vacuous: a centred box, a wrong anchor, a wrong foot, or no worded button
  8 px from the centre each fails it. It did not read §8's paragraph on recon 1 or its `check_iu` miss, written after its draft.

## FOUND AT LM

Each was found by LM's own work — its readers, sweeps and controls, or HEAD's gates run on its code — and each is fixed in
this batch unless it says otherwise.

1. **THE ONE LOOK MISSED THE STRIPS' HOVERS** (the close-read's first MEDIUM). The theme reached every Control laid on `ui`,
   and the fight lays five strips on itself — the Resolve and Malice columns, the combo row, the crest strip and the bargain
   strip, each a `Node2D` — and a theme does not pass down through a `Node2D`, so their hovers showed Godot's own tooltip while
   four places (LM's item 5, the design notes, the comment over `_fight_theme`, `check_ll`'s note) said every tooltip wore the
   look. `_take_fight_theme_on` (`scripts/battle.gd`), on the fight's own `child_entered_tree`, gives the look to a Control laid
   on the fight or on a `Node2D` laid on it (a unit's body left alone); `check_ll` §7 asserts every Control on the strips holds
   it (77 → 78), and K17 removed the door and read red. No gate could see it before: §7 counted `ui`'s children alone.
2. **MY ARCHIVE HOOK UNDID THE CUT.** `edits/state_lm.py` ran the census's script and then took back the copy of the state it
   had handed in, so the first build with the census (09:43:51) wrote the eleven pieces into the archive and left them in the
   state too — found by the state's size, which rose 449 B where it should have fallen 7 KiB, before any gate read it. The
   script keeps its own text now, and asserts each archived piece is gone from the state.
3. **K10 WOULD HAVE GONE BLIND.** The strips' door also reaches each plate's panel (a child of its plate's `Node2D`), so K10's
   injection — deleting the line in `_make_unit` that hands the plate's panel the theme — would no longer have read red. It
   was re-pointed before it ran again: it clears the panel's theme after it is laid.
4. **THE PICKERS' *ONE PLACE* OUTLIVED IT** (the close-read's second MEDIUM): five comments in `scripts/battle.gd` and
   `check_lb` §4's header, a comment and its FAIL text still stood the item and Resolve pickers at one place; the comments and `check_lb`'s header and comment say one list at a time now, and its FAIL text names the Resolve picker left
   open beside the item picker; `check_lb`'s arm unchanged.
5. **THE POSITIONAL READERS' SOFT SPOTS**, none LM's and none red today: windows that run from one function to the next take in
   the top-level declarations between (LM's `_the_fight_theme`, the `BAR_`, `LIST_` and `LOOK_` constants, `RESOLVE_BAR_X` and
   `RESOLVE_HEAD_Y`, and `PLATE_FILL`, `PLATE_EDGE` and `PLATE_CORNER` each sit inside another function's window, none holding a
   needle); `check_is` §5's rows at 399 and 400 B; `check_hu` §1's and `check_ik` §1a's drives wait on `action_panel`, the bar
   LM kept; fixed-width windows near their ends (`check_bn` §1, `check_ce` §4, `check_bt` §2, `check_bm` §9, `check_bo` §3,
   `check_br` §1); the stamp gates' two-letter batch code; `check_bx`'s sweep skipping whole-line comments alone. Left for a
   later batch; reader A's: `check_gw` §2 at 96 sites, its ceiling (one more hand-set anywhere in the battery reds it); the populations of
   `check_dj`'s walks, `check_ht` §2's bodies and `check_ed` §2's holders grow with no notice; `check_eh` §3 reads the first
   700 of `_sharpshooter_focus`'s 3,310 characters; `check_ez` §5's, `check_hn` §4's and `check_ho` §7's windows end at a named line,
   not at the next arm; `check_ft` §6c's door 145 characters inside its bound; `check_eg`'s own comment strip keeps a `#` that
   follows a quote; `check_de` takes each log's last count match; `check_fg` §1 assumes no `<h2` above the newest entry; and the delta reader's: `check_is` §5's longest rows at exactly
   400 B, and its short needles *opened* and *needed* over the whole index; `check_ij` §0.2 reading the archive by line, which
   every cut at its top moves.

6. **A BAR BUTTON's PLACE WENT UNREAD** (the fresh reader's M9). `check_ll` §1b pointed at the bar's basic while the cards' list
   still stood, so the box stood beside the list, and the place `_detail_spot` gives a bar button's words with no list open — above
   the bar at the button — was read by no gate, only by a picture of the basic's words — which stand 1 px from a centred box's place, so it could not
   tell either. §1b now shuts the list, points at the bar's button with words
   standing farthest from where a centred box falls, and asserts the box above the bar at that button, the gap part of the check;
   K18 (that place centred) reads it red, and the gate as it stood 78 / 0. Its first form pointed at the basic, 1 px from a centred
   box, and K18 was inert: the check was re-formed (§8).

## NEEDS A RULING — THE MENUS IN A FIGHT AS THE DESIGNER PLAYED THEM; THREE RULINGS OVERTURNED AND ONE CALL OF LM's OWN

None is a figure. Each was built as the designer's message asked; its way back is in LM's RULINGS OWED, numbered as the state
numbers them:
1. The bar and the *Abilities ▾* list back, in LL's look, **overturning LL's tray** (LL's own *Else*) — or the tray back.
2. Each picker over its own button, LL's one shape kept, **overturning LL's one place** — or one place again.
3. **LM's own call: Tab opens and shuts the list again**, as before LL, because the designer asked for the controls *as they
   were* — or Tab the pickers' and the targets' alone.
4. The Resolve column, Malice's mirror at the left edge, the heroes' plates moved right, **overturning LB's bar above the plates**
   — or the bar back.
5. One look for the fight, LJ's hero window's — or Godot's own look back.
6. Kept from LL and still the designer's: the target line, and Esc cancelling with X kept.
7. Not taken, and open: the turn strip's, log's and skill-check bar's places, the orientation cards' words and places (they wear
   the look, item 5); LN (the Peddler, the Blacksmith) and LO (the hero, relic and difficulty picks, the core rune draft) next;
   the hero sheet, not named.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

No gate. **Two arms of HEAD's `check_ll` went with what LM overturned**: §1's *the rows kept even* (the tray's tiles lay a row at a
time — LL's reader's M5; there is no tray and no row of tiles) and §2's *the four pickers stand at* one place (LL's one place,
overturned: §2 now asserts each picker straight up from its own button). The rest re-point: `check_ll` §1–§2 read the bar and its
list where they read the tray, `check_hu` §1's instruments the
list, and `check_lb` §6 and `check_ih` §6 the column (§5); the supersession table names what moved.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LM ran Lane A's floor (`docs/instrument-rules.md`), the
   routing of record late (§7): the routing of record, the blocks' reader (the close-read), the premises read at source, the
   literal sweeps, the documents replayed from HEAD behind a hash guard, the new text's reader (the close-read again), an
   archive census, a recon, five pre-runs, the positional reads and their delta, eighteen controls (all again on the final
   candidate), the fresh reader on the assembled report, the closing check on its fold, the run of record, the landing and the
   two ceiling readings.
2. **What was decided, and what is out of scope** — the menus in a fight as the designer played them (the dropdown back in LL's
   look, each picker over its button, Tab, the Resolve column, one look), overturning LL's tray and one place and LB's bar.
   **Out of scope at LM**: every figure (balance parked); the Peddler and the Blacksmith (LN); the hero, relic and difficulty
   picks and the core rune draft (LO); the hero sheet (not named). **Still open, the designer's**: LM's RULINGS OWED (each
   overturn's way back, item 3, LM's own call, and item 6, LL's two kept); LK's RULINGS OWED; LH's items 4 and 5; LG's items 2
   and 5; LF's items 1–6; LD's items 2–14 (its item 1, built, archived at LM; bounties, put at LC and LD, stand unpicked —
   LL's report had *items 1–5 (bounties)*); KJ's RULINGS OWED items 1–8; the readings KK to LD and LF's to LM's (their
   RULINGS OWED, those the state's WHERE names as archived aside — LJ's and LL's at LM); the look-list rows open, IN A FIGHT among them. **Parked by the deferral**: KQ's three questions, KP's two,
   GU's two prices and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LM.md`); the pictures (LM's work folder,
   `scratch/shots/`: the first build's `d1_*`); the readers (LM's work folder); every fact about the code as a file and a
   function (THE RECORD's FACTS, §1–§4).
4. **The open questions, both branches decided** — LM's item 3 is decided both ways in NEEDS A RULING; every overturn is built
   and its way back named. **The next batch is LN**, the Peddler (`scripts/shop_screen.gd`) and the Blacksmith
   (`scripts/blacksmith_screen.gd`) in the nameplate menus' look, then **LO**, the run's start (`scripts/draft_screen.gd`: the
   hero, relic and difficulty picks; `scripts/spec_choice_screen.gd`: the core rune draft), each committed before the next — the
   rest of the designer's message of 12 December, already decided (`DECISION_LM.md`).
5. **The room** — `CLAUDE.md` 551,544 B, 41.38 KiB under its 580 KiB; `docs/state.md` 524,979 B, **7.33 KiB under its 520 KiB** (LM
   archived 10,701 B and wrote 3,601). **The next batch may write before it archives.** The archive census's five Medium rows were
   left (`report/archive_census.arrived.md` in LM's work folder, 3,840 B: KR's readings 2–7 and 9, LF's items 1–3, a changelog
   record of FU's and the stamp gates' bullet of EF's test tree), each a reading the designer may still reverse or a live caveat,
   measured at LM, so they are re-tested before they move.
