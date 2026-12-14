# Batch LQ — Keywords: Bleed Bold and Red

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after playing LP on 13 December (*"the ones i saw felt good"*), the designer
wrote on 14 December, verbatim: **"rather than explaining in text that the runes  or abilities synergyizes with with berserker lets tip the player
to synergies with keywords. whenever the word "Bleed" appears in ability text or runes make it bold and red. we dont want to spell
it out so plainly. part of what will contribute to a build will be the accumulation of one or types of keywords that work together
across the heros runes and abilties"** (`RECORD_LQ.md` in LQ's work folder). **No question was put back** (`CLAUDE.md`'s *DO NOT
ASK*): every reading LQ made is decided in `DECISION_LQ.md` and stands in NEEDS A RULING with its other way. Balance stays parked
(1 December, after KQ): **no card's, rune's or engine's words, figure or name moved** — the colour is added where the words are
shown, never in them. LQ declares **Lane A** (`DECISION_LQ.md`): a game change, a new gate, two new game scripts, LP's lines
removed, `check_lp` repaired, `check_parse`'s count up by three and a row for `check_lq`.

**THE VERDICT: BUILT AS ASKED — WHEREVER A CARD's OR A RUNE's OWN WORDS ARE SHOWN, THE WORD BLEED (ITS FORMS, AND BLOOD LOSS) IS
DRAWN BOLD AND IN BLEED's RED, ON THE SCREEN AND ON THE HOVER; LP's SENTENCES THAT SPELLED OUT WHO ANSWERS WHOM ARE GONE, AND
LP's MECHANICS STAY; THE RUN OF RECORD READS ALL 221 TARGETS AT THEIR ROWS, NO FAILURE**
- **One door** (§1): `scripts/keywords.gd` holds each keyword family's words and colour and turns plain words into drawn ones
  at the last step. A label that shows a card's or a rune's words is a rich label fed through it; a hover is drawn through it by
  `scripts/rich_tip.gd`, the project's first custom tooltip. The words themselves are never edited: a gate that reads a label's
  plain text, or a hover's `tooltip_text`, reads what it read before.
- **The Bleed family** (§2): *Bleed*, *bleeds*, *bleeding*, *bleedout*, *bled* and *Blood Loss*, whole words, any case, in the red
  Bleed's meter has always floated in. Blood Loss is in because Pale Prey, the Hunter's rune that pays on it, never says *Bleed*.
  Of 507 texts (every card's description and Perfect, every rune's and core rune's), 14 card texts on 12 cards and 9 runes say a
  family word.
- **Every surface** (§3): the 32 rows of the surface census — the picks screen's tiles and the box that reads a card in
  full, the bench step, the hero window's tiles and hovers, the map's rune slot, Crest and Bag and swap chooser, the Peddler, the
  kit preview, the Blacksmith, the class choice, the hero sheet, the fight's ability box and an engine chip's hover.
- **LP's sentences gone** (§4): the card's *Builds: Bleed* and *Feeds on: Bleed*, the picks tile's gold-or-grey line naming who
  here answers it and its hover sentence, and the same note on the Peddler and on a rune's hover. The code that wrote them is
  deleted (`Classes.mechanic_lines`, `Runes.mechanic_lines`, `Run.mechanic_note`). **The mechanics LP built stay**: a rune that
  feeds on Bleed is still offered and paid only while someone here has a card or core rune equipped that builds it; Blood Loss;
  the three runes.
- **The glossary** (§5): LP's *Shared Mechanics* entry is now **Keywords**: what a keyword is, Bleed's family, and the gate.
- **A new gate, `check_lq`** (§6), 47 checks, with nineteen controls; `check_lp` repaired to what stands (91 → 70); **nineteen
  gates repaired** that read a card's or a rune's words as a `Label`, five of them blind without going red; fifteen have a
  control on both trees.
- **What it does not do** (§7): no second family (Burn, Poison, Chill … are the designer's to name); the glossary panel, status
  chips, the battle log, events, relics and talents are not ability or rune text and are not drawn; KV's conjunction lines (ruled
  at KV) stay; no card says who it works with.

## IN PLAIN WORDS

When you read a card or a rune anywhere in the game — choosing a reward, looking at a hero's kit, shopping, in a fight — the word
**Bleed** now stands out in **bold red**, and so do its forms (*bleeds*, *bleeding*, *bleedout*, *bled*) and **Blood Loss**. Nothing else
tells you that two heroes go together any more: LP's lines (*Builds: Bleed*, *Feeds on: Bleed*) and the gold line on the picks
screen saying who in your group answers a card are gone. If a Warrior's card and a Hunter's rune both carry the red word, that is
the hint; building around it is yours to notice. Hovering a card or a rune shows the same words with the same red. Three cards
that build Bleed do not say so in their own words (Summon Companion, Call the Wilds, Call of the Wild), so they carry no red word
until you word them. Bleed is the only keyword so far; you name the next.

## THE RECORD's FACTS, CHECKED AT SOURCE

*What the designer's words and the decision draft assumed, read against the code before it was built on (`CLAUDE.md`'s VERIFY THE
BRIEF). Every departure is the build's, and named here and in FOUND AT LQ.*

