# Batch LG — The Card-Text Fixes

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: the designer asked *"id like you to look at all the runes, and abiltiies;
ensuring the text reads correctly, they are make sense for the class, and have synergy between themselves and allow for
multiple different builds"*. A kit review answered it (save-backups/LG-review/REPORT.md, outside the repository): every card
and rune read against the code, its §7 a list of card-text fixes that need no design decision, its §8 seven decisions that do.
Asked *"Start the card-text fix batch?"*, the designer answered **"Yes, start it"** (`RECORD_LG.md` in LG's work folder,
verbatim). **No question was put back**: `CLAUDE.md`'s *DO NOT ASK*, and balance parked by the designer's word (1 December,
after KQ). LG reads the answer as the review's §7, card text and the code that prints it, and nothing else. LG declares
**Lane B**: content that rules already in the tree govern (`docs/text-standard.html`), plus one guard in the hover's code.

**THE VERDICT: DONE — 218 CARD TEXTS ON 206 CARDS REWRITTEN: EVERY CLAIM THE REVIEW AND LE NAMED AS WORDING NOW SAYS WHAT
THE CODE DOES, ONE WORD FOR EACH IDEA, WITH NO PRONOUN FOR A HERO AND NO REASON ON A CARD; MANA SHIELD's CARD AND STATUS ICON NO LONGER
PROMISE THAT DAMAGE BECOMES MANA INSTEAD OF HEALTH; BERSERK COUNTS WEAPON HITS; AND THE CARD HOVER NO LONGER ADDS RESONANCE,
SURGE OR EMPOWER TO A CARD WHOSE BLOW NEVER PAYS THEM. WHEELING CUT STILL CLAIMS DAMAGE IT NEVER DEALS (LE's HIGH, NOT A
WORDING FIX), AND THE EDGES IN FOUND AT LG STAND. THE RUN OF RECORD HELD EVERY LINE: `check_de` 873 / 0 OVER 213 TARGETS.**
- **The card texts** (§1): the review's four replies and LE §4's wording rows, drafted one class at a time against the code
  and checked line by line by a script (figures and tokens unchanged, 44 characters a line, no pronoun, no retired word).
- **Mana Shield, Berserk and the hover** (§2): each old line was false. The hover's fix is code, proven by a new section of
  `check_hz` and a control with two arms.
- **The gates** (§3): 73 pins in eighteen gates moved to the new words, each to the claim it held, but five that now hold
  less (§3); `check_hz` grows §4.
- **What it does not do**: no figure moved, no rune or engine text, no card renamed, none of the review's design decisions
  D1–D7 taken (§5). One standing ruling is overturned in part, HN's *stay as authored* (§1; NEEDS A RULING 3).

## IN PLAIN WORDS

