# Batch LO — The Run's First Screens in the Hero Window's Look

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: the designer's message of 12 December, which LM's decision split into three
batches, asked, verbatim and in part: **"i want the hero select, relic select, difficulty select, and starting core rune draft
screens to be cleaner like the hero nameplates you made."** LM did the fight and LN the road's shops. After LN landed the designer
pressed **"Start LO"** (`RECORD_LO.md` in LO's work folder). LO reads *the hero nameplates you made* as LM and LN did — LJ's hero
window, opened from the map's nameplate, and LJ's picks screen — and builds the draft and the core rune draft in their look,
read from LN's `scripts/look.gd` (`DECISION_LO.md`). **No question was put back** (`CLAUDE.md`'s *DO NOT ASK*), and balance stays
parked by the designer's word (1 December, after KQ): **no word, count, order or door moved.** LO declares **Lane A**, in its decision
record's AMENDED section — written after the build, as the draft named no lane (LN's had named A in its draft). No lane's words name a
restyle; A is taken as the heaviest floor because a new gate joins the tree, `check_parse`'s count rises by one, `check_lo` takes
a row, and fourteen of the battery's targets (thirteen gates and `test_batch_bm`) read the two screens.

**THE VERDICT: BUILT AS ASKED — THE DRAFT AND THE CORE RUNE DRAFT IN THE HERO WINDOW's LOOK, A CHOSEN PICK LIT IN GOLD, THE RUNE CARDS IN THE PICKS SCREEN's CARD; THE DESIGNER's MESSAGE OF 12 DECEMBER BUILT IN FULL; AND THE RUN OF RECORD HELD EVERY LINE**
- **The draft** (§1): the hero window's dark ground, the title in gold, ASSIGN RELICS in the window's amber and THE ROAD in its
  violet, every button the fight's. **What is chosen is gold**: a chosen hero, relic or difficulty rung stands in the look's lit
  box (a gold-dark fill and a gold edge) with gold words — where the game before LO washed a chosen relic or rung in a yellow tint and greyed a chosen
  hero, which read as shut. Begin the Run is in gold once four heroes stand.
- **The core rune draft** (§2): the ground, the title in gold, the class passive line and the heading over the starting cards below in the window's amber;
  each rune card the card the map's picks screen uses — a dark fill, a one-pixel edge, rounded corners, an inner margin — its
  name in gold.
  **Each card grew by its margin** (340 → 356 pixels) and the gap between cards narrowed (40 → 16), so the rune's words keep the
  width they had and the three cards still span the kit below.
- **A new gate, `check_lo`** (§4), 138 checks, and twenty controls: nineteen deliberate breaks of the work, each caught by the
  gate, and the two screens as they stood before LO (the twentieth) red at 88 of the 138 on the final code's run.
