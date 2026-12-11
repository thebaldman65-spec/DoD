# Batch LH — The Rune and Engine Text Fixes

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: shown LG's wording calls, the designer answered *"Keep them all"*, then
asked **"lets do the same cleanup for runes and engines"** (10 December; `RECORD_LH.md` in LH's work folder, verbatim). LG's
cleanup was the kit review's §7 on the ability cards (save-backups/LG-review/REPORT.md, outside the repository); the same
cleanup on runes and engines is the review's D7 (its §8), the rune and engine rows of its replies (section A) and LE §3f and
§4. **No question was put back**: `CLAUDE.md`'s *DO NOT ASK*, and balance parked by the designer's word (1 December, after
KQ). LH declares **Lane B**: content that rules already in the tree govern (`docs/text-standard.html`).

**THE VERDICT: DONE — 58 RUNE TEXTS, 15 ENGINE TEXTS AND THE TEXT OF 5 RULE ENGINES REWRITTEN: EACH CLAIM THE
REVIEW AND LE NAMED THAT THE WORDS ALONE COULD FIX NOW SAYS WHAT THE CODE DOES, IN THE CARDS' WORDS, WITH NO PRONOUN FOR A
HERO AND NO REASON OR ADVICE; THE REST ARE NAMED (§5). NO FIGURE, PAYLOAD, PRICE, NAME OR RULE MOVED; ONE EXISTING TOKEN
WAS ADDED WHERE THE REVIEW ASKED FOR A FIGURE THE CODE ALREADY HOLDS. THE DESIGNER's GRANT OVER `CLAUDE.md`'s RUNE RULE IS RECORDED IN ITS
ES BLOCK. A BONUS THAT CARDS RUNNING THEIR OWN CODE NEVER RECEIVE IS STILL WRITTEN AS THE RULE (THE REVIEW's D2, THE
DESIGNER's), AND THE EDGES IN FOUND AT LH STAND. THE RUN OF RECORD HELD EVERY LINE: `check_de` 873 / 0 OVER 213 TARGETS.**
- **The texts** (§1): drafted one class at a time against the code, each row naming its finding and the line it was read at,
  checked by a script (every figure and token kept, no pronoun, no retired word) and mended by LH where a reader or a gate
  showed a row wrong.
- **The grant** (§2): the ES block says a batch never re-authors a rune; the designer asked for this rewording by name. One
  bullet records it, and ES's own test (whether a magnitude moved) reads nothing moved.
- **The gates** (§3): 25 lines, twelve `check_hf` rows and 55 `check_jp` put-backs pins moved to the new words, each to the claim it held; no `ok()` message changed.
- **What it does not do**: no rename (the review's D5), none of D1–D6, no figure, and not the 24 engine runes' placeholder
  texts (§5).

## IN PLAIN WORDS

- **What changed for a player.** The words on the runes and on each class's engine (the passive shown on the hero sheet and
  the rune screens). Where a rune said something the game does not do, it now says what the game does: Tithe heals the hero
  furthest from full by a share of the Break damage an attack lands; Glacial Prison's second enemy is picked at random and
  the hold limit rises; the Trapper's barb answers each enemy strike, not each enemy. Runes and engines now use the cards'
  words: *Break damage*, *maximum health*, *Loyalty*, *affliction*, *critical hit*, the status *Mocked*.
- **Who is meant.** Texts said *he*, *his* or *their*. Now each names the hero: *the Warrior*, *the Mage*, *the Cleric*,
  *the Occultist*, *the Hunter*.
- **Advice and reasons were cut.** Lines such as *it fills sooner, never deeper* or *patience turns into force* said again,
  or dressed up, what the rule already says. The rule stays; the extra words are gone.
- **What did not change.** No number, no rune's price or name, and nothing about how any rune or engine plays. One engine
  now shows a number it already used: Runaway Resonance says a damaging cast builds 1 Resonance, read from the game's own
  value.

## THE RECORD's FACTS, CHECKED AT SOURCE

- **The designer's words** were said in this conversation on 10 December and are copied verbatim into `RECORD_LH.md`
  (LH's work folder): *"Keep them all"* (LG's wording calls), then *"lets do the same cleanup for runes and engines"*.
- **`CLAUDE.md`'s ES block** at HEAD holds the sentence §2 quotes (*never authors a rune, never re-authors one, never retunes
  one, and never presents rune content as options*), and its test is whether a magnitude moved.
- **Only `desc` moved in the rune data**: of the 174 runes in `data/runes.json`, LH's tree differs from HEAD's in the `desc`
  of 58 and in no other field of any rune (no `payload`, `price`, `name` or `engine`), read by a script over both files.
- **The 24 engine-rune placeholders**: 24 runes carry an engine, and every one reads only *"A Warrior engine."* or *"The
  Berserker's engine."* and the like (26 rune ids begin `engine_`; Common Foe and Pounce carry none). They are not in the
  review's rows and LH left them.
- **Pronouns at HEAD**: `tools/check_edits_lh.py` run on HEAD's own texts finds a pronoun in 36 (32 runes, 4 engines); in
  five of them the pronoun names no hero (held enemies, downsides, stacks, marks, casts).
- **LG's items**: the state's LG RULINGS OWED, at HEAD, holds items 1 to 5; the designer's *"Keep them all"* answers items 1,
  3 and 4 and Berserk's *weapon hits* in item 2. Item 2's other options and item 5 were not answered and stay open.

## §1 — THE RUNE AND ENGINE TEXTS

**78 texts**: 58 rune descriptions in `data/runes.json` (the `desc` field, resolved at load), 15 engine
texts in `scripts/classes.gd` (the `passive_desc` of `SPEC_INFO`'s twelve and `SPINE_INFO`'s three) and the text of 5 of the nine rule engines
(`_rule_engine_desc`, a string built in code from constants; only the string changed). Warrior 20 rows, Mage 19, Cleric 17
(the crest runes with the Cleric's), Hunter 20, and two LH added on the new text's reader (Standing Mark, Butcher's Bill). Four drafters wrote one class each from the review's replies and LE, with
a brief that set the words (`report/briefs/` in LH's work folder); each row names the finding it fixes and the code line
it was read at (`edits/texts_lh.json`). LH read every row and wrote 24 mends (`edits/mends_lh.py`, each with its
reason). A script checked every row against HEAD's text (`tools/check_edits_lh.py`): every token and every digit kept; no
pronoun (*he*, *his*, *she*, *her*, *they*, *their*, *them*, *you* and their forms); none of *max health*, *max hp*, *BD*,
*pressure*, *party* or *beast*; no card or rune name broken across a line (added on the fresh reader's H2; HEAD's texts
break none); a rune no longer than 189 characters with each token counted as 3 (189 is HEAD's longest rune with its tokens
written out, a looser bar than the same measure on HEAD, 131: the layout gate `check_gt` is the real bound), an engine line
no wider than 44 or than HEAD's widest line of that text, and a rule engine's line no wider than 44 — 78 rows, 0
failing. The one token added (Runaway Resonance's build, `Battle.RESONANCE_PER_CAST`) is the script's one allowed
exception. On HEAD's own texts, the same script finds a pronoun in 36 (32 runes, 4 engines).

**The hero sheet's live copies**: `scripts/party_screen.gd` `_passive_desc_live` rebuilds two engine texts with live figures
(Seasoned Fighter, Blood Frenzy). Both take the engine texts' new words; each figure and its argument order are unchanged.

**Eight texts tightened to fit, each keeping its fixes**: `check_gt` §1 asks that a class's six engines, with every rune
slot filled, and its longest ordinary rune fit the rune pouch's 583-px scroller unscrolled; §2 asks that each class's
longest ordinary rune fit the Peddler's 470-px column. The first build overflowed both (subset 1: the Cleric's and the
Hunter's pouch, and the Peddler at 523 px). LH measured candidates in the game's own labels (a probe on a clone of HEAD)
and kept the shortest wording that held every fix: Mercy, Sanctity and Arbiter at two lines, Volley at three (the Hunter's
Pack Bond sits out beside the Sharpshooter's rune, so Lethal Aim and Volley are what count), and Blood Debt, Ember Leap,
Common Foe and Second Winter at three lines in the Peddler (Second Winter on the fresh reader's H1: a mend had made it the
Mage's longest at 148 characters, four lines).

**One word for each idea**, the cards' (LG §1): *Break damage*, *maximum health*, *% of Attack*, *Bleed buildup*, *stance*,
*affliction*, *Loyalty*, *held*, *critical hit*, and the status **Mocked** for the Warrior's taunt (Goading Roar). Keywords
take their capital (Block, Parry, Freeze, Stunned). *The hero furthest from full* names the one pick `_lowest_hp` makes, a
share of maximum health (HR §0b's words, held by `check_hr` §0b), on Tithe and on the Medic rule alike, and Long Watch's
*the other enemy furthest from full* names the same pick among enemies.

**The review's D7 texts**, each read at its code line: Channel names the Mage as the owner of its bonus; Killing Cold bills on the Mage's casts, at the Chilled cap or
past it; Runaway Resonance states its build, *1 Resonance* a damaging cast and *2 on a critical hit* (the 1 by the token
that already holds it), and names the three cards that remove it (Arcane Bolt, Stabilize, Threshold), its curve steps
still unstated (§5); Bared Plate leaves an Interpose charge its Block; Seasoned Fighter reads *10% more taken* and *10% less dealt*;
Momentum's exchange is a span from the start of one of the Warrior's turns to the start of the next in which the Warrior
both deals damage and is struck (a blow reaching the Warrior, Blocked or Parried included, or health lost to anything but
a cost the Warrior pays); Ember Leap fires off Ember Debt too and can land back on the enemy it left; Glass Prison's second
enemy is picked at random, the hold limit rises, and damage to either ends that one's hold; Second Winter gives a stack for
each held turn, as deep as Chilled can stack; Pyre Debt's damage is a tenth of the Mana refunded; Eleventh Hour names the
Heal card; Deep Absorb and Bare Altar name Divine Shield and Mantle; Vow of Silence leaves Faith's and Ruin's own heals out
and lets Break damage land; Deepening Hex drops *whatever the threshold is*; Shared Ruin's leap goes to another enemy, never
back to the one that detonated; Tithe's share is of the Break damage the attack lands; Full Board counts the target's
afflictions only; Volley says which blows are arrows; the Trapper's barb answers each enemy strike on the Hunter; Shared
Hide names Last Howl and Vengeance. LE §3f's rows are named in each row's fixes, but Burning Ground's, which got no row and stands in §5.

**Mends over the drafts** (each a row a reader, a gate or LH's own read showed wrong): twenty-four rows, and two added.
- **Words**: Glass Prison (*it* had no owner: damage to either one ends its hold); Martyr (*anyone else*, not three
  names in one line); Grudge (*while that enemy stands* governs both clauses, as the code does); Heavy Plating (*unless it
  is a counter or the Warrior is Broken*, for *save a counter*); Overflow, Pack Bond's Aguila and the Cryomancer
  (*critical hit* for *critical strike*, *critical chance* for *crit*, and *Freeze* with its capital); Tithe (the drafter's *the most wounded hero* put
  back to *the hero furthest from full*, the words HR §0b ruled for that pick); Shared Ruin (IJ's clause order, which
  `check_ij` §2e holds, kept).
- **The new text's reader**: Momentum (H1, M1: a cost the Warrior pays is no blow, and the span runs turn start to turn
  start); Pack Bond (M3: Loyalty *is lost* when a companion falls, not *breaks*); Detonating Ward (M4: *used up or runs
  out*, not *breaks*); Volley (M5: a fielded companion's own blow is an arrow, a Ghostpack strike or a splash is not);
  Medic (M6: the hero sheds a *harmful effect*, the word every card that lifts one from a hero uses); Second Winter (L2: as
  deep as Chilled can stack); Runaway Resonance (L3: *Resonance*, the resource's one name); and two rows added, Standing
  Mark (L7: *heal cap* for *lifesteal cap*) and Butcher's Bill (L8: a hit that *builds* Bleed).
- **The FOUND claims' reader**: Killing Cold (M1: *at maximum Chill* named nothing under Deep Cold; the code's bar is the
  cap).
- **Length** (`check_gt`, above): Mercy, Sanctity (*up to N times*, the additions counted), Arbiter, Volley, Blood Debt,
  Ember Leap, Common Foe and Second Winter.
- **The fresh reader**: Seasoned Fighter and Mercy re-wrapped so no card name breaks across a line (H2: `test_batch_ak`
  reads *Guard Change* whole); Long Watch's *the other enemy furthest from full* (M2); Runaway Resonance's build stated by
  its token (the review's D7 row, `RECORD_LH.md` §4's branch).

## §2 — THE ES RULE's GRANT

`CLAUDE.md`'s ES block: a batch *"never authors a rune, never re-authors one, never retunes one, and never presents rune
content as options"*. LE's NEEDS A RULING 4 and the review read it as covering rune TEXT. The designer, who ruled ES, asked
for this rewording by name, so LH recorded the grant as one bullet in that block: what was asked, that ES's own test (whether
a magnitude moved) reads nothing moved, and that a new rune, rule or figure is still the designer's. ES's own proof also
counted each `desc` as unchanged; the `desc` is the field the designer's ask moved, and the bullet says so. No rune content was put
to the designer as options; LH's wording calls are named (NEEDS A RULING 3) for the designer to reverse.

## §3 — THE GATES RE-PINNED

Every pin that held an old word was pointed at the new words; no `ok()` message changed (`edits/gates_lh.py`):
- **`check_ij`, 17 rows** (§2e's repaired clauses and §3's pins): Runaway Resonance's *removes it but Arcane Bolt,
  Stabilize and Threshold.* and *2 on a critical hit*; Conviction's *a hero builds*; the Old Gods' marks (*MAXIMUM and do not
  wear off; an enemy's cleanse washes the marks away*); Whetstone's *points*; Bare Altar's *An absorb by Divine Shield or
  Mantle*; Long Poison's exclusion; Abundance's *The Cleric's healing*; Vow of Silence's *not Faith's or Ruin's own heals*;
  Seasoned Fighter's *10% more taken* and *10% less dealt*; Pack Bond's *+5% strike damage per stack*; Keen Focus's *HALVES
  the Hunter's Focus*; Dissonance's *TWICE the Mage's Resonance*; Mercy's *a hero falling below* (its false *when an ally
  falls* still refused); Killing Cold's *at the Chilled cap or past it* (still read beside `kc_stacks < 4`); and the hero
  sheet's Blood Frenzy line (*missing and every %s Rage spent, up to +%s%%.*).
- **`check_ih`, two**: Sanctity's cap (*up to %d times.*, off the same constant) and the hero sheet's Seasoned line
  (*AGGRESSIVE — %d%% more damage dealt*).
- **One each in six more**: `check_km` (Goading Roar's *Mocked by the Warrior*, its old *while they must attack him* still
  refused), `check_hl` (Bastion's *Blocks*, a capital), `check_il` (Blood Debt's *instead of the Warrior*), `check_is` (Split
  Shield's *for the hero the Warrior sets it in front of*), `check_hp` (Tithe's whole sentence, its figure left to the
  payload) and `test_batch_ba` (the Trapper's *DIFFERENT affliction*).
- **`check_hf` §0, twelve whole texts**: the rune texts its equality holds (Abundance, Eleventh Hour, Vow of Silence,
  Unravel, Seeking Missiles, Detonating Ward, Profligate, Goading Roar, Rending Blows, Grudge, Opportunist, Common Foe),
  each now the new text as it renders, so the gate still asks whether a rune moved without a line changing there; its
  header counts LH's twelve and points to this report for their names.
- **`check_jp` §3, 55 put-backs**: the rune digest compares `Runes._load()` with JP's, putting each rune a later batch moved
  back as it stood; LH adds its 55 other reworded runes to `RUNES_MOVED_SINCE` with HEAD's rendered text (three of its 58 were
  there already, with the words JP landed).
  The digest still reds on any rune that moves outside that list.

The pin manifest is rebuilt with each build (2,601 pins). Of its pins with a file in both HEAD's tree and LH's, none lost its needle (`tools/needles_lh.py`, LH's work folder: 2,293 checked, 0 broken). Three sweeps found the pins the manifest cannot see: the literal sweep (every gate's string literal counted in each edited file, HEAD against LH), a rendered sweep (the same literals counted in all 130 rune and engine texts as the game renders them) and a format sweep (a gate's `%`-format string, its figures filled from the rendered text, matched against the old text and the new). The format sweep was written at LH, after subset 1 found a pin the other two missed (`check_hp`'s Tithe sentence). None of the three sees a card name broken across a line, which `test_batch_ak` read red; the edit checker now refuses one (§1).

## §4 — THE DOCUMENTS

- `CLAUDE.md`: the ES bullet (§2).
- `docs/changelog.html`: LH's entry, newest first. `docs/design-notes.md`: why a batch rewrote rune text, and why a text that
  promises more than a special card delivers keeps the rule. `docs/master.html`: its stamp.
- **The documents read for what the new texts make false** (Lane B's floor): a documents' reader swept `docs/master.html`, `data/glossary.json`, `docs/design-notes.md` and
`docs/text-standard.html` for every sentence a new text makes false, and proposed 21 mends. LH kept 18: twelve in
`docs/master.html` (Momentum's exchange, Sanctity's count, Heavy Plating's climb twice, Blood Debt's Rage spent, Shared
Ruin's other enemy, Volley's arrows, Cryoclasm's move, the five cards Empower pays on, Common Foe while the Hunter
stands, and Focus's area attacks twice), five in `data/glossary.json` (Heavy Plating's climb twice, Blood Debt's Rage
spent, Bared Plate's Interpose Block, Focus's area attacks) and one in `docs/text-standard.html` (its quote of Bracing
Line). Three were reworded: Momentum and Volley to the final texts (`check_kb` §8's three Volley phrases kept), and
Cryoclasm's, on the fresh reader's M8, to say it moves the hold and is not a release, as its card does. Three were set
aside: they added an enemy mender's Cleansing Rite as a way Ruin is taken away, and no enemy carries that card
(`data/enemies.json`), so the sentences stand true in play; FOUND AT LH names the dormant arm.
- `docs/state.md`: LH's RULINGS OWED; LG's items 1, 3 and 4, which the designer kept (*"Keep them all"*), and item 2 as it
  stood (its Berserk half kept, its other halves open), archived word for word to `DoD-archive/state-archive.md` with what closed them, item 2 restated with its open halves;
  item 5 no longer lists the rune and engine texts; the WHERE.

## §5 — WHAT WAS LEFT, AND WHERE IT STANDS

- **The special path (the review's D2, LE's ruling 4)**: a bonus a rune or engine pays in the strike loop is never paid to a
  card that runs its own code (`_resolve_special`). The texts keep the rule (*damage*, *deal more*) and do not list the
  exceptions: narrowing them would answer D2 in the words. Named by the drafters, read at source, each text left with its rule: the Warrior's Long Watch and
Bared Plate (their Break damage), Grudge, Blood Frenzy, Seasoned Fighter's damage dealt with Whetstone and Naked Blade,
Reaver and Goading Roar; the Mage's Channel, Runaway Resonance, Overflow, Overtone and Profligate; the Cleric's Old Gods
marks and Wide Rite's *every debuff*, Ruin's *damage taken*, the Devout's *damage dealt*, and Mercy's *less damage taken*
and Faith's *damage mitigation*; the Hunter's Common Foe, Pounce, Trapper, Pack Bond's Canis, Shared Mark and Lethal
Aim's Focus, and Volley (Twin Hunt's own blow books no arrow).
- **Pairs that undo each other (D3)**: a rune states its own effect, never another's cancellation; no sentence added.
- **Every rename (D5) and D1–D6.**
- **Figures a text could state and does not**: Abundance's shield lasts 2 turns; Burning Ground's burn is 5% of the Cleric's maximum health;
Second Winter's hold counts at most 12 turns; the press sequence's figures (the glossary's Focus entry states them);
Savage Presence's 75% cap; the Warden's and Swordmaster's defensive check (the glossary carries it); Second Barb's
3-turn afflictions; Blood Debt's Blood Frenzy step for each 5% of the payer's maximum health missing; Glass Prison's limit
rising by one. LE asks for five of them (§3f: Burning Ground's 5%, the press sequence, Savage Presence's cap; §4:
Abundance's two turns, the Warden's and Swordmaster's defensive check). `RECORD_LH.md` §4 writes such a figure as an
existing token, but the drafters' brief (rule 3) kept every text's tokens and digits as HEAD's, and LH lifted that bar for
Runaway Resonance's build alone, so these are left against the RECORD's branch and named here; a next batch can write each
as a token. The first five have a constant a token could name; the last three are inline in the code.
- **Claims the words alone could not fix**, left by the drafters and named here: Runaway Resonance's curve steps (the
  review's mage reply A5 asks for them through tokens, and `unit.gd` holds both, `RESONANCE_DMG_STEP` and
  `RESONANCE_TAKEN_STEP`: the same bar as above) and its *NO MAXIMUM* beside a cap of 99; the Devout's *the ally's maximum health* (the heal is the releasing hero's own) and its
  bare *recovers 3%*, both printed by a token; the Occultist's *every tenth stack* and Oathkeeper's *evenly*, figures
  retyped as words; Standing Mark's and Deep Absorb's own step (*rises 20 points*, the review's cleric row 21) and Thin
  Blood's *a quarter* for the Trapper's 25% (its hunter row 14), each a digit the drafters' rule 3 kept (the state's item 5
  does not list these three); Ruin's *+2% damage taken*, which a companion's blow and a tick do not read (FOUND AT LH); *debuff*
  beside *harmful effect* for one set of effects; and a spender and a re-judging no text has room for without the rune
  pouch scrolling (Mercy's list leaves out Intercession, which spends a stack when it saves a hero; Arbiter's raised Cleric
  judges the next enemy it damages once the mark has fallen with the Cleric down).
- **The Cryomancer's *Nothing else thaws it*** beside Glass Prison's damage release, and every other pair that undoes
  another, are D3's (above).
- **The 24 engine runes' placeholder texts**: not in the review's rows; left as they stand.
- **Surfaces outside the population that keep an old word**: the battle chips built in `scripts/unit.gd` `refresh_bars` keep the old words (Blood Frenzy's
*HP missing*, Heavy Plating's *every unblocked attack*, Seasoned Fighter's signed *+10%* and *-10%*, Runaway Resonance's
*(2 on a crit)* and *up to %d* beside an engine text that says NO MAXIMUM); the held enemy's tooltip (`battle.gd`
`_hold_tooltip`) leaves out Cryoclasm and says *his*; the Intercession status says *they survive* and *She must be
holding one*; the glossary's Resonance entry says *2 on a crit*; six class blurbs (`SPEC_INFO`'s `blurb`) carry a
pronoun. Each is a status chip, tooltip, blurb or glossary row, not a rune or engine text; the Oathkeeper chip's *carries
50%* and the rule's *evenly* state one figure two ways.

## §6 — THE STATE AND ITS ROOM

`docs/state.md` opened at 525,385 B and closes at 529,198 B, **3.21 KiB under its 520 KiB**: LH wrote its RULINGS OWED,
LG's row, its WHERE lines, and archived LG's items 1 to 4 (3,033 B). `CLAUDE.md` opened at 541,934 B and
closes at 542,727 B, 49.99 KiB under its 580 KiB: one bullet in the ES block, no new rule.

## §7 — THE READERS

Every brief is in `report/briefs/` (LH's work folder) and every reply was saved as it arrived.
- **Four drafters**, one class each, from one brief (`draft.tpl.md`): 76 rows, each naming its finding and its code line,
  with their notes (LEFT, WAITS, FOUND) in `edits/<class>_notes.md`.
- **The new text's reader** read all 76 rows at their code lines: 1 HIGH, 7 MEDIUM, 8 LOW (`report/new_text_reader.md`).
  LH mended H1 and M1 (Momentum), M3, M4, M5, M6, L1, L2, L3, and added L7 and L8 as rows. M2 (Blood Debt's rate) went to
  the unstated figures; M7 (Aegis Wall heals a Martyr Cleric) is a code gap, in FOUND; L4 (*the Occultist* on Wide Rite)
  was kept, the engine text's own word; L5 and L6 owed no fix.
- **The documents' reader**: 21 false sentences from 13 rows; 18 mends kept (§4).
- **The FOUND claims' reader** tested 22 claims LH chose from the drafters' 27 FOUND notes (the rest process notes or
  true notes) at source: 20 TRUE, 1 FALSE (Aper's Pack Bond boon is
  stated, on the Summon Aper call), 1 PARTLY (the barb's 5-turn Poison is stated by the Trapper text)
  (`report/found_verify.md`). One TRUE claim moved a text (Killing Cold).
- **A fresh reader of the assembled report** (`report/fresh_reader.md`): 2 HIGH, 9 MEDIUM, 7 LOW, each tested at source and
  folded. H1: the Peddler still overflowed (a reader's mend had lengthened Second Winter); H2: Seasoned Fighter broke
  *Guard Change* across a line and `test_batch_ak` red, in subset 1 too, where the subset's summary line could not read
  the suite's *340 checks, 1 FAILED* (the line is mended, and the edit checker now refuses a split name). The MEDIUMs:
  a count (24 runes carry an engine), Long Watch's phrase, the checker's measure, the claims left and the special-path
  list incomplete in §5, Ruin's +2% (FOUND), the rows' stale `fixes` (each mended row now carries its reason), the
  Cryoclasm master sentence, and why the unstated figures stay unstated. 

## §8 — VERIFICATION

**Lane B's floor** (`docs/instrument-rules.md`, *LANE B, CONTENT*), and beyond it the premises at source, a literal sweep
before each subset's prediction, a reader of the new text, a documents' reader, a reader of the drafters' FOUND claims, a
fresh reader of the assembled report and a closing check; every step with its time (`PROGRESS.md` in LH's work folder and
the files' own times, Pacific). **What ran out of its order or missed its prediction, said first**:
- **Two of the three subset predictions missed reds** (sub3's held). PREDICT_sub1 (14:30:21) said every target green; five
  went red: `check_hx` (the ES bullet backticked LH's report path, found at 14:37 before the result and fixed), `check_gt`
  (the Cleric's and the Hunter's pouch, and the Peddler at 523 px), `check_hf` (Unravel's whole text missing from its list),
  `check_hp` (Tithe's sentence held as a `%`-format pin, which no sweep then read) and `test_batch_ak`. PREDICT_sub2
  (15:11:18) said every target green; `check_gt` §2 (477 px in 470) and `test_batch_ak` went red.
- **`test_batch_ak` was red in subset 1 and I wrote it green.** Its line, *340 checks, 1 FAILED*, is a form the subset's
  summary could not read, so it summarized as a blank count beside *errors=0*; the fresh reader found it in subset 2's log.
  The summary now reads three forms (*N checks / M failures*, *N checks, M FAILED*, *N passed, M
  FAILED*), not the *checks: N failures: M* that six suites print (`test_batch_bm` to `br`, blank in subset 3's summary;
  `tools/cmp_counts_lh.py` reads it and finds them clean), and each subset's reds were read from its logs by grep.
- **Subset 2's runner was edited while it ran** (15:36:10, the summary's grep widened): its 180 logs and
  summary are whole, and the runner printed a parse error after its last line.
- **A reader's mend made a new layout red.** The new text's reader's L2 lengthened Second Winter to 148 characters, which made
  it the Mage's longest ordinary rune and gave the Peddler a fourth line; no sweep reads a length pick, and subset 2 found it.
- **The fresh reader read the draft beside subset 2** (15:16 to 15:36), before its folds; its folds were read again against
  the folded text, and the rulings block and the WHERE were mended once more after subset 3 (16:17: *no … token moved*, false
  once one token was added). That last build changed `docs/state.md` alone, which the run of record read and subset 3 did not.
- **A `git status` ran in the frozen lane after its hash** (16:18:51, to list the landing diff) and rewrote the lane's
  `.git/index`, git's cache of file times; the read-back found that one file differing. No landed file moved; LD named the
  same mistake.

- **The push check**: `origin/class-merge` at `7d7a1a1`, local HEAD, no tracked change, at 13:55:41 (`push_open.txt`); and
  again before the landing: `origin/class-merge` at `7d7a1a1` (and on the remote itself), local HEAD, no tracked change, at 17:33:33
  (`push_close.txt`), after the read-back.
- **The readings at the open** (13:55:41): the player's 90 files by md5; 625 user-data folders; the boot time. The player's
  folder is read only for those md5s and that count: nothing written or launched there.
- **The designer's words** (`RECORD_LH.md`): *"Keep them all"*, then *"lets do the same cleanup for runes and engines"*; the
  scope, the review's D7 and the rune and engine rows of its replies and of LE.
- **The premises at source**: each drafter's row names its code line, and LH read every changed claim at it before the merge
  (14:13 to 14:18); the readers read them again (§7).
- **The drafts**: four drafters, one a class (`report/briefs/draft_<class>.run.md`); their tables written at 14:11:36 (Mage),
  14:14:07 (Cleric), 14:14:49 (Warrior) and 14:15:03 (Hunter), each CHECKED against HEAD's text by `tools/check_edits_lh.py`.
- **The sweeps**, before each subset's prediction (for subsets 1 and 2, on the build before the one
  they ran, whose rows made the re-pins that build added): the literal sweep (14:21:34, 15:09:17, 15:47:34, and
  16:18:40 over the state and `CLAUDE.md` alone before the run's prediction), the rendered sweep over `probe/render_lh.gd`'s
  dump of all 130 texts as the game renders them, the format sweep (written at 14:48, during subset 1, for its `check_hp`
  red) and the pin manifest's needles (2,293 of 2,601 pins with a file on both sides, 0 broken on every build a subset or the run read;
  build 1, 14:19, broke one, `check_km`'s Goading Roar pin, re-pinned before subset 1).
- **The layout, measured**: `probe/measure_lh.gd` on a clone of HEAD drew each candidate in the pouch's and the Peddler's own
  labels; the chosen wordings were then held by `check_gt` itself (subset 3: 6822 / 0).
- **The subsets** (three clones, *IA probe 2*, *IA probe6*, *IA docsub*): sub1, 142 targets, 14:30:21 to 14:55:37; sub2, 180
  targets, 15:11:28 to 15:40:30 (its runner edited at 15:36:10 while it ran, a parse error
  after its last line); sub3, 180 targets, 15:47:57 to 16:16:56, every target green and every count at LG's run of
  record but `check_ku`'s (86 on a clone's folder, 88 in *IA final*).
- **The freeze** (16:18:51, the hash file's time): the tree renamed *IA final* (`project.godot`, grep-confirmed) and hashed with absolute paths,
  1,338 files; its diff against HEAD, 22 files and `project.godot`, is the landing list.
- **The run of record** (`run_battery.sh`, `PREDICT_RUN.md` first, 16:19:06): the frozen tree that lands (build 6 on `lanes/b1`, named *Dawn of Decay IA final*); launched
  16:19:09, done 17:33:05 (74 minutes); `logs/run.out`, `logs/runout/`; the battery's own runner, no bound overridden, nothing
  else Godot beside it. **Every line held, as predicted**: `check_de` 873 / 0 with 0 notices over 213 targets; each of the 204
  logs whose count `tools/cmp_counts_lh.py` reads at LG's run-of-record count, among them `check_gt` 6,822, `test_batch_ak`
  340, `check_gv` 1,072, `check_gp` 439 (its log 16:54:01–16:57:22, about 201 s against its 480), `check_parse` 290, `check_iu`
  186, `check_ij` 53, `check_it` 42, `check_iq` 88, `check_hz` 112, `check_ku` 88 and `check_kv` 40, each with 0 failures;
  `check_cl_width` 0 description lines over 44, 44 Perfect lines over when rendered and 40 as authored, as at LG; throws 0; no
  Parse Error or SCRIPT ERROR in any log.
- **The read-back**: `tools/readback_lh.sh`, 17:33:17 (`logs/readback.out`): of the frozen tree's 1,338 files, one differing (the
  log's *differing: 2* counts the diff's two lines for it), the lane's `.git/index` (above), which lands nowhere; the player's 90 files by md5, 0 differing; 625 user-data folders, as at the
  open; the boot time the same.
- **The listing**: `tools/listing_lh.sh`, the 24 gates that list `docs/reports` or read the newest report, each prediction first
  (`logs/lst1.pred`, `logs/lst2.pred`). lst1, 17:34:21–17:38:09, on a clone of the frozen tree with the report before the
  closing check's folds (`report/LH.pre_close.md`), named *Dawn of Decay IA docsub* (its folder holds all three player's-file
  names, by exact path): the 24 at their run-of-record counts, 0 failures, no Parse Error or SCRIPT ERROR; `check_jt` 218
  reports listed, the newest LH.md, its closing block read. lst2, 17:54:44–18:00:41, by `tools/subset_lh.sh` on three
  clones of the frozen tree holding the mended state and the folded report (`report/LH.lst2.md`, this line pending): the
  same 24 and every other gate that names `docs/state.md` but `check_de` (a pass over the run's logs), 60 targets, each at
  its run-of-record count with 0 failures and no Parse Error or SCRIPT ERROR (`logs/sub4/`, read by grep and by
  `tools/cmp_counts_lh.py`), `check_ku` 88 and `check_kv` 40 on clones whose folders hold the three names, `check_jt` 218
  reports, the newest LH.md. The landed report differs from lst2's copy in this line alone.
- **The closing check**: (a fresh reader of this section, the run's lines and every line changed after the fresh reader;
  `report/briefs/close_check.run.md`, launched 17:34; its reply saved on arrival, `report/close_check.md`): **HIGH 1 /
  MEDIUM 3 / LOW 10**, each tested at source and taken — H1 LE asks for five of the figures §5 had called unasked, and the
  curve's steps have constants the review asked for as tokens (§5 and the state's item 5 now say so); M1 the summary reads
  three forms, not every form; M2 three review rows left under the digit rule, now in §5; M3 two rows' `fixes` described
  the draft (`edits/mends_lh.py`'s `FIXES` now hold the landed text's); and ten times, counts and words made exact, one of
  them (L9) in the state. **Two of its findings moved the state after the run** (next).
- **The state, mended after the run**: H1's sentence in LH's item 5 and the WHERE's *archiving …* phrase (L9), each
  rewritten to the same byte count, so every figure the state gives of itself (529,198 B, 3.21 KiB) stands, and the index
  re-stamped the two blocks they sit in (`index_stamp.py`: two stamps of the same width). The edits are in
  `edits/rulings_lh.md` and `edits/state_lh.py`; every script rebuilt from HEAD (`lanes/rb`, 17:52:06) gives a tree that
  differs from the frozen one in `docs/state.md` alone, and that file lands from the rebuild (`tools/land_lh.py` checks
  the size and the four changed lines; every other file lands at its frozen md5). The literal sweep of the mended state
  against the copy the run read: 0 lost, 0 gained (`scratch/lit_close.tsv`). The gates that read the state or the report
  ran again on a clone holding both (the listing, next).

## FOUND AT LH

Found while LH was built, none fixed here; none moves a gate's verdict today. Each was tested at source by a reader other
than the one who found it (`report/found_verify.md`, `report/new_text_reader.md` and `report/fresh_reader.md`, in LH's
work folder) before it was written here.
- **The Warrior's free action is lost inside the Warrior's own cast** (Slaughterhouse, Last Word): `battle.gd`
  `_grant_free_action` sets the next turn just before the clock, and `_resolve` then adds the cast's own delay on top.
- **Aegis Wall heals a Martyr Cleric**: `unit.gd` `heal_amount` refuses only a heal flagged external, and Aegis Wall's heal
  passes no flag (`battle.gd` `_resolve`).
- **A glass cell's flag outlives its hold**: `glass_hold` is cleared only by damage (`unit.gd` `take_hit`,
  `take_tick_damage`), never by a release, so a later ordinary hold on the same enemy breaks on its first damage.
- **Firedraw ends Burn without consuming it** (no `_overburn_refund` call in its arm), beside Long Fuse's *Only consumption
  ends it*.
- **The enemy Cleansing Rite has no carrier**: its arm and its AI pick stand (`cleanse_allies`), no enemy in
  `data/enemies.json` carries it, and the glossary's Chilled entry names it.
- **Vengeance has no live source**: only a test fixture grants it; Shared Hide's text names it because the code reads it.
- **Shared Hide's buff half reaches a companion only through Last Howl**: every other status on its list lands on heroes,
  the caster or enemies, and its exception, Blessing of Zeal, cannot be cast on a companion.
- **Second Whistle also raises Call the Wilds' companion and a companion returned at a fight's start** (`_do_summon`'s
  floor, not gated on the caller); the text names Summon Companion only.
- **Arbiter judges again once the mark falls with the Cleric down**; **Formless's upside is its own constant**
  (`FORMLESS_DEALT`, `FORMLESS_TAKEN`), equal to the stances' only while the figures agree, and only the dealt pair is
  held by a gate (`check_hl`).
- **Ruin's +2% damage taken is read only in the strike loop**: `_companion_hit` and a tick read no Ruin (`battle.gd`
  `_resolve`; the Cleric drafter's note, tested at source by the fresh reader), so a companion's blow and a tick take no
  more damage from Ruin, as LE §3f found.
- **The surfaces §5 lists** keep the old words.
- **A hole in LH's own sweeps**: the literal sweep and the rendered sweep count whole literals, so a gate's `%`-format
  pin (`check_hp`'s Tithe sentence) passed both and red in subset 1; LH wrote a format sweep for it (§3).

## NEEDS A RULING — THE RUNE AND ENGINE TEXT FIXES BUILT; THE ES RULE's GRANT RECORDED; WORDING CALLS THE DESIGNER's TO REVERSE

1. **THE RUNE AND ENGINE TEXTS (LH §1)**: 58 rune texts, 15 engine texts and the text of 5 rule engines, to the
   review's D7 (its §8), its replies' rune and engine rows and LE §3f and §4, in the cards' words (LG §1: *Break damage*,
   *maximum health*, *% of Attack*, *Bleed buildup*, *stance*, *affliction*, *Loyalty*, *held*, the status *Mocked*), keywords
   capitalised, the hero named in place of a pronoun, reasons and advice cut. Each changed claim was read at its code line
   (each row's source in `edits/texts_lh.json`, LH's work folder). **Else**: any row back to HEAD's words, one at a time, with the pins LH §3 moved for that row.
2. **THE ES RULE's GRANT (LH §1)**: `CLAUDE.md`'s ES block says a batch never re-authors a rune; the designer asked for this
   rewording by name, so LH recorded it there as one bullet and moved no magnitude, which is the block's own test. **Else**:
   the bullet struck and every rune text back to HEAD's.
3. **WORDING CALLS, THE DESIGNER's TO REVERSE (LH §1)**: *Mocked* for the Warrior's taunt (Goading Roar);
   *the hero furthest from full* for the lowest share of health (Tithe, Medic; *the other enemy furthest from full* on Long
   Watch); *damage from attacks* for a cut only the
   strike loop reads (Bracing Line); *points* and *upside* for a stance's summed bonus (Whetstone); *affliction* for a
   harmful effect on an enemy (Trapper, Medic), and *harmful effect* kept for what a hero sheds (Medic); *Loyalty* for the
   companion's meter, and *is lost* for what happens to it when the companion falls; *critical hit* and *critical chance* for *crit*; *acts
   immediately*, Last Word's words, for Slaughterhouse's *free action*; Seasoned Fighter's signs as *10% more taken* and
   *10% less dealt*; *a span from the start of one of the Warrior's turns to the start of the next* for Momentum's window;
   *up to N times* for Sanctity's cap; *a fielded companion* and *no Ghostpack strike or splash* for what Volley counts;
   *the Chilled cap or past it* for Killing Cold's *maximum Chill*; *used up or runs out* for Nexus Ward ending
   (Detonating Ward); *heal* for Ruin's *lifesteal* (Standing Mark); and four clauses cut as restatement or flavour (Open Vein's *it fills sooner, never deeper*,
   Deepening Hex's *whatever the threshold is*, Heavy Bolts' *patience turns into force*, Glass Prison's *cells*). Eight texts
   were tightened to fit the rune pouch and the Peddler unscrolled (`check_gt`), each keeping its fixes: Mercy, Sanctity,
   Arbiter, Volley and four ordinary runes (Blood Debt, Ember Leap, Common Foe, Second Winter). One figure the review asked
   for is now stated with the token that already holds it: Runaway Resonance's build, *1 Resonance* a cast
   (`Battle.RESONANCE_PER_CAST`). **Else**, one at a time: HEAD's words where LH changed them.
4. **THE SPECIAL PATH AND THE PAIRS, NOT WRITTEN INTO A TEXT (LH §5)**: a rune or engine bonus that a card running its own
   code never receives (the review's D2, LE's ruling 4) keeps its rule in the words, and each is named in LH §5, not
   narrowed; a pair of runes that undo each other (D3) gets no sentence. **Else**: each text narrowed to the exception once
   the designer rules D2 the other way.
5. **NOT TAKEN, AND OPEN**: the 24 engine runes' placeholder texts; every rename (D5) and the review's D1–D6; every figure.
   **Figures a text could state and does not** (LE §3f and §4 ask for five of them; LH's brief kept every text's
   tokens and digits, one token excepted): Abundance's shield lasts 2 turns, Burning Ground's burn is 5% of the Cleric's maximum
   health, Second Winter's hold counts at most 12 turns, the press sequence's figures (the glossary's Focus entry states
   them) and Savage Presence's 75% cap, each with a constant a token could name; the Warden's and Swordmaster's defensive
   check, which the glossary carries; and Second Barb's 3-turn afflictions, Blood Debt's Blood Frenzy step for each 5% of the payer's maximum health
   missing and Glass Prison's limit rising by one, inline in the code with nothing to name. **Claims the words alone
   could not fix**: Runaway Resonance's curve steps and its *NO MAXIMUM* beside a cap of 99; the Devout's *the ally's
   maximum health* (the releasing hero's own) and its bare *recovers 3%*, both printed by a token; the Occultist's *every
   tenth stack* and Oathkeeper's *evenly*, figures retyped as words; Ruin's *+2% damage taken*, which a companion's blow
   and a tick do not read; *debuff* beside *harmful effect* for one set; a spender and a re-judging no text has room for
   without the rune pouch scrolling (`check_gt` §1: Mercy's list leaves out Intercession, which spends a stack when it
   saves a hero; Arbiter's raised Cleric judges the next enemy it damages once the mark has fallen with the Cleric down).
   The chips, status icons, blurbs and glossary rows that keep an old word beside the new texts; and the code gaps the
   drafters and readers found (LH's FOUND AT LH).

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None.** LH adds no gate and grows none. Its re-pins (§3) replace a needle in place; `check_jp`'s put-back list grows by 55 rows of data, not checks.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LH ran Lane B's floor (`docs/instrument-rules.md`) and,
   beyond it, the premises at source, the literal sweep and a rendered sweep before each prediction, a reader of the new
   text, a documents' reader, a reader of the FOUND claims and a fresh reader: the run of record on the frozen tree held every line (`check_de` 873 / 0 over 213 targets, 16:19:09–17:33:05),
   and the read-back found the player's files unchanged and the tree unchanged but for the lane's own `.git/index` (§8).
2. **What was decided, and what is out of scope** — the rune and engine text fixes, built on the designer's *lets do the
   same cleanup for runes and engines*, with the ES rule's grant recorded. **Out of scope at LH**: every rename, the review's
   D1–D6, every figure, the 24 engine runes' placeholder texts, and the surfaces §5 lists. **Still open, the designer's**:
   LH's items 1–5; LG's items 2 and 5; LF's items 1–6; LD's items 1–5; KJ's RULINGS OWED items 1–8; the readings KK to LH;
   KI's item 1; the look-list rows left NOT YET. **Parked by the deferral**: KQ's three questions, KP's two, GU's two prices
   and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LH.md`); the kit review's report and replies
   (outside the repository); LE's report (`docs/reports/LE.md`) and LG's (`docs/reports/LG.md`); every fact about the code as
   a file and a function (THE RECORD's FACTS, and each row's source).
4. **The open questions, both branches decided** — none of LH's own stands open: each item is taken or named with its way
   back (NEEDS A RULING). **The next batch is the designer's**: the review's design decisions D1–D6 (D2, the special path,
   first: it decides whether the texts §5 names are narrowed or the cards are paid), LE's four rulings, or the next core
   system.
5. **The room** — the state closes 3.21 KiB under its 520 KiB (PROJECTED FOR LI, in the state's WHERE).
