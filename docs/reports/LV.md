# Batch LV — The First Eleven Designs on the Shared Mechanics

Branch `feat/content-batch-1`, cut from `class-merge` (`6208159`). The brief: build the eleven approved designs of
`design/content-designs.md` with the shared-mechanics machinery LU merged, at their starting values, record each in the tables, and
recount the eight × four table.

## IN PLAIN WORDS

- **Three new class-wide abilities** can be drafted: the Hunter's **Tar Pit**, the Cleric's **Brand of Judgment** and **Bloom**.
- **Five new class runes**: **Hunt by Firelight** (Hunter), **Overflowing Grace** and **Sanctified Ward** (Cleric), **Blood for
  Rage** and **Hold the Breach** (Warrior). **One new crest rune**: **Breaking Tide**.
- **One new status**, **Tarred**, and **one new conjunction**, **Pitchfire** (Tarred + Burn).
- **Every conjunction's chip now says what each ingredient is doing**, in that ingredient's own words, old and new alike.
- Every figure is the design's. Nothing was tuned.

## WHAT SHIPPED

| Piece | Built as | Where the rule is read |
|---|---|---|
| Tar Pit | 20 Mana, 3 cooldown, 1.0 initiative. The next enemy to act is Tarred 5 turns | `_special_tar_pit`, `_tar_pit_tick` |
| Tarred | a Burn laid on it lasts twice as long, whoever lays it; the Hunter's attack lays 1 turn of Burn, once an attack | `_apply_status`, `_tar_lights` |
| Hunt by Firelight | +15% crit chance against a Burning enemy | the strike loop's crit block |
| Brand of Judgment | 25 Mana, 3 cooldown, 1.5 initiative. 3 turns; 2 Ruin on each attack at a hero | `_special_judgment_brand`, `_brand_judges` |
| Bloom | 20 Mana, 3 cooldown, 2.0 initiative. What each Renewal had left and 50% more; 10% of the Cleric's maximum with none | `_special_bloom` |
| Overflowing Grace | a Renewal's overflow becomes a ward, to 20% of that hero's maximum, 3 turns | `_overflowing_grace` |
| Sanctified Ward | a ward an enemy's attack breaks is answered with 50% of its full value | `_sanctified_ward` |
| Blood for Rage | a Break of the Warrior's own hit pays 25 Rage | `_warrior_broke` |
| Hold the Breach | until his next turn, single-target attacks aimed at another hero land on him | `_resolve_target`, `_breach_holder` |
| Breaking Tide | an enemy is Broken: every hero's wait is cut 25% | `_breaking_tide`, `_tide_settle` |
| Pitchfire | the sixth row; its Burn ignores fire resistance, a weakness is still read | `CONJUNCTIONS`, `TICK_UNRESISTED`, `_dot_pass` |
| The chip's lines | `Burn: 12 fire damage at the start of each turn, 3 turns` | `BattleUnit.ingredient_words`, `_resync_composition` |

**Not as written, and why.** Two pieces needed something the design does not mention:

- **Brand of Judgment**: Ruin did nothing without an Occultist, because every rule of it asks who holds the Old Gods core. The
  design says any core can draft the brand and it is never dead, so the Cleric who casts it now answers for its Ruin (its damage,
  its draught and its blast at ten) while no Occultist stands. An Occultist standing answers first, as before.
- **Overflowing Grace**: a hero can hold one Barrier at a time, so its ward is that Barrier. It tops up whatever ward stands to
  the 20% cap. A larger ward from elsewhere takes nothing from it and is never lowered.

## THE TABLES

