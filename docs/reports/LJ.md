# Batch LJ — The Map's Menus Rebuilt

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after playing LI's build the designer wrote **"after test playing the game,
the menus are still a real problem. they just feel clunky and awkward. specifically the rune and ability drafting and the rune
and ability info screens on the character nameplate on the map screen. ability and rune drafting just feels like burden between
fights that takes too long."** Shown the screens as drawn and a three-part sketch — one after-fight screen for every hero, one
hero window with two tabs, a slimmer card — with the note that it undoes three of the designer's earlier rules, the designer
answered **"Build all three"** (11 December; `RECORD_LJ.md` in LJ's work folder, verbatim). The same morning: **"Keep all six"**,
LI's six special-path calls kept as built. **No question was put back** (`CLAUDE.md`'s *DO NOT ASK*), and balance stays parked by
the designer's word (1 December, after KQ): **how many picks a fight gives did not move.** LJ declares **Lane A**: it replaces
three screens other work reads and overturns five standing rulings, and a sixth in part (GT §1's *shrink nothing*, on the
hero window's tiles).

**THE VERDICT: BUILT, AND THE RUN OF RECORD HELD EVERY LINE** — the whole battery on the frozen final tree, every target
green, `check_de` 881 / 0, the tree and the player's files unchanged after it.
- **One picks screen** (§1): after a fight every hero's owed picks open together on ONE screen, a row for each hero and kind,
  three compact cards a row, a card's whole text in a box at the right on hover, and one click to pick. **Done** takes what was
  chosen and leaves the rest owed, counted on the hero's card; in an arrival, a hero owed a second pick of a kind he just answered
  sees the screen again at once. No Later, no Confirm that waits, no screens one hero after another.
- **One hero window** (§2): the card's **Loadout** opens one window with **Abilities** and **Runes** tabs, in place of the Kit
  panel, the rune panel and the draft's kit preview. One click wears or takes off a rune, benches or carries a card; from the
  picks screen the same window opens read-only. A rune's rule on its tile is drawn at 11 and cut at a word, whole on hover.
- **A slimmer card** (§3): **◆ Choose — n waiting** while anything is owed, **Loadout** on every hero with a spec or awakened, and a line counting the
  runes held and not worn. The Runes and Kit buttons, the badge row and the ✦ button are gone from it; the ↑ upgrades mark stays.
- **What it does not do**: no pick, offer or figure moved; of a pick's rules only when it commits did (Done takes the decided
  rows) — the same offers, benches, declines, spends and caps, committed through the same doors. The Peddler's flat kit preview is unchanged.

## IN PLAIN WORDS

- **After a fight**: one screen opens with every pick any hero is owed — a new ability, an upgrade, a rune from a cache. Each
  row is one hero's one kind of pick, with up to three small cards. Point at a card and its full text and numbers appear in the box on
  the right. Click a card to pick it; click it again to un-pick it (at the ability cap, a pick also asks which card it benches).
  Press **Done** when you like: whatever you picked is taken, and whatever you left stays waiting on that hero's card as
  **◆ Choose — 2 waiting**, to answer from the card whenever you want, or when the screen opens by itself after the next fight.
  If a hero was owed two picks of one kind and you picked one, the screen comes straight back for the second after Done —
  when it opened by itself after a fight; opened from the card, press Choose again. If more
  than five rows are owed the screen has pages (◀ 1 of 2 ▶), never splitting one hero across two pages.
- **A hero's loadout**: the **Loadout** button on a hero's card opens one window. Its **Abilities** tab shows the starting kit,
  the cards a core rune brings, the cards carried (click one to bench it) and the cards benched (click one to carry it). Its
  **Runes** tab shows the core runes, the runes worn and the runes held; click a held rune to wear it, a worn one to take it
  off, and when every slot is full a click asks which to swap out. **Drop** (two presses) throws a held rune away.
- **The card on the map** carries less (its size is unchanged): the Choose button with its count, Loadout, and one line saying
  how many runes are held and not worn; the ↑ upgrades mark stays. A core rune that sits out still marks the Loadout button amber with its reason on the hover.
- **What moved from a card's face to its hover**: a card's full numbers (its computed block) and a recipe line now show in the
  box on the right when you point at the card, and a rune's long rule is cut on its tile and shown whole on hover, a size
  smaller than the old panel drew it. From a picks screen the hero window opens on Abilities, so a core rune that sits out is
  one tab away. Each can go back (NEEDS A RULING).
- **What did not change**: how many picks a fight gives, what is offered, every number, and every rule about benching,
  declining or letting a pick go.

## THE RECORD's FACTS, CHECKED AT SOURCE

- **The designer's words** were said in this conversation on 11 December and are copied verbatim into `RECORD_LJ.md`.
- **The walk the designer found a burden (IB §1)**: at HEAD `_arrival_next` (`scripts/map_screen.gd`) pops the arrival
  queue and opens `_open_hero_draft(i)` for the first hero still owed; the screen's close (`_close_hero_draft`) calls
  `_arrival_dismissed`, which drops that hero and opens the next — **one screen a hero, one after another**.
- **The Confirm that waits (ID §1)**: `_confirm_hero_draft` returns unless `_hero_draft_decided(idx)` —
  every answerable section decided (`_undecided`). **Later** shut the screen with nothing committed.