- **Three loose phrases the last batch left in the records** (LN's FOUND item 7) are mended in the text LO writes (§3).
- **What it does not do**: no word on either screen moved (the *[ON]*, *[\*]* and *RARE* marks, the hero's place number, every
  heading's words); no count, order or door moved (which relics show, the three-relic cap, the rung ladder, the deal, the hero
  order, the fade to the map); nothing moved on screen but the rune cards (16 px wider and 12 px taller with their margin, 16 apart where they were 40) and the
  starting cards' list under them, 12 px lower; `scripts/look.gd`, the fight, the map
  and the shops are unchanged by LO, byte for byte. **The designer's message of 12 December is built in full**, and no batch is named
  next.

## IN PLAIN WORDS

- **The screen where you pick your four heroes, your relics and the difficulty** now looks like the hero window on the map: a
  dark background, a gold title and the fight's buttons. **Whatever you have chosen — a hero, a relic, the difficulty — is outlined
  in gold with gold words.** Before, a chosen relic or difficulty turned yellow all over and a chosen hero went grey, which looked switched off.
- **The screen where each hero takes a core rune** now shows each rune as a dark card with a thin edge and rounded corners. The
  cards are a little wider, taller and closer together, so the rune's text has the same room as before, and the list of
  starting cards under them sits a little lower.
- **What did not change**: which heroes, relics and difficulties there are, how many you may pick, what any button says, and which
  runes are dealt.

## THE RECORD's FACTS, CHECKED AT SOURCE

- **The designer's words** were said in this conversation on 12 December; LM's work folder holds them verbatim (`RECORD_LM.md`),
  and *Start LO* is in `RECORD_LO.md`.
- **The look** (`scripts/look.gd`, LN): `const GROUND := Color(0.05, 0.045, 0.065, 1.0)` (the hero window's `HW_BACK`),
  `const CARD := Color(0.09, 0.08, 0.11)` and `const CARD_EDGE := Color(0.26, 0.24, 0.3)` (the picks screen's card), `CARD_PAD`
  8 and `CARD_PAD_V` 6, `FILL_LIT` and `GOLD` (the fight's pressed button), `TITLE_GOLD`, `HEAD_AMBER`, `HEAD_VIOLET`, `QUIET`;
  `static func theme()` and `static func wear(root: Node)`, which hands the theme to each Control laid on a `Node2D` screen.
- **The draft at HEAD** (`scripts/draft_screen.gd`, `_draw_screen`): `bg.color = Color(0.08, 0.06, 0.10)`; the title in
  `Color(0.85, 0.78, 0.62)`; ASSIGN RELICS in `Color(0.95, 0.85, 0.4)`; THE ROAD in `Color(0.6, 0.55, 0.5)`; a chosen hero
  `btn.modulate = Color(0.45, 0.45, 0.45)  # greyed out once selected` and its portrait dimmed by half; a chosen relic and the
  chosen rung `modulate = Color(1.0, 0.9, 0.5)`; Godot's own buttons.
- **The core rune draft at HEAD** (`scripts/spec_choice_screen.gd`, `_draw_screen`): the same ground and title colour; the class
  passive line and the kit's head (`_draw_kit`) in `Color(0.82, 0.74, 0.55)`; three `PanelContainer` cards,
  `panel.custom_minimum_size = Vector2(340, 0)`, in a row of `add_theme_constant_override("separation", 40)` — 3 × 340 + 2 × 40 =
  1100, the kit's `ROW_W` — on Godot's default panel, which has no margin; the rune's name in `Color(0.9, 0.82, 0.6)`.
- **What HEAD's two screens fail**: `check_lo`'s HEAD arm (K0, §4) laid HEAD's two screens under the new gate: 88 of its 138
  checks red on the final code (89 on c3's run, whose deal laid one kit note), across both screens and the source.

## §1 — THE DRAFT

`scripts/draft_screen.gd` preloads the look (`const Look := preload("res://scripts/look.gd")`, under a BATCH LO §1 comment)
and calls `Look.wear(self)` first in `_ready`, so every button it lays wears the fight's boxes and words — at rest, pointed
at, shut. Its hovers (a hero's blurb, a relic's tier and words, a rung's three lines) keep their words; the theme carries
the look's tooltip box, but no gate and no picture here reads a hover. In `_draw_screen`:

- **The ground and the words**: `bg.color = Look.GROUND`; the title in `Look.TITLE_GOLD`, the count of heroes chosen under it
  in `Look.QUIET`; the relic heading (*ASSIGN RELICS* or *RELICS - none earned yet*) in `Look.HEAD_AMBER`; *THE ROAD* over
  the rungs in `Look.HEAD_VIOLET`.
- **What is chosen is gold.** A new function, `_lit(b)`, gives a button the look's lit box at rest and pointed at
  (`Look.box(Look.FILL_LIT, Look.GOLD, 4)` — the theme's *pressed* box, the same margin as every button's) and its words in
  gold. A chosen hero (`if picked: _lit(btn)`), a chosen relic (`if on: _lit(rbtn)`) and the chosen rung
  (`if difficulty == key: _lit(dbtn)`) take it. **HEAD greyed a chosen hero** (`btn.modulate = Color(0.45, 0.45, 0.45)`) and
  halved its portrait, and **washed a chosen relic and rung in a yellow tint** (`modulate = Color(1.0, 0.9, 0.5)`), which
  tinted the button's box, words and all. LO's portrait keeps its class colour (`portrait.modulate = CLASS_TINTS[key]`), and
  a chosen hero's name with its place in the line (*Warrior   1*) is in `Look.GOLD`, an unchosen one in `Look.TEXT`.
- **Begin the Run** keeps its words, place and size; its words are gold, as the shops' Leave, and gold when pointed at too
  (`font_color` and `font_hover_color` `Look.GOLD`; the Leaves set only `font_color`). **Shut until four heroes stand** (`start.disabled = picks.size() !=
  4`, HEAD's line), it wears the theme's shut box and shut words, `Look.TEXT_DARK` — a shut button reads the theme's
  `font_disabled_color`, which LO's two overrides do not touch.
- **A relic past the cap of three stays shut** (`rbtn.disabled = true`, HEAD's line), so it wears the shut box.

**Nothing else moved**: the hero order, the portraits' frames, every button's words (*[ON]*, *[\*]*, *RARE*, a relic's tier
and words on hover), every position and size, the three-relic cap, which relics show (a suspended one hidden), the rungs and
their unlocks, the step into the core rune draft.

## §2 — THE CORE RUNE DRAFT

`scripts/spec_choice_screen.gd` preloads the look (under a BATCH LO §2 comment) and calls `Look.wear(self)` first in
`_ready`, above HEAD's *The awakening* comment. In `_draw_screen` and `_draw_kit`:

- **The ground and the words**: `bg.color = Look.GROUND`; the title (*The Warrior Awakens*) in `Look.TITLE_GOLD`; the line
  under it in `Look.QUIET`; the class passive line (*Class Passive — …*) and the kit's head (*With no core rune, …*) in
  `Look.HEAD_AMBER`; the kit's note (*Figures are for …*) in `Look.QUIET`.
- **Each rune card is the picks screen's card.** The theme gives every `PanelContainer` the look's card — `CARD` fill,
  `CARD_EDGE` edge one pixel wide, corners rounded `CORNER` (6), an inner margin of `CARD_PAD` (8) at the sides and
  `CARD_PAD_V` (6) at the top and foot. HEAD's cards wore Godot's default panel, which has no margin. The rune's name is in
  `Look.TITLE_GOLD`; *Walk this path* is the fight's button.
- **The cards grew by their margin and the gap narrowed.** Two constants under `ROW_W`: `const CARD_W := 340 + 2 *
  Look.CARD_PAD` (356) and `const CARD_GAP := 16`; the card's minimum width is `CARD_W` (HEAD's 340) and the row's separation
  `CARD_GAP` (HEAD's 40). **So the rune's words keep the 340 pixels they had** — the scroll window inside each card (its minimum `Vector2(316,
  CARD_SCROLL_H)`, unmoved) is laid out 340 wide inside the margin, as it was in HEAD's bare card — **and the three cards still span the kit's 1100** (3 × 356 + 2 × 16 = 1100, as 3 × 340 +
  2 × 40 was). The card grew 12 pixels taller by its top and foot margins; `check_gq` §4 reads the lowest line on the screen
  each battery and asserts it inside 720 (FOUND item 6).

**Nothing else moved**: the deal (three core runes, frozen on the hero by `Run.deal_engines`), every word on the card and in
the kit, the order of the heroes, the kit's figures, what *Walk this path* does.

**AND LO DEPARTED FROM ITS DECISION DRAFT THREE TIMES.** `DECISION_LO.md` was written before the readers replied, and its
AMENDED section names all three. Two are LO's own calls (NEEDS A RULING items 1 and 2): the draft named a chosen relic and
the chosen rung for the lit box and said nothing of a chosen hero — **a chosen hero is lit too**, because HEAD's grey reads as
shut (as a shut Begin the Run does, beside it); and the draft asked for the card's inner margin and said nothing of its width —
**the card is wider by it** (above). The third was not taken (NEEDS A RULING item 3): the draft said the kit's lines would take
the look's words — **not built**: the kit's figure lines keep Godot's own colour, as the rune's own words on the card do,
because each is a `Label` and the look's theme sets no `Label` colour, and recolouring each by hand was more than the
designer's *cleaner* asked.

## §3 — LN's THREE LOOSE PHRASES

LN's FOUND item 7 left three phrases in the run's tree for LO's first edits, each a reading of LN's work that the work did
not bear. All three are mended in the text LO writes:

1. **The state's WHERE line** *"a commission's card words cut past seven lines…"* — LO's WHERE rewrite replaces the line
   whole (the WHERE block is rewritten every batch).
2. **The look-list row** *"then a Blacksmith offering a Hunter's card"* — the row now names the card, Kill Command, which is
   the card LN's HEAD arm dealt.
3. **The changelog's** *"Nothing a shop sells, costs or says\nmoved."* — LN's entry now reads *"Nothing a shop sells or
   costs\nmoved, and no word was rewritten; only a long card's words are laid as one paragraph on screen, and cut where they
   still\nrun past, the whole on hover."*, since a long card's words do move on screen.

## §4 — THE GATES

**`check_lo` is new** (138 checks; `run_battery.sh` runs it after `check_ln`; its `baselines.json` row after `check_ln`'s). It
opens each screen's own scene and presses the draft's own buttons and redraws the core rune draft for each hero in turn, on scratch copies of the profile and the relics
(`user://lo_profile.json`, `user://lo_relics.json`):
- **§1 the draft**, with eight relics earned: the ground; every Control laid on the screen carries the theme; the title in
  `TITLE_GOLD`, the line under it in `QUIET`; ASSIGN RELICS in `HEAD_AMBER`, THE ROAD in `HEAD_VIOLET`; Begin the Run shut, in
  the theme's shut box and `TEXT_DARK`. Then it presses the Warrior, the Mage, one relic and the middle rung (*Warden*): each
  chosen pick in the lit box at rest and pointed at, its words gold, its `modulate` white (no tint); the chosen heroes' names in
  gold, each chosen hero's portrait its class colour, undimmed (the Mage's, whose colour is not white, tells its own colour
  from none); the Cleric, the Hunter, an unchosen relic and Wanderer in the resting box with the look's words; Begin the Run
  still shut, in the shut box and words, with two heroes chosen. It presses the Cleric and the Hunter: Begin the Run open
  and gold. It prints how many chosen picks it found lit and unchosen at rest, counting passes. Every button and label
  outside the relic scroller lies inside the screen. And with no relic earned, *RELICS - none earned yet* in the same amber.
- **§2 the core rune draft**, after `new_run` with the four heroes, for each hero in turn: the ground; the theme on every
  Control; the title in gold, the line under it quiet; the class passive line and the kit's head in amber; the kit's note, where
  the deal lays one, quiet (one check a hero either way, so the count does not follow the deal); three cards, each in the
  look's card box (fill, edge, corners, margins `CARD_PAD` and `CARD_PAD_V`), each `CARD_W` wide with `CARD_W` = 340 + 2 ×
  `CARD_PAD`, its words' window 340; **the three spanning `ROW_W` measured from the first card's left edge to the last card's
  right** (§4's controls and FOUND item 2 tell why it is not the row's width); each rune's name in `TITLE_GOLD`; *Walk this path* inside its
  card; every button and label outside the scrollers inside the screen.
- **§3 the source**, four needles written inline so the pin manifest binds them: the draft holds neither `modulate =
  Color(1.0, 0.9, 0.5)` (the old tint) nor `modulate = Color(0.45, 0.45, 0.45)` (the old grey); both screens open
  `func _ready() -> void:\n\tLook.wear(self)`.
- **§4 the player's files** as the gate found them.

A constant HEAD lacks (`CARD_W`) is read through `get_script_constant_map()`, so HEAD's screens red a check rather than throw.
**What `check_lo` cannot read**: whether the screens look cleaner — the designer's eye, from the pictures (LO's work folder,
`scratch/shots/`: HEAD's `h0_*`, LO's `f1_*` taken at 18:43 on the 18:43:11 build, whose screens are the final code's) and in play (the look-list's THE RUN's START row). The screens' words, counts and
doors stay held by the gates that held them (`check_ik` and `check_ho` for the draft; `check_gq`, `check_gn`, `check_go`,
`check_gs`, `check_jz`, `check_hl` and `test_batch_bm` for the core rune draft; `check_id` and `check_ij` for both); none was
edited.

**The controls** (`tools/controls_lo.py`, one clone of the candidate each, under the controls' own user folder): twenty,
**each red at the FAIL text named, no script error**; c1's and c2's times run from their first result, c3's and c4's from
their logged launch. c1 (17:54:23–17:55:00) and c2 (17:55:42–17:56:19, after the span check
was re-measured, below) ran K0–K17 on the 136-check gate; c3 (18:19:54–18:20:41) ran K0–K19 on the 138-check gate, after the
close-read's folds (§6); and c4 (18:22:30–18:23:15) ran K0–K19 again on the final code — the 18:22:20 build, c3's with one comment mended (FOUND item 4) — every count as named, K0 88 with its deal laying no kit note. **K0 lays HEAD's two screens: 88 of 138 checks red at c4, 89 at c3** across §1, §2 and §3 — HEAD's grey,
tint, ground, colours, theme, card box and `CARD_W`, both chosen portraits dimmed, Begin the Run's box — while the span (3 × 340
+ 2 × 40 = 1100), *Walk this path* inside its card and the words' window (340 inside Godot's default panel, which K0 so
measures has no margin) pass on HEAD, as named. K1–K8 and K16–K19 break the draft: no theme (8:
the theme, Begin's shut box with none and with two chosen, the four unchosen at rest, §3); the ground (1); a chosen relic tinted
again (2); the lit box only at rest (4, every chosen pick pointed at); a chosen hero greyed again (3); its portrait dimmed (2,
both chosen); Begin the Run plain (1); THE ROAD quiet (1); the title in HEAD's colour (1); every rung lit (1); **a chosen hero's
portrait white, undimmed (1: the Mage's — the Warrior's colour is white, so only the Mage reads it)**; **Begin the Run open from
two heroes (1)**. K9–K15 break the core rune draft: no theme (29: the theme × 4, the card box × 12, the words' window × 12, §3);
the card 340 wide again (28: the span × 4 at 1052, `CARD_W` × 12, the window × 12 at 324); the gap 40 again (4: the span × 4 at
1148); the rune's name in HEAD's colour (12); the passive line (4); *Walk this path* laid outside its card (12); the kit's head
(4). **The predictions' misses** (`PREDICT_controls.md`): c1 held every count but K10, which read 24 where 28 was named — **the
span check read the row's width, and the column stretches the row to the kit's `ROW_W`**, so a narrower set of cards passed it:
a check whose word (*span*) did not match its measure. It was re-measured off the cards, and c2 read every count as named, K10
28. c3 held every count but K0, which read 89 where 90 was named: **the kit's note check fails on HEAD only where the deal lays
a note**, and the deal is dealt afresh each run — c2's deals laid two notes, c3's one (FOUND item 3).

**Rows moved**: `check_parse` 296 → 297 (one script more to parse, `check_lo.gd`); `check_lo` 138, new. No other gate and no
other row moved.

## §5 — VERIFICATION

**Each run in this table had its prediction written before its launch** (the files in LO's work folder; the exceptions are
told below); times are from the logs.

| run | tree | what | result |
|---|---|---|---|
| controls | clones of lanes/dev: c1 and c2 on the 136-check gate (c2 with the span re-measured), c3 on the 138-check gate, c4 on the final code (the 18:22:20 build) | K0–K17, then K0–K19, `check_lo` each | 17:54:23–17:55:00 and 17:55:42–17:56:19 (each from its first result), 18:19:54–18:20:41 and 18:22:30–18:23:15: **all red at the FAIL text named, no script error** (§4) |
| recon 1 | lanes/r1, built 18:04:13 (every edit then made; before the readers' folds) | the whole battery, 217 targets | 18:04:37–19:20:46: every target at its row but **`check_iu`, 186 checks and 1 failure** (§8: the routing record's third list, FOUND item 7), so **`check_de` 897 / 1** where the prediction named 897 / 0 and no red; `check_lo` 136, `check_parse` 297, `check_ln` 55 and `check_gq` 5038 as named (its lowest lines in FOUND item 6); the harness 22 / 382 / 8; no throw, no script error |
| subset 2 | three clones of lanes/dev, built 18:43:11 (every edit and every reader's fold, the routing record in) | 163 targets: every gate that opens the state, the archive, the reports folder or the four documents, the two screens' readers, `check_lo`, `check_parse` and the manifest gates (`report/sub2_targets.txt`) | 18:48:07–19:14:06: 162 at their rows, fails 0, no script error (`check_flow` prints *0 failures* and no count, by design); **`check_iu` 186 / 1**, recon 1's red again — the prediction named it green (FOUND item 7) |
| subset 3 | three clones of lanes/dev, built 19:17:32 (subset 2's tree with the routing record's third list mended; `diff -rq`: that one file) | 30 targets: the seven gates that list `docs/reports/` and every holder of the seven words `litsweep_5` GAINED in the mended record (`report/sub3_targets.txt`) | 19:21:47–19:24:24: **all 30 at their rows, fails 0, no script error, as named** — `check_iu` 186 / 0 |
| the run of record | lanes/b1, 'Dawn of Decay IA final', built 19:23:19 from `dbee648` and frozen (`lanes/b1.md5`, 1580 files; 11 changed, none deleted) — subset 3's tree file for file but its name | the whole battery | 19:25:01–20:40:43: **every line held, as named — no red** — all 217 targets at their rows, `check_de` 897 / 0; `check_lo` 138, `check_parse` 297, `check_iu` 186, `check_ln` 55, `check_gq` 5038 (703 / 694 / 703 / 674 of 720, one scroll, engine_sharpshooter by 17 px), `check_gp` 439, `check_ku` 88, `check_kv` 40; the harness 22 / 382 / 8; no throw, no script error, no timeout. **The read-back** (20:41:08): the tree 1580 of 1580 at its freeze, 0 differing; the player's files 0 differing (93, by md5 only); the user-data folders 625 → 625; the boot the same |
| subset 4, after the run | three clones of lanes/dev, built 19:44:27 — the run's tree with the routing record's third-list reason re-worded (the closing check's M2; `diff -rq` against b1: that one file), the tree that lands | 39 targets: subset 3's 30 and every holder of `litsweep_6`'s eight new words that reads `docs/reports/` (the 55 that do not stand on the run; `report/sub4_dropped.txt`) | 20:41:13–20:53:16: **all 39 at their rows, fails 0, no script error, as named** — `check_iu` 186 / 0, *1 misses at the close* |

**The predictions' times.** `PREDICT_controls.md`'s c2 half carries no time of its own (`PROGRESS.md`'s 17:55:40 line records c1's result and c2's
launch); c2's first result is
17:55:42 and its launch is not logged, so the file does not prove the order. Its c1 half, logged as written before c1
(first result 17:54:23), was re-saved with the c2 half, so the file's time does not prove that either. `report/PREDICT_recon1.md`
carries the time 18:04:37, the launch's own second: the two were sent together, so the order is not proven by the files —
no target could have finished in that second (the first suite runs for minutes), and the file's header says *written 18:05*,
which its own time contradicts. The c3 section of `PREDICT_controls.md` was written 18:19:50 (c3 18:19:54); the c4 section in the same shell command as c4's launch and before it — the file's time 18:22:30, the first control's result 18:22:32. Every later prediction was saved before its launch, by seconds: subset 2's at 18:48:02 (launched 18:48:07), subset 3's at 19:21:43 (19:21:47), the run of record's at 19:24:57 (19:25:01), and subset 4's at 19:47:59 (launched 20:41:13, after the run ended).

## §6 — THE READERS, AND LANE A's FLOOR

**Lane A's floor, step by step**, with what each found:
- **The routing of record — before the first edit, the first batch to run it there since LI.** The subjects
  (`report/subjects.md` in LO's work folder) were matched against HEAD's state at 17:34:24; the first lane edit was 17:49:57.
  The record is `docs/reports/LO-routing.md`: 4 rows matched by a trigger, 1 block named by the record (LM's RULINGS OWED), the
  core's 15 — 20 blocks, 82,954 B of HEAD's 527,212, cut and read. Its third list — the one block the close's own sweep found
  had borne on the work with no trigger holding it, LK's RULINGS OWED — was written as a paragraph, and `check_iu` §8 reddened
  recon 1 and subset 2 on it (FOUND item 7); it is one diagnosed line now.
- **The readers' census** (`report/census_readers.md.arrived`, 17:47:24, before the first edit): the fourteen targets that name
  the two screens, by what each reads. No gate holds either screen's colours, `modulate` or boxes; `check_gq` §4's lowest line
  moves by the card's margin and is asserted inside 720 (the census predicted 703 / 694 / 703 / 674 px, Warrior, Mage, Cleric, Hunter; FOUND item 6); four cautions, each kept — GQ's three *accepted as they read* comments
  (`check_jz` §2), the literals inside `_draw_screen` (`check_ij`), the passive line's *Class Passive — * (`check_id` §3c), and no
  `has_node(`, `dead =` or `degree` in a new helper.
- **The blocks' reader** (`route/blocks_reader.md.arrived`, 17:43:14, before the first edit): 23 items over the 20 routed blocks
  — 13 KEEP, 3 UPDATE (the WHERE's batch lines and its *Next*; LN's RULINGS OWED heading and item 4), 3 DO NOT TOUCH, 4 mixed
  (the WHERE's size lines and its projections, LM's heading and items, the look-list) — and never archive THE SHAPE RECON,
  FOUND AT IA or THE SKIRMISHER AND THE TRACKER. Each UPDATE is made (LN's heading only after the close-read, below).
- **The close-read** of LO's new text (`report/close_read.md.arrived`): **HIGH 0, MEDIUM 2, LOW 10**, every one tested at source and true, every one folded. The MEDIUMs: LN's RULINGS OWED heading still ended *LO THE RUN's START NEXT* while its item 4, LM's heading and the WHERE said built — the blocks' reader had asked for both edits and only the item was made; and `check_lo`'s header said a chosen hero's portrait stood *in its own tint* where the gate read only the Warrior's, whose tint is white, so a tint dropped would pass — it reads the Mage's too now. The LOWs: Begin the Run's *shut until four heroes stand* read only with none chosen (read with two now); the gate's *CHECKED 4 chosen picks lit* counted picks looked at, and printed so on HEAD's screens while all eight checks failed (it counts passes now); two of the draft's named holders read only the core rune draft; the WHERE's *two new constants* (three, and the draft's `Look`); a comment's *corners rounded 6* where `Look.CORNER` holds it; the design page's *It wears* after a sentence about the draft screen; LN's mended changelog sentence dropping the run-together step; the draft's comment calling the hero's grey a tint; the routing record's sweep time (*18:1x*, the fills' 17:58); and the blocks' reader's tally (13 / 3 / 3 / 4, not 11 / 6 / 2 / 4). `check_lo` 136 → 138 checks.
- **The positional reads**: the mechanical passes (`route/pos1/`) took 489 reads of the battery that pick by place and settled
  304 (SAME BY HUNK 289, SAME BY WINDOW 13, LINE-SHIFT BY WINDOW 1, SAME BY OCCURRENCE 1); two readers took the other 185
  (`route/positional_lo_a.tsv`, `_b.tsv`). **Reader A: STANDS 79, IN-PLACE 9, LINE-SHIFT 5; reader B: STANDS 61, IN-PLACE 25, LINE-SHIFT 6; OFF-SUBJECT 0 and UNPORTED 0 on both** — every read still asks its question on LO. The IN-PLACE reads land on LO's own entry, row or gate (the changelog's newest heading, the design page's stamp, the state's index, `check_lo` in the walked gates); the LINE-SHIFTs move with LO's three new lines in the design page's Draft item, LO's new lines in the state (an index row, its RULINGS OWED block, the look-list row) and LO's design-notes entry, the text read identical — and one read of `check_gq` §2/§3, whose kit heading and note stand about 12 px lower, derived from the source and not measured (recon 1's `check_gq` measures the fit). Their nine soft spots hold today and none is LO's to fix (FOUND item 6). Reader A's aside — the report called the rune card's scroll window `Vector2(340, CARD_SCROLL_H)` where the code's minimum is 316, laid out 340 — tested and mended.
- **The literal sweep** (`logs/litsweep_1.tsv`, on the 17:59:45 build) and **the pin sweep**: LOST 6 — two are `check_lo`'s own
  absence needles (the old tint and grey, gone on purpose); four are the file names in LN's WHERE line, which LO's replaces
  (`scripts/shop_screen.gd`, `shop_screen.gd`, `blacksmith_screen.gd`, `scripts/blacksmith_screen.gd`), each held by gates that
  read the scripts, not the state. GAINED 645 — 369 in `check_lo.gd`, 202 in the routing record, 57 short words in the two
  screens' new comments and code and the state's new lines, and 17 in `baselines.json` (5), the pin manifest (4), the changelog
  (4), the design page (3) and `project.godot` (1); every holder of a GAINED literal is a battery target, or a fixture targets load, and
  rode recon 1 (§5). MOVED 425. The pin sweep (its log is the later builds', `logs/pinsweep_2.out` and `_3.out`): 0 rows on 12 edited files,
  `project.godot` among them by the lane's name only. On the folded builds (`litsweep_2`, the 18:17:44 build; `litsweep_3`, the 18:22:20 build, the final code): LOST 6 on the 18:17:44 build and 7 on the final (the six above and *no card*, the old `CARD_SCROLL_H` comment's words, FOUND item 4), held by `check_ic`, `check_ir`, `check_ka` and `check_kb` only as a FAIL message's fallback, none of them reading the core rune draft; MOVED 430 and 434; GAINED 648, the 7 new since `litsweep_1` being `check_lo`'s own new prints and three short words each held by a gate on another subject (*Mage*, `check_ii`'s unit name; *a hero's*, `check_ij`'s Aegis Reversal row; *CORNER*, `check_ln`'s pairing of `look.gd` with the fight); the pin sweep 0 rows on 12 edited files. On the last two builds (`litsweep_4`, 18:43:11, the state's ruling items re-worded; `litsweep_5`, 19:17:32, the routing record's third list): LOST 7, the same seven; MOVED 440 on both; GAINED 648, then 655 — the seven new all in the routing record, common words (*nothing*, *point*, *third*, *ROUTED*, *stands*, *thing*, *at the close*), every holder in subset 3; the pin sweep 0 rows on both.
- **The controls**: twenty, each red at the FAIL text named (§4).
- **The fresh reader** on the assembled report: **HIGH 3, MEDIUM 7, LOW 14** (`report/fresh_reader.md.arrived`, 18:38:27, on the report as assembled at 18:24 and the 18:22:20 build), every one tested at source and true, every one folded before subset 2 and the run of record (`tools/mend_fresh_lo.py`). The HIGHs: NEEDS A RULING's ways back were not the state's — the state's LO items carried only HEAD's way back and did not mark LO's two calls, so a ruling of *the grey for heroes alone* would have found no way back but the whole draft (the state's items 1 and 2 now mark the call and carry both ways back); the verdict said nothing moved on screen but the cards' width and gap, where they grew 12 px taller and the kit stands 12 px lower; and §3 quoted LN's changelog sentence as it read before the close-read's fold. The MEDIUMs: FOUND item 3 stale after c4; §5's prediction times; the decision draft's departures counted three ways (three, one count now); a *fade* into the core rune draft that is a scene change; one positional LINE-SHIFT that is a position derived, not text read; `check_gq`'s fit *printed* where it is asserted, and *inside 720* before it was measured; and the later sweeps' LOST count. The LOWs were wording, cross-references, two soft spots missing from FOUND item 6 and one from the close-read, the lane declared only here (now in the decision record too), and the pictures, re-taken on the 18:43:11 build, whose screens are the final code's (`f1_*`).
- **The closing check** on the near-final text: **HIGH 0, MEDIUM 2, LOW 11** (`report/closing_check.md.arrived`, 19:40, on the report as assembled at 19:25 and the 19:17:32 build, read beside the run of record), every one tested at source and true, folded after the run of record began (`tools/mend_closing_lo.py`). The MEDIUMs: the lane fold said LN's decision record named no lane, where LN's draft declared A; and FOUND item 7 said nothing was left in LK's RULINGS OWED to route to, where its five rulings and item 6's five screens not taken stay open (the NOT ROUTED call holds; its reason was wrong). **The second reached the tree**: the routing record carried the same reason (*the item closes*), so its sentence was mended after the run and proven by subset 4 (§5) — the one file the landing takes from a later build than the run's. The LOWs: the census's figures listed in another hero order; FOUND item 2's *could not fail* (a wider row did, c1's K11); the positional fold's *one new index row* for the state's three new parts; the pictures' build (18:43:11, whose screens are the final code's); the fresh reader's copy at 18:24, not 18:23; a cited PROGRESS line that does not time c2's prediction; §5 pointing the lowest lines at §2; the hovers unmentioned; the floor list without subset 3 or the close-read's own scope; and *HEAD* in the plain sections. One LOW was left as it stands: the state's LO item 3 says *the kit's words* where only the kit's figure lines keep Godot's colour — the state's item 2 names the kit's head amber, NEEDS A RULING's item 3 is exact, and an edit to the state would re-open every gate that reads it for one imprecise word.

## FOUND AT LO

Each was found by LO's own work — its new gate, its controls, its readers and sweeps, or HEAD's gates run on its code — and each
is fixed in this batch unless it says otherwise.

1. **HEAD's DRAFT GREYED A CHOSEN HERO, AND A GREY BUTTON READS AS SHUT.** `btn.modulate = Color(0.45, 0.45, 0.45)  # greyed
   out once selected` and a portrait at half its colour, on the screen where a shut Begin the Run stands beside four heroes;
   HEAD's chosen relic and rung were tinted yellow instead, so the one screen showed *chosen* two ways. LO's decision draft named
   only the relic and the rung for gold. **Fixed** (§1): all three chosen kinds take the lit box; K5 (the grey put back) reads it
   red.
2. **`check_lo`'s SPAN CHECK READ THE ROW, WHICH THE COLUMN STRETCHES** (K10 at c1: 24 FAILs where 28 were named). The cards'
   row sits in a column whose widest child, the kit's head, is `ROW_W` wide, so the row's own width is never less than `ROW_W`:
   a narrower set of cards could not fail the check named *span* (a wider one did: c1's K11, 1148). **Fixed**: measured from the first card's left edge to the
   last card's right; c2's K10 and K11 read it red (1052, 1148).
3. **`check_lo`'s COUNT FOLLOWED THE DEAL** (132, then 133, on the same tree): the kit's note is laid only when a dealt rune
   moves a kit figure, and the check ran only when it was laid. **Fixed**: one check a hero either way (*no note, or a quiet
   one*), 136 over three runs (138 after the close-read's folds). **Left, and said**: the note's colour is read only where the
   deal lays a note — none of four on the 18:18 run, one on the 18:22 run; none, one or two on HEAD's arm (two at c1 and c2, one at
   c3, none at c4) — so K0 reads 88 and the notes dealt (89 at c3, 88 at c4, both on the 138-check gate) and a note's colour moved alone would red only on a run whose deal lays one. Fixing the deal in the
   gate is a later batch's, if a note's colour is ever worth it.
4. **A COMMENT ABOVE `CARD_SCROLL_H` SAYS NO CARD SCROLLS** (the readers' census): *"sized at GQ against every rune's text so
   that no card scrolls … `check_gq` re-measures both on every battery"*. One card scrolled at LN, and `check_gq` §4 prints which
   cards scroll and asserts only that all twenty-four were measured, beside its fit assertion. LO keeps the words' width, so which cards
   scroll does not move. **Mended** (a comment only, in the batch that touches the file): it now reads *sized at GQ against every rune's text so that the kit still fits under the cards on a 720px screen — `check_gq` asserts that fit and prints which cards' texts outgrow the window, on every battery*. Recon 1's `check_gq` reads *1 scroll: engine_sharpshooter by 17px*, the same card by the same 17 px as LN's run of record: the words keep their width, so which cards scroll did not move.
5. **LO's DECISION DRAFT WAS WRITTEN BEFORE THE READERS REPLIED**, and the build departs from it three times (§2's last
   paragraph): the chosen hero lit and the cards wider by their margin (LO's two calls), and the kit's lines not recoloured (not
   taken). Its AMENDED section says all three, and NEEDS A RULING puts all three.
6. **THE POSITIONAL READERS' NINE SOFT SPOTS, AND ONE OF THE CLOSE-READ's**, none LO's and none red today, left for a later batch: `check_gq` §4's lowest line has 12 px less room than at HEAD (the cards' margin; measured by recon 1's `check_gq` (`logs/recon1/check_gq.log`): the lowest line ends at 703 / 694 / 703 / 674 px of 720 on the Warrior's, Mage's, Cleric's and Hunter's screens, each exactly 12 px below LN's run of record (691 / 682 / 691 / 662), as the census predicted — 17 px of room at the least); `check_gw` §2 at 96 of its 96; `check_is` §5's two rows at exactly 400 B (THE SHARE CENSUS, FOUND AT JK); the stamp gates' 60-character window and two-letter code; `check_ij`'s function windows, which stop only at a `func`, `const`, `var`, `class_name` or `extends` line, so a `signal` or `enum` set under the draft's `_draw_screen` would be read into it; `check_iq` §2b, which LO's two new em dashes in the design page's Draft item would wake beside a card named for the word before them; `check_es` §4's fixed 200-character window on the state, rewritten every batch; the changelog's newest-entry reads (reader A), which rely on no `<h2` standing above LO's entry; and the walk `returning_bodies` (`check_da` and five more gates), which reads a function to the next `func`, so a `const` set below `check_lo`'s first function would be read into it. And one the close-read raised: a chosen pick and Begin the Run keep the theme's `font_focus_color`, the look's `TEXT`, so with keyboard focus their words would draw cream, not gold — unverified in the engine; the screen is redrawn on each press, so a mouse never sees it.
7. **THE ROUTING RECORD's THIRD LIST WAS A PARAGRAPH, AND `check_iu` §8 REDDENED RECON 1 AND SUBSET 2 ON IT** (*docs/reports/
   LO-routing.md's third list is neither a list nor said to be empty*). §8 reads the list as lines beginning `- `, each carrying
   ROUTED or NOT ROUTED, or as the word NONE; LO wrote its one find — LK's RULINGS OWED, whose item 6 named LO next while no
   trigger of its row held the run's start — as a bold paragraph. **Both predictions named `check_iu` green, so both missed it**:
   recon 1's `check_de` read 897 / 1 against the 897 / 0 named. The same list cost KZ (ROUTED in capitals) and LK (an empty
   list's NONE). It is one diagnosed line now — **NOT ROUTED, the row left as it stands**: item 6's pointer to LO closes with
   LO's own edit, every batch it named built, and nothing left in the block bears on the run's start (its five rulings and item
   6's five screens not taken stay open), so a trigger for the run's start would send the next batch to a pointer with nothing
   behind it. IV §0.1 asks for the row repaired; LO judged no trigger would route to anything, and the record says why — in the
   words the closing check asked for, mended after the run of record (§5's subset 4: the record's first wording said *the item
   closes*, while the item's five screens stay open). **The
   build now asks §8's own question**: `tools/routing_lo.py` stops on a third list that is neither, proved both ways before the
   19:17:32 rebuild (the paragraph stops it, the list passes). `check_iu` read 186 / 0 on that build, and subset 3 re-ran the
   seven gates that list the reports folder and every holder of the record's new words (§5).

## NEEDS A RULING — THE RUN's FIRST SCREENS IN THE HERO WINDOW's LOOK; TWO CALLS OF LO's OWN

None is a figure. Items 1 and 2 were built as the designer's message asked, each with one call of LO's own, which the state marks; item 3
was not taken; each way back is in LO's RULINGS OWED, numbered as the state numbers them:
1. The draft in the look; **LO's own call: a chosen hero lit in gold like a chosen relic and rung**, where the game before LO greyed
   it — or the grey for a chosen hero alone (the lit box kept for a relic and a rung), or the tint and the grey, as before LO.
2. The core rune draft in the look; **LO's own call: each card wider by its margin (356) and the gap 16**, so the rune's words
   keep their 340 pixels and the three still span the kit — or the cards 340 wide in the look's card, their words narrowed by its margin
   (more would scroll), or the cards bare, 340 wide, as before LO.
3. Not taken, and open: the *[ON]* and *[\*]* marks beside the gold (they are words, so the designer's to drop), and the rune's
   words and the kit's figure lines in Godot's own label colour. **The designer's message of 12 December is built in full**: the
   fight (LM), the road's shops (LN) and the run's first screens (LO). No batch is named next.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

No gate. LO edited no gate but its own; every gate that read the two screens reads them as it did, and none has asked its question
of a surface LO removed.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LO ran Lane A's floor (`docs/instrument-rules.md`): the
   routing of record before the first edit, the readers' census and the blocks' reader before the first edit, the new text's
   reader (one close-read; the third list from LO's own sweep of the unopened blocks for the cut's 26 words, as at LN, not
   IV §0.1's whole read), the premises read at source, the literal sweeps, the documents replayed from HEAD behind a hash guard,
   the positional reads (489 reads, 304 settled mechanically, 185 by two readers), twenty controls, the fresh reader on the
   assembled report, recon 1, subsets 2 and 3, the closing check on the final text, the run of record, the landing and the two ceiling
   readings.
2. **What was decided, and what is out of scope** — the draft and the core rune draft in the hero window's look, a chosen pick
   in gold, the rune cards wider by their margin. **Out of scope at LO**: every figure (balance parked); every word on both
   screens; the fight (LM) and the road's shops (LN), built. **Still open, the designer's**: LO's RULINGS OWED (each item's way
   back; items 1 and 2 each carry LO's own call); LN's RULINGS OWED; LM's RULINGS OWED; LK's RULINGS OWED; LH's items 4 and 5;
   LG's items 2 and 5; LF's items 1–6; LD's items 2–14; KJ's RULINGS OWED items 1–8; KI's item 1; the readings KK to LD and LF's
   to LO's (their RULINGS OWED, those the state's WHERE names as archived aside); the look-list rows open, THE RUN's START, THE
   ROAD's SHOPS and IN A FIGHT among them. **Parked by the deferral**: KQ's three questions, KP's two, GU's two prices and KR's
   RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LM.md`, `RECORD_LO.md`); the pictures (LO's
   work folder, `scratch/shots/`: HEAD's `h0_*` and LO's `f1_*` (the 18:43:11 build, whose screens are the final code's) — the draft with none chosen, with two heroes, two relics and a
   rung chosen, with no relic earned, and the core rune draft for the Warrior and the Mage); the readers (LO's work folder);
   every fact about the code as a file and a function (THE RECORD's FACTS, §1–§3).
4. **The open questions, both branches decided** — LO's two calls are decided both ways in NEEDS A RULING; every change is
   built and its way back named. **No batch is named next**: the designer's message of 12 December is built in full, and the
   next batch is the designer's to name — the look-list's three rows (IN A FIGHT, THE ROAD's SHOPS, THE RUN's START) are read in
   play first.
5. **The room** — `CLAUDE.md` 551,544 B, 41.38 KiB under its 580 KiB (LO wrote nothing to it); `docs/state.md` 529,483 B, **2.93 KiB under its 520 KiB** (LO archived nothing and wrote 2,271 B). **The next batch archives before it writes**
   if its text would pass the ceiling: the archive census LM left (its five Medium rows) is re-tested before anything moves.