- **Cards** (`Classes.MECHANIC_CARDS`): Tar Pit builds Burn (through the Hunter's attacks); Brand of Judgment builds Retaliation;
  Bloom feeds Renewal.
- **Runes** (`Runes.MECHANIC_RUNES`): Hunt by Firelight builds Crit, feeds Burn; Overflowing Grace builds Ward, feeds Renewal;
  Sanctified Ward builds Retaliation, feeds Ward. Those three wait on a builder (`Runes.MECHANIC_READ`).
- **Break** is outside the eight and never gated: Blood for Rage, Hold the Breach and Breaking Tide are its payoffs.
- **Conjunction recipes** (`Classes.CONJ_FEEDS`): Tar Pit lays Tarred; Brand of Judgment lays Ruin.

## THE EIGHT × FOUR TABLE, RECOUNTED

Counted by a probe over the live tables (`Classes.MECHANIC_CARDS`, `MECHANIC_ENGINES`, `Runes.MECHANIC_RUNES`), with the rule of 23
December: a cell with no access counts nothing. *b/f* is builders / feeders; a payoff rune is a feeder. **Bold** rows moved.

| Mechanic | Class | Access | Cores (target) | Cards b/f (target) | Runes b/f (target) | Against target |
|---|---|---|---|---|---|---|
| Bleed | Warrior | lean | 0 (1+) | 4/2 = 6 (4–6) | 0/2 = 2 (2–3) | under on cores |
| Bleed | Hunter | dip | 1 (0) | 6/0 = 6 (1–2) | 0/1 = 1 (1) | over on cores and cards |
| Burn | Mage | lean | 1 (1+) | 11/6 = 17 (4–6) | 0/5 = 5 (2–3) | over on cards and runes |
| **Burn** | **Hunter** | dip | 0 (0) | 2/0 = **2** (1–2) | 0/1 = **1** (1) | **on target** (was under on runes) |
| Poison | Cleric | dip | 0 (0) | 0 (1–2) | 0 (1) | under on cards and runes |
| Poison | Hunter | lean | 1 (1+) | 6/0 = 6 (4–6) | 2/1 = 3 (2–3) | on target |
| Crit | Mage | dip | 1 (0) | 1/0 = 1 (1–2) | 0/1 = 1 (1) | over on cores |
| **Crit** | **Hunter** | lean | 1 (1+) | 2/1 = 3 (4–6) | 2/1 = **3** (2–3) | under on cards |
| Multi-hit | Warrior | dip | 0 (0) | 6/0 = 6 (1–2) | 1/0 = 1 (1) | over on cards |
| Multi-hit | Mage | lean | 1 (1+) | 5/1 = 6 (4–6) | 1/0 = 1 (2–3) | under on runes |
| Retaliation | Warrior | lean | 0 (1+) | 3/0 = 3 (4–6) | 1/0 = 1 (2–3) | under on cores, cards and runes |
| **Retaliation** | **Cleric** | dip | 0 (0) | 3/0 = **3** (1–2) | 1/0 = **1** (1) | runes on target (were under); **over on cards by one** |
| Ward | Mage | dip | 0 (0) | 2/0 = 2 (1–2) | 1/1 = 2 (1) | over on runes |
| **Ward** | **Cleric** | lean | 1 (1+) | 3/1 = 4 (4–6) | 3/3 = **6** (2–3) | **over on runes by three** (was by one) |
| Renewal | Warrior | dip | 0 (0) | 1/0 = 1 (1–2) | 0 (1) | under on runes |
| **Renewal** | **Cleric** | lean | 0 (1+) | 5/1 = **6** (4–6) | 1/2 = **3** (2–3) | under on cores |

The other sixteen cells have no access and count nothing, so they are on target.

**The gaps left**: cores for the Warrior's Bleed and Retaliation and the Cleric's Renewal; the Cleric's whole Poison dip; two more
Warrior Retaliation cards or runes; a fourth Hunter Crit card; a second Multi-hit rune for the Mage; the Warrior's Renewal rune.

## VERIFICATION

- **A new gate, `check_lv`** (178 checks, twelve sections): the tables; each ability cast; each rune worn, bare, and with nobody
  here building what it feeds on; the brand's Ruin counted over single, area and missed attacks; Break's three payoffs; Pitchfire's tick against
  resistance and weakness; and every ingredient's line in all six conjunctions.
- **Controls**: ten rules broken at once in a scratch copy, one a piece. The gate read 26 failures, at least one in every section
  from §2 to §11 (the doubling, the crit, the counter's Ruin, the cap, Bloom's half, a ward broken by no attack, the
  redirect, the cut wait, the resisted Pitchfire, the chip's words).
- **A reread of the code found one slip of LV's own**: a wind-up (Skullsplitter, Siege Stone) raised at another hero while the
  Warrior held the breach was aimed at him for good, and struck him a turn later whether or not he still held. A raised wind-up now keeps its
  target, and its blow is moved only if he holds when it lands (`check_lv` §8, red on the code before).
- **Two reconnaissance runs, three lanes**: the quick tier (87 targets), then the 169 targets the quick tier leaves out or the first
  run reddened. 38 targets red in all. Every one was a pinned count, a list of names or a census of the source that the new content
  moves, none a fault in the game. Each was repaired and re-read green by name.
- **Four of those repairs change what a gate asks, not only a number**: `check_fm` §4 leaves the crest's runes out of a hero's pool,
  as the roll does; `check_hk` §1h holds the runes that wait on a mechanic before it asks for the engine's own rows; `check_lt` §1
  reads Tar Pit's Burn off its `via`, since it comes from the Hunter's later attacks; `check_ky` §3 reads the chip's longer line.
- **Baselines moved** by the new content alone (loops that walk the cards, runes and statuses), each with a note: 29 rows and the new one.
- **The quick tier on the committed tree**: 88 targets, one red (`check_iu` §2, a census row quoting `check_ht`'s old sentence about five
  conjunctions), repaired and re-read green.
- **The full run, three lanes, on `87469f2`** (16:58–17:29): 237 targets, one red, `check_jt` §1, which asks this report's last block to
  name its four sections. The block was rewritten (this file only) and the gates that open the reports folder re-read green by name. `check_de`:
  no other failure, no notice. The three run harnesses passed.


## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **Tar Pit, Brand of Judgment, Bloom** — any draft reward for the Hunter or the Cleric, and their class pools in the picks screen.
- **Tarred** (chip **Td**) — lay a Tar Pit, let an enemy act. The waiting pit is a chip (**TP**) on the Hunter.
- **Pitchfire** (chip **Pf**) — Burn a Tarred enemy, by the Mage or by a Hunter's shot.
- **Brand of Judgment's mark** (chip **Jb**) — on the branded enemy; its Ruin climbs as it attacks.
- **Hold the Breach** (chip **Ht**) — on the Warrior, after he Breaks an enemy.
- **The five class runes and Breaking Tide** — the Peddler, rune caches and drops; Breaking Tide goes in the Crest's slot.
- **The conjunction chips** — hover any Rupture, Seize, Marrowfire, Foxglove, Reckoning or Pitchfire: a line for each ingredient.
- **A lone Burn's chip** — now names its damage a turn.
- **Glossary** — new entries *Tarred* and *Pitchfire*; *Burn*, *Ruin* and *Conjunctions* say what changed.

## FOUND AT LV

1. **Two of `docs/master.html`'s pool counts were stale** (Warrior 42, Cleric 43, in the draft's own section, against 43 and 44 on the
   shelves). Corrected with this batch's.
2. **The Ruin blast's log line always said "the Occultist's health"**. It now names the Cleric when she is no Occultist.
3. **A runner edited while it runs ends with a shell error** (`unmatched "`): the script is read as it goes. The run's logs and
   `check_de` were whole; do not edit `run_battery.sh` under a run.

## NEEDS A RULING — LV's OWN CALLS

**ALL FIFTEEN RULED, 24 Dec (the designer: *Keep them all*).** Every call below stands as taken; the alternatives are declined and
kept only as the record. Nothing in the game changed. The standing ones are in `docs/design-rules.md`.

1. **Who answers for Ruin with no Occultist** — taken: the Cleric who cast the brand. *Else*: the brand is offered only to an Old
   Gods holder, or its Ruin adds damage and never detonates. Reversing is one clause in `_living_occultist` and one card gate.
2. **What counts as Renewal for Overflowing Grace and Bloom** — taken: the Renewal status, whoever laid it (Renewal, Dark Pact,
   Resurrection). *Else*: every heal over time the shared mechanic counts (Consecration, Battle Trance, Bulwark, Salve). Each is one
   call at its own tick.
3. **Overflowing Grace shares the hero's one Barrier** — taken: it tops up the ward standing to the cap, and gives it at least its own
   3 turns. *Else*: a second, separate ward, which no hero can hold today.
4. **Bloom has no skill check** — the design names no Perfect bonus, so there is no bar. *Else*: give it one; the bonus is yours.
5. **Bloom's initiative, 2.0, and the brand's, 1.5** — the design gives none. Taken from Hymn's kind of heal and from Forsake. Tar Pit
   takes the 1.0 every trap and pure buff is capped at.
6. **A Tar Pit holds a trap slot**, as a Snare Trap or a Deadfall does, so the two do not stand together without more slots. *Else*:
   it counts as no trap.
7. **Traps' own riders pay on a Tar Pit** (the runes and talents that say *when a trap springs*); its Stun does not exist. *Else*: none do.
8. **The Hunter's Burn on a Tarred enemy is laid once an attack**, however many strikes, and Tarred doubles it to 2 turns. *Else*: once
   a strike, or not doubled.
9. **A brand is counted when the attack misses**, and not when the enemy strikes back or makes a move that deals no damage. *Else*:
   only blows that land.
10. **Brand of Judgment is listed as Retaliation because the design says so**. LU's accepted measure says an affliction on the
    striker is not Retaliation, so the gate names it as the one ruled exception. *Else*: list it as Ruin only, which puts the
    Cleric's Retaliation dip back on target (2 cards).
11. **Sanctified Ward** — the answer is cut by the enemy's holy resistance and not by armor (Detonating Ward's rule); *full value* is
    what the ward stood at when last laid or raised; it sits out beside Vow of Silence, as Burning Ground does. *Else*: each is one line.