| the claim | at source | what LQ did |
|---|---|---|
| "whenever the word "Bleed" appears" — the payoffs say *Bleed* | Of LP's four Bleed runes, one says *Bleed*; two say *bleeds out*, Pale Prey says *Blood Loss* | The family is the word, its forms and Blood Loss (RULINGS OWED 1) |
| Ability and rune text is shown in labels a colour can be added to | The surface census's 32 rows: 22 shown in a plain `Label`, 10 in a `tooltip_text` hover; Godot's default tooltip is a plain Label and cannot colour one word | A label becomes a rich label; a hover gets `scripts/rich_tip.gd`, the first `_make_custom_tooltip` |
| Bold fits where the plain word fitted | At size 11 the theme's bold is 0–2 px wider a word (a `FontVariation`, embolden 1.2); a cut tile measured for plain words can overrun | Every cut measures `Keywords.slack` narrower: a fifth of the size for each keyword the text holds (3 px at 11), more than bold adds |
| A RichTextLabel lays out as a Label | It wraps to the same lines but stands 3 px taller (it spaces under its last line); a negative margin does not take it back (Godot reads negative as unset) | Measured and left (FOUND AT LQ 1): every surface sizes to its content |
| `class_name Keywords` reaches every script | A new `class_name` is not registered without an editor rescan; headless gates would not see it | Preloaded, as `look.gd` is |
| LP's lines and note are read only by the screens, and a gate reads a card's words where a player does | `check_lp` §2, §3 and §7 assert them; **nineteen gates** find a card's or a rune's words by walking `Label` nodes, and a RichTextLabel is not one — the blocks' reader named three | `check_lp` repaired (§2 and §7 retired, §3 asks who here builds); the nineteen repaired to read a rich label's parsed text (§6), fourteen found red by recon 0 and five blind by two readers of the 29 gates, of the 36 that walk `Label` on a changed screen, not already repaired |
| "Nothing overrides `make_custom_tooltip`" (`CLAUDE.md`, text standard §4.7) | True at HEAD; false once LQ adds a hover | Both copies corrected, and `check_hx`'s reason for the token |


## §1 — ONE DOOR: `scripts/keywords.gd`

**The colour is added at the screen, never written into the words.** A card's `description` and `perfect_text`, a rune's `desc` and
an engine's text stay plain: every gate, sim and resolver reads them as before, and the designer's words are not touched. The door
turns them into drawn words at the last step:
- `FAMILIES` — one row a family: its colour and its word patterns. One row ships, `bleed`.
- `bbcode(text)` — escapes every `[` the words hold (`[lb]`) and wraps each keyword in `[b][color=#d94d4d]…[/color][/b]`, so a
  label's plain text (`get_parsed_text()`) is the words exactly.
