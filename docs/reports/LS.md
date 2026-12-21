# Batch LS — The Lineage Ruling

Branch `feat/lineage-ruling`, cut from `origin/class-merge` at `ce8cc59`. Lane B (content): the verification is the one the
designer's brief set — the quick tier during the work, one full run in three lanes at the end.

## IN PLAIN WORDS

The designer's *Lineage ruling* (`design/draft-and-builds.md`, 20 Dec) is built:

- **Stats belong to the class.** Each class has one stat block (health, Constitution, armor, Attack, resistances), whatever
  cores the hero holds. The figures are placeholders: the middle value of the class's three old lineage blocks.
- **Block and parry belong to their core.** Heavy Plating carries the 10% base Block that was the Warden's; Seasoned Fighter
  carries the 12% parry that was the Swordmaster's. Any Warrior holding the core has it; drop the core and it goes.
- **The core rune keeps its passive and its opening abilities** (nothing about them moved).
- **The zone boss's pool is the class's**, no longer chosen by the core taken at class selection.
- **Heroes are named "Class · Core"** ("Warrior · Berserker"), or the class alone with no core, everywhere a hero is named.

## §1 — THE CLASS STAT BLOCKS (the figures chosen)

`Classes.CLASS_STATS`. Each figure is the middle of the three old lineage figures; a resistance a block did not name counted
as 0, school by school. Speed and the resource bar did not move (they were always the class's).

| Class | Health | Constitution | Armor | Attack | Resistances | The three it is the middle of |
|---|---|---|---|---|---|---|
| Warrior | **175** | **120** | **22%** | **100** | **none** | Berserker 175/110/15%/100; Warden 200/130/32%/75; Swordmaster 165/120/22%/100 |
| Mage | **135** | **85** | **8%** | **100** | **none** | Pyromancer 135/85/8%; Cryomancer 135/85/8%; Arcanist 155/90/6% (all Attack 100) |
| Cleric | **155** | **100** | **10%** | **50** | **Holy 15%, Shadow −10%** | Holy 150/100/10%/50; Devout 175/110/18%/50; Occultist 155/95/8%/100 |
| Hunter | **160** | **100** | **15%** | **100** | **Nature 20%** | Beastmaster 160/100/15%; Sharpshooter 140/90/10%; Survivalist 170/100/18% (all Attack 100) |

Resistances, school by school (the three, then the middle): Warrior shadow (10, 0, 0) → 0, nature (10, 0, 0) → 0, frost
(−15, 15, 0) → 0, fire (0, 15, 0) → 0, arcane (0, −20, 0) → 0. Mage fire (30, −20, 0) → 0, frost (−20, 30, 0) → 0, arcane
(0, 0, 20) → 0, shadow (0, 0, 10) → 0, physical (0, 0, −15) → 0. Cleric holy (20, 15, 0) → **15**, shadow (−15, −10, 25) →
**−10**, fire (0, 10, −20) → 0, nature (0, 0, 10) → 0. Hunter nature (20, 10, 25) → **20**, physical (5, −10, 0) → 0, shadow
(0, 0, 10) → 0, arcane (0, 0, −15) → 0.

Block and parry (`Classes.CORE_STATS`): Heavy Plating **10% base Block** (its 15% slice and climb unchanged on top);
Seasoned Fighter **12% parry** (in place of the 5% hero baseline). Both are the old Warden and Swordmaster figures, unchanged.

**What moved for whom.** A hero who took a spine or rule engine at class selection had the old class bases (Warrior 154 /
25% / Con 110, Mage 99 / 10% / 85, Cleric 121 / 15% / 100, Hunter 110 / 12% / 95, no resistances) and has the class block now.
Every lineage hero moved to his class's block (the Warden lost 25 health and 10 points of armor; the Arcanist lost 20 health
and gained 2 points of armor; and so on). The Occultist's Attack falls from 100 to 50 (two of the Cleric's three lineages
were Support at 50).

## §2 — THE CODE