- **What changed for a player.** The words on the ability cards. Where a card said something the game does not do, it now
  says what the game does. Where cards said the same thing three ways (*BD*, *Break* and *pressure*, meaning the damage
  that fills an enemy's Break bar, save Rallying Shout's *Pressure*, the heroes' own meter, now *Break meter*), they now say it one way (*Break damage*). Cards say *the Warrior* or *the target*
  instead of *you*, *he* or *them*, and they no longer explain why a card exists.
- **Mana Shield.** The card said damage turns into Mana *instead of* hurting the Mage. It never did: the Mage takes the whole
  hit, then gets Mana back equal to half the health that hit took (a poison or burn tick pays nothing). The card and the
  status icon now say that.
- **Berserk.** The card counted *STRIKES*; the game counts weapon hits. The card now says hits. (Four Warrior cards with a
  rule of their own, such as Gut Rip, never use up or double a hit; that was true before too, and is the designer's call.)
- **The hover.** When you hover a card in a fight, it shows a damage range. For a few cards that run a rule of their own
  (Cinderfall, for one), the range included three damage bonuses — the Mage's Resonance and the Surge and Empower statuses —
  that those cards never get. Now the range leaves those three out. It is still the card's listed share of Attack, so a card
  that works out its own damage can deal other than the range, as before: Gut Rip's grows with the Bleed it consumes,
  Cinderfall doubles its hit on a Burning enemy, and Wheeling Cut deals none (§5).
- **What did not change.** No number, no rune text, no card name, and nothing about how any card plays.

## THE RECORD's FACTS, CHECKED AT SOURCE

Each fact a fix rests on was read in the code before the fix was written (the decision record's §3, and each class's notes in
LG's work folder):
- **Mana Shield**: `unit.gd`'s `take_hit` lands the blow whole, then `var converted := maxi(int(amount * 0.5), 1)` on the
  health damage (after barrier, Vow, Covenant and Siphon) and adds it as Mana. Nothing is taken off the hit.
- **Berserk**: `battle.gd`'s strike loop spends a banked hit on every weapon hit of any card that reaches it; the status icon's
  own words already say *hits*. A card with a `special` never reaches it (Precision Strike, Feint, Shield Slam, Gut Rip),
  as at HEAD (FOUND AT LG).
- **The hover**: `_damage_line` multiplied Resonance, Surge and Empower with no `special` guard; `_resolve` sends a card with a
  `special` to `_resolve_special` and runs the strike loop only in its `else:` branch, the one place a card's blow reads those
  three (a companion's own strike reads Surge and Empower too, through the Shared Hide rune's `_shared_hide_mult`; a companion
  has no hover card). Boil Over has no `special`. `check_hz` computes its bands through `_damage_line` itself.
- **The three LE rows taken as wording** (Rimebinding, Cryoclasm, Glacial Prison): `_hold_limit` starts at 1, so a second
  hold frees the first; Cryoclasm thaws the old hold before `_hold_freeze`, whose boss immunity refuses the new one on an
  unbroken boss; without a living Cryomancer `_freeze_holds` is false and the freeze is ordinary ice.

## §1 — THE CARD TEXTS

**218 texts on 206 cards** (204 descriptions, 14 Perfect lines) in `scripts/classes.gd`, each replaced on its own line:
Warrior 53 texts on 49 cards, Mage 51 on 50, Cleric 53 on 49, Hunter 61 on 58. Four drafters wrote one class each from the
review's replies (section A) and LE §4, with a brief that set the words (`report/briefs/` in LG's work folder); each row
names the finding it fixes and the code line it was read at (`edits/<class>_notes.md`). LG then read every draft and wrote
19 mends (`edits/mends_lg.py`, each with its reason: 18 over a draft's row, 1 a row no drafter wrote). A script checked every row against HEAD's text: every token
and every digit kept, no authored line over 44 characters (a figure token counted as 3 characters, a value token at its
rendered words), no *you*, *he*, *his*, *her*
or *them*, and none of *max health*, *party* or *beast* — 218 rows, 0 failing; four planted faults each failed.

**One word for each idea**: *Break damage* (not *BD*, *Break* or *pressure*), *maximum health*, *% of Attack*, *Bleed
buildup*, *stance*, *affliction*, *Loyalty*, *held*, and the status **Mocked** on every card that taunts (Mocking Blow and
its Perfect, Eye of the Storm, Vendetta, Bestial Wrath and Summon Ursus). Keywords take their capital (Parry, Block, Freeze,
Bleed); Arcane Echo sets *an echo*, not *a resonance*, the Mage's resource being Resonance.

**Who is meant, by name**: *the Warrior*, *the Mage*, *the Cleric*, *the Hunter*, *the target*, *the companion*, never a
pronoun. Openers that carried a pronoun were rewritten in place (*Let it take you* → *Let it take the Warrior*).

**Reasons and advice cut**, as the review's lists name them: Magic Missiles' *Cheap, certain, and it never needs anything to
be true first*, Hunter's Mark's *the point is that every ally strikes the same thing*, Charge, Cleave, Warcry, Blood Price,
Gut Rip and the others in each reply. **Kept where the clause is an outcome, not a reason**: Trophy Shot's *If it does not
kill, it is just a shot* (`test_batch_bv` pins it as the clause a player would otherwise guess wrong) and Vespers' *No
crossing, no Mercy* (a blow absorbed above the window is no fall, so it pays no Mercy).

**The claims that changed**, the ones the review and LE named (about forty other rows change a smaller claim: the documents'
reader counted 58 rows whose claim changed, and the table holds 17 cards. Among the forty are Fortified Spirit's, Winter's
Toll's, Sacred Resolve's, Harvest's, Wildfire's *per turn taken*, Mirror Image's *hits*, Mass Hysteria's *every enemy* and
Snare Line's *Deadfall*, each read at its code line by its drafter and again by LG's new text's reader, all true; the rest
change words, not claims):

| Card | Was | Now | Read at |
|---|---|---|---|
| Mana Shield | damage converts into Mana | the Mage regains Mana equal to 50% of the health damage of each hit the Mage takes | `unit.gd` `take_hit` |
| Berserk | the next 4 STRIKES | the next 4 weapon hits each land twice, and the banked hits wait until spent | the strike loop |
| Powershot | every point of the Break bar already FULL | every percent of the target's Break bar filled | the meter's fraction × 100 |
| Pommel Strike | resists *unless the strike is PERFECT* | the Perfect line alone says it | its `perfect_text` |
| Retaliation | every attacker is answered | every attacker *whose blow lands* | the Block branch's `continue` |
| Rallying Shout | 30 Pressure | every ally's Break meter falls by 30 | its handler |
| Discipline | by 4% | adds 4 points to that stance's upside, up to 15 | its handler and the stance reads |
| Hold the Line | no one can die | no ally can die | `_hero_side()` |
| Gut Rip | for every 10 points | for every 10 Bleed buildup consumed | its handler |
| Battle Trance | (silent) | a Stunned or Frozen turn heals nothing | both `continue`s before the tick |
| Rimebinding | (silent) | a freeze past the limit frees the oldest hold | `_hold_limit` |
| Cryoclasm | (silent) | a boss that is not Broken refuses the ice, and the hold is lost | `_hold_freeze` |
| Glacial Prison | joins the Glacial Hold | HELD while a Cryomancer stands | `_freeze_holds` |
| Cold Iron | *Strike the prisoner:*, an opener that reads as a target rule | the opener cut; the rest as at HEAD | its handler |
| Called Volley | his Focus and his mark | the Hunter's Focus and mark (a draft's cut of *mark* refused) | `_focus_safe` |
| Greater Heal (Perfect) | *Also recovers*, no owner | Heals the Cleric | `attacker.heal_amount(hh_self)` |
| Shadowrend (Perfect) | the figure alone | *Heals* and the figure; no owner, which does not fit `check_dv` §5's 44 | the `self_heal` arm |

**Three cards lose the word *engine*** (FOUND AT HL, ruled *stay as authored* at HN): Chastise, Downwind and Shrapnel
Charge each carried it inside a reason, and the review's list cuts reasons, so the word went with them. That overturns HN's
ruling in part, and LG's RULINGS OWED item 3 gives the three sentences back as the way to reverse it.

**The widths** (`check_cl_width`, a report): description lines over 44 characters, 4 at HEAD and 0 now; Perfect lines over 44
when rendered, 44 at HEAD and 44 now; over before their parenthetical, 36 at HEAD and 40 now: Greater Heal's *Heals the
Cleric*, counted once for each of the four class bases it is rendered against, was over at HEAD only once its value printed.
The two measures differ: `check_cl_width` renders a Perfect line with its *Perfect:* label and its tokens resolved, while LG's
checker measures the authored line, so a Perfect line can pass the one and print over 44 in the other (Spirit Bond's prints at
51, the widest). **Two Perfect lines are held to the 44 by a gate**, Shadowrend's and Smite's (`check_dv` §5, DW §3's
repair): LG's *Heals the Cleric* rendered Shadowrend's at 50, the fifth subset went red, and Shadowrend's line says *Heals*
and its figure, with no owner (§5). The rest are not held (`docs/text-standard.html` §4.8: the draft card's block
autowraps and the battle tooltip grows to fit), so their count is recorded, not owed.

## §2 — MANA SHIELD, BERSERK AND THE HOVER

- **Mana Shield's status icon** (`battle.gd`'s `STATUS_INFO`) said *50% of damage taken converts into Mana*; it now says
  *Regains Mana equal to 50% of the health damage of each hit taken*, the card's words; a Burn, Poison or Bleed
  tick, a reflect, a Unity share and recoil pay none (`take_tick_damage`).
- **Berserk** is a card text only (§1); `check_iq` §2f's pin and `docs/master.html`'s row moved with it (*4 weapon hits*,
  *the hits are charges*).
- **The hover**: `_damage_line` multiplies Resonance, Surge and Empower only when the card has no `special`. A comment above
  the guard names why and when it goes: the day a shared door pays the three on the special path (the review's D2, the
  designer's) the guard is removed with it.
- **`check_hz` §4** makes two probe cards with the same figures, differing only in `special`, on an Arcanist; bare they print
  one band; with Resonance 3, then Surge and Empower, the plain card's band moves and the special card's does not. Its row in
  `baselines.json` moves from 106 to 112 checks.
- **The control, two arms** (`logs/PREDICT_ctl1.md` in LG's work folder, written before the launch): HEAD's code with LG's
  `check_hz` — 112 checks, 2 failures, both §4's *leaves the special card's band alone*; LG's build with the guard forced
  open (`if true:`) — the same 2 failures with the same texts; LG's build — 112 / 0.

## §3 — THE GATES RE-PINNED, AND ONE GROWN

Every pin that held an old word was pointed at the new words; no `ok()` message changed. **73 pins in eighteen gates**:
`check_ij` 38 rows (§2e's repaired-clause rows and §3's pins: Ordination's, Suffering's and Choking Smoke's §2e rows now
hold an empty *present*, the clause they held being cut), `check_it` 11 (§2's figure rows: Cinderfall's *doubled* in WORD_VALUE
is read as its figure), `check_iq` 5 (§2f: Berserk's *4 weapon hits*, Mirror Image's *four hits of single-target*, Discipline's
two, Ghostpack's *the Hunter's Attack*), `check_dk` 2 (War Stomp's *Break damage* and Rallying Shout's *of resource*),
`check_dl` 2, `check_dm` 2, `test_batch_bx` 2 and `test_batch_bj` 1 (Rallying Shout's, Hold the Line's and the companion
strike's new words), `check_ho` 1 (Elevation's whole text), `check_ir` 1 (§1c), `check_iu` 1 (§3: Berserk's figure beside
*weapon hits*), `test_batch_ar` 1 (Wildfire), `test_batch_aw` 1 (Bulwark's *each hero*), `test_batch_bs` 1 (Ember Debt),
`test_batch_bv` 1 (Bloodbond's *can kill the Hunter*), and three the sixth and seventh subsets found: `check_ka` 1 (§2:
Unburden's *takes* and its figure, a needle read after the token renders, across the line break), `check_dw` 1 (§3:
Shadowrend's whole Perfect line, now *Heals* and its figure) and `check_jz` 1 (§2: Kill Command's Aper line, now *one
ordinary charge*). **Five hold less than they did**: the three `check_ij` §2e rows above, which now hold only their *absent*; `check_ir` §1c asked for *every ally
strikes the same thing* and *EVERY ALLY*, the first a reason the review cut, and asks now for *EVERY ALLY deals*;
`test_batch_ar` held *WIDE*, Wildfire's cut reason, and holds now *Every Burning enemy loses a turn of Burn*. **Four `ok()`
messages now read against their card**, kept by the rule that a re-pin never rewrites one: `test_batch_ar`'s *the wide release
valve*, `test_batch_bv`'s *the half he takes can kill him* (stale at HEAD too: the card said a quarter), and `check_dl`'s and
`test_batch_bx`'s Rallying Shout messages, which still name its *Pressure clause* (the card now says *Break meter*). The pin manifest
is rebuilt with each build (2,600 pins).

## §4 — THE DOCUMENTS

- `docs/changelog.html`: LG's entry, newest first. `docs/design-notes.md`: why the words and not the cards, why no rune text
  and why no figure moved. `docs/master.html`: its stamp, Berserk's row, and 22
  sentences that restated a card claim §1 changed (below).
- `data/glossary.json`: one sentence, the Glacial Hold entry's Cryoclasm (an unbroken boss refuses the ice, and the hold is
  lost).
- **The documents read for what the new text makes false** (Lane B's floor): a reader swept `docs/master.html` and
  `data/glossary.json`, the two it was briefed on, for every claim §1 and §2 changed (`report/doc_facts_reader.md` in LG's
  work folder). It checked the 58 rows whose claim changed and named 26 sentences each with its replacement; LG read the
  code each one cites and took 23 (`edits/doc_mends_lg.json`): Discipline's points, Battle Trance's lost turn, Read the Tell's
  damage alone, Winter's Toll's every hold, Kindled Mind's and Arcane Explosion's *an Arcanist*, Mirror Image's hits,
  Firedraw's *Pulls*, Cryoclasm's boss (twice), the hold that a Glass Prison cell does not keep, Rite of Return's maximum
  health, Undying Vigil's share, Reliquary's heroes (twice), Divine Plea's Perfect owner, Renewal's *maximum*, Mass Hysteria's
  every enemy, Snare Line's Deadfall, Ghostpack's Attack, Preparation's cast, Spirit Bond's *each* and Primal Surge's turn a
  stack. **Not taken**: Berserk's row (mended in LG's own words), and the Surge and Retaliation rows of the status list, which
  copy status icons LG does not move (FOUND AT LG). LG then grepped the rest of `docs/` for the claims table's old
  phrases and found none stated as the game's present behaviour.
- `docs/state.md`: LG's RULINGS OWED; the four items LG's texts closed (FOUND AT GS's Pommel Strike, FOUND AT IT's Powershot,
  FOUND AT HL's *engine*, FOUND AT GQ's Magic Missiles), each archived word for word to `DoD-archive/state-archive.md` with what
  closed it; the WHERE.

## §5 — WHAT WAS LEFT, AND WHERE IT STANDS

- **Every rune and engine text** — the designer's (`CLAUDE.md`'s rune rule; the review's D7). The review lists each wrong one
  and what the code does.
- **The review's design decisions D1–D6, and every rename** (D5).
- **Wording that waits on a figure**: Precision Strike's and Feint's Break damage on the Aggressive strike, Eye of the Storm's
  cut (4 turns) beside its Mocked (3), Hack and Slash's three hits building 75 against a bleedout at 100, Formless under Naked
  Blade, Tripwire's 75% and Stalking Horse's 40%, Bestial Wrath's taunt length, Mass Hysteria's cooldown, and Fortified Spirit's
  Perfect, which opens at a bare 40. Each needs a constant on the card first.
- **Wording that waits on the token resolver**: Heal's and Fortified Spirit's Perfect lines cannot name whose health they mean
  until `Classes.resolve_values` has an owner word (it knows only `|target` and `|ally`; the Cleric drafter's notes). Renewal's
  Perfect says *the Cleric's maximum*, *health* cut to keep its line inside LG's checker's 44. Shadowrend's says *Heals* and
  its figure with no owner: *Heals the Cleric* renders at 50 against the 44 `check_dv` §5 holds it to.
- **Not a wording fix**: Wheeling Cut still says *EVERY enemy takes 20% of Attack* (LE §2's HIGH: it deals none), and LE's
  other HIGH findings (LF's RULINGS OWED, item 6).
- **Other surfaces that keep an old word without being false**: the status icons, where a scan of `battle.gd`'s
  `STATUS_INFO` for a pronoun (the checker's list but *hers*), *max health*, *BD*, *pressure* or *bloodloss* finds 56 of its 183 rows (57 with *hers*, Divine Presence's *every SECOND turn of hers*; Battle Shout's *blood
  buildup* and Retaliation's *basic strike* besides; the scan reads each row's text, skipping its name and tag); chips
  outside it (Crushing Blows' *bloodloss*); Rallying Shout's pop-up; and `docs/master.html`'s status-list rows that copy the
  icons (FOUND AT LG). Each is a surface the review did not list; the text standard's one-word rule reaches them, and a batch
  that takes the status icons starts from a scan of its own, not from these names.
- **Kill Command's Canis and Aguila lines** keep *% of Attack* with no owner, where Ursus's line says *the Hunter's Attack*;
  whose Attack each arm reads is left for the batch that names it at source.

## §6 — THE STATE AND ITS ROOM

`docs/state.md` opened at 522,062 B and closes at 525,385 B, **6.93 KiB under its 520 KiB**: LG wrote its RULINGS
OWED, LF's row, its WHERE lines, and archived the four items its texts closed (1,352 B). `CLAUDE.md` is unchanged at
541,934 B, 50.77 KiB under its 580 KiB. LG wrote no standing rule.

## §7 — THE READERS

The drafters and three readers, each briefed from a file in LG's work folder (`report/briefs/`), each reply saved there by its reader:
- **The drafters** (four, one a class): wrote the rows and their notes; each ran the checker and a control of four planted
  faults. Two of them found the checker blind to a pronoun right after a written line break; LG fixed the checker and re-ran
  every row.
- **The documents' reader** (`report/doc_facts_reader.md`): the 58 rows whose claim changed, against `docs/master.html` and
  `data/glossary.json` — 26 sentences with replacements (23 taken, §4), three card claims at an edge and two LOW (FOUND AT LG).
  It also showed Mana Shield's *health damage taken* too broad: the card now says *each hit* (§2).
- **The new text's reader** (`report/new_text_reader.md`): every changed row against the code, and LG's own prose — 1 HIGH
  (Berserk's four special cards, as at HEAD: FOUND AT LG and ruling 2), 7 MEDIUM, 9 LOW. Folded: the hover's example, the
  claims table's scope, the widths' cause, the guard's comment on an enemy's wind-up, Spirit Bond's last hero pronoun,
  Rimebinding's *Freeze*, Vespers' outcome restored, two report citations.
- **The fresh reader** (`report/fresh_reader.md`): this report and the state's new text, cold — 5 HIGH, 12 MEDIUM, 9 LOW,
  against the report as it stood at 21:30 (it ran beside the folds of the new text's reader rather than after them, a
  departure from LG's order). Each was tested at source, and all 26 are folded: the hover's plain-words claim narrowed; the
  gates' count (§3), with the pins that hold less and the `ok()` messages that read against their card;
  Heal's and Fortified Spirit's Perfect owner moved to the resolver; the composed needle restated; each ruling given its way
  back; the status icons counted, not listed; the verdict narrowed; the game-files line; a companion's Shared Hide reads (in the
  guard's comment too, with its *above it*); about forty; Rite of Return's *Holy* restored on the card; the widths; the
  changelog's Mana Shield; and the LOWs' wording.

## §8 — VERIFICATION

**Lane B's floor** (`docs/instrument-rules.md`, *LANE B, CONTENT*), and beyond it, for the hover's one guard of code, the
premises at source, a literal sweep before the first subset's prediction, a control with two arms, the new text's reader and a fresh
reader; every step with its time (`PROGRESS.md` in LG's work folder and the files' own times, Pacific). The subsets, the
sweeps and the readers ran beside one another and more than once: they are dated, not ordered. **What ran out of its order or
missed its prediction, said first**:
- The fresh reader ran beside the new text's reader (launched 21:10, the new text's reader's reply 21:24:45), not after its
  folds; its findings were read again against the folded text before each was taken (§7).
- **Six of the eight subset predictions missed reds** (sub4's and sub8's held): sub1's GREEN missed `check_iu` §3's composed
  `"%d STRIKES"`; sub2's GREEN `check_de` went red (the subset's own: no battery manifest); sub3's missed `check_dk`, `check_ho`
  and `test_batch_ar`; sub5's GREEN missed `check_dv` §5 (Shadowrend's rendered Perfect at 50 against 44); sub6's named
  neither of its two (`check_ka`, `check_dw`); sub7's named none of its three (`check_ka`, `check_jz`, `test_batch_ax`). Each
  red but sub2's `check_de` was a pin or a width on LG's new words, none LG's code.
- **The sweeps listed two needles whose gates no subset ran until they went red**: `check_ka`'s *take 30%* LOST (b1d and
  b1j, from 21:11:02; red at sub6) and `test_batch_ax`'s *BOSS RESISTS* MOVED (b1c to b1j, from 20:46:40; red at sub7).
  PREDICT_sub5's *the sweep names no target outside this list* was false.
- The control's prediction (20:28:04) preceded every literal sweep; b1c, the sweep before sub1's prediction, read the build
  before sub1's, without its seven re-pinned gates; b1k_state finished (22:23:29) after PREDICT_sub7 (22:23:17).
- The first literal sweep on the 22:37 build was stopped when the tree moved (Kill Command's second mend) and run again on
  the 22:39:14 build.

- **The push check**: `origin/class-merge` at `9d593c1`, local HEAD, no tracked change, at 20:17:54 (`push_open.txt`);
  and again before the landing: `origin/class-merge` at `9d593c1`, local HEAD, no tracked change, at 00:03:56
  (`push_close.txt`), after the read-back.
- **The readings at the open** (20:17:54): the player's 90 files by md5; 625 user-data folders; the boot time. The player's
  folder is read only for those md5s and that count: nothing written or launched there.
- **The designer's words** (`RECORD_LG.md`, 20:19:03): *"Yes, start it"* with its question; the scope, REPORT §7 of the kit
  review: card text and the hover only.
- **The premises at source** (`PROGRESS.md`, before the first lane edit): Mana Shield's conversion in `take_hit`, the
  hover's `_damage_line` with no `special` guard, `_resolve`'s strike loop in the `else:` branch, a companion's
  `_shared_hide_mult`.
- **The drafts**: four drafters, one a class (briefs 20:21:23, `report/briefs/draft_<class>.run.md`); their tables in at
  20:32:47 (Mage), 20:33:10 (Hunter), 20:36:08 (Cleric) and 20:36:37 (Warrior), each CHECKED against HEAD's text by
  `tools/check_edits.py`. The checker's blind spot (a pronoun right after a written line break), found by two drafters, was
  fixed and proven by a planted fault before the rows were merged.
- **The control with two arms** (`logs/PREDICT_ctl1.md` first, 20:28:04; run 20:28:04–20:30:51): HEAD's game under LG's `check_hz`
  (*IA ctlB*) 112 / 2, and LG's game with the guard forced open (*IA probe 2*) 112 / 2, both FAILs naming the special card's
  band moving (54–66 → 58–72 under Resonance, → 88–108 under Surge and Empower), as predicted.
- **The documents replayed from HEAD**: every edit a script or table in `edits/` (`game_lg.py` from `cards_lg.json`, which
  `tools/merge_cards.py` makes from the four drafts and `mends_lg.py`; `gates_lg.py`, `docs_lg.py`, `doc_mends_lg.json`,
  `state_lg.py`, `fill_lg.py`, `where_lg.md`, `rulings_lg.md`; the folds `fold_fresh_lg.py`, `fold_sub6_lg.py`,
  `fold_sub8_lg.py`, each replay-safe), every anchor asserted once, the lane made fresh from the repository each time
  (`tools/build_lg.sh`, about 6 s): the interim b1 at 20:26, then 20:48:47, 20:58:04, 21:05:15, 21:12:15, 21:13:02, 21:27:59, 21:49:17,
  21:55:45, 22:16:31, 22:22:56, 22:37:23 and 22:39:14, the last the frozen tree.
- **The card checker** on the merged table after each merge: 218 rows (204 descriptions, 14 Perfect lines), 0 failing; 19
  mends at the close (18 over a draft's row, 1 a row no drafter wrote).
- **The pin manifest**: rebuilt with every build, 2,600 pins; `tools/needles_lg.py`, HEAD against the lane: CHECKED 2,292 of
  2,600 with a file on both sides, broken 0, at the builds of 21:12:15, 21:27:59, 21:49:17, 21:55:45, 22:16:31, 22:22:56 and 22:39:14.
- **The literal sweeps** (`tools/litsweep.py`, HEAD → the lane, each file's time): b1i (20:37:32, the interim lane, 8 files)
  LOST 2; b1c (20:46:40, 9 files, before sub1's prediction) MOVED 550, GAINED 62, LOST 49; b1d (21:11:02, 23 files) LOST 39,
  two reds named, `check_iq` §2f's Mirror Image and `check_ka`'s *take 30%* (not run until sub6); b1j (21:55:01, 27 files) LOST 38, one new row (`check_dk.gd`'s *5 BD*, which `check_iq` reads elsewhere) and no new red; b1k_state (22:23:29, the state
  alone) LOST 4; b1l (22:44:50, the 22:39:14 build, 30 files) 32,584 literals, MOVED 1,091, GAINED 169, LOST 37 — against
  b1j no new LOST, `check_ka`'s LOST row gone.
- **The subsets** (`tools/subset_lg.sh`, three clones of the lane — *IA probe 2*, *IA probe6*, *IA docsub* — each prediction
  in `logs/PREDICT_subN.md`, written before its launch; the times are the launches'): sub1 (20:49:19–20:58:23, 48 of its 68, the rest moved to sub2 when
  `check_gv` was stopped) red in `check_ir`, `check_iu` and `test_batch_bv`; sub2 (20:58:51–21:12:39, 69) in `test_batch_aw`,
  `test_batch_bs` and `check_de` (the subset's own: no battery manifest); sub3 (21:13:12–21:23:40, 103) in `check_dk`,
  `check_ho`, `check_iq` and `test_batch_ar`; sub4 (21:28:11–21:30:28, 16) green; sub5 (21:56:00–22:14:18, 75) in `check_dv`
  §5; sub6 (22:16:58–22:21:29, 43) in `check_ka` and `check_dw`; sub7 (22:23:25–22:34:08, 74) in `check_ka`, `check_jz` and
  `test_batch_ax`; **sub8 (22:45:21–22:48:39, 33) every line as predicted**. Every red but sub2's `check_de` (the subset's own) was a pin on LG's new words: re-pinned (§3) or the words mended (§1). Together the
  subsets ran every gate that reads a card's text, `check_gp` aside (it wants the machine alone; the run of record takes it).
- **The documents' reader** (launched 20:45:05, `report/briefs/doc_facts.run.md`; its reply 21:02:43, saved by it), **the new
  text's reader** (launched 21:03, `report/briefs/new_text.md`; its reply 21:24:45) and **the fresh reader** (launched 21:10,
  `report/briefs/fresh.md`; its reply 21:39:58): §7; each finding tested at source before it was taken.
- **The freeze**: the 22:39:14 build on `lanes/b1`, named *Dawn of Decay IA final* (its user folder holds all three
  player's-file names, listed by exact path), hashed at 22:49:03 (`tools/freeze_lg.sh`, absolute paths; `lanes/b1.md5`, 1,300
  files), sub8 finished, no Godot process running. The landing list (`tools/land_list_lg.txt`, 29 files) is the frozen tree's
  diff against HEAD, `project.godot` aside.
- **The run of record**: the frozen tree that lands (the 22:39:14 build on `lanes/b1`, named *Dawn of Decay IA final*, frozen at
  22:49:03); `logs/PREDICT_RUN.md` first, 22:49:16; launched 22:49:29, done 00:03:28 (74 minutes); `logs/run.out`,
  `logs/runout/`; the battery's own runner, no bound overridden, nothing else Godot beside it. **Every line held**: `check_de`
  873 / 0 with 0 notices, 213 of 213 recorded targets at their lines; `check_hz` 112, `check_gv` 1,072, `check_gp` 439 (its log
  23:24:20–23:27:41, about 201 s against its 480), `check_parse` 290, `check_iu` 186, `check_ij` 53, `check_it` 42, `check_iq`
  88, `check_ku` 88, `check_kv` 40, `check_ka` 22, `check_jz` 38 and `test_batch_ax` 223, each with 0 failures;
  `check_cl_width` 0 description lines over 44, 44 Perfect lines over when rendered and 40 as authored, the widest Spirit
  Bond's at 51; throws 0; no Parse Error or SCRIPT ERROR in any log.
- **The read-back**: `tools/readback_lg.sh`, 00:03:51–00:03:53 (`logs/readback.out`): the frozen tree at its 1,300 md5s, 0
  differing; the player's 90 files by md5, 0 differing; 625 user-data folders, as at the open; the boot time the same.
- **The closing check** (a fresh reader of this section, the run's lines and every line changed after the fresh reader;
  `report/briefs/close_check.md`, launched 00:04; its reply saved on arrival, `report/close_check.md`): **HIGH 1 / MEDIUM 3 /
  LOW 11**, each tested at source and taken — H1 six subset predictions missed a red, not three; M1 five pins hold less, not
  two; M2 the sweeps had listed `check_ka`'s and `test_batch_ax`'s needles before their subsets; M3 the sweep came before
  the first subset's prediction, not before every prediction; and eleven times, counts and words made exact.
- **The listing**: `tools/listing_lg.sh`, the 24 gates that list `docs/reports` or read the newest report, on a clone of the frozen tree
  with this report in, named *Dawn of Decay IA docsub* (its folder holds all three player's-file names, by exact path), each
  prediction first (`logs/lst1.pred`, `lst2.pred`): lst1 on the report before the closing check's folds (00:04:57–00:08:44) and
  lst2 on the folded copy (00:24:30–00:28:16), the same lines each — the 24 at their run-of-record counts, 0 failures, no
  Parse Error or SCRIPT ERROR; `check_jt` 217 reports listed, the newest LG.md, its closing block read.

## FOUND AT LG

Found while LG was built, none fixed here; none moves a gate's verdict today.
- **The literal sweep cannot see a figure that a gate composes.** `check_iu` §3 asked for `"%d STRIKES" % v` (at HEAD), so no file held
  its needle as a literal: the sweep of every literal four characters or longer named `check_iq`, whose pin spells *4
  STRIKES*, and not `check_iu`, and the first subset found it. A sweep that also expands a gate's `%d` formats against the constants they are fed would.
- **Perfect lines run over the 44** in 44 rendered lines (§1). Not owed (the tooltip grows), recorded so a batch that does
  hold them knows the count.
- **Three card claims the documents' reader found, true for most and false at an edge** (each read at source):
  Blizzard's *It does NOT thaw a hold* is false for a cell of the Cryomancer's Glass Prison rune, which any damage frees
  (`unit.gd`'s `take_hit`, then `_on_glass_shatter`) — a rune's own exception, which the glossary's Glacial Hold entry states;
  Retaliation's *whose blow lands* also answers a blow parried to nothing or silenced by a Vow (only a miss or a Block skips
  it); Cryoclasm aimed at an enemy already Frozen (two holds or more) loses the moved hold too.
- **Rite of Return fires only beside a Holy Cleric.** Its toll and its save come from `_mercy_holder()`, the hero whose meter
  is Mercy; with none, `_on_rite_return` returns false and the hero falls. The card is not in `ENGINE_READ`, so a Devout or
  an Occultist can draft it and never see it work; its one sign is the card's *Holy*, which LG's draft cut and LG put back
  (*the Holy Cleric loses*, as `docs/master.html` says; the fresh reader). Gating or rewiring it is the designer's.
- **Three status icons, and the status list's rows that copy them, say more than the code pays**: Surge's *+20% attack* and
  Empower's *+25% damage dealt* are read in the strike loop and nowhere on the special path (a companion's own strike reads
  them too, under the Shared Hide rune), as the hover now shows; Retaliation's *Counters attackers
  with a basic strike* skips a miss and a Block. A batch that takes the status icons takes these with them.
- **The glossary's *hits, not casts* entry** says a missed or Blocked strike spends no charge; Berserk's come off before the
  loop's per-strike miss and Block rolls, so a multi-hit's missed strike and any Blocked strike spend one. A single-target,
  single-hit card rolls its miss before the loop and keeps the charge, as the glossary says.
- **Berserk's banked hits skip four Warrior cards.** Precision Strike, Feint, Shield Slam and Gut Rip resolve through
  `_resolve_special` and call `take_hit` themselves, so they neither spend nor double a hit; HEAD's *STRIKES* was as wrong. The
  review's D2 (a shared door, or the card saying *weapon hits only* by name) is the designer's (the new text's reader, F1).
- **An enemy's wind-up and Corpse Explosion reach the strike loop** as copies made without their `special`, so the hover's
  guard would hide a multiplier their blow is paid; no enemy holds Resonance, Surge or Empower today, so no band shown is wrong
  (the guard's comment says so).
- **`docs/text-standard.html` §4.8 says *perfect_text has never been held to this ceiling*; two lines are**, Shadowrend's and
  Smite's, by `check_dv` §5 since DW §3's repair. Not LG's to settle: the standard's sentence or the gate's two rows, the
  designer's.
- **Smaller edges, each true of the common case**: Mana Shield pays half of the whole blow even past the Mage's last health
  (overkill) or on a death that is refused; Rampage says *Bleed* where the one word is *Bleed buildup* (as Wildstrikes and Hack
  and Slash say *build N Bleed*); the Hunter's Instinct status icon still says *the companion*, one; *max Mana* stays on Mark of the Hunt, a card LG did
  not change, where Spirit Bond now says *maximum Mana*; and the vaulted Mana Shield, kept in a `classes.gd` comment for its
  return, still says *converts into Mana*.

## NEEDS A RULING — THE CARD-TEXT FIXES BUILT; HN's *STAY AS AUTHORED* OVERTURNED IN PART; WORDING CALLS THE DESIGNER's TO REVERSE

1. **THE CARD TEXTS (§1)**: built to the review's §7. **Else**: any row back to HEAD's words, one at a time, with the pins §3
   moved for that row (a gate holding the new words reds on a revert until its pin goes back too).
2. **MANA SHIELD, BERSERK AND THE HOVER (§2)**: each old line was false. **Else**: Berserk's *STRIKES* back; the hover's guard
   removed, which its comment says is due the day a shared door pays the three on the special path (the review's D2); or Mana
   Shield made to do what its old words said, a design change — the Arcanist's Conversion talent already takes damage off a
   hit and pays it as Mana (`unit.gd`'s `take_hit`). Berserk's hits still skip the four Warrior cards with a `special`, as at
   HEAD (FOUND AT LG): the review's D2, the designer's.
3. **HN's *STAY AS AUTHORED*, OVERTURNED IN PART (§1)**: *engine* left three cards with the reasons that carried it. **Else**:
   Chastise's *For the turns when nobody needs mending and the engine is not ready*, Downwind's *His engine, fed by every
   hero*, Shrapnel Charge's *Two statuses on two targets — the engine of the hunt*, back.
4. **WORDING CALLS**: *Mocked*, not *Taunt*; Hunter's Instinct's *Sharpen* (*Empower* is a status, *primed* is Ruin's word);
   Called Volley keeps *mark*; Retaliation's *whose blow lands*; *of resource* on Rally, Rallying Shout and War Stomp (a share
   of the maximum); Gut Rip's true *Everything that answers a bleedout answers this one*, cut as advice; Divine Presence's
   *breaks that watch*. **Else**, one at a time: HEAD's words where LG changed them (*Taunt*, *Empower*, Retaliation's *every
   attacker*, Gut Rip's sentence); for *of resource*, the share named another way (HEAD's *of their resource* carried a
   pronoun); and where LG kept HEAD's words, the cut it refused — Called Volley without *mark*, Divine Presence's *ends the
   watch*.
5. **NOT TAKEN**: the runes and engines, D1–D7, the renames, every figure, and the surfaces §5 lists.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None.** LG grows `check_hz` by one section and adds no gate. **What found LG's findings, by step**: the drafters' checker
(the pronoun after a written line break, which it could not see until LG fixed it, and the four planted faults); the subsets,
each finding pins the needle check had not reached (it read 0 broken each time): the first `check_ir`, `check_iu` and
`test_batch_bv`; the second `test_batch_aw` and `test_batch_bs`; the third `check_dk` (two), `check_ho`, `check_iq` (two) and
`test_batch_ar`, where the third's prediction had named none of `check_dk`, `check_ho` or `test_batch_ar`; the fifth
`check_dv` §5, a width no sweep reads (Shadowrend's Perfect at 50 against 44), which no earlier subset had run; the sixth
`check_ka` and `check_dw`, a needle read after its token renders and an equality on a whole field, both blind to the needle
check, and `check_dw` to the literal sweep (`check_ka`'s *take 30%* stood LOST in the sweeps b1d and b1j from
21:11:02, and no subset ran `check_ka` until the sixth); the seventh `check_jz` and `test_batch_ax` (Kill Command's Aper line, and Mass Hysteria's *BOSS
RESISTS* broken across two lines), and `check_ka` again, whose re-pin had missed the line break; and the run of record, nothing more: it held every line.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LG ran Lane B's floor (`docs/instrument-rules.md`) and,
   for its one guard of code, the premises at source, the literal sweep, a control with two arms and a reader of its new text:
   the run of record on the frozen tree held every line (`check_de` 873 / 0 over 213 targets, 22:49:29–00:03:28),
   and the read-back found the tree and the player's files unchanged.
2. **What was decided, and what is out of scope** — the card-text fixes, built on the designer's *Yes, start it* to the
   review's §7. **Out of scope at LG**: every rune and engine text, the review's D1–D7, the renames, every figure, and the
   surfaces §5 lists. **Still open, the designer's**: LG's items 1–5; LF's items 1–6; LD's items 1–5; KJ's RULINGS OWED items
   1–8; the readings KK to LG; KI's item 1; the look-list rows left NOT YET. **Parked by the deferral**: KQ's three questions,
   KP's two, GU's two prices and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LG.md`); the kit review's report (outside the
   repository); LE's report (`docs/reports/LE.md`); every fact about the code as a file and a function (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of LG's own stands open: each item is taken or named with its way
   back (NEEDS A RULING). **The next batch is the designer's**: the review's design decisions D1–D7 (rune text first, D7, is
   the designer's to write), LE's four rulings, or the next core system.
5. **The room** — the state closes 6.93 KiB under its 520 KiB (PROJECTED FOR LH, in the state's WHERE).
