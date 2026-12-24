# Batch LT — Burn and Break, Shared Mechanics

Branch `feat/shared-burn-break`, cut from `origin/class-merge` at `821a32a`. The brief: build `design/draft-and-builds.md` §4
(with *Decided 21 Dec*) as machinery only — Burn on Bleed's machinery, Break in the keyword system with no builder gate and a
Breaker mark, Burn and Break in the conjunction system or an explanation why not — and list per class what builds, feeds and
pays off each, so the gaps show.

## IN PLAIN WORDS

- **Burn now works like Bleed.** The game knows which cards light Burn (twelve: eleven Mage cards and the Hunter's Choking
  Smoke), which cards cash it in (twelve Mage cards), and that the Pyromancer core is Burn's engine. **Long Fuse**, the one rune
  that pays off any Burn on the board, is now offered while *anyone* in the party can light Burn, instead of only to a Mage
  holding the Pyromancer core.
- **Break is shared but never gated**: every attack builds Break, so a Break payoff is always offerable. Cards that are
  especially good at Break carry a violet **Breaker** mark (17 cards, listed in §2).
- **The words are coloured**: *Burn* (and burns, burning, burned) in orange, *Break* (and Broken, Breaking, Breaker) in violet,
  beside Bleed's red, everywhere a card's or rune's own text is shown.
- **Conjunctions**: Burn already was a conjunction ingredient (Rupture, Marrowfire). Broken cannot be one the way the game is
  built; §5 says why and proposes a way it could (a Break *triggering* a conjunction rather than being half of one).
- **Nothing new was authored**: no card, rune, conjunction or figure. §6 lists, per class, what exists today, and the gaps.

## §1 — BURN ON BLEED's MACHINERY

`Classes.MECHANICS` gains `burn` (and `break`, §2). `MECHANIC_CARDS` gains Burn's rows; `MECHANIC_ENGINES` gains
`overburn: [burn]`.

**Builders — a card whose own cast lays Burn on an enemy that lacked it.** Measured by casting the corpus: Burn is a
conjunction half, so `check_kv` §2 already casts every one of the 233 cards for it (clean boards at two grades and both
Warrior guards, three primed boards, riders struck back) and holds `Classes.conj_feeds` exact. LT reads that answer rather
than building a second census that could drift; `check_lt` §1 holds the table equal to it **and casts each of the twelve again**
(Good and Perfect; a clean board, one where the other enemies burn, one where only the target burns), each laying Burn:

| Builder | Class | How |
|---|---|---|
| Fireball, Smoulder | Mage | its own Burn on the target |
| Flamewave | Mage | Burn on every enemy (lengthens a Burn already lit) |
| Firestorm | Mage | each bolt's victim set Burning |
| Immolate | Mage | a rider: whoever strikes the Mage is set Burning |
| Detonation | Mage | **only on a Perfect** (*Also applies 2 turns of Burn*) |
| Ember Debt | Mage | 12 turns on one enemy |
| Stoke | Mage | an enemy not alight is set Burning (one alight has its Burn doubled) |
| Cinderfall | Mage | an enemy not alight is set Burning |
| Firedraw, Pyre Wake | Mage | move Burn onto an enemy that lacked it (need Burn on the board) |
| Choking Smoke | Hunter | sets every enemy Burning |