- **The three panels**: the rune panel (`_open_rune_panel`; IB §0.1's sectioned, scrolling pouch with Equip, Unequip
  and Swap), the loadout panel (`_open_loadout_panel`; the Kit button's), and the draft's kit preview
  (`_open_kit_preview`; HZ §1's read-only flat list, `scripts/kit_preview.gd`), each its own overlay.
- **The card** (`_draw_hero_card_parts`) carried the badge row (◆ N kind), the ✦ held button, Kit and Runes
  (`_runes_button`).
- **The rulings LJ overturns**, each the designer's and each named in LJ's RULINGS OWED with its way back: **HZ §1** (the kit
  preview from a draft, a list of its own), **IB §0.1** (the rune panel's sections and scroller), **IB §1** (the arrival opens
  each owed hero's screen in turn), **IB §2** (each hero drafts alone, on his own screen, with Later) and **ID §1** (one screen
  a hero whose Confirm waits on every section); and **GT §1** in part (*make room for the longest text first and shrink
  nothing*: the pouch drew every rule whole at 12; a tile draws it at 11, the text standard's card size, cut at a word and
  whole on hover). The note the designer saw named three (`RECORD_LJ.md`: HZ §1's preview, IB §0.1's panel, and ID/IC's one
  screen a hero with its own title); IB §1's walk, IB §2's screen alone and ID §1's Confirm are that third, counted by the rulings that
  wrote them, and GT §1's part rides the second. IC §0.2's title rule stands: the one screen's title still names what is on it (*THE DRAFT* while a draft is).
- **LI's six calls**: LI's RULINGS OWED item 4, (a)–(f), each built as recommended; *"Keep all six"* keeps every one as built.

## §1 — ONE PICKS SCREEN

`_open_hero_draft(idx)` (`scripts/map_screen.gd`) draws ONE overlay (z 62, meta `hero_draft`) holding every
hero's owed rows; `idx` names the page it opens on. **What it draws**:
- **A row a hero and kind** (meta `pick_row`, `"<hero>:<kind>"`, the kinds `draft`, `boss`, `upgrade`, `rune`): a label block
  (the hero's portrait and name, a **Kit** button opening the hero window read-only, the kind's words — *New ability · from
  the elite* — the slot ledger *Ability slots n of m* on the two ability kinds, and the row's state, *— undecided —* or what
  it takes), then up to three **tiles** (meta `pick_tile`), then the row's actions (Decline, Let it go, the bench step).
- **A tile** shows the card's name, its tag line, its text cut to three lines (two under a tag line) and its costs and cooldown. Its Button is bound
  exactly as the old screen's choice button was (`_stage_draft`, `_stage_boss`, `_stage_upgrade`, `_stage_draft_rune`), and
  its own text is the old button's (*▸ name* when chosen), drawn clear, so every walker that found a choice by binding or by
  text finds it where it was.
- **The detail box** (meta `picks_detail`, the right-hand column): the pointer on a tile fills it with the card's name, tag
  line, whole text, its computed block and what the offer holds back. **Its text is 258 px at font 11**
  (`PK_DETAIL_TEXT_W`) — the measure the text standard's 44-character line was taken in (`check_cl_width`), so a card's text
  breaks where it was written to break.
- **A held-back card's reason on the row's face**: an offer that holds a card back (it waits on a core rune, needs a companion
  the worn rune dismisses, or the hero already knows it) always leaves a tile space empty, and the reason is written there,
  as well as on every tile's hover. (A repair agent found the reason only on the hover; LJ put it on the face too, FOUND AT LJ item 4.)
- **Pages**: five rows a page (`PK_ROWS_PER_PAGE`), paged by whole heroes (`_picks_pages`), so one hero's rows never
  split; ◀ and ▶ turn them (`_picks_turn`). HU §1's rule — a list of cards pages, it never scrolls.
- **Done** (`_confirm_hero_draft`; meta `picks_done`; *Done — n of N chosen*) is always pressable: it commits every
  hero's decided rows in ID's order (`_commit_hero_picks` — the draft, the zone boss's ability, the upgrade, the rune),
  leaves every undecided row owed and closes the screen. In an arrival the walk then opens it again for any kind answered
  and still owed (two earned at once, or one left from an arrival before), as HEAD's walk opened a hero's screen for each pick
  he owed; an undecided row never brings it back, and a commit the run refused brings it back once with that row
  undecided; a screen a card's Choose opened outside an arrival does not come back (FOUND AT LJ item 12; `check_lj` §3b). **The staging is ID's, unchanged**
  (`_draft_stage` by hero; nothing touches `Run` before Done), so every refusal, bench and spend is the run's own door.
- **The arrival** (`_arrival_next`): the held relics are handed first, as since KD; then the one screen opens on the
  first owed hero's page. `_arrival_dismissed` is gone with Later, and so are `_hero_draft_decided` and `_undecided`, which
  only the Confirm read (no caller left anywhere in the tree). `_close_hero_draft` stays: no button calls it, but eight
  gates that leave the screen unanswered do (`check_fh`, `check_gj`, `check_gp`, `check_gv`, `check_hk`, `check_id`, `check_ih`,
  `check_ii`), and every pick stays owed.

## §2 — ONE HERO WINDOW

`_open_hero_window(idx, tab, read_only)` draws one overlay (z 60; meta `hero_window`, `tab`) with the hero's portrait
and nameplate, two tab buttons (meta `hero_tab`: *Abilities x / y*, *Runes x / y*) and Close (meta `hero_close`).
`_open_loadout_panel(idx)` opens it on Abilities and `_open_rune_panel(idx)` on Runes, each keeping its guard;
`_open_kit_preview(idx)` opens it **read-only** (z 90, meta `hero_window_ro`), over the picks screen: its tabs and Close press, nothing that changes
anything does. The picks screen's rows keep a **Kit** button that opens it.
- **Runes**: heads *CORE RUNES — n of 3 slots*, *RUNES — n of 3 slots*, *HELD, NOT WORN — n of 8*; every rune a tile (meta
  `hero_tile`). **One click**: a worn tile takes it off (`_toggle_engine`, `_toggle_rune`); a held tile wears it, or opens the
  swap chooser when every slot of its kind is full (`_open_swap_chooser`); a refusal disables the tile with its reason on the
  hover (`Run.engine_toggle_refusal`, `rune_toggle_refusal`). A held tile's **Drop** (meta `held_drop`) takes two presses. A
  rune that sits out is amber, its rule replaced by its sentence (`Run.rune_sits_out_note`). The held list pages. A tile draws
  its rule at 11, the text standard's card size, cut at a word to the tile, the whole on its hover — GT §1's *shrink nothing*
  overturned here in part (the pouch drew every rule whole at 12).
- **Abilities**: the tag census line verbatim; heads *STARTING KIT*, *FROM CORE RUNES*, *CARRIED — n (click to bench)*,
  *BENCHED — n, kept for the run (click to carry)*; a card tile bound `_toggle_loadout(idx, name, overlay)` where it can move,
  its hover `Run.ability_hover` and what a click does.
- **The builders it replaces are gone**: the pouch rows, `_pouch_head`, `_held_drop_button`, the loadout rows, `_hover`,
  `_runes_button`; `POUCH_RECT` stays for the rune bag's own panel. **The Peddler's kit preview is unchanged**
  (`scripts/kit_preview.gd`).

## §3 — THE SLIMMER CARD

`_draw_hero_card_parts`: portrait, name, bars, the three rune-slot chips (still doors to the Runes tab), a Label
*✦ n held, not worn* (meta `held_marker`; a line, not a door — its hover says where to wear one), the wound marks, then
**◆ Choose — n waiting** (meta `choose_button`, bound `_open_hero_draft(idx)`, only while owed; its hover names the kinds)
and **Loadout** (`_loadout_button`; meta `loadout_button`). **HC §5's tell rides Loadout now**: a slotted core rune that
sits out marks it *○ Loadout*, amber, with the sentence on its hover. Gone: the badge row, the ✦ button, Kit and Runes. The ↑ upgrades mark stays.

## §4 — THE DOCUMENTS

`docs/master.html` (the map card, the picks screen, the hero window; stamp bumped), `docs/changelog.html` (LJ's entry, newest
first), `docs/design-notes.md` (why, at the top), `CLAUDE.md` (the sentences that named the old screens — each a supersession
recorded, never deleted) and `docs/text-standard.html` (the detail box's measure). `scripts/map_screen.gd`'s own comments: the
blocks that described IB's and ID's screens are kept as their record, each with a line saying LJ superseded it (nine lines);
the picks screen's header says that a comment written before LJ calls it *the hero's screen*. **The new text's reader** (§9) read every sentence of the build of 11:23,
and the documents' sentences beside them, against the code: 2 HIGH, 9 MEDIUM and 9 LOW, each tested at source and mended in the edit
scripts. Its two HIGHs were HEAD's sentences in `docs/master.html` that LJ had left standing: *each hero drafts alone, on one
screen of his own … one hero after another* (now *every hero's owed picks share one screen*), and the Peddler's *the same
read-only preview the draft does* (a draft opens the hero window; the Peddler keeps the flat list). Its MEDIUMs included *a row
for each pick*, which is a row for each hero and kind (the master document, `CLAUDE.md`, the changelog, the design notes,
`check_lj`'s header and a `map_screen.gd` comment); the wound marks *on the right of the badge row*; the rune panel's sections and
the Kit panel's heads in `CLAUDE.md`; and three gate comments saying a tile's label is given its words before its width
(`_hw_tile` sizes it first). The census of record (`docs/reports/IU-rules-census.tsv`) has S2-129 re-pointed with `check_ib` §4
(§5), S2-125's why at fifteen calls, and S2-126 to S2-128's whys naming the Runes tab where they named the pouch, S2-127's at the tile's size of 11.

## §5 — THE GATES

*In plain words: the tests were updated to the new screens; nothing in this section needs a decision.* Every gate HEAD's
battery read red on LJ's code (recon 0: 29 targets and the map scene) was repaired to intent — by six parts (P1–P6, one lane
each), `test_batch_ah_battle` by the lead, and `check_hx` by mending `CLAUDE.md`, its gate untouched — each moved row's count
attributed exactly against HEAD's row. None was deleted; **two thresholds moved with the tiles**: `check_gt` §1's rule size and
`check_ia` §3a's legibility floor, 12 → 11 (GT §1 in part, above).
`gate_fixture.gd`'s one answer to the picks screen is scoped to the hero it was opened for. **Eight arms in six gates are
inverted, and one replaced**, each by the designer's *Build all three* (the state's CROSS-TARGET SUPERSESSIONS row names
them): `check_ib` §2e (no Later) and §4 (nothing scrolls) with §2b's held Confirm replaced, `check_hr` §2, `check_hl` §1c and `check_ie` §4 (the ✦
count is no button), `check_gt` §1's and `check_id` §1b's scroller (the window and the screen page, never scroll) and
`check_id` §4c. **One census needle moved**: S2-129, `check_ib` §4, re-pointed with its rule (the Runes tab holds the cap
whole and scrolls nothing); every other HELD or PARTLY needle stands in its gate (569 read). **And one gate HEAD's
battery would read green was repaired at the close**: `check_jr` §2 quoted `check_gx`'s two `_label_with` locates, which
P3's repair removed (both functions find the rune's tile by its name since), beside the state's words for them, which the
close-read's mend of GY's item 3 retired; the two pairs are retired together and its count does not move. The round-two
literal sweep found it (§8); recon 1 ran on the build before the repair.
**The new gate, `check_lj`** (117), drives the three surfaces: §1 the one screen (a row a hero and kind of pick, once, no hero split
across pages, no Later, Done pressable with nothing chosen), §2 one click picks, §3 Done keeps the rest owed, §3b a kind
answered and still owed comes straight back (FOUND AT LJ item 12), §4 the card,
§5 the window (a rune worn and taken off, a card benched and carried, one press each), §6 the read-only window, on a hero
holding an ordinary rune (FOUND AT LJ item 13), §7 the player's files. HEAD's code reads it 5 / 1, naming the three doors it lacks.

| gate | HEAD → LJ | part | what the repair re-points |
|---|---|---|---|
| `check_fd` | 60 → 61 | P1 | §1e reads the rune row's tiles; +1 no tile shows one name and hands the handler another |
| `check_fe` | 79 | P1 | §2 reads the zone boss's offer in the ability row's block (`_pk_ability_row`), not a loop over buttons |
| `check_fh` | 168 → 169 | P6 | §2 presses Done by its binding; §4's bench and carry press the Abilities tab's tiles; +1 §9b's count on Loadout's hover |
| `check_fm` | 84 | P2 | §3's rune row is `["1:rune"]` with *Rune · from the cache*; its buttons recounted 3 runes + Kit + Done |
| `check_gs` | 827 | P5 | §4's pouch arms re-pinned to the Runes tab |
| `check_gt` | 6822 → 6828 | P5 | §1's walk reads tiles, its scroller arm **inverted**, its rule size 12 → 11 (cut at a word, whole on hover); Equip and Unequip the tiles' clicks; +6 §3's read-only window, one an engine |
| `check_gv` | 1072 | P2 | §2c keeps a pick by Done with the row undecided and spends it by the row's Let it go; the part-row note read on hover |
| `check_gx` | 1358 → 1487 | P3 | §3 asks each gated rune's tile under RUNES and its whole sentence on hover; §4 no scroller, §4b the worst case on the screen: +129 |
| `check_hc` | 75 → 83 | P4 | §6: HC §5's tell rides Loadout (*○ Loadout*); the read-only window's amber tile: +8 |
| `check_he` | 258 | P6 | no ok() text changed: §4–§6 find a row's cards by their binding and its held-back sentence on its face or hover, a cache's tile by its name |
| `check_hf` | 338 → 342 | P4 | §4b's preview from a draft is the read-only window: the ○ check and its Runes tab, 2 arms × 2: +4 |
| `check_hk` | 131 | P6 | §2d–§2e: one click wears a held rune; a full holding disables the worn tile, its sentence on hover; Swap a chooser |
| `check_hl` | 170 → 172 | P6 | §1a presses Done by its binding; §1c's marker a Label (**inverted**): +2 Loadout opens the runes, the window turns to Runes |
| `check_hn` | 75 → 76 | P3 | §2b: +1 the Runes tab draws no scroller; the line measured against its empty slot |
| `check_ho` | 180 | P2 | the rune card pressed by its binding |
| `check_hr` | 102 → 103 | P4 | §2: the ✦ count a Label (**inverted**: no button), its hover naming the Loadout's Runes tab: +1 |
| `check_hx` | 42 | lead | none: §1d read two dead names in `CLAUDE.md` (`map_screen._offer_card`, `runes_button`), mended there |
| `check_hz` | 112 → 113 | P2 | §1b: the draft's preview is the read-only window (z 90, two tabs, Close, nothing that changes anything); +1 it closes |
| `check_ia` | 83 → 87 | P3 | §3a's legibility floor 12 → 11; §3d no scroller at the cap, §3g the draft's window and the Peddler's preview, §4 CORE RUNES, §6 through Loadout: +4 |
| `check_ib` | 119 → 127 | P2 | a hero's screen is the one screen, a section a row; §2b replaced, §2e **inverted** (no Later); §4 nothing scrolls (**inverted**): +8 |
| `check_ic` | 132 | P2 | §3a: the arrival dismissed by Done with nothing chosen; the pick read on Choose, the held rune on its Label |
| `check_id` | 213 → 240 | P1 | §1b measures the one screen (rows, paged case, tiles at their height) +22; §3b +1; §4c +4 (Loadout and the rune slots); §1b's scroller and §4c's Runes button **inverted**: +27 |
| `check_ie` | 70 → 72 | P1 | §4's premise the read-only window (+1), its held count **inverted**; §5c the held-back screen's Done (+1) |
| `check_if` | 85 | P4 | §3a/§3c read the window's sections in add order (`_window_sequence`) |
| `check_ih` | 106 → 118 | P3 | the count on Loadout's hover and its Runes tab: §2 four cards (8), ◆ Choose (1), the negative arm (1); §4 (2): +12 |
| `check_ij` | 53 | P4 | §2e: two repaired clauses re-keyed to `_hw_runes` and `_hw_abilities` |
| `check_jr` | 87 | close | §2: `check_gx`'s two `_label_with` quotes retired with the state's words for them (both halves gone) |
| `check_map_screen` | scene | P6 | stage 3 opens the picks screen and the window; stage 4 counts tag lines over the pages (HEAD's red); stage 5 one Done |
| `test_batch_ah_battle` | 71 | lead | the zone boss's door is *◆ Choose — n waiting*, found by its meta |
| `test_batch_bo` | 1147 | P1 | §3: one `_open_drop_overlay.bind(` in the screen |
| `test_batch_bx` | 164 → 165 | P1 | §2's hero-alone Confirm is the one Done; +1 hero 3 taken back to undecided first |
| `check_parse` | 291 → 292 | — | one script more to parse, `check_lj.gd` |
| `check_lj` | new: 117 | — | the three surfaces, driven (above) |

## §6 — THE STATE AND ITS ROOM

LJ's RULINGS OWED opens the queue and takes the core's row; LI's takes an ordinary row, its item 4 closed as *kept by the
designer, 11 December, in conversation: "Keep all six"* and archived word for word; TO WATCH IN PLAY's *THE ARRIVAL'S WEIGHT
(IB §1; ID §1)* is archived as answered by play and closed by §1; FOUND AT KD's hero-sheet item names the hero window's builder
in place of the Kit panel's; the look-list takes THE MENUS. **The close-read** (§9) found five blocks outside the routing's cut that the
menus made stale, each mended with a trigger LJ's subjects would have met (`docs/reports/LJ-routing.md`, its close list):
FOUND AT KV's column item (*the draft column scrolls*) is closed by §1 and archived; LD's item 12 puts the wound marks on the
card's held-count line; GY's item 3 records `check_gx`'s two locates closed, and `check_jr` §2's quotes of them retire (§5);
FOUND AT GB and FOUND AT JY say where the census name and the tag line went. **Three items are archived, 1,927 B**: LI's item
4, the arrival's weight and KV's column. The close-read's other eleven candidates (5,568 B) stay: LJ took only the one it
closed itself, and the state's room (below) leaves the next batch to archive before it writes. The supersession table takes LJ's row (§5's inversions, `check_ib` §4, `check_gs` §4's
count and S2-129), and the WHERE names the overturns as LJ's RULINGS OWED 1–3.

## §7 — DEPARTURES FROM LANE A's FLOOR, SAID PLAINLY

- **THE ROUTING OF RECORD AND THE BLOCKS' READER RAN LATE.** Lane A's floor puts the routing *before any edit* and the blocks'
  reader *before the first edit reaches a lane*. LJ's first lane edit was at 10:16; its subjects were written and matched at
  10:49:21, when its state edits were being written, and the blocks' reader ran after them (`docs/reports/LJ-routing.md`
  says so in its first paragraph). HEAD's state did not move between (no repository file changed), so the match is the one the
  open would have made; what the late reader found is in §9, and each finding was folded before the pre-run.
- **LJ's OWN REPAIR BRIEFS CARRIED FOUR WRONG PREMISES**, each found by the agent it was given to and none acted on:
  P4's said the read-only window's Abilities tab ambers a card under FROM CORE RUNES (only a CARRIED card is ambered; the
  nearest true arm was pinned on the Runes tab); P3's said `check_gx` holds the *Runes n/6* reads (they were in `check_ih`
  and `check_ia`, and were re-pointed there); P5's named only `check_gs` §4's pouch arm (its 77 reds came from all of §4 —
  24 each from the pouch, an offer and the kit preview, three lines, the door count and the fit count — all re-pinned); and P1's took recon 0's counts as HEAD's on this build (recon 0 ran on an older LJ build, so P1 took
  its starting counts from its own lane before editing — `check_fd` read 60 / 0 there, not 60 / 2).
