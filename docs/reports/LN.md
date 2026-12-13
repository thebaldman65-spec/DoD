# Batch LN — The Road's Shops in the Hero Window's Look

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: the designer's message of 12 December, which LM's decision split into three
batches, asked, verbatim and in part, to **"make the UI on the battle screen, the peddler, and the blacksmith screens look sleek
and clean like you did for the nameplate menus."** LM did the battle screen. After LM landed the designer pressed **"Start LN"**
(`RECORD_LN.md` in LN's work folder). LN reads *the nameplate menus* as LM did — LJ's hero window, opened from the map's
nameplate, and LJ's picks screen — and builds the Peddler and the Blacksmith in their look (`DECISION_LN.md`). **No question was
put back** (`CLAUDE.md`'s *DO NOT ASK*), and balance stays parked by the designer's word (1 December, after KQ): **no price,
count, authored word or door moved.** LN declares **Lane A**: the two screens are named by twenty-seven gates (twenty-five read them), a new script and a
new gate join the tree, `check_parse`'s count rises by two and `check_ln` takes a row.

**THE VERDICT: BUILT AS ASKED — THE PEDDLER AND THE BLACKSMITH IN THE HERO WINDOW's LOOK, ONE LOOK IN ONE SCRIPT, A LONG
COMMISSION CARD's WORDS CUT; AND THE RUN OF RECORD HELD EVERY LINE**
- **One look, in one script** (§1): `scripts/look.gd` holds the hero window's ground, the picks screen's card, the fight's
  button colours and gold, and builds one theme from them; each screen loads it and hands the theme to everything it lays
  on the screen. The fight keeps LM's copy; a new gate holds the two equal.
- **The Peddler** (§2): the window's dark ground, the title and the gold count in gold, a thin rule under the top band, the
  three headings in the window's amber, green and violet, the supplies as rows with their words at the left, each rune on the
  counter a card with its words in the rune's blue and Buy at the card's right, Leave in gold. Four of the longest ordinary rune
  offers still fit the column unscrolled (longer engine runes scroll it).
- **The Blacksmith** (§3): each commission a card — the hero an amber heading, the upgrade in gold, the card it goes on, what
  it does, then the card's own words — **past seven lines, laid as one paragraph and, where still too long, cut by whole words, the
  whole on the card's hover** (words that fit stand as written) — so every card holds its Commission and stands clear of
  Leave. **HEAD's Blacksmith stretched a card to hold the longest words, 477 px against its 400 (the two beside it 437 and
  417); dealt in the middle, it ran under Leave**; the cut mends that.
- **A new gate, `check_ln`** (§4), 55 checks, and nineteen controls — each a deliberate break of the work, each caught by the
  gate.
- **What it does not do**: no authored word, price, count, refusal or door on either screen moved (a long commission card's
  words are cut, the whole on hover); every column, the top band's buttons and Leave stand where they stood (inside the columns,
  Buy sits at the rune card's right, the rune cards stand 6 px apart where they stood 10, and each Commission sits 8 px
  inside its card's edge, 16 px narrower); the kits' preview keeps its own frame (its buttons and
  hovers wear the look); the fight is untouched (`scripts/battle.gd` unchanged from HEAD). The run's
  start comes next, in LO.

## IN PLAIN WORDS

- **The Peddler and the Blacksmith now look like the hero window on the map**: a dark background, gold titles, rounded dark
  cards with a thin edge, and the same buttons as the fight.
- **At the Peddler**, a thin line runs under the top row (Treat a Wound, your gold, Ward the Road); the three headings are in
  three colours; each rune for sale is a card with its Buy button on the right.
- **At the Blacksmith**, each of the three offers is a card. If a card's own text runs past seven lines, its lines are run together
  as one paragraph; if it is still too long, it is shortened with "…" and the full text shows when you rest the mouse on the
  card. Shorter text stands as written. Before LN, one long text
  could stretch its card down over the Leave button.
- **What did not change**: what anything costs, what the shops sell, the words on the buttons, and where the columns and the
  Leave buttons stand.

## THE RECORD's FACTS, CHECKED AT SOURCE

- **The designer's words** were said in this conversation on 12 December; LM's work folder holds them verbatim (`RECORD_LM.md`),
  and *Start LN* is in `RECORD_LN.md`.
- **The look the designer named** (`scripts/map_screen.gd`): the hero window's and the picks screen's ground, `const HW_BACK :=
  Color(0.05, 0.045, 0.065, 1.0)` and `const PK_BACK := Color(0.05, 0.045, 0.065, 1.0)`; the picks screen's card,
  `panel.add_theme_stylebox_override("panel", _pk_box(Color(0.09, 0.08, 0.11), Color(0.26, 0.24, 0.3), 1))`, `_pk_box` rounding
  its corners 6; its cut of a card's words, `_pk_clip`, by whole words with an ellipsis.
- **The fight's look** (`scripts/battle.gd`, LM): the `LOOK_*` constants and `UPGRADE_GOLD`, and `_fight_theme`, which builds the
  buttons' boxes from them.
- **The Peddler at HEAD** (`scripts/shop_screen.gd`, `_draw_screen`; the third heading in `_draw_bag_sale`): `bg.color = Color(0.08, 0.06, 0.10)`; the title in
  `Color(0.85, 0.78, 0.62)`; every heading in `Color(0.85, 0.82, 0.75)`; Godot's own buttons and panels; each rune a
  `PanelContainer` holding one label in `Runes.RUNE_TINT` and a Buy of `Vector2(140, 34)` spanning the card.
- **The Blacksmith at HEAD** (`scripts/blacksmith_screen.gd`): `_draw_screen` lays `bg.color = Color(0.09, 0.06, 0.05)` and
  Leave at y 630; `_draw_pairing` three `PanelContainer` cards, `panel.custom_minimum_size = Vector2(365, 400)`, the hero's name in `Color(0.85, 0.82, 0.75)`, the
  upgrade in `Color(1.0, 0.9, 0.5)`, the card's own words whole (`about.text = Classes.resolve_values(ab.description)`).
- **What HEAD's Blacksmith did with a long card**: `check_ln`'s HEAD arm (K0, §4) dealt the corpus's three longest card words
  to HEAD's screen, the longest in the middle, whose span covers Leave's: Kill Command's card stretched to 477 px against its
  400 and ran under Leave (its foot at 667, Leave's top at 630; *a card runs under Leave*).

## §1 — ONE LOOK, IN ONE SCRIPT

**`scripts/look.gd` is new** (`extends RefCounted`, no `class_name`). It holds:
- **the ground**, `GROUND`, the hero window's `HW_BACK`; **the card**, `CARD` and `CARD_EDGE`, the picks screen's fill and edge,
  with `CORNER` 6, `CARD_PAD` 8 at the sides and `CARD_PAD_V` 6 above and below;
- **the fight's colours**, under their own names — `FILL`, `EDGE`, `FILL_HOVER`, `EDGE_HOVER`, `FILL_LIT`, `FILL_DARK`,
  `EDGE_DARK`, `TIP`, `TEXT`, `TEXT_HOVER`, `TEXT_DARK`, `QUIET` — and `GOLD`, the fight's `UPGRADE_GOLD`;
- **the window's other colours**: `TITLE_GOLD`, the three headings' `HEAD_AMBER`, `HEAD_GREEN` and `HEAD_VIOLET`, and `RULE`;
- **`theme()`**, built once (`static var _theme`): the buttons' five boxes in the fight's colours with gold when pressed, the
  check boxes bare, `PanelContainer` and `Panel` as the picks screen's card, the drop-down list's box, and the tooltip's;
- **`box()`**, one flat box (a one-pixel edge, the look's corners); **`wear(root)`**, which connects the screen's
  `child_entered_tree` and hands the theme to each Control laid on it whose theme is unset; **`clip()`**, the picks screen's
  cut of a card's words (§3), and **`fits()`**, the test the cut is made by.

**Preloaded, not a global class.** Each screen reads it as `const Look := preload("res://scripts/look.gd")`. A new
`class_name` reads stale in a game whose class cache predates it; a preload resolves by path. `look.gd` names no autoload, so
the preload is safe in a `--script` gate too (`CLAUDE.md`, *NEVER preload A SCRIPT THAT NAMES AN AUTOLOAD*).

**The fight is not touched.** LM's `LOOK_*` constants stay in `scripts/battle.gd`, which is byte-identical to HEAD. The reader
census (`report/census_readers.md.arrived` in LN's work folder) found no source reader of them, and `check_ll` §7 reads them live,
so moving them would have touched the fight for no change on screen. **`check_ln` §1 holds every colour the look shares with
the fight, and its corner, equal to the fight's** — fourteen pairs, read through each script's constant map — and the ground equal to the hero
window's and the picks screen's.

**Why a theme passes this way.** Both screens are `Node2D` scenes, and a theme passes down through Controls, not through a
`Node2D`, so `wear` hands it to each Control as it joins the screen; everything laid inside one inherits it. Both screens redraw
by freeing their children and laying them again, and each new child takes the theme as it arrives.

## §2 — THE PEDDLER

`scripts/shop_screen.gd`, every change:
- **`_ready`**: `Look.wear(self)` before the offers are rolled and the screen drawn.
- **`_draw_screen`**: the ground `Look.GROUND`; the title and the gold line in `Look.TITLE_GOLD`; **a one-pixel rule** — a
  `ColorRect` at `Vector2(20, RULE_Y)`, `Vector2(1240, 1)`, `Look.RULE`, taking no clicks — under Treat a Wound and Ward the Road
  (which end at y 116) and above the headings (y 130); SUPPLIES in `Look.HEAD_AMBER`, RUNES in `Look.HEAD_GREEN`; each
  supply's row `btn.alignment = HORIZONTAL_ALIGNMENT_LEFT`; each rune's label at `RUNE_WORDS_SIZE` (13, was 14), still one label
  in `Runes.RUNE_TINT`; its Buy `Vector2(140, RUNE_BUY_H)` (30, was 34) at font 14, `size_flags_horizontal =
  Control.SIZE_SHRINK_END`, so it stands at the card's right at its own width; the cards `RUNE_CARD_GAP` (6, was 10) apart; the
  spent line `Look.QUIET`; Leave in `Look.GOLD`.
- **`_draw_bag_sale`**: SELL A RUNE NOBODY WEARS in `Look.HEAD_VIOLET`; its empty line `Look.QUIET`.
- **The kits' preview** (`scripts/kit_preview.gd`, untouched) is laid on the Peddler as a Control and sets no theme of its own,
  so `Look.wear` reaches it: its three buttons and its hovers wear the look, its frame keeps its own colours (the close-read's
  first MEDIUM; LN's reader census had seen it, and the first texts called the preview untouched).

**Why the rune's words stay one label.** The decision first set the name over the words, as the picks screen does. The census
found the label read whole by `check_he` §6 (its tint) and `check_gs` §4b (its text), and `check_hc` §1 counts the tinted labels;
splitting it would have re-pinned three gates for a small gain. The card's frame, the words' size and Buy at the right give the
clean read; the label is unchanged in what it says.

**What fits.** `check_gt` §2 holds that four ordinary offers — every seat's longest — fit the rune column (470 px) unscrolled.
The look's card margin first pushed them to 482 px (`check_gt` red on the first build, run at 13:29); the words at 13, Buy at 30 px and
the gap at 6 bring them to 450 px (`check_gt` 6828 / 0).

## §3 — THE BLACKSMITH

`scripts/blacksmith_screen.gd`, every change:
- **`_ready`**: `Look.wear(self)`.
- **`_draw_screen`**: the ground `Look.GROUND`; the title and the gold line in `Look.TITLE_GOLD`; the flavour and the empty line
  `Look.QUIET`; Leave in `Look.GOLD`.
- **`_draw_pairing`**: the hero's name `Look.HEAD_AMBER` (a heading in the window's amber); the upgrade `Look.GOLD` (the same
  colour as before, now read from the look); the card it goes on and what the upgrade does in `Look.TEXT`; the card's own words
  `Look.QUIET`, **cut where they do not fit**: `if not Look.fits(font, whole, 335.0, 12, ABOUT_LINES):`, then `about.text =
  Look.clip(font, whole, 335.0, 12, ABOUT_LINES)`, and where the cut took words, `panel.tooltip_text = whole`.
- **`const ABOUT_LINES := 7`**, after `var offer`.

**Why the cut.** A commission card is laid at 400 px and grows to hold its words, so the three stand level only while each fits.
`check_ln` §3 deals the corpus's three longest card words to the screen; on LN's build of 13:30:30 (the look's card margins in)
they needed 489, 449 and 429 px, and the first two ran below Leave's top (their feet at 679 and 639, Leave's top at 630) — the
second, in the middle slot, whose span covers Leave's, under Leave itself. **HEAD's own screen failed the same way** (§4's K0:
the longest dealt in the middle, 477 px, its foot at 667 over Leave). The hero
window's answer to a long card is to cut its words and give the whole on hover, and seven lines leave the card its height with
the longest upgrade beside them: 389, 389 and 369 px on LN's build. **The cut is the picks screen's own rule** —
`Look.clip` is `_pk_clip` copied into the look, and `check_ln` §1 holds the two equal over 72 cuts — so a card reads the same
wherever it is cut. **A card whose words fit is not touched and carries no tooltip** — its line breaks too: the picks screen's
cut lays a text as one paragraph whether or not it cuts, so the Blacksmith asks `Look.fits` first and calls the cut only for words
that run long (words past seven lines that fit once laid as one paragraph come back as one paragraph, uncut, with no hover) (positional reader A's sixth soft spot, FOUND AT LN item 3; `check_ln` §3 deals the three shortest card words with a
line break — Shieldwall's, Reality Fracture's and Heal's — and asserts each as written, with no tooltip).

## §4 — THE GATES

**`check_ln` is new** (55 checks; `run_battery.sh` runs it after `check_ll`; its `baselines.json` row after `check_ll`'s):
- **§1 one look, one place**: the thirteen colours and the corner the look shares with the fight equal the fight's; the ground equals the hero
  window's `HW_BACK` and the picks screen's `PK_BACK`; the theme is built once; its five button states are the look's box (a
  one-pixel edge, the look's corners) in the fight's colours; its `PanelContainer` and `Panel` are the picks screen's card with
  their own margins; its tooltip box is the look's; **the look's card is the picks screen's** (the source holds `_pk_box(Color(0.09,
  0.08, 0.11), Color(0.26, 0.24, 0.3), 1)`, the look's `CARD` and `CARD_EDGE` equal those two colours, and `_pk_box` given them
  rounds as the look does); **the look's cut equals the picks screen's** over 72 cuts (24 cards at one, three and seven lines).
- **§2 the Peddler**, opened with a full pouch and four offers: the ground; every Control laid on the screen carries the theme
  (25 of 25); the title and the gold line in `TITLE_GOLD`; the rule one pixel high, in `RULE`, taking no clicks, between the
  band's buttons and the first heading, as wide as the band; the three headings in their colours; all eight supplies' rows in the
  look's box, words at the left; every rune card in the card's box, its words in `RUNE_TINT`, Buy at the card's inner right at
  less than half its width; Leave in gold; every button and label outside the two scrollers inside the screen.
- **§3 the Blacksmith**, dealt the corpus's three longest card words (each with the fitting upgrade whose words are longest),
  the longest in the middle, whose span covers Leave's:
  the ground; the theme on all eight Controls; the title in `TITLE_GOLD`; Leave in gold; every card in the card's box, the hero
  in amber, the upgrade in gold; each card's words need no more than its 400 px; Commission inside its card; every card's foot above
  Leave's top and clear of Leave; a cut card's tooltip is the whole; at least one of the three is cut (so the cut is read, not assumed); then the corpus's
  three shortest card words that carry a line break, dealt again: each stands as written, with no tooltip.
- **§4 the player's files** as the gate found them (the run save, the profile, the relics; the gate writes scratch copies only).

**What `check_ln` cannot read**: whether the screens look sleek — the designer's eye, from the pictures and in play (the
look-list's THE ROAD's SHOPS row). The screens' words, prices and doors stay held by the gates that held them (`check_gt`,
`check_gs`, `check_hk`, `check_lc`, `check_ld`, `check_id`, `check_fh`, `test_batch_bk` and their kin); none was edited.

**The controls** (`tools/controls_ln.py`, one clone of the candidate each, named for the controls' own user folder; each
prediction written first): K0–K17 on the 13:42:47 build (`report/PREDICT_controls.md`), K18, K0 and K10 on the 14:06:55 build
(`report/PREDICT_fix6.md`), and **all nineteen again on the 14:38:02 build — the final code and gate; the 14:43:45 rebuild under subset 2 and
the run of record changed only the design notes and the routing record — (`report/PREDICT_final.md`): each red at the FAIL
text named, no script error**.
K0 lays HEAD's two screens beside LN's `look.gd` — `check_ln` 54 / 16 on the final code (one check skipped behind a
guard), the look's arms on both screens red, the scene and deal checks and §1 green; its §3 reads *a card runs under Leave*
(HEAD's middle card, Kill Command's, 477 px). K1–K7 break the Peddler (no theme; the
ground; the rule taking clicks; Buy spanning the card; the supplies' words centred; SUPPLIES in green; the rule above the
band's foot), K8–K11 and K17 the Blacksmith (no theme; seven lines made fourteen; no tooltip; the hero plain; Leave plain),
K12–K15 the look (its gold off the fight's; its cut skipping a place; the card's margin; the card's fill), K16 the Peddler's
title, and **K18 the repair's arm**: the Blacksmith's cut put back in its first form, laid on every card, reads red at *a card's
words that fit did not stand as written with no tooltip* (Shieldwall, Reality Fracture and Heal each *changed, tooltip set*), while
K0 — HEAD's screens, which laid the words whole — reads that check green, the HEAD arm. **The predictions' misses.** On the first run K9 named *a card runs under Leave* and it did not appear — at fourteen lines the
first form's one paragraph fit in 409 px, the card's foot at 599 — so K9 read red on its other two arms (*need 409 px of its
400*, *none was cut*); K1's named FAIL on the cards carried one entry more than named, Buy's place (with no theme the card has no margin, so
Buy ends 8 px right of where the margin would end it); K0 read 16 FAILs against about 14 named; after FOUND item 3's fix `PREDICT_fix6.md` put K0 at
54 checks and it read 53 (the check skipped behind a guard), and K18 at 53 / 1, which read 54 / 1. On the final code K9, its words keeping their breaks and the
longest dealt in the middle, reads *need 489 px of its 400*, *foot below Leave's top*, *runs under Leave* and *none was cut*
(55 / 2, as named); K8 and K14 each read two FAILs where `PREDICT_final.md` named one — both at the arm named, as on their first
run (K8: no theme, and so no card in the look's box; K14: the card's margin, on `PanelContainer` and on `Panel`).

**Rows moved**: `check_parse` 294 → 296 (two scripts more to parse, `scripts/look.gd` and `check_ln.gd`); `check_ln` 55, new.
No other gate and no other row moved.

## §5 — VERIFICATION

**Each run in this table had its prediction written before its launch** (`report/PREDICT_*.md` in LN's work folder; one
prediction elsewhere did not, below); times are from the logs.

| run | tree | what | result |
|---|---|---|---|
| subset 1 | the 13:30:30 build (the two screens and `look.gd`; no gate, row or document yet) | 76 targets: the 27 files that name the two screens, the gates that walk `scripts/`, the GAINED literals' holders, `check_parse`, `check_ed`, `check_ea`, `check_ll` — HEAD's gates on LN's code | 13:33:09–13:50:02: **75 of 76 at their rows, no script error; `check_parse` 295 against its row of 294 — the one red named** (`scripts/look.gd` one more script to parse; its row owed, written after) |
| controls | clones of the 13:42:47 build (K0–K17), of the 14:06:55 build (K18, K0, K10) and of the 14:38:02 build (all nineteen; the final code) | K0–K18, `check_ln` each | 13:43:39–13:44:20, 14:07:43–14:07:48 and 14:38:14–14:38:56: **all red at the FAIL text named, no script error** (§4) |
| recon 1 | lanes/r1, built 13:55:40 (every edit then made; before the folds of §6 and FOUND item 3) | the whole battery, 216 targets | 13:56:01–15:11:34: **exactly as named** — `check_iu` 170 / 1 at *§8: docs/reports/LN-routing.md is not in the tree* (the routing record is built from its fills, written after this tree) and `check_de` red by it alone (*FELL to 170*, *went REDDER*); every other target green at its row (`check_ln` 52 then, `check_parse` 296, `check_gt` 6828, `check_gs` 852, `check_ku` 88, `check_kv` 40), the harness 22 / 382 / 8, no script error, no timeout |
| subset 2 | the final candidate (the 14:43:45 build) | 155 targets: every gate that opens the state or the archive, the report folder, the master, the changelog or the design notes, subset 1's 76, `check_ln`, `check_parse`, the manifest's two gates, `check_gw`, `check_ec`, `check_da`, `check_iu` and the stamp gates (`report/sub2_targets.txt`; the other 61 targets, `check_de`, `check_ku` and `check_kv` among them, left to the run of record) | 15:11:59–15:35:57 on three clones of the 14:43:45 build: **all 155 green at their rows, no script error — exactly as named** (none named red; `check_iu` 186, the routing record in; `check_ln` 55) |
| the run of record | lanes/b1, the final candidate (the 14:43:45 build again), frozen | the whole battery | 15:37:33–16:53:14: **every line held** — the 216 targets green at their rows, `check_de` 893 / 0, exactly as named (none named red): `check_ln` 55, `check_parse` 296, `check_iu` 186, `check_gp` 439, `check_ku` 88, `check_kv` 40, the harness 22 / 382 / 8, no script error, no timeout. The read-back (16:53:32): the frozen tree at its 1,559 md5s, the player's files unchanged (read by hash only), the user-data folders 625 → 625 |

**The predictions' times and misses.** Every prediction file predates its launch, by the files' own times: `PREDICT_sub1.md`
13:33:06 (subset 1 13:33:09), `PREDICT_controls.md` 13:43:36 (13:43:39), `PREDICT_recon1.md` 13:55:54 (13:56:01),
`PREDICT_final.md` 14:37:56 (the rebuild 14:38:02, the controls 14:38:14), `PREDICT_sub2.md` 14:51:26 (15:11:59), `PREDICT_RUN.md`
15:37:28 (15:37:33). One does not: `PREDICT_fix6.md`'s header says *written 14:06:49 before the rebuild*, but the file was last
written 14:07:27 — after the 14:06:55 rebuild and `check_ln`'s 14:06:57 run on it (54 / 0) — so its `check_ln` line is not proven
before that run; its control lines precede the controls' launch (14:07:43). The misses: §4 tells the controls'; recon 1, subset 2
and the run of record read exactly as named.

## §6 — THE READERS, AND LANE A's FLOOR

**Lane A's floor, step by step**, with what each found:
- **The routing of record — late.** The subjects (`report/subjects.md` in LN's work folder) were matched against HEAD's state at
  13:54:08, **after the first edit reached a lane (13:28)**, where the floor puts it before any edit: a fifth batch running that
  missed the step at its open. HEAD's state did not move between, so the match is the one the open would have made. The record
  is `docs/reports/LN-routing.md`: 9 rows matched by a trigger, 3 blocks named by the record, the core's 15 — 27 blocks, cut and
  read.
- **The readers' census** (`report/census_readers.md.arrived`, 13:25, before the first edit): the 27 files that name the two
  screens, by kind — SOURCE, LIVE, BOTH, or NEITHER (two: a comment, a scene name) — which settled §1's *the fight keeps its copy* (no source reader of the `LOOK_*`
  constants), §2's *the rune's words stay one label* (`check_he` §6, `check_gs` §4b, `check_hc` §1), and the kits' preview's
  theme (*a direct child Control, would take the Peddler's theme*), which the first texts then mis-stated (FOUND item 4).
- **The close-read** — the blocks' reader and the new text's reader in one (`report/close_read.md.arrived`): **HIGH 0, MEDIUM 2,
  LOW 7**, every one tested at source and true, every one folded (the report's head kept *no word moved*
  until the fresh reader): the kits' preview called untouched while the look reaches its
  buttons (kept, and said); the Blacksmith's hover on uncut cards (the same fault as FOUND item 3); and seven wording slips — every card's words laid as one
  paragraph with no text saying so (and *no word moved* made *no authored word*), the Buy button's height in a comment (30, not the supplies' 32), `check_ln`'s header and note claiming the scrollers' contents, the
  state heading's paraphrase in the designer's italics, *nothing else reads* the fight's look (two gates do), the changelog and
  the design notes disagreeing on what ran under Leave, and `check_ln`'s §1 header leaving out the cut it holds. Every routed
  block's present-tense claim about the shops, the look and the next batches held.
- **The positional reads**: the mechanical passes (`route/pos1/`) took 489 reads of the battery that pick by place — a window,
  a line, a fixed width — and settled 311; two readers took the other 178 (`route/positional_ln_a.tsv`, `_b.tsv`). **Reader A:
  STANDS 76, IN-PLACE 12, LINE-SHIFT 1; reader B: STANDS 60, IN-PLACE 26, LINE-SHIFT 3; OFF-SUBJECT 0 and UNPORTED 0 on both** —
  every read still asks its question on LN. Two of reader A's soft spots were LN's and are fixed: the cut flattening a card that
  fit (FOUND item 3) and `check_ln`'s one source needle passed through a variable, so the pin manifest could not bind it — it is
  written inline now and the manifest holds it (2,607 → 2,608 pins). The rest hold today and are left for a later batch (FOUND
  item 5).
- **The literal sweeps** (`logs/litsweep_1.tsv` to `_4.tsv`) and **the pin sweeps**: on the folded build, LOST 4 — four names
  in the state's replaced WHERE line (`_show_actions`, *Space summons*, `_fight_theme`, `_on_tab_pressed`), each held by a gate
  that reads `scripts/battle.gd`, not the state — and the pin sweep 0 rows. On the final build (`litsweep_5`): LOST 4, the same; GAINED 868, 231 new since `_4` —
  220 in the routing record, new to the tree, 10 in `check_ln.gd`, one in `look.gd` (`hover_pressed`) — each holder that reads the
  report folder in subset 2, which held; the pin sweep 0 rows on 13 edited files. The GAINED literals' holders were read as subset 1 (litsweep_1's
  120) and by hand (litsweep_4's 42 new), none an absence needle on it; the rest, each held by a battery gate, ride recon 1 and the
  run of record.
- **The controls**: nineteen, each red at the FAIL text named, all again on the final code (§4).
- **The fresh reader** (`report/fresh_reader.md.arrived`), on the assembled report against the candidate of 14:11:28, before
  the run of record: **HIGH 1, MEDIUM 8, LOW 17**, each tested at source. The HIGH was true: the texts said the longest card ran
  *under Leave* where `check_ln` dealt it at the left, whose span does not meet Leave's — its foot below Leave's top, beside it
  (FOUND item 6, fixed in the gate and in every text). The MEDIUMs: *no word moved* and *every button stands where it stood*
  claimed too much (the cut changes a long card's words; Buy moved to the card's right) — mended; fifteen controls had run on a
  superseded build — all nineteen ran again on the final code; the predictions' misses were mis-told — told again (§4);
  *five button states* where the gate read four — the fifth added; the reading of the GAINED literals' holders claimed too much —
  narrowed; the pictures predated FOUND item 3's fix — the final code's taken (`f1_*`); the routing record's cut in
  characters — given in bytes. Every LOW folded but two kept: FOUND item 5 stays in this report (none of its soft spots is red,
  and the state has 5.14 KiB of room), and the verdict keeps a script's and a gate's name beside its plain claims.
- **The closing check** (`report/closing_check.md.arrived`), on the near-final text beside the run of record: **HIGH 0,
  MEDIUM 6, LOW 6**, each tested at source and true — the plain words and two items missed the run-together case (Summon Ursus
  and Summon Canis, run together and uncut); two builds were each called the final candidate; the final build's literal sweep
  went untold; §5's opening claimed every prediction; the fresh reader's LOWs were called all folded; the verdict's *400* hid
  HEAD's other two cards at 437 and 417; and six smaller slips. Every one folded here; three loose phrases in the run's own tree
  are kept as it read them and owed to LO (FOUND item 7).

## FOUND AT LN

Each was found by LN's own work — its new gate, its controls, its readers and sweeps, or HEAD's gates run on its code — and each
is fixed in this batch unless it says otherwise.

1. **HEAD's BLACKSMITH STRETCHED A LONG CARD UNDER LEAVE.** A commission card is laid at 400 px and grows to its words, laid
   whole, so the longest (Kill Command's) stretched its card to 477 px, its foot 37 px below Leave's top; dealt in the middle
   slot, whose span covers Leave's, it runs under Leave itself (`check_ln`'s HEAD arm, K0: *a card runs under Leave*). No
   gate read a card's height before `check_ln` §3. **Fixed** (§3): words past seven lines run together as one paragraph and,
   where still too long, cut by the picks screen's rule, the whole on hover; K9 (fourteen lines) reads it red.
2. **THE LOOK's CARD MARGIN PUSHED FOUR RUNE OFFERS PAST THEIR COLUMN** — 482 px in `check_gt` §2's 470, on LN's first build,
   red in `check_gt` on the lane before any other gate ran. **Fixed** (§2): the words at 13, Buy at 30 px, the cards 6 apart —
   450 px.
3. **THE CUT FLATTENED A CARD THAT FIT** (positional reader A's sixth soft spot, tested at source). The picks screen's cut, copied
   into `Look.clip`, lays a text as one paragraph — its line breaks made spaces — whether or not it cuts, and the Blacksmith's
   first form called it on every card and set the tooltip wherever the text changed, so a card whose words carry a line break and
   fit lost the break and gained a hover it did not need, against this report's and the design notes' *a card whose words fit is
   not touched*. **Fixed**: `Look.fits`, the test the cut is made by; the Blacksmith cuts only words that do not fit and sets the
   tooltip only where the cut took words. `check_ln` §3 +2 (54); K18 (the first form put back) reads it red, HEAD's screens green.
4. **THE KITS' PREVIEW WAS CALLED UNTOUCHED** (the close-read's first MEDIUM). `Look.wear` hands the theme to each Control laid
   on the Peddler, and the kits' preview is one with no theme of its own, so its three buttons and its hovers wear the look while
   its frame keeps its own colours — the readers' census had said so before the first edit, and the first texts (the state's
   item 4, the decision's *the kit preview's own window*) called it untouched anyway. **Kept and said**: the preview's buttons in
   the look match the Peddler around them; the state's item 4, the look-list row, the design page and the changelog say what it
   wears, and the way back (its buttons Godot's again) is named. No gate reads the preview's look.
5. **THE POSITIONAL READERS' SOFT SPOTS**, none LN's and none red today, left for a later batch: `check_gw` §2 at 96 sites, its
   ceiling (one more hand-set anywhere in the battery reds it); `check_is` §5's two rows at exactly 400 B (THE SHARE CENSUS, FOUND
   AT JK); the stamp gates' two-letter batch code; `check_gs` §4b's live read assuming the Peddler's rune words are one label;
   `test_batch_bx` §4b's quote-parity pick, which a trailing comment holding a quote on a code line of either screen would flip;
   `check_iq` §2b's statline shape, which a card name before an em dash in the Blacksmith's design-page line would wake; and census
   rows and anchors stale since LJ (`check_gt`'s `_label_with` has no caller; `check_hc`'s and `check_gx`'s anchors moved to LJ's
   tiles), the same on both trees.
6. **`check_ln` ASKED A CARD's HEIGHT, NOT WHETHER IT MET LEAVE** (the fresh reader's HIGH, tested at source). §3 dealt the
   longest at the left, whose span does not meet Leave's, and read only the card's foot against Leave's top — so the texts said
   *under Leave* of a card that stood beside it. **Fixed**: §3 deals the longest in the middle and asks both the foot and the
   overlap (*a card runs under Leave*), §1 reads the fifth button state (`hover_pressed`) — 55 checks — and every *under Leave*
   in the report, the state, the changelog, the design notes and the Blacksmith's comment now says what the screen did.
7. **THREE LOOSE PHRASES IN THE RUN's TREE, KEPT** (the closing check, after the run of record's launch). The state's WHERE line
   says *a commission's card words cut past seven lines with the whole on hover* (its item 3 says it exactly: run together, and
   cut where still too long); the look-list row's *one look* names *a Blacksmith offering a Hunter's card* (only Kill Command's
   shows the cut); and the changelog's *Nothing a shop sells, costs or says moved* follows the paragraph that says the long
   words are cut. The run of record read all three, so they stand as it read them; **LO's first edit of each mends it** under
   its own run (WHAT THE NEXT DECISION RECORD OWES, item 4).


## NEEDS A RULING — THE ROAD's SHOPS IN THE HERO WINDOW's LOOK; ONE CALL OF LN's OWN

None is a figure. Items 1 and 2 were built as the designer's message asked, item 3 is LN's own call within it, and item 4 was
not taken; each way back is in LN's RULINGS OWED, numbered as the state numbers them:
1. One look in `scripts/look.gd`, the fight's colours held equal to LM's copy rather than moved — or each screen its own colours.
2. The Peddler in the look, the rune's words kept one label — or as it was.
3. The Blacksmith in the look; **LN's own call: a card's own words past seven lines run together as one paragraph and, where still
   too long, cut, the whole on hover**, because HEAD's longest stretched its card under Leave in the middle — or the words whole and the cards taller (Leave and the cards would move).
4. Not taken, and open: the kits' preview's frame and words (its buttons and hovers wear the look, which reaches it as a
   Control laid on the Peddler) and the sale's two presses; LO (the hero, relic and difficulty picks, the core
   rune draft) next.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

No gate. LN edited no gate but its own; every gate that read the two screens reads them as it did, and none has asked its question
of a surface LN removed.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LN ran Lane A's floor (`docs/instrument-rules.md`), the
   routing of record late (§6): the routing of record, the blocks' reader and the new text's reader (one close-read), the
   premises read at source, the literal sweeps, the documents replayed from HEAD behind a hash guard, the readers' census before the first edit, the positional reads (489 reads, 311 settled mechanically, 178 by two readers), nineteen controls (all again on the final code), the fresh reader on the assembled report, recon 1, subset 2, the closing check on the final text, the run of
   record, the landing and the two ceiling readings.
2. **What was decided, and what is out of scope** — the Peddler and the Blacksmith in the hero window's look, one look in one
   script, a commission's long words cut. **Out of scope at LN**: every figure (balance parked); the fight (LM, built); the positional readers' soft spots (FOUND item 5); the hero,
   relic and difficulty picks and the core rune draft (LO). **Still open, the designer's**: LN's RULINGS OWED (each item's way
   back; item 3's cut, LN's own call); LM's RULINGS OWED; LK's RULINGS OWED; LH's items 4 and 5; LG's items 2 and 5; LF's items
   1–6; LD's items 2–14; KJ's RULINGS OWED items 1–8; KI's item 1; the readings KK to LD and LF's to LN's (their RULINGS OWED, those the
   state's WHERE names as archived aside); the look-list rows open, THE ROAD's SHOPS and IN A FIGHT among them. **Parked by the
   deferral**: KQ's three questions, KP's two, GU's two prices and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LM.md`, `RECORD_LN.md`); the pictures (LN's
   work folder, `scratch/shots/`: HEAD's `h0_*`, the first build's `d1_*`, the 13:37 build's `d2_*` — before FOUND item 3's fix, the words flattened and none cut —
   and the 14:38:02 build's `f1_*` (the final code), a cut card among them, `f1_smith_cut.png`, and short cards as written, `f1_smith_plain.png`); the readers (LN's work folder);
   every fact about the code as a file and a function (THE RECORD's FACTS, §1–§3).
4. **The open questions, both branches decided** — LN's item 3 is decided both ways in NEEDS A RULING; every change is built and
   its way back named. **The next batch is LO**, the run's start (`scripts/draft_screen.gd`: the hero, relic and difficulty picks;
   `scripts/spec_choice_screen.gd`: the core rune draft) in the same look, read from `scripts/look.gd` — the rest of the
   designer's message of 12 December, already decided (`DECISION_LM.md`). LO's first edits of the state's WHERE, its
   look-list and the changelog mend FOUND item 7's three loose phrases.
5. **The room** — `CLAUDE.md` 551,544 B, 41.38 KiB under its 580 KiB; `docs/state.md` 527,212 B, **5.14 KiB under
   its 520 KiB** (LN archived nothing and wrote 2,233 B). **LO archives before it writes** if its text would pass the
   ceiling: the archive census LM left (its five Medium rows) is re-tested before anything moves.