**Feeders — a card whose effect reads a Burn already on an enemy.** Held at named read sites (`check_lt` §1's `FEEDER_SITES`),
and every card arm that reads a foe's Burn before laying one must be a feeder (Choking Smoke reads only its own landing):
Cinderfall, Firedraw, Pyre Wake, Funeral Pyre, Wildfire, Backdraft (their arms); Pyroblast (its +50% on a Burning target),
Detonation (consumes it), Flamewave and Stoke (lengthen it) — in the strike; Slow Burn (its status holds every Burn's clock)
and Emberkeep (its status doubles every Burn that arrives, any hero's).

**The engine.** The Pyromancer core (`engine_pyromancer`, engine `overburn`) builds Burn: its opening card Flamewave lays it, and
Overburn refunds Mana for Burn its holder consumes, whoever lit it. With the core equipped and no Burn card, the party builds
Burn (`check_lt` §2). Unlike the Volley's Bleed, the engine lays nothing on a strike of its own.

**Who builds.** `Run.party_builds()` / `battle._mech_builds` — unchanged code, now answering Burn too.

## §2 — BREAK: NEVER GATED, AND THE BREAKER MARK

**No builder gate.** `Classes.MECHANIC_ALWAYS = ["break"]`; `Runes.mechanic_ok` lets any mechanic in it through whatever the
party seats. No rune feeds on Break through `Runes.MECHANIC_READ` today, so this changes no offer; it makes sure a future Break
payoff is never withheld. Break has no row in `MECHANIC_CARDS` and `party_builds()` never lists it.

**The Breaker threshold chosen.** A card is a Breaker when **the Break one cast lays — its card's Break figure (`pressure`, the
*BD* the card shows) times its hits (`multi_hits` or `random_hits`, else one) — is more than that of at least three quarters of
its class's cards that lay any Break** (`Classes.BREAKER_SHARE = 0.75`, `is_breaker`). A card's class is where it is authored
(`Classes.card_class`). Ties never split the band, so a class with many cards at one figure marks none of them by accident.
It reads the card's own figures only — not a talent, rune or stance that adds Break (Pressure Point, Broken Will, Lunge's split,
Overpressure), and an area card counts its Break per enemy, not summed.

Every card it marks (79 of the 233 cards lay Break):

| Class | Cards laying Break | Line (more than ¾) | Breakers (Break a cast) |
|---|---|---|---|
| Warrior | 23 | 40+ | Execute 50, War Stomp 45 (15 ×3), Shatterpoint 40, Shield Slam 40 |
| Mage | 26 | 18+ | Firestorm 48 (8 ×6), Razor Ice 30 (10 ×3), Pyroblast 25, Detonation 20, Arcane Explosion 20 (10 ×2), Arcane Barrage 18 (3 ×6) |
| Cleric | 9 | 20+ | Chastise 20, Breaking Darkness 20 |
| Hunter | 21 | 20+ | Shrapnel Charge 25, Triple Shot 24 (8 ×3), Aimed Volley 24 (8 ×3), Explosive Shot 20, Powershot 20 |

Just under the line: Pommel Strike, Rampage and Hack and Slash (30) for the Warrior; Magic Burst, Ice Lance, Frostbolt, Fireball
and Magic Missiles (15) for the Mage; Smite and Shadowrend (16) for the Cleric; Drumfire (18) for the Hunter.

**Where it shows.** The picks screen's tile, at the right of its tag line, drawn as Break's keyword (violet, bold); and a
**Breaker** line under the damage line of the card's block (`Classes.computed_block`), so the picks screen's detail box, the
Kit panel's hover and the upgrade preview carry it. Not on the fight's ability box or the hero window's card tiles.

## §3 — LONG FUSE MOVES TO BURN's GATE

Long Fuse (*Burn no longer counts down*) stamps every enemy's Burn clock held, whoever lit the Burn. It was an `ENGINE_READ`
row on Overburn, ruled at HE §1 because *Burn is the Pyromancer's*; Burn is shared now, so it moves to `MECHANIC_READ`
(`burn`) exactly as LP moved the Slaughterhouse to Bleed's: rolled, answered from a cache, kept seated and paid only while
someone here builds Burn. Its read site (`_stamp_fk_enemy_runes`) asks `_mech_builds.has("burn")`, and the spawn now derives
`_mech_builds` before the stamp (it was derived just after). A Cryomancer wearing it with a Hunter carrying Choking Smoke holds
every Burn clock; without the Hunter's card, none (`check_lt` §3). **Ember Leap and Pyre Debt stay on Overburn** (they ride its
refund), **Ashfall and Chain Fire on their cards**, **Seared Veins on Bleed**.

## §4 — THE KEYWORDS

