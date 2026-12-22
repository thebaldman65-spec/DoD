# Batch LU — The Eight Shared Mechanics, Class Access, Break's Escalation

Branch `feat/shared-mechanics`, cut from `feat/shared-burn-break` (LT, `f5e3122`) and rebased onto `feat/party-picks`, which
rewrites the offer system; once party picks merged (PR #19, then the Oath-Stone, PR #16), rebased onto `class-merge` (`d57e5d8`). The brief: the designer's rulings on LT (items 1–6 accepted as built; item 7 declined — Break stays
out of the conjunctions, as neither an ingredient nor a trigger); widen LT's machinery to all eight mechanics of
`design/draft-and-builds.md` §4; enforce class access; make each repeat Break of the same enemy cost 50% more pressure; take
Broken's +25% crit away; write the structure as a standing rule; machinery only, with a table of what exists against the
targets.

## IN PLAIN WORDS

- **Eight shared mechanics now have the same machinery Bleed and Burn had**: Bleed, Burn, Poison, Crit, Multi-hit,
  Retaliation, Ward and Renewal. The game knows which cards and runes **build** each (put it on the board), which **feed**
  on it (do more when it is there), and which core runes are its engine. Each has a keyword colour.
- **Each class leans into two mechanics and dips into two** (the design's table). A class is **never offered** a card or a
  rune for a mechanic outside its four: the Hunter's pool now holds back eight cards (five Multi-hit, two Renewal, one
  Retaliation), the Warrior's one (Interpose), the Cleric's one (Anointing). The Mage loses nothing.
- **Break gets harder each time**: an enemy's Break meter grows by half its starting size each time it Breaks in a fight
  (100 → 150 → 200 → 250), and the bar shows the grown size. Heroes' meters do not grow. A new fight starts fresh.
- **Broken no longer gives +25% crit chance.** It still costs the turn, 30% armor, and Block and parry.
- **Break stays out of the conjunctions entirely** (LT item 7 declined), now written in the design rules beside the meter rule.
- **Nothing new was authored**: no card, rune, conjunction or figure. §5 is the table of what exists, against the targets.

## §1 — THE EIGHT, ON BLEED's MACHINERY

