# Batch KV — The Draft Label: Which Conjunction a Card Feeds

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KU landed (`91dbd87`), its closing message said the draft-card label —
the line naming which conjunction a card can feed — was ruled to ship *with the second and third* conjunctions, that the reason it
waited (one recipe, nothing to look up) fails now that there are two, and that KU did not build it; it recommended building it
next. The next-step box asked *"Build the draft-card combo label next?"*, and the designer answered *"Yes, label next"*
(`RECORD_KV.md` in KV's work folder, verbatim). That answers KU's RULINGS OWED item 7. Balance stays parked by the designer's
word at KR (*"dont worry about balancing ,we need to get all the core systems in before we do any balancing"*): the label states
no figure. KV declares **Lane A**: a new surface, a new gate.

**THE VERDICT: DONE — THE DRAFT LABEL IS BUILT, THE DESIGNER's *YES, LABEL NEXT*: EVERY DRAFT CARD THAT CAN FEED A CONJUNCTION SAYS SO UNDER ITS FIGURES, ONE LINE FOR EACH, AS THE RECIPE — *CONJUNCTION: RUPTURE (BURN + CHILLED)*, *CONJUNCTION: SEIZE (CHILLED + CRIPPLE)* — EVERY NAME READ OFF THE GAME's OWN TABLES, AND THE SAME LINE ON THE CARD's HOVER IN THE KIT PANEL AND THE KIT PREVIEW. TWENTY-SIX CARDS CARRY IT: A CARD THAT LAYS A BURN, A CHILL OR A CRIPPLE WHERE NONE STANDS, OR LAYS A STATUS THAT LAYS ONE ON WHATEVER STRIKES ITS HOLDER. `check_kv` HOLDS IT (30 CHECKS, TWELVE CONTROLS, EACH BITING ON ITS OWN WORDS), ITS CENSUS CASTING EVERY ONE OF THE CORPUS's 233 CARDS SO A CARD ADDED LATER THAT LAYS AN INGREDIENT REDS UNTIL IT IS NAMED; THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 837 / 0 OVER ITS 204 RECORDED TARGETS, EVERY LINE OF ITS PREDICTION HELD, AND EVERY STEP OF LANE A's FLOOR RUN (§4) — THE BLOCKS' READER's REPLY BEFORE THE FIRST LANE EDIT. BALANCE WAITS, THE DESIGNER's WORD: NO FIGURE WAS CHOSEN. NO QUESTION IS PUT; FIVE READINGS STAND FOR THE DESIGNER TO CONFIRM, THE CHIEF OF THEM THAT THE RIDERS — IMMOLATE, HOARFROST ARMOR, STALKING HORSE — CARRY THE LABEL.**
- **The label, built** (§1): `Classes.conjunction_lines`, called in the one builder of a card's figures, above the gated tell; the
  cards it names are `Classes.conj_feeds` — the card's own `applies_status` field, or `CONJ_FEEDS` for what no field says.
- **The bot is untouched and no sim ran** (§2): nothing changes in a fight.
- **What it does not do**: no label for what a card eats; no line in the battle tooltip; the three conjunctions still designed stay
  designed; `check_hu` §2b's census keeps the hole KV closed in its own (FOUND AT KV).

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`91dbd87`) before any edit (`report/premises.md`, P1–P11, in KV's work folder), with the rows the blocks' reader
settled.

| Claim | At source | Holds |
|---|---|---|
| The label is ruled to ship with the second and third conjunctions, and is unbuilt | `CLAUDE.md`'s conjunction block; `docs/reports/HS.md` §3e (*the draft entry naming which conjunction a card touches is load-bearing for the decision the designer wants*); KU's RULINGS OWED item 7 | yes — the designer's *Yes, label next* answers item 7 |
| The draft card's figures are one builder, read by three surfaces | `Classes.computed_block`; the draft card (`map_screen.gd`), the Kit panel's hover (`Run.ability_hover`), the upgrade preview's diff (`Run.upgrade_preview`) | yes — so the label is on the draft card and the hover the Kit panel and the kit preview share; the preview shows only lines that move |
| The gated tell is the block's end on purpose | `computed_block`: *THE TELL … LAST IN THE BLOCK on purpose*; `GATED_TELL` is two lines of its own | yes — the label sits above it |
| `Classes` may not preload `battle.gd`, which names autoloads; a runtime `load` reads its constants | CLAUDE.md's preload rule (CT); a probe on a HEAD lane read `CONJUNCTIONS` and `STATUS_INFO` at a harness's first line; `Classes.figure_value` already reads them so (`FIGURE_SOURCES`, `_figure_consts`) | yes — the label reads through that cache |
| No field says, for most cards, which statuses its cast lays | `ab.applies_status` names an ingredient on 8 cards (Fireball, Smoulder, Firestorm, Frostbolt, Razor Ice, Shadowrend, Hamstring, Shrapnel Charge); the rest lay theirs in a handler, on a primed board, or through a buff on the caster | yes — the field is read, and a table names the rest |
| *Stalking Horse lays a random status* (the plan's P9) | its cast lays a buff on the Hunter; each enemy that strikes him takes the next of a fixed cycle (`STALKING_HORSE_STATUSES`) | **no** — it is a rider (the blocks' reader's H1), labelled by KV's reading 2 |
| `check_hu` §2b drives the corpus once (good, seed 7) on a burning and a chilled board | its print: 4 chilling and 8 burning cards | **partly** — 230 of 233 (no class basic, FOUND AT KV); no Cripple, no second grade, no guard, no primed board and no strike |
| The designer deferred every balance decision until the core systems are in | the designer's words, `RECORD_KR.md` item 1 (KR) | yes |

## §1 — THE DRAFT LABEL

**What a player sees**: under a draft card's figures, above the gated tell, one line for each conjunction the card can feed, as
the recipe in the block's own *Key: value* form — *Conjunction: Rupture (Burn + Chilled)*, *Conjunction: Seize (Chilled +
Cripple)*. A card that lays a Chill shows both; a Burn card Rupture's; a Cripple card Seize's. The same block is the Kit panel's
and the kit preview's hover, so the line is there too. **Every name comes off the game's data** — the recipes are `battle.CONJUNCTIONS`, the names
`STATUS_INFO`'s — so a third conjunction labels its cards by its own table row, and a new ingredient's handler cards by rows in
`CONJ_FEEDS` (`check_kv` §2 reds until they are named; its primed boards carry today's three ingredients and owe a new one).

**Which cards feed one** (`Classes.conj_feeds`): a card whose own cast lays an ingredient on an enemy that lacked it — at any grade, in any guard,
on a board that holds what it needs — or lays a status on its caster that lays one on whatever strikes him (a rider). **Two
sources, never two copies of one fact**: the card's `applies_status` field (8 cards), and `Classes.CONJ_FEEDS` for what no field
says (18 cards: a handler's write — Bola, Lunge, Stoke, Flamewave, Cinderfall, Ember Debt, Detonation, Choking Smoke, Blizzard,
Glacial Prison; a primed board's — Firedraw, Pyre Wake, Rimebinding, Cryoclasm, Deep Winter; a rider's — Immolate, Hoarfrost
Armor, Stalking Horse — this one on one striker in its six-step cycle). **26 cards carry it, 34 lines in all**; two, Flamewave
and Razor Ice, are opening cards in no draft, so theirs shows on the hover.

**Held to a driven census** (`check_kv` §2): every card of the corpus — 233 — cast on a clean board at grades good and perfect
(the Warrior's in both guards); where it laid nothing, again on three primed boards (the other foes carrying every ingredient,
the target carrying them, another foe held in the Cryomancer's ice), an ingredient counting where it lands on a body that lacked
it; and where a cast left its caster a status, every foe strikes him back — against a baseline strike with no card cast, which
lays nothing. The census must equal the field and the table exactly: a card added later that lays an ingredient reds until it is
named, a name that lays none reds, and a table row that repeats its card's field reds §1.

## §2 — THE BOT, AND NO SIM

**Nothing changes in a fight.** The label is text on two static surfaces; no rule, figure or pick moved, the bot takes the first card
offered (`run_sim._award_draft`) and reads no label, so the bot census gains no row and **no sim was run** — a sim tests what a change
does in a fight, and this one does nothing there. The drive that holds the label is `check_kv` §2's census, which casts every card.

## §3 — WHAT ELSE MOVED

**No gate needed a repair.** The label adds lines to the block and touches no figure, no draw and no status. The first pre-run
read 174 of the battery's targets green but one — `check_iu` §8, the routing record's close list, a placeholder until the
close-read — and recon 1, the whole battery on the same build, read the rest, the gates that open the hero draft screen among
them (`check_gj`, `check_gv`, `check_he`, `check_hl`, `check_map_screen`), with no red but the two the battery carries, word for
word KU's run of record's (§4); the run of record read them all again on the tree that lands.

**The new gate and its records**: `check_kv.gd` (30 checks; 27 to 30 by the lane, its §6 byte checks reading the lane's
own user folder); its row in `run_battery.sh`'s list and in `baselines.json`
(`check_kv` 30, written after `check_ku`'s); `check_parse` 280 → 281, one file more; `pin-manifest.json` rebuilt with it; and
`docs/reports/IU-rules-census.tsv`'s KV-001 — the new door rule, HELD by `check_kv` §2, as KS-001 to KU-001 were written (the
close-read's L4).

**The documents**: `docs/master.html` (the draft section's computed block names the recipe, with its example and who carries it;
the conjunction block says every draft card that feeds one names it; the stamp); `docs/changelog.html` (KV's entry, newest
first); `docs/design-notes.md` (why now, why the riders are labelled, why the recipe in the block's own form, at the top);
`CLAUDE.md` (the conjunction block's marker off — the label is built; the computed block's reference names the recipe; a door:
a card that feeds a conjunction is named in `Classes.conj_feeds`); `docs/text-standard.html` §1.2's draft row; the glossary's
*Conjunctions* entry (a draft card whose cast lays an ingredient names each conjunction that ingredient makes); `docs/state.md` (KV's RULINGS OWED and
FOUND AT KV with their rows; KU's item 7 answered, and its heading; THE FOUR OTHER CONJUNCTIONS says the label is built; FOUND
AT GM names KV's census against its question; a look-list row for the label; the rules census's tally, KU's row and KV's; the
WHERE; the Next line) and `DoD-archive/state-archive.md` (KV's cut: five closed items, 1,488 B — FOUND AT KU's label item,
answered by this batch, and its reader's item, a process record; the playtest's pilot item and its deck item; the class merge's
Channel item, its row narrowed).

**The game files**: `scripts/classes.gd` (`CONJ_FEEDS`, `conj_feeds`, `conjunction_lines`, the call above the gated tell,
`_battle_consts` reading `battle.gd`'s constants through the figure cache) and `scripts/map_screen.gd` (the draft card's comment
that lists the block).

## §4 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step with its time, in the order
the work folder's times bear out (`PROGRESS.md` and the files' own times; where they part, both are given):
- **The readings at the open** (12:51:27, `tools/readings_kv.sh open` — one command for the open and the read-back; its usage
  comment alone re-named at 13:58:11, when the landing tools were re-pointed from KU's): the player's
  90 files by md5 (`userdata_open_md5.txt`), 623 user-data folders, the boot time (`boottime_open.txt`). The player's folder is
  read only for those md5s and that count: nothing written or launched there.
- **The push check**: `origin/class-merge` at `91dbd87`, local HEAD, no tracked change, at 12:51:28 (`push_open.txt`); and again
  before the landing: `origin/class-merge` at `91dbd87`, local HEAD, no tracked change, at 16:49:03, after the run of record and its read-back (`logs/push_preland.txt`).
- **The record** (`RECORD_KV.md`, the file 12:51:34, its header *written 12:52*): the designer's *Yes, label next*, verbatim, with the question it answered.
- **The routing of record before any edit** (`docs/reports/KV-routing.md`): the subjects (`report/subjects.md`), `route.py` on
  HEAD's state at 12:53:20 — 15 rows matched by a trigger, 17 blocks named by the record, the core read whole — 43 blocks cut
  (`route/route_cut.md`, 12:53:30).
- **The premises at source** (THE RECORD's FACTS above; `report/premises.md`, P1–P11, 12:54:47; P5 proved by a probe on an unedited
  HEAD lane: a runtime `load` of `battle.gd` reads its constants at a harness's first line) and the plan (`report/plan.md`, R1–R4).
- **The census measured before any edit** (`logs/census_head*.log`, eight runs on the unedited HEAD lane, 12:56:24 to 13:14:45,
  measurements only — `PROGRESS.md`'s *12:56–13:05* is the first two, which printed no count): the first count at 13:08:31, 230
  cards (the three class basics left out — the new text's reader's H1; the gate drives all 233 since), 18 found on a clean board;
  the primed boards the blocks' reader's H2 asked for, 13:09:43 to 13:13:20, found Firedraw and Pyre Wake, then Rimebinding and
  Cryoclasm, then Deep Winter; the strike-back, 13:14:45, the three riders. A Break's hitstop puts the time scale back to one
  (`battle._break_impact`), so the census's wipe clears Break as `check_hu`'s does, and sets the scale before each cast — KV's own.
- **The blocks' reader** (`report/blocks_reader.md`, saved 13:11:40; ~13:08 by `PROGRESS.md`): **2 HIGH, 7 MEDIUM, 9 LOW**, every
  premise read. **Its reply came before any lane edit** (the first, 13:19:30 by `logs/.first_lane_edit`; 13:19:22 by
  `PROGRESS.md`): Lane A's order kept. Every finding taken in REVISION 1
  (`report/plan.md`): H1 Stalking Horse lays no random status — a rider, labelled by reading 2, P9 struck (THE RECORD's FACTS); H2 a
  card that lands nothing on a clean board is driven on primed ones (its five — Firedraw, Pyre Wake, Rimebinding, Cryoclasm and
  Deep Winter — found so); the field half read off
  `applies_status` and the table naming only what no field says (the reader's M2); the recipe in the block's own *Key: value*
  form; the figure cache reused; one seed; the draft card's comment that lists the block mended (M5).
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_kv.py`, `gates_kv.py`, `docs_kv.py`, `state_kv.py`,
  `fill_kv.py`; `check_kv.gd` itself; each kept as it stood before a revision, `.r0` to `.r5`; the routing's
  `tools/routing_kv.py` beside them), every anchor asserted once, the tree
  built fresh from a clean clone each time (`tools/build_kv.sh`); the landing behind the hash guard (below).
- **A new gate**: `check_kv`, 30 checks in six sections; `run_battery.sh` and `baselines.json` (its row; `check_parse`
  280 → 281) carry it. Its standalone run on the first build (`logs/g0/`, 13:20:15) read 30 / 1 — its own gated arm read the
  block's last line where the gated tell is two lines; it reads the block's end now (`logs/g1/`, 13:21:01: 30 / 0).
- **The first pre-run** (`logs/PREDICT_P1.md`, 13:21:28; `logs/p1/`, 174 gates on three clones of the build of 13:21:21, to
  13:47:34): `check_kv` 30 / 0, `check_parse` 281 / 0, `check_ku` 86 / 0 — the prediction's 88 missed by its §10, whose byte
  checks run only where the lane's user folder holds the file; every target green but `check_iu` §8 (the routing's close list,
  owed to the close-read), as predicted; none of the possible reds the prediction named came. **It read 174 of the battery's
  targets**: 27 more were left out, among them the gates that open the hero draft screen (`check_gj`, `check_gv`, `check_he`,
  `check_hl`), with `check_de`, the two scene targets and the harness — recon 1 and the run of record read them. `check_de` cannot run outside a
  battery, the scene targets cannot run in a subset, and the harness reads its gate from `DOD_GATE`, which the subset sets none of.
- **The controls** (`tools/ctl_kv.py`, its arms and the FAIL words each wants written at 13:21:53, before the run; `logs/ctl/`,
  13:48:19 to 13:55:05, each arm on its own clone of the build, `check_kv` alone, its FAIL lines read against the words the arm
  names): **11 of 11 bit**. V1 Bola left out of the table, V8 a rider (Immolate) left out, V9 a primed board's card (Firedraw)
  left out — each §2's *lands an ingredient its feeds do not name*, naming the card; V2 a card that lays nothing named (§1 and §2);
  V3 a table row repeating its card's field (§1); V4 the line's form (§1, both recipes); V5 the call moved below the tell and V6
  the call removed (§3); V7 the field half not read (§1, §2, and §3 — Frostbolt loses its lines); V10 master's words and V11 CLAUDE.md's marker back (§5).
  **No gate was repaired, so no HEAD-copy arm is owed.**
- **The literal sweep** on the first build (`logs/litsweep_r1.tsv`, 13:53:28; read1, a frozen copy of the build of 13:21:21):
  31,349 literals, **LOST 5**, none a needle a gate reads from the file that lost it — `CLAUDE.md`'s old marker sentence is
  `check_kv` §5's own absence; *arcane*, *is_spell*, *dmg_type* and *lost_turn* left `docs/state.md` with the archived Channel item
  and KU's WHERE, and every gate holding them holds a code literal and reads no state text for it (each holder's state reads
  grepped: `check_ku` §9 reads two other sentences, `check_jx` §4 asks only for the old shape's absence).
- **Recon 1** (`logs/PREDICT_R1.md`; launched 13:57:14 on lanes/r1, a clone of the build of 13:21:21 — before every reader's mend —
  `logs/r1.out`, `logs/r1out/`, to 15:20:37): the whole battery, as reconnaissance. **Every line of its prediction held**:
  `check_kv` 30 / 0, `check_parse` 281, `check_ku` 88; `check_iu` 185 / 1 (§8, the close list then a placeholder) and with it
  `check_de` 837 / 1 — KU's 833 and `check_kv`'s row's four — 204 of 204 recorded targets swept, 1 off (`check_iu`); the two carried
  reds word for word KU's run of record (`check_cm_live` 13 / 5; `check_gj` 70 / 1, *the card says +170 gold and the purse moved
  190*); the seeded roads at KU's counts (`check_gp` 441, `check_go` 369, `check_gf` 104, `check_gv` 1,072, `check_fh` 168,
  `check_jq` 67, `check_ct_map` 83); the unseeded in their bands (`test_batch_an` 6,019, `test_batch_bk` 131, `check_hk` 170); the
  harness 22 / 382 / 8; the gates that open the hero draft screen green (`check_gj` but its carried red, `check_gv`, `check_he` 258,
  `check_hl` 170, `check_map_screen` complete); no `SCRIPT ERROR` or `Parse Error` in its 205 logs.
- **The new text's reader** (`report/new_text_reader.md`, saved on arrival, 14:01:07): **1 HIGH, 5 MEDIUM, 14 LOW**. Its HIGH: *every
  card* was false — `check_kv` §2's owner map took no `Classes.kit()` card, so the census drove 230 of the corpus's 233, the class
  basics (Strike, Magic Bolt, Smite) never cast, and its floor (`cards >= 200`) could not see the gap; the census now walks the kits
  and any talent grant, asserts it drove the whole corpus and prints *CHECKED n of m*, and control V12 (the basics out) reds it.
  Its MEDIUMs: the reading numbers in two comments one off (state's 2 and 3); Downwind's exclusion worded so it took in three
  labelled cards that carry a status (Firedraw, Cryoclasm, Rimebinding); Stalking Horse said to lay on every striker — one in its
  six-step cycle; master's *the draft section above* — the draft is §6b, below; and Killing Frost, which deepens a standing Chill,
  outside a rule worded *lays a Chill* — the rule is *where none stands* now, and reading 3 names it. Every MEDIUM taken
  (M5's words reached `CLAUDE.md`, KV-001 and the glossary, and the Seize a Killing Frost stack can complete reached reading 3,
  only at REVISION 3 — the fresh reader's M3 and M4); the
  LOWs taken but L12 (owed at the close, which this section closes) and L14, a wording option put beside reading 4 (NEEDS A RULING).
- **The close-read** (`report/close_read.md`, saved on arrival, 14:03:21; the 134 blocks KV did not open, and the blocks it edited):
  **0 HIGH, 2 MEDIUM, 7 LOW**, the archive word for word, every row within 400 bytes, the room figures true. Its MEDIUMs: THE
  PLAYTEST'S heading kept PLAYTEST-b12, the pilot item KV archived (struck); the reading numbers (as the reader's). Its LOWs taken
  but L3 (four triggers of THE CLASS MERGE's row that name nothing, stale at HEAD, left); its L4 wrote KV-001 into the rules census
  and the tally KU's row and KV's; of its six archive candidates the two it graded High went (the deck item, KU's reader item), the
  state's cut five items, 1,488 B. The state closes **3.54 KiB** under its ceiling, under the 6 KiB margin — said, not hidden.
- **The positional readers** (`route/positional_kv_a.tsv`, `_b.tsv`, 102 reads each, every read emulated on both trees;
  `route/positional_kv_a_reply.md`, 14:06:12, `_b_reply.md`, 14:04:15, saved on arrival): **A — 73 STANDS, 12 IN-PLACE, 9 LINE-SHIFT, 8 OFF-SUBJECT,
  0 UNPORTED; B — 65, 21, 16, 0, 0.** A's eight OFF-SUBJECT are one defect: master's stamp, *the draft label*, ended one character
  short of the 60 characters fourteen suites read from *Last updated:* (eight on reader A's list), so each window ran into `</b>`
  (JX's spill); the subtitle is
  *the draft card's conjunction label* now, 78 characters to `</b>`. Both named a soft spot: `CONJ_FEEDS` spells each card
  `"Name":`, the shape some tranche reads anchor on — none moved, and FOUND AT KV says what a later row could do.
- **REVISION 2** (every reader's findings, `PROGRESS.md`): `check_kv` `.r5`, `game_kv.py` `.r1`, `docs_kv.py` `.r1`, `state_kv.py`
  `.r1`, `rulings_kv.md` and `found_kv.md` `.r1`, `gates_kv.py` `.r0` (KV-001), the routing's close list; the build of 14:07:52.
- **The second pre-run** (`logs/PREDICT_P2.md`; `logs/p2/`, 55 gates one at a time on a clone of that build, beside recon 1,
  14:08:21 to 14:26:39): every one green, no `SCRIPT ERROR` or `Parse Error`, the suites' own count lines read by hand —
  `check_kv` 28 / 0 (*CHECKED 233 of 233 cards*, 1,177 casts, 784 on a primed board; 28 because §6's byte check runs only where
  the lane's user folder holds the file, and the lane named *IA probe 2* holds fewer of them than the controls' clones, which read
  30 — P1's clone of that name read `check_ku` 86 by its §10, the same), `check_iu` 185 / 0 (§8 green: the
  close list filled; KV-001's needle held), `check_iv` 119, `check_is` 96, `check_it` 42, `check_iq` 88, the
  fourteen stamp-window suites and the glossary's readers at their counts; none of the possible reds named came.
- **The controls re-run** on that build (`logs/ctl2/`, 14:27:11 to 14:31:32): V1, V2, V7, V8, V9 and V10 — the arms on what
  REVISION 2 touched — and V12, new: **7 of 7 bit.**
- **The literal sweep on the build of 14:07:52** (`logs/litsweep_r2.tsv`, 14:35:56): 31,350 literals by its printed line (not saved; the final sweep's is), **LOST 5**, the same five,
  held as above.
- **The WHERE's pointer** to this report's verification said §5, which is §4: `state_kv.py` `.r2` mended it (the closing block the
  same), the build of 14:37:13, and **the third pre-run** read the WHERE's eight readers and `check_iu` on it (`logs/PREDICT_P3.md`,
  `logs/p3/`, 14:37:42 to 14:39:26): every one green at its recorded count — `check_is` 96, `check_jh` 264, `check_js` 81,
  `check_jl` 62, `check_jr` 87, `check_jg` 234, `check_jk` 65, `check_jo` 54, `check_iu` 185.
- **The fresh reader** (`report/fresh_brief.md`, `report/fresh_read.md`, 14:55:02; on the report assembled at 14:37:31 and the read
  copy `lanes/read2`, the build of 14:37:13, before the run of record): **3 HIGH, 5 MEDIUM, 18 LOW**. **Its HIGHs**: §3's *every
  gate that reads the block … green but one* rested on a pre-run that read 174 of the battery's targets and left out the gates
  that open the hero draft screen (said now: recon 1 and the run of record read them); P1's `check_ku` was 86, not the prediction's
  88 (said, with its §10's reason); and *the literal sweep on the final build* swept the build before the WHERE's §4 mend and P3,
  which the report did not name (both named; the sweep re-run on the final build, below). **Its MEDIUMs, each taken**: the lane
  name P2 ran under was P1's first clone's, not new; the census's times and the blocks' reader's H2 credited with all five
  primed-board cards; Killing Frost's half of the new text's reader's M5 — a stack on a freed Chill can complete a Seize — put
  in reading 3 with its alternative; *where none stands* carried into `CLAUDE.md`'s door and block, KV-001 and the glossary; and
  **`check_hu` §2b's census, which this report called *every card*, has the owner-map hole KV closed in its own gate** — verified
  at source and put in FOUND AT KV. **Its LOWs taken**, but L4's figure, saved now with the sweep's own output: the times given
  both ways where they part; *fourteen* stamp-window suites; the revisions `.r0` to `.r5`; V7's §3; a repeated field reds §1,
  not §2; the bot's draft hook (`run_sim._award_draft`, verified); `check_hu`'s wipe the Break's and the scale KV's own; the four
  labelled consumers; the battle tooltip as reading 5's; the third conjunction's handler cards; reading 2's alternative; the
  baselines note's 27 to 30; Stalking Horse's one in six in master and `CLAUDE.md`; the readings tool's 13:58:11 change; M7's
  wordings; the DH rule by its reasoning; the routing's cut bytes said.
- **REVISION 3** (the fresh reader's findings; each edit script kept as it stood before, `*.r3pre`): `CLAUDE.md`'s door and
  conjunction block, KV-001 and the glossary say *where none stands*; master's and `CLAUDE.md`'s rider clause Stalking Horse's one
  striker in six; readings 3, 5 and 6; FOUND AT KV's `check_hu` item and its row; the baselines note's 27 to 30; a `classes.gd`
  comment (a repeat reds §1); the routing's cut bytes said and its first edit 13:19:30; the build of 14:58:41 — the tree that lands.
- **The fourth pre-run** on it (`logs/PREDICT_P4.md`, `logs/p4/`, 60 gates one at a time — P2's 55 and P3's nine, each once — beside recon 1,
  14:58:58 to 15:18:27): every one green at P2's and P3's counts, no `SCRIPT ERROR` or `Parse Error`, the suites' count lines
  read by hand; none of the possible reds named came.
- **The controls on the tree that lands** (`logs/ctl3/`, 15:18:42 to 15:20:33): every arm's anchor dry-checked on it first, 12
  of 12 found once; V3, V10 and V11 — the arms beside what REVISION 3 moved — **3 of 3 bit**.
- **The literal sweep on the tree that lands** (`logs/litsweep_r3.tsv`, `logs/litsweep_r3.out`, 15:24:46): 31,350 literals,
  **LOST 5**, the same five, none a needle a gate reads from the file that lost it.
- **Each finding's phrases grepped to none** (thirty-two, over thirteen of the files KV wrote in the tree and the report's sources):
  two hits stand, each meant — `docs/state.md`'s two `Classes.draft_ability`, HEAD's own about another question, and the
  report's quotation of master's old pointer as the finding it was.
- **The run of record** (`logs/PREDICT_RUN.md` 15:25:24; the freeze 15:25:25, `lanes/b1.md5`, 951 files — the build of 14:58:41,
  REVISION 3; `logs/run.out`, `logs/rout/`): the whole battery on the frozen tree, nothing loaded beside it, 15:25:33 to 16:48:47,
  exit 0. **Every line of the prediction held**: `check_kv` 30 / 0; `check_parse` 281; `check_ku` 88; `check_iu` 185 / 0;
  **`check_de` 837 checks / 0 failures / 0 notices, 204 of 204 recorded targets swept, 0 off their recorded line**; the two carried
  reds word for word recon 1's and KU's run of record (`check_cm_live` 13 / 5; `check_gj` 70 / 1, *the card says +170 gold and
  the purse moved 190*); the seeded roads at recon 1's counts (`check_gp` 441, `check_go` 369, `check_gf` 104, `check_gv` 1,072,
  `check_fh` 168, `check_jq` 67, `check_ct_map` 83); the unseeded in their bands (`test_batch_an` 6,018, `test_batch_bk` 130,
  `check_hk` 170); the gates that open the hero draft screen green (`check_gv`, `check_he` 258, `check_hl` 170, `check_map_screen`
  complete; `check_gj` but its carried red); the harness 22 / 382 / 8; no `SCRIPT ERROR` or `Parse Error` in its 205 logs.
- **The read-back** (`logs/readback.txt`, 16:48:58, `tools/readback_kv.sh` — the open's command, never re-typed): the frozen tree
  951 files, 951 now, 0 differing; the player's 90 files by md5, 0 differing; user-data folders 623 → 623; the boot unchanged.
- **The listing** (`tools/listing_kv.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen
  tree with this report in): the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`: KU's sixteen
  and `check_kv`, on a clone of the run of record's tree with this report in, byte for byte as it lands — every one green at its
  run-of-record count: `check_jt` reads 206 reports, CW to KV, the newest ending on its closing block; `check_jr` §2's line-number
  ceilings held (the report carries none of its spellings, grepped before the launch).

## FOUND AT KV

- **NINE CARDS ARE REFUSED AT EVERY DRIVE**: Summon Companion, Execute, Death Ray, Aegis Reversal, Blessing of the Faithful,
  Transference, Requiem, Primal Surge and Unleash refuse every drive `check_kv` §2 makes; none names an ingredient at source.
- **`check_hu` §2b's CENSUS DRIVES 230 OF 233**: its owner map takes no `Classes.kit()` card — the hole KV closed in `check_kv`;
  the three basics lay no Burn or Chill today, so nothing it asserts moved (KV's fresh reader).
- **THE COLUMN GROWS**: a Chill card's figures gain two lines, a Burn or Cripple card's one (the draft column scrolls).
- **`CONJ_FEEDS` SPELLS EACH CARD `"Name":`** (`classes.gd`): every one has an earlier spelling today, so no gate's first find
  moved; a card named there later whose only other spelling sits below the table would move one (KV's positional reader).

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); FIVE OF KV's OWN READINGS, TAKEN

**None blocks anything** (`CLAUDE.md`'s *DO NOT ASK*): each reading below is built, recorded in `docs/state.md`'s KV's RULINGS
OWED with the same numbers, and the designer's to reverse. **No figure was chosen.**

1. **The draft label, built** (§1) — the designer's *Yes, label next*, answering KU's item 7.
2. **A rider feeds.** Immolate and Hoarfrost Armor lay their ingredient on whatever strikes their holder, Stalking Horse a
   Cripple on one striker in its six-step cycle, and by the reasoning of `CLAUDE.md`'s DH rule — a synergy not on the draft card
   is a coincidence, not a design (the rule's letter is a cross-spec coupling named in the card's text) — they carry the label.
   **The alternative**: only what a cast lays on an enemy (the plan's first reading, reversed on the blocks' reader's H1).
3. **The card's own condition only.** A grade, a guard, a board the card needs (a Burn for Firedraw to move, a held body for
   Rimebinding and Cryoclasm), an ingredient laid on a body that lacked it: yes. What a rune, a talent or an engine adds (Ember
   Leap makes every Burn consumer lay a Burn): no. Downwind, which only makes another card's landing land twice: no. Killing
   Frost, which only deepens a Chill already standing: no — though a stack on a Chill a Rupture freed, beside a standing Cripple,
   can complete a Seize (KU's reading 5). **The alternatives**: label what a hero's kit makes a card do — a label that changes
   with the hero, on a screen that shows the card before the hero holds it; and label Killing Frost for the Seize it can complete.
4. **The recipe, in the block's form**: *Conjunction: Rupture (Burn + Chilled)* — the result and both halves, one line a
   conjunction, the same on every card that feeds it. **The alternative**: *Joins Burn into Rupture*, the plan's first wording,
   which the blocks' reader found misreadable (M7), proposing *Burn + Chilled = Rupture* or *Rupture: Burn + Chilled*; or the card's half marked — *Rupture (**Burn** + Chilled)* or *Feeds Rupture
   (Burn + Chilled)* — which the new text's reader offered (L14): beside a column of figures the line can read as the card making
   a Rupture alone, and on Detonation, Pyre Wake and Firedraw, whose main effect eats a Burn, it invites the opposite play.
5. **At the foot of the figures, above the tell, and not in the battle tooltip** (`battle._ability_tooltip`, where a conjunction
   forms, shows none: the label is the draft's). **The alternatives**: above the description, where EK's tag line sits — the line a
   player reads first; and the line in the battle tooltip too.
6. **A consumer is not labelled for eating.** Wildfire shortens a Burn and Funeral Pyre ends one, and neither lays one; Detonation (on a Perfect),
   Cinderfall, Firedraw and Pyre Wake, which also lay one, are labelled for the laying. **The alternative**: a second kind of line, for what a card consumes.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KV added `check_kv`; nothing it runs has passed ten batches. **What found KV's findings, by step**: the premises at source found the computed block one builder for the draft card and the hover, the gated tell its end, a runtime
`load` able to read `battle.gd`'s tables at a harness's first line, and no field saying for most cards what they lay; the census
on an unedited HEAD lane found a Break's hitstop putting the time scale back to one; the blocks' reader found Stalking Horse a
rider and not random, five cards that lay an ingredient only on a primed board, a table that would have retyped eight fields, a
placement check with no live case, and texts and a comment that list the block; `check_kv`'s own standalone run found its gated arm reading one line of a two-line tell; the first
pre-run and recon 1 found nothing beyond the routing's owed close list; the controls found every arm biting; the literal sweep
found five literals gone, none from a file its holder reads; the new text's reader found the census driving 230 of 233, Downwind's
exclusion catching three labelled cards, Stalking Horse's one striker in six, a pointer the wrong way and Killing Frost outside the
rule's words; the close-read found a heading keeping an archived id, the rules census owed KV's row and KU's tally, and two
closed items to archive; the positional readers found the stamp one character short of fourteen suites' window; the fresh reader
found the report's *every gate* resting on a partial pre-run, a predicted count quoted as read, the sweep's tree misnamed, the
Killing Frost rule half-carried and `check_hu`'s census with KV's own hole; the run of record and the listing found nothing — each read what its prediction said it would; the read-back found nothing.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KV ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): a new surface, a new gate, every step (§4), the blocks' reader before the first lane edit.
2. **What was decided, and what is out of scope** — the draft label, the designer's *Yes, label next*. **Out of scope at KV**: every
   figure; a label for what a card consumes; the conjunctions still designed. **Still open, the designer's**: KJ's RULINGS OWED
   items 1–8; the readings KK to KV; KI's item 1; the two look-list rows left NOT YET (FOUND AT KF). **Parked by the deferral**:
   KQ's three questions, KP's two, the Edict's wait, and the balance items KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_KV.md`); HS §3e; `CLAUDE.md`'s conjunction block
   and its DH rule; CK §1's computed block; every fact about the code as a file and a function (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of KV's own stands open; its five readings are taken and stay the
   designer's to confirm (NEEDS A RULING). **The next conjunction is the designer's.**
5. **Not to get wrong**: **a card that lays an ingredient where none stands is named in `conj_feeds`** — its field, or `CONJ_FEEDS`
   for what no field says, never both — or `check_kv` §2 reds on it, and §1 on a repeat; its census drives every card of the corpus; **the label reads `battle.gd` through `_figure_consts`**, never a `preload`; **the tell
   stays the block's end**; and **`docs/state.md` stands 3.54 KiB under its 520 KiB** — the next batch archives what is
   closed before it writes.