- **`check_lj`'s FIRST DRAFT PASSED ON HEAD's CODE, WHICH HAS NONE OF ITS SUBJECT** (7 / 0): a missing door skipped its
  arms in silence. Its §1 now names the doors it drives (`DOORS`) and reds on any the map lacks — HEAD's code reads 5 / 1,
  naming `_picks_pages`, `_open_hero_window` and `_close_hero_window`.
- **THE NEW TEXT'S READER, THE CLOSE-READ AND THE POSITIONAL READS RAN BESIDE RECON 1**, where the floor reads them before
  the pre-run's build: recon 1 ran on the build of 11:23, before their findings were folded. The two positional readers stopped
  on a usage limit part-way (A at 87 of its 107 rows, B before it had written its file) and were resumed from their saved work;
  both finished every row. Every mend after recon 1 is covered by the sweeps on the mends and the pre-run on the new build (§8).
- **THE FIRST LITERAL SWEEP LISTED A RED THAT WAS NOT READ AT ITS HOLDER** (*a test that quotes another test's code broke
  when that code changed; a later sweep caught it before the run of record*): `check_jr`'s two quotes of `check_gx` code P3 removed
  stood among its LOST rows, and LJ read only the documents' LOST rows at their holders, leaving the gates' to the recon. The
  sweep on the close-read's mends found it (§5). Recon 1, on the build before the repair, read `check_jr` §2 red as
  that sweep said, and `check_iu` §8 red on the routing's provisional close paragraph, which the close-read's counts replaced;
  its prediction had named both gates uncertain as readers of the report folder, each for a reason that was not the one
  (the missing report).

