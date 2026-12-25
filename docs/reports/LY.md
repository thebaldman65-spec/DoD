# Batch LY — The Butcher, the Warrior's Bleed Core Rune

Branch `feat/butcher-core`, cut from `class-merge` (`914087a`). The brief: build the Butcher of `design/content-designs.md` (*Core
runes*) at its starting values, on the Bleed the game already has, and record it in the tables.

## IN PLAIN WORDS

- **An eighth Warrior core rune**, the **Rune of the Butcher (core)**: each hit of his abilities adds 15 Bleed. An enemy at 100 Bleed no
  longer bleeds out by itself: its wounds hold, and climb to 200. His basic attack opens them.
- **At 200** the bleedout deals 40% of maximum health instead of 20%, and the enemy loses its next turn (a boss only once Broken).
- It brings no ability and changes no stat. The hero reads *Warrior · Butcher*.
- With no Butcher in the fight, Bleed is exactly what it was.

## WHAT SHIPPED

| The design says | Built as | Where the rule is read |
|---|---|---|
| Each damaging hit of his abilities adds 15 Bleed, on top of the ability's own | asked where each strike lands its Bleed, and once a body for a card with its own handler | `_butcher_bleed`, `Classes.BUTCHER_BLEED` |
| Every strike of a multi-hit, every enemy of an area | each is its own hit; a Block, a ward that takes the whole blow and a miss add nothing | the same |
| While a living Warrior holds it, enemies at 100 do not bleed out; the meter climbs to 200, whoever adds it | the enemy's own meter asks whether its wounds hold, so every source passes it | `_wounds_hold`, `add_bleed`, `Classes.WOUND_CAP` |
| His basic attack on an enemy already at 100 or more opens it | read before the hit, so no hit fills a wound and opens it | `_wound_opens` |
| 100 to 199: the ordinary bleedout. 200: 40%, and it loses its next turn | the one bleedout, asked at 40%; the lost turn is the game's Stun, so the one boss check decides | `_add_bleed_with_burst`, `Classes.WOUND_CAP_PCT` |
| A real bleedout; one opening is one bleedout | Blood Loss, Red Sacrament, the Slaughterhouse and Blood Debt answer it once each | the same |
| Listed as built on Bleed | the core builds Bleed, so the class's Bleed runes are offered beside it | `Classes.MECHANIC_ENGINES` |

**Nothing was left unbuilt.** The four calls the brief made are built as it says, and are filed below.

## THE TABLES

- **Core runes** (`data/runes.json`, `Classes.RULE_ENGINES`): `engine_butcher`, scoped to the Warrior, at the flat 150g.
- **Shared mechanics** (`Classes.MECHANIC_ENGINES`): the Butcher builds Bleed.
- **The eight × four table, one row moved**: Bleed, Warrior, lean — cores 0 → **1** (target 1+), cards 6 (4–6), runes 2 (2–3). **On
  target in all three.** The other rows are as `docs/reports/LV.md` counts them, and `LW.md` for the Avenger. The one core gap left is
  the Cleric's Renewal.

## THE ENEMY'S PLATE

![Wounds at 100 and at 200](LY-screens/2-the-plates-close.jpg)

Under 100 the plate shows the drop it always did. From 100 a held wound shows its number on **red** (*Bl100*, *Bl140*); at 200 on
**gold** (*Bl200*). The hover says what his basic attack will do. The pictures are in `docs/reports/LY-screens/`: the whole screen with wounds at 100 and
200, the plates close, the opening at 200, the chip's hover at 200, and class selection.

## VERIFICATION

- **A new gate, `check_ly`** (173 checks, eleven sections): the tables and texts; what adds Bleed and what does not; the hold and its cap
  for every source; the opening at 100, 150, 199 and 200, on an enemy, a boss and a Broken boss; Gut Rip at 40, 150 and 200; the Warrior's fall and his
  rising; the chip; the bot; and Bleed with no Butcher.
- **The starting kit alone does it.** Strike, Crushing Blow, Pommel Strike and Mocking Blow, nothing drafted, fill a wound to 100 in 7
  casts, and his Strike opens it.
- **The figures, on a body of 100,000 health**: 20% at 100 and at 199, 40% at 200. An unbroken boss takes the 40% and keeps its turn; a Broken one loses
  it.
- **With no Butcher, Bleed is as it was**: 24 seeded fights played by the game's bot on the game before this batch and after it (a
  Berserker with Rampage, Gut Rip, Hack and Slash and Blood Debt, the Slaughterhouse, Red Sacrament, a Volley Hunter; warbands and
  bosses). About 5,200 log lines, 660 of them Bleed and 58 bleedouts, **the same word for word**.
- **The bot opens wounds with his basic attack**: 24 automatic fights with the core, all of them finished, up to three bleedouts a fight.
  Two of the 24 had none.
