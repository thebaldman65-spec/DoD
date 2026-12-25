# Batch LW — The Avenger, the Warrior's Retaliation Core Rune

Branch `feat/avenger-core`, cut from `class-merge` (`76b1b72`). The brief: build the Avenger of `design/content-designs.md` (*Core
runes*) at its starting value, record it in the tables, and make every count of six cores a class follow the data.

## IN PLAIN WORDS

- **A seventh Warrior core rune**, the **Rune of the Avenger (core)**: an enemy whose attack hits the Warrior is marked for
  **Payback** until its next turn, and every hero's attacks deal 20% more damage to it.
- **One new status**, **Payback**, with a chip and a glossary entry.
- It brings no ability and changes no stat. The hero reads *Warrior · Avenger*.
- The Warrior has seven core runes, the other classes six. A hero is still dealt three.

## WHAT SHIPPED

| The design says | Built as | Where the rule is read |
|---|---|---|
| An enemy attack that hits him marks, even Blocked, Parried or absorbed | on the line every blow past the miss rolls crosses, above the Block, the Parry and the ward | `_avenger_mark`, called in the strike loop |
| Area, taunted and redirected attacks that reach him mark; a hit on another hero does not | the mark asks who the strike met, not who it was aimed at | the same |
| A miss and a strike back do not | the line stands past the misses, and a counter is turned away | the same |
| The mark is there for his own counter | laid before any counter is dealt | the same |
| It does not stack; a hit refreshes it; it ends at the enemy's next turn, even a lost one | a one-turn status on the enemy's own clock | `_apply_status`, `tick_statuses` |
| It outlives his fall; he lays none while down | the blow asks the mark alone; the mark asks that he stands | `_payback_mult`, `_avenger_mark` |
| Every hero's attacks, +20%, on what Exposed raises and no more | asked beside Exposed, once, for a hero's blow | `_blow_ward`, `Classes.PAYBACK_PCT` |

**Nothing was left unbuilt.** Every line of the design stands as written.

## THE TABLES

- **Core runes** (`data/runes.json`, `Classes.RULE_ENGINES`): `engine_avenger`, scoped to the Warrior, at the flat 150g.
- **Shared mechanics** (`Classes.MECHANIC_ENGINES`): the Avenger builds Retaliation, by the design's own word.
- **The eight × four table, one row moved**: Retaliation, Warrior, lean — cores 0 → **1** (target 1+), cards 3 (4–6), runes 1 (2–3).
  Still under on cards and runes; **on target for cores**. The other rows are as `docs/reports/LV.md` counts them. The core
  gaps left are the Warrior's Bleed and the Cleric's Renewal.

## VERIFICATION

- **A new gate, `check_lw`** (131 checks, seven sections): the tables and texts; every case that marks and every case that does
  not, each other Warrior core among them; the mark's length, refresh and end, on a turn taken and a turn lost; a hero of each
  class striking a marked, an Exposed and a bare enemy; and a Warrior with this core and the starting kit alone marking with
  Mocking Blow.
- **Controls**: three rules broken one at a time in a scratch copy — a strike back that marks, a mark of two turns, 15% for 20%. The gate went
  red on each, in the section that holds it.
- **The 20%, measured** over 24 seeded blows each: Warrior 187 → 225 a blow, Mage 209 → 250, Cleric 359 → 430, Hunter 154 → 184. The
  counter to the parry that marked: 129 → 154.
- **Looked at in the running game** (a copy of the game with its own save folder, so the designer's save was not touched): the
  class selection screen with the core dealt, the hero's name, a warband fight played by the game's own bot for 100 seconds, the
  chip and its hover, and the glossary entry. The marks were watched coming and going, one ended by a turn lost to a Stun.
- **A reconnaissance run of the whole battery, three lanes**: 19 targets red. Eighteen were a pinned count of cores, runes, statuses, marks
  or glossary entries, a place in the source or a name, that the new core moves; the nineteenth is item 2 under *Found*. None was a fault in the game. Each was
  repaired and re-read green by name.
- **Where a gate assumed six cores a class, it reads the count now**: `check_go`, `check_gq`, `check_gs`, `check_hl` and `check_ia` ask the
  class's own list. The totals pinned on purpose (25 core runes, 184 authored runes) were moved by one, each with a note. The game's own
  code assumed no number anywhere: two comments were all that said six.
- **One ceiling raised**: `check_gw`, sites that hand-set a subject, 96 → 97, for the arm that reads the counter with the core taken out.
- **Baselines moved** by the new content alone, each with a note: 15 rows and the new one.
- **The full run, three lanes, on `c45760f`** (16:55–17:26): 238 targets, 76,762 checks, no failure. `check_de`: 974 checks, no failure, no
  notice. This line is the only thing written since; the gates that read the reports were re-read by name.

## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **The Rune of the Avenger (core)** — class selection for the Warrior (about three runs in seven deal it); the Peddler, a rune cache, and the heroes' pick for a Warrior with a free core slot.
- **Payback** (chip **Pb**, orange) — on an enemy's plate the moment its attack meets the Warrior. Mocking Blow brings the enemies to him.
- **Glossary** — the new entry *Payback*.

## FOUND AT LW

1. **A chip can say its first line twice.** The hover adds the glossary's short line unless it is the chip's text letter for letter,
   and a line break in the chip's text defeats that test. Payback's hover ends *This enemy struck the Avenger. (see Glossary)*, and
   Decay, Hexed, Noxious Fumes and Blind do the same today. Not changed here: it would move four chips the brief does not name.
2. **`check_gj`'s seeded road met the Forge-Bell**, whose strike page waits on a bar a road cannot time, and stopped there: one more
   core re-rolls every deal. Its walk takes that page's stop button now, as `check_gp`'s already did. No fault in the game.

## NEEDS A RULING — LW's OWN CALLS

1. **[play] No cleanse and no Dispel lifts Payback, and it is not an affliction.** The design leaves it open; taken: what Common
   Foe's mark does. So nothing that counts or eats afflictions reads it. *Else*: an affliction like any other.
2. **[play] A blow the Oakbound Knight's Essence stops marks the enemy**, as a Block does. The design names Blocked, Parried and
   absorbed. *Else*: it marks nothing.
3. **[minor] A move that deals no damage is not an attack**, so it would not mark. No enemy move hits that way today.
4. **[minor] The chip's letters, `Pb`, and its orange**, and the glossary entry split into its first sentence and its second. The
   words are the design's.
5. **[minor] The Avenger is listed as a Retaliation builder though the measure reads what a striker loses at once.** The brief rules
   this; the tables and the standing rules name it beside Brand of Judgment as an exception.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a code branch with the designer's verification: named gates during the work, one full run in three
   lanes at the end; one new gate, `check_lw`.
2. **What was decided, and what is out of scope** — the Avenger at its starting value, and counts of cores that follow the data.
   **Out of scope at LW**: tuning the 20%, other runes, cores and abilities, titles for a hero with two cores, and new art.
3. **What this was written from** — Tom's brief 002 and `design/content-designs.md`, on `class-merge` (`76b1b72`). Floors that
   moved: core runes 24 → 25, authored runes 183 → 184, statuses' digest 172 → 173, glossary entries 129 → 130, status-laying sites
   236 → 237, marks 14 → 15.
4. **The open questions** — the five calls above.