## §8 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A*), every step with its time (`PROGRESS.md` in LJ's work folder and
the files' own times, Pacific, 11 December). **What ran out of its order or missed its prediction, said first** (and §7):
- **The routing of record and the blocks' reader ran after the first lane edit** (§7): the subjects at 10:49, the blocks'
  reader's reply by 11:02:41, the first lane build at 10:16.
- **The new text's reader, the close-read and the positional reads ran beside recon 1** (§7), and their mends came after it.
- **Recon 1's prediction** (`report/predict/PREDICT_recon1.md`, 11:23) said 0 to 8 red targets, most likely the report-folder
  gates; two came, `check_iu` §8 and `check_jr` §2, both named there as uncertain readers of the report folder, and each red for
  another reason than the missing report it gave: `check_iu` on the routing's provisional third list, `check_jr` on two quotes
  of code a repair removed (§7).
- **The controls ran late, and one did not bite**: a combined run of five (K1–K5) and the HEAD arm ran at 10:40 (`logs/lj/`,
  104 / 6); the nine were written at 11:29:51 and dry-checked, and their first whole run was done at 12:48:10, after the fresh
  reader's mends. K7 passed 114 / 0 because `check_lj` §6 read a hero with no ordinary rune (FOUND AT LJ item 13); §6 was
  mended and all nine read red as they want at 12:49:43 (`logs/ctl4.out`), K8 new for the stacked pick. The closing check then
  found §6's Abilities arm could not fail either; K9 was added for it, and all ten read red as they want at 13:29:35 (`logs/ctl5.out`).
