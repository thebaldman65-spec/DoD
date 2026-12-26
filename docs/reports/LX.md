# Batch LX — The Class Sprites: the Mage, the Hunter and the Cleric

Branch `feat/class-sprites`, cut from `class-merge` (`f8478d9`). The brief: check the three new sprite sets, and put the ones that
are good to go in the game, on every hero of the class whatever core rune he holds.

## IN PLAIN WORDS

- **All three sets passed the check and are in.** In a fight the Mage, the Hunter and the Cleric wear their own sprites, beside the
  Warrior's: idle, attack, hurt and death.
- **A Berserker Warrior and a Pyromancer Mage wear the class sprite too.** Their older art is kept and no longer drawn, and the
  Berserker lunges like everyone else instead of walking up.
- **The Fireball's flash moved to the Mage's staff.** With the new body it burned at the hem of his robe.
- **The game draws every fighter darker than the art files are.** It always has. It shows most on the Mage and the Hunter. This is
  the one thing to decide while looking (call 1).

## STEP 1 — THE CHECK

Read pixel by pixel, all twelve strips, with the Warrior's four beside them.

| Class | Idle | Attack01 | Hurt | Death | Verdict |
|---|---|---|---|---|---|
| Mage | 4 | 10 | 6 | 7 | good to go |
| Hunter | 4 | 10 | 6 | 7 | good to go |
| Cleric | 4 | 9 | 4 | 7 | good to go |

- The brief's table is right: 96 px high, whole frames, all facing right. The lowest drawn row is the Warrior's in every frame.
- The background is fully clear and no pixel is half-transparent. The only loose pixels are the Mage's staff sparks and the Hunter's
  arrow in flight.
- One frame touches its edge: the Hunter's seventh attack frame, where the arrow is leaving the picture. It lasts a twelfth of a second
  and reads as the shot.
- Size is steady and matches the Warrior's (82 to 86 px standing). The accents are there: dark blue, forest green, gold.
- **No Mage, Hunter or Cleric could ever play `walk`.** One function plays it, only for a hero whose art sets `walks_to_target`, and
  only the Berserker's did. The missing Walk strips block nothing.

## WHAT SHIPPED

- The twelve strips, copied byte for byte to `assets/sprites/mage/`, `hunter/` and `cleric/`. The originals were not touched.
- `CLASS_ART` holds all four classes at the Warrior's frame size, scale and offset; `SHEET_FACING` lists the three as facing right.
- `SPEC_ART` is gone, with the two places that read it. The old sheets stay in the repository.
- **The Fireball**: `VFX_CAST_POINT` names the Mage's staff head. The flash rides him there as he lunges and the ball leaves from it.
- Display only: no line of a fight's rules changed.

## VERIFICATION

- **Looked at in the running game**, in a copy with its own save folder: the four idle, attacking, hurt and dead; each hero's basic
  attack filmed; the Fireball filmed slowed down; and a warband fight played by the game's own bot for about half a minute, with a
  Berserker, a Pyromancer, a Holy Cleric and a Beastmaster. All face right, their feet are level in each row, nothing is cut off and
  nobody reaches a plate. The Berserker lunges, swings and returns to his place.
- **`check_ii` §0.3** said the two old cores keep their own bodies. It now asks, on two boards, that every hero wears his class's four
  strips whole, untinted, unflipped and not walking, and that the Fireball's flash sits at the staff: 97 → 113 checks.
- **Controls**: four faults put in one at a time in a copy — a wrong facing, a slot tint, a misplaced cast point, another class's
  sheet. The gate went red on each.
- **Quick tier**, before the Fireball's change: 89 targets, no failure.
- **The full run, three lanes**, on `bf20d3e` (17:58–18:28): 238 targets, 76778 checks, no failure. `check_de`: 974 checks, no failure, no
  notice. This line is the only thing written since; the gates that read the reports were re-read by name.

## THE SCREENSHOTS — `docs/reports/LX-screens/`

1. `1-idle.jpg`, `2-attacking.jpg`, `3-hurt.jpg`, `4-dead.jpg` — the four together, one a state. The attack and hurt pictures are posed,
   so all four can be seen at once; idle and dead are as the game leaves them.
2. `5-in-a-real-fight.jpg` — the bot's fight, the Berserker struck.
3. `6-berserker-attack.jpg` — his Strike, start to end.
4. `7-fireball.jpg` — the cast, slowed down.
5. `8-colours-now-and-mended.jpg` — call 1: as the game draws them, and as the files are.

## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **Any fight** — the Mage, the Hunter and the Cleric in their own sprites. No ability, rune, status or screen is new.
- **A Berserker or a Pyromancer core** — the class sprite in a fight.
- **Fireball**, a Mage's card — the flash and the ball at his staff.

## FOUND AT LX

1. **Every body on the field is drawn darker than its art.** `shaders/outline.gdshader`, the hover outline, multiplies the picture's
   colours in twice. A mid grey of 92 is drawn as 33. It is as old as the outline and covers the Warrior and every enemy.
2. **A blow lands before two of the attacks look like they do.** The number shows about a quarter of a second in; the Hunter's arrow
   leaves and the Cleric's flash bursts at about four tenths to half a second. The Warrior's swing meets it.
3. **Every hero lunges to attack, the archer and the casters too**, so for a moment the Hunter stands over the Mage and the
   Cleric over the Warrior. The lunge is old; bigger bodies make it show.
4. **Portraits, the turn bar and the draft screen still show the old Soldier.** Out of the brief's scope.

## NEEDS A RULING — LX's OWN CALLS

1. **[play] The dark drawing is left as it is.** Mending it is one line, and it would brighten the Warrior and every enemy, which the
   brief puts out of scope. *Else*: mend it, and everyone is drawn in the colours approved. Recommended: mend it.
2. **[play] The Fireball's flash and ball start at the Mage's staff head.** The brief asked that the flash sit sensibly by the staff, and
   it did not. The spot was set by eye. *Else*: the old spot, beside his body.
3. **[play] The blow's timing against the new attacks is left alone** (found 2). *Else*: a later blow for those two, or faster strips.
4. **[minor] The code that walks a hero to his target is kept, with no art using it.** *Else*: delete it.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a code branch with the designer's verification: the quick tier during the work, one full run in three lanes
   at the end; no new gate, `check_ii` repaired.
2. **What was decided, and what is out of scope** — one body a class, whatever the core. **Out of scope at LX**: new or changed art,
   Walk strips, portraits, enemies, backgrounds and the Warrior's sprites.
3. **What this was written from** — Tom's brief 003, on `class-merge` (`f8478d9`). One count moved: `check_ii` 97 → 113.
4. **The open questions** — the four calls above. The pull request waits for the designer's look at the art.
