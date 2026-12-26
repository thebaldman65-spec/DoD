# Batch LZ — The Mender, the Cleric's Renewal Core Rune

Branch `feat/mender-core`, cut from `class-merge` (`d063b02`). The brief: build the Mender of `design/content-designs.md` (*Core
runes*) at its starting values, on the Renewal the game already has, and record it in the tables.

## IN PLAIN WORDS

- **A seventh Cleric core rune**, the **Rune of the Mender (core)**: his Heal also leaves Renewal on that hero for 3 turns, healing 5% of the
  Cleric's maximum health a turn.
- **A hit brings the next heal at once.** When an enemy's attack takes health from a hero with Renewal, his next Renewal heal comes right
  after the attack, and Renewal loses one turn.
- It brings no ability and changes no stat. The hero reads *Cleric · Mender*.
- With no Mender in the fight, Heal and Renewal are exactly what they were.

## WHAT SHIPPED

| The design says | Built as | Where the rule is read |
|---|---|---|
| His Heal leaves Renewal on the hero, himself included: 3 turns, 5% of his maximum health a turn | the real Renewal status, laid once the Heal has landed | `_mender_lays`, `Classes.MENDER_RENEWAL_TURNS`, `MENDER_RENEWAL_PCT` |
| Whatever scales the Renewal ability's healing scales this | the ability's own multiplier, read at the cast | the same |
| An enemy's attack on a hero with Renewal brings his next heal at once, and Renewal loses a turn | the ordinary Renewal heal, then one turn off; the last turn ends it | `_mender_answers`, `spend_renewal_turn` |
| Once an attack for each hero hit; an area can bring several | each hero an attack takes health from is noted once | `_mender_notes` |
| After the whole attack, never saving a hero from the blow that kills | asked after every strike and everything it drew; a fallen hero is passed over | `_resolve`, `_mender_answers` |
| Any Renewal, whoever laid it; a living Cleric with this core | reads the status, not its source, and asks for the Mender after the attack | the same |
| A miss, damage over time and an enemy striking back do not bring it | only an enemy's own attack notes a hero | the strike loop |
| Listed as built on Renewal | the core builds Renewal, so the runes that feed on it are offered beside it | `Classes.MECHANIC_ENGINES` |

**Nothing was left unbuilt.** The three calls the brief left open are built as it leans, and are filed below.

## THE TABLES

- **Core runes** (`data/runes.json`, `Classes.RULE_ENGINES`): `engine_mender`, scoped to the Cleric, at the flat 150g.
- **Shared mechanics** (`Classes.MECHANIC_ENGINES`): the Mender builds Renewal.
- **The eight × four table, one row moved**: Renewal, Cleric, lean — cores 0 → **1** (target 1+), cards 6 (4–6), runes 3 (2–3). **On
  target in all three.** The other rows are as `docs/reports/LV.md` counts them, with `LW.md` and `LY.md`. No core gap is left.

## THE EARLY HEAL ON SCREEN

![The heal answering a hit](LZ-screens/1-the-early-heal.jpg)

The blow lands with its number. Just over half a second later the hero lights green, *RENEWAL* rises beside his heal's number, and the heal sound
plays. The first version waited a third of a second, and the heal's number was drawn over the blow's; the wait was lengthened after
looking at it. The combat log says the blow called the Renewal early.

![The Renewal chip](LZ-screens/2-the-chip.jpg)

The chip is the green *R+* it always was. Its hover gains one sentence while a Mender stands. The third picture is class selection
with the core dealt.

## VERIFICATION

- **A new gate, `check_lz`** (151 checks, nine sections): the tables and texts; Heal leaving Renewal on another hero and on himself; the
  better Renewal staying; the early heal for one strike, four strikes and an area, at the last turn, and on a killing blow; what does not bring it; the
  Cleric's fall and rising, and the chip; Bloom; Overflowing Grace; and Heal and Renewal with no Mender, under each other Cleric core.
- **The starting kit alone does it.** Heal, nothing drafted, lays a Renewal, and a hit calls it.
- **The figures, on a Cleric of 100,000 health**: 5,000 a turn for 3 turns; after one early heal, 2 turns. Bloom after an early heal
  gives 15,000 where it gives 22,500 without one: one turn fewer. At full health the early heal's overflow becomes Overflowing Grace's ward.
- **With no Mender, nothing moved**: 24 seeded fights played by the game's bot on the game before this batch and after it (Heal, Renewal and the
  rest of the Holy kit drafted, under four other Cleric cores): 4,661 log lines, 190 of them Renewal, **the same word for word**.
- **Automatic fights with the core**: the same 24 fights with the Mender instead, all of them finished: 14 of Heal's Renewals laid and 135 early
  heals, no error.