- `rich(size, color, wrap)` — the rich label that stands in for a plain `Label`: the same size for its bold, the same line spacing
  (3, the `Label`'s), sized to its words, never scrolled, ignoring the mouse. `set_words(label, text)` feeds it.
- `tip(text, from)` and `give_tip(node)` — the hover. `give_tip` sets `scripts/rich_tip.gd` on a `Button`, `Panel`,
  `PanelContainer`, `Label` or `ColorRect` that has no script; its `_make_custom_tooltip` returns a rich label in the theme's
  tooltip font, size, colour and line spacing, **unwrapped as Godot's own tooltip is** (so the hand-written breaks still keep a
  hover narrow, as `CLAUDE.md`'s `\n` rule says), with the bold the theme's emboldened face. The node keeps its text, signals,
  metas and `tooltip_text` (probed on each kind before it was built on), so a gate that reads `tooltip_text` reads what it read.
- `slack(text, size)` — how much narrower a cut must measure for the bold: a keyword's extra width at the size, for each it holds.
- `found(text)` and `family_of(word)` — the words a text holds, for the gate.

**Preloaded, no `class_name`** (`const Keywords := preload("res://scripts/keywords.gd")`), as `look.gd` is: a new `class_name` is
not registered until the editor rescans, and a headless gate would not find it.

## §2 — THE BLEED FAMILY

**The word, its forms and Blood Loss** — `bleed(?:s|ing|outs?)?`, `bled`, `blood loss`, whole words only (no letter, digit or
underscore either side), any case. So *Bleed*, *bleeds*, *bleeding*, *bleedout*, *bleedouts*, *bled* and *Blood Loss* are drawn;
an id (`bleed_build`), *Bloodbond*, *Bleeder* and *rebleed* are not (`check_lq` §1 holds both lists). **Why the forms and Blood
Loss** (LQ's call, RULINGS OWED 1): the designer named the word, and three of LP's four Bleed payoffs never say it — the
Slaughterhouse and Red Sacrament say *bleeds out*, Pale Prey says only *Blood Loss*; Seared Veins alone says *Bleed*. A door that
drew the capital word alone would leave three of the four with no tip.

**The red is Bleed's own** — `Color(0.85, 0.3, 0.3)`, the colour Bleed's meter has floated its numbers in since before LP, so the
word matches the number the player already watches. It sits beside the plates' red, a debuff's frame (KF §1): the look-list row
names it.

**What says it** (`check_lq` §2, the whole corpus): 507 texts — every card's description and Perfect line, and every rune's and
core rune's words as shown. 14 card texts on 12 cards and 9 runes say a family word, and every one draws each keyword it holds.
**Three cards that build Bleed say no word of it** (LP's table, `Classes.MECHANIC_CARDS`): **Summon Companion** (it builds only
through the wolf it may call), **Call the Wilds** and **Call of the Wild** (the pack's blows build it). They carry no red word, and
the words are the designer's to write (RULINGS OWED 4).

## §3 — EVERY SURFACE THAT SHOWS A CARD's OR A RUNE's WORDS

**The surface census** (`report/surfaces.md` in LQ's work folder, read off HEAD's code before the first edit) found 32 rows: 22
places a card's or a rune's words were set as a plain `Label`'s text, and 10 hovers. Each is drawn through the door:

| where | what it shows | now |
|---|---|---|
| the picks screen's tiles (B, M1 M3) and the no-room row (M5) | a card's words cut to the tile, a rune's | rich label; the cut measures the bold |
| the picks screen's detail box (M2 M4 M6 M7) | a card's or a rune's words in full, on hover | rich label |
| the bench step (M8) | a card's words | rich label |
| the hero window and the read-only Kit (M9–M16): ability, core rune, rune, Crest and Bag tiles | the words cut to the tile; the hover in full | rich label; the hover through `give_tip` |
| the map's worn rune slot, Crest · Bag, the swap chooser (M17–M19) | a rune's words, on hover | `give_tip` |
| the kit preview (K1 K2) | a card's hover, the rune list | `give_tip`; rich label |
| the Peddler (S1 S2) | a rune offered, a rune to sell | rich label |
| the Blacksmith (BS1 BS2) | a commission's card words, cut; its hover | rich label; `give_tip` when cut |
| the class choice (SC1 SC2) | the core runes' words, the starting kit's | rich label |
| the hero sheet (P1) | the passive block's engine words | rich label |
| the fight (B1–B3) | the ability box beside the bar, its picker rows and the companion rows | rich label, sized to its content |
| the fight (B4) | an engine chip's hover (a core rune's rule, the Volley's *adds Bleed*) | `give_tip`, engine chips only |

`check_lq` §7 holds every row by its source (23 lines in eight scripts), and holds the other way too: every call of the four
readers of a card's or a rune's words (`Runes.shown_desc`, `engine_desc`, `Run.ability_hover`, `_ability_tooltip`) is in a
surface the census names, so a new surface that reaches such words through one of them and skips the door reds the gate. One
that reads a `description` or a `desc` field directly is not seen: it joins §7's lists by hand (`CLAUDE.md`'s keyword rule). **A tile cut short of its keyword shows none** — Hack and
Slash's tile ends before its *Bleed* — and its hover draws it in full.

## §4 — LP's SENTENCES TAKEN OFF

**Gone**, with the code that wrote them:
- the draft card's *Builds: Bleed* and *Feeds on: Bleed* lines (`Classes.mechanic_lines`, off `computed_block`);
- the picks screen tile's line under its tag — *Feeds on Bleed · the Berserker builds it*, gold or grey — and its hover sentence
  (`_pk_tile`'s `synergy`, `_mech_tip`);
- the same note on the Peddler and on a rune's hover in the hero window (`Run.mechanic_note`, `_mech_holders`, `_mech_join`);
- a rune's own line, which no screen showed (`Runes.mechanic_lines`; FOUND AT LP item 6, closed).

**Kept**, because each states what the game does rather than who answers whom: the gate (a rune that feeds on Bleed is offered,
kept worn and paid only while someone here has a card or core rune equipped that builds it: `MECHANIC_CARDS`, `MECHANIC_ENGINES`,
`MECHANIC_READ`, `Run.party_builds()`); the cache's note when it holds a rune back (*…wait on someone here equipping a card or core
rune that builds Bleed*) and the sits-out sentence — the empty offer gives its reason (text standard §4.12) — red wherever they sit
in a drawn rune tile, line or hover (the picks box, the hero window's tiles and hovers, the map's rune slot, the kit preview),
plain in the cache's own note and on the map card's Loadout hover; Blood Loss; the three runes. LP's RULINGS OWED items
1 and 6 are closed by the designer's words and archived; items 2–5 and 7 stay owed.

## §5 — THE GLOSSARY: *KEYWORDS*

LP's entry (same id, `shared_mechanics`) is now **Keywords** — short: *Words drawn bold in their own colour in a card's or a rune's
text; Bleed's are red.* Long: *Some words in ability and rune text are keywords, drawn bold in their own colour wherever the text is
shown: Bleed, its forms (bleeds, bleedout) and Blood Loss are red. A rune that feeds on Bleed is offered only while someone here has
a card or core rune equipped that builds it, and sits out of every fight while nobody does.* It names no card and no hero.

## §6 — THE GATES: `check_lq`, AND `check_lp` REPAIRED

**`check_lq`, 47 checks** (registered after `check_lp`; `check_parse` 298 → 301 for it and the two scripts):
- **§1 the door** — the family's red is the meter's; every form drawn and nothing else (ids, *Bloodbond*, *Bleeder*,
  *rebleed*); a `[` survives; a rich label lays out as its `Label` (the same lines over 40 texts, at least 20 asserted, 3 px taller); the slack covers the
  bold; `give_tip` keeps a button's signal, meta and text; the hover is the words, drawn, unwrapped, in the theme's tooltip colour
  and size; an empty hover draws nothing.
- **§2 the corpus** — every text's keywords drawn; the cards and runes LP's tables name that say no family word are the three above.
- **§3 the picks screen** — a Warden's draft with a Bleed card: every tile draws each keyword it shows, none carries LP's line, the
  hover fills the detail box with the words drawn, and no tile or detail box says LP's words.
- **§4 LP's words gone** — no card's block says *Builds:* or *Feeds on:*, no script names the note or the lines, the glossary's
  entry is Keywords.
- **§5 the hero window** — a seated Bleed card's tile and hover.
- **§6 the fight** — the ability box draws the words and stands tall enough for them; every engine chip carries the keyword hover
  and the Volley's draws one; no other chip does, asked of a status chip laid on every hero first (at least four walked).
- **§7 every surface by its source**, both ways (§3 above). **§8** — the player's files untouched.

**`check_lp` repaired to what stands, 91 → 70**: §2 (the lines on the card) and §7 (the tile's gold line) retired — the designer
took them off, and `check_lq` §4 holds their absence; §3 now asks who here builds (a bare group builds nothing, a seated builder
card builds Bleed, and so does the Volley core rune) where it asked the note's words; §5's glossary line reads the Keywords entry.
Every other section stands as LP wrote it.

**Nineteen gates repaired to read a rich label** (`edits/gate_repairs_lq.json`, 96 edits, each asserted to find HEAD's text the
times it names): every one found a card's or a rune's words by walking `Label` nodes, and a RichTextLabel is not a `Label`.
Fourteen went red in recon 0 — `check_gq`, `gs`, `gt`, `gx`, `hc`, `he`, `hf`, `id`, `if`, `ih`, `ii`, `lj`, `ll` and `ln`;
five more were found by two readers of the 29 gates, of the 36 that walk `Label` on a screen LQ changed, not already repaired —
blind without going red:
`check_fh`, `hn`, `ie`, `ld` and `lo`, sweeps and counts that still passed while reading names only. The two readers also named
the same kind inside seven of the fourteen (`check_gx`, `hc`, `he`, `hf`, `id`, `if`, `ln`: a negative sweep beside the red read). Each repair walks `RichTextLabel` beside `Label`
and reads `get_parsed_text()` (its `.text` is BBCode), its size `normal_font_size`, its tint `default_color`; `check_fh`'s
run-end read keeps to Labels, so a log line cannot pass for the card's title. One more repair is a reason string (`check_hx`,
the tooltip sentence). Every repaired gate reads its row on the final tree.

**Nineteen controls on `check_lq`** (`tools/controls_lq.py`): K1–K19, each one break of what `check_lq` holds on its own clone; every one went red at the FAIL text named, with no script error — K1–K14 and K16–K19 on the gate before §6's repair (c1), and K15, which first bit at §7 only, on the repaired gate (c2: §6 now walks the chips it asks of). R1 and R1h break the one thing `check_lp` §3 now asks (who here builds Bleed): the repaired gate on the new code read 70 / 4 and HEAD's on HEAD's code 91 / 4, both at §3 and §4.

**Ten controls on the repairs, two arms each** (`tools/controls_rep_lq.py`): one break, laid on the new code under the repaired
gate (arm A) and on HEAD's code under HEAD's gate (arm B). Q1–Q5 (q1) cover the seven gates repaired first; Q6–Q10 (q2) the readers' eight that the q1 set did not hold (`check_he`, `ln`, `gx`, `hc`, `hf`, `if`, `id`, `ie`; Q9 holds `ih` again and Q10 the ✦ sweeps a BLIND repair brought back). All twenty arms (36 gate runs) went red at the FAIL text named, with no script error, and every arm A read the same checks and failures as its arm B, so each repair reads what HEAD's gate read on HEAD's code. Four repaired gates carry no control of their own: `check_fh`, `hn`, `ld` and `lo`, whose repairs widen a walk that found nothing to report, as HEAD's did.

## §7 — NOT REACHED, AND WHY

- **Not ability or rune text**: the glossary panel, status chips and their hovers, the battle log, events, relics, talents and
  enemy text. The designer's words name ability text and runes. Crushing Blows' chip (*bloodloss*, one word) and Hemorrhage's log
  line (*blood loss*) stay as FOUND AT LP item 3 left them.
- **KV's conjunction lines** (the draft label naming which conjunction a card touches) spell out a pairing too, but they are the
  designer's own ruling at KV, and the words of 14 December name Bleed; LQ leaves them (RULINGS OWED 7).
- **A second family**: Burn, Poison, Chill, Mark and the rest are a row of `FAMILIES` each, the designer's to name.
- **No word was added to a card or a rune** to give it the tip, and no card says who it works with.


## §8 — VERIFICATION

**Each run in this table had its prediction written before its launch** (the files in LQ's work folder: recon 0's in
`PROGRESS.md`, the rest `report/PREDICT_*.md`; their times are told below the table); times are from the logs.

| run | tree | what | result |
|---|---|---|---|
| recon 0 | lanes/r0, 'Dawn of Decay IA final', LQ's game edits alone — no `check_lq`, no documents, no gate repairs | the whole battery, run as reconnaissance | 09:21:03–10:43:51. `check_de` 901 / 26, one NOTICE. Red as predicted: `check_lp` does not parse (no count) and `check_parse` reads it, 300 / 1 (the NOTICE, 298 → 300, is the two new scripts); and fourteen gates that find a card's words by walking `Label` nodes — six named in the prediction, three by name (`check_lj`, `he`, `ln`) and three by the node they read (`ll`, `ih`, `ii`) and eight not (`check_gq` 2618 / 641, `gs` 855 / 201, `gt` 4548 / 1193, `gx` 1293 / 148, `hc` 83 / 3, `hf` 342 / 4, `id` 240 / 16, `if` 86 / 1): FOUND AT LQ 6. Named and not red: `check_lo` (blind; a reader found it). `check_hx` held, `check_gp` read 452 / 0, and every other target its row |
| the repairs, on dev | lanes/dev, rebuilt after each fold | every repaired gate, `check_lq`, `check_lp` and `check_parse` | 09:27–11:13, after each fold: every repaired gate at its row with 0 failures and no script error — `check_gq` 5038, `gs` 855, `gt` 6828, `gx` 1461, `hc` 83, `he` 244, `hf` 342, `hn` 76, `fh` 169, `id` 240, `ie` 72, `if` 86, `ih` 118, `ii` 98, `ld` 119, `lj` 117, `ll` 78, `ln` 55, `lo` 138, `hx` 42; `check_lq` 47, `check_lp` 70, `check_parse` 301, `check_is` 96 |
| controls c1, c2 | clones of the 09:48:20 dev (c1) and the 09:55:56 dev (c2) on the 47-check gate | K1–K19 on `check_lq`; R1 on the repaired `check_lp`, R1h on HEAD's | c1, 09:51:06–09:55:50: K1–K14 and K16–K19 red at the FAIL text named, no script error; R1 `check_lp` 70 / 4 and R1h 91 / 4, both at §3 and §4. **K15 bit only at §7**: §6's arm that no chip but an engine's carries the hover walked no other chip (the fight seated none), so it passed with nothing to ask. Repaired: §6 lays a status chip on every hero first and asserts it walked at least four. c2, 09:56:19: K15 red at §6 (*of 4 chips that are no engine's, these carry the keyword hover: …*) and §7 |
| controls q1 | each break laid twice: arm A on a clone of the 10:08:49 dev (the repaired gates), arm B on a HEAD lane (HEAD's gates) | Q1–Q5: the repaired reads (§6 below) | 10:10:19–10:15:04: every arm red at the FAIL text named, no script error, and each arm A read what its arm B read — `check_ih` 110 / 4, `ii` 98 / 4, `ll` 78 / 1 (Snare Trap's words need 140 px on the new code and 137 on HEAD's: FOUND AT LQ 1's 3 px), `lj` 117 / 1, `gq` 5038 / 60, `gs` 855 / 76, `gt` 6828 / 1193. The prediction's counts missed once: `check_ih` read 110, not its row 118, in both arms — the break hides the passive block, and §3's reads under it do not run |
| controls q2 | arm A on a clone of the 10:24:22 dev, arm B on a HEAD lane | Q6–Q10: the readers' repairs (§6 below) | 10:33:57–10:45:59: every arm red at the FAIL text named, no script error, each arm A equal to its arm B — `check_he` 242 / 1, `ln` 55 / 1 (Q6) and 55 / 2 (Q8: the cut's words need 452 px on the new code and 449 on HEAD's, the 3 px), `gx` 1293 / 124, `hc` 83 / 3, `hf` 342 / 4, `if` 86 / 1 (Q7) and 86 / 4 (Q10), `id` 240 / 1, `ih` 118 / 9 (Q9), `ie` 72 / 2 (Q10) |
| subset 1 | three clones of the 10:24:22 dev ('IA probe 2', 'IA probe6', 'IA docsub') | 174 targets (`report/subset1_targets.txt`): every gate that names a document LQ edited, the gates that list the reports, the gates of gates, `check_lq`, `check_lp`, `check_parse` and every repaired gate | 10:32:38–10:55:20: 173 at their rows, 0 failures, no script error. The prediction (every target at its row) missed once: `check_kv` read 38 of its row 40. It counts the lane's own save files: HEAD's `check_kv` on a HEAD lane reads 38 under 'IA probe 2' and 40 under 'IA docsub' — the lane's name, not LQ |
| the sweeps, again | a copy of the 10:24:22 dev; then dev after each later edit | the pin sweep and the literal sweep | the pin sweep: 49 edited files, no row. The literal sweep against its first run: two words gained in `keywords.gd` (property names two gates read as code, not needles) and common words moved; after the last edits, `CLAUDE.md`'s and the state's moved words reach 19 and 16 readers, run on dev at their rows (11:00–11:04, 11:08–11:13; after the fresh reader's fixes, 21 more at 11:3x, 11:31:16–11:36:21, all at their rows) |
| subset 2 | three clones of the 11:04:23 dev | the 100 readers of `docs/state.md` or `CLAUDE.md` not run since the 11:04 edits (the state's five edits at 11:08 and two at 11:30 were read by the gates holding their words, on dev, and by the run of record) | 11:07:10–11:20:41: 99 at their rows, 0 failures, no script error (`check_kv` read 40: it ran under 'IA probe6'). The prediction missed once, the same way: `check_ku` read 86 of its row 88 under 'IA probe 2', and HEAD's `check_ku` on a HEAD lane under that name reads 86 too — 88 under 'IA final' (recon 0) and 'IA docsub' (subset 1). Both gates count the lane's own save files; the run of record's lane, 'IA final', reads their rows |
| the run of record | lanes/r0, 'Dawn of Decay IA final', rebuilt at 11:36:36 from the final scripts and frozen (1,659 files; 48 changed or added against HEAD) | the whole battery | 11:36:55–12:58:08: `check_de` 905 / 0, no NOTICE; 221 of 221 targets at their rows, nothing lost or gained, no throw, no script error — as predicted, `check_lq` 47, `check_lp` 70, `check_parse` 301, every repaired gate at its row, `check_kv` 40 and `check_ku` 88 under this name, `check_gp` 452 / 0 in 217 s. The tree read its freeze after the run (1,659 files, none moved) |

**The baselines rows LQ moved** (`baselines.json`, each with its note): `check_lq` 47, new; `check_lp` 91 → 70 (§2 and §7 retired, §3 re-asked); `check_parse` 298 → 301 (`check_lq.gd` and the two new scripts). No other row moved: every repaired gate reads the count it read at HEAD.

**The predictions' times.** Recon 0's (`PROGRESS.md`'s RECON 0 line, which carries no time of its own) was written after its lane was built at 09:20 and
before the 09:21:03 launch, in the command that built the lane; the session's own log times that command at 09:20:54, and no
file in the work folder does. The controls' file: c1's at 09:50:58 (first result 09:51:06), c2's at 09:56:11 (result 09:56:19), q1's at 10:10:06 (launch 10:10:07; a typo in its header was corrected at 10:10:11, the predictions untouched, which is why the file's birth time reads 10:10:11), q2's at 10:32:07, in the launching command. Subset 1's at 10:32:25 (launch 10:32:38). Subset 2's at 11:07:10, in the launching command; its last clause, that `check_kv` is not a target, was false (it reads `CLAUDE.md`), and it stands as written. The run of record's was written at 11:36:54 (`report/PREDICT_RUN.md`), and it launched at 11:36:55.


## §9 — THE READERS, AND LANE A's FLOOR

**Lane A's floor, step by step**, with what each found:
- **The routing of record, before the first edit.** The subjects (`report/subjects.md` in LQ's work folder) were matched against
  HEAD's state at 09:08:50. The record is `docs/reports/LQ-routing.md`: 5 rows matched by a trigger, 3 blocks named (LP's RULINGS
  OWED, FOUND AT LP, THE SHARE CENSUS), the core's 15 — 22 blocks (LP's RULINGS OWED both named and core, counted once), cut to a file of 95,782 B from HEAD's 532,455, and read. Its third list, the
  close's own sweep: 19 blocks the routing left closed hold one of the subjects' words; 18 in another sense or a fact LQ leaves
  true, and one bore and is not routed (THE RULES A GATE COULD CHEAPLY HOLD, whose LP-001 LQ re-read in place, still HELD).
  **That list is LQ's own keyword sweep, inside the working read — not IV §0.1's close-read by a reader outside it**, as at LN,
  LO and LP.
- **The blocks' reader** (`route/blocks_reader.md`, briefed about 09:12 on HEAD's text, arrived 09:17:54): 33 items — 3 CLOSES
  (LP's items 1 and 6, FOUND AT LP's 6: all closed), 16 BINDS and 14 RISKS, each tested against HEAD's code. All but two binds are met:
  the `\n` tooltip sentence corrected in both copies and in `check_hx`'s reason (B12); the archive kept off the three blocks that
  cannot go (B6); the WHERE's reading and PROJECTED lines kept (B5); `check_js.gd`'s own needles swept (B7); the look-list and
  watch rows (B8, B9); KV's lines left (B10); the Blacksmith and the engine chip's hover drawn (C5, B12d); the red one value in one
  file, the hover inside the theme's tooltip panel (C4); the mark kept out of the resolve doors (C8); no new `.rune_x =` in a
  gate (C11: `check_gw` §2 stands at 96 of 96); the plates' red named in the look-list row (C14). Two it raised are LQ's calls,
  in NEEDS A RULING: the gate's sentences (C9, RULINGS 5) and §4.10 (C10, RULINGS 5). **Two binds were not met, on purpose**:
  B13 asked that Bleed join §4.4's list of capitalised mechanics and that the standard's header stamp move — the list is left,
  because the family's lower-case forms (*bleeds*, *bleedout*) are drawn too and a capitals rule cannot hold them, and LQ's own
  paragraph under §4.4 binds the family instead; the stamp has not moved since GQ through the eight batches that edited the
  standard since, and LQ keeps that. B4 asked that `data/glossary.json` stay unchanged; its entry is rewritten as Keywords
  (RULINGS 6).
- **The surface census** (`report/surfaces.md`, briefed about 09:10, arrived 09:15:02): 32 rows, every one drawn (§3).
- **The premises at source** — THE RECORD's FACTS: seven, each read in the code or probed before it was built on.
- **The literal and pin sweeps** (`logs/litsweep_*.tsv`, `logs/pinsweep_*.out`): run on the candidate at 09:37 and again on the 10:24:22 dev, then on `CLAUDE.md` and the state after each later edit. The pin sweep found no pin of HEAD's manifest or the built tree's moved in a file LQ edited. The literal sweep (4 characters and up, 33,692 literals) listed every literal whose count moved; each one a gate holds was settled by running that gate (`check_lp`'s retired needles, the repaired gates' own, and the readers of the documents' moved words: 19 and 16 gates, at their rows).
- **The new text's reader** (`report/new_text_reader.md`): briefed on the documents and the state as written, arrived 10:12:19 (logged 10:15:02) with 16 items — 1 HIGH (the routing record's surface sentence: the first list lacked the Blacksmith, the class choice and the engine chip's hover, all three in the census; and a size, 95,760 B, that matched no measure — the cut file is 95,782 B), 5 MEDIUM (`master.html` named the batch outside its stamp; its *nothing else says* was false beside the gate's sentences; the changelog's promise lacked the three silent builders; *bled*'s reason fitted no text; the state's list of surfaces not reached was wrong both ways) and 10 LOW. Fifteen are fixed; A7 (the forms listed three ways) is fixed in the documents and the state, and the player's
glossary keeps two examples (*bleeds, bleedout*) by choice: it shows the kind, not the list.
- **Recon 0** on the code alone (§8): the battery on LQ's game edits alone, with HEAD's gates: every red is one of two causes, `check_lp`'s retired code and the `Label` walk (FOUND AT LQ 6), and nothing else moved.
- **The positional reads**: 489 places where a gate reads a line LQ's diff moved: 135 settled mechanically (the same text in the same hunk) and 354 read by four readers against a frozen copy — 132 STANDS, 170 LINE-SHIFT, 41 IN-PLACE, 11 OFF-SUBJECT, none UNPORTED. All eleven OFF-SUBJECT are a `Label` walk passing a rich label (`check_gq` three, `gs`, `gx`, `hc`, `if` three, `ih` two), all repaired.
- **The controls** (§6, §8): nineteen on `check_lq` (K15 first bit at §7 only; §6 was repaired and K15, run again, bit there; the other eighteen ran once, before that repair), two on `check_lp` (both trees), and ten two-armed on the repaired gates (36 runs): each break red where named, no script error, every arm A equal to its arm B.
- **The fresh reader** on the assembled report: briefed at 11:15:53 on the assembled draft (the run's blanks left) and a frozen copy of the 11:08:11 dev, arrived 11:28:39 with 19 findings — none HIGH, 8 MEDIUM, 11 LOW (`report/fresh_reader.md`). All are fixed in the report. Three reached the tree: the routing record's probe time (09:11:11) and its *before any edit* (the door's files and the first edit scripts were drafted outside the tree from 09:10:38), and the state's RULINGS OWED 5, which now says where the sits-out sentence is red. The two blocks' binds it found unmet are said above, with why.
- **The listing**: the user-data folders by exact path, 625 at the open (09:08:40) and at the read-back (12:58:23) — every lane ran under a name that already had one; LQ's 52 lane folders (11 GB, `lanes/` in its work folder) are left, as a batch deletes none, and the one command that clears them is `rm -rf ~/Documents/DoD/save-backups/LQ-work/lanes`; the player's files by md5 only, untouched (96 files at the open and at the read-back, none differing).


## FOUND AT LQ

1. **A RICH LABEL STANDS 3 PX TALLER THAN ITS `Label`.** At line spacing 3 a RichTextLabel wraps to the same lines as the `Label`
   it replaces (`check_lq` §1 holds it over 40 texts) but spaces under its last line too; a negative content margin does not take
   it back (Godot reads a negative margin as unset). Every surface sizes to its content, so a box grows 3 px; nothing overlaps.
2. **BOLD IS NOT ALWAYS WIDER.** The theme's bold (an emboldened face) drew *bled* at size 11 no wider than plain, and other forms 1
   to 2 px wider; `Keywords.slack` covers the widest at each size, and `check_lq` §1 holds that it does.
3. **A TILE CUT SHORT OF ITS KEYWORD SHOWS NONE.** Hack and Slash's tile ends before its *Bleed*: the tile shows no red word, and
   its hover and the detail box draw it. The cut is the tile's (three lines of words), not the door's.
4. **THE CACHE's OWN NOTE IS PLAIN.** When the cache holds back a rune that feeds on Bleed — some of its runes or all of them —
   its note under the tiles (a plain `Label`) says *…that builds Bleed* in plain words; the same sentence beside a rune's words in
   the picks box is red. The sits-out sentence is the same: red in the hero window's tiles and hovers, the map's rune slot
   and the kit preview, plain on the map card's Loadout hover. Both are the gate's reason, not a card's or a rune's words
   (RULINGS OWED 5).
5. **`check_cl_width` MEASURES PLAIN TEXT.** The 44-character ceiling was measured in SemiBold at 241 px of a 258 px box; a bold
   keyword adds 0–2 px a word, inside the 17 px left. The gate cannot see the bold; `check_lq` §1's slack arm is what holds it.
6. **A GATE THAT FINDS A CARD's WORDS BY WALKING `Label` NODES IS BLIND TO A RICH ONE.** A RichTextLabel is not a `Label`: `is
   Label`, `find_children("*", "Label")` and a `: Label` loop all pass it by. Nineteen gates read a card's or a rune's words that
   way. Fourteen went red in recon 0, `check_gt` (1,193 failures) and `check_gq` (641) loudest. The prediction named the kind and
   six of them (`check_lj`, `he`, `ln`, the detail body's `ll`, the passive block's `ih` and `ii`); the other eight (`check_gq`,
   `gs`, `gt`, `gx`, `hc`, `hf`, `id`, `if`) read the hero window's tiles and the class choice, the same cause, and were not
   named. Five more never went red — a sweep for a word that must not be there, reading names only, still finds none — and two
   readers of the 29 gates, of the 36 that walk `Label` on a changed screen, not already repaired found them (`check_fh`, `hn`, `ie`, `ld`, `lo`). All nineteen are
   repaired (§6), fifteen with a control on both trees, and `CLAUDE.md`'s keyword rule now says a gate that reads such words walks
   `RichTextLabel` too.
7. **THE SCRATCH PROBES CAME BEFORE THE BLOCKS' READER.** Four probes of a prototype door ran in a scratch lane from 09:11:11, and
   the door's two new files and the first edit scripts were drafted outside the tree from 09:10:38; the reader arrived at 09:17:54; the tree's own files first reached a lane at 09:20. The probes edited no file of the tree.

## NEEDS A RULING — KEYWORDS, BLEED FIRST; LQ's OWN CALLS

*Each is built, and its way back named; the state's LQ's RULINGS OWED carries the same seven. No figure moved.*

1. **The family is the word, its forms and Blood Loss** (§2, LQ's call): *bleeds, bleeding, bleedout, bled*, whole words, any
   case; Pale Prey says Blood Loss and never Bleed. **Else**: the capital word alone (one row of `Keywords.FAMILIES`).
2. **Bold, in Bleed's own red** (§2): the colour its meter floats its numbers in. **Else**: another colour, one value.
3. **Every surface that shows a card's or a rune's own words, and its hover** (§3): the first custom tooltip; a label 3 px taller,
   a tile's cut narrower for the bold; the glossary panel, status chips, the log, enemy text, events, relics and talents not reached. **Else**: fewer
   surfaces (a row of `check_lq` §7 each).
4. **Three builders carry no red word** (§2): Summon Companion, Call the Wilds and Call of the Wild build Bleed and never say it.
   **Else**: the designer words them (the text is the designer's).
5. **The gate's own sentences stay** (§4): the cache's *…that builds Bleed* and the sits-out sentence (the empty offer gives its
   reason, text standard §4.12); the text standard's §4.10 (a rune that asks something of the loadout says so on the card) read
   as answered by them, not by a rune's words. **Else**: either sentence off.
6. **The glossary's entry is *Keywords*** (§5). **Else**: LP's entry back.
7. **Not taken, and open**: a second family, the designer's to name; KV's conjunction lines, ruled at KV.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

`check_lp` §2 (the lines on the card) and §7 (the tile's gold line), retired inside `check_lp` (§6): the designer took both off,
and `check_lq` §4 holds their absence. No gate is retired whole.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LQ ran Lane A's floor (`docs/instrument-rules.md`): the routing
   of record before the first edit (09:08:50); the blocks' reader and the surface census briefed before any edit, the reader
   arriving after the scratch probes and before the tree's first edit reached a lane (FOUND AT LQ 7); the premises read at source;
   the literal and pin sweeps; the documents replayed from HEAD; the close-read's third list taken by LQ's own keyword sweep of the
   unopened blocks inside the working read (19 found, 1 bore), as at LN, LO and LP, **not IV §0.1's whole read of them by an
   outside reader**; recon 0 on the code alone; a new gate (`check_lq`); the positional reads (489: 135 mechanical, 354 read, 11 OFF-SUBJECT, all repaired); nineteen
   controls on `check_lq`, two on `check_lp` and ten two-armed on the repaired gates; subsets 1 and 2; the fresh reader on the
   assembled report; the run of record (221 targets); the listing on the landing tree; the landing and the two ceiling
   readings.
2. **What was decided, and what is out of scope** — keywords: Bleed's family drawn bold and red on every surface that shows a
   card's or a rune's words and on its hover; LP's lines, tile line and notes taken off; the glossary's Keywords entry. **Out of
   scope at LQ**: every figure (balance parked); a second family; every card's and rune's words; LP's mechanics. **Still open, the
   designer's**: LQ's RULINGS OWED; LP's items 2–5 and 7; LO's, LN's, LM's and LK's RULINGS OWED; LH's items 4 and 5; LG's items 2
   and 5; LF's items 4–6; LD's items 2–14; KJ's RULINGS OWED items 1–8; KI's item 1; the readings KK to LD and LF's to LQ's (their
   RULINGS OWED, those archived aside); the look-list rows open, KEYWORDS among them. **Parked by the deferral**: KQ's three
   questions, KP's two, GU's two prices and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LQ.md`); the decision (`DECISION_LQ.md`); the
   surface census (`report/surfaces.md`); the blocks' reader (`route/blocks_reader.md`); every fact about the code as a file and a
   function (THE RECORD's FACTS, §1–§6).
4. **The open questions, both branches decided** — LQ's calls are decided both ways in NEEDS A RULING; every change is built and
   its way back named. **The next family is not named**: the designer plays Bleed's red first, then names the next.
5. **The room** — `CLAUDE.md` 554,537 B, 38.46 KiB under its 580 KiB; `docs/state.md` 532,314 B, **0.16
   KiB under its 520 KiB** (LQ archived 2,403 B — LP's items 1 and 6 and FOUND AT LP's 6, which it closed, and, for room,
   FOUND AT JA's watchdog item and THE TEST TREE's stamp-gates record, each re-tested against every gate and left with a pointer
   keeping its live half — and wrote 2,262 B; the Next line's list of LA to LO's builds was cut to their names).
   **The next batch archives before it writes**: LM's archive census has no Medium row left; its Low rows each carry a live
   caveat, and a new census is owed before the state can take much more.