- **The fresh reader read the report before the stacked pick was fixed**, and its second HIGH changed the code and a gate after
  recon 1, its first the documents and the state; subset 2 (below) ran every target on that build. **The closing check ran beside subset 2**, and its mends —
  comments, documents, the state, `check_lj` §6 and control K9 — came after subset 2's build; the run of record read them.

- **The push check**: `origin/class-merge` at `17b668c`, local HEAD, no tracked change, at 10:01:57 (`push_open.txt`); and
  again before the landing: `origin/class-merge` at `17b668c`, local HEAD and the remote's own, no tracked change, at 14:45:34 (`push_close.txt`).
- **The readings at the open** (10:01:56): the player's 91 files by md5; 625 user-data folders; the boot time. The player's
  folder is read only for those md5s and that count: nothing written or launched there.
- **The designer's words** (`RECORD_LJ.md`): *"Build all three"*, and *"Keep all six"* for LI's calls.
- **The routing of record** (10:49:21, late — §7): 15 matched rows, 11 blocks named by hand, 37 blocks cut
  (`docs/reports/LJ-routing.md`).
- **Three gate censuses** before any repair (10:14:04, 10:16:35, 10:23:06: 149, 134 and 134 rows).
- **Recon 0** (HEAD's gates on LJ's game edit, 52 targets, predicted at 10:18, done 10:39:32): 29 red targets and the map
  scene, each repaired to intent (§5).
- **The six repairs** (P1–P6, arrived 10:54:08 to 11:16:44), each on its own lane, each lane's gate copies hashed to the
  work folder's.