- **Played in the running game** (a copy with its own save folder, so the Director's save was not touched): Heal cast from the action bar
  on the Warrior, his Renewal at 3 turns; an Orc Raider's Slash for 27, then 8 back and 2 turns; the chip's hover; class selection with the core dealt.
- **Controls**: seven rules broken one at a time in a scratch copy — 15% for 5%, Heal always replacing, a fully stopped hit counting, a strike back
  counting, one heal a strike, no turn spent, a fallen Mender answering. The gate went red on each, in the section that holds it.
- **The totals pinned on purpose** (core runes, authored runes, the Cleric's cores, status-laying sites) were moved by one, each with a note.
- **Baselines moved** by the new content alone, each with a note: 14 rows and the new one.
- **The quick tier, three lanes**: 91 targets, one red: `check_hx`, because the rules named this report before it was written. Re-read green
  with it in, among 30 gates run by name.
- **The first full run, three lanes, on `50a8859`**: 240 targets, two red, neither a fault in the game; both repaired and re-read green by name.
  `check_km` read a turn count in one of this batch's log lines, which states healing, not turns (the line was re-cut, its words unchanged).
  `check_gj` walks a seeded road, re-rolled by one more core in the pool; it met an event whose choice opens a fight and pressed
  *Continue* on the page the fight had replaced (the guard `check_hk` and `check_fh` already carry, put in it and in `check_gp`).
- **The second full run, three lanes, on `17f7d38`** (02:45–03:17): 240 targets, 81,513 checks, no failure. `check_de`: 982 checks, no failure,
  no notice. This line is the only thing written since; the gates that read the reports were re-read by name.

## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **The Rune of the Mender (core)** — class selection for the Cleric (three runs in seven deal it); the Peddler never sells a core; a rune cache, a drop after a
  fight, and the heroes' pick for a Cleric with a free core slot.
- **The Renewal chip** — green *R+* on a hero's plate after a Heal; hover it for the new sentence.
- **The early heal** — on any hero with Renewal, as an enemy's attack takes health from him.

## FOUND AT LZ

1. **The Renewal chip understates the Cleric's own heal.** He receives 15% more healing (his class passive), and the chip states the
   figure before it. True before this batch and for every Renewal; not changed.
2. **`docs/state.md` was behind**: PR #30 merged on 26 Dec and the Director kept LY's seven [play] calls. Corrected; LY's calls 8–12 stay
   listed as open.

## NEEDS A RULING — LZ's OWN CALLS

The first three are the brief's own calls, built as it leans.

1. **[play] Only a hit that takes health brings the heal early.** One wholly Blocked, Parried or absorbed does not, and the turn is kept.
   *Else*: any hit that lands brings it.
2. **[play] Heal never replaces a better Renewal.** The one with more healing left in all stays; otherwise Heal's replaces it, an equal one
   included. The two never add. *Else*: Heal's always replaces.
3. **[play] Heal lands first, then leaves its Renewal**, which heals at the hero's next turn or next hit. *Else*: it heals once as it is laid.
4. **[play] A share of another hero's blow does not bring it.** When Sacred Resolve, Steadfast or the Oathkeeper's bond splits a blow, only the hero
   the enemy struck is hit. One blow on one hero would otherwise spend everyone's Renewal, and the player chose who holds it. *Else*: every hero who loses
   health to it is hit.
5. **[play] The Hierophant's Sanctity lengthens Heal's Renewal**, as it lengthens every timed status a Cleric lays; a Cleric holding both cores can pass 3
   turns. *Else*: always 3.
6. **[minor] Companions are left out**: a Heal on one leaves no Renewal, and a hit on one brings none early. The design says heroes.
7. **[minor] How the early heal is shown**: the green light, *RENEWAL*, the heal sound and a wait of 0.6 seconds after the attack.
8. **[minor] On the Mend and Blessed Vestments ride Heal's Renewal** as they ride the Renewal ability's.
9. **[minor] The bot plays Heal as it always did**, by who is hurt; it does not lay Renewal ahead of a blow.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a code branch with the designer's verification: named gates during the work, one full run in three
   lanes at the end; one new gate, `check_lz`.
2. **What was decided, and what is out of scope** — the Mender at its starting values. **Out of scope at LZ**: tuning, the
   Exalter and the Lightkeeper, other cores, abilities and runes, titles for a hero with two cores, and new art.
3. **What this was written from** — Tom's brief 005 and `design/content-designs.md`, on `class-merge` (`d063b02`). Floors that
   moved: core runes 26 → 27, authored runes 185 → 186, status-laying sites 238 → 239.
4. **The open questions** — the nine calls above.