12. **Which Breaks are the Warrior's own** — his blows, Lunge's, Sundering's splash and the Long Watch. Not a Break that ticks (a
    Rupture) or that his Block throws back. *Else*: any Break he caused.
13. **Breaking Tide cuts the wait each hero has left**, and the hero whose turn it is has his next turn cut. Two Breaks at once cut
    twice. *Else*: a quarter off the full turn, or once a turn.
14. **The Cleric's Ward lean is now three runes over its target**, and the Retaliation dip one card over. Both are the designs' own;
    nothing was dropped.
15. **The Crest's bag has no headroom left**: it holds six, ruled as five crest runes and one spare, and there are six crest runes
    now. Left at six. *Else*: seven.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a code branch with the designer's verification: the quick tier during the work, one full run in three
   lanes at the end; one new gate, `check_lv`.
2. **What was decided, and what is out of scope** — the eleven designs at their starting values, and the chip-hover change for
   every conjunction. **Out of scope at LV**: tuning any figure, and the gaps still left in the eight × four table: three missing cores
   (Warrior Bleed and Retaliation, Cleric Renewal), the Cleric's Poison dip, and the thin cells named under the table.
3. **What this was written from** — the designer's brief of 24 Dec and `design/content-designs.md`, on `class-merge` (`6208159`).
   Floors that moved: the draft 181 → 184 (Cleric 46, Hunter 43), live ordinary runes 85 → 91, statuses 168 → 172, glossary entries
   127 → 129, status-laying sites 231 → 236, conjunctions five → six.
4. **The open questions** — none of LV's own: items 1–15 were all kept by the designer on 24 Dec. **Not seen on a screen**: the chips' new lines were
   read as text by the gates, not looked at in the running game.