- `scripts/classes.gd`: `CLASS_STATS` read into `_class_config`; `CORE_STATS` and `apply_core_stats(cfg, engines)`;
  `hero_title(class, engines, chosen)`, `class_core(member)` and `member_title(member)`; `boss_pool(class)`. `SPEC_INFO` carries no stat field now.
  `spec_attack` / `spec_resists` answer the class's figures for a spec id (two readers keep them). **Deleted**:
  `apply_spec_stats`, `apply_passive` (empty since Batch G). The Heavy Plating and Seasoned Fighter texts open with their
  figure, built from `CORE_STATS` (CL §1's rule: no typed number).
- `scripts/battle_scene.gd` (the spawn) and `Run.hero_live_config` (the sheet): the title into `unit_name`, then
  `apply_core_stats`; the lineage stat block and its `base_hp` re-read went.
- `Run.sync_spec_hp`: lifts a member below his class's health (a save from before LS), same amount to max and current.
- `Run.roll_spec_ability_offer` reads `Classes.boss_pool(key)` for any awakened hero; the debug grant (`Run.debug_grant_all`)
  grants the class's boss pool.
- Names: `Run.nameplate`, `battle._hero_label` / `_member_summary`, `Events._who`, the map cards and tooltips, the hero
  window, the sheet's title and switcher, the Peddler, the Blacksmith, the bargain screen, the item and potion pickers, and
  every map/run message that named a hero by class alone. Class-level text (the talent tree, class selection, rune class
  tags, an event's "needs a Berserker") names the class or the core on purpose and was left.

## §3 — THE SUITES AND GATES RE-POINTED

Suites encode decisions, so the ones that encoded the overturned ones were re-pointed to the ruling, not deleted:
`test_batch_ah` §3 (the boss offer is the class pool; nothing from another class), `test_batch_an` (the Warrior's pool holds
all three shelves; nothing from another class), `test_batch_au` §5 (the debug grant holds the class's boss pool and no other
class's), `test_run_harness` and `test_batch_bq` (class health), `check_ji` (the Break meters read the class Constitution).
The rest are listed in §5 with what the runs found.

## §4 — THE DOCUMENTS

`docs/design-rules.md` (the lineage paragraph; two new rules, *Stats belong to the class* and *"Class · Core"*; the enabler
rule; the boss-pool lines), `docs/master.html` (§4.3 parry, §5's class table, §6's lineage and Constitution paragraphs, the
twelve lineage stat lines, the boss award and debug grant, the sheet's title), `docs/changelog.html`, `docs/design-notes.md`,
`docs/state.md`.

## §5 — VERIFICATION

- **HEAD control**: the quick tier on `class-merge` (ce8cc59) in its own lane: `check_de` 363 / 0, clean.
- **Quick tier during the work** (three runs): the first went red where the overturned rules were encoded — `test_batch_ah`,
  `test_batch_an`, `test_batch_au`, `test_batch_bs`, `check_ho`, `check_hx` (dead names in backticks), `check_jp` (its readout
  quoted the old lines), `check_ku` (it found heroes by their old name). Each was re-pointed (§3); the subset re-run was green.
- **The first full run, three lanes**: `check_de` 910 / 21. Reds and what each was: `check_ea`, `check_eh`, `check_fh`,
  `check_ie` (they read the lineage boss pool; now `Classes.boss_pool`, and `check_ea` pins one class whose pool a draft can
  empty, measured); `check_hk`, `check_hr`, `check_hs`, `check_kx` (they found or quoted heroes by the old name); `check_ij`,
  `check_ii` (parry and a "Mage · Channel" premise); `check_iu` (state.md's last-batch line lacked its lane); `check_io` and
  `check_fe` (FOUND 7, 8); `check_kl` (FOUND 4, a code fix); `check_gq` (FOUND 5); `check_gp` (its seeded road re-rolled).
  Baseline rows moved for `check_gp`, `check_gq`, `check_fe` with HEAD's copy run on HEAD's tree beside each (452, 5038, 79);
  the changelog and each row's note say why. A subset re-run of every red on the repaired tree was green.
- **The final full run, three lanes, on the committed tree (ad12052)**: `check_de` 910 / 0, no notices; 223 targets, each
  once, as many logs as names. Clean.
- **After the PR opened, the designer's two changes** (the name follows the class-selection core; the dead note deleted):
  the quick tier on the edited tree read `check_de` 363 / 1 — `check_is` §2, which found the new saved key `class_core`
  unsorted; sorted (a core he does not hold is passed over), `check_is` re-run green. `check_ho` 180 → 185 (§1h); `check_gq`
  and `check_lo` unmoved, re-pointed to assert the note is gone. No full run: the designer asked for the quick tier.

## §6 — THE REBASE ONTO CLASS-MERGE (after fight modifiers, mini-games, the Ice-Locked Caravan, the Ash Market)

- Code merged without conflict; the documents kept both sides (LS's entries newest). The new screens name heroes through
  `Run.nameplate`, so the duel, the mini-games and the market say "Class · Core" with no change of their own.
- The rebased tree's first full 3-lane run read 926 / 12. Four of the six reds were the machine, not the tree: other
  sessions' batteries were running beside it, `check_iv`, `check_jg` and `check_jh` timed out and `check_iw` found a
  Godot it had not started in a lane; in a private lane alone they read 105, 211, 229 (96 s) and 121, all clean.
- Two were real. `check_jz` §2 counted three of GQ's accepted lines on the class-selection screen; LS's last commit
  deleted the Attack note at the designer's word, which was the third, so it counts two. `check_gj`'s road pressed an
  event's first button, and LS's re-rolled road now meets the Ash Market, whose first button is a bid nudge: the walk
  pressed it until the step cap. It takes the market's walk-away as `check_gp` already did; `check_fh`, `check_gv` and
  `check_hk` walk roads the same way and got the same line, though their roads do not meet the market today.
- `check_gp` rose 454 → 477 (its road re-rolled again); the row moved.

## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **Every hero's name** reads "Class · Core": map cards, hero sheet, hero window, battle plates and turn strip, the log, the
  victory card, the Peddler, the Blacksmith, bargains, events.
- **The hero sheet's stats**: the class block (§1); a Warrior holding Heavy Plating shows Block 10%, holding Seasoned Fighter
  Parry 12%.
- **Heavy Plating's and Seasoned Fighter's texts** (class selection, the core rune's tile and hover, the battle chip) now open
  with their figure.
- **A zone boss's ability offer** draws from all of the class's boss cards.

## FOUND AT LS

1. **The brief's stat list and the ruling's differ by one word**: the brief names Constitution, the ruling does not. Built with
   Constitution moved too (it was in every lineage block, and leaving it lineage-keyed would keep the lineage as a stat source).
2. **Two lineages' Attack was not their role's figure in every reading**: the Occultist (Pressure, a Damage role) attacked at 100
   on a Support class; the class's middle is 50, so he halves. A figure, laid before the designer below.
3. **The resistance median leaves two classes with none** (their lineages' resistances cancel). Laid before the designer below.
4. **A second copy of the starting health lived in `run_state.gd`** (`HERO_BASE`, the old 154 / 99 / 121 / 110): a new run
   opened every hero below the class's maximum, and the first fight lifted them. Found by `check_kl` in the full run; fixed —
   `new_run` reads `Classes.CLASS_STATS`, and `HERO_BASE` keeps only mana.
5. **The class-selection note can no longer show.** It named a dealt core that set a different Attack (*"Figures are for the
   Cleric with no core rune: … sets Attack to 100"*); no core sets Attack now. **Deleted on the designer's instruction**
   (20 Dec, after the PR opened): `spec_choice_screen.gd` draws the kit with no note; `check_gq` §3 and `check_lo` §2
   assert no note stands.
6. **The Mage's boss pool is the one a draft can empty**: 2 of its 8 cards no draft can take, against 3 awards (Warrior 6,
   Cleric 3, Hunter 15). The draft fallback answers that case, as it did for the short lineage pools before; `check_ea` pins
   the count at one class.
7. **Through and Through paid no refund on a killing blow** in `check_io` §4's fixture once the Warden's Attack rose to 100
   (both arms ended at the same Rage). The field is dormant in play (nothing writes it since FX); the gate's foe was deepened so
   the arm measures the refund again. Not fixed in the game: nothing reaches it.
8. **`check_fe` §2b had stopped reaching its fault**: the stranded third pick needs a pool smaller than three picks, which the
   Inquisitor's own shelf gave and the Cleric's eight do not. The arm now benches all but two of the class pool first.

## NEEDS A RULING — LS's OWN CALLS

1. **The boss pool read as the class's three shelves** (§2). "Zone-only, no longer shaped by the party's cores" was read as:
   the pool belongs to the zone-boss award and does not depend on the core. **Else**: a pool per zone, which is new content
   (no zone-keyed card lists exist). Cost of reversing: one function (`Classes.boss_pool`) and the three suites of §3.
2. **RULED (the designer, 20 Dec): the title's core is the one taken at class selection while it is held**, else the first
   held in slot order. Built: `Run.awaken` records `class_core`; `Classes.member_title` reads it (a save without it reads the
   lineage's core); `check_ho` §1h asserts all four cases. LS had first read it as the first core held.
3. **The two core texts' new opening clauses** are LS's words: *"the Warrior has a base 10% Block chance, and +15% more"* and
   *"the Warrior parries 12% of melee blows, and fights in one of two stances"*. Rune and engine text is the designer's.
4. **Every class figure is a placeholder** (the designer's own instruction): options when the designer tunes — (a) keep the
   middles; (b) take each class's highest health and lowest armor or the reverse; (c) give the Warrior and Mage a resistance
   pair back. Recommendation: (a) until play says otherwise.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

The sibling-lineage arms of `test_batch_ah` §3, `test_batch_an` and `test_batch_au` §5 are re-pointed, not retired: the
question each asked of a sibling lineage is asked of another class.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — Lane B, with the verification the designer's brief set (the quick tier during the work, one full
   run in three lanes at the end); no routing of record, no new gate.
2. **What was decided, and what is out of scope** — the lineage ruling of 20 Dec as built (§1–§2). **Out of scope at LS**: the
   rest of `design/draft-and-builds.md` (party picks, engine labels, earned cores, Burn and Break), every tuned figure, and
   moving the suites to `tests/` (once named LS).
3. **What this was written from** — the designer's brief in the session of 20 Dec and `design/draft-and-builds.md`'s *Lineage
   ruling*; `origin/class-merge` at `ce8cc59`.
4. **The open questions** — LS's NEEDS A RULING items 1, 3 and 4 (item 2 ruled and built on 20 Dec, with the class-selection
   note deleted the same day); the class figures to tune in play.