`Classes.MECHANICS` holds the eight and Break; `Classes.MECHANIC_KINDS` is the eight alone (Break is never gated and never
withheld). Every mechanic has the four tables Bleed and Burn had: `MECHANIC_CARDS` (a card's *builds* and *feeds*),
`MECHANIC_ENGINES` (a core rune that builds it), `Runes.MECHANIC_READ` (a payoff rune that waits on a builder, through
`Runes.mechanic_ok`), and a keyword family. Two new tables: `Runes.MECHANIC_RUNES` (a rune that builds or feeds a mechanic, for
access and for the count) and `Classes.MECHANIC_ENGINE_FEEDS` (a core that feeds one: Conviction feeds Ward).

**How each mechanic's builders were found** — by what the cards do, measured by `check_lu` §1, which casts all 233 cards at
Good and Perfect (the Warrior in both guards) on a clean board:

| Mechanic | A builder is a card that… | Measured how |
|---|---|---|
| Poison | lays Poison on an enemy | `conj_feeds`' census (`check_kv` §2), plus Venom Coating (its coated attacks lay it) |
| Crit | raises its own strike's crit chance at an ordinary press | the strike loop's crit block, by name (`CRIT_CARD_SITES`): Pommel Strike, Ice Lance, Hold Breath, Summon Aguila |
| Multi-hit | strikes twice or more | its own figures (`multi_hits`, `random_hits` ≥ 2), each landing 2+ hits on one body; plus four arms that strike again (Precision Strike's aggressive guard, Berserk, Kill Command, Arcane Arrows) |
| Retaliation | makes a strike on the caster hurt the striker | after the cast, each foe strikes the caster: Retaliation, Feint, Turn the Blade, Consecrated Ground, Penance, Tripwire (the Warrior struck plain, Blocked and Parried) |
| Ward | lays a hero status that eats a blow | `barrier`, `shield_charges` (Interpose), `vespers` — each proved by a blow it eats or Blocks |
| Renewal | lays a hero status that heals at the turn's start | `renewal`, `consecration`, `battle_trance`, `bulwark`, `salve`, `spirit_heal` — each read at `_run_battle`'s heal |

Feeders, at their read sites: Crossfire (Crit), Arcane Echo and Anointing (Multi-hit), Aegis Reversal (Ward). Payoff runes, at
theirs: Long Poison (Poison), Detonating Ward (Ward), Burning Ground (Renewal). Cores: Trapper builds Poison, Lethal Aim and
Resonance Crit, Cast Echo and Ambusher Multi-hit; Conviction feeds Ward.

**Cards the census board cannot cast** (31; their rows are read, not measured): the summons, Execute, the Pyromancer's
Burn-consumers, the Cryomancer's Hold cards, Death Ray, Resurrection, Aegis Reversal, Transference, Requiem and the
Beastmaster's companion cards. Three boon rows rest on reading: Resurrection (needs a fallen hero), Spirit Bond (a companion),
Funeral Pyre (a Burn to consume).

## §2 — ACCESS

`Classes.CLASS_ACCESS` is the design's *By class* table: Warrior leans Bleed and Retaliation, dips Multi-hit and Renewal; Mage
leans Burn and Multi-hit, dips Crit and Ward; Cleric leans Ward and Renewal, dips Poison and Retaliation; Hunter leans Poison
and Crit, dips Bleed and Burn. Each mechanic has one leaning class and one dipping class.

**Every door asks**: a card is offered only if no mechanic it builds or feeds lies outside its class's access
(`Classes.access_ok`, inside `Classes.offerable`, which every draft, boss pick and party pick goes through); a rune likewise
(`Runes.access_ok`, inside `Runes.eligible_ids`, which every rune roll goes through); and the party pick re-asks both at the
answer (`Run.party_pick_choice`), as FD's rule asks. A party-scope rune is always the party's. Break is never out of access.

**What the doors now hold back** (`check_lu` §3 prints it):

| Class | Pool | Held back |
|---|---|---|
| Warrior | 54 | Interpose (Ward) |
| Mage | 60 | — |
| Cleric | 52 | Anointing (Multi-hit) |
| Hunter | 57 | Kill Command, Drumfire, Aimed Volley, Arcane Arrows, Triple Shot (Multi-hit); Salve, Spirit Bond (Renewal); Tripwire (Retaliation) |

Runes held back: the Rune of the Ambusher (Hunter core; Multi-hit), Red Sacrament (Cleric; feeds Bleed), Seared Veins (Mage;
feeds Bleed — and Burn, which the Mage has).

## §3 — CONTENT OUTSIDE ITS CLASS's ACCESS

Everything below exists today and builds or feeds a mechanic its class has no access to. The offered ones are now held back
(§2); the **kit** ones are still held (a kit is not offered, so no door withholds it):

| Content | Class | Mechanic | Now |
|---|---|---|---|
| Pommel Strike | Warrior | Crit | **kit card**, still held |
| Interpose | Warrior | Ward | held back |
| Anointing | Cleric | Multi-hit (feeds) | held back |
| Aimed Volley, Drumfire, Triple Shot, Arcane Arrows | Hunter | Multi-hit | held back |
| Kill Command | Hunter | Multi-hit (and Bleed, in access) | held back |
| Tripwire | Hunter | Retaliation | held back |
| Salve, Spirit Bond | Hunter | Renewal | held back |
| Rune of the Ambusher | Hunter (core) | Multi-hit | held back |
| Red Sacrament | Cleric (rune) | Bleed | held back |
| Seared Veins | Mage (rune) | Bleed | held back |

**The Hunter's archery is the cost**: the Sharpshooter's volley cards are its Multi-hit. NEEDS A RULING item 3.

## §4 — BREAK ESCALATION, AND THE TRIM

**Escalation** (`BattleUnit.BREAK_ESCALATION` 0.5, the designer's figure): an enemy remembers its starting meter
(`break_base`) and how often it has Broken this fight (`times_broken`); after each lost turn its meter is
`break_base × (1 + 0.5 × times_broken)`. The bar reads *Break n/size* against the grown size. A hero's meter does not grow;
a new fight's enemy is a new body.

**The trim**: the `+ (0.25 if target.broken)` term left all three crit rolls (the strike loop, the Hunter's bodiless
blow `_ghost_hit`, the companion's `_companion_hit`). **What relied on it**, each now worth less or reworded:

1. The glossary's Pressure/Break, Crit and Broken entries (reworded) and the Broken chip's text (reworded).
2. `docs/master.html`'s Crit line, Broken line and status table row (reworded).
3. `check_ij`'s pins on the Broken window's crit text (repaired, §8).
4. The enemy AI's *exploit a Broken hero* (`battle_warband.gd`): still exploits the armor and the lost Block; no code moved.
5. Overpower, which holds Broken longer: the window is now worth 30% armor and no Block or parry, not also crit.
6. Boil Over's synergy comment, and the comments on the ghost's and the companion's crit totals (now two terms each).

## §5 — THE EIGHT × FOUR TABLE

Counted from the tables (`check_lu`'s probe, `save-backups/LU-work/probes/table.gd`). A card or rune is counted once in a cell
whether it builds or feeds; *b/f/p* is builders / feeders / payoff runes. Targets (`Classes.ACCESS_TARGETS`, the design's):
a **lean** has 1+ cores, 4–6 cards, 2–3 runes; a **dip** no core, 1–2 cards, 1 rune; no access, nothing.

| Mechanic | Class | Access | Cores (target) | Cards b/f (target) | Runes b/f/p (target) | Against target |
|---|---|---|---|---|---|---|
| Bleed | Warrior | lean | 0 (1+) | 4/2 = 6 (4–6) | 0/2/0 = 2 (2–3) | under on cores |
| Bleed | Mage | — | 0 (0) | 0/0 = 0 (0) | 0/1/0 = 1 (0) | over on runes |
| Bleed | Cleric | — | 0 (0) | 0/0 = 0 (0) | 0/1/0 = 1 (0) | over on runes |
| Bleed | Hunter | dip | 1 (0) | 6/0 = 6 (1–2) | 0/1/0 = 1 (1) | over on cores, over on cards |
| Burn | Warrior | — | 0 (0) | 0/0 = 0 (0) | 0/0/0 = 0 (0) | on target |
| Burn | Mage | lean | 1 (1+) | 11/6 = 17 (4–6) | 0/6/0 = 6 (2–3) | over on cards, over on runes |
| Burn | Cleric | — | 0 (0) | 0/0 = 0 (0) | 0/0/0 = 0 (0) | on target |
| Burn | Hunter | dip | 0 (0) | 1/0 = 1 (1–2) | 0/0/0 = 0 (1) | under on runes |
| Poison | Warrior | — | 0 (0) | 0/0 = 0 (0) | 0/0/0 = 0 (0) | on target |
| Poison | Mage | — | 0 (0) | 0/0 = 0 (0) | 0/0/0 = 0 (0) | on target |
| Poison | Cleric | dip | 0 (0) | 0/0 = 0 (1–2) | 0/0/0 = 0 (1) | under on cards, under on runes |
| Poison | Hunter | lean | 1 (1+) | 6/0 = 6 (4–6) | 2/1/0 = 3 (2–3) | on target |
| Crit | Warrior | — | 0 (0) | 1/0 = 1 (0) | 0/0/0 = 0 (0) | over on cards |
| Crit | Mage | dip | 1 (0) | 1/0 = 1 (1–2) | 0/1/0 = 1 (1) | over on cores |
| Crit | Cleric | — | 0 (0) | 0/0 = 0 (0) | 0/0/0 = 0 (0) | on target |
| Crit | Hunter | lean | 1 (1+) | 2/1 = 3 (4–6) | 1/1/0 = 2 (2–3) | under on cards |
| Multi-hit | Warrior | dip | 0 (0) | 6/0 = 6 (1–2) | 1/0/0 = 1 (1) | over on cards |
| Multi-hit | Mage | lean | 1 (1+) | 5/1 = 6 (4–6) | 1/0/0 = 1 (2–3) | under on runes |
| Multi-hit | Cleric | — | 0 (0) | 0/1 = 1 (0) | 0/0/0 = 0 (0) | over on cards |
| Multi-hit | Hunter | — | 1 (0) | 5/0 = 5 (0) | 0/0/0 = 0 (0) | over on cores, over on cards |
| Retaliation | Warrior | lean | 0 (1+) | 3/0 = 3 (4–6) | 1/0/0 = 1 (2–3) | under on cores, cards and runes |
| Retaliation | Mage | — | 0 (0) | 0/0 = 0 (0) | 0/0/0 = 0 (0) | on target |
| Retaliation | Cleric | dip | 0 (0) | 2/0 = 2 (1–2) | 0/0/0 = 0 (1) | under on runes |
| Retaliation | Hunter | — | 0 (0) | 1/0 = 1 (0) | 0/0/0 = 0 (0) | over on cards |
| Ward | Warrior | — | 0 (0) | 1/0 = 1 (0) | 0/0/0 = 0 (0) | over on cards |
| Ward | Mage | dip | 0 (0) | 2/0 = 2 (1–2) | 1/1/0 = 2 (1) | over on runes |
| Ward | Cleric | lean | 1 (1+) | 3/1 = 4 (4–6) | 2/2/0 = 4 (2–3) | over on runes |
| Ward | Hunter | — | 0 (0) | 0/0 = 0 (0) | 0/0/0 = 0 (0) | on target |
| Renewal | Warrior | dip | 0 (0) | 1/0 = 1 (1–2) | 0/0/0 = 0 (1) | under on runes |
| Renewal | Mage | — | 0 (0) | 0/0 = 0 (0) | 0/0/0 = 0 (0) | on target |
| Renewal | Cleric | lean | 0 (1+) | 5/0 = 5 (4–6) | 1/1/0 = 2 (2–3) | under on cores |
| Renewal | Hunter | — | 0 (0) | 2/0 = 2 (0) | 0/0/0 = 0 (0) | over on cards |

Payoff runes are counted among the feeders (each feeds the mechanic it waits on): the Slaughterhouse, Red Sacrament, Seared
Veins, Pale Prey (Bleed), Long Fuse (Burn), Long Poison (Poison), Detonating Ward (Ward), Burning Ground (Renewal).

**What is in each cell:**

- **Bleed × Warrior** — builds: Hack and Slash, Rampage, Wildstrikes, Gut Rip; feeds: Battle Shout, Blood Debt; runes: the Slaughterhouse, Butcher's Bill
- **Bleed × Mage** — rune: Seared Veins (out of access). **Bleed × Cleric** — rune: Red Sacrament (out of access)
- **Bleed × Hunter** — core: the Volley; builds: Summon Canis, Savage Sweep, Summon Companion, Call the Wilds, Call of the Wild, Kill Command; rune: Pale Prey
- **Burn × Mage** — core: Overburn; builds: Fireball, Immolate, Firestorm, Ember Debt, Smoulder, Flamewave, Stoke, Detonation, Cinderfall, Firedraw, Pyre Wake; feeds: Funeral Pyre, Wildfire, Backdraft, Pyroblast, Slow Burn, Emberkeep; runes: Seared Veins, Long Fuse, Ember Leap, Pyre Debt, Chain Fire, Ashfall
- **Burn × Hunter** — builds: Choking Smoke
- **Poison × Hunter** — core: Trapper; builds: Snare Trap, Shrapnel Charge, Explosive Shot, Loaded Shot, Stalking Horse, Venom Coating; runes: Thin Blood, Second Barb (build), Long Poison (feeds)
- **Crit × Warrior** — Pommel Strike (kit, out of access). **Crit × Mage** — core: Resonance; Ice Lance; rune: Overflow
- **Crit × Hunter** — core: Lethal Aim; builds: Hold Breath, Summon Aguila; feeds: Crossfire; runes: Pale Prey (build), Heavy Bolts (feeds)
- **Multi-hit × Warrior** — Hack and Slash, Rampage, War Stomp, Sweeping Strikes, Precision Strike, Berserk; rune: Butcher's Bill
- **Multi-hit × Mage** — core: Cast Echo; builds: Firestorm, Arcane Barrage, Arcane Explosion, Magic Missiles, Razor Ice; feeds: Arcane Echo; rune: Seeking Missiles
- **Multi-hit × Cleric** — Anointing (feeds; out of access). **Multi-hit × Hunter** — core: the Ambusher; Aimed Volley, Drumfire, Triple Shot, Kill Command, Arcane Arrows (all out of access)
- **Retaliation × Warrior** — Retaliation, Feint, Turn the Blade; rune: Mirror Guard. **× Cleric** — Consecrated Ground, Penance. **× Hunter** — Tripwire (out of access)
- **Ward × Warrior** — Interpose (out of access). **× Mage** — Funeral Pyre, Nexus Ward; runes: Ashfall (build), Detonating Ward (feeds)
- **Ward × Cleric** — core feed: Conviction; builds: Divine Shield, Mantle, Vespers; feeds: Aegis Reversal; runes: Abundance, Layered Aegis (build), Deep Absorb, Bare Altar (feed)
- **Renewal × Warrior** — Battle Trance. **× Cleric** — Renewal, Dark Pact, Consecration, Bulwark of Fortitude, Resurrection; runes: Grace (build), Burning Ground (feeds). **× Hunter** — Salve, Spirit Bond (out of access)

**The gaps, in short** (content, the designer's, one at a time): no Bleed core and no Retaliation core for the Warrior's leans,
and Retaliation is under everywhere; no Renewal core for the Cleric, and Ward's only core *feeds*; the Cleric's Poison dip is
empty; the Hunter's Crit lean has three cards; the Mage's Multi-hit lean one rune. Over: Burn's Mage lean (17 cards, 6 runes),
the Hunter's Bleed dip (the Beastmaster's companion line), the Warrior's Multi-hit dip (6), and the Mage's Crit dip holds a
core (Resonance) where a dip holds none.

## §6 — THE KEYWORDS

Six new families in `Keywords.FAMILIES`, drawn wherever Bleed's are: **Poison** (the Poison chip's green), **Crit** (gold),
**Multi-hit** (pink; *multi-hit*, a count of strikes, bolts, arrows, shots or blows, and *strikes twice*), **Retaliation**
(copper; *retaliate*, *reflects*), **Ward** (the Barrier chip's blue; *ward*, *barrier*, *absorb*, *Divine Shield*, *shield
charge*), **Renewal** (mint; *renewal*, *regenerate*). Not drawn: *Shield Slam*, *Mana Shield*, *Shieldwall*, *counter*.

How many of each mechanic's builders say its word on the card (`check_lu` §7 prints it): Bleed 7 of 10, Burn 12 of 12,
Poison 5 of 6, Crit 4 of 4, Multi-hit 12 of 13, Retaliation 2 of 6, Ward 5 of 6, Renewal 2 of 8. The rest say what they do
in other words (*heals each turn*, *strikes back*); the words are the designer's.

## §7 — THE CODE

- `scripts/classes.gd` — `MECHANICS`, `MECHANIC_KINDS`, `CLASS_ACCESS`, `ACCESS_TARGETS`, `MECHANIC_STATUSES`,
  `CRIT_CARD_SITES`, `MECHANIC_ENGINE_FEEDS`; the new rows of `MECHANIC_CARDS` and `MECHANIC_ENGINES`; `card_mechanics`,
  `class_access`, `access_kind`, `out_of_access`, `access_ok`; `offerable` asks `access_ok`.
- `scripts/runes.gd` — `MECHANIC_RUNES`, three `MECHANIC_READ` rows; `rune_mechanics`, `access_class`, `access_ok`;
  `eligible_ids` asks `access_ok`.
- `scripts/run_state.gd` — `party_pick_choice` re-asks both at the answer.
- `scripts/unit.gd` — `BREAK_ESCALATION`, `times_broken`, `break_base`, `escalated_stability`; the Broken chip's text.
- `scripts/battle_cast.gd`, `scripts/battle_strike.gd` — the Broken crit term gone from three rolls.
- `scripts/keywords.gd` — the six families. `data/glossary.json` — four entries.
- `docs/design-rules.md` — the eight's standing rule; Break out of the conjunctions beside the meter rule.
- `check_lu.gd` — the new gate (§8).

## §8 — VERIFICATION

- **Class cache** refreshed before the first battery (`.godot` and the `*.import` files from `../party-picks`, then
  `Godot --headless --import`): 13 global classes, FightMods among them.
- **`check_lu`**, new: 238 checks, 0 failures standalone (§1–§11). Controls, each in a scratch lane and restored:
  `offerable` without its access filter reds §3 (11 FAIL lines naming the held cards); `BREAK_ESCALATION` 0 reds §5 (4); the
  Broken +25% term put back reds §6 both ways (the needle, and 15 crits in 60 strikes at zero crit chance).
- **The quick tier**, after the rebase: green but `test_batch_bx` §4b (FOUND 2, repaired). On the built tree it found the
  repairs below; each repaired gate re-read green in a named run (`check_gv` 1088, `check_gp` 402, `check_ij` 41,
  `check_gw` 76, `check_it` 33, `check_lp` 70, `check_lq` 47, `check_hx` 32, `check_ed`, `check_ea`, `check_hf`, `check_he`,
  `test_runes`, `test_batch_bo`–`cp`).
- **Repairs, each re-pointed to its own question**: `suite_fixture.gd`'s bare floors (Cleric 30 → 29, Hunter 35 → 29: the
  cards access withholds, named there); `test_batch_bq` §1 and `test_batch_br` §4 count the class-wide shelf's cards that pass
  access; `test_runes` inverts an out-of-access rune's scope arms as a retired rune's; `check_gp` §2b asserts an out-of-access
  card withheld; `check_gv` sorts the three new payoff runes into MECHANIC (driver `check_lu` §11) and drops out-of-access runes
  from §3's no-engine set; `check_lp` §1 and `check_lq` §2 read Bleed's rows only (the tables hold eight mechanics now), and
  `check_lp` §4's roll arm drives Pale Prey; `check_ij` §3 drops the two pins whose figure was Broken's +25% and re-points two to
  the escalation; `check_it` §2's Pommel Strike line lost its continuation `\`; `check_hf` §0 drops Long Fuse (FOUND 9);
  `check_lu` counts crits from the log rather than setting Whetstone, so `check_gw`'s shape ceiling stays 96.
- **Baselines moved, traced**: `check_gv` 1083 → 1088 (HEAD's copy 1083 / 0); `check_gp` 337 → 402 (HEAD reads 402 / 0 on its
  own tree: not LU's movement, FOUND 10); `test_runes` 7984 → 7957 (nine grants fewer, printed per lineage in HEAD's copy and
  LU's); `check_parse` 345 → 346; `check_lu` new at 238.
- **The full run, three lanes** (on `e48c2c6`, 17:47–18:18): 236 targets, 11 red. **Six were LU's**, each repaired and
  re-read green by name: `check_es` §2 (a rune outside access is withheld for a written reason), `check_gm` §2 and `check_gs`
  §2 (Kill Command and Tripwire are withheld from the Hunter by access), `check_hc` §5 (the pet triple's Spirit Bond, Renewal),
  `check_jb` §2c (Fractured's leftover is read against the meter the recovery leaves, which escalation grows), `check_fh`
  (access re-rolled its seeded road onto the Forge-Bell, whose stop button it never took — check_gp's and check_gv's did since
  9334834 — and onto an event choice that leaves the page). **Five are not LU's** — HEAD's copies on HEAD's tree read the same:
  `check_gx` (LT's Long Fuse, FOUND 11, repaired), and `check_ridge_watch` §7, `check_event_oath_stone` §6 and
  `check_forge_bell` §5 (the debug menu's ids and the save version on local party picks' merge of the seven events, FOUND 12,
  left to the merge chain). Rows moved on HEAD controls: `check_gx` 1461 → 1432, `check_fight_mods` 123 → 124.
- **After the rebase onto class-merge** (`d57e5d8`, party picks and the Oath-Stone merged): the quick tier, 87 targets, green.
  The full run in three lanes on `8093898` (21:27–21:57): 236 targets, one red — `check_hk` §7, whose road, re-rolled by access
  onto the Forge-Bell, had no stop button (FOUND 13, repaired: 132 / 0). The three event gates and `check_fh` read green on
  class-merge's tree. `check_gp` 401 → 402 (class-merge's tree read 401 / 0 on its own full run; the re-rolled road).
- **Rebased again onto `9b969e9`** (PR #25, walking on ends the Stranger's Thread, merged meanwhile; only documents conflicted):
  the quick tier green, and the road gates and #25's own read by name — `check_gp` 402, `check_hk` 132, `check_fh` 169,
  `check_gv` 1088, `check_event_stranger` 144, `check_gx`, `check_fight_mods` — all with no failure.

## NEW CONTENT FOR THE DESIGNER — WHERE TO LOOK

- **Six new keyword colours** — any card or rune text (picks screen, hero window, the fight's ability box, Peddler): a
  Hunter's Snare Trap (*Poison*, green), Ice Lance (*critical*, gold), Magic Missiles (*bolts*, pink), Retaliation (copper),
  Divine Shield (blue), Renewal (mint).
- **The Hunter's offers** — no Kill Command, Drumfire, Aimed Volley, Arcane Arrows, Triple Shot, Salve, Spirit Bond or
  Tripwire in a Hunter's draft, boss pick or party pick; no Rune of the Ambusher. **The Warrior** no longer sees Interpose,
  **the Cleric** Anointing; **the Mage** no Seared Veins, **the Cleric** no Red Sacrament.
- **Break escalation** — Break the same enemy twice in a fight: its bar reads *Break 0/150*, then */200*.
- **Broken** — the chip and glossary no longer promise +25% crit.
- **The Breaker mark on the party-picks screen** — a Breaker card (Shield Slam, Execute) in the heroes' pick shows the violet
  mark (confirmed by `check_lu` §8 on the party-picks screen).
- No new ability, rune, status or screen.

## FOUND AT LU

1. **Local `feat/party-picks` is 30 commits ahead of `origin/feat/party-picks`** (it was rebased onto the seven event branches
   for the merge chain and not pushed). This branch sits on the local one, so its pull request shows party-picks' rebased
   commits until party picks merges.
2. **`test_batch_bx` §4b was red on party-picks' tree**: `master.html`'s stamp said *feat/party-picks*, and §4b forbids the word
   in master's prose. Reworded here (*the heroes' picks branch*); party picks carries the red until it merges.
3. **Five of the eight are always built**: across all 81 lineage seatings, the opening kits alone build Poison (the Hunter's
   Snare Trap), Crit, Multi-hit, Ward and Renewal. Only Bleed (missing in 27), Burn (54) and Retaliation (all 81) can be
   absent. So the builder gate never holds back Long Poison, Detonating Ward or Burning Ground in a real run; `check_lu` §11
   holds that census, so the day a seating lacks one it reds and the bare fight is owed a drive.
4. **Crit can only be read from the code**: no card's figures raise crit chance (the strike loop names four cards). Perfect-only
   crits (Execute, Triple Shot, Sweeping Strikes, Overpower, Detonation) are not counted as builders.
5. **Multi-hit by hit count alone is noise**: a bleedout's burst counts as a hit (Gut Rip, Blood Debt, Boil Over); the figures
   and four arms are the measure. Firestorm, Hack and Slash and Rampage strike twice by their figures and joined the table.
6. **Interpose and Vespers are no absorb**: Interpose Blocks a struck blow in the strike loop; Vespers eats only the blow that
   would cross the Mercy line. Both are Ward, proved each by its own effect.
7. **The census board refuses 31 cards** (§1): their rows are read.
8. **`Classes.offerable` is every card door's** (draft, boss pick, party pick), so one line covers them; the party pick's
   answer re-asks it, as FD's rule wants.
9. **`check_hf` §0 was red on LT's tree**: LT took Long Fuse off the engine rows and left `check_hf`'s list of ruled rows
   naming it (HEAD's copy reads 342 / 1 on HEAD's tree). Repaired here.
10. **`check_gp`'s row was stale on party picks' tree**: recorded 337, HEAD reads 402 / 0. Moved here on that control.
11. **`check_gx` §1 was red on LT's tree** (HEAD 1432 / 2): Long Fuse left the engine table and its literals did not move.
    Repaired; and `check_fight_mods`' row was stale (HEAD 124 / 0).
12. **Three event gates are red on local party picks' tree, not LU's**: `check_ridge_watch` §7 (no Ridge Watch in *Test a
    node*), `check_event_oath_stone` §6 (the save version is not 22), `check_forge_bell` §5 (debug item 30 is not the
    Forge-Bell). HEAD's copies read the same reds on HEAD's tree: the debug ids and save versions the merge chain sets as each
    event lands. Left to the chain; green after the rebase onto class-merge.
13. **`check_hk` §7's road had no Forge-Bell stop button** (9334834 gave it to `check_gp` and `check_gv`, class-merge to
    `check_fh`): on class-merge, access re-rolled its road onto the Forge-Bell's strike page. Repaired the same way.

## NEEDS A RULING — LU's OWN CALLS

1. **The measures** (§1): Perfect-only crits are not Crit builders; an affliction on the striker is not Retaliation (only
   damage or Break back); Mana Shield is not Ward (it pays Mana, it absorbs nothing); Grudge is untagged. *Else*: widen any of
   them; each is one table row.
2. **Payoffs hidden, not labelled**: the design says a payoff should be *shown as a label, not hidden*; the machinery holds a
   payoff rune back with no builder, as Bleed's and Burn's did. *Else*: offer it with a label saying it waits on a builder.
   (With five of the eight always built by the kits, FOUND 3, the gate matters today only for Bleed, Burn and Retaliation.)
3. **The Hunter's archery**: five Multi-hit cards, two Renewal and Tripwire are now never offered to a Hunter. *Else*: give
   the Hunter Multi-hit (in place of a dip), or re-read those cards as Crit or Poison.
4. **Kit cards are not withheld** (Pommel Strike is the Warrior's, Crit out of access). *Else*: re-tag or swap the kit card.
5. **Heroes' Break meters do not escalate** — the brief says *the same enemy*. *Else*: one line in `take_hit`.
6. **The six colours and words** (§6) — taken to sit apart from each other and from the three LT colours; every one is a
   constant in `Keywords.FAMILIES`.
7. **Class selection is not gated** — a party may still seat any class; access only governs offers.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

None.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a code branch with the designer's verification: the quick tier during the work, one full run in
   three lanes at the end; one new gate, `check_lu`.
2. **What was decided, and what is out of scope** — `design/draft-and-builds.md` §4's eight mechanics and access, the designer's
   LT rulings (items 1–6 kept, item 7 declined), Break escalation at 50% and the trim, built as machinery (§1–§4). **Out of
   scope at LU**: every new card, rune, core and conjunction (content, with the designer one at a time), every figure but the
   ruled 50%, and the gaps in §5.
3. **What this was written from** — the designer's brief of 21 Dec and `design/draft-and-builds.md` §4; LT
   (`feat/shared-burn-break`, `f5e3122`) on local `feat/party-picks` (`0e7a2af`), then rebased onto `class-merge` (`d57e5d8`).
4. **The open questions** — LU's NEEDS A RULING items 1–7; the gaps in §5 as content.
