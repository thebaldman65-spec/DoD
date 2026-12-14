# Batch LP — Shared Mechanics, Bleed First

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: on 13 December the designer wrote, verbatim: **"i think it would add some depth
to the game of the heros runes and abilties cold have synery with other heros, so that it adds a layer of strategy and build
making"**, then, on what that should look like: **"i want them to synergize with clearly saying it. maybe more of sharing
mechanics so that you could be a bleed synergy for example where a hero can cause bleed buildup and another benefits from the
bleed stacks or a blood loss."** The proposal put back in conversation was SHARED MECHANICS — a card or rune says on its face what
it builds or feeds on, the picks screen names who here answers it, a payoff counts the mechanic whoever built it, Blood Loss after
a bleedout, one mechanic a batch, HE §1 overturned in part, team-ups (rejected 10 December) not this — and the designer answered
**"Build it, Bleed first"** (`RECORD_LP.md` in LP's work folder). **No question was put back** (`CLAUDE.md`'s *DO NOT ASK*), and
balance stays parked by the designer's word (1 December, after KQ): **every figure LP writes is provisional, and no existing
card's or rune's figure moved.** LP declares **Lane A** (`DECISION_LP.md`): a game change, a new gate, a new status, three new
runes, `check_parse`'s count up by one and a row for `check_lp`.

**THE VERDICT: BUILT AS ASKED — BLEED IS A SHARED MECHANIC: THE CARDS SAY IT, THE PICKS SCREEN NAMES WHO HERE ANSWERS A CARD
OR A RUNE, A RUNE THAT FEEDS ON IT WAITS FOR A BUILDER SOMEONE HERE HAS EQUIPPED, BLOOD LOSS FOLLOWS A BLEEDOUT, AND THE CLERIC, THE MAGE
AND THE HUNTER EACH HAVE A RUNE THAT PAYS ON ANOTHER HERO's BLEED; AND THE RUN OF RECORD HELD EVERY TARGET AT ITS ROW BUT ONE COUNT THAT ROSE — `check_gp`'s SEEDED ROAD, RE-ROLLED BY LP's OWN BUILDER DOOR, TRACED BY TWO PROBES AND ITS ROW MOVED**
- **The card says it** (§1–§2): the nine cards whose own cast raises an enemy's Bleed meter, and Summon Companion through the
  wolf it calls, carry *Builds: Bleed*; Gut Rip, Battle Shout and Blood Debt, which read the meter or a bleedout, carry *Feeds on:
  Bleed* (Gut Rip carries both). The lines were not taken from the cards' words: every one of the 233 cards was driven on a clean
  board and all but seven cast, and the nine whose cast filled a meter are the builders (`check_lp` §1). **A rune carries no such
  line**: the Volley core rune (its arrows add Bleed on every strike) and the four runes that feed on Bleed say it in the note
  below — on the picks screen, in the shop and in its hover on the hero window. `Runes.mechanic_lines` writes a rune's line in a
  card's form, and no screen shows it (FOUND item 10).
- **The picks screen names who here answers it** (§3): under a card's or rune's tag on the map's picks screen, a line in gold —
  *Feeds on Bleed · the Berserker builds it* — or in grey when nobody does — *Feeds on Bleed · no one here builds it*; a builder
  names who feeds on it the same way (*Builds Bleed · the Devout feeds on it*). The hover names the card or rune as well: *Feeds
  on Bleed: the Berserker's Hack and Slash builds it.*
- **A rune that feeds on Bleed waits for a builder** (§4): it is offered, kept worn and paid only while someone here has a card or
  a core rune EQUIPPED that builds Bleed, whoever holds it. **This overturns `CLAUDE.md`'s HE §1 in part** (a rune is gated on its
  own wearer's engine), as the proposal the designer took said. The Slaughterhouse moved from Blood Frenzy's gate to Bleed's.
- **Blood Loss** (§5): an enemy that survives a bleedout suffers Blood Loss for 2 turns and deals 15% less damage with its
  strikes (chip *Lo*), whoever filled the meter. Enemies only; a cleanse lifts it; it joins no conjunction.
- **Three runes** (§6), their names and words drafts for the designer to write: **Red Sacrament** (Cleric: whenever an enemy
  bleeds out, every hero heals 3% of maximum health), **Seared Veins** (Mage: Burn deals 25% more to an enemy with Bleed on its
  meter) and **Pale Prey** (Hunter: +20% crit chance against an enemy suffering Blood Loss). A hero who cannot be healed takes
  none of Red Sacrament's, and is shown and booked none (the fresh reader found the first build booking what it asked for).