- **The new gate**: `check_lj` 106 / 0 three times (11:02:41), then 115 / 0 with §3b and §6's premise (12:49:11), and
  117 / 0 with §6 reading each tab on a hero who has tiles there (13:29:03, on the final build).
- **Recon 1** (the whole battery on the build of 11:23:16, frozen first: 11:24 to 12:38:11): `check_de` 881 / 2, the two
  report-folder reds above, every other target green, `check_lj` 106 and the run harness among them.
- **The literal sweeps**: before recon 1 (`report/litsweep_final.tsv`: 132 LOST, 1,880 GAINED over 45 edited files), on the
  readers' mends (12:10:03, `logs/litsweep_round2.tsv` and `_round2b.tsv`: it found `check_it`'s broken join and `check_jr`'s
  quotes), and on the fresh reader's (`logs/litsweep_round3.tsv` and `_round3b.tsv`: one LOST, held only as other gates'
  messages; 25 GAINED, read at their holders). **The pin sweep** read 2,607 pins: the 3 known LOST, all in repaired gates.
- **The controls** (`tools/ctl_lj.sh`, `logs/ctl5.out`): ten, each an injection on its own clone of HEAD with LJ's code and
  gates laid on — K0 HEAD's own `map_screen.gd` under `check_lj` (5 / 1, the doors it lacks), K1 Done dark, K2 a Later back,
  K3 one press that does not choose, K4 Done spending an undecided draft, K5 the held count a door, K6 a held tile unbound, K7
  the read-only window binding its rune tiles, K8 Done clearing the queue, K9 the read-only window binding its cards — each
  read by its FAIL text.
- **Subset 2** (every battery target, three ways, on the build of 12:50:13; predicted at 12:53, `report/predict/PREDICT_subset2.md`):
  212 of 212 targets green, no script error (13:28:35), every count as recon 1's but `check_lj`'s
  (115 then) and `check_kv`'s (38 on the subset's lanes, 40 on recon 1's: its §6 counts the lane's own user folder).
- **The run of record**: `lanes/b1` (*Dawn of Decay IA final*, built 13:29:51, frozen to `lanes/b1.md5`, 1,413 files),
  13:30:17 to 14:45:02, `logs/run.out`: every suite and gate green with no throw, the run harness 22 / 382 / 8, `check_map_screen`
  complete, `check_ct_map` 83 / 0, `check_lj` 117 / 0, `check_kv` 40, and **`check_de` 881 / 0** — as its prediction
  (`report/predict/PREDICT_RUN.md`, written before the launch) said.
- **The read-back** (`tools/readback_lj.sh`, 14:45:10): the tree 1,413 files frozen, 1,413 after, none differing; the player's
  files 91, none differing; the user folders 625 → 625; the boot the same.
- **The listing**: `tools/listing_lj.sh` (its prediction first, `logs/lst.pred`), on a clone of the frozen tree with this report in,
  named *HZ recon*: the 46 gates that list `docs/reports` or read the newest report (LH's 24, the gates of LJ's tree that
  name `docs/reports` beside a directory listing, `check_lf` and `check_li`; `check_lj` names it only in a comment), each at its run-of-record count, 0
  failures, no Parse Error or SCRIPT ERROR; `check_jt` lists 220 reports, the newest this one, and `check_jr` holds 294
  documents at zero.

## §9 — THE READERS

- **The blocks' reader** (`report/blocks_reader.md.arrived`: the 37 blocks of the routing's cut read whole, against the build
  of 10:34 and the edit scripts written after it): six blocks stale after LJ (FOUND AT KD twice, TO WATCH IN PLAY's arrival
  item, LH's item 5, THE DRAFT LABEL's look-list row, THE FOUR OTHER CONJUNCTIONS), nine findings on the state plan (among them
  that the arrival item's archive dropped a live half, the relic hand-out, now kept as its own item) and three things owed and
  not planned (the supersession row, the WHERE's *Next*, and LJ's readings the plan recorded nowhere, which RULINGS OWED items 1
  and 3 and FOUND AT LJ item 8 now name); each folded into the state edits.
- **The new text's reader** (`report/newtext_reader.md.arrived`): every sentence LJ wrote up to the build of 11:23 — the
  documents' diffs and 337 comment lines LJ added to 24 gates — against the code (what was written after it, the fresh reader
  and the sweeps read): 2 HIGH, 9 MEDIUM and 9 LOW (§4), each tested at source and mended.
- **The close-read** (`report/close_read.md.arrived`): LJ's candidate state against HEAD's and LJ's finished work: 2 HIGH, 1
  MEDIUM and 5 LOW in its first list, 12 archive candidates (5,887 B) and 3 index rows (§6; `docs/reports/LJ-routing.md`). Its
  *`check_gx` §4b deleted* was false at source: the function stands and finds its tile by name. Its asides outside the state
  were mended where they are, but for `check_hz` §1b's two messages that still say *the draft column*: a reworded message
  moves `check_iu`'s census of ok() texts, and the arms they print under read the picks screen's row.
- **The positional readers** (A and B, `route/positional_lj_a.md.arrived` and `_b.md.arrived`; *they checked that every test
  which reads a fixed spot in the code still reads the right thing — all do*): the 214 reads the positional
  passes could not clear, of 489, 107 each, emulated on HEAD's tree and LJ's: 142 STANDS, 50 IN-PLACE, 20 LINE-SHIFT, 2
  OFF-SUBJECT and 0 UNPORTED. Both OFF-SUBJECT reads hold today: `gate_fixture`'s returning-body windows (four new ones run one
  line into a declaration LJ added, none holding a mark the walk reads) and `test_batch_bx` §2's `_arrival_next` window, which
  runs past its function over three variables to `_stage_of`, its needle inside the function's own text. Their sixteen soft spots are
  FOUND AT LJ item 11.
