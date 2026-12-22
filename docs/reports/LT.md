# Batch LT — The Eight Shared Mechanics (Burn and Break first)

Branch `feat/shared-burn-break`. Cut from `origin/class-merge` at `821a32a`, then **rebased onto `feat/party-picks`** (PR #19,
`e2698f7`) for the scope change, so the offer-side work sits on party picks' offer code; no pull request opens until party
picks has merged and this branch is rebased onto `class-merge`. Two briefs, both the designer's, 21 Dec:

- **The first**: build `design/draft-and-builds.md` §4 for Burn and Break as machinery only — Burn on Bleed's machinery, Break
  in the keyword system with no builder gate and a Breaker mark, both in the conjunction system or an explanation why not —
  and list per class what builds, feeds and pays off each (§1–§8 below).
- **The scope change**: §4 now defines **eight** shared mechanics (Bleed, Burn, Poison, Crit, Multi-hit, Retaliation, Ward,
  Renewal), each class leaning into two, dipping into two, closed to four. Keep Burn and Break and widen: the structure as a
  standing rule, Bleed's machinery for all eight, access enforced at the offer, Break escalation and Broken's crit removed,
  the work on party picks' offer code, and an 8 × 4 count against the targets (§9–§13).

## IN PLAIN WORDS

- **All eight mechanics now run on Bleed's machinery.** The game knows, for each, which cards and runes build it, which feed on
  it, and which core runes are its engines (six of the eight have one). Each has its own keyword colour.
- **A class is never offered a card or rune for a mechanic it has no access to.** Today that withholds seven cards and two runes
  that already exist (§11): for example the Warrior's Pommel Strike (a Crit card; the Warrior has no Crit) and the Hunter's
  Salve and Spirit Bond (Renewal; the Hunter has none).
- **A payoff nobody can use yet is shown, labelled, instead of hidden.** In party picks a pure payoff card (one that feeds on a
  mechanic and builds none) or a payoff rune that reads a mechanic whoever laid it (`MECHANIC_READ`: four Bleed runes and Long
  Fuse), while nobody in the party builds it, is offered labelled *Needs: a Burn builder* (or whichever), at most one such entry per offer as
  with *Needs: Berserker core*, and sits out of fights until someone builds it.
- **Break escalates and no longer helps crits.** Each time the same enemy is Broken in a fight, its meter needs half its
  starting size more (100, 150, 200 …), shown on its bar as *(+50%)*. Broken no longer gives +25% crit chance; nothing else
  relied on it (§12).
- **Burn, Break and the Breaker mark** are as first built (§1–§6). **Break stays out of conjunctions entirely**: the
  designer declined the trigger proposal on 21 Dec (§5).
- **Nothing new was authored**: no card, rune, conjunction or figure. The 8 × 4 table (§10) shows where each class is short of
  the targets.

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