- **Played in the running game** (a copy with its own save folder, so the Director's save was not touched): a wound at 200 opened by
  pressing Strike, *BLEEDS OUT for 192* on 480 health, Blood Loss, *Stunned*, and that enemy's next turn lost in the log; a
  wound at 100 opened for 96, and that enemy keeping its turn; class selection with the core dealt.
- **Controls**: five rules broken one at a time in a scratch copy — 30% for 40%, a counter that opens, a counter that adds, a wound that
  does not hold, an opening only at 200. The gate went red on each, in the section that holds it.
- **A reconnaissance run of the whole battery, three lanes**: 3 targets red, none of them a fault in the game, each repaired and re-read green
  by name. `check_em` caught a new function sharing the name of the rune *Open Wound*'s field (renamed); `check_jw` holds a list of
  every place that reads the enemies (two rows added); `check_gt` read only the first page of a hero's held runes, and a Warrior holding
  every core and one more rune is the first to fill a second (the gate turns the page now, by the window's own button).
- **The totals pinned on purpose** (core runes, authored runes, the Warrior's cores, status-laying sites) were moved by one, each with a note.
- **Baselines moved** by the new content alone, each with a note: 16 rows and the new one.
- **The quick tier, three lanes**: 90 targets, no failure.
- **The full run, three lanes, on `7bdeb49`** (23:19–23:49): 239 targets, 79,212 checks, no failure. `check_de`: 978 checks, no failure, no
  notice. This line is the only thing written since; the gates that read the reports were re-read by name.

## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **The Rune of the Butcher (core)** — class selection for the Warrior (three runs in eight deal it); the Peddler never sells a core; a rune cache, a drop after a
  fight, and the heroes' pick for a Warrior with a free core slot.
- **A held wound** — the Bleed chip on an enemy's plate, red with its number from 100, gold at 200. Any Warrior ability that hits fills it.
- **Glossary** — *Bleed* gains one sentence.

## FOUND AT LY

1. **Two Warrior runes have near names**: the Rune of the Butcher (core) and the rune *Butcher's Bill*. Both names are the designer's;
   nothing was changed.
2. **Battle Shout reads the whole meter**, so with held wounds it can read up to 200 Bleed on each enemy instead of 99. Its text says it counts the
   warband's Bleed, and it does. Not changed: a figure is the designer's.
3. **`docs/state.md` was behind**: it said the class sprites' pull request was open (it merged on 25 Dec), and listed the hovered bodies as unruled
   (the Director ruled them left as built). Both corrected. The walk code kept with no art stays open.

## NEEDS A RULING — LY's OWN CALLS

The first four are the brief's own calls, built as it says.

1. **[play] His basic attack adds 15 too, except on the hit that opens.** The wound is read before the hit, so a Strike that brings an
   enemy to 100 does not open it, and the opening leaves 0. *Else*: the basic attack only opens.
2. **[play] A counter neither adds Bleed nor opens a wound.** *Else*: a counter adds its 15.
3. **[play] Gut Rip bleeds its target out at once at any Bleed**, with the full 200 result at 200, and is paid for all the Bleed it
   consumes: about twice as much at 200 as at 100. *Else*: it reads 100 at most.
4. **[play] If the Warrior falls, the wounds stay, and an enemy at 100 or more bleeds out the ordinary way at the next Bleed it gains**: 20%,
   and no turn lost, even from 200. Raised before that, he holds them again. *Else*: every wound at 100 opens as he falls.
5. **[play] A free copy of his basic attack adds 15 and opens nothing.** An Essence and a fight modifier can strike a second time for free. The player did not aim
   that blow, so it does not spend a wound he may be saving. *Else*: it opens.
6. **[play] Gut Rip leaves 15 Bleed behind.** Its own damage is a hit of his ability, and lands after the bleedout. *Else*: it leaves 0.
7. **[play] Butcher's Bill pays on every Hack and Slash hit with this core.** It rolls its extra strike on each hit that builds Bleed, and with the core
   every hit does. *Else*: it reads only the card's own Bleed.
8. **[minor] The bot opens at 100 or more on his next turn, the fullest first**, and never holds for 200.
9. **[minor] A held wound shows its number instead of the drop**, red from 100 and gold at 200, and its hover leaves out the glossary's *At 100
   the target bleeds out*, which would be false there.
10. **[minor] After his fall the chip goes back to today's words**, and can read *150/100* until that enemy next gains Bleed. An enemy raised from the dead keeps the
    Bleed it had, and shows it while a Butcher stands.
11. **[minor] The lost turn is the game's Stun, for one turn.** An enemy already Stunned loses no second turn, and a boss
    Broken by the very blow that opens counts as Broken.
12. **[minor] What counts as one hit.** A free recast of an ability (Rampage surging) is a hit of it. A Berserk doubled blow is one hit on a card that
    resolves in its own way. Bleed laid by the opening blow itself (the Bloodletting modifier) is spent with the wound.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a code branch with the designer's verification: named gates during the work, one full run in three
   lanes at the end; one new gate, `check_ly`.
2. **What was decided, and what is out of scope** — the Butcher at its starting values. **Out of scope at LY**: tuning, the
   Bloodletter and the Headsman, other cores, abilities and runes, the Slaughterhouse, titles for a hero with two cores, and new art.
3. **What this was written from** — Tom's brief 004 and `design/content-designs.md`, on `class-merge` (`914087a`). Floors that
   moved: core runes 25 → 26, authored runes 184 → 185, status-laying sites 237 → 238.
4. **The open questions** — the twelve calls above.