- **The closing check** (`report/closing_check.md.arrived`, on draft 2 and the code changed after the first read): 1 HIGH,
  3 MEDIUM and 13 LOW; the re-open logic it found sound (no loop, no skipped pick, waits behind a relic hand-out or a rune
  drop). Its HIGH: a comment in `scripts/map_screen.gd` still said Done ends the walk. Its MEDIUMs: the stacked pick re-opens
  only in an arrival, which the verdict and the plain words did not say; `check_lj` §6's Abilities arm could not fail
  (FOUND AT LJ item 13); and `check_gt` §1's comment still said *unshrunk*. Each was mended.
- **The fresh reader** on the assembled report (`report/fresh_reader.md.arrived`): 2 HIGH, 13 MEDIUM and 14 LOW, each tested at
  source and mended. Its HIGHs: the report said no gate was loosened, where `check_gt` §1 and `check_ia` §3a moved from 12 to 11
  with the tiles — GT §1's *shrink nothing* is now named overturned in part, in the state, `CLAUDE.md` and here; and Done left
  a second pick of a kind for the next arrival, which HEAD's walk answered at once — fixed in the code (FOUND AT LJ item 12)
  and held by `check_lj` §3b. Its MEDIUMs included this report's line numbers (JR §2: a record never cites one), *Loadout on
  every hero with a spec* (or awakened), the eight gates that call `_close_hero_draft`, the record's three rules against the
  five here, and S2-127's why.

## FOUND AT LJ

Each was found by LJ's own work — its repair readers, sweeps, readers and controls, or HEAD's gates run on its code — and each
is fixed in this batch unless it says otherwise.

1. **A WRAPPING LABEL GIVEN ITS WORDS OR ITS SIZE OUT OF ORDER, SIX TIMES** (P3's check_hn red, P5's report). IH §6's order is
   parented, then sized, then given its words; LJ's new code broke it in the hero window's empty-slot note (sized before its
   wrap, so a long *No core rune held…* kept its one-line width and ran 89 px past its slot), in both screens' tile text
   (given its words before its width: a rect 2,068 to 4,424 px tall, drawn transparent, a trap for any gate that reads it),
   and in three picks-screen labels a sweep of all 27 then found (the slot ledger, the row's state, the row's note). All six
   follow the order now.
2. **EVERY TILE DREW 3 PX TALLER THAN IT DECLARES** (P1's check_id red; P5's report): the tile's button keeps its own clear
   text, and a bottom margin that reached the foot added that text's line to it — 107 for the picks screen's 104, 103 and
   95 for the hero window's 100 and 92. Both margins are 0 now; `check_id` §1b's tile-size arm reads the picks screen's
   tiles, and no gate holds the window's 100 and 92.
3. **A HELD RUNE's DROP COVERED THE END OF ITS THIRD LINE, ELLIPSIS AND ALL** (P5's report: 24 of 32 held tiles with no core
   slot filled). A tile that carries Drop now cuts its words a line shorter; the whole reads on its hover.
4. **AN OFFER's HELD-BACK LINE WAS ON HOVER ONLY** (P6's report): where an offer held at least one card, why the others were
   held back (*waits on the Rune of … being equipped*, *already knows*) read only on a card's hover. A card held back always
   leaves a tile space, and the line is written there now too, with its whole on its own hover (`check_he` §4–§5 accept
   either).
5. **`check_lj`'s SETUP WAS A COIN FLIP, AND ONE RUN LOST IT** (100 / 2 on rp_4, after 106 / 0 twice): the Devout's held rune
   was rolled through `Run.grant_rune`, which can deal a crest rune — the bag takes it, so no hero held one and §4–§5 had
   nothing to read. The rune is chosen now (the first ordinary rune by id he can wear), and three runs read 106 / 0.