**The proposal this section made — Break as a conjunction *trigger* (a Break turning a standing affliction into a composed
status) — was declined by the designer on 21 Dec** (`design/draft-and-builds.md` §4, *Outside the eight*): Break stays out of
conjunctions entirely, neither half nor trigger. Nothing was built for it; `check_lt` §7 holds that no row names Broken and that
Broken is never laid through the status door. The ruling is in `docs/design-rules.md` (*The build structure*).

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
- **The full run, three lanes, on the tree at `f5e3122`** (228 targets, then `check_de`): every suite, every other gate, the
  three harness gates and the two scenes green; `check_de` 934 / 4, all four from Long Fuse's move, in three gates the quick
  tier does not run and my reader census missed. `check_gx` 1432 / 2 (§1's two population counts, 41 gated and 44 ungated,
  are 40 and 45 now), `check_hf` 342 / 1 (§0's ruled rune rows are four), and `check_gp` 477 → 466 with no failure (Long Fuse
  is offered on another condition, so §4's seeded run drew another road: 110 draft screens, not 114). **A two-armed control**,
  the same tree with only Long Fuse's move undone in two lanes, read `check_gp` 477 / 0 and `check_gx` 1461, with the new
  count lines red there. The three gates now carry LT's counts (`check_gx` 40 and 45, `check_hf` four rows) and the two rows
  moved (`check_gp` 466, `check_gx` 1432). They were rerun on the repaired tree with the gates that read gates:
  `check_gx` 1432 / 0, `check_hf` 342 / 0, `check_gv` 1083 / 0, `check_ed` 18 / 0, `check_ea` 396 / 0, `check_ek` 47 / 0, `check_parse` 334 / 0. No second full run: the tree after the run differs from it only in those two gates and `baselines.json`, and the rule (one full run on the final tree, none more when it is clean) does not cover a run whose reds were repaired. A second full run is the designer's to ask for.

## §9 — THE EIGHT ON BLEED's MACHINERY (the scope change)

**The structure is a standing rule** in `docs/design-rules.md`, *The build structure: eight shared mechanics*: the three kinds,
the grid, what lean, dip and no access mean, Break and the class tools outside the eight, and hybrid titles (`RULED, NOT BUILT`).

**The tables** (`scripts/classes.gd`): `MECHANICS` (the eight and Break), `MECHANIC_KIND`, `MECHANIC_ACCESS` (the designer's grid),
`MECHANIC_CARDS` (every card that builds or feeds on one), `MECHANIC_ENGINES` (the cores that build one);
`scripts/runes.gd`: `RUNE_MECHANICS` beside LP's `MECHANIC_READ`. **How each was measured** (`check_lt` §9 holds every row):

| Mechanic | Builder: a card that … | Measured by |
|---|---|---|
| Bleed | raises an enemy's Bleed meter or opens a bleedout | `check_lp` §1's cast census (LP) |
| Burn | lays Burn on an enemy that lacked it | `check_kv` §2's cast census (`conj_feeds`) |
| Poison | lays Poison on an enemy that lacked it; or coats later attacks (Venom Coating) | the same census, and the coat's read site |
| Crit | carries its own crit chance or forces a crit outside a Perfect press | the crit roll's read sites |
| Multi-hit | strikes two or more times (`multi_hits` / `random_hits`, not an area) | the corpus's figures |
| Retaliation | leaves a hero wearing a strike-back status (*retaliate*, *feigned_guard*, *cons_ground*, *tripwire*) | casting every card |
| Ward | leaves a hero wearing a barrier, a Mana Shield or Vespers | casting every card, clean and burning boards; Alms at its read site |
| Renewal | leaves a hero wearing a status that heals each turn (*renewal*, *bulwark*, *salve*, *spirit_heal*) | casting every card; Resurrection's renewal at its read site |

`check_lt` §9 casts all 233 cards by class in three fixtures at Good, first on a clean board and then on a burning one (218
castable; the 15 never castable there are printed: summons, finishers and cards that need a state the fixture lacks). The cast
census was first run as a probe with Good and Perfect, clean and primed boards (`save-backups/LT-work/census2.json`). No boon
card lays its boon only at Perfect, so the gate casts Good alone. **Retaliation's statuses were confirmed by the probe striking
the caster's party after each cast**: exactly these four cards' enemies lost health striking.
**A feeder** is a card whose own effect reads the mechanic already standing: Bleed's three (LP), Burn's twelve (§1), and
Ward's one, Aegis Reversal, which spends a Divine Shield. Poison, Crit, Multi-hit, Retaliation and Renewal have no feeder card
today; their payoffs are runes.

**The engines** (`MECHANIC_ENGINES`): Volley → Bleed (its arrows on every strike), Overburn → Burn (its opening Flamewave),
Trapper → Poison (its barb poisons whoever strikes the Survivalist), Lethal Aim → Crit (Focus is crit chance at the roll),
Permafrost → Multi-hit (its opening Razor Ice strikes three times), Conviction → Ward (its opening Divine Shield).

**The payoffs, labelled** (party picks' offer): a card that feeds on a mechanic and builds none, or a `MECHANIC_READ` rune,
offered while nobody in the party builds what it feeds on, enters the offer as a *needs* entry. It shares party picks' rule of
at most one such entry an offer, and carries *Needs: a Burn builder* (*Needs: a Bleed or Burn builder* for a card that feeds on
two). A card taken that way sits out of every fight until someone builds it (`Run.seated_ability_names`), with its own
sentence in the hero window. `party_builds` reads the cards the cores seat (`_engine_seated_names`), so the gate cannot ask
itself: a payoff card builds nothing. A rune that waits on a core *and* on a builder is not offered (one label an entry).

**The keywords** (`scripts/keywords.gd`): Poison green, Crit gold, Multi-hit blue (*multi-hit*, and a strike count *×2*–*×9*),
Retaliation pink (*retaliate*, *riposte*, *thorns*, *strikes back*), Ward cyan (*ward*, *shield*, *barrier*, *absorb*), Renewal
sea green (*renewal*, *heals over time*, *regenerates*). The glossary's Keywords entry names all eight.

## §10 — THE EIGHT × FOUR, AGAINST THE TARGETS

Counts of existing content per class. **b** builds, **f** feeds on it (a card that builds and feeds counts once, as b). Runes
are the class's own (`scope: class:…`); the one party-wide rune is Tithe (Break). **Targets** (`design/draft-and-builds.md`
§4): lean — 4–6 abilities, 2–3 runes, at least one core; dip — 1–2 abilities, 1 rune, no core; no access — none.

| Mechanic | Warrior | Mage | Cleric | Hunter |
|---|---|---|---|---|
| **Bleed** | **lean**: 4b 2f · runes 2f · no core | none: rune 1f (Seared Veins) | none: rune 1f (Red Sacrament) | **dip**: 6b · rune 1f · core (Volley) |
| **Burn** | none | **lean**: 11b 6f · runes 6f · core (Overburn) | none | **dip**: 1b (Choking Smoke) |
| **Poison** | none | none | **dip**: nothing | **lean**: 6b · runes 2b 1f · core (Trapper) |
| **Crit** | none: 1b (Pommel Strike) | **dip**: 1b (Ice Lance) · rune 1f (Overflow) | none | **lean**: 1b (Hold Breath) · runes 1b 1f · core (Lethal Aim) |
| **Multi-hit** | **dip**: 4b · rune 1b (Butcher's Bill) | **lean**: 5b · rune 1b · core (Permafrost) | none | none: 3b (Aimed Volley, Drumfire, Triple Shot) |
| **Retaliation** | **lean**: 2b · rune 1b (Mirror Guard) · no core | none | **dip**: 1b (Consecrated Ground) | none: 1b (Tripwire) |
| **Ward** | none | **dip**: 3b · runes 1b 1f | **lean**: 4b 1f · runes 2b 2f · core (Conviction) | none |
| **Renewal** | **dip**: nothing | none | **lean**: 4b · no rune · no core | none: 2b (Salve, Spirit Bond) |
| *Break* | all: runes 2b 1f, Breakers (§2) | all: Breakers | all: Breakers | all: Breakers · party: Tithe (1f) |

**Against the targets, the gaps** (content for the designer, one at a time; none authored here):
- **Lean short of 4–6 abilities**: Warrior Retaliation (2), Hunter Crit (1).
- **Lean short of 2–3 runes**: Warrior Retaliation (1), Mage Multi-hit (1), Cleric Renewal (0).
- **Lean with no core**: Warrior Bleed, Warrior Retaliation, Cleric Renewal.
- **Dip with nothing**: Cleric Poison, Warrior Renewal; dips with no rune: Hunter Burn, Cleric Retaliation.
- **Over the lean range**: Mage Burn (11 builders + 6 feeders, 6 runes). **Over the dip range**: Hunter Bleed (6), Warrior
  Multi-hit (4), Mage Ward (3).
- **A core on a dip**: Volley builds Bleed for the Hunter (dip: no core). It is existing content; the access rule asks the offer,
  not a core's side effect.
- **Crest runes** (1–2 per mechanic, party-wide): none for any of the eight; Tithe is Break's.
- **Density** (≈ 15–20 pieces a mechanic; cards, runes and cores, closed ones included): Burn 25, Bleed 18, Ward 15,
  Multi-hit 15 (3 of them the Hunter's, closed), Poison 10, Crit 7 (1 closed), Renewal 6 (2 closed), Retaliation 5 (1 closed).

## §11 — ACCESS, ENFORCED AT THE OFFER; WHAT FALLS OUTSIDE IT

`Classes.offer_ok_for_class(class, card)` and `Runes.offer_ok_for_class(class, id)`. A card or rune that builds or feeds on any
mechanic closed to its own class is refused. The card check sits inside `Classes.offerable`, which every card door calls (party
picks, the drafts, the boss offer; an event's card reward is a party draft). The rune check sits inside `Runes.eligible_ids`,
which every rune door calls (party picks, fight drops, the Peddler, grants); `locked_by_mechanic`, the empty offer's reason,
skips closed runes so it never names one. The debug grant (`debug_grant_all`) is no offer and still grants everything. A party-wide rune asks no class. Kit and opening cards, and cards already
held, are not offers, so nothing a hero carries is taken away. `check_lt` §9 holds that no door offers any of these to any seat.

**Existing content outside its class's access**, never offered from LT on (its kit copies, if any, stay):
- **Warrior**: Pommel Strike (Crit).
- **Hunter**: Aimed Volley, Drumfire, Triple Shot (Multi-hit); Tripwire (Retaliation); Salve, Spirit Bond (Renewal).
- **Mage**: the rune Seared Veins (feeds on Bleed as well as Burn).
- **Cleric**: the rune Red Sacrament (feeds on Bleed).

**Two of them are carried anyway**: Pommel Strike is a card of the Warrior's class kit (`CLASS_KITS`), so every Warrior opens
with it, and Spirit Bond and Triple Shot sit in the Hunter's zone-boss pool (`Classes.boss_pool`, every Hunter core's `SPEC_POOLS`
together), which the boss offer filters through `Classes.offerable` and so no longer offers; the pool keeps its other cards. In all the Hunter's draft pools lose four cards (Aimed Volley and Drumfire to Multi-hit, Tripwire, Salve), and his boss pool two
(Spirit Bond, Triple Shot). That is the grid as ruled. The alternative is to read *Multi-hit* off
the Hunter's arrows (*×3* volleys as a class tool, as a Perfect press is). NEEDS A RULING item 9.

## §12 — BREAK ESCALATES; BROKEN GIVES NO CRIT

**Escalation** (`scripts/unit.gd`): an enemy's meter size before its first Break is kept (`stability_start`). Each Break counts
(`breaks_this_fight`), and on recovery the meter becomes `stability_start + round(stability_start × 0.5 × breaks)`: 100, then
150, 200, 250. This is the design's *starting value, cumulative*. A new fight builds new units, so the count is per fight. The
bar reads *Break 0/150 (+50%)*. **Heroes do not escalate**: the design speaks of enemies; NEEDS A RULING item 10.
`check_lt` §9 breaks an enemy three times and a hero once.

**The trim**: the +25% crit chance against a Broken target is gone from the three crit rolls (the strike loop, the ghost's
hit, the companion's hit) and from every text: the Broken chip, the glossary's Broken, Break and Crit entries,
`docs/master.html` and `docs/combat-rules.md` (a standing rule there). **What relied on it**: no card, rune or talent read it.
It was named only in those texts and in four `check_ij` pins, which now pin the escalation instead. The bots still prefer a
Broken target (it still loses 30% armor and its turn).

## §13 — THE CODE, WIDENED

- `scripts/classes.gd` — `MECHANICS` (nine), `MECHANIC_KIND`, `MECHANIC_ACCESS`, the eight's `MECHANIC_CARDS` rows,
  `MECHANIC_ENGINES` (six); `mechanic_access`, `card_mechanics`, `mechanics_closed_to`, `offer_ok_for_class`,
  `card_waits_on_mechanic`, `mechanic_needs_label`; `offerable` asks access.
- `scripts/runes.gd` — `RUNE_MECHANICS`, `rune_mechanics`, `offer_ok_for_class`; `eligible_ids` asks access and lists a rune
  waiting on a builder as `waiting`; `locked_by_mechanic` skips closed runes.
- `scripts/run_state.gd` — `party_draft_cards` refuses closed cards and moves a waiting payoff to *needs*;
  `party_pick_mechanic_needs`, `party_pick_needs_label` (*Needs: a … builder*); `seated_ability_names` sits a waiting payoff
  out, over `_engine_seated_names` (what `party_builds` reads); `sitting_out_names`; `sits_out_note`'s builder sentence.
- `scripts/map_screen.gd` — the party-picks detail's builder sentence. `scripts/run_sim.gd` — the sim's pick skips any labelled
  entry.
- `scripts/unit.gd` — Break escalation and its bar; `scripts/battle_cast.gd`, `scripts/battle_strike.gd` — Broken's crit term
  removed. `scripts/keywords.gd` — six families.
- `data/glossary.json` — Keywords (the eight), Broken, Break, Crit.
- Gates: `check_lt` §9 (24 checks, loops counted); `check_lp` §4 re-pointed from Seared Veins to Pale Prey (the Mage has no Bleed now);
  `check_lq` §2 reads every row of the eight; `check_ij` four pins out, two in.

## §14 — VERIFICATION OF THE WIDENING

- **`check_lt` 80 / 0** (§9: 24 checks), 55 s. **A control** in a lane copy with three faults injected went red on each, each by
  its own text: Salve's Renewal row deleted (§9: *the table's renewal builders … the census's* names Salve), the access
  question taken out of `Classes.offerable` (§9: *a door offers what is closed*: Pommel Strike, Aimed Volley, Drumfire,
  Triple Shot, Tripwire), `BREAK_ESCALATION` 0 (§9: *[100, 100, 100], wanted [150, 200, 250]*).
- **Quick tier, one private lane** (86 targets), then each red traced and its gate repaired, all to the access rule or the
  crit trim. **The Hunter's no-engine offer fell 35 → 31** under `suite_fixture.gd`'s floor, read by nine suites (bo, bp, bq,
  br, bt–bw, cb, cd, ce, cp): Aimed Volley, Drumfire, Tripwire and Salve are closed to him; the floor moves to the reading,
  31. `test_batch_bq` and `test_batch_br` §4 read his class-wide shelf as the cards open to him (5 of 6). `test_runes`
  (8 reds: Seared Veins and Red Sacrament no longer reach their classes) now holds a closed rune unrolled, as it holds a
  retired one. `check_it` read Pommel Strike's figure at the crit line LT rewrote; its needle follows it.
- **The older gates outside the quick tier that read offers or crits** (16, in a second lane): `check_gp` §2b (the Hunter's
  four closed cards expected offered) and `check_gv` §3 (Seared Veins and Red Sacrament expected in the Mage's and Cleric's
  bare offers) repaired to ask access. `check_ij`, `check_gx`, `check_hf`, `check_he`, `check_fd`, `check_ed`, `check_ea`,
  `check_ek`, `check_gw`, `check_id`, `check_kv`, `check_hz`, `check_fm`, `check_hr` green.
- **Rows moved**: `check_lt` 56 → 80, `check_lp` 70 → 71 (both their own new checks); `check_gp` 402 → 401. A control on party
  picks' tip read 402 / 0 with 45 draft screens. On this tree Broken's crit is gone from the seeded fight, so §4 draws another
  road: 41 screens, one check fewer, no failure.
- **Every red target rerun on the repaired tree**: green. A fresh reader checked §9–§13 against the code: every count in §10
  recounted exactly. It found four wrong claims, all corrected: master.html's three remaining Broken-crit lines, the
  Hunter's lost-card count, the summary's *any feeder rune is labelled* (only `MECHANIC_READ`'s five are), and *the Peddler
  offers cards* (it sells runes).
- **The rebase onto `class-merge`** (after party picks, PR #19, and the Oath-Stone, PR #16; base `d57e5d8`): LT's three
  commits were squashed into one and replayed. The game code merged with no conflict. The conflicts were the docs (stamp, state
  line, changelog and design-notes entries, each kept on both sides, LT's newest), `run_battery.sh`'s gate list, `baselines.json`
  (`check_parse` 344 → 345, `check_lt.gd` itself) and the pin manifest (rebuilt). The quick tier on the rebased tree found one red,
  `test_batch_bx` §4b: master.html's new line said *nobody in the party*, and that word is retired from player text. It now
  says *no hero*.
- **The full run in three lanes** on the rebased tree (235 targets, 31 min, shared with another session's battery): four
  gates red, each a reader of what the widening changed, and each repaired to the access rule or the escalation:
  - `check_es` §2: the Mage's three Seared Veins and the Cleric's three Red Sacrament were *in scope, not offered, and say
    nothing about why*. A rune closed by access is withheld for a written reason, as a retired one is.
  - `check_gs` §2: *a Hunter holding no engine is not offered Tripwire*. Tripwire is Retaliation, closed to him, so the door is
    held to offer it to nobody.
  - `check_hc` §5: the Beastmaster's stored pet triple (Bestial Wrath, Spirit Bond, Primal Surge) is answered through the offer's
    door, which now drops Spirit Bond (Renewal). The answer is read against the triple minus it. A new check says access closes
    exactly that one card: **83 → 84**.
  - `check_jb` §2c: Fractured beside escalation. An enemy Broken once stands up to a 150 meter, and Fractured leaves it one
    short of that (149), not of the old 100. The gate read its want before the recovery; it now reads the meter the body
    stands up to (NEEDS A RULING 15).

  The four, rerun in a lane with `check_ed`, `check_ea`, `check_gw`, `check_ek` and `check_parse`, are green. Every other target
  matched its baseline. The repairs touched only those four gates and one baseline row, so no second full run was taken.
- **Rebased once more** onto `class-merge` at `9b969e9`, after the Stranger walk-on fix (PR #25), which touched no file LT
  reads. Only the docs conflicted (stamp, changelog and design-notes entries, kept on both sides). Quick tier: 367 checks, 0
  failures.

## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **Burn's words in orange, Break's in violet** — any card or rune text: the picks screen after an elite, the hero window, the
  fight's ability box, the Peddler's runes. Try a Mage's Fireball (orange) and a Warrior's Charge (violet *Break damage*).
- **The Breaker mark** — the picks screen's card tiles (right end of the tag line) and the detail box / Kit hover (a *Breaker*
  line under the damage line). A Warrior offered Execute or Shield Slam shows it.
- **Long Fuse** (Mage rune) — now offered to any Mage while someone in the party has a Burn card or the Pyromancer core;
  a Hunter's Choking Smoke is enough.
- **The six new keyword colours** — Poison green (a Hunter's Snare Trap), Crit gold (Hold Breath), Multi-hit blue, Retaliation
  pink (the Warrior's Retaliation), Ward cyan (the Cleric's Divine Shield, the Mage's Mana Shield), Renewal sea green (the
  Cleric's Renewal). Anywhere Bleed's red shows.
- **The builder label** — party picks: a payoff whose mechanic nobody in the party builds shows *Needs: a Burn builder* (at
  most one labelled entry an offer). Taken, it sits out with a sentence in the hero window until someone builds it. Easiest
  to see with a party whose Mage is not a Pyromancer and holds no Burn card: Wildfire or Backdraft.
- **Fewer cards offered** — the Warrior is never offered Pommel Strike, the Hunter never Aimed Volley, Drumfire, Triple Shot,
  Tripwire, Salve or Spirit Bond; the Mage never Seared Veins, the Cleric never Red Sacrament.
- **The Break bar** — an enemy Broken a second time in a fight reads *Break 0/150 (+50%)*, then *0/200 (+100%)*.
- **Broken** — its chip, the glossary and master no longer promise +25% crit.
- **The glossary's Keywords entry** — the eight, the label, and Break.
- No new ability, rune, status or screen.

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
6. **Three gates outside the quick tier still counted Long Fuse as a ruled engine row** (`check_gx`, `check_hf`, and
   `check_gp`'s seeded road). The census of `ENGINE_READ`'s readers before the run found `check_he` and `check_gv` and not
   these. The full run found them (§8).
7. Party picks (PR #19) were not on `origin/class-merge` at `821a32a`; the branch was rebased onto it for the scope change, and
   the Breaker mark now sits on party picks' `_pk_tile` (its tile width `w`, not the old `PK_TILE_W`).
8. **A status named Ward already exists** (it halves Break damage taken), and *Ward* is now also a shared mechanic, drawn cyan
   where its words appear. The two meanings share a word on screen.
9. **The Volley core builds Bleed for the Hunter, whose Bleed is a dip** (the targets give a dip no core). It is existing
   content, and the access rule asks only the offer.
10. **The first brief's §5 proposal (Break as a conjunction trigger) was declined** by the designer the same day; nothing of it
   was built.
11. **No feeder card exists for Poison, Crit, Multi-hit, Retaliation or Renewal**: their payoffs, where any exist, are runes,
   and a rune that rides a card or an engine is already gated by that.
12. **`check_lp` §4 drove its rune gate through Seared Veins**, which the Mage can no longer be offered; it is re-pointed to the
   Hunter's Pale Prey, with a new check that Seared Veins is never offered to a Mage.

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
7. ~~**Break in the conjunctions**~~ — **closed**: declined by the designer, 21 Dec (Break stays out of conjunctions).
8. **The six colours** (§9): Poison green, Crit gold, Multi-hit blue, Retaliation pink, Ward cyan, Renewal sea green. *Else*:
   any colour; one constant each in `scripts/keywords.gd`.
9. **The Hunter's Multi-hit cards are closed** (§11): Aimed Volley, Drumfire and Triple Shot strike three times, so they read as
   Multi-hit, which the Hunter has no access to. *Else*: treat the Hunter's volleys as a class tool (as a Perfect press's crit
   is), leaving them offerable. Cost of reversing: one exception in `card_mechanics`. The same question for Tripwire, Salve and
   Spirit Bond and the Warrior's Pommel Strike.
10. **Heroes' Break meters do not escalate** (§12): the design names enemies. *Else*: one condition in `take_hit`.
11. **The builder label's words** — *Needs: a Burn builder*, beside party picks' *Needs: Berserker core*, sharing its at-most-one
   rule. *Else*: separate allowances, or other words.
12. **The keyword words** (§9): *shield* and *barrier* draw as Ward, *×3* as Multi-hit, *strikes back* as Retaliation, *heals
   over time* as Renewal. Twenty-four rows of the tables say no word of their own mechanic (`check_lq`'s `NO_WORD`: most Multi-hit
   cards, whose count is drawn in the block, and the boons whose text names the status, *Bulwark*, *Salve*). Rewording them is
   the designer's.
13. **How runes were classed** (`RUNE_MECHANICS`): by hand, at each rune's read site. Only `MECHANIC_READ`'s rows (payoffs that
   read a mechanic whoever laid it) wait on a builder; a rune that rides a card or a core is gated by that card or core. Seared
   Veins counts as feeding Bleed too, which closes it to the Mage.
14. **What counts as building Crit**: a card's own crit chance or a forced crit (Pommel Strike, Ice Lance on a Frozen body, Hold
   Breath). A Perfect press's crit and talents are class tools. Pack's Aguila (+10% party crit) is not recorded.
15. **Fractured beside escalation**: an enemy under Fractured (*its meter does not empty; any Break damage Breaks it again*)
   stands up from its first Break to the escalated meter (150) at 149, one short of it, so the card's words still hold. The
   alternative is to keep its old 99 against the bigger meter, which needs 51 more Break and contradicts the card's text.
   Reversing it is a line in `recover_from_break`.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

None. `check_lp` §3/§4 narrowed from *builds nothing* / *builds exactly Bleed* to *builds Bleed or not*, the question that
gate owns; `check_lt` §2 asks the Burn half.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a code branch with the designer's verification: the quick tier during the work, one full run in
   three lanes at the end, on the tree rebased onto `class-merge` after party picks (PR #19), the Oath-Stone (PR #16) and the
   Stranger walk-on fix (PR #25); one new
   gate, `check_lt`; four older gates repaired after the full run (§14).
2. **What was decided, and what is out of scope** — `design/draft-and-builds.md` §4 (the eight, decided 21 Dec), built as
   machinery (§1–§13). **Out of scope at LT**: every new card, rune, core and conjunction for any of the eight (content, with
   the designer, one at a time — §10 lists where each class is short), every figure, hybrid titles (`RULED, NOT BUILT`), and
   the rest of `design/draft-and-builds.md`.
3. **What this was written from** — the designer's two briefs in the session of 21 Dec and `design/draft-and-builds.md` §4;
   `origin/class-merge` at `821a32a`, then `feat/party-picks` at `e2698f7`, then `class-merge` at `d57e5d8` and `9b969e9`.
4. **The open questions** — LT's NEEDS A RULING items 1–6 and 8–15; the gaps of §10 as content; the playtest note (count Breaks
   a fight, and whether an enemy is Broken twice before it acts).