`Keywords.FAMILIES` gains two rows. **Burn**: `burn`, `burns`, `burning`, `burned`, in the Burn chip's orange
(`Color(1.0, 0.55, 0.2)`, `STATUS_INFO.burn`). **Break**: `break`, `breaking`, `breaker(s)`, `broken`, in the Broken chip's
violet (`Color(0.8, 0.4, 1.0)`, the colour of the Break float and the meter's start). **Not *breaks***: five of its seven uses
in card text are a shield or a hold breaking (Divine Shield, Mantle, Shatter, Divine Presence, Last Howl); the cost is that
Shatterpoint's *If this hit BREAKS the target* goes undrawn. **One false friend drawn**: Phoenix Rebirth's *Burn the Mage's own
life*. The glossary's **Keywords** entry names the three colours, Burn's gate, Break's absence of one, and the Breaker mark.
The tip is the existing keyword hover (`scripts/rich_tip.gd`): every surface LQ reached draws the new words with no change.

## §5 — CONJUNCTIONS

**Burn is already a first-class ingredient**: Rupture (Burn + Chilled) and Marrowfire (Sunder + Burn). It is an affliction a
cleanse lifts, laid through the status door (`_apply_status` → `_conjoin`), and the draft label already names its conjunctions
on every Burn builder. Nothing was needed; `check_lt` §7 holds it.

**Broken cannot be one as the game is built**, and HU ruled why (`docs/design-rules.md`, *A meter state is not a conjunction
half*): Broken is not a status anyone lays. The Break meter writes its chip straight onto the body (`unit.gd`'s
`add_status("broken", …)` inside `take_hit`), with no applier and no clock of its own (the meter ends it), so the status door
where every conjunction is made never sees it; and a conjunction is one status a cleanse takes whole, so a cleanse would lift a
composed Broken chip and leave the meter broken. Reckoning was re-cut from Ruin + Broken to Ruin + Stunned for this reason (KZ).

**Proposal (NEEDS A RULING item 7) — Break as a trigger, not a half.** A second, small table beside `CONJUNCTIONS`:
`BREAK_CONJUNCTIONS := {composed_id: affliction_id}`. When a body Breaks while it carries that affliction standing alone, the
affliction is turned into the composed status, laid through the ordinary status door with the hero whose blow Broke it as its
source. The Break stays a meter; the result is an ordinary status with a clock and a source, which a cleanse can take whole,
so HU's objection does not arise. The door already exists: every Break passes the one `broken = true` line, which calls
`broke_cb` (LB's Resolve hook). That is the cross-hero blend the design asks for — the Mage lights Burn, the Warrior Breaks the
body, and the Burn becomes something else. Cost: one table, one call at the Break callback, the readout's *forms* line, the
draft label (a card that lays the affliction names the Break recipe), and a gate. **Alternatives**: (b) lay a sourced status
(say *Staggered*) at every Break through the door, for the Broken window, which can then be a half like any affliction — a new
chip on every Break and the same cleanse question again; (c) route the Broken chip itself through the door — HU's objection in
full. Recommended: (a). The rows themselves are content, with the designer.

## §6 — WHO BUILDS, FEEDS AND PAYS OFF BURN AND BREAK, BY CLASS (the gaps)

Burn's lists are gate-held (§1, §3). Break's are read off each card's and rune's text, with the read sites spot-checked
(Execute, Overpower, Sever, Powershot, Suffering in the source); no gate holds them, because nothing in the game reads them.

**Warrior**
- Burn: builds none, feeds on none, no rune. (By design: he owns Bleed and Break.)
- Break, builds: 23 cards lay Break; Breakers Execute, War Stomp, Shatterpoint, Shield Slam. Runes that add to it: Long Watch
  (his Break also lands on a second enemy), Bared Plate (+Break damage, gated on Heavy Plating for its Block price).
- Break, pays off: Execute (a Broken target), Overpower (scales with the meter; holds Broken longer), Sever (cooldown clears on
  a Broken target), Shatterpoint (if its hit Breaks), Guard Change (strikes the enemy nearest to Breaking), Pommel Strike (a
  boss is stunned only once Broken). Runes: Long Blade (Sever's cooldown on ANY Broken enemy); Tithe (party crest: heals off
  the Break a blow lands).

**Mage**
- Burn, builds: Fireball, Flamewave, Immolate, Firestorm, Detonation, Ember Debt, Stoke, Smoulder, Cinderfall, Firedraw, Pyre
  Wake; engine: the Pyromancer core.
- Burn, feeds on: Cinderfall, Firedraw, Pyre Wake, Funeral Pyre, Wildfire, Backdraft, Pyroblast, Detonation, Flamewave, Stoke,
  Slow Burn, Emberkeep. Runes: **Long Fuse** (Burn-gated, pays any hero's Burn), Ember Leap and Pyre Debt (Overburn's refund),
  Ashfall (Funeral Pyre), Chain Fire (Firedraw), Seared Veins (the Mage's own Burn, on a Bleeding body; Bleed-gated).
- Break, builds: 26 cards; Breakers Firestorm, Razor Ice, Pyroblast, Detonation, Arcane Explosion, Arcane Barrage. Arcane
  Cannon and Magi's Wrath add Break per Resonance.
- Break, pays off: Glacial Prison, Cryoclasm, Frostbolt hold a boss only once Broken (a gate, not a payoff). No Mage rune.

**Cleric**
- Burn: builds none, feeds on none, no rune. **The gap the design names** (holy fire, purifying flame).
- Break, builds: 9 cards; Breakers Chastise, Breaking Darkness (which also makes every Break on its target land harder).
- Break, pays off: Suffering (its wound runs longer on a Broken enemy); Bewitch, Mind Flay, Mass Hysteria take a boss only once
  Broken (gates). Vow of Silence keeps his Break landing while his damage is off. No Cleric Break rune.

**Hunter**
- Burn, builds: **Choking Smoke only**. Feeds on none, no rune. **The gap the design names** (fire arrows, burning traps).
- Break, builds: 21 cards; Breakers Shrapnel Charge, Triple Shot, Aimed Volley, Explosive Shot, Powershot. Called Shot cracks
  the bar.
- Break, pays off: Powershot (scales with how full the target's Break bar is); Snare Trap, Counter Time, Summon Aper take a boss
  only once Broken (gates). No Hunter Break rune.

**The gaps, in one place**: Burn has one builder outside the Mage and no feeder or rune outside the Mage; the Cleric has no Burn
at all. Break has payoff runes only for the Warrior (Long Blade) and the party (Tithe); no Mage, Cleric or Hunter rune feeds on
Break, and no rune of any class pays off Burn laid by another hero except Long Fuse.

## §7 — THE CODE

- `scripts/classes.gd` — `MECHANICS`, `MECHANIC_ALWAYS`, Burn's `MECHANIC_CARDS` rows, `MECHANIC_ENGINES.overburn`;
  `BREAKER_SHARE`, `BREAKER_MARK`, `card_class`, `cast_break`, `breakers`, `is_breaker`; the Breaker line in `computed_block`.
- `scripts/keywords.gd` — the Burn and Break families.
- `scripts/runes.gd` — Long Fuse from `ENGINE_READ` to `MECHANIC_READ`; `mechanic_ok` reads `MECHANIC_ALWAYS`.
- `scripts/battle_strike.gd` — Long Fuse's stamp asks `_mech_builds`; `scripts/battle_scene.gd` — `_mech_builds` before the stamp.
- `scripts/map_screen.gd` — the Breaker mark on the picks tile.
- `data/glossary.json` — the Keywords entry.
- Gates: new `check_lt` (56); repaired `check_lp` (§3/§4 ask after Bleed: its bare party's Pyromancer builds Burn now),
  `check_lq` (its counts read every family's colour, not only Bleed's), `check_he` and `check_gv` (Long Fuse leaves the ruled
  engine rows for the mechanic group, LP's way); `run_battery.sh` lists `check_lt`; `baselines.json` row; `pin-manifest.json`
  rebuilt.

## §8 — VERIFICATION

- **Godot's global class cache refreshed first** (the brief): `.godot` and the `*.import` files copied from the
  `event-ossuary` worktree, then `Godot --headless --import`; the cache reads 13 classes, `FightMods` among them; the 226 `.uid`
  files the import wrote were cleaned before staging.
- **`check_lt` 56 / 0.** Five controls, each in a lane copy restored after: Choking Smoke's row deleted (4 reds: §1 table, §2,
  §3 cache), `MECHANIC_ALWAYS` dropped from `mechanic_ok` (§4), Long Fuse's stamp back on Overburn (§3 needle and the builder
  fight's 0 of 3 clocks), Execute's Breaker answer flipped (§5 block), *breaks* added to Break's words (§6). Each red on what it
  injected.
- **Quick tier, one private lane, before the documents** (86 targets): green but `check_lp` (1: the empty-offer sentence read
  *Burn or Bleed*; the sentence now names mechanics in `MECHANICS`' order) and three row movements, each traced:
  `check_parse` 333 → 334 (`check_lt` joins; a stray probe file in the lane read one more and was removed), `test_runes`
  7987 → 7984 (a control with only Long Fuse's move undone read 7987), and, in a subset of the gates outside the quick tier,
  `check_he` 244 → 231 and `check_gv` 1088 → 1083 (Long Fuse's engine arms gave way to one driver check; `check_gv`'s driver
  check now accepts `check_lt` §3 for a Burn rune). `check_kv`, `check_fh`, `check_ek`, `check_id`, `check_ed`, `check_gw`,
  `check_cm` green.
- **The full run, three lanes, on the final tree**: @@FULL@@

## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **Burn's words in orange, Break's in violet** — any card or rune text: the picks screen after an elite, the hero window, the
  fight's ability box, the Peddler's runes. Try a Mage's Fireball (orange) and a Warrior's Charge (violet *Break damage*).
- **The Breaker mark** — the picks screen's card tiles (right end of the tag line) and the detail box / Kit hover (a *Breaker*
  line under the damage line). A Warrior offered Execute or Shield Slam shows it.
- **Long Fuse** (Mage rune) — now offered to any Mage while someone in the party has a Burn card or the Pyromancer core;
  a Hunter's Choking Smoke is enough.
- **The glossary's Keywords entry** — reworded for the three colours.
- No new ability, status or screen.

## FOUND AT LT

1. **Vocabulary**: the design's *Hunter and Cleric as new feeders* means cards that **add** Burn; in the code since LP a card
   that adds a mechanic *builds* it and one that *feeds on* it cashes it in. The machinery is built in the code's words; the
   Hunter's and Cleric's new cards will be builders.
2. **Burn was already a conjunction ingredient** (Rupture, Marrowfire), so *Burn becomes a first-class partner* needed no code.
3. **"Every attack carries pressure"** holds for attacks; 79 of the 233 cards lay Break by their figures (the rest are buffs,
   heals, summons and statuses).
4. **The Pyromancer core does not lay Burn on a strike** as the Volley lays Bleed: it builds through its opening Flamewave and
   pays through Overburn's refund. It is Burn's engine either way.
5. **Detonation lays Burn only on a Perfect**: `check_kv` §2's census knew; a Good-only drive does not.
6. Party picks (PR #19) are not on `origin/class-merge` at `821a32a`, so the mark sits on today's picks screen; the party-picks
   screen reuses `_pk_tile`, so it should carry the mark when it lands (not verified here).

## NEEDS A RULING — LT's OWN CALLS

1. **Long Fuse moved from the Pyromancer core's gate to Burn's builder gate** (§3), overturning its HE §1 row as LP overturned
   the Slaughterhouse's. *Else*: keep it the Pyromancer's. Cost of reversing: one row back in each table, one line at the stamp.
2. **The Breaker threshold** (§2): more than three quarters of the class's Break-laying cards, by the card's own figures — 17
   cards. *Else*: (b) the top quarter with ties in (Warrior 7, Mage 11, Cleric 4, Hunter 6); (c) one absolute line for every
   class (e.g. 25 Break a cast: Warrior 7, Mage 3, Cleric 0, Hunter 1); (d) count an area card's Break over every enemy.
   Recommended: as built. The share is one constant (`BREAKER_SHARE`).
3. **The colours**: Burn orange (the Burn chip's), Break violet (the Broken chip's). *Else*: any colour; one constant each.
4. **The Break words**: not *breaks* (Shatterpoint's *BREAKS* undrawn); Phoenix Rebirth's *Burn the Mage's own life* drawn.
   *Else*: reword those two texts (the designer's words) or add *breaks*.
5. **Who counts as a Burn feeder**: Slow Burn and Emberkeep (through the status they lay), Flamewave and Stoke (they lengthen a
   Burn already lit). No screen reads the feeder list today; it is the gate's and the next rune's.
6. **Where the mark shows**: the picks tile and the block (picks detail, Kit hover, upgrade preview). *Else*: also the fight's
   ability box and the hero window's tiles.
7. **Break in the conjunctions** (§5): recommended (a) Break as a trigger (`BREAK_CONJUNCTIONS`, at the Break callback);
   alternatives (b) a sourced *Staggered* status, (c) Broken through the door (HU's objection). Nothing built.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

None. `check_lp` §3/§4 narrowed from *builds nothing* / *builds exactly Bleed* to *builds Bleed or not*, the question that
gate owns; `check_lt` §2 asks the Burn half.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a code branch with the designer's verification: the quick tier during the work, one full run in
   three lanes at the end; one new gate, `check_lt`.
2. **What was decided, and what is out of scope** — `design/draft-and-builds.md` §4 with *Decided 21 Dec*, built as machinery
   (§1–§5). **Out of scope at LT**: every new Burn or Break card, rune and conjunction (content, with the designer one at a
   time), every figure, and the rest of `design/draft-and-builds.md` §1–§3.
3. **What this was written from** — the designer's brief in the session of 21 Dec and `design/draft-and-builds.md` §4;
   `origin/class-merge` at `821a32a`.
4. **The open questions** — LT's NEEDS A RULING items 1–7; the Hunter's and Cleric's Burn cards, and the first Break payoff
   runes outside the Warrior, as content.