6. **THREE STALE PASSAGES `master.html` STILL CARRIED AFTER LJ's OWN EDIT** (found by LJ's sweep for the old screens' names):
   the scrolling pouch in three sections, the four places a sitting-out rune is named (the pouch and the draft's preview), and
   the pouch refusing an unequip. Each now names the Runes tab. `CLAUDE.md`'s old-name key gained *the rune pouch*.
7. **`IU-rules-census.tsv`'s S2-125 *why* SAID THIRTEEN** where `check_gs` §4 now counts fifteen door calls on thirteen
   surfaces (the hero window's two rune tiles ask twice: their words and their hover). The needle stands; the *why* is mended.
8. **`_close_hero_draft` STAYS WITH NO BUTTON CALLING IT**: Done commits and nothing leaves the screen unanswered, but eight
   gates do (`check_fh`, `check_gj`, `check_gp`, `check_gv`, `check_hk`, `check_id`, `check_ih`, `check_ii`), so it is their
   door, and every pick stays owed. Its comment says so.
   *Not a defect; recorded so a later sweep for callerless functions does not delete a gate's door.*
9. **ENGINE EXIT LINES, NOT A CHANGE**: a repair lane read `check_ia` and `check_gs` printing more *ObjectDB instances
   leaked* and *resources still in use* lines than at HEAD, and a verbose run of `check_gt` named the Music autoload's
   `battle.mp3` stream. Across whole runs they do not follow LJ: LI's recon 1 read `check_ia` 4 / 2 and `check_gs` 2 / 1, LJ's
   recon 1 `check_ia` 4 / 2 and `check_gs` none. No check reads them; nothing to fix.
10. **LJ's FIRST BUILD DROPPED THE ABILITY ROWS' SLOT LEDGER** (*Ability slots n of m*, BO §2's), and HEAD's `check_fh` §2 found
   it in recon 0 — run HEAD's gate against the new code first, doing its job. Restored before any repair began.
11. **WHERE THE NEW SCREENS' READS ARE THIN** (*places where a test could be fooled by a later change; none fails today*): the
   positional readers' sixteen soft spots, none fixed. Three rules pick a tile's text label (`check_gs` and `check_gt` the
   first wrapping one, `check_gx` the first more than 10 px down, `check_hc` and `check_hf` the second child), so a label added
   above a tile's words would mislead three of them; an upgraded card's tile is named *↑ name*, which `check_gt` §3's find by
   name misses (a red, never a silent pass); every find of a held rune reads the Runes tab's first page, safe while the holding
   cap is the page's eight; `check_ia` orders a window's labels by place; `check_hf` §4b's slot candidates carry no mark;
   `check_fd` reads the rune row's *name  (for X)* and *▸ *; **`check_gw` §2 stands at its ceiling, 96 of 96**, so the next
   gate that writes a hero field reds it; `check_de` reads each gate's report as its last print; `test_batch_bx` §2's
   `_arrival_next` window runs past its function (§9), so a needle naming `_draft_stage` or `_hero_draft_for` would be met
   outside it; 49 of `gate_fixture`'s returning-body windows end past their function; `check_if` §3c's nine-character
   *core rune* window reads a tile's cut text, so a cut ending at *core…* would red; `check_if`'s section reader ends a
   section at any all-capitals line; `check_ih` §5 compares the read-only window with the Abilities tab, one builder now, and
   no longer reads the Peddler's `scripts/kit_preview.gd`; the master stamp's 60-character window holds LJ's 93-character
   stamp; `test_batch_at`'s `CLAUDE.md` read is vacuous, as it was; and, on HEAD's tree too, `check_iz`'s `_s3_the_removal`
   holder region runs over a `static func`, which the census says none does.
12. **DONE LEFT A SECOND PICK OF A KIND FOR THE NEXT ARRIVAL** (the fresh reader's HIGH): the screen holds one row a hero and
   kind, and Done cleared the arrival's queue, so a hero owed two drafts (two earned at once, or one skipped and one new)
   answered one and the other waited a whole fight — and with a pick each fight the backlog never drained but by his card's
   Choose. HEAD's walk opened his screen again for each pick he owed. Done now hands the walk every kind it answered that is
   still owed, and the screen opens again at once; an undecided row never brings it back. `check_lj` §3b holds it, and LJ's control K8, which puts the cleared queue back,
   reds it (*the Berserker still owes 1 draft(s) and Done did not open the screen again on his draft row*).
13. **`check_lj` §6 COULD NOT SEE THE FAULT IT WAS WRITTEN FOR** (LJ's control K7): it opened the read-only window on the
   Pyromancer, who holds no ordinary rune, so a rune tile bound by mistake had nothing to be drawn on, and the control that
   binds every read-only rune tile passed 114 / 0; and its Abilities tab, on the same hero, drew no card a click could bind
   (the closing check). §6 now reads the Abilities tab on the Berserker, who carries the card §3 gave him, and the Runes tab
   on the Devout, who holds an ordinary rune unworn beside his core rune, each first shown to draw a tile for what it would
   bind; K7 reds it three ways (a tile bound to `_toggle_rune`, one to `_drop_held`, a Drop drawn) and K9 by the card bound
   to `_toggle_loadout`.

## NEEDS A RULING — THE MENUS BUILT; FIVE RULINGS OVERTURNED AND ONE IN PART

None is a figure. Each was built as the designer's *Build all three* asked; its way back is in LJ's RULINGS OWED, numbered
as the state numbers them:
1. One picks screen for every hero (IB §1, IB §2, ID §1's sections), its cards showing the start of their text with the
   whole, the computed block and a recipe line on hover, or a screen a hero in turn.
2. Done that never waits (ID §1), or a Done that waits on every row.
3. One hero window with two tabs (IB §0.1) and the read-only window from a draft (HZ §1), or the rune panel, the Kit panel
   and the flat preview back; a rune's rule cut on its tile at 11 and whole on hover (GT §1 in part), or each rule whole at
   12 on a taller tile; from a draft the window opens on Abilities, so a core rune that sits out is one tab away.
4. The slimmer card, or the Runes and Kit buttons back.
5. Not taken, and open: the picks a fight pays and every figure, the hero sheet, and whether the three read quicker, which is
   play's to say.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

No gate. `check_jr` §2 retires two quoted pairs (§5); `check_lj` replaces no gate; every gate that read the old screens is
re-pinned to the new ones (§5).

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LJ ran Lane A's floor (`docs/instrument-rules.md`), the
   routing of record and the blocks' reader late (§7): the push check, the routing of record, the blocks' reader, the premises
   read at source, the literal sweep, the documents replayed from HEAD behind a hash guard, the new text's reader and the
   close-read, a recon, a new gate (`check_lj`), the positional reads, the controls, the fresh reader on the assembled report,
   the pre-run, the landing and the two ceiling readings.
2. **What was decided, and what is out of scope** — the map's three menus rebuilt as the designer's *Build all three* asked
   (one picks screen, one hero window, a slimmer card), overturning HZ §1, IB §0.1, IB §1, IB §2 and ID §1, and GT §1 in part; LI's six calls kept
   (*Keep all six*). **Out of scope at LJ**: how many picks a fight gives and every figure (balance parked); the hero sheet; the
   Peddler's preview. **Still open, the designer's**: LJ's RULINGS OWED (each overturn's way back); LH's items 4 (the pairs)
   and 5; LG's items 2 (Mana Shield) and 5; LF's items 1–6; LD's items 1–5 (bounties); KJ's RULINGS OWED items 1–8; the
   readings KK to LD and LF's to LI's; the look-list rows open, THE MENUS among them. **Parked by the deferral**: KQ's three questions, KP's two,
   GU's two prices and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LJ.md`); the screens drawn before and after
   (LJ's work folder, `scratch/shots/`); the three gate censuses, the six repair reports and the blocks' reader (LJ's work
   folder); every fact about the code as a file and a function (THE RECORD's FACTS, §1–§3).
4. **The open questions, both branches decided** — none of LJ's is open: each overturn is built and its way back named (NEEDS A
   RULING). **The next batch is the designer's**: play the new menus (the look-list's THE MENUS), LE's rulings 2 and 3, the
   review's D1 and D3–D6, or the next core system (bounties stand unpicked).
5. **The room** — `CLAUDE.md` 549,835 B, 43.05 KiB under its 580 KiB; `docs/state.md` 532,415 B, **0.06 KiB under its
   520 KiB** (LJ wrote 3,504 B and archived 1,927). The next batch archives before it writes: the close-read's other eleven
   candidates (5,568 B, `report/close_read.md.arrived` in LJ's work folder) are where it starts.