- **A new gate, `check_lp`** (§7), 91 checks, and 18 controls: deliberate breaks of the work, each caught.
- **What it does not do**: no other mechanic (Burn, Frost, Mark and the rest wait for the designer's play of Bleed); no talent or
  relic is labelled; no existing card's or rune's figure or text moved; heroes make no joint move (team-ups stay rejected).

## IN PLAIN WORDS

Some heroes are good at making enemies bleed — the Warrior's Hack and Slash, the Hunter's wolf. Before LP, nothing told you that
another hero could profit from it, and nothing outside the Warrior's own kit did. Now a card that makes an enemy bleed says
**Builds: Bleed**, and a card that profits from it says **Feeds on: Bleed**. When you pick cards and runes between fights,
the picks screen tells you whether someone in your group already builds what a choice feeds on — in gold if yes, in grey if not
yet; a rune says the same in the shop and when you hover it on a hero. A rune that only profits from Bleed is not offered until someone has a Bleed card or core rune equipped, so you are never
handed a payoff nobody can feed. When an enemy survives bleeding out it is weakened for two turns (**Blood Loss**: it hits 15%
softer). And the Cleric, the Mage and the Hunter each have a new rune that pays off someone else's Bleed. Every number is a first
guess for you to tune when balancing starts; every new rune's name and words are drafts for you to rewrite.

## THE RECORD's FACTS, CHECKED AT SOURCE

*What the proposal and the decision draft said, read against the code before it was built on (`CLAUDE.md`'s VERIFY THE BRIEF).
Every departure is the build's, and named here and in FOUND AT LP.*

| the claim | at source | what LP did |
|---|---|---|
| "a hero can cause bleed buildup" — the Warrior and the Hunter build Bleed | A cast census of all 233 cards on HEAD's code (`logs/bleed_census_head.out` in LP's work folder): nine cards' own cast fills a foe's meter — four Warrior cards (Hack and Slash, Wildstrikes, Rampage, Gut Rip) and five Hunter cards (Summon Canis, Kill Command, Savage Sweep, Call the Wilds, Call of the Wild); every payoff that reads the meter or a bleedout is a Warrior's | The table is the census's, not the cards' words (§1); the three new runes give the Cleric, the Mage and the Hunter a payoff each |
| Rampage feeds on Bleed (the draft's table) | The Rampage card is a three-hit strike that builds Bleed (`bleed_build` 10); `battle.gd`'s `"rampage"` arm of `_resolve_special` sums the warband's Bleed — and no card carries that special | Rampage builds and does not feed; the arm is FOUND AT LP item 1 |
| Summon Companion builds Bleed | Its own cast lays nothing; the Canis it calls builds Bleed with every blow (`_companion_strike`), and the Ursus and the Aguila do not | It builds *through Canis* (`MECHANIC_CARDS`' `via`), LP's call (RULINGS OWED 2) |
| A builder is "an equipped card" | The Volley engine adds Bleed on every card's strike (`VOLLEY_STEP`); a Hunter with Volley builds Bleed with no Bleed card | A builder is a card OR a core rune someone here has equipped (`MECHANIC_ENGINES`), LP's call |
| The draft's names *Searing Wounds* and *Wounded Quarry* | A live chip says *Quarry*, and *wound* names the lasting wounds (LD) | Renamed *Seared Veins* and *Pale Prey* in flight (drafts, RULINGS OWED 5) |
| Blood Loss is "laid at the one bleedout site, whoever filled the meter" | The meter has no owner: Bleed is built by any hero's cards and the wolf | Laid with no source — DI's rule is to report an ambiguous source, never to pick (`check_di`'s call sites 232 → 233) |
| Every door of the game asks the gate | LP's first run of `check_lp` found the fight's engine roll call (`battle.gd`) asking `Runes.sits_out` without the builders | The door passes `Run.party_builds()`; `check_lp` §4 walks every call in five files |
| A run modifier that builds Bleed (Bloodletting) opens the gate | Bloodletting is a bargain's cost, not a card or rune anyone equips | Not a builder (RULINGS OWED 3, FOUND AT LP's parked list) |

## §1 — WHICH CARDS BUILD BLEED, AND WHICH FEED ON IT: MEASURED, NOT READ OFF THE WORDS

**One table is the answer**: `Classes.MECHANIC_CARDS` (a card's name → what it builds and feeds on) and `Classes.MECHANIC_ENGINES`
(a core rune's engine → what it builds), with `Classes.MECHANICS` naming the one mechanic, `bleed`. The card's lines, the picks
screen's note, the builders a group has and the gate all read it, so they cannot disagree.

- **A card BUILDS Bleed when its own cast raises an enemy's Bleed meter.** `check_lp` §1 casts every one of the 233 cards in the
  game, by its own class, on a clean board, on three primed boards where it built nothing, and (the Hunter's refused cards) on a
  board holding each companion (1,716 casts; seven refuse every drive the census makes — Summon Companion, Execute, Death Ray, Aegis Reversal, Blessing of the Faithful, Transference and Requiem — each a card
  whose cast needs a board the drive does not set). **Nine cards' cast filled a meter**: Hack and Slash, Wildstrikes, Rampage and
  Gut Rip (the Warrior's) and Summon Canis, Kill Command, Savage Sweep, Call the Wilds and Call of the Wild (the Hunter's). The
  table names exactly those nine, and a card whose `bleed_build` is set and the table does not name reds. A strike on a clean
  board with no card cast builds no Bleed, so an engine's Bleed is never credited to a card.
- **Summon Companion builds through Canis** (LP's call, RULINGS OWED 2): its own cast lays nothing, and the companion it calls
  depends on the Beastmaster's pick. §1 drives each companion's blow (`_companion_strike`): Canis's builds Bleed, the Ursus's and
  the Aguila's do not. Its line says so: *Builds: Bleed (Canis)*.
- **A card FEEDS ON Bleed when what it does reads the meter, a bleedout or Blood Loss.** §1 walks every arm of
  `battle._resolve_special` for a read of an enemy's `bleed_buildup`: two arms read it, Gut Rip's (it spends the meter) and Battle
  Shout's (it sums the meters across the enemies); and Blood Debt's mark pays at a bleedout (`debt_mark`, read before the burst
  lands, HW §3). Those three are the feeders, and Gut Rip both builds and feeds.
- **Rampage builds and does not feed.** The decision's draft named it a feeder, after `battle.gd`'s `"rampage"` arm, which sums
  the warband's Bleed. No card carries that special: the Rampage card is a three-hit strike with `bleed_build` 10. FOUND AT LP
  item 1.
- **The Volley core rune builds Bleed** (LP's call): its arrows add Bleed on every card's strike (`VOLLEY_STEP`), so a Hunter
  wearing it builds Bleed with no Bleed card at all. Every other engine builds nothing a table names.

## §2 — THE LINES ON THE CARD

- **Where**: `Classes.mechanic_lines` writes *Builds: Bleed* and *Feeds on: Bleed* into the computed block a card's tooltip and the
  map's picks screen show (`Classes.computed_block`, read in `run_state.gd` and `map_screen.gd`), after
  the conjunction lines and above the gated tell. Every line fits the draft card: the widest is 107 pixels of the card's 258 at
  font 11 (`check_lp` §2).
- **A rune carries no line; it carries the note** (§3). The four runes that feed on Bleed (the three new ones and the
  Slaughterhouse) and the Volley core rune say what they feed on or build on the picks screen's tile, in the shop's label and in
  their hover on the hero window — every place a rune is chosen or worn. `Runes.mechanic_lines` writes the line in a card's form
  (*Feeds on: Bleed*, *Builds: Bleed*), `check_lp` §2 holds it to the table, and no screen shows it: the decision asked for it, the
  build did not wire it, and the fresh reader found the report saying it did (FOUND item 10).
- **No card's words moved.** The lines are computed, never authored into a description, as the gated tell is.

## §3 — THE PICKS SCREEN NAMES WHO HERE ANSWERS IT

- **`Run.mechanic_note`** answers, for a card or a rune, what it builds or feeds on and who here answers it. *Here* is the four
  heroes: each one's cards in the fight (its opening kit and the cards it has seated — `Run._fight_card_names`), its core runes and
  its worn runes.
- **The tile**: on the map's picks screen, under the card's or rune's tag, one line — *Feeds on Bleed · the Berserker builds it*
  (gold), *Feeds on Bleed · no one here builds it* (grey), *Builds Bleed · the Devout feeds on it* (gold), *Builds Bleed* (grey),
  *Builds and feeds on Bleed* (Gut Rip). Three heroes or more are counted (*3 heroes build it*). A line too wide for the tile drops
  the names (*Feeds on Bleed · built here*); the hover keeps them. The line takes one of the tile's three lines of words, as the
  tag does, so a card with both shows one; the hover keeps all of them. **A rune carries the same note in two more places**: the
  shop's label under its words, and its hover on the hero window (`map_screen.gd`'s `_mech_tip`).
- **The hover** adds the sentence with the card or rune named: *Feeds on Bleed: the Berserker's Hack and Slash builds it.*, or
  *Feeds on Bleed: no one here has a card or core rune equipped that builds it yet.*
- **A card that shares nothing carries no line.** Gold is the look's gold (`scripts/look.gd`), as LN's and LO's screens use.

## §4 — THE GATE: A RUNE THAT FEEDS ON BLEED WAITS FOR A BUILDER SOMEONE HERE HAS EQUIPPED

**HE §1 OVERTURNED IN PART, AS THE PROPOSAL THE DESIGNER TOOK SAID.** HE §1 gates a rune that reads a status or a stance on the
engine that authored it, worn by the rune's own wearer. For a mechanic that is turned round: the point is that ANOTHER hero builds
it. So a rune that feeds on a shared mechanic — a row of **`Runes.MECHANIC_READ`**: the Slaughterhouse, Red Sacrament, Seared
Veins and Pale Prey — is offered, kept worn and paid only while someone here has a card or a core rune EQUIPPED that builds it
(`Runes.mechanic_ok`, read against `Run.party_builds()`). HE §1's engine gate stands for every other rune. `CLAUDE.md`'s HE §1
bullet says so, with a new sub-bullet under it.

- **Every door passes the builders**: the roll (`Runes.eligible_ids`), a queued cache's answer, the seat (`Runes.sits_out`), the
  empty offer (`pool_empty_for`, `empty_offer_reason`) and the fight's roll call of engine runes — thirteen calls in five files
  (`run_state.gd`, `map_screen.gd`, `battle.gd`, `events.gd`, `shop_screen.gd`) walked by `check_lp` §4, and the queued cache's
  answer (`Run.rune_choice`, through `Runes.mechanic_ok`) driven by it. **A caller that
  passes no builders is not asked** (`builds` null): the instruments that count the pool by class read it that way, and every door
  of the game passes them.
- **Why every door and not only the roll**: a lineage's opening cards leave with its engine (`Classes.opening_kit`), so what a
  group builds can shrink after a rune was taken. A worn feeder with no builder here **sits out** with a sentence on its card —
  *Sits out of every fight while no one here has a card or core rune equipped that builds Bleed. Still worn: the slot stays
  filled.* — and its read site refuses with it (GX's rule: a row's read site asks what the seat asks).
- **The empty offer's fifth cause**: when what is left of a hero's pool waits on a builder, the cache says so — *The cache holds
  N more that wait on someone here equipping a card or core rune that builds Bleed.*, or, when nothing else is left, *The cache
  holds nothing this hero can take while no one here has a card or core rune equipped that builds Bleed.*
- **The fight reads the same answer**: `battle._mech_builds` is set at the fight's start from the heroes standing in it
  (`_fight_builds`), and `check_lp` §4 holds it equal to the run's in two fights, one with nobody building and one seating a
  builder.
- **The Slaughterhouse moved from Blood Frenzy's gate to Bleed's** (its `ENGINE_READ` row gone, a `MECHANIC_READ` row in its place;
  its read site asks the builders, not the engine). **A Warrior without Blood Frenzy is offered it while someone here builds
  Bleed.** `ENGINE_READ` holds 41 of the 85 live ordinary runes since (its RULED rows five); the four that feed on Bleed are
  `MECHANIC_READ` rows, outside it.
- **Not a builder**: a run modifier. Bloodletting builds Bleed as a bargain's cost, and nobody equips it (RULINGS OWED 3).

## §5 — BLOOD LOSS

- **What it is**: a status, `blood_loss` — chip *Lo*, *Bled white by a bleedout: -15% damage dealt.* An enemy that survives a
  bleedout suffers it for **2 turns** (`Battle.BLOOD_LOSS_TURNS`) and deals **15% less damage** with every strike while it lasts
  (`Battle.BLOOD_LOSS_CUT`, read in `battle._blow_spends`, where a blow's own terms multiply its damage); damage over time it lays is not cut. Both figures are provisional.
- **Who lays it**: the one bleedout site, whoever filled the meter — any hero's card, the wolf, the Volley. **It is laid with no
  source**: the meter has no owner, and DI's rule is to report an ambiguous source, never to pick (as Alpha's Dazed). **Enemies
  only**: a hero's bleedout lays none.
- **What it is to the rules**: an affliction in `DEBUFF_IDS`, so a cleanse lifts it, and every count of a
  body's afflictions counts it — `battle._status_count`, which the Trapper's and the Survivalist's breadth terms read, and the
  harvest's and the Old Gods' counts — so a bleedout that leaves it adds one to those; not in `DISPEL_NEVER`; it joins no conjunction (`CLAUDE.md`'s *the table is the whole vocabulary*). Its tag is its own, case set aside
  (HU §4). The glossary has its entry and one for **Shared Mechanics**, which says what the card's lines mean.

## §6 — THREE RUNES THAT PAY ON ANOTHER HERO's BLEED, AND THE SLAUGHTERHOUSE

Each is a class rune written for no lineage, priced as its class's 150 g runes, a `MECHANIC_READ` row; its name, words and figure
are drafts (RULINGS OWED 5). **Each pays only while someone here builds Bleed** (`battle._mech_builds`), and `check_lp` §6 drives
each with a builder seated and without one.

- **Red Sacrament** (Cleric): *Whenever an enemy bleeds out, every hero heals 3% of maximum health.* At the bleedout, read off its
  living wearer, each standing hero is healed through the healing door (`heal_amount`), so what changes a hero's healing changes it;
  what the door lands is what is shown and booked, so a hero who cannot be healed (Bloodless and the other refusals) takes none, is
  shown none and books none. **The first build booked and showed what the rune asked for** — the fresh reader found it, LP fixed it,
  and `check_lp` §6 drives it on a Hunter who cannot be healed (control K16 puts the old booking back and reds).
- **Seared Veins** (Mage): *The Mage's Burn deals 25% more to an enemy with Bleed on its meter.* Read at the Burn's tick, for a
  Burn the wearer laid, while the body's meter holds Bleed.
- **Pale Prey** (Hunter): *+20% crit chance against an enemy suffering Blood Loss.* Read at the strike's crit roll.
- **The Slaughterhouse** (Warrior) keeps its rule — a bleedout buys the Warrior an action — and its read site asks the builders.

## §7 — THE GATE: `check_lp`

`check_lp.gd`, new, 91 checks. **§0** refuses to run where it would write the player's run save. **§1** is the census
(every card cast; the companions' blows; the feeders' arms; and every status a hero's cast lays on a foe, 41, held to `DEBUFF_IDS`
or `DISPEL_NEVER`). **§2** holds the lines to the table, in their place in the block, inside the card's width, and the runes' lines.
**§3** reads `Run.mechanic_note` on a group that builds nothing, then with a builder or the Volley seated. **§4** drives the gate at
the roll, the cache, the seat, the empty offer and the sits-out sentence, walks every door call for the builders, and holds the
fight's builders to the run's. **§5** holds Blood Loss's row, tag, lists, glossary and drives a bleedout and the cut (on the Mage:
the Warden's guard caps a blow and hid the cut on LP's first run). **§6** drives the three runes and the Slaughterhouse, with a
builder and without, and Red Sacrament on a hero who cannot be healed. **§7** opens the map's picks screen with a draft owed and reads the draft tiles — one builder's line in gold with its hover, and
the plain cards with none; it drives no grey line and no rune tile (§3 reads those notes, not their tiles).
**§8** asserts the player's files as the gate found them.

**18 controls** (`tools/controls_lp.py` in LP's work folder): sixteen on `check_lp`, each one break of LP's work — the fight's engine roll call asking nobody's builders (K1), the gate always open (K2), no Blood Loss at a bleedout (K3), no cut (K4), Pale Prey, Seared Veins and Red Sacrament each paying with no builder (K5–K7), Gut Rip's feeding line dropped (K8), Rampage marked a feeder again (K9), Savage Sweep out of the table (K10), the tile never gold (K11), the fight building nothing (K12), the Volley building nothing (K13), a hero's bleedout laying Blood Loss (K14), the Slaughterhouse off Bleed's gate (K15), Red Sacrament booking what it asked for (K16, the fresh reader's find) — and two on the repaired gates: the grant handing a hero the fallback first (R1, `test_runes`) and a cache rolling two at most (R2, `check_fm`), whose HEAD arms are recon 0's own reds (HEAD's `test_runes` 12 and `check_fm` 1 on the candidate). **On the final gate all eighteen red at the FAIL text named, with no script error** (c3, §8). On the first run K9 did not bite: §1 held every card that reads the meter to the table, never the table's feeders to the census, so Rampage marked a feeder again passed; §1 asks both ways now. §8's count fix after c3 (every file asked both questions) touches no line a control reads

## §8 — VERIFICATION

**Each run in this table had its prediction written before its launch** (the files in LP's work folder, `report/PREDICT_*.md`;
their times are told below the table); times are from the logs.

| run | tree | what | result |
|---|---|---|---|
| recon 0 | lanes/r0, 'Dawn of Decay IA final', LP's game edits alone — no `check_lp`, no documents, no gate repairs — frozen (`logs/r0_recon0_before.md5`, 887 files) | the whole battery, run as reconnaissance | 11:46:21–13:03:00: **`check_de` 897 / 20, 15 notices, 18 targets red**, each at a cause the batch then repaired: `test_batch_ce` 1 (the glossary's count), `check_es` 1, `check_ez` 2, `check_fe` 2, `check_fk` 1 and `check_fo` 1 (the rune population: three runes more, 174 → 177), `test_runes` 12 and `check_fm` 1 (a hero's pool counted with no builders beside a door that passes them — FOUND item 6), `check_di` 1 (Blood Loss's apply site), `check_gv` 26 and 60 throws in its own drive helpers, `check_gx` 2, `check_he` 8 and `check_hf` 1 (the Slaughterhouse off Blood Frenzy's row; four runes gated on a builder), `check_hk` 1 and `check_ho` 1 (a drop asked the census's way), `check_jp` 1, `check_js` 1 and `check_kf` 1 (a new status; `check_kf` went green on a new row of `docs/reports/KF-cuts.tsv`, Blood Loss's, and not on a repair). The prediction named the Slaughterhouse's readers and the new status's, and left the population's counters to the census; it named `check_ir` §1e and `check_hv` §2a, both green (the status's glossary entry and its place in `DEBUFF_IDS` are code, which recon 0 carried); `check_hk` and `check_ho` no prediction named |
| the repairs, on dev | lanes/dev, rebuilt after each fold (12:26, 12:43:28, 12:51 and 13:09:03) | every repaired gate, `check_lp` and `check_parse` | 38 repairs in 23 gates (`edits/gate_repairs_lp.json`), each asserted to find its text once at HEAD; on the 13:09:03 build every one green with no script error — among them `check_gv` 1088, `check_gx` 1461, `check_he` 244, `check_hf` 342, `check_hk` 132, `check_ho` 180 (with its own drop-union helper), `check_jp` 33 and `check_js` 81, the six other drop-union helpers (`check_hw` 65, `check_hr` 103, `check_ia` 87, `check_hp` 171, `check_jg` 234, `check_jh` 264), `check_lp` 90 and `check_parse` 298; and `check_kf` 60, green on Blood Loss's new row in `docs/reports/KF-cuts.tsv`, not repaired. After the fresh reader's fold (13:58:45): `check_lp` 91, `check_parse` 298 |
| controls c1 | clones of lanes/dev on the 89-check gate | K1–K15, R1 and R2, `check_lp` each | 12:31:13–12:45:39: sixteen red at the FAIL text named; **K9 did not bite** — §1 held every card that reads the meter to the table and never the table's feeders to the census, so Rampage marked a feeder again passed. §1 asks both ways now (89 → 90 checks), and c1 is spent |
| controls c2 | clones of the 13:09:03 dev (90 checks) | the same seventeen | 13:22:57–13:37:43 (each from its first result): **all seventeen red at the FAIL text named, no script error**, at the counts named — K1 1, K2 8, K3 1, K4 1, K5 1, K6 2, K7 1, K8 3, K9 1 (the line the K9 repair owes it), K10 1, K11 1, K12 7, K13 5, K14 1, K15 2, R2 3 — **but R1 at 42 lines, where the prediction named c1's 45**: `test_runes` deals its grants afresh each run (c1's and c2's lines name other grants on the same 7,987-check gate), so how many land on a core rune is the dice's, and every spec reds at the named text |
| controls c3 | clones of the 13:58:45 dev, the final gate (91 checks: the fresh reader's fold) | the seventeen and K16 | 14:04:19–14:20:01 (each from its first result): **all eighteen red at the FAIL text named, no script error** — K1 1, K2 8, K3 1, K4 1, K5 1, K6 2, K7 1, K8 3, K9 1, K10 1, K11 1, K12 8, K13 5, K14 1, K15 2, K16 1, R2 3, every line c2's word for word but two, both predicted: K12's new line (the builder fight builds nothing, so the new arm reads *landed 0, booked 0*) and K16's *landed 16, booked 19 (the Hunter +0)*; R1 43 lines, each at the named text (the count is the dice's: c1 45, c2 42) |
| subset 1 | three clones of the 13:09:03 dev ('IA probe 2', 'IA probe6', 'IA docsub') | 142 targets: every gate that reads a document LP edited (less `check_de`, which reads a run's logs), the gates of gates (`check_ea`, `check_ed`, `check_da`, `check_ds`), `check_lp` and `check_parse` | 13:21:32–13:46:41: **all 142 at their rows, fails 0, no script error, as named** — among them `check_fs` 33 and `test_batch_cb` 2,163 (the design page's new counts), `check_iq` 88, `check_iu` 186 (*CHECKED docs/reports/LP-routing.md: 8 matched rows, 15 core, 1 misses at the close*), `check_jc` 70, `check_jr` 87, `check_jt` 4 (225 reports, CW to LO: LP's is not in), `check_ii` 98, `check_hx` 42, `check_fg` 39 (`CLAUDE.md` 39.63 KiB under its ceiling; the state 535 B under its own), `check_gv` 1088, `test_runes` 7,987, the gates of gates (`check_ea` 396, `check_ed` 18, `check_da` 41, `check_ds` 57), `check_lp` 90 and `check_parse` 298. The prediction named `check_ih` beside `check_ii` as a reader of the state's index; it reads `STATUS_INFO` in code and no document, so it was no target here (recon 0 read it green with the new row) |
| subset 2 | three clones of the 13:58:45 dev, the same three names — the fresh reader's fold | 145 targets: subset 1's, every gate that opens `data/glossary.json`, `check_gw` and `check_fg` | 14:03:21–14:27:26: **143 of 145 at their rows, fails 0, no script error — and two counts low, neither a failure**: `check_lp` 89 of 91 and `check_ku` 86 of 88. **Both follow the clone's own user folder** ('IA probe 2'): `check_lp` §8 asked a file's bytes only where the file stood, and that folder holds fewer of the three; `check_ku` counts the same way (LO recorded it; recon 0 read it 88 on `r0`, the run of record's folder). **`check_lp` §8 now asks both questions of every file** (the 14:29:14 build), and reads 91 under 'IC work' and under 'IA probe 2' alike (`logs/fr2_check_lp_probe2.log`, on a fresh clone, `lanes/s_lp91_1`); `check_ku` is not LP's and stays as it is. The rest as named: `check_fg` 39 (the state then 532,421 B; it closes at 532,455, 25 B under 520 KiB), `check_gw` 76 (96 sites of 96), `check_ii` 98, `check_iu` 186, `test_batch_ce` 934 |
| the run of record | lanes/r0, 'Dawn of Decay IA final', built 14:32:18 from `c344244` with every fold in, and frozen (`lanes/r0.md5`, 1600 files, 14:43:40; `logs/r0_changed.txt`: 46 changed, 2 of them added, none deleted) — dev's 14:29:14 build file for file but its name | the whole battery | 14:43:55–16:04:53: **every target at its row but one count that rose, no red** — 218 targets, 0 failures, no throw, no script error, no timeout; `check_de` 901 / 0 / **1 notice**, `check_gp` ROSE to 452 against 444 — its seeded road, re-rolled by LP's own builder door after recon 0, traced by two probes (above) and its row moved after the run; **the prediction named 0 notices and was wrong there**, naming `check_gp` at risk only for its time (it ran ~218 s of its 480). `check_lp` 91, `check_parse` 298, `test_runes` 7987, `check_gv` 1088, `check_gx` 1461, `check_he` 244, `test_batch_cb` 2163, `check_fm` 84, `check_iu` 186, `check_lo` 138, `check_ln` 55, `check_gq` 5038, `check_gt` 6828, `check_ct_map` 83, `check_ku` 88, `check_kv` 40, `check_fg` 39, `check_gw` 76; the harness 22 / 382 / 8; `check_flow` and `check_map_screen` COMPLETE. After it: the tree read its freeze (1600 of 1600, 0 differing), the player's files 0 differing, folders 625 → 625. **The tree that lands differs from it by `baselines.json` alone** (r0 rebuilt 16:18:56 with `check_gp`'s row at 452; `logs/r0_run.md5` against `lanes/r0.md5`): `check_de` re-read over this run's own logs on it reads **901 / 0 / 0 notices** (`logs/r1_de_after_gp.log`), and the eleven other gates that open `baselines.json` read on a clone of it exactly as in this run (`logs/bl_*.log`; `check_map_screen` launched as the scene the battery launches) |

**The baselines' moved rows: nineteen** (`baselines.json` against HEAD's; each row's note says why). A row more: `check_lp`
(new, 91). One script more to parse: `check_parse` 297 → 298. **The three new runes, walked where every rune is**:
`test_batch_al` 502 → 505, `test_batch_bh` 327 → 330 and `check_ez` 138 → 141 (one check a rune), `test_batch_cb` 2136 → 2163
(nine a rune), `check_gs` 852 → 855 and `check_em` 476 → 485 (their fields, three checks each), `test_batch_ar`, `_as` and
`_at` +1 each (Seared Veins among the Mage's), `test_batch_ax` and `_ay` +1 each (Red Sacrament among the Cleric's) and
`test_batch_ba` 865 → 888 (Pale Prey through every branch a Hunter's class rune walks, 23). **`test_runes` 7873 → 7987**: +150
for the three runes, less 36 where a rune that feeds on Bleed sits out of twelve sets on a group that builds none. **`check_gv`
1072 → 1088**: the four feeders sorted into a group of their own and held both ways. **Two fell**: `check_gx` 1487 → 1461 (the
Slaughterhouse left the engine table, and each gated rune is walked with 26 checks: one fewer), and `check_he` 258 → 244 (its
ruled row's checks gone, §0's checks that it stands on Bleed's gate in) — rows that left, not questions dropped. **And one re-rolled twice,
half traced**: `check_gp` 439 → 452, its seeded road. Recon 0 read 444 on LP's first code (offered 48 cards where LO's road was
offered 43; the dice before the draw are drawn differently since LP — three runes more, Blood Loss laid at a bleedout — and which
draw moved them is not known), and the row was moved to 444 off that reading. The run of record read **452**, a NOTICE: at 11:51,
seven minutes after recon 0's build, the door that says who here builds a shared mechanic began counting each hero's opening kit
beside the earned cards the next fight seats, so the Hunter's first rune is Opportunist where it was Pounce and every die after it
moves (offered 56 cards). **Traced by two probes, not argued**: the final tree with that one line reading the earned cards alone
reads 444 / 0 and the Hunter takes Pounce (`logs/gpb_q_check_gp.log`); the 13:08 tree, before the Red Sacrament fix, reads 452
(`logs/gpb_p_check_gp.log`). No subset carried `check_gp` (it reads no document), so recon 0 was its only reading before the run;
the row moved to 452 after the run, the one file the landed tree has that the run did not (below, the run of record's row).

**The predictions' times.** `PREDICT_recon0.md` was saved at 11:46:06, recon 0's first result 11:46:21. `PREDICT_controls.md` was
created at 12:22:05 and c1 launched at 12:30:12 (`logs/ctl_c1_start.txt`; first result 12:31:13); its c2 half was appended in the same shell command as c2's
launch and before it — the file's time 13:21:55, c2's first result 13:22:57. `PREDICT_subset1.md` was saved at 13:21:19, the
subset's first result 13:21:32. The c3 half of `PREDICT_controls.md` and `PREDICT_subset2.md` (14:03:15) were written in the shell
command that launched both, before it — c3's first result 14:04:19, subset 2's 14:03:21. `PREDICT_RUN.md` was written at 14:43:55 by the shell command that launched the run of record, on the line before the launch; the run's first log opened at 14:43:58.

## §9 — THE READERS, AND LANE A's FLOOR

**Lane A's floor, step by step**, with what each found:
- **The routing of record, before the first edit.** The subjects (`report/subjects.md` in LP's work folder) were matched against
  HEAD's state at 11:26:13; the first edit reached a lane at about 11:38:45. The record is `docs/reports/LP-routing.md`: 8 rows
  matched by a trigger (one a false hit, LASTING WOUNDS on *wounded*), 1 block named (FOUND AT KF's rule that every status a hero
  lays on an enemy is in `DEBUFF_IDS` or `DISPEL_NEVER`), the core's 15 — 24 blocks, 103,392 B of HEAD's 529,483, cut and read.
  Its third list, the close's own sweep (13:06): 14 blocks the routing left closed hold one of the subjects' words; 13 in another
  sense, and one bore weakly and is not routed (THE BARGAIN DECK's GRADES). **That list is LP's own keyword sweep, inside the
  working read — not IV §0.1's close-read, which reads every unopened block whole by a reader outside it**; LN and LO departed
  the same way, and LP says so in its floor statement (WHAT THE NEXT DECISION RECORD OWES).
- **The blocks' reader** (`route/blocks_reader.md.arrived`, 11:39:49 — **a minute after the first edit, not before it**, FOUND
  item 8): 20 items over the 24 routed blocks — 16 KEEP, 7 UPDATE and 4 DO NOT TOUCH, some items carrying more than one (two
  items speak of the archive in their sentences, not as a mark). Every UPDATE was built after it arrived, and no document it read was edited before 12:08.
- **The census of the gates a shared mechanic reaches** (`report/census_readers.md.arrived`, written 11:47:53, notified
  11:49:39): 34 rows, by what each reads. It left open what a caller passing no builders means (LP settled it as *not asked*,
  FOUND item 6); it placed the new status (the 38th row of `STATUS_INFO`, beside Cripple, past `check_ii`'s and `check_ih`'s 18;
  the glossary one more, where LP added two, 125 → 127; `check_di`'s sites 232 → 233, an omitted source counted as none); and it
  found that `check_lp` names no rune tag (it stays off `check_ek`'s list). **It named `test_runes` green, and `check_fm` only at
  its §2a; both reddened, at §4** (FOUND item 6): each counted a hero's pool with no builders beside a door that passes them.
- **The premises, read at source** (THE RECORD's FACTS): the bleed census cast all 233 cards on HEAD's code
  (`logs/bleed_census_head.out`): nine build Bleed (Summon Companion refused at every drive, building through Canis); the
  feeders are `check_lp` §1's, on the candidate — three, Gut Rip both.
- **The new text's reader** (`report/close_read.md.arrived`: briefed 12:31:10, arrived 12:53:34, on `scratch/read_c`, the 12:26
  build; folded 12:53–13:06): **HIGH 3, MEDIUM 6, LOW 11**, every one tested at source and true, and every one folded — the six
  Bleed readers' index row only at the fresh reader's fold, which found it still saying two. The HIGHs: the design page's per-class rune counts, stale
  beside LP's own eighty and eighty-five, because HEAD's sentences wrap across lines and LP's first fold missed them (master.html
  now says the Warrior's eighteen, the Mage's twenty-one, the Cleric's twenty and the Hunter's twenty-one); the state's ruling
  item 7 calling Blood Loss's breadth step *not taken* where the code takes it (item 4 now says it is counted wherever
  afflictions are — the Trapper's and the Survivalist's breadth, the harvest — and item 7 no longer holds it); and **six gates
  byte-identical to HEAD and red on recon 0** (`check_gv`, `check_gx`, `check_he`, `check_hf`, `check_hk`, `check_ho`), two of
  them no prediction named, while this report said LP repaired nine — each is repaired, and the count is 23 gates now. The
  MEDIUMs: `CLAUDE.md` and the design page naming three gates where a rune that feeds on a shared mechanic adds a fourth; six
  Bleed readers nothing writes, where the state named two (FOUND item 2); Blood Loss's glossary entry saying cards and runes feed
  on it, where one rune does; the shared-mechanics entry leaving out the core rune; the state's routing for the sim's figures
  missing FOUND AT LP; and **seven green gates whose helper calls itself the drop's union and asked the rune door the census's
  way** (`check_hw`, `check_hr`, `check_ia`, `check_hp`, `check_ho`'s own, `check_jg`, `check_jh`), green only because no arm
  picked a rune that feeds on Bleed — each passes `Run.party_builds()` now (FOUND item 6). The LOWs: Crushing Blows' words a chip,
  not a log; the design page's *four* and *three* Bleed runes; which tiles carry the line; `CLAUDE.md`'s HE §1 bullet still
  covering the Slaughterhouse; the design notes' *half* (seven of the ten cards that build do it inside a handler or through a
  companion); a `classes.gd` comment; the archive cut's header; the archived items' triggers in KR's and LF's index rows; the
  look-list row's *Driven headless*; `run_state.gd`'s header; and `check_lp`'s baseline row still at 89.
- **Recon 0, on the code alone** (§8): 18 targets red, every cause repaired; two (`check_hk`, `check_ho`) no prediction named.
- **The positional reads**: the mechanical passes (`route/pos1/`) took 489 reads of the battery that pick by place and settled
  83 (SAME BY HUNK 69, SAME BY WINDOW 5, LINE-SHIFT BY WINDOW 5, SAME BY OCCURRENCE 4); four readers took the other 406
  (`route/positional_lp_a.tsv` to `_d.tsv`, each read emulated on HEAD and on the candidate). **Reader A: STANDS 40, LINE-SHIFT 45,
  IN-PLACE 17; reader B: STANDS 45, LINE-SHIFT 41, IN-PLACE 16; reader C: STANDS 26, LINE-SHIFT 64, IN-PLACE 11; reader D: STANDS
  50, LINE-SHIFT 40, IN-PLACE 11 — OFF-SUBJECT 0 and UNPORTED 0 on all four**: every read still asks its question on LP. The
  LINE-SHIFTs move with LP's inserts above them, the text read identical (`battle.gd` +3 to +64 lines, `run_state.gd` +125 to
  +130, `classes.gd` +80, `unit.gd` +5, the design notes +20, the glossary +24, the state archive's new cut +48). The IN-PLACE reads
  land on LP's own entry or population: the stamps and the newest changelog entry on LP; `check_di`'s sites 232 → 233 and
  `check_ft`'s 232 → 233 (no source 88 → 89); `check_dj`'s walks of `heroes` 167 → 170, its filtered set still 27; `check_gx`'s
  gated runes 42 → 41; `check_ea`'s, `check_da`'s and `check_dw`'s populations taking `check_lp.gd`, none accused; the chip walk
  taking Blood Loss's *Lo*, shared with none; the state's index two rows longer, LP's FOUND row 343 B under its 400; the Volley's
  shop label and picks tile carrying its line. Their soft spots hold today and none is LP's to fix (FOUND item 9). Nineteen reads
  the census of record (`docs/reports/IT-positional-census.tsv`) describes as they stood before a later batch moved them; each
  reader read the gate as it stands (FOUND item 9).
- **The literal sweeps** (`logs/litsweep_1.tsv` to `_3.tsv`) **and the pin sweeps**: the first ran across a half-built lane and
  is discarded (`PROGRESS.md`, 12:42). On the 12:43:28 build: LOST 18, MOVED 2,071, GAINED 928. **On the candidate** (13:09:03,
  `litsweep_3`, 43 files compared): **LOST 23, MOVED 2,474, GAINED 277**. The LOSTs: in `docs/state.md`, the names the archived
  blocks and the re-written WHERE carried (`draft_screen.gd`, `spec_choice_screen.gd`, `_draw_screen`, `windup`, `unbroken`,
  `_discard_intent` and others), each held by a gate that reads the scripts, not the state; in the design page, *seventy* and
  *nineteen*, the number words `check_fs` and `test_batch_cb` keep in their maps, and *and Slaughterhouse*, `check_ij`'s
  glossary pin; in `scripts/runes.gd`, *Bloodlust*, a comment beside the Slaughterhouse's old row, held by eight gates that read
  `classes.gd` and none `runes.gd`; in `scripts/battle.gd`, `butcher_rune.has_engine(`, `check_lp`'s own absence needle; and in
  the repaired gates (`check_ez`, `check_gv`, `check_hf`), the words each repair re-wrote. Every holder of a LOST or GAINED literal
  is a battery target and rode subset 1 or the run of record (§8). The pin sweep (`logs/pinsweep_3.out`, 47 edited files): 2 rows —
  `check_ho`'s needle on `run_state.gd`'s drop, which its repair re-pointed, and `check_gv`'s `"%s"`, a format placeholder in the
  repair's own needle, unmet on `check_lp.gd` and asked of nothing (`check_gv` 1088 / 0).
  **After the folds, on the tree of record** (`litsweep_4` on dev's 13:58:45 build, `litsweep_5` on r0's 14:32:18 build, 47 files
  compared — the two new files, `check_lp.gd` and `docs/reports/LP-routing.md`, counted now): **LOST 23, the same 23**; GAINED
  1,310, of which 771 are `check_lp.gd`'s and 255 the routing record's (new files: every literal in them is GAINED), and the rest
  the candidate's 277 with seven more and none gone — *Feeds on: Bleed* in `scripts/runes.gd`'s comment (held by `check_lp`);
  four in `pin-manifest.json`, the derived file naming `check_lp`'s needles; the state's projection *-14.24* (`check_it`'s *4.24*
  asks `docs/reports/DA.md` only); and *final* in `project.godot`, r0's own lane name, a word `test_batch_bl` holds as a tally
  key and never asks of that file, which is never committed. The pin sweep (`logs/pinsweep_5.out`): the same 2 rows.
- **The controls**: eighteen on the final gate (§7, §8): seventeen, and K16 for the fresh reader's find.
- **The fresh reader** on the assembled report: `report/fresh_reader.md.arrived` — launched 13:31:57 on `scratch/LP_draft1.md`, finished 13:48:26: **HIGH 2, MEDIUM 8, LOW 15**, each tested at source, every one true and every one folded. **HIGH 1**: the draft said a rune carries *Feeds on: Bleed*; `Runes.mechanic_lines` is called by no screen, and a rune tells the player through the note (FOUND item 10; the report, the glossary entry and the state say so now). **HIGH 2**: the floor statement merged the new text's reader with the close-read and hid that the close-read's third list was LP's own sweep, not IV §0.1's whole read; it names both now, and the new gate and the positional reads. **A code defect, MEDIUM**: Red Sacrament booked and showed what it asked for, not what the healing door landed, so a hero who cannot be healed showed *+N Red Sacrament* and the readout and Reprisal's ledger booked healing that never landed — fixed (`battle.gd` keeps the door's answer, as every other heal does), driven by a new `check_lp` §6 arm (90 → 91) and caught by K16. The other MEDIUMs: the census credited with three things it did not say; the new text's reader's time and build; the six Bleed readers' index row still saying two; FOUND items 9 and 10 carried into the state (its items 7 and 6); recon 0's population reds split from its pool reds; `check_kf` green on a table row, not a repair; and the nineteen moved rows, two of them falls and one untraced (§8). The LOWs were words, counts and cross-references — nine builders and Summon Companion, not ten; seven cards refused; the primed boards; two fights; the queued cache driven, not walked; `ENGINE_READ`'s 41; the 38th status; no ARCHIVE mark; the census's time; §7's draft tiles; the note's other two surfaces; ruling item 6 against the state's; c1's launch at 12:30:12; Iron Will, which never meets Blood Loss; the six other drop-union helpers. The state took 510 B for them (FOUND AT LP items 6–7, the index row, ruling item 6, and the room's own figures), and closes 25 B under its ceiling

## FOUND AT LP

1. **THE RAMPAGE ARM NO CARD REACHES.** `battle.gd`'s `"rampage"` arm of `_resolve_special` sums the warband's Bleed and lays the
   Rampage chip; no card in the corpus carries `"special": "rampage"` (`check_lp` §1 walks the arms and the corpus). The Rampage
   card is a three-hit strike that builds Bleed. Either the arm is the card's lost rule or it is dead code; which is the
   designer's (DV §1: establish why a structure is dead before deleting it). Left as it stands.
2. **SIX BLEED READERS NOTHING WRITES.** `scent_ranks` (Scent of Blood), `bloodcraze`, `blood_tithe_ranks`, `arterial_ranks`,
   `hemorrhage_ranks` and `crushing_blows_ranks` read the meter or a bleedout, and nothing in `scripts/` or `data/` writes any of
   them: they pay nothing today (the close-read's sweep; LP's census had named two). Left as they stand.
3. **TWO OLDER WORDS SAY *BLOOD LOSS*.** Crushing Blows' chip (*every %d bloodloss on the enemy team*) and Hemorrhage's log line
   (*Crippled by blood loss*) name the meter or a bleedout, not the new status. Words on a chip and in the log, the designer's to
   keep or change (RULINGS OWED 7).
4. **S4-176 STAYS PARTLY.** `check_lp` §1 holds every status the corpus's casts laid on a foe (41) to `DEBUFF_IDS` or
   `DISPEL_NEVER`; runes, talents and engines lay statuses outside a card's cast, so the rule is not held at every apply site.
   Re-read in place in `docs/reports/IU-rules-census.tsv`.
5. **NO SIM MET A SHARED MECHANIC.** No recorded figure met Blood Loss or a rune that feeds on Bleed; the state's *THE SIM's
   RECORDED FIGURES* line says so.
6. **A COUNT TAKEN WITH NO BUILDERS BESIDE A DOOR THAT PASSES THEM: FOUR GATES RED, SEVEN GREEN.** The census of every gate a
   shared mechanic could reach (LP's work folder, `report/census_readers.md.arrived`) left open what a caller passing no builders
   means, and LP settled it as *not asked* — so the census's reading named `test_runes` green. It, `check_fm` §4 and `check_hk`
   §1g count a hero's pool that way beside a door that passes `Run.party_builds()`, so each ran one grant, one roll or one drop past
   the pool and reddened on recon 0; `check_ho` §1a pinned the drop's call as it stood. **Two of the four (`check_hk`, `check_ho`)
   no prediction named.** The new text's reader then found seven green gates whose helper calls itself the drop's union and was asked the
   same way (`check_hw`, `check_hr`, `check_ia`, `check_hp`, `check_ho`'s own, `check_jg`, `check_jh`): green only because no arm
   picked a rune that feeds on Bleed. All eleven count through the door they sit beside now (§8).
7. **LP's FIRST RUN OF ITS OWN GATE FOUND FOUR THINGS** (89 checks, 4 failures): Rampage (item 1); a door that did not pass the
   builders (the fight's engine roll call, mended); the Blood Loss cut hidden on the Warden by his guard's cap on a blow (the drive
   moved to the Mage); and Red Sacrament healing more than its 3% on a hero whose healing is raised (the gate now reads the
   healing door, as the rune does). Each was the gate asking a true question.
8. **THE BLOCKS' READER ARRIVED A MINUTE AFTER THE FIRST EDIT REACHED A LANE.** Lane A's floor puts it before. LP's first build
   reached dev at about 11:38:45, and the reader's verdicts arrived at 11:39:49 (`LP-routing.md`). The edit was code only:
   no document the reader read was touched before 12:08, and every UPDATE it named was built after it arrived. So the slip
   changed nothing built, and it is recorded rather than explained away. The routing of record itself was taken at 11:26:13,
   before any edit.

9. **THE POSITIONAL READERS' SOFT SPOTS, AND NINETEEN READS THE CENSUS DESCRIBES AS THEY WERE.** Every read holds today (§9).
   Three stand nearer an edge for LP. `check_gw` counts 96 hand-set rune fields against its ceiling of 96, on HEAD and on LP
   alike (`check_lp` sets none), so any new `.rune_x =` in a battery target reds it. A picks tile that carries a tag and LP's line
   keeps one line of its words (`PK_DESC_LINES`, three, less one for each; the hover keeps them all), and `check_gs` §4b's read of
   the Volley's tile accepts any word-cut prefix. `test_batch_ce` §4's Hymn window ends 26 characters past its needle. The rest
   stood before LP: `check_ez` §4's sweep walks only runes written for a lineage, so the three new class runes, like every class
   rune before them, are outside it; `check_dj` counts a companion filter only on the walk's own statement; the stamp reads
   compare two-letter codes as strings; `check_ea`'s window ends at `run_state.gd`'s last function. Nineteen reads in
   `docs/reports/IT-positional-census.tsv` are described as they stood before a later repair moved them (reader A's 112–114 and
   285, and twelve IT, IU or KJ had repaired; reader B's 120, 270 and 271): each reader read the gate as it stands, and the census
   is not mended here (`route/positional_lp_a.tsv` to `_d.tsv` in LP's work folder).
10. **A RUNE's *FEEDS ON:* LINE IS SHOWN NOWHERE.** The decision gave a rune the card's line, and LP wrote it
   (`Runes.mechanic_lines`: *Feeds on: Bleed*, *Builds: Bleed*), which `check_lp` §2 holds to the table — but no screen calls it. A
   rune tells the player through `Run.mechanic_note` instead: the picks tile, the shop's label and its hover on the hero window,
   every place a rune is chosen or worn. This report's draft said the line was shown, and so did the glossary's Shared Mechanics
   entry; the fresh reader found both, and both say what was built now (NEEDS A RULING item 6 names the other way).
11. **`check_gp`'s ROW WAS MOVED OFF A READING OF CODE THAT LATER CHANGED.** Recon 0 ran on LP's code as it stood at 11:44:56;
   seven minutes later the builder door began counting each hero's opening kit, which re-rolls `check_gp`'s seeded road. The row
   was moved to recon 0's 444, `check_gp` reads no document so no subset carried it, and the run of record read 452 — a NOTICE,
   not a failure, traced by two probes after the run and its row moved (§8). A recon run on the finished code, the floor LO ran,
   would have read it before the run; LP ran none.

**The state's FOUND AT LP carries items 1–5, item 10 (its item 6) and item 9's `check_gw` ceiling (its item 7)** — what a next
batch walks into. Items 6–8 and 11 are this batch's record of how it verified itself, and stay here: item 6's door rule stands in
`CLAUDE.md` (the three gates' block: a shared mechanic's gate is `Run.party_builds()`), item 7's four finds are mended, item 8
changed nothing built, and item 11's row is moved and its cause traced.

## NEEDS A RULING — SHARED MECHANICS, BLEED FIRST; LP's OWN CALLS

*Each is built, and its way back named; the state's LP's RULINGS OWED carries the same seven. Balance stays parked: every figure
is provisional, and none is put here as a question.*

1. **The lines are measured** (§1): from the cast census, not the cards' words. **Else**: the lines on the hover alone, or none.
2. **Summon Companion builds through Canis, and the Volley builds** (LP's calls, §1): so nearly every group with a Hunter but the
   Sharpshooter opens the gate. **Else**: either row dropped (`MECHANIC_CARDS`' *via*, `MECHANIC_ENGINES`).
3. **The gate is a builder someone here has equipped** (§4; HE §1 overturned in part): a seated card or an equipped core rune,
   whoever holds it; the Slaughterhouse off Blood Frenzy's row; a run modifier no builder. **Else**: the Slaughterhouse back on
   Blood Frenzy; the wearer's own builders only.
4. **Blood Loss** (§5): enemies only, 2 turns, 15%, cleansable, no source, and counted wherever afflictions are (the Trapper's
   and the Survivalist's breadth, the harvest). **Else**: on heroes too; out of those counts; a figure, parked.
5. **The three runes' names and words are drafts** (§6; rune text is the designer's): *Searing Wounds* and *Wounded Quarry* were
   renamed in flight. **Else**: the designer's words and names.
6. **The tile's line** (§3): gold when someone here answers, grey when nobody does; names dropped when too wide (the hover keeps
   them); one of the tile's three lines of words; a rune carries it, not the card's line (FOUND item 10). **Else**: the hover alone;
   a rune's words carry the line too (`Runes.mechanic_lines` is written and held; wiring it is one call at each rune surface).
7. **Not taken, and open**: the next shared mechanic (one a batch, after the designer plays Bleed); Bloodletting paying more; the two older *blood loss* words (FOUND AT LP item 3).

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

No gate. LP made 38 repairs in 23 gates to the counts and doors it moved (§8); none asked its question of a surface LP removed.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LP ran Lane A's floor (`docs/instrument-rules.md`): the routing
   of record before the first edit; the blocks' reader and the census of the gates a shared mechanic reaches, briefed before the
   first edit (the first arriving a minute after it); the premises read at source; the literal sweeps; the documents replayed from
   HEAD; the new text's reader (`report/close_read.md.arrived`); the close-read's third list taken by LP's own keyword sweep of the
   unopened blocks inside the working read (13:06; 14 found, 1 weak), as at LN and LO, **not IV §0.1's whole read of them by an
   outside reader**; recon 0 on the code alone; a new gate (`check_lp`); the positional reads (489: 83 settled mechanically, 406
   by four readers); 18 controls; the fresh reader on the assembled report; subsets 1 and 2; the run of record (218 targets) and, after it, two probes of `check_gp` and the readers of `baselines.json` on the tree with its moved row; the listing on the landing tree; the landing and the two ceiling
   readings.
2. **What was decided, and what is out of scope** — Bleed as a shared mechanic: the lines, the picks screen's line, the gate on a
   builder someone here has equipped, Blood Loss, three runes, the Slaughterhouse on Bleed's gate. **Out of scope at LP**: every
   figure (balance parked); every other mechanic; talents and relics; team-ups (rejected 10 December). **Still open, the
   designer's**: LP's RULINGS OWED; LO's, LN's, LM's and LK's RULINGS OWED; LH's items 4 and 5; LG's items 2 and 5; LF's items 4–6;
   LD's items 2–14; KJ's RULINGS OWED items 1–8; KI's item 1; the readings KK to LD and LF's to LP's (their RULINGS OWED, those the
   state's WHERE names as archived aside); the look-list rows open, SHARED MECHANICS among them. **Parked by the deferral**: KQ's
   three questions, KP's two, GU's two prices and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LP.md`); the decision (`DECISION_LP.md`); HEAD's
   bleed census (`logs/bleed_census_head.out`); the readers (LP's work folder); every fact about the code as a file and a
   function (THE RECORD's FACTS, §1–§6).
4. **The open questions, both branches decided** — LP's calls are decided both ways in NEEDS A RULING; every change is built and
   its way back named. **The next mechanic is not named**: the designer plays Bleed first, then names the next (one a batch).
5. **The room** — `CLAUDE.md` 553,337 B, 39.63 KiB under its 580 KiB; `docs/state.md` 532,455 B, **0.02 KiB
   under its 520 KiB** (LP archived 3,370 B — KR's readings 2–7 and 9, LF's items 1–3 and the changelog's record of FU's red —
   and wrote 6,342 B). **The next batch archives before it writes**: LM's archive census has one Medium row left (B5, the
   stamp gates' record, which carries a live caveat) and its Low rows; each is re-tested before anything moves.
