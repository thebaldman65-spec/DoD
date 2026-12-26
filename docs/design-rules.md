# Dawn of Decay — standing design rules

Every standing game design rule and standing reference, condensed. Each entry says what the rule is; the batch that set it is in brackets (the full wording and the argument are in `DoD-archive/CLAUDE-2026-12-18.md` and `docs/reports/<CODE>.md`). Fight-resolution rules also live in `docs/combat-rules.md`; verification rules in `docs/instrument-rules.md`.

A claim marked `RULED, NOT BUILT` is decided and not yet in the game. A rule here states what the game IS.

## Contents

- [Combat](#combat)
- [Runes and engines](#runes-and-engines)
- [Rune seeds](#rune-seeds)
- [Abilities and the draft](#abilities-and-the-draft)
- [Talents](#talents)
- [Classes](#classes)
- [Enemies and bosses](#enemies-and-bosses)
- [The run: map, rewards, items and economy](#the-run-map-rewards-items-and-economy)
- [Difficulty](#difficulty)
- [Screens and player-facing text](#screens-and-player-facing-text)
- [Save and load](#save-and-load)
- [Code and architecture](#code-and-architecture)

## Combat

### The skill check: four cases, one parametric bar [CM; CN; CS]
Normal, gated, defensive, and the Sharpshooter's SEQUENCE (documented in master.html §4.2) share one bar and zones, defined by a PROFILE. `battle.SC_PROFILE_DEFAULT` is authoritative (every caller except the Sharpshooter's basic): editing it changes every check. `check_cn.gd`'s `WANT_PROFILE` pins the values by number, so moving one is two edits (move the pin, never loosen it) [EY]. `centre` is wired and unused; `presses` > 1 is the Sharpshooter's basic only. Zone rects are resized per cast (`_apply_sc_profile`), grading and drawing off the same dictionary. The bot never runs the bar (rolls a grade off fixed probabilities), so a widened window is invisible to every instrument.

### Difficulty is bought with sweep_time, not half-widths [EY]
Difficulty = half-width × `sweep_time`. Ease difficulty by slowing `sweep_time`; widening `perfect_half`/`good_half` was priced and NOT taken — do not re-propose (half-widths are fractions of the track, so wider zones visibly change the bar).

### Every profile: vary the character, hold the difficulty constant [CN; GC, designer]
A profile expresses identity, not difficulty; the Perfect window is authored as a FRACTION OF SWEEP TIME. The one exception is the Sharpshooter (opt-in): a fixed offset of 15% less timing tolerance than the default at every press count (`SS_SEQ_OFFSET` 0.85), taken against `SC_PROFILE_DEFAULT` in `_sharpshooter_basic_profile`. His `sweep_time` is the literal `SS_SEQ_SWEEP` (0.52 s), but his half-widths scale by `SC_PROFILE_DEFAULT["sweep_time"] * SS_SEQ_OFFSET / SS_SEQ_SWEEP`, so a change to the base sweep reaches him in full as tolerance, not pace. The Long Draw rune (adds a press per stage, lifts the cap by one) is sanctioned and opt-in because bought. No relic changes the bar.

### Where the check comes off [CN §2]
`Ability.runs_skill_check()` is the one answer, asked on the cast path; `check_cn` prints the live population. Remove the check where the grade multiplier has nothing to multiply — judged on the BASE effect only, not on fields alone: `Ability.DAMAGE_SPECIALS` names `special` handlers that deal damage/BD (damage inside `if is_perfect` only does not count). Whether an orphaned bonus is removed or folded is a separate question. Overrides: heals keep their check (`Ability.HEAL_SPECIALS`, authored); shields lose it; pure debuff appliers lose it; Break damage counts as something to multiply; `Ability.NO_BAR_BY_DESIGN` (Call of the Wild) deals damage with no bar, the designer's to rule on. A gated ability always keeps its bar. Basic attacks resolve at a fixed Good except the Sharpshooter's (read off slot 0 and the held engine, not a name). The no-check test sits ABOVE the autoplay roll. Clear `perfect_text`/`perfect_id` wherever a bonus was folded.

### Gated checks [CM; CN §2]
Nothing is consumed until after the grade; a gated Sloppy is the cancel path with the turn spent; no refund path. `_grade_skill_check()` takes no arguments and never learns the ability; `_run_skill_check`'s `mode` ("" / "gated" / "defensive") picks only top line, tint and orientation card. NO HEALING OR REVIVAL ABILITY IS EVER GATED (`check_cm.gd` asserts over the corpus). The gated tell is `Classes.GATED_TELL`, one string on ability button, battle tooltip and draft card (the bar prints its own line), never authored into a description.

### The defensive check can only mitigate [CN §2]
Perfect brace = ×0.85 damage, ×0.75 Break (`DEF_PERFECT_DMG`, `DEF_PERFECT_BD`); Good and Sloppy are identical and never worse — `_defensive_brace` returns a boolean, so no third outcome. `_has_defensive_check` is the one answer to "does this unit get a defensive bar"; it reads `u.stance` directly, not `_stance_satisfies` (a Feigned Guard grants none). No bar for a counter, nor for an attack carrying a `special` (refused before drawing; the Perfect mitigation sits in the shared door). Pacing is uncapped on purpose; a cap is the designer's call.

### Fight-resolution rules live in docs/combat-rules.md [GR §2, designer]
Opened when a batch changes how a fight resolves. Holds: clamped call sites / why `update_status` is not clamped [CP §0]; hard control lands on a boss only once Broken [CR §1]; enemy intent store and re-validation [BL §1]; recap ledgers [BL §2]; crit chance above certainty becomes crit multiplier [EW; EX]; charges/on-hit count hits, not casts [BR §1]; a status is applied with its `src` [DI]; `heroes` excludes companions, `companions` holds them [DJ §1]; a widening is done when the effect arrives [DK §1]. A rule about a fight that is also about a card, rune, engine, talent, ladder or run stays in the main rule file.

### A pure buff costs half a swing [CY §1; CZ §3, §4]
A pure buff's initiative delay is capped at half the basic attack's: `Ability.BUFF_DELAY_CAP` = `BASIC_DELAY * 0.5` (`BASIC_DELAY` lives on `Ability`, authored once; never write the 1.0). The buff still pays resource, cooldown and half a swing; never make it free. "HALF IS THE DESIGNER'S FIRST GUESS AND IS FLAGGED, NOT TUNED."
- Pure buff: an ability whose entire cast-time payload is statuses (or status-backed flags) on the caster or living allies — no damage, Break damage, heal, resource, Pressure, cooldown, initiative, summon, revive, purge, nothing written to any enemy. Derive by walking `battle._resolve_special`, never `damage`/`pressure`. `Ability.PURE_BUFFS` is the set; `check_cy.gd` re-walks it.
- Excluded: heals (`HEAL_SPECIALS` plus `heal` fields is the one answer), shields, anything with a second payload, every enemy ability.
- Shields take the cap (CZ §3): a shield is a consumable absorb pool or charge count (percentage mitigation for N turns is not one). Divine Shield, Interpose, Nexus Ward (`magic_barrier`), Mantle, Mirror Image, Vespers, in `Ability.SHIELD_SPECIALS`, a separate list; `Ability.takes_delay_cap()` is the one union `make()` asks. Heals keep full price; `check_cz.gd` asserts its `HEALS_STAY` stay above the cap.

### The delay ladder [CZ §4]
`BASIC_DELAY` 2.0 (a swing) → `BUFF_DELAY_CAP` 1.0 (half) → `Ability.DELAY_FLOOR` 0.5 (cheapest an upgrade can buy; half the cap). Each rung is written against the one above. Zero is deliberately absent: an upgrade must not buy what a node would grant (`free_swap`, no node writes it now). Mana Shield's `minf(eff_delay, 1.5)` is an inert clamp kept so the discount cannot raise the cost. `check_cz.gd` asserts Swift changes the delay of every ability `upgrade_fits` fits.

### Conjunctions: two afflictions on one body make a third [HS §2, designer]
Two statuses `battle.CONJUNCTIONS` pairs, meeting on one body, become ONE status (one chip) carrying both. Built from one
ability TIER 1, two TIER 2, three TIER 3, each stronger. The table is the whole vocabulary; a pair not in it does nothing.
Six ship: Rupture (Burn + Chilled), Seize (Chilled + Cripple), Marrowfire (Sunder + Burn), Foxglove (Poison + Mocked),
Reckoning (Ruin + Stunned), Pitchfire (Tarred + Burn) [LV].

### A conjunction is additive [HS §2; HR §4c]
A conjunction never removes what it is made of.

### One entry carries its ingredients whole; components are presence [HS §2; KZ]
`BattleUnit.compose` keeps each ingredient's turns, power, tick, stacks and `src_name` in `parts`. `has_status`,
`get_status`, `status_power`, `status_stacks`, `update_status`, `remove_status`, `set_chilled_stacks`, `set_ruin_stacks`
find an ingredient inside a composition; `get_status` returns the ingredient's live entry. A reader walking `u.statuses`
itself sees only the composition (the chip row and a cleanse only).

### Breadth counts ingredients [HS §2]
A reader counting distinct afflictions uses `base_statuses()`: a tier-N counts N, the composition none. Never count
`DEBUFF_IDS` against `has_status` (counts composition AND ingredients). A new breadth reader owes the base view.

### Nothing runs twice; what each conjunction adds [HS §2; JZ §1, designer; KU; KX; KY; KZ]
The Burn in a Rupture ticks once, as the Rupture's (`_dot_pass`); the chill slows once. Riders:
- Rupture: its own half dealt at the start of its maker's turn (`TICK_BREAK`, `_dot_tick_rider`, `_conj_maker_tick`), or
  with the Burn's tick when no standing hero made it.
- Seize: added once, as it forms (`FORM_LAYS`).
- Marrowfire: Sunder deepened a step of Sunder's own figure on Rupture's two timings, down to the no-armor depth
  (`TICK_DEEPEN`, `sunder_floor_depth`), via `update_status`; only writes deeper; a re-laid Sunder keeps the deeper.
- Foxglove: a stack on its Poison on the same two timings, timer untouched (`TICK_GROW`, `poison_grow`); one writer of a
  Poison's words (`_poison_words`).
- Reckoning: its Ruin primed once as it forms, whatever the count (`FORM_PRIMES`, `_conj_form_prime`), via `_prime_ruin`;
  a standing primer is not doubled; with nobody to answer for the Ruin (`_living_occultist`) none is laid.
- Pitchfire: its Burn's tick reads a fire resistance as none and a weakness as it is (`TICK_UNRESISTED`, `_dot_pass`) [LV].

### A conjunction's chip says what each ingredient is doing [LV, designer]
One line an ingredient: its label, its effect in its own chip's words, its turns (`BattleUnit.ingredient_words`,
`_resync_composition`). A new ingredient's own chip text is what its line will say; `check_lv` §11 holds every row to it.

### A conjunction's clock is the shorter ingredient's [HS §2; HT §1.2, §1.3]
Each ingredient keeps its own clock; the composition's is derived (`composition_turns`, permanent = endless). When the
shorter runs out or a consumer eats an ingredient, the composition dissolves and the survivor stands alone with what it had
left. A CLEANSE takes it whole and books a Sanctity event per ingredient.

### A re-applied ingredient runs its own rule [HS §2g]
Burn adds its turns; Chilled adds a stack and resets its clock; the composition's clock follows as the shorter. A card writing
an ingredient's clock directly (Flamewave, a skim) does the same. Refusing the re-application is rejected.

### An enemy mender's rite thaws the chill inside [HT §1.4, ruled; HW §0; KJ]
No warband kind carries the rite since KJ; its arm (`cleanse_allies`, `_resolve_special`) stands and this binds it. Candidates
carrying a chill are ranked and thawed by the chill (`_rite_chill`, `set_chilled_stacks`): one stack off, the Rupture stands;
at the last stack the Burn stands alone. A Rupture is never lifted whole by it. A reader taking a status through a generic
cleanse then asking for a specific id must ask through the lookup.

### Conjunctions are made only at the status door [HS §2; HU §2; HT §1.5; KU; KX; KY; KZ]
`_apply_status` calls `_conjoin`, nowhere else. Every route by which Burn, Chilled, Cripple, Sunder, Poison, Mocked, Ruin or
Stunned takes hold goes through it (`set_chilled_stacks` writes nothing on a body without a pile); a new route around the door
breaks the rule (`check_hu`, `check_ku`, `check_kx`, `check_ky`, `check_kz` §2). It applies to every body, heroes included.

### What a conjunction does as it forms goes through the status door [KU; KZ; KX, designer to confirm]
Its own half, where a status, is laid at `_apply_status` the moment it forms (`FORM_LAYS`, `_conj_form_rider`), so boss
immunity until Broken and Ironclad hold; it is the completing hero's landing (Downwind carries it); laid once per forming.
A Reckoning's primer is the Ruin's own, laid sourceless as a tenth stack's — no hero's landing, not carried by Downwind. A
trap's Reckoning blasts as it springs (`_spring_primer_blast`); a Suffering drip's forms blast at once. An ingredient joins
one conjunction: a partner must stand alone, and `CONJUNCTIONS`' order decides; the first to form keeps its ingredient.

### A meter state is not a conjunction half [HU, designer; HU §4]
Broken and Bleed are meters, not conjunction halves. Broken is not a debuff any count reads (`count_debuffs`,
`_status_count` exclude it). The Occultist's Madness gate is boss-gated on Broken and is owed a Break card in his pool
(CE §3), not a conjunction.

### Break stays out of conjunctions entirely [LT item 7 declined, designer, 21 Dec]
Break is neither a conjunction ingredient (the meter rule above) nor a conjunction trigger: a Break never turns a status on
the body into another (LT's proposed Break-trigger table was declined). Break's own escalation and trim are in
*The eight shared mechanics* below.

### A tier 3 must do something no card can do [HS §2]
E.g. empty a Break bar, invert a resistance, cancel a wind-up — never only big damage. None is built.

### Rupture's one figure [HT §1.1; HS §3a, designer]
`RUPTURE_BREAK_PER_TICK` is the designer's to tune from play, pinned in ONE place (`check_hs` §3a); its watch condition is
written beside the constant; the sim's Break is not a guide.

### The combat log is a conjunction's instrument [HS §5]
The log shows it form, tick (Burn and its own half apart), an ingredient re-applied or written, and its end and why. Every
name comes off the data (`STATUS_INFO` composed row, ingredient labels), never a literal.

### Elemental Weakness is a resistance, not a multiplier [GN; LI]
Magic Burst's: lowers resistance to every school but physical by `ELEM_WEAK_PCT` points for `ELEM_WEAK_TURNS`, through one
door `_apply_elem_weak` (never writes a standing weakness down). Read at `_blow_resist`: a strike and a hero card's own blow
(`_special_raw`) see it; a tick, a trap and a side blow (Arcane Arrows' fork, Arcane Echo's repeat) do not. Element-blind.

### The Sharpshooter's pity meter [HB; HC §5, designer]
`BattleUnit.crit_pity`, never `second_resource`. +`PITY_CRIT_STEP` per ATTACK cast that landed a counted blow without a crit;
any crit in the cast resets it; it moves ONCE per cast after the strike loop (area attack on three = one step); every strike
rolls on the cast's opening value. One writer `battle._note_pity`; read into the roll's total; shown on the Lethal Aim chip.
No cap (the reset bounds it). "Landed" is BR §1's word (`docs/combat-rules.md`); only damaging blows count.

### The Sharpshooter's crit multiplier [HB]
`BattleUnit.SHARPSHOOTER_CRIT_MULT` (+0.50) is added inside `lethal_crit_mult()` (the one implementation the strike loop,
nameplate and sim read); his crit opens at x2.5.

### Uncapped-meter governor table [BJ §3b; BS; EU; FT; FU §2; FV; GK; HS §1; KZ]
No meter is ungoverned.
| meter | governor | where |
|---|---|---|
| Overburn field total (burn turns) | flat cap: +2% a burn-turn to +40%; no drain | `_overburn_mult`, `OVERBURN_STEP`/`OVERBURN_CAP` |
| Loyalty (per beast, no ceiling) | the beast's death; `BOND_MITIGATION_MAX` 0.75 clamps Savage Presence; `BOND_CONVERT` 8 changes what a stack pays, not how many | `_on_beast_death`; `_bond_convert` beside `BOND_STEP`; `_loyalty_cap` returns `LOYALTY_UNCAPPED` |
| Focus (uncapped; Spray caps 50) | fixed-100 conversion: first 100 points buy crit chance (to +50%), past it multiplier only; Heavy Bolts moves the split down, floor 1 | `FOCUS_CONVERT`/`FOCUS_STEP`, `focus_convert()`, `focus_crit_chance()`, `focus_crit_mult()`, `lethal_crit_mult()` in unit.gd |
| Resonance (uncapped) | damage-taken cost `RESONANCE_TAKEN_STEP` 0.75%/curve point on T(N)=N(N+1)/2; nothing may modify that step | unit.gd; read at battle's strike-target block |
| Ruin (uncapped; detonates every 10th stack or when a Reckoning primes it; Open Wound decays a stack a turn; Deepening Hex takes the step to `RUIN_FLOOR`) | lifesteal capped at `RUIN_LEECH_CAP` 0.40 of damage dealt; amplification allowed to run | battle const; strike-loop leech block |
| mana_spent (Channel) | flat cap on the READ: `channel_steps()` = `mini(mana_spent / CHANNEL_MANA_PER_STEP, CHANNEL_MAX_STEPS)`; a cast books ≥ `CHANNEL_CAST_FLOOR` | `channel_steps()`/`channel_bonus()` in unit.gd; ledger at `note_resource_spent` |
| momentum | capped in the field at `MOMENTUM_MAX_STEPS`; rate-limited to one exchange a turn (a turn where he dealt AND was reached) | `note_momentum_turn()`, `note_blow_met()` in unit.gd |
| sanctity_events (static, battle-scoped) | flat cap on the read (`sanctity_steps()`); dedupe ONE event per (turn, body, status); battle reset `reset_sanctity()` in `battle._ready()` above `_spawn_units` | `note_status_event()`/`sanctity_steps()` in unit.gd |
| faith_peak (falls only on a Jubilee cast) | battle reset `_reset_faith_meters()` at battle start; one ratchet site `_gain_faith` | battle.gd |

### Resonance's two spenders stay different shapes [AT; BT; BJ §3b]
Neither is in the Mage's opening kit; both earned. Stabilize (boss pool) vents everything above a floor of 2 for Mana and a
ward; Arcane Bolt (draft pool) pays 15% of Attack a stack then HALVES the stacks. Vent-to-floor is an exit, halving a change
of slope; two spenders with one shape would be one card with two prices. The passive has no decay, cap or reset.

### The companion's blow reads a named list, not the hero block [EZ §4, divergence recorded; DU §2; GW §1; LI]
The Shared Hide ruling said the companion inherits EVERYTHING in the hero multiplier block, not a named list; what shipped is a named list (`_shared_hide_mult`): nine terms read off the companion's own buffs plus the hunter's two bond terms (Last Howl, Vengeance). Most block terms are unreachable by shape (ability-keyed; a companion holds no engine and no tree). Since LI the block's general terms are functions (`_blow_lead` … `_blow_ward`; Freezing Advance stays in the loop); a card dealing its own blow passes the door (`_special_raw`, `_special_bd`, `_special_landed`; `check_li` §2). Re-pointing the companion at the door is LI's NEEDS A RULING; the list stands until ruled. `rune_shared_hide` crosses to the companion at `_do_summon` (beside `crit_bonus`, `companion_power`), the only `rune_` field that must.

### A dead player card is a dead card; a dead enemy debuff is an exploit [DU §2; DK]
- A player effect that lands and pays nothing costs a card → narrow the words. An enemy effect that lands and pays nothing is an
  exploit → make it apply.
- `_companion_hit` reads Cripple and Chilled — and, under the Shared Hide rune, the buffs it names — and nothing else; no general
  widening (it would hang chips that change nothing). A companion's blow carries no damage type.
- A magnitude change is measured, not asserted (`check_du` §1–§2 measure ratios on seeded blows).

## Runes and engines

### The engine rune charter [GK; GO; IA §2, designer]
No specs and no core engines: a hero is a CLASS; what made a spec is an ENGINE RUNE. An engine is a rule that changes how a hero fights for the whole run — not necessarily a resource. Each class has six engine runes, the Warrior eight [LW; LY] and the Cleric seven [LZ], scoped to its class (a Warrior can never hold Burn). At class selection, before the first battle, a hero is dealt three of his class's and takes one (`Run.deal_engines`, frozen on the member; `Run.awaken` is the one door, sim included). A hero may hold THREE engine runes (`Run.ENGINE_SLOTS`, every reader asks by name; no save carries a slot count) in dedicated slots separate from the three ordinary ones. Others come from the ordinary rune pool (only his class's). Engines can be dropped and swapped, to nothing (`Run.toggle_engine`). An engine rune costs the flat rune price (150g since HK §3). `passive_id` is deleted: a unit holds `engines`, every read is `has_engine(id)`. Whether three cores dilute the directional is watched in play (`docs/state.md`; earned-third-slot lever recorded, unbuilt).

### An engine brings only what it cannot run without [GS §1; HB; HL §1; HN §2, designer]
Test per engine: without the card — with the class basic and class kit — does the engine pay anything? If not, ONE card travels (the one producing what the engine reads); if so, nothing travels. Which card travels where several serve is a ruling; a batch's derivation stands PROPOSED until ruled. `Classes.PROTECTED_CORES` carries every row and its `why`. What travels sits outside the slot count and leaves when the engine leaves. An engine that is a toggle brings the toggle: the Stances bring Guard Change (HN §2: the one unconditional swap); an enabler is in no pool. Every Hunter's class kit holds the pet, so engines bring no summons.

### RULED, NOT BUILT: there are no specs [GO; GS §1; GP; HC §1; GN]
The spec id survives as the hero's LINEAGE, set by the engine taken at class selection; since LS it no longer keys the stat block (the class's) or the boss pool (the class's); draft pools merged at GP, runes at HC §1. It still names the lineage term of the opening kit (its engine's enablers, held only while that core is), the art a lineage wears and the events that ask for one (`spec_in_party`). A hero who takes a spine has no lineage and opens with his basic and class kit.

### Stats belong to the class; block and parry to the core [LS, designer 20 Dec]
One stat block a class, `Classes.CLASS_STATS` (health, Constitution, armor, Attack, resistances), read into `Classes.hero_config` whatever cores the hero holds. Speed and the resource stay on the class config. Each figure is a placeholder: the middle value of the three old lineage blocks (a missing resistance counted 0), tuned in play. Block and parry ride the core that owns them, `Classes.CORE_STATS` via `Classes.apply_core_stats` (Heavy Plating: base Block 10%; Seasoned Fighter: parry 12%), called by the battle spawn and `Run.hero_live_config` alike; the core's text says it. A core rune keeps its passive and its opening abilities. `SPEC_INFO` carries no stat; the old lineage stat helper and the empty passive-stat helper are deleted.

### A hero is shown as "Class · Core" [LS, designer 20 Dec]
Every surface that names a hero reads `Classes.member_title` / `Run.nameplate` (or `Classes.hero_title(class, engines, chosen)` outside a run): the class, a middle dot, and the core he took at class selection (`class_core`, written by `Run.awaken`) while he holds it; dropped, the first core he holds in slot order; with no core, the class alone. A save without `class_core` reads his lineage's core. In a fight it is the hero's `unit_name`, so the log, plates and per-hero stats use it. Class-level text (the talent tree, class selection, rune class tags) names the class; a core's own card names the core.

### A lineage opens with its enablers only [GS §1]
`Classes.lineage_opening` is the lineage's term in `Classes.opening_kit` (the one kit builder); `spec_abilities` is a lineage's DEFINITION table, not its opening kit. No engine replaces the class basic; the four former override basics (Fireball, Frostbolt, Arcane Explosion, Shadowrend) are defined in `Classes.basic_override_ability` and drafted by name.

### A card that stops travelling lands on its shelf [GS §1]
It lands on its lineage's shelf in `SPEC_DRAFT_POOLS` in the same batch — never nowhere. A card entering the pool is cast both ways (with and without engine) before it enters; one refused without its engine becomes an `ENGINE_READ` row.

### A core rune is never bought; a party pick may offer one [HL §1; HR §1; IA §2; IB §0.4; HN §2, designer; feat/party-picks, designer 20 Dec]
The Peddler never offers an engine rune (`Run.peddler_rune`); a party pick (a draft's, sometimes — `Run.PARTY_PICK_CORE_CHANCE` — or a cache's), the drop and the event verb do. "The second engine is found, never bought" is OVERTURNED for party picks: a core rune taken there is slotted when its hero has a free core slot (`Run.take_party_pick`), and a draft's party pick offers one only to a hero with a free slot (up to three cores, `Run.ENGINE_SLOTS`). `Run.hold_rune` slots an engine only when its caller asks; the drop and the event verb never ask, so theirs waits unslotted on its hero. The event verb's fallback can grant a core rune once his ordinary pool is spent — kept; whether that happens in play is watched (`docs/state.md`). Class selection still slots the one taken, and its card names what it brings.

### An enabler cannot be a stat [GK]
An enabler names abilities, never a stat. Since LS Heavy Plating carries its own base Block (`Classes.CORE_STATS`), so it reads the same on any Warrior who holds it.

### Bound cards and the offer gate [GM §2; GP; GT §3; EG, designer]
An engine's bound cards leave when the engine leaves (holds by construction since GS §1). A lineage card the door refuses without its engine is a pool card and owes an `ENGINE_READ` row in the same batch (Death Ray, Resurrection are rows; Kill Command is not). The row gates the OFFER, not the hand: a copy drafted under its engine stays the hero's when the engine drops, and sits out until it returns. A bound card is never made an enabler. Cards that half-work without their engine are not gated.

### A fight keeps what it opened with [GK; GM §2]
The battle reads the member's engines once at spawn; nothing in battle writes an engine's slot state. A drop takes effect at the next fight (`check_gm` §2).

### A core rune is a directional for ability drafting [HL §4, designer]
A core rune must change what a hero optimises for, so two heroes of a class with different cores draft differently; one that only multiplies a turn he would take anyway is an ordinary rune in a core's slot. Test: name the cards it tells you to draft (Pack Bond: companion cards; Trapper: breadth; Volley: multi-hit; Ambusher: heavy single shots). A core that names nothing fails. A crest rune that only stamps a stat on four heroes fails the same test: a party rune has to read the party (composition, condition, moments together).

### Volley and the Ambusher [KB, designer]
Volley's Bleed buildup climbs arrow by arrow on one body (drafts multi-strike-one-body cards); the Ambusher OVERDRAWS — copies of a card's arrow, paid in initiative (drafts heavy single shots). Overdraw supersedes "long cooldowns"; both may sit on one Hunter.

### Crest doors built [HK §4b; HL §6; HP §1]
Of HK's eight crest doors one is built, both halves: party composition read at spawn and its condition as the fight runs. Moments together, money and companions are still new machinery (`docs/reports/HL.md` §6).

### An engine rune shows its engine's rule, at one door [GS §3; HL §2, designer]
Wherever a rune's text renders, an engine rune renders its engine's rule (the class-selection card's words), never its `desc`. `Runes.shown_desc` is the one door; `Runes.engine_text` the one builder; it reads the engine at render time, never the instance's field. An engine rune's `desc` is unread and stays in the data. The player calls it a CORE RUNE: name wears `(core)`, no `Engine:` prefix; identifiers keep *engine*. A rune's name is the data's (`Run._refresh_rune_names` renames saved runes on load). A new surface showing rune text asks the door (`check_gs` §4 sweeps for any other `desc` read).

### A rune that cannot pay without its engine sits out [GX §1, designer]
`Runes.ENGINE_READ` gates the offer; `Runes.sits_out` (same predicate via `engine_read`) gates whether a WORN rune pays; `Run.sitting_out_rune_names` is the one door. Four surfaces say it: the pouch row (Runes tab), the map's rune slot, the kit preview's line, and the battle log's opening roll call (the note's first sentence via `Run.note_first_sentence`). Nothing is written: the rune stays equipped, slot filled, payload applied at spawn; the refusal lives in each read site, so a row added by ruling owes its read site the same refusal.

### One sentence, two noun sets [GX §1; HC §5]
`Run.rune_sits_out_note` beside `Run.sits_out_note`: the opening clause is byte-identical; a rune is WORN/UNEQUIPPED where a card is CARRIED/BENCHED. An engine rune that sits out takes the rune's sentence unchanged. Both hand-broken at 44 characters (rendered as non-wrapping tooltips). `check_gx` §5 asserts shared and divergent clauses.

### No tell on the Peddler [GX §1; feat/party-picks, designer 20 Dec]
The Peddler gets no sits-out tell (a gated rune cannot be offered there while its engine is out). RETIRED for engine requirements on party picks: a party pick's card or rune that needs a core its hero does not wear says `Needs: <core> core` on its tile (`Run.party_pick_needs_label`).

### A rune whose branch needs an engine [IK §0.2, designer]
Never drafted dead (`Runes.ENGINE_READ` gates the offer); worn without its engine it sits out — GX's sentence on hover, ○ on its slot. Its words describe it as drafted and as it pays; a text false only without its engine is not false (N010, N026, N027, N030, N033, N036, N043 stand). A census reads a rune's words beside the engine its row names, never bare.

### A status is spent under its payout's gate [GM §1]
A status, charge or bank a card lays is spent under the gate its payout is read under. Its countdown or removal never sits
inside a `has_engine` block, a spine switch or a talent's guard the card itself does not require (an engine can be dropped
since GK). Census method for the next one: every status id with a spend site and every charge-like unit field, read with
its EFFECTIVE gates (the `if` chain, early returns above it, every caller's gates); a live drive with the engine gone proves
it (`check_gm` §1).

### A card's payload belongs to the ability, not its holder [GM §1; BV; HF §7, designer]
A card's own payload inside an engine's block is the same defect. Open: Shrapnel Charge, Hamstring, Pinning Shot and Called
Shot apply part of their text only while the engine is held (`docs/state.md`). Venom Coating (whole payoff in the block) is a
RULED card-gate row on Trapper: offered only while Trapper is equipped, at every door; its payload stays where it is.

### The rule engines read doors the game already has [GO; LW]
The twelve rule engines (`Classes.RULE_ENGINES`) bring no lineage, enabler or payload; each reads a door every hero passes.
Doors: a death is `unit._die()` (once a body until raised, JD §3), calling `died_cb` BEFORE statuses clear; damage is
`_report_taken`, read through the attribution frame; an effect on an enemy is `_apply_status`; a blow is `_resolve`'s strike
loop, a companion's blow `_companion_hit`. A kill outside `_die()`, damage outside the two unit doors, or a status written
around `_apply_status` is invisible to them — a new source owes the door.

### The Bastion banks blocked, parried or absorbed only [HL §3, ruled]
It banks the block roll, the parry cut and a barrier's absorb, on the body the strike loop names, whoever's work it was.
Armor, resistance and other `_prev` deltas bank nothing; a miss banks nothing. A new guard of those three kinds owes the
bank a line at its own site.

### Rule-engine names: the rune noun is the name [GO, ruled; JZ, JY ruling 4]
GO's nine internal engine names appear in no player text in any inflection; rule text, chips, floats and log say *Reaver*,
*Bastion*, *Weaver* (`check_go` §0, §12). The fifteen's texts open with their engine names and keep them.

### A repeat is the damage, never the card [GO]
The Weaver's repeat lays no status, heal, summon or Break damage and consumes nothing twice. A card wanting its effect
repeated needs a ruling, not an arm in `_echo_fire`.

### How many engines a class has is its data's [GO; LW]
`Classes.class_engines` is the one list the deal, the pouch and the gates read: six a class, eight for the Warrior [LY], seven for the Cleric [LZ]. No code or gate
writes the count; a hero is still dealt three.

### Payback: the Avenger's mark [LW, designer]
- An enemy's attack that HITS the holder marks the attacker (`_avenger_mark`, on the strike loop's blow-met line: past the miss,
  above the Block, the Parry and the ward, before any counter). Blocked, Parried and absorbed mark; an area, a taunt and a redirect
  mark by reaching him; a miss, a strike back, a move that deals no damage and a hit on another hero do not.
- It is one turn on the enemy's own clock, so its next turn ends it, lost or taken. It never stacks. It outlives the Warrior's fall.
- `_payback_mult` is asked beside Exposed (`_blow_ward`) and nowhere else, for a hero's blow: Exposed's strikes, Exposed's exceptions.
- A mark, by Common Foe's convention: in `DISPEL_NEVER`, not in `DEBUFF_IDS`.

### The Butcher's wounds [LY, designer]
- While a living Warrior holds the core, every enemy's meter holds past 100, to `Classes.WOUND_CAP`, whoever fills it
  (`_wounds_hold`, written on the bodies as `wounds_hold`). A new door that adds Bleed owes nothing: `add_bleed` asks the body.
- Only the player opens a wound: his basic attack (`_wound_opens`, read before the hit) or a card that says it bleeds a body out (Gut
  Rip). A counter and a free copy of the basic open nothing. A new forced bleedout takes the reading that keeps the moment the player's.
- An opening is one ordinary bleedout through `_add_bleed_with_burst`; everything that answers a bleedout is asked there, once.
- The core's Bleed is added by a hit that dealt damage: the strike loop, or `_special_landed` for a card with its own handler. A new
  handler that deals the Warrior's damage owes that call.

### The Mender's Renewal [LZ, designer]
- His Heal lays the real Renewal status through `_apply_status` (`_mender_lays`), so whatever reads one reads it. A Renewal with more
  healing left in all (its tick times its turns, Bloom's count) stays; a lesser one is replaced whole; the two are never added.
- The early heal is `_renewal_tick` itself, then one turn off (`spend_renewal_turn`): a new rider on a Renewal's heal goes in the tick
  and owes this core nothing.
- It is asked once an attack, after every strike and answer (`_mender_answers`, off the heroes `_mender_notes` booked at the strike
  loop's own door). Only a hit that took health books one (`take_hit`'s `lost`); a share of another hero's blow is no hit.
- A new source of Renewal answers a hit with no line of its own, if it lays the `renewal` status. Consecration's and other heals each turn are not one.

### Pounce and Common Foe are ordinary runes [HP §7, ruled; KA; KB]
The Skirmisher and the Tracker are ordinary runes *Pounce* and *Common Foe*; rules and rune ids kept, so a save reads them by
id; a saved one in a core slot leaves it on load for its hero's ordinary runes.

### "None of the three accrues" holds for the stances and Trapper only [GO §0]
Heavy Plating's climb accrues: +8% Block per unblocked hit to +40%; a block resets it; the Standing Wall halves it.

### No class has a core; spines are engine runes [FT §1; GK; IW §0.1, designer]
Momentum, Channel and Sanctity are the engines of the Rune of the Vanguard, the Invoker and the Hierophant; Focus is the Rune
of the Sharpshooter's — held like the other twenty, never given.

### A spine meter is a ledger: it pays while held and is never consumed [FT §1; BI §1]
`mana_spent`, `momentum`, `sanctity_events` have `faith_peak`'s shape (no spend). The day a card or rune spends one of them,
BI §1's antagonism (pay-while-held vs consume-at-threshold) arrives with it — check what the held half is worth.

### Spine switches have one writer [FT §1; GK]
Each payout is guarded on its own `*_active` switch, default false; its ONE writer is `BattleUnit._sync_engine_switches`,
off the unit's held `engines` at `setup` (`check_ft` §0).

### A spine's payout goes where the game already decides that thing once [FT §1]
Channel's lands in the one general damage multiplier; Sanctity's beside Permafrost and Emberkeep (status length scoped to the
applier); Momentum's is ONE function read at THREE scheduling sites, never a term in `effective_speed()` (which every
`next_time` divides by, so it would compound with Chilled, Slowed, Quick Draw and Wrath).

### Channel: a cast books at least the floor [FU §2]
Every CAST books `max(net, CHANNEL_CAST_FLOOR)` at the one spend line; no parallel cast-counter. *A cast* is that line's
`not is_counter`. The floor is a RELATION: the cheapest price a Mage card pays (`check_ft` §5); a cheaper Mage card reds it
and owes a ruling on the floor, never an exemption. Element-blind: reads cost, cast flag and floor, never the ability.

### Momentum: an exchange needs a blow met or health lost [FV §1; IV §0.4]
`momentum_taken` books health removed; `note_blow_met()` books `momentum_met` — ONE call in `_resolve`'s strike loop, below
both miss rolls, above the Block roll (`check_ft` §6c). A new defence (block, parry, absorb) resolves BELOW that line. A new
blow path reaches the door by passing that loop (as a plain attack copy, like Blood Tribute and the wind-up's landing), never
by a second call. A hero no blow reaches and who loses no health books no exchange however much he deals — do not add a
step for dealing alone. It is a second field, not a floor on the health ledger.

### Momentum and Sanctity rates [FV §2, §3; IG §2; JO §0, designer]
`MOMENTUM_EXCHANGES_PER_STEP` = 1 (at its stop; target ≈ a third of the cap by a normal fight's end). If wanted faster, the
lever is what counts as an exchange — a ruling, not a rate. `SANCTITY_PER_STEP` is set (IG §2) at about half the cap with
duration as the only payout. A rate is re-read when what it counts moves, not when what it pays moves. Since JO §0 no batch
re-runs a live pair or re-measures a rate for balance; the thinning and the rates are the designer's, judged by playing.
Potency half is worth little to the Devout (Divine Shield barrier is battle-long) and the Occultist (Ruin battle-long, no
magnitude at the funnel) until those change.

### No per-spec rate on a class meter [FU; FV]
The spread between specs is reported and never closed with a per-spec rate (that would be a spec engine).

### A spread that MOVES a threshold meter is perpetual motion [FC §2]
An effect that moves stacks between bearers conserves the pile and can cross the threshold forever; one that GRANTS new
stacks is paid for by its granter. Ask which it is before shipping; if it moves, bound the CHAIN, not the amount. The tell:
a conserved total with a rising event count. Shared Ruin's bound: a mark the Occultist primed himself jumps; a mark a jump
primed detonates in full and stops (chain length two). The flag is set only where the jump did the arming; a receiver the
jump merely deepened keeps its next detonation whole.

### A costed rune's downside may be bought back by a talent node [EP §4, designer; ES §3]
A talent node that refunds a costed rune's downside (a rune that CHARGES for its upside, as `Runes.is_cost` recognises: a field name and a sign) is not a bug: the point, the lane and the row it costs ARE the trade. Two repairs were refused and are not to be re-proposed: making the rune's term un-refundable, and moving the refunding node deeper into the tree.
A cost can hide where no sweep finds it: `exsanguination`'s promise and price are two behaviours of one field at one read site (named in `test_runes.COST_WITHOUT_A_TERM` and `check_es` §3, not suppressed); `anchor` carries a real −10 Speed that a rarity rule once hid.

### Retired runes are kept, resolvable, and each says what is lost [ET §1, designer; EO §3; EZ; FD §1; FG §3]
The entries ET retired (65; EO §3's twelve and ET's fifty-three are one decision) stay retired and unreachable. Live runes are authored beside them. A retired entry keeps its name, price, payload and desc, still resolves, and carries a `retired` string naming its batch and WHAT IS LOST (a bare `"yes"` is forbidden; `check_et` §1). `check_et` §1 counts the retired set by its own count, so an undone retirement reds.
- `eligible_ids` enforces retirement at every ROLL; an offer stored on the member is a replay, so `Run.rune_choice` (the resolution door) re-asks `Runes.is_retired`.
- Retired is not deleted: suites walk `Runes.ids()` (retired included), never `eligible_ids`; do not move a suite onto `eligible_ids` to get green.
- Stat fields written only by retired runes keep their read sites in battle code; do not delete them as dead code (`check_et` §5 ratchet: may grow, may not shrink without a line there).
- A non-empty-pool assertion is two-armed; a vacuity check must assert its own non-vacuity, not print it (`check_es` §1's sample spec must have an authored rune and draw more than one distinct rune).

### Rune content is written with the designer, one rune at a time [ES, designer; LH]
A batch may build machinery, re-scope, retire or repair. It never authors, re-authors or retunes a rune, and never presents rune content as options (listing candidate clauses for the designer to pick IS authoring). It owes the measurement and the machinery. Test: no authored `payload`, `price` or `desc` moved. LH's one-time rewording of rune/engine text (desc only, every figure and token kept) was on the designer's ask; LH's wording calls are the designer's to reverse.

### No rune rarity tiers; an offer is flat across the run [ES §1, designer]
No tiers, no rarity odds, no zone progression in rune quality; proposing a quality grade overturns a ruling. The offer is flat at every zone slot (`check_es` §1 measures three slots). The generated stat family is out of every offer path [FM §1]. `Runes.is_cost` never read rarity. `Runes.generate`'s `_zone_slot` parameter is deliberately unread (asserted by `check_es` §1). Price: see the 150g block.

### A rune is scoped to its class; gates decide what a hero can use [HC §1/§2, designer; HE §1/§4; HK §4; LP §4; HF §6; LT]
Every rune declares `class:<key>` (no spec scope) and reaches every hero of its class. At every roll (`Runes.eligible_ids`) the gates are an AND: its ENGINE slotted (`Runes.ENGINE_READ`), its CARD held (`requires_ability`), its PET present (`Runes.COMPANION_READ`), and for a rune feeding on a shared mechanic, a BUILDER equipped by someone here (`Runes.MECHANIC_READ`).
- Mapping is by code key, never display name (`spec:inquisitor` → Cleric, `spec:mystic` → Hunter). `written_for` records the lineage a rune was written for; the game never reads it (`test_runes` asserts; `Runes.build` does not copy it).
- `_scope_ok` resolves `class:` and `universal` and refuses `spec:`; a third scope `party` (the Crest's) passes for every hero [HK §4].
- No surface shows a scope band [HE §4, designer]: one tint, `Runes.RUNE_TINT`; `scope_band` exists only for the sim and instruments; a new rune surface shows no band (`check_he` §6).
- Every reader of a scope is re-pointed in the batch that moves one. Event verb `Run.grant_rune` and the sim bot's cache pick prefer an ORDINARY rune; the empty-offer sentence says *that class*.
- A queued cache's answer (`Run.rune_choice` → `_engine_seated` → `Runes.offerable`, plus `Runes.mechanic_ok`) re-asks engine, pet and mechanic, never the requirement — except a rune whose required card only an engine brings, which is an `ENGINE_READ` row (Layered Aegis).
- A rune reading a status or stance is gated on the engine that authored it [HE §1, designer]: Killing Cold and Deep Cold (Permafrost), Mirror Guard (the Stances), Bared Plate (Heavy Plating). A hero drafting an applier without the engine cannot use them (accepted cost). Where no engine lays the thing read, the rune's lineage names the engine. A ruled row's READ SITE also asks its engine (no engine, no payout, no price) [GW §3]; Bared Plate pays through `rune_bared_plate_bd`. A new rune of that shape is gated in the batch that authors it (`check_he` §0-§2, `check_gv` §1).
- Exception, a shared mechanic (Bleed first) [LP §4, designer]: its payoffs are gated on a builder (`Runes.MECHANIC_READ`; Slaughterhouse is such a row). `Classes.MECHANICS` names each mechanic, `MECHANIC_CARDS` its builder/feeder cards, `MECHANIC_ENGINES` its building core runes. The builder list is MEASURED by casting the whole corpus (`check_lp` §1), never read off a field. A feeder's gate is `Run.party_builds()` (seated cards and equipped core runes of every hero here); every door that rolls, answers or seats a rune passes it (`check_lp` §4). A run modifier is not a builder. A new mechanic = a row in each table and a census in the gate.
- Burn is the second (Long Fuse its payoff row, the Pyromancer core its engine), Break the third [LT; design/draft-and-builds.md §4, designer]: Burn's builders are `check_kv` §2's census of the cards that lay it (`Classes.conj_feeds`), held equal by `check_lt` §1, its feeders the cards whose effect reads a Burn already on an enemy, each at a named read site. Break is in `Classes.MECHANIC_ALWAYS`: every attack builds it, so `Runes.mechanic_ok` never withholds a Break row. Its Breaker mark (`Classes.is_breaker`): a card whose one-cast Break (`pressure` × hits) beats at least three quarters of its class's cards that lay any (`BREAKER_SHARE`); shown on the picks tile and as a line of `computed_block` (`check_lt` §5).
- Before gating a status rune on "no kit card lays it", find every kit card that lays it, including delayed payloads (traps, springs, later-strike marks) [HF §6]: Long Poison is ungated because Snare Trap lays Poison on spring.
- What a hero can be offered is measured (`check_gv` §3 prints it). Its no-engine half is a per-class FLOOR (`RUNE_FLOOR`) [HD §3], never an equality; a class at zero is OWED and must instead assert some slottable engine opens a rune. Since HF §1 no class reads zero; a batch thinning a class's no-engine offer moves its row and says why.
- `check_hc` keeps the doors (§1 `_scope_ok`, §2 Layered Aegis at a cache answer, §3 event verb preference, §4-§6), each negative with its positive.

### The eight shared mechanics, and Break beside them [feat/shared-mechanics; design/draft-and-builds.md §4, designer, 21 Dec]
- **The eight** (`Classes.MECHANICS`, kinds in `MECHANIC_KINDS`): Bleed, Burn, Poison (afflictions), Crit, Multi-hit (actions),
  Retaliation, Ward, Renewal (boons). Each has the same machinery: builder and feeder cards (`MECHANIC_CARDS`), building cores
  (`MECHANIC_ENGINES`; a core built on one it only feeds, `MECHANIC_ENGINE_FEEDS`), payoff runes gated on a builder here
  (`Runes.MECHANIC_READ`), every live rune's mechanics (`Runes.MECHANIC_RUNES`) and a keyword family.
- **A payoff with no builder here is labelled, not hidden** [designer, 23 Dec]: a party pick offers a payoff rune nobody here
  builds for under `Needs: a <mechanic> builder` (`Run.party_pick_waits_label`; `Runes.eligible_ids(…, waiting)`), and it is
  the pick's one entry of four that may wait, beside a card or rune that needs a missing core. Taken, it sits out until a hero
  seats a builder. Every other door (the Peddler, a single grant) still holds it back.
- **Builders are measured, never read off a name** (`check_lu` §1): an affliction is laid on an enemy that lacked it; a boon
  lays one of its statuses on a hero (`MECHANIC_STATUSES`) or, for Retaliation, makes a strike on a hero hurt the striker
  at once (health or Break; an affliction on the striker is the affliction's); an action is read from the card's Good press
  (Multi-hit: two strikes or more; Crit: a crit of its own in the strike loop, `CRIT_CARD_SITES`). A Perfect press's crit is
  the press's. Feeders are held at their read sites (`check_lu` §2).
- **Access** (`Classes.CLASS_ACCESS`): each class leans into two and dips into two; Warrior Bleed, Retaliation / Multi-hit,
  Renewal; Mage Burn, Multi-hit / Crit, Ward; Cleric Ward, Renewal / Poison, Retaliation; Hunter Poison, Crit / Bleed, Burn.
  **No access means no payoffs** [designer, 23 Dec]: a class is never offered a card, core rune or rune that FEEDS ON a
  mechanic it has no access to: `Classes.offerable` (`access_ok`) for a card, `Runes.eligible_ids` (`Runes.access_ok`) for a
  rune, and a party pick's answer (`Run.party_pick_choice`). A card or core that only BUILDS one (the Hunter's volleys, Salve,
  Spirit Bond, Tripwire, the Rune of the Ambusher; the Warrior's Interpose and Pommel Strike) stays in its class's pool and
  counts toward no mechanic for that class (`Classes.builds_of`, `class_mechanics`); Anointing, which counts hits to lay Ruin,
  is ordinary. Red Sacrament and Seared Veins (Bleed payoffs) stay held back. The targets count only the classes with access.
  A crest rune is the party's and is never out.
- **Targets** (`Classes.ACCESS_TARGETS`, the design's): a lean has a core on it, 4–6 cards, 2–3 runes; a dip no core, 1–2 cards,
  1 rune. The batch that authors content counts it against them (`docs/reports/LV.md` is the latest count, and `docs/reports/LW.md`, `docs/reports/LY.md` and `docs/reports/LZ.md` the three rows moved since).
- **The first designs' rulings** [LV, designer, 24 Dec]:
  - A Cleric with no Old Gods core answers for the Ruin her Brand of Judgment lays while no Occultist stands (`_living_occultist`).
    The brand counts an attack that misses, not a strike back or a move that deals no damage; it is listed as Retaliation, an
    exception to the measure above; the Avenger's core is the other, by the same reading [LW].
  - *Renewal* for Overflowing Grace and Bloom is the Renewal status alone, whoever laid it. Overflowing Grace shares the hero's one
    Barrier. Bloom has no skill check.
  - Sanctified Ward's answer is cut by holy resistance, not armor; *full value* is what the ward stood at when last laid or raised;
    it sits out beside Vow of Silence.
  - Initiatives: Bloom 2.0, Brand of Judgment 1.5, Tar Pit 1.0.
  - Tar Pit holds a trap slot, and trap riders pay on it. The Hunter's Burn on a Tarred enemy is laid once an attack, for 2 turns.
  - For Blood for Rage and Hold the Breach, the Warrior's own Breaks are his blows, Lunge's, Sundering's splash and the Long Watch's; not a ticking Break or
    one his Block throws back.
  - Breaking Tide cuts the wait each hero has left, and the acting hero's next turn; two Breaks cut twice.
  - The Cleric's Ward runes (three over) and Retaliation cards (one over) stand over their targets. The Crest's bag stays at six.
- **Break is outside the eight**: everyone builds it, its payoffs are never gated (`MECHANIC_ALWAYS`), Breakers are marked.
  **Escalation**: each time the same enemy is Broken in a fight its meter grows by 50% of its starting size
  (`BattleUnit.BREAK_ESCALATION`, written at `recover_from_break`, shown as the bar's `Break n/m`); a hero's does not.
  **Trim**: Broken gives no crit chance (it keeps the lost turn, −30% armor, no Block or parry, a boss's lost immunity, +25
  Resolve).

### Keywords are drawn at the screen, never written into the text [LQ, designer]
No card or tile spells out a shared mechanic; the word is the tip. `scripts/keywords.gd` (preloaded, no `class_name`) holds each family's words and colour, bold: Bleed (its forms and Blood Loss, its meter's red), Burn (its forms, the Burn chip's orange), Break (Break, Broken, Breaking, Breaker; not *breaks*, the Broken chip's violet) [LT]; Poison, Crit, Multi-hit, Retaliation, Ward, Renewal [feat/shared-mechanics]. Every surface showing a card's or rune's own text renders through it (`Keywords.rich`, `set_words`; hovers `Keywords.give_tip`); a new such surface joins `check_lq` §7's lists. A width cut measures `Keywords.slack` narrower. A second family is a row of `FAMILIES`, the designer's to name.

### A no-engine rune reads only what every hero of its class has [HF §0, designer; KB]
It may read only its class's three kit cards and basic, its class resource, statuses its own kit lays (Mage: Elemental Weakness; Warrior: taunt, Sunder, Stun; Hunter: stun, Poison), and healing/damage in general — never an engine's meter, state or status. Seventeen exist (HF's fifteen + KB's Common Foe and Pounce; Common Foe reads the mark it lays itself): each class-scoped, flat price, no `written_for`, on no `ENGINE_READ` row (`check_hf` §0; §1 drives each on a hero with no engine). Confirm at the read site, never from the name.

### Rules introduced with the no-engine runes [HF §0-§5; IA §0.6; IC §1-§2]
- "He deals no damage" (Vow of Silence): `battle._deal_gate`, called via `deal_gate_cb` at the top of `unit.take_hit` and `unit.take_tick_damage`, refuses what `_dmg_frame` credits to a hero wearing the vow. Enemies only; Break damage untouched. A refused blow prints and pays nothing (the strike zeroes itself before computing). A damage path that sets no frame leaks past the vow.
- A rune another worn rune cancels sits out visibly [HF §5]: `Runes.CANCELLED_BY` (Burning Ground: Vow of Silence), asked by `Runes.sits_out` off EQUIPPED ordinary runes (`Run.worn_rune_ids`). Both are still offered, bought and worn; the cancelled one shows `Run.rune_sits_out_note` and its read site refuses. A new pair is a row; a new sits-out surface passes the worn ids.
- A spell is a cast with a Mana price (`ab.cost > 0`, the Mana bar, not a counter; decided in `_resolve` before the price comes off). The Mage's free basic is not one.
- A shield a heal spills ADDS to the barrier standing (Abundance, via `_stat_heal`, off `last_overheal`, once per heal, `overheal_shielded`); every other barrier writer maxes. The ceiling is the designer's; none is written.
- Sunder depth is one answer (`BattleUnit.sunder_depth`): each depth takes `SUNDER_STEP` (0.35) of armor, floored at zero — one Sunder is x0.65, three leave no armor.

### A rune reads its holder's equipped cards, never his pool [ES §4, designer; FN; IH §3]
A tag-keyed rune counts the cards the hero CARRIES (protected core + equipped earned cards, `Run.loadout_ability_names(member)`), so the loadout is a lever. The shapes `Runes.tag_threshold_met` / `Runes.breadth_met` over `Classes.tag_census` / `tag_count` / `tag_breadth` are KEPT as the door a future tag-reading rune returns through. `Runes` helpers take the name list, not the member (a static function on a `class_name` script cannot see an autoload); `run_state.gd` holds no tag word (`check_ek` §3). A threshold's magnitude must be chosen against the core-kit baseline: the cores alone already meet a 2+ threshold on BREAK for ten of the twelve specs and on DEBUFF for five (`check_es` §4 prints the per-spec table). The count must be visible and move on a swap (drawn on the loadout panel). If a rune reads it in a fight, it reads at spawn (a per-hero constant), never in the strike loop; the asking file joins `check_ek` §3's `TAG_CONSUMERS`.

### Tag conditions (THRESHOLD, BREADTH) are retired; a conditioned rune pays more [FN, designer; HP §5, designer; HQ §2, designer]
No rune carries a tag condition and none may be authored (`check_ez` §4, `check_fn` §1b hold EZ's two tag keys at zero over every entry). Reason: one flat price makes a condition pure cost.
- A rune paying only while a condition holds (the `heroes_…` who-stands keys, `has_node`, `owns_ability`) is authored beyond the bare figure: `check_fn` §1b asserts every field of a conditioned live rune strictly exceeds the largest figure any BARE writer (unconditioned live rune or tree node) carries; a field with no bare writer reds until its batch names a reference. How far beyond is measured, not ruled (HP §2: a condition holding a fifth of hero turns wants ~5x); for a rune paid while a hero is missing, the measure is what it replaces [HQ §1].
- Any condition earns the secondary CONDITIONAL; `check_fn` §1c holds `Runes.RUNE_SHAPES` and the payload in agreement both ways, live and retired. TRADEOFF and CONDITIONAL are the two secondaries; THRESHOLD and BREADTH are retired words on no row.
- Gates: `check_fx` §5 (reads a node via `has_node`), `check_ez` §4 (EZ's retired keys), `check_fn` §1b (the relation).
- A future condition must use a denominator that partitions what it counts (`tag_count` counts both tags on a card, so it does not).
- Read every read site before assuming the label is the whole condition (a rune can have a second gate elsewhere).
- Archetype tags are player-facing on the draft card, counted on the loadout panel, and read by nothing else.

### Subtractive rune thresholds need a ruled floor [FO §1; FY §2, designer]
A rune that SUBTRACTS from a threshold needs a FLOOR, chosen as where the mechanic stops being itself (never merely to avoid division by zero). Deepening Hex: `maxi(step - 2, RUIN_FLOOR)`, `RUIN_FLOOR` = 8 = base 10 − 2; `check_fo` §1c pins 10, 2, 8 and the relation, and reds the day anything writes `avatar_ruin` — that day the floor is owed a ruling. The arm must be a STRICT inequality on every build (the rune worth more than zero).

### Re-ask a stored offer at resolution [FD §1; FE §2; GV; HE §3]
A choice ROLLED at one moment and ANSWERED at another is re-asked at the answer. A permanently illegal candidate (retired, owned) is repaired in place and WRITTEN BACK; this is never a reroll (`check_fd` §1c: a clean triple comes back unchanged; a cache does not reroll when a screen opens [X]). A candidate withheld for a state the player can undo (engine unslotted) is FILTERED, stays stored, and is not written back [GV].
- Stored offers: `party_picks` (re-asked by `Run.party_pick_choice`: owned cards, held or retired runes, a core rune with no free slot drop out), `up_candidates`, `pending_item_offers` (re-asks the pouch, `Run.needs_slot`); `rune_candidates`, `draft_candidates`, `bm_candidates` only as an older save carries them. Shop and blacksmith roll screen-locally and are not stored.
- `Run.draft_choice` (an older save's per-hero draft) is the one list its row draws and `take_draft_ability` takes: the stored triple less owned cards and what `Classes.offerable` withholds for engines slotted NOW; declining clears the pick and refuses nothing.
- `up_candidates` re-asks once-per-run in `upgrade_choice` (`_stamp_upgrade` is not idempotent for six of eight upgrades).
- A guard that refuses by RETURNING is not a repair: remove the stale option from the offer. A top-up preserves the roll's tiering and may come back short (the picker shows what exists rather than padding).
- Quote the pool size beside any collision rate.

### An offer that can come back empty owes a way to spend the pick, and a sentence [FM §3/§5; GV; HC §1]
Before removing a fallback, enumerate what its absence now reaches. A partial draw is offered, never discarded on the first empty. Read the count off the offer (never "one of three" unconditionally). A random recipient is drawn from those who can receive, then the site's preference applied. The empty reason has three cases — all taken, gated behind an undrafted card (the rune pool deepens during a run), gated behind an unequipped engine (names that engine's rune) — derived at one door, `Runes.empty_offer_reason`.

### The party scope; its slot and screen word is the CREST [HK §4, designer; HL]
A rune scoped `party` is class-neutral and reaches every hero at once. It is worn in its own slot, the CREST, which takes no hero's slot: ONE slot, `Run.PARTY_RUNE_SLOTS` (1), the one constant every reader asks. "Party" is retired from player-facing text: the scope string `party` stays an identifier in code, screens say *crest*, and the slot is saved under `crest`.

### The live crest runes and their figures [HO §3; HP §0, §2, §4; HQ §1; JG §3; JH §0.1–0.2, §1, designer]
Six are live: *Breaking Tide* (an enemy is Broken, by anyone: every hero's wait is cut 25%, `_breaking_tide`; the acting hero's is owed until his next turn is set, `_tide_settle`) [LV], *Tithe* (a hero's attack that lands Break heals whoever of the four is lowest; writes the `rune_` half of `rune_blood_communion`, summed at the node's site), *Empty Pulpit* (while no Cleric stands), *Dead Air* (while no Mage stands), *Dirge* (while a hero lies fallen), *Communion* (while every hero who stands wears two or more core runes). The last four write `dmg_taken_bonus` / `dmg_bonus` (unit math, `check_em.UNIT_MATH`). Ruled magnitudes: Tithe 30; Dirge 45%; Empty Pulpit 50%; Dead Air 75% (`check_hp` §2a). Communion 37%, derived from the worth floor (`check_jh` §1d). A figure in the payload rides the save as built; a re-tune reaching saved runs is a change to five runes. *Fellowship* is RETIRED.

### Tithe pays only for Break that landed [IR §1d, designer]
Its share is of the Break the meter took; the floor of 1 on a share pays only when there is something to share. A Broken body, the Deadened bargain, and a blow its Constitution rounds away heal nobody.

### A split distributes, never multiplies [IS §3a, designer]
Shares sum to what is split, for every amount and every count of bound bodies. Integer-divide, then hand out the remainder deterministically (to the body it fell on, then in order; never a roll). `battle._split_shares` is every split in the game (Unity blow, its recoil and bleedout, Blowback's); a new split uses that function. `check_is` §3a asserts the invariant, not a number.

### A rune paid while a hero is missing is priced by what it replaces [HQ §1, designer]
A dead hero cannot act, heal, and lengthens the fight, so Dirge farms nothing: do not cap it as if it did. Dead Air's 75% = "the three who are left do the work of four". How often a condition holds is a property of the state, watched, never tuned on.

### Worth of a conditional effect = magnitude × uptime [JF §0.3; JG §1.1, §1.4; JH §0.5–0.6, designer; superseded in reading at JO §0]
- Worth = magnitude × uptime, uptime read on the population that finishes runs (reference four at Wanderer, incumbent at Ruin; the figure answers to the lower). The product is a gross, not a price. Tables of record: `docs/reports/JF-uptimes.tsv`, `JG-uptimes.tsv`, `JH-uptimes.tsv`.
- A new crest rune's magnitude × uptime must clear 5% on that population, or the condition is too rare and it does not ship; if the floor demands a figure above 75% (the pool's largest), the answer is a different condition, not a bigger number. Where the HP §5 relation (a conditioned rune pays beyond the bare writer of its effect) applies, the relation sets the figure and the floor stands beside it as a minimum.
- Price a rune at the fight, not the run: read a crest rune at the first fight it can pay in first, the run second; for a rune already in the pool, against a none with its entry struck (`docs/instrument-rules.md`, the die shift's rule).
- SUPERSEDED IN READING AT JO §0 (designer, `docs/ways-of-working.md`): no batch takes the fight reading or the 5% reading; a new crest rune's uptime is the designer's to judge by playing, and 5% stands as the designer's own bar.

### The crest pool's shape [JG §1.1–1.3, designer]
- Three of four (Dirge, Dead Air, Empty Pulpit) key on a hero being down and are insurance; they keep their figures and stay on to watch in play. The pool's next rune keys on what the party does, not what has gone wrong.
- The cap stays at one. Widen the slot when the pool is worth filling, not before.
- Tithe's read site (*Breaking Heals a Hero*'s) waits on that talent's own batch: neither split nor rebalanced before it (state.md, FOUND AT HP).

### Communion's key [JH §0.1, designer; JJ §0]
`heroes_all_hold_cores`: counts core runes each standing hero has slotted (`Runes.held_engines`, the spawn's list). Its writers are the map's (`Run.awaken`, `Run.toggle_engine`, the swaps; in a sim `Run.hold_rune`), read at the spawn; inside a fight only a fall and a rise move it, re-read at those doors. Accepted impurity: it partly keys on a fall. `heroes_hold_core` stays a door no live rune carries.

### A condition on the four is read as the fight runs [HP §0–1; HN §2; IA §0.2, designer]
Every fight opens with one of each class all standing, so a who-stands condition read at the spawn is a constant; it is read continuously. A fallen hero switches a live crest rune the moment he falls and back when raised. Do not re-propose the rejected alternatives (a roster that can leave a class out; the fallen staying down between fights — answered JD §0.1, a fall does not last; leaving the runes unauthored). The re-read is load-bearing: Dirge, Dead Air and Empty Pulpit pay only after a fall; a batch that narrows the re-read deletes three runes in silence.

### The live door [HP §1, §1d; HQ §1; JH §0.1]
- `Talents.LIVE_KEYS`: `heroes_include_class`, `heroes_lack_class`, `heroes_class_count`, `heroes_hold_core`, `heroes_all_hold_cores`, `heroes_all_standing` — every key on who stands.
- A payload whose condition carries a live key is LIVE: the spawn does not stamp it (`Talents.LIVE_DOOR` in ctx); the battle writes it on the built heroes after the fallen are laid down (`battle._open_live_payloads`; each hero's slotted engines handed with his standing, `battle._live_party`) and re-reads it at every death (`unit._die()` → `died_cb`) and revive (`BattleUnit.revive()` → `revived_cb`), the only two writers of `dead`. A resumed fight's fallen are laid down through `_die()` as its opening, not a switch. Other condition keys (`has_node`, `owns_ability`) are weighed once at the spawn.
- The reversal recomputes, never subtracts: each touched field keeps its pre-live base (`_live_base`) and is set to base + every live payload that holds now, in registration order. A move by another writer between reads is kept.
- A mid-fight switch owes its own log line, both directions (`LIVE_ON_TAIL`, `LIVE_OFF_TAIL`); the roll call says a live rune whose condition does not hold at the opening pays nothing *until it does*.
- The hero sheet stamps a live payload as the opening would (no `LIVE_DOOR`).

### A live payload carries only a stat on a field read fresh [HP §1b, §1c; HQ §1; HR §0]
- `Talents.LIVE_FIELDS` (seventeen read fresh, plus four `rune_` twins summed beside them) and `Talents.CONSUMED_FIELDS` (eleven, each saying where) partition HN §3a's twenty-eight every-hero fields, derived at the read sites. `Talents.live_refusal` is the one answer: refuses a card, an ability's figures, a live condition nested in `also`/`upgrade`, a field on neither list. Asked at table load (`Runes._load`, `push_error`) and wherever a payload is applied. A field joins `LIVE_FIELDS` only once derived at every read/write line (`check_hp` §1b).
- A rune the game cannot pay is not offered: `_load` reports and KEEPS a refused entry; `Runes.eligible_ids` skips it (`Runes.is_refused`), as do the three short-offer lists. A new roll door reaches the pool through `eligible_ids` or owes the check.
- A refused payload arriving with a save pays nothing, and the roll call's tail (`LIVE_REFUSED_TAIL`, *it cannot work as written, so it pays nothing this fight*) says so in a player's sentence (no *payload*, no *refused*); the reason goes to `push_error` (`check_hp` §1c).

### No cleansing crest rune; Fellowship retired [HP §3; HQ §1, designer]
Hero-side debuff supply is 0.296 a round; a crest rune that cleanses cannot be worth the slot at any number. Fellowship is RETIRED, not re-shaped: kept with its string, payload and `rune_field_medic` read site; no door offers it; a save holding it loads WITH it and is paid. A cleansing crest rune is not re-proposed until the supply changes.

### A hole in the four is paid in a stat only where a stat stands in for the class [HO §3d, designer]
*No Cleric* pays mitigation, *no Mage* pays damage — a family of two by intent. *No Warrior* and *no Hunter* crests were designed and CUT; not re-proposed.

### Wording of who-stands runes and the crest offer [HO §2, §3f; HP §0, §1; check_hp §2e; check_ho §1, designer]
- A live condition says *while* (*while no Cleric stands*); a condition read once says so (*as the fight opens*). Since every who-stands key is live, every such rune says *while*.
- A crest rune wears no marker on its name; every surface that offers it in one hero's name says whose it is via `Run.rune_for_label` (*for the crest*) — Peddler row, cache triple, event, victory card, picks screen's no-room row, Sell rows; a crest rune worn at a cache's pick is announced. A new surface that offers a rune rolled against a hero asks that door.

### What a crest payload reaches and can write [HK §4; HL §6; HN §2, §3; HO §0; HO §4]
- Applied to each of the four heroes through `Talents.apply_payload` (live ones via the live door); hero sheet mirrors it. HERO, not ally: no companion exists at the spawn (text standard §4.9b). Beyond a stat or card on each hero, a crest rune needing more than the census in `docs/reports/HK.md` §4b owes new machinery first. `condition` reads the four through `ctx.party` (`Talents.party_condition_met`: class present/absent/counted, core carried, all standing).
- A crest rune is authored against HN §3's census (`docs/reports/HN.md` §3); a live one against its read-fresh rows only. A `stat` payload with a key the unit does not declare is DROPPED silently; a party-wide stamp takes the best holder's figure ONCE (We Do Not Break, Heal More When Low). A payload ADDS to the hero's defaults: `BattleUnit.hero_spawn_defaults` (derived off declarations, handed in `Classes.hero_config`, never a second list); Holy Conduit adds its share; the parry sentinel is the baseline. Fields the spawn re-derives after payloads are still overwritten (a core rune's second-resource ceiling, health, an armed battle modifier's multiplier). Condition keys are ANDed, one key once; `heroes_class_count` reads a named class. A card a crest grants lands on the battle's copy of every hero, every fight, priced in his own resource (`check_hn` §3, `check_ho` §4).

### The crest rune is offered through every roll, never in a cache [HW §1c; feat/party-picks]
The elite's rune cache, the bargain's rune and the Ash Market's pick are party caches of class runes: `Run.party_rune_ids` leaves crest runes out by name (`Run.crest_rune_names`), as `Run.roll_rune_candidates` and `Run.rune_choice` still do for an older save's queued triple. `Runes._scope_ok` passes it for every hero, so the drop's union holds it once and the Peddler excludes what is already on his counter. No roll reads its condition (offered whether or not it could hold for these four). The picks screen's RUNES section draws `Run.rune_choice`; a hero's answer does not touch the crest's bag (`check_ib` §2d). `check_hk` §4, `check_ho` §1, `check_hp` §2 drive the doors.

### Retired content is kept, and said to be kept [EO §3; FO §2; FY, designer]
- Retiring content stops it being OFFERED; the entry is not deleted and suites keep driving it. A retired rune keeps its `data/runes.json` entry with a `retired` string naming what is lost; `Runes.config`/`build`/`display_name` still resolve it; `Runes.eligible_ids` (the single door for both offer paths) skips it. Filter at the single door, not at callers.
- Assert retirement both ways (retired rolls for nobody; live rolls for its spec). A suite testing whether a clause pays walks `Runes.ids()`, not `eligible_ids`. Derive counts from the live pool, never literals.
- A retired rune's read site, payload, field and arm all stay (e.g. Wide Watch: entry, payload, `rune_wide_watch`, arm in `_sharpshooter_focus`; `check_fo` §2a). A retirement string records the reason that holds now; a reason whose base was deleted is marked void.

### Glossary entries are retired, never annotated [GG, designer]
An entry for something nothing produces keeps its `id` and text in `data/glossary.json` and gains a `retired` string (batch and what is lost). `Glossary.in_category` skips it; the panel's see-also asks `Glossary.is_retired`; `entry()` / `status_short()` still resolve it. Melted Armor's and Caught Fast's self-annotating entries are open (state.md).

### A rune is disconnected from the talent trees (charter) [EM; EN; FX, designer]
- A rune modifies stats and resources, and the mechanics and values of core abilities, draft abilities and passives; it does not write a talent node's own counter. Whether the lane rule is replaced is open (state.md).
- The field name is the rule: `rune_X` beside `X`, read at the same site. No second shape.
- A threshold takes the MAX; a payout SUMS. Every presence test on a re-keyed field sums the pair (`rune_X` + `X`).
- `check_em.UNIT_MATH` (asserted as equality): `crit_bonus`, `speed`, `max_hp_pct`, `parry_bonus`, `dmg_bonus`, `dmg_taken_bonus`, `pierce_bonus`, `armor` — unit math a node writing the same field does not make talent-keyed. The table follows the tree (`block_chance`, `bleed_bonus` off it: no node writes them).
- `rune_X` inherits nothing from `X`: `Runes._typed_payload` restores an int for `_ranks` fields or `STAT_INT_KEYS`; a `rune_` int not ending `_ranks` needs its own row there; a `rune_` float must be in neither (`check_em` §3).
- `divine_presence_pct`, `entropy_ranks`, `pleasure_pct`: a rune field of their own each, summed at the drip's existing tick. There is no second tick and must not be one. The set is closed (`check_em` §4).
- `lane` fields are still authored, shown nowhere, and describe history (`docs/design-notes.md`).

### A rune that reads an engine is offered unlabelled only while that engine is equipped [GV; GW §3–§4; HC §1–§2; HE §1; HF §6; LP §4; feat/party-picks]
`Runes.ENGINE_READ` is the table (41 rows of the live ordinary runes; an engine and a `why` apiece). `Runes.offerable` is the
one answer: `Runes.eligible_ids` asks it at every roll (Peddler, party cache, event verb, drop) and `Run.rune_choice` at an older
save's queued offer. A party cache may also offer, labelled, a row whose core its hero does not wear (`Runes.eligible_ids(...,
waiting = true)`; at most one of the four); worn, it sits out until the core is worn. It also withholds a rune that needs a companion from a hero who dismissed the pet (`Runes.COMPANION_READ`) [HB].
- Rows are derived at the read site and driven both ways (equipped vs merely owned; `check_gv` §1): a row pays equipped and moves
  nothing owned. Not gated: a rune that half-works, or needs only a card, a status any card lays, the stance, or nothing.
- EQUIPPED, never owned: the fight, the card gate and a rune's `requires_ability` on an enabler all read the equipped set.
  Rows are class-scoped, so the table is what withholds a row from heroes of the class who lack its engine.
- A queued row sits out of the answer; it is not repaired away [GW §4]. The draft screen says what waits and on which rune;
  `map_screen._take_rune_pick` → `Run.take_rune_pick` (the sim's door too); a cache emptied this way can still be let go.
  A state the player can undo (unequipped engine) is not a state to destroy.
- A row's cost is gated with its payout: no engine, no cost and no payout [GW §3]. The Martyr's refusal (`heal_amount`) and Thin
  Blood's dead tick (status door) read `has_engine("mercy")` / `has_engine("trapper")`, copied from the payout's predicate.
  HE §1's ruled rows ask their engine at each read site (Bared Plate's price and payout alike).
- A second engine opens its runes [HC §1]: rows are class-scoped, so a hero slotting a second engine is offered its rows at once.
- A new rune is sorted in the batch that authors it: `check_gv` §0 holds the rows and named groups; a rune in neither reds.

### An engine is exclusive, an axis is shared [DR §1; GK; IA §2; HS §1]
- ENGINE: a rule that changes how a hero fights, for the whole run (e.g. stances, Loyalty, Focus, Resonance, Ruin, Faith, Mercy,
  Overburn, Glacial Hold, Frenzy, Block). Exclusive to its class, held as a rune, three a hero at most. Identity lives here.
- AXIS: an effect type (single-target damage, area damage, healing, shielding, mitigation, control, tempo, Break, resource
  generation, meter manipulation). Shared, deliberately; internal to design audits, never shown to a player.
- A pool is one exclusive engine plus a selection of shared axes; a pool covering few axes holds one build however strong its engine.
- Adding axes to a spec does not dilute its identity; the engine still gates everything. Pools are authored against this rule.
- The list names engines, not the statuses they read: Burn, Chilled and Ruin are statuses any class's card can lay; what is
  exclusive is the RUNE that reads them. Who lays a status is asked of the status door (`_apply_status`) and the cards [HS §1].

### A carrier copies the affliction, never an engine's hold or a card's bookkeeping [HU §3a, designer; HV §2, designer; HX §0, designer; KW]
- Downwind's copy of a Glacial Hold freeze is an ordinary timed freeze (`battle.ORDINARY_FREEZE_TURNS`, the one length
  `_freeze_turns` gives a non-hold freeze); the hold stays Glacial Hold's alone.
- Downwind does not copy a card's own bookkeeping (a binding, a slot, a counter the card reads): Vendetta's lock, Snare Trap's
  snare and Frostbind's binding are laid with the carry held off (`battle._carry_withheld`). A copy takes its original's route:
  Ruin through `_gain_ruin` (primes; a Covenant takes its share — kept, ruled), Poison with `_apply_poison`'s stamps.

### A rune's clause is checked against the base kit, not only trees and cards [FK §7]
A clause can collide with what the base kit already does (the Standing Ground rune duplicated `cons_ground`'s every-hero Faith).
Find it by reading the handler, not the card text or node list. Such a rune is not shipped and not re-aimed: report it, price the
nearest alternatives, the designer chooses. The reason goes in a gate (`check_fk` §6 asserts the absence and the two code facts).

### A shared second-resource carry needs its own key [FK §4]
`second_resource` is Mercy, Resonance and Focus. Runes carrying a meter between battles bank to separate member keys
(`fk_resonance_carry` for Resonant Core, a tenth; `fk_mercy_carry` for Carried Mercy, all), chosen by `second_resource_name`,
never by the field. The bank is written on victory and erased as it is read (a wipe carries nothing).

### A retired rune's name is not free; live rune names are bare [FK §2a; ES §1; EO §3; HO §0]
- No two rune entries share a `display_name`, retired included (`test_runes` schema); a retired entry is kept and still resolves.
  Nothing resolves a rune by name, but a duplicate is still refused.
- The live pool does not wear `Rune of the …`; `check_fd` §3 pins the long shape as the retired pool's. A name a brief writes in
  the long shape ships bare unless the designer rules the long shape for that rune (a line in `check_fd` §3 and the data).
  Crest runes are bare-named too. Forbearance bare is confirmed [HO §0].

## Rune seeds

Talent and card effects whose code was removed because nothing in the game could grant them; each could be rebuilt as a rune.
LP found them unwritten (`docs/reports/LP.md`, FOUND AT LP items 1–2), and they were removed at fix/twin-hunt-and-dormant. One
line each: the name, what it did while live, and the batch that first authored it.

- **Scent of Blood**: +10% damage for each enemy bled out this battle, shown on a live chip. [Batch C]
- **Bloodcraze**: when an enemy bled out, the hero healed 12% of maximum health. [Batch 1]
- **Blood Tithe**: when an enemy bled out, the hero gained 45 Rage. [Batch C]
- **Arterial Spray**: when an enemy bled out, all of its Bleed buildup passed to another living enemy, once per enemy in a chain; Exsanguination keeps this chain. [Batch C]
- **Hemorrhage**: an enemy at 60 or more Bleed buildup was Crippled for 2 turns. [Batch 10]
- **Crushing Blows**: +9% armor penetration for every 20 Bleed buildup across the enemy team (every 15 with Savagery), shown on a live chip. [Batch 10]
- **Avatar of Flame**: the hero's fire ignored enemies' positive fire resistance, and Burn ticks did the same while the hero stood; weaknesses still counted. [Batch N]
- **Freezing Advance**: +10% damage against a target carrying the Freezing Advance mark, and the attack used the mark up. [Batch 18]
- **Rampage (the special)**: a cast that gave the caster +1% damage for every 10 Bleed buildup on the enemy warband for 2 turns (+10% more on a Perfect); the Rampage card no longer uses it. [Batch 1]

## Abilities and the draft

### Removing a skill check: rule on any Perfect-only binary first [CR §7]
Any Perfect that gated a BINARY (boss immunity, an extra strike, a refund) must be ruled on before the bar comes off; folding it makes it unconditional. A magnitude fold is not a binary.

### A recast that would not improve is refused [CO; CP §0; CR §3; DA §2; GM §3; HS §1]
A status recast that would improve neither duration nor power is refused, only for abilities whose whole payload is the status. `_recast_refused` is the one answer, `RECAST_GATED` the set (live size in `docs/state.md`); the refusal is one condition inside `_ability_usable` (one door).
- Abilities with a second payload (damage, heal, resource conversion) always cast: Funeral Pyre, Stabilize, Battle Shout, Reckless Abandon, Blessing of Zeal excluded. Derive membership by walking `_resolve_special`, never `damage`/`pressure`.
- Never gate on a `power` that is not a magnitude (Mark of the Hunt, Snare Line, Eye of the Storm, Vendetta store a hero index); excluded.
- The test is exact and computed at cast: powers recomputed live, Fleeting normalised via the target's `mod_status_turns`, a negative turn count is permanence.
- `add_status` default is `max()` on duration and power, except four branches: Burn adds turns; Chilled adds a stack and resets its clock; Poison adds a stack and resets its clock; Ruin adds a stack, permanence untouched. Glacial Prison proposes Chilled only where none stands.
- Riders count as improvement (`barrier` shared; `_grant_divine_shield` stamps `divine`). Layered Faith recasts are additive and never refused; Interpose likewise can never refuse.
- No card text mentions a second cast: stated once in the glossary (`recast_refused`) and the tell in `_ability_tooltip`.
- An ability that proposes no write at all is not this gate's question.
- A status duration is declared twice: the cast handler and `_recast_writes`. Any edit to a duration, power or rider on a `RECAST_GATED` ability owes the same edit at `_recast_writes`; a rune or node that moves a member's write is built in the cast too, preferably by the handler reading `_recast_writes` (Shieldwall, GM §3). A self-guarding handler (Glacial Prison) needs its guard mirrored. A proposal must equal what a Good cast writes; a `special` carrying a power needs its own arm, not a `RECAST_SELF_PLAIN` row.
- The refusal darkens a button, not a pick: for picked-target cards it dims only when no legal pick would improve.
- `update_status` assigns power; callers that write a computed power after `_apply_status` (Battle Shout, Stabilize, Eye of the Storm) clamp at the call site (CP §0).
- `check_co.gd` is the live anti-rot proof (two real battles, every member onto every reachable unit, excluded cards asserted out).

### A pick that can produce nothing is refused; a pick that produces less is offered [IL §0.7, designer; IM §3b]
`battle._pick_dud` states why a body would produce nothing (each arm asks what its handler asks); `_enemy_pick_pool` offers the rest. Firedraw, Transference, Cryoclasm refuse the one body holding the thing they move; Cull, Requiem, Funeral Pyre, Pyre Wake refuse a body carrying nothing to consume; Hunt is offered on a clean body (floor 1 plus Break damage). `_ability_usable` asks the pool too: with no legal body the card is not cast. A handler that grows a nothing-producing case owes `_pick_dud` its arm in that batch. Pick qualifiers (Execute's and seven cards' since IM §3b) live only in `_enemy_pick_pool` (`check_im` §3b, `check_il` §3).

### Held value and spend frequency are antagonistic on one meter [BI §1]
A resource that pays while HELD and is CONSUMED at a threshold has two effects wanting opposite things from one number. Do not add a "second axis" by giving a node the held half. Test before adding any second axis: what does it READ? If it reads state the first axis mutates, it is one effect with two prices (direction is not the test; sharing the number is). Repair shape: give the second effect its own DERIVED quantity (Devout's `faith_peak`, a high-water mark that does not fall on release; Blessing of the Faithful's cast is the one deliberate exception). Faith's held half must never read `faith_stacks` again (`test_batch_bi`).

### A dump is priced against the ordinary turn [HZ §2; IA §0.1, §0.5; JN §0; JO §0, designer]
A card that pours out a whole bar is shaped so a full bar beats the hero's best ordinary turn and not two, and a cast at its floor is worse than an ordinary card; its floor is a fraction of the bar; where an engine multiplies the dump, the figure with the engine is read. Nothing is authored onto a card nobody has cast: changes come from the designer's play, not a batch's arithmetic. Boil Over is EXEMPT since JN §0 (the designer's hand): flat `Classes.BOIL_OVER_DMG_PER_RAGE` per Rage; `check_hz` §2 prints its shape rather than asserting it. A later dump a batch authors is still shaped to this rule.

### A card that cannot pay without its engine sits out [GT §3, designer; feat/party-picks]
An earned card the usability door refuses on every board without its engine is left out of every fight while none of the hero's slotted engines is its own, and seated again when one is. Never destroyed. `ENGINE_READ` gates the offer; `Classes.SITS_OUT` gates the seat (a card in both names one engine in both). `Run.seated_ability_names` is the ONE door (battle spawn and `Run.hero_live_config` both ask it).

### The sits-out population is derived [GT §3; HF §7; HD §1]
Every card a hero of the class can earn (draft pool and the class's zone-boss pool) is asked `_ability_usable` with no engine on a board allowing everything an engine does not give; `check_gt` §3 re-derives it every battery. A card another CARD or the board can open is never a row (Battle Poise, Counter Time, Reprisal, Execute, Kill Command, companion cards). The Sharpshooter's companion-card seat gate is the negative one (the EVERY HUNTER HAS A PET block). No row is RULED since HF §7 (Mark of the Hunt sits out only beside a dismisser, a ruled seat of its `COMPANION_READ` row via `Classes.companion_seat`); `sits_out_ruled` stays the door telling a ruled row from a derived one.

### A second clause needing another card [GU, designer]
A card whose second clause needs another card is not a row and is not paid the clause without it (Battle Poise's free Guard Change, Shatterpoint's free Overpower fire only with the named card carried).

### Sitting out writes nothing [GT §3; GM §2; EG]
The card stays in `bm_abilities` and `bm_equipped`; the engine rune's `equipped` flag alone decides it. The slot stays counted. Sitting out is not benching (benching is the player's free, reversible door to the slot).

### The screens say why, in one sentence [GT §3; IH §3; CO §3]
`Run.sits_out_note`: the Kit panel (Abilities tab) names the rune that brings it back, on the row and its hover; the kit preview greys the card with the sentence on hover.

### The contagion space is reserved [BA §1; GC, designer; KY; FC §2, designer 18 Dec]
A future spec's fantasy is disease and virality; nothing self-propagating may be authored into any existing spec until it is
built. Off-limits: transmission between enemies, from a corpse, field-wide infection — anything spreading WITHOUT the hero
acting. One move between enemies is allowed, and it is not contagion: the Shared Ruin rune moves half of a detonating Ruin
mark to the enemy carrying the most Ruin. It creates no stacks, fires only off a mark the Occultist primed himself, and jumps
once (a mark a jump primed does not jump on). A new effect that moves a status between enemies meets the same three bounds
or is off-limits. Poison itself is not reserved (craft, not plague). In the draft it is the Survivalist's: every pool card that lays
it is in his pool. Every Hunter also lays it through Snare Trap, the class kit's card, on the snare's spring [GS §1; HF §6].
Snares and guerilla are untouched.
Foxglove grows a Poison within one body and spreads nothing.

### BREAK is a secondary tag only [FD §2, designer; FE §1, designer; EL §2]
No card carries BREAK as its PRIMARY; former BREAK-primary cards read `["OFFENSE", "BREAK"]`, except Feint, which reads `["OFFENSE", "MARK"]` (EL §2's ruling owns its second slot). Where this rule meets an older ruling on the same slot, the older ruling keeps the slot and the card is named. A BREAK threshold is unmeetable and must not be authored (`check_fd` §2). `Runes.RUNE_TAGS` follows the cards: `long_watch`, `bared_plate`, `comet`, `seventh_bolt`, `shattered_guard` read `["OFFENSE", "BREAK"]`. `RUNE_TAGS` is inert (`rune_tag_line` has zero callers; no condition reads it; `check_fe` §1b asserts both).

### The ability draft and the slot ladder [BO; BX; EG; GP; ID §1]
- Draft pools (`Classes.draft_pool`, shelves `SPEC_DRAFT_POOLS` / `CLASS_DRAFT_POOLS`) are separate from the zone boss's pool (`Classes.boss_pool`); sharing would re-weight boss offers. A drafted ability lands in `member["bm_abilities"]`, the same list a boss pick writes; a drafted card leaves the boss offer and vice versa. Member keys `draft_candidates`, `draft_picks_owed`, `draft_refused`, `bm_equipped` ride the party dict.
- The cap is a ladder binding every source: `Run.ability_slots_used` = `Classes.lineage_slots(spec)` + `Classes.kit_slots` + loadout, compared against `Run.ability_slot_cap()`, never a constant.
- Protected = the opening kit; earned = benchable, never lost. `Run.unequip_earned_ability` is the one exit from the loadout (refuses anything not in `bm_abilities`); `Run.hold_ability` the one entry; both pick paths call both.
- Nothing is refused: the per-hero no-return ledger (`draft_refused`) is RETIRED; a card passed on or left goes back to the pool and may be offered again.
- An offer fills short rather than padding with repeats.
- The merchant is not a draft source [FD §1, designer]: a draft pick is earned, never bought. Sources: elite, event, zone boss (party picks, below). `Run.draft_price()` kept with no game caller (`check_fd` §1f).

### Party picks [feat/party-picks; the designer's *Drafting and builds* §1–§3, 20 Dec]
- A draft reward is ONE pick for the party: four cards drawn from across the party's classes (`Run.roll_party_draft`, uniform over
  every hero's pool, no card twice); the player takes one and it goes to the hero of its class; the rest return to the pool.
  An elite gives one, a zone boss two (each also reads every hero's class boss pool, `Classes.boss_pool`), an event's draft grant one. Per-hero
  offers are RETIRED as a reward: no game door awards `award_draft_pick`, `award_ability_pick` or `queue_rune_pick`; they stay to
  answer an older save's picks.
- A rune cache is the same (`Run.roll_party_runes`): the elite's cache, the bargain's rune and the event verb `rune_pick`.
- Queued on the run (`Run.party_picks`, saved since v21), one row of the picks screen each, four tiles naming their hero; Pass
  sends all four back (`Run.pass_party_pick`); a card at its hero's cap names its bench (`Run.take_party_pick`).
- A card or rune needing a core its hero does not wear may be offered, labelled *Needs: <core> core*; at most one of the four
  at the roll; the label is read live. Taken, it sits out until that core is worn.
- A draft's party pick sometimes holds a core rune (`PARTY_PICK_CORE_CHANCE`, a figure owed a ruling), inside an offer that
  holds a card, never alone; never at the Peddler.
- Player text never says *party* (DL §2): the screens call it the heroes' pick (*The heroes*, *The heroes' pick — n waiting* — no ◆, which is the card's Choose alone (LJ §3) —, *the
  heroes may choose*); the save key is `shared_picks`.

### Rewards on the map [MA; the designer's *Drafting and builds* §1, 26 Dec]
- Every `fight` node carries `reward` (`gold`, `ability`, `rune`), dealt last in map birth (`Run._assign_fight_rewards`) and saved with the map:
  `FIGHT_REWARD_MIX` 50/25/25 a zone, the nearest whole counts, and ordinary fights that share a parent (the zone's first column too) all
  different. No re-roll. A node with none (an older save, an event's fight) reads as gold: `Run.fight_reward_of`, the one reader.
- A pick fight pays no gold and queues the ordinary party pick (`Run.award_fight_pick`, source `fight`); the fight's rune drop stays; an empty
  pool pays the gold. The walk copies the node's reward onto `encounter`; a new walk site does the same.
- The map says it twice: the badge over the node (`scripts/reward_badge.gd`: a shape, a colour, a word) and the hover's *Reward:* line.

### Trade in at the Peddler [MA; same]
- Rules in `scripts/trade_in.gd`, state on the run (`trades_made`, `pending_trade`, save v24), screen in `scripts/trade_panel.gd`. 50 gold, +25 a
  trade across the run, less the discount every listed price honours.
- One of three (`Run._draw_party_offer`, the party pick's draw), same kind, class and hero, asked as if the piece were already gone; at most one waits,
  labelled. Seen only after paying; one must be taken; the trade is saved as it is paid.
- Never given or offered: core runes, crest runes. Never given: the class basic (`abilities[0]`), Summon Companion.
- An opening ability given up is on the member's `traded_in`. **Anything that builds a hero's opening kit passes it** (`Classes.opening_kit` and
  `kit_slots`, their last argument), or the card comes back on that surface.
- A trade is a `peddler_purchases`, so it breaks the Oath of Poverty.

### The twelve protected cores [BO; GK; GS §1; HB; HL §1]
`Classes.PROTECTED_CORES`, authored with a `why` per row (read the table in `classes.gd`). A lineage's protected core IS its enablers (one card for six engines, none for the other six); `lineage_slots` is zero for every lineage. Every named enabler is in its spec's opening kit and in NO pool (`test_batch_bo`): an enabler becoming draftable silently breaks its spine. Enablers travel with the engine rune: `Classes.engine_enablers`, `Classes.opening_kit` hands them to any class hero holding that engine, outside the slot count.

### Draft pool reference and floors [GP; GN; HB §2; HD §2–3; HL §1; IF §2; JQ]
- Complete, nothing owed: 184 cards (159 spec + 25 class-wide); four pools of 43 / 52 / 46 / 43 since LV. Every lineage shelf holds at least ten; class-wide shelves: Warrior 7, Hunter 7, Mage 5, Cleric 6. Do not re-record any part of the draft as owed.
- Authoritative depths are the summed tables `test_batch_cd.PER_SPEC_DEPTH` / `PER_CLASS_DEPTH`; never write `12 * 8` or `4 * 6`.
- Floor is one per class in two halves: the whole pool (`Classes.draft_pool(k)`) and the no-engine offer (`Classes.offerable(draft_pool(k), [])`); one helper `suite_fixture.class_pool_floors`, values in `CLASS_POOL_FLOOR` at the measured reading, never below it; a floor of zero is refused. A batch thinning either half moves that table and says why.
- A suite's refusal setup is written relative to the live pool size, never a hardcoded count.

### Class-wide cards [EB §1; GP; HD §1, designer]
Authoring: deliberately untied and general (would read on-theme for ANY spec of the class). The rule "weaker than spec abilities and unconditional" is RETIRED (HD §1) — do not apply it; `test_batch_bq` §2 and `test_batch_br` §4 assert the retirement. The cards are still authored weaker; the rebalance stays owed (state.md, GP's RULINGS OWED).

### One draft pool a class [GP §1]
A class's three lineage shelves and class-wide shelf are ONE pool; `Classes.draft_pool(class_key)` is the only thing a draw may read. `spec_draft_pool()` / `class_draft_pool()` are shelves (where a card was authored), not channels. Boss pools are a second, separate merge [LS, designer 20 Dec]: `Classes.boss_pool(class_key)` is the class's three `SPEC_POOLS` shelves in one list (a name on two shelves once), no longer shaped by the hero's cores; `roll_spec_ability_offer` reads it for any awakened hero, spine-takers included; its first tier asks all of `offerable`.

### A card that reads an engine is offered unlabelled only to its holder [GP §2; HD §1; HE §2–3; HF §7; HL §1; HB; feat/party-picks]
- `Classes.ENGINE_READ`: 41 rows, a `why` each — 39 found by the cast test, two RULED (Lunge, Venom Coating; `ruled`, `Classes.engine_read_ruled`). `Classes.offerable` is the one answer for an unlabelled offer; it also refuses a companion-needing card to a hero who dismissed the pet. "Offered only to its holder" is RETIRED for party picks: a row whose core its hero does not wear may be offered labelled (`Run.card_waits_on`), at most one of four.
- The table is authored, derived at the read site, and driven both ways (`check_gp` §2, with a control of six engine-free cards; a control card may not be one the engine buffs in passing). A ruled row is driven as a ruling (offer both ways; premise asserted: usable with no engine — `check_gp` §2e, `check_gm` §2, `check_gs` §2).
- Three groups, one gated: CANNOT-work is gated; HALF-works is not; FEEDS-without-reading is not.
- A card that sits out without its engine is a row naming the same engine (`check_he` §0: every `SITS_OUT` row is a row here). A door that starts asking this table owes the derivation over the pools it reaches. Every row now sits out without its engine (`Classes.sits_out_engine` answers `ENGINE_READ` where `SITS_OUT` has no row), the ruled two included: "a copy of Venom Coating carried without Trapper stays seated" is RETIRED.
- Rows whose payout is a later strike or event (Unslaked, Anvil, Recompense, Intercession, Last Howl, Succession) are found by reading the site and driven by their own event.
- The gate is the holder's; the code's producers are party-level. They coincide only because the party is one hero per class.
- `CLASS_DRAFT_SHARE`, `Run.draft_card_is_class` and EH §1's third zone-boss tier are deleted; the award chain is two tiers.

### The slot ladder, and the pool is not the loadout [EG; GT §3]
- Ability slots grow on a zone boss: `Run.ABILITY_SLOTS_BY_BOSS` = `[7, 8, 9, 10]`; `Run.ability_slot_cap()` is its only reader.
  Never compare against a cap constant; a suite filling "to the cap" writes `run.ability_slot_cap()` less `lineage_slots` and `kit_slots`.
- The ladder is indexed by zone bosses cleared (`Run.zone_bosses_cleared`; only writer `Run.note_zone_boss_cleared()`), never by
  `zone_idx` (which stays 2 when the third zone boss dies). Reset it where `zone_idx` is reset.
- The slot is granted in `battle._resolve_boss` by the boss dying, before the award (load-bearing: a hero at cap can receive both).
- Pool vs loadout: `bm_abilities` is everything earned, nothing leaves it but by a trade at the Peddler [MA]; `bm_equipped` is what he carries, and the cap binds it.
  `bm_equipped` defaults to the whole pool (pre-EG saves and fixtures) — do not remove that default.
- Three questions: CARRY → loadout (`Run.equipped_ability_names`: slot count, Kit panel, bench). SEAT next fight → loadout less
  what sits out (`Run.seated_ability_names`: battle spawn and `Run.hero_live_config` only). OWN, so not re-offered → pool
  (`bm_abilities` via `Runes.kit_names` → `Talents.ability_names` → `Run.owned_ability_names`: draft, boss award, fallback).
- A bench is not a drop; nothing writes a ledger (retired, feat/party-picks).
- Anything listing what may be benched lists the loadout, never the pool — the bot too.

### A zone-boss award always pays [EA §1; EH §1; EG §2; GP; feat/party-picks]
- RETIRED as the zone boss's reward: it gives two party picks (above). What follows holds for an older save's queued award.
- The award is a chain: his CLASS's BOSS pool (`Classes.boss_pool`, LS), then his CLASS's one DRAFT pool (class-locked, reads `CLASS_DRAFT_POOLS`; not
  the deleted `CLASS_POOLS`), each read only when the one above is empty; every tier offers three and is announced like any award.
- A fallback excludes what the hero owns (`owned_ability_names`); `bm_abilities` is one list, so pools are not disjoint.
- "Always pays" (floor >= 1) is the rule; "offers three" is stricter, and specs that can fill short are a named set in `check_ea` §1.
- `owned_ability_names` cannot see an ability a rune grants (it lands on the battle cfg): derive that term off `runes.json`.
- The fallback deepens the floor; it does not remove it — never write that it cannot empty. Under a fully-held LOADOUT no hero can
  be paid nothing; under a fully-held POOL every hero still can (engine gate narrows what is shown). `check_eh` §2 asserts both;
  `check_gp` §2b prints reachable counts. Live floors are in `docs/state.md`.

### The protected core is the baseline [EB §1; GT §2; GU, designer; GV brief]
- A protected core may be cheaper and faster than a comparable draft card; the draft card pays for its slot. Do not retune the
  layer on that measurement alone; re-pricing it overturns a ruling. Likewise `Ability.BUFF_DELAY_CAP` reaching the draft layer more
  than the cores is not a defect and not a reason to widen `Ability.PURE_BUFFS`.
- What a gate catches is the INVERSION: a draft card cheaper on resource AND shorter on cooldown than a comparable core at equal
  initiative (`check_eb` §1, both directions, no crossover allowed; `check_ea` §4 owns the aggregate direction).
- Population: every card a hero of the class can earn (merged pool and every boss pool), paired by CLASS against the kit and every
  engine's enablers.
- A card under a kit card is (a) a former basic attack, (b) a card whose advantage is its point (swap, cantrip, other currency), or
  (c) a genuine mispricing. Only (c) is retuned: it takes the cost and cooldown of the kit card it undercuts and nothing else.
  (a) and (b) are reported and ruled by the designer. A former basic is priced against what it competes with now; Arcane
  Explosion's and Shadowrend's re-price is RULED, NOT BUILT. A card paired only through the role's catch-all bucket is not the same
  role; `check_gu` §2 holds every card under a kit card as a named row with its group, so a new one reds.

### Before declaring an axis exclusive or absent, derive its population from the data [DR §1; DS §1]
A single implementation is not a single owner. An absence claim is derived from the data fields (`pressure > 0`, `heal > 0`,
`special`), never from card text (`pressure` IS Break).

### A repeatable draft card is legitimate when priced elsewhere [DU §1]
A cooldown is not the only rate limiter; a card priced hard on tempo or resource is already bounded. Pyroblast keeps cooldown 0
(45 Mana, delay 6.0). If one is ever taken anyway it is on uniqueness, and it is 2, not 3. `check_dr` §5 prints the live
cooldown-zero list over the draft pools' lineage shelves only (not class-wide shelves, not boss pools).

### Tags: what a card is FOR [EK §1; EL §1–§3; EN §5]
- Three vocabularies: ENGINE (rune, class-exclusive), AXIS (internal, never shown), TAG (shown on the draft card).
- Seven tags: DEBUFF · DEFENSE · BREAK · RESOURCE · OFFENSE · TEMPO · MARK. Every ability and authored rune carries one or two;
  the first is primary. Seven is the ceiling; an eighth needs an argument (`check_ek` §2 pins it as an equality).
- Tables `Classes.CARD_TAGS` and `Runes.RUNE_TAGS`; accessors `Classes.card_tags()` / `Runes.rune_tags()`; `Classes.card_tag_line()`
  is the one builder of the displayed string. Anything keyed off a tag goes through those doors.
- Tags are mechanically inert (ruling): no clause reads one. Whether runes ever read a tag waits until the designer has played tags on
  a real draft screen. `check_ek` §3: game files naming a tag pinned by name (`TAG_DEFINERS`), gate targets listed separately; zero
  in `battle.gd`, `unit.gd`, `talents.gd`, `run_state.gd`, `run_sim.gd`, `ability.gd`.
- A tag name is swept like an ability name, including talent/rune lanes, item ids and names, relics, and status labels
  (word-boundary). A same-meaning collision ships and is named (`CLASH_EXEMPT`, an equality: MARK vs the party's marks; DEFENSE vs
  the Defense Potion); a different-meaning one is renamed. Status ids `tempo`, `shattered_tempo`, `crusade_ranks` keep their ids.
- A tag is derived from the read site (the `_resolve_special` arm, `display_name`-keyed blocks in the strike loop and its door
  pieces, card helpers, and what reads the status a setup card lays), never from name or description. MARK's population is
  `battle.DISPEL_NEVER`'s named marks plus `party_mark` and `arcane_echo`; `check_el` §1 derives it live.
- A new ability or rune is owed a tag row in the same batch; the tables must not outrun the corpus either (`check_ek` §1).
- `master.html` §6c must equal `TAG_ORDER`/`TAG_INFO` word for word, retired words absent (`check_el` §2).

### The doors that bite a new draft card [DS §2; IR §1e; HL §1; KV; GM §3]
- A pure buff advertises no Perfect: `Ability.runs_skill_check()` covers damage, Break, healing, `gated`, and
  `DAMAGE_SPECIALS`/`HEAL_SPECIALS` only (`test_batch_bo` §5 biconditional). A heal riding a status joins `HEAL_SPECIALS`.
- A recast proposal (`_recast_writes`) equals what a GOOD cast writes. A `special` carrying a power needs its own arm, not a
  `RECAST_SELF_PLAIN` row (that writes `power: 0`).
- `DEBUFF_IDS` is for enemy-side afflictions; a hero-side buff is never listed. Every listed affliction has a glossary entry at
  `status_<id>`.
- A card whose arm reads no target is on the hero turn's no-target list (`_player_turn`; `check_hl` §1e).
- A card that feeds a conjunction is named in `Classes.conj_feeds` (`applies_status` or `CONJ_FEEDS`; `check_kv` §2).
- Every status the heroes lay on an enemy is in `DEBUFF_IDS` (an affliction) or `battle.DISPEL_NEVER` (a mark or other non-affliction
  work); `_dispellable_buffs` is derived from absence in both. Rime is an affliction kept out of `DEBUFF_IDS` (designer's magnitude).

### Every ability names what it builds with [BT §1; BO §5; BD §4]
From tranche 2 on, every ability names the talent node or other card it is played beside, in three places: the comment above its
definition in `classes.gd` (`AXIS:` and `SYNERGY:` lines; `test_batch_bt`), the `Builds with:` line in master.html's draft table,
and the changelog. The axis line still says what it is for; no ability may be a strictly better version of another in the same pool.

### A cross-spec coupling is named in the card text and is a bonus on a card that already works alone [DH]
- Named in the card text (the draft screen is where the decision happens).
- Hub and spoke, not pairs: the clause runs one way into a spec built to be fed; a two-way pair is two dead cards.
- A bonus on top, never a condition: no magnitude on the existing effect moves.
- Any status a feeder applies must be in `DEBUFF_IDS` (the Survivalist's breadth and the Swordmaster's Overwhelm count only that list).
- Check the clause against shipped card text too, not only the trees.

### Sweep a name against the whole roster before authoring it [BR §1; FK; FO; GC, designer; HP §0, designer; IW §0.1, designer; HI]
- Sweep every ability, talent node, status (ids and labels), rune (retired included), lane name, enemy, enemy ability, item, relic,
  glossary term, zone, event and tag.
- Ability vs ability duplicate is a real break (`Classes.pool_ability` keys on `display_name`) and must be renamed. Anything else is
  a label collision: it ships as specified and is flagged; renaming is the designer's call. A brief's account of what a name
  collides with is a premise to check.
- One name, one definition: `check_hi` §0 counts every place a name is written (`Gate.definition_sites()`) and asserts one per name;
  a new definition table joins `pool_ability`'s chain. Enemy abilities are their own namespace (Strike is a named shared label).
- Settled names, not revisited: Deflection [GC]; crests Dead Air and Dirge (not Cold Hearth/Gravesong), Tithe holds [HP §0];
  Vanguard, Invoker, Hierophant confirmed [IW §0.1]. A name the project's own prose already uses as the thing's noun has passed.
- Known label collisions shipped and named: Quarry's Mark vs Shared Mark (status id `quarry`), Blood Debt (rune vs Berserker card),
  Ironclad status `ironclad` with its own chip.

## Talents

### Talents are meta progression; a cell bought is a cell worn [BM; FX, designer]
Every cell a class owns is on every hero of that class, every run; no equip step (do not re-add one without a constraint to choose against). Questions: `Talents.can_buy`, `Talents.can_refund`.
- Earning: 1 point per CLASS per ZONE BOSS defeated (3 a completed run; partial runs bank partial credit); only classes that played earn; per class, never transferred, uncapped. Nothing in a run awards one; the end boss awards a relic and opens a tier, no points.
- Spending: a cell costs its tier (1/2/3); 27 cells = 54 points a class = 18 completions. `Talents.cell_cost`, `tiers_open`, `spend_gate_met` decide it.
- Respec: free, any time outside a run, never during one (`_locked()` on the build screen; every mutator re-checks). A refund that would strand the tier above is refused; respec clears all tiers.
- A tier needs both gates: the global difficulty gate (`Talents.TIERS_OPEN`: tier 1 at difficulty 1, 2 at 2, 3 at 3, all classes at once) and the per-class spend gate (`TIER_SPEND_MIN` cells owned in the tier below). The spend minimum is the designer's to set; 3 is a candidate (`docs/reports/FX.md` §1). A fresh save has no tiers, points or talents.
- Handoff: `Run.equip_spec_talents(idx)` from `Run.awaken` (the one door for class selection and `RunSim.start_run`, GK). A real run reads `Profile.worn_talents` for the class; a sim reads `Run.sim_talents` (`RunSim.install_builds`). RunSim never calls Profile.
- Deleted, not zeroed (pinned absent in test_batch_bm): `Run.award_talent_points`, `Run.award_spec_point`, `member["talent_points"]`, `member["talent_flex"]`, `Talents.can_learn`, `purse_for`, `points_spent`, `MAX_PER_ROW`, events verb `talent_points`, both relics' `start_talent_points` hook; and at FX `LANE_TREES`, `LANE_NAMES`, `TIER_ROWS`, `ROWS`, `CAPSTONE_ROW`, `LANES`, `CELLS_PER_SPEC`, the row functions, `can_equip`, `equipped_learned`, `Profile.talent_equipped`/`equip_cell`/`unequip_row`/`equipped_talents`, and the lane build (`RunSim.builds`, `_target_lane`, `rows_built`). `DOD_SIM_BUILDS` is still read only to warn it is retired.

### One talent tree, keyed to the class [FX, designer; GB, designer; GA; FY, designer; IK §4, designer; JZ, designer]
One tree: 27 nodes in three tiers of nine at cost 1/2/3, 54 points, each class buying from its own purse. Specs still exist; only the talent layer merged.
- A talent may not touch a rune, an ability, a passive or an engine; every node is a stat payload on a field the battle already reads. A later talent stands inside five edges (JZ): run setup is a relic's; "not an engine" means its meter only, not ordinary stats it counts; the four class passives are off-limits; no talent touches the basic attack; a talent counts statuses, never reads a named one.
- No two nodes write one field (`check_fx` §1).
- A node must pay every class that can buy it: a per-currency field writes every currency's field or does not ship (`check_fx` §4 drives every node on all four classes).
- A node's text must be true when every hero holds it; read the full-party case off the read site. Redundant is not false (Last Hope / Devoutness fields stamp the best holder's figure on every hero, so holders do not stack).
- Where a surviving node already said the thing, its magnitude and wording were taken (comment above each node names it); a node with no precedent carries a proposed number, the designer's to re-rule (FX §3).
- Rules citing deleted nodes (lane grids, Loyalty nodes, governor node terms, Instinctive Rotation, etc.) record why the rule exists; the field is dormant unless one of the 27 writes it; the rules stand for the day something writes it again (dormant count: `docs/reports/FX.md` §9). `iron_will`: the node writing it is named Iron Will (IK §4). FO's Deepening Hex floor is `RUIN_FLOOR` 8 (`10 - 2`) and Wide Watch stays retired (FY; `check_fo` §1c, §2a).
- The v2→v3 purse fold took the max of a class's three spec purses, once.

### A talent may not touch a rune, ability, passive or engine [FX, designer; DO; DP; GE §2]
Every node of the one tree is a stat payload: none grants, none carries a condition. A talent may not grant an ability nor
depend on an ability or status the hero is not guaranteed to have (talents are chosen before the run; abilities come from the
draft, runes sharpen them). Of DO's permitted list only the STAT and the RESOURCE survive (resource as FX's every-currency
rule); the spec passive, protected core and cross-row conditional do not. Read *the spec* as every class that can buy the node.

### A guarantee is the class basic and class kit [DP; HJ]
What every hero of the class holds whatever engine he holds or drops: his class basic and class kit, less the pet a
dismisser loses. A protected core, an engine and the old tree nodes are not guarantees. A status a node reads must be laid by
every class's kit (`check_do` §4; `check_gn` §1–§2). Status bets: sweep every node's rendered text against every status form
and assert the property — name-matching cannot see them.

### `check_dp.KNOWN_PAIRS` ratchet is asymmetric [DP]
A pair not in the list is an error (a new bet); a known pair gone is a notice (a repair). Every tolerated pair says whether
it is a node reading or applying a status, and whether the debuff lands on the hero or the enemy.

### Runes may still grant; keep the grant machinery [DO]
A rune is bought knowing the run. `Talents.apply_payload`'s two grant branches and `_collided` are not dead; do not delete.
A rune grant resolves through `Classes.pending_talent_ability`, not the draft resolver; a card NAME may move into a draft pool
only while its `grant_ability` definition stays put — assert every rune grant still resolves. A rune duplicating a drafted
card's grant collides and becomes an upgrade on that card (`_collided`, `Run.apply_upgrades`); a "Grants …" desc is wrong
whenever the card was drafted.

### Cutting a clause cuts its payload term [DO]
Cut the field and its read site together, and assert the field absent from all of `scripts/`.

### A re-authored cell keeps its id, lane and row [DO]
`Talents.cells_spent` prices a cell off its CURRENT row, so a moved cell mis-prices a saved allocation; moving one owes a save
migration.

### Talent-gate and naming conventions [DO]
A gate asserts the property and prints the count, never asserts a number. Name a re-authored node so it cannot be confused
with a live draft card it replaced.

### Upgraded-variant fields stay standing [DO]
Nine abilities' `upgrade` fields are read-only-zero (no node grants); the fields and read sites stay; two are in `runes.gd`'s
coercion list for the day a rune writes them.

### Re-pointing fields and constants [DP; EM]
Re-pointing several cells onto one quantity flattens them: re-point onto distinct quantities and assert distinct. Before
re-pointing a node off a field, check whether a rune writes it — keep the field and re-point its meaning; every stat field
any rune writes has a live read site in `scripts/` (`check_dp` §4). A constant quoted at more than one site moves in a
function, never at the sites; a gate asserts no caller quotes it directly.

### A contagion that marks through its own marking function needs a re-entry guard [DP]
One that always lands on a known bearer breaks recursion by identity; one landing on a random target needs an explicit bound.

## Classes

### The Sharpshooter's basic is a press sequence [CS; GC, designer; GE §1, §3, designer; JZ, designer]
His basic only (`_is_sharpshooter_basic`: held engine `lethal_aim` and slot 0, never a name). Presses = 1 + 1 per 50 Focus held, capped at `SS_SEQ_MAX_PRESSES` = 4, read when the bar opens. Focus has no ceiling; the chain must not follow it. A batch may not raise the cap; a rune may by its own fixed figure (Long Draw: +1 press at every stage and +1 cap; its fifth press opens at the four-press row — `SS_SEQ_OPEN` has four rows and is not extended — and is one more taper step). A rune raising the cap by an amount read off Focus is not sanctioned.
- Partial credit: every landed press (Good or better) counts; a miss ends the sequence and keeps what came before (replaced CN's worst-grade combine; `_worse_grade`/`_GRADE_ORDER` deleted).
- With Long Draw held, a miss costs `SS_SEQ_MISS_DRAIN` = 2 × `SS_SEQ_FOCUS_PER_PRESS` (written as that relation), decided only in `_pay_sequence_focus` as one net `_gain_focus` call, reading `missed` (written where the miss happens; a cancel is not a miss); floor 0 is `_gain_focus`'s. The drain stays (JZ, designer). Price a rune's cost in what the chain pays, never in how often it lands.
- Pays in Focus, not damage: damage resolves off the first press's grade. The payout comes after `_resolve` (a target switch dumps Focus) and only through `_gain_focus`.
- Only the Good window widens with press count; the Perfect window is held fixed (depth must not buy damage).
- The landing-rate table is a stated model (timing-error SD is a guess); `check_cs.gd` re-derives it from the constants. Pin the payout constants, not just the arithmetic.
- Tell keyed on press count, not a new `mode`; an early end reads "CHAIN BROKEN 2 / 4 — Good".
- The bot rolls per press and stops at the first failure.
- OPEN (designer's call): the gold Perfect zone is drawn on presses 2–4 and buys nothing there.

### Blood Frenzy has a second term the Berserker controls: Rage spent [CZ §1]
A passive paid in what the party tries to prevent needs a second term the hero controls. Frenzy steps from health missing and from Rage spent are summed then clamped at `FRENZY_MAX_STEPS` = 20: the Rage term fills the band sooner, never deeper. `FRENZY_RAGE_PER_STEP` = 5 (5% of a 100 Rage bar: +2% per 5% health missing, +2% per 5% Rage spent). The ledger books what left the bar, never `ab.cost`, through `BattleUnit.note_resource_spent` alone (four Rage spend sites plus the Blood Price rune's Rage-equivalent of missing health); any new spend site must report to it.

### Faith: one number sets the hold and the release [CZ §2; DA §1; HL §3, designer; HN §2, designer; DC]
`battle.FAITH_RELEASE` = 8 is the threshold, the cap on the count and Communion's "still building" guard. Builders: `FAITH_PER_ABSORB` 2, `FAITH_PER_GROUND_TURN` 1. Faith pays on the highest count held; the full peak pays (16% mitigation, +12% damage at 8; one number, not a separately capped peak). A builder rate that meets the threshold in one event changes what the card is: `check_da` asserts `FAITH_PER_ABSORB < FAITH_RELEASE` plus a pin of each and drives one absorb live. Deepest an ally can hold is `RELEASE - 1` (7); suites `be bf bg bh bi bu ce` carry `const RELEASE := 8` and `const HELD_MAX := RELEASE - 1` once each. Absorbs buy ally release frequency only; the Devout's own arrival figure is fed by the ground drip.

### Every class opens with a kit of three, inside the slot count [GN, designer; GS §2]
`Classes.CLASS_KITS` names three per class; every hero opens with them after his basic, whatever engine he takes, holds or
drops; protected; they count against the slot cap. Warrior: Crushing Blow · Pommel Strike · Mocking Blow (Bloodlust is the
Berserker's enabler, held only with the Rune of the Berserker). Hunter's third is Summon Companion (HB). One engine takes a
card away: the Sharpshooter's Lethal Aim dismisses the pet.

### One kit builder, one dedupe [GS §2; HB]
`Classes.opening_kit` appends by name and skips a card already held by any route. `Classes.kit_slots` counts the kit the hero
HOLDS less what the lineage's slots already count; `Run.ability_slots_used` adds it: every hero opens at 3, a Sharpshooter at
2. `protected_names` and `ability_corpus` walk the kit too.

### A kit card keeps its one definition where it was [GN]
A core in `spec_abilities`, a former class-wide card in `draft_ability`, resolved by `class_kit` via `pool_ability`; a
kit-only card is defined in `class_kit_ability`. Never a second copy.

### Moving a card into a kit is the designer's call [GN]
It leaves the class draft pool (a spine-taker's whole supply). The kit is in no draft or boss pool (`check_gn` §0).

### A kit card works for every hero of its class, any engine or none [GN; HB]
Proved by driving it on a hero holding nothing (`check_gn` §1). An engine that dismisses a card takes it away, never leaves
a dead one.

### The Cleric's kit has no damage card [GN, designer]
He attacks with Smite and drafts damage if he wants it. Do not complete his kit with one.

### A kit card owes the bot a case [GN]
In `battle._bot_class_kit_pick`, consulted only where the rotation fell back to the basic, above the drafted hook (which skips
kit cards) (`check_gn` §4).

### Every Hunter has a pet; only the Sharpshooter dismisses it [HB, designer]
`Summon Companion` (`Classes.PET_CARD`) is ONE card calling Ursus, Canis or Aguila, chosen at the cast. Pack Bond brings
nothing and deepens the bond. Lethal Aim dismisses the pet; its slot is his for a drafted card.

### One pet card, three calls [HB]
`battle._summon_choice` builds the calls off each companion's one definition (`Classes.companion_call`, in
`spec_abilities("beastmaster")`) at the CARD's price, under the call's name; cooldowns per companion. Picker and bot build
through it. Swap (`_do_summon`): Loyalty lives on the hunter per companion and survives; health and statuses do not. The card
is a menu entry: `_ability_usable` refuses a summon naming no companion.

### Companion vs bond readers [HB]
The strike-alongside in `_resolve` reads no engine. Loyalty growth (`_gain_loyalty`), the three boons (`_bond_reach`) and the
two ghost strikes stay inside Pack Bond. A bond reader is an `ENGINE_READ` row; a companion reader is offered to every Hunter
who fields one.

### The pet gate is its own table [HB; GT §3; GX §1]
*Pet present* = no dismissing engine equipped (`Classes.dismisses_pet`). `Classes.COMPANION_READ` (cards) and
`Runes.COMPANION_READ` (runes): `offerable` withholds every row from a dismisser; `sits_out` sits out the door-refused card
rows and every rune row while he holds the dismisser. Bond rows are in both tables. A new Hunter card or rune needing a
companion owes its row in the batch that authors it.

### The zone boss's offer asks the whole of `offerable` [HC §5, designer; HE §3]
`Run.roll_spec_ability_offer` asks `Classes.offerable` (pet AND engine halves). A triple rolled before the pet was dismissed
or the engine unslotted is filtered at its answer (`Run.ability_choice`), never repaired; the hero's screen says what it
holds back and which rune brings it back (`check_hc` §5, `check_he` §4).

### Pack Bond beside Lethal Aim: legal and visible [HC §5, ruled]
Still offered, held and slotted (`Classes.PET_ENGINES`, `Runes.needs_companion`), and says it sits out with GX's sentence
word for word on four surfaces: the pouch's engine row, the map card's Runes button (`○`, amber, sentence on hover), the kit
preview's line, the battle log's roll call (`check_hc` §6). Not a `COMPANION_READ` row.

### Mark of the Hunt [HF §7, designer]
Offered to every Hunter with a pet. Hunter halves (+25% on the marked prey, Mana his strikes restore) pay only with Pack Bond;
companion halves read no engine (half-working is a legitimate offer, GP). A `COMPANION_READ` row; door open (`door` false);
RULED seat (`seat`, `ruled`): beside a dismisser a carried copy sits out with the pet's sentence. `sits_out`'s clause for a
row whose engine itself sits out stays, for the next such row (`check_hf` §5).

### A rune can add a companion: Aper [HF §4, designer; JZ §3, JY ruling 5]
`Classes.COMPANION_KINDS` = the three every Hunter's card offers; rune-added kinds live in `Classes.RUNE_COMPANION_KINDS`.
*Is this a companion* asks `Classes.is_companion_kind`; *may this hunter call it* is `battle._summon_choice` (asks
`_pack_kinds`). Bot preference `battle.BOT_PET_ORDER`, rune's kind first. A card ordering a companion BY KIND owes a new kind
its arm: Kill Command, Ghostpack, Call of the Wild have Aper's; Call the Wilds, Twin Hunt, Primal Surge still name the three
or strike through `_companion_hit` (FOUND AT JZ). Aper stuns on every third strike, fixed, kept on the body (`aper_strikes`);
a swap, fresh call or new fight restarts it; its chip says which charge stuns.

### The summon door refuses a dismisser every route [HB]
Call the Wilds included. Call of the Wild's spirits are bodiless, not a pet; it stays castable.

### The opening kit reads slotted engines [HB; EG]
`Classes.class_kit_names_for`/`class_kit_for` = the class kit less what his engines dismiss. Unslotting the dismisser puts
the card back, so the pouch refuses that while every slot is full (`Run.engine_toggle_refusal`, shown on the disabled
button); the player benches a card first.

### Loyalty is governed by a conversion, never a ceiling [ER; EU; EV, designer]
- Loyalty does not flatten. Above `BOND_CONVERT` (8) a stack stops adding to `_comp_dmg_mult`'s strike step and feeds `_bond_mult` a second time; below it nothing changes; accrual (`_gain_loyalty`, `_loyalty_cap`) is never touched. `_bond_convert()` is the one place the split is decided (`_bond_paid` / `_bond_converted`). Figures live in `docs/reports/EU.md`.
- Ruled out by name: diminishing above nominal, soft cap, hard cap at twice nominal, hard cap at nominal.
- Raw-stack readers (Unleash, Primal Surge, Last Howl, Bring It Down) count stacks and do not convert. `_ghost_hit` (paid half for strike step, whole meter for Aguila's pierce) and `_companion_strike` (whole meter for Canis's Bleed) hold both halves. `_bot_boon_worth` mirrors `_bond_mult`'s curve and is a read site (`check_eu` §2).
- Move the split point, never the rate: a node or rune steepening the converted half is forbidden.
- `battle.CY_METERS`' 5 (where the boon reads x2) is deliberately NOT re-pointed at `BOND_CONVERT`.
- Both clamps (`BOND_MITIGATION_MAX` 0.75, Savage Presence's taunt clamp 1.0) read `_bond_mult` and bind harder.
- A converted stack never pays nothing [EV]: when it would pay into a saturated clamp it pays the strike step instead. `_bond_fallback()` decides, both halves read from one call (disjoint, sum to the meter); per stack, never per hero; saturation derived from the clamps, the later-binding clamp governs. Only Ursus has a saturation point. Aguila's party crit overshooting the crit ceiling does not fall back (not a clamp on the boon).
- Legibility: `_stamp_loyalty_chip`'s fourth line names the point at every depth (below it too) and counts converted stacks; its strike figure reads the PAID half.

### The arriving-stance principle [BP §3; GS §1; HL §1, §3; HN §2, designer]
- Every stance ability buys what the stance it leaves him in wants: cast from Aggressive (lands Defensive) → defence; cast from
  Defensive (lands Aggressive) → offence. He is never stranded.
- The pivot is one implementation, `_swordmaster_switch(u)`, and every swap calls it (Guard Change, Precision Strike, Feint, Wheeling
  Cut, Battle Poise's free pivot). Pivot (+30% damage for 1 turn on switching) is part of the swap, not of Guard Change; Guard
  Change's Break damage, Sunder Guard, No Quarter and the parry perfect stay on Guard Change.
- Guard Change is drafted and travels with the Stances as their enabler; it is the only unconditional swap (the others cost Rage
  and sit on 3- and 4-turn cooldowns).
- Stance magnitudes: Aggressive +30% damage dealt, Defensive 15% less taken, both downsides 10%; Formless takes both upsides
  (+30% dealt, 15% less taken). The all-30%/all-15% reading is rejected. Defensive being weaker is a playtest question.

### Readers branch and flip; gated cards require and stay [BW §3; DR §3–§4]
- READER (Precision Strike, Feint, Wheeling Cut): works in either guard, different in each (per the arriving-stance principle), then switches.
- GATED (Sever: Aggressive; Battle Poise, Counter Time: Defensive): refused outright in the wrong guard, at `_ability_usable`
  (one door for button, bot and cast); casting moves nothing.
- A gate must buy something: Battle Poise's buys a free Guard Change pivot once a turn off a parry; it asks `_ability_usable` about
  the real Guard Change (Formless refuses; its 1-turn cooldown is respected). It grants the PIVOT, not Guard Change's payload.
- Feigned Guard satisfies the other stance's gate at `_ability_usable` while he keeps his guard; it never calls `_swordmaster_switch`.
- `_eff_stance(u)` is for abilities only (the gates, the reader branches, Lunge's stance-keyed wound and Break rider). Seasoned
  Fighter, Killing Edge, Bracing and Untouchable read `u.stance` directly; never widen the helper to the passive.

### Exclusive axes: there are two [DR §1; HB; HJ]
Asserted as properties in `check_dr`, not a count.
- Companion summoning: the Hunter class (Summon Companion is every Hunter's class-kit card); the summon door refuses the Hunter
  whose engine dismisses the pet. Exclusive to a class, not an engine.
- Revival: the Cleric class, the Mercy holder, among abilities (Resurrection, `ENGINE_READ` row). No other class gets a card with
  that special (`check_dr` §2). Not exclusive as a channel: `BattleUnit.revive()` also serves the Revive Potion, the warband's
  Raise and Rise Again.
- Cooldown manipulation is NOT exclusive (Swordmaster, Blink, Blessing of Zeal, node fields all tick cooldowns); one function, shared axis.

## Enemies and bosses

### An enemy ability's `"target": "ally"` means own side; there is no `"self"` [standing; JL §1]
`Ability.Target` is `{ENEMY, ALLY}` and `Enemies.config` maps only `"ally"`; `"target": "self"` silently falls through to `Target.ENEMY`. Every self-cast is tagged `"ally"` (Regalia, Submerge, Shield Guard, Rootguard, Bog Guard, Frozen Stance, Moss Shell, Frost Fury, the warband's Malice spends Rally/Entrench/Raise/Overrun). The unit a support cast lands on is chosen in `_enemy_support_action`, a spend's in `_warband_spend` (asked by `_declare_intent`) — re-point there, never in the JSON.

### The end boss [BM §6; GI]
A 17th slot on the final zone's board, so a run is 49 encounters (`END_BOSS_SLOT`, `END_BOSS_KIND`, `total_slots()`). FIXED, not composed. Gains stats AND mechanics with difficulty: `Enemies.config(kind, rung)` drops any ability tagged `"rung": N` above the rung played — the end boss is the only user. It always awards a relic, no ability pick, no talent points; `Profile.note_end_boss(rung)` opens the talent tiers. Zone bosses (all three) pay a point, a relic and an ability pick.

### A zone boss node fields its zone's boss [GI]
`compose("boss")` fills the escort's `boss` role with `boss_kind()` (`ZONE_DEFS`' boss for the zone), never the roster's `boss`-tagged kinds. The node's identity is the authority and the creature follows it. Only `compose_test` (`DOD_SIM_THEME`) fills off the roster, by design.

### Elite/mini-boss budget floor is points, not enemies; the board caps at six [FA §2b; JV §1]
`compose` floors elite and mini-boss encounters with `budget = maxi(budget, 6)` — six points of budget (three power-2 enemies is typical), not six enemies. The board caps at six (`ENEMY_LAYOUTS[clampi(composition.size(), 1, 6)]`); six is the ceiling any AoE magnitude is priced against. The count is decided by the composer's walk (`_theme_combos` lists it; `_theme_pick` draws without listing).

### Every boss fight has a strategy specific to it [JW §0, designer; KE; KR; KS; KT]
Each boss fight asks the party one question of its own; the kit is built so the answer wins that fight and no other. A strategy is
the question; how hard it presses is tuning.
| Boss (zone) | Check | Mechanism |
|---|---|---|
| Bone Shepherd (Drowned Barrow) | pure damage: burst or lose to attrition | Call the Drowned (Raise) and Soul Leech (heals half of what lands) paid from Malice; Noxious Fumes (miss chance, 3 turns); Rotfiends' Corpse Explosion fills Malice, raisable once |
| Withered Warden (Forest of Old) [KE, *Kill the grove first*] | kill order | Rootbound: while another warband body stands it takes a share less of every damage (blow, tick, reflect; `_rootbound_precut`, `BattleUnit._rootbound_cut`), never Break; share in `enemies.json` `rootbound`, this kind only; escort menders Raise (Grave Totem; Grove Tender since KH §1); bot DV38 |
| Ash-Wrought Tyrant (Scarlands) [KR, *Break the Verdict*] | Break | Tyrant's Verdict hits every ally; while declared it is Overheated, taking a share more Break (`overheat`, raised at the Break door after Constitution); a Break throws the Verdict away and starts its cooldown; a stun on an unbroken boss throws it away unspent; bot DV39 |
| Icewrought Titan (Frozen Plains) [KS, *Thaw the Entombed*] | thaw | Glacier Fist: a stack of Chilled and Entomb two (`status_stacks`), aimed at the most Chilled hero (`cold_aim`; taunt wins); a hero frozen by the Titan is Entombed until a cleanse thaws it or the Titan falls (`entombs`, `_freeze_turns`); companions never Entombed; other freezes thaw after 1 turn; bot DV40 |
| Hollow Crown (end boss) [KT, *Heed the Edict*] | tempo | Royal Edict (own cooldown) stands until its next turn; each non-basic ability costs the hero `EDICT_PCT` (0.15) of max health, paid where Branded is, never felling; basic attacks and items free; taunt never holds back the Edict; bot DV41 |
Each mechanic's chip is a display chip (no dispel answers it). A mini-boss is a composed elite fight, not a boss. A boss authored
from now on names its strategy and its kit is read against it (`check_jw` §0 reads every ZONE_DEFS boss and the end boss).

### A zone fields its own kinds [KF §2; KG §1, designer; KH §1, designer]
- No two zones share a kind except the Hollow Crown (end boss; its tags compose no node) (`check_kf` §2, `check_kh` §2).
- Orc kinds, the Wolfrider and the Ash Hurler stand in the Scarlands alone; the Orc Chief is the Scarlands' elite. Rot Behemoth and
  Grave Totem stand in the Forest of Old alone. A run that draws no Scarlands meets no Orc.
- Each zone has its own elite and mender: Rimeclad Warlord (Frozen Plains elite), Drowned Thane (Barrow elite), Peat Witch (Barrow
  mender); Forest of Old fields Bog Troll, Withered Warden and seven of its own (Thornling, Bristleback, Spore Lobber, Heartwood
  Sentinel, Blightcap, Grove Tender (mender), Antlered Huntmaster (elite)); every Forest blow nature, each resists nature, soft to fire.
- A kind written on another's figures keeps them all (body, bar, moves in order, each move's damage, Break, delay, cost, cooldown);
  only name, zone, tint, move names, damage type of renamed blows (the zone's: frost, shadow, nature) and resists are its own. Since
  KJ every copy is cut to its tier as its original is, and the elites' War Cry cools at the designer's figure (`check_ji` `KJ_RULED`).
  *Healing Wave* keeps its name (`_enemy_support_action` finds it by name); Rally and Entrench keep shared names. `check_kg` §1 and
  `check_kh` §1 hold each copy to its original.
- A zone written from now on is shown to compose on its own kinds at every budget its nodes roll (`check_kf` §2 over
  `Run.ZONE_ORDER`), or the batch says which nodes fall to `compose`'s plain fallback and why.

### A passive shows itself [KL, designer]
- When a passive works: a combat-log line, a chip on the body it works through, and its name floating over that body.
- Two kinds, one door (`battle.gd`): a kind's own (`passives` in `enemies.json`) and the recipe's combo (`KJ_COMBOS`). `_kl_fired`
  writes the line and floats the name (steady float, no die); `_kl_refresh_passives` re-reads chips at fight start, every death and
  Raise, and every turn start. A new passive goes through that door (`check_kl` §2–§3).
- A passive takes a move's place: a tier-N kind carries N moves and passives between them (`check_kl` §1, `check_kj` §1).

## The run: map, rewards, items and economy

### The pouch is slot-limited [CT §1; GH; IC §3; LK §2; AN §6]
A slot holds one item TYPE and its whole stack. Slots 4 → 5 → 6 by zone (`ITEM_SLOTS_BY_ZONE`), announced on the zone-victory screen in `_resolve_boss`.
- A stack falling to zero does not free its slot: the key stays in `Run.items` until discarded (map pouch, confirmed) or sold (merchant, `SELL_FRACTION`). `slots_used()` is `items.size()`. Every writer of `Run.items` leaves an emptied key standing (events' negative take, map item use, the two end-of-battle syncs, `battle._bank_party_losses`).
- No room is a choice; a full stack is a wall. A grant with no slot becomes a swap offer on `Run.pending_item_offers`, resolved as a row of the map's picks screen (take it and give up a named stack, or decline; decline is always a button; undecided at Done = declined, LK §2; an offer that finds room by then is taken quietly, IC §3). A grant over the per-type stack cap is refused with a message. Ask `needs_slot()` before `add_item()`; `item_full()` answers the cap.
- Stack caps per type (`ITEM_STACK_CAPS`, default `ITEM_CAP` 6): Cleansing Draught 4, Cursed Visage 2, Resonating Hourglass 2. Never hardcode "six" in a refusal.
- A sale must be a loss: `SELL_FRACTION` = 0.4.

### Item effects are percentages or scale with run depth [CT §6]
Never author a flat item value. Health Potion 20% of max HP; Mana Potion 40% of max resource; Bomb 50 × (1 + 0.02 × `combat_wins`); Revive 50%; Defense +10% armor. Values live in `Run` as functions (`health_potion_heal`, `mana_potion_restore`, `bomb_damage`) that battle and map both call. FLAGGED, NOT TUNED: the Health Potion is a nerf at run start against the old flat 40 (base class HP 154/99/121/110).

### What each permanent layer is for: relic, talent, rune [EN §4; GE §2, designer; HC §1; KD; JZ, designer]
Tell by the read site:
- Read while a turn resolves and pays every wearer whatever his spec → TALENT (points, per class, gated by difficulty rung, must pay every class that can buy it). An effect that must know the spec cannot be a talent.
- Sets up the run (purse, pouch, shop, spawn line, victory pay, elite drops) → RELIC: earned automatically, pays every hero, or its holder alone where its hook is a battle-spawn stat; a relic on an existing hook is pure data. No relic hook is read while a turn resolves (read sites: `_spawn_units`, `_check_end`, `new_run`, `award_gold`, `claim_reward`, `victory_heal_pct`, `fallen_heal_pct`, `clearing_heal_note`, the price functions, RunSim's `on_battle_end`); the "NEEDS PLUMBING" in-combat hooks in `relics.gd`'s header stay out.
- This run's kit (a stat, resource, or the mechanics/values of a core ability, draft ability or passive) → RUNE (charter EM). If it must know the spec, it is a rune: scoped to the class and offered only while the engine it reads is slotted (`Runes.ENGINE_READ`, HC §1). No permanent layer is spec-specific.
- A new hook is a bigger decision than a new relic (multi-read-site hooks: census in `docs/state.md`).
- Held relics (KD): battle-spawn stat hooks (`Relics.HOLDER_HOOKS`: attack, typed damage, max health, armor, Speed, crit, Constitution, resistances) pay only the holder; every other hook pays every hero (`victory_heal_pct`, `victory_mana_pct`, `fallen_recover`, `resource_floor_pct`, and the six run-setup hooks). No relic mixes kinds; a new hook is classified in the batch that writes it (`check_kd` §1). A held relic is handed on the map through `Run.hand_relic` (arrival walk opens it first; an event's at the next arrival); unhanded it pays nobody. `Run.relic_add`/`relic_dict` refuse a holder hook; spawn reads `Run.hero_relic_add`. The twelve stat relics pay their holder twice their old party figure (designer, *Double them*) and say *The hero holding it*. A party-wide relic is handed to nobody; one hero may hold several; a holder is kept for the run; the hand-out has no Later (KD's six readings in `docs/state.md`).

### A fall stays inside its fight, except a lasting wound [JD §0.1, designer; JE §0.1/§0.2/§0.4/§0.5, designer; JF §0.2/§0.4, designer; LD, designer]
A hero who falls walks out at the 20% floor. The base clearing heal (`Run.SLOT_HEAL_PCT`, 0.15) passes him by; every relic adding to it reaches him (`Run.fallen_heal_pct`) — do not re-open by taking a relic off him. Do not re-open the ruling to make the Cairn or the map's Revive Potion reachable.
- `BattleUnit.FELL_LAST_FIGHT`, a member key written at the one return both victory branches pass, names a hero still down when the fight ended; a hero raised inside the fight is not marked, is healed, and draws no Cairn. It is read by `Run.clearing_heal` and the Cairn. The mark is one fight long; the lost health stays until healed.
- The ruling stands at the gap of fifteen; the accepted price is that the same hero falls again more often than under the old rule.
- All three zone bosses restore; the end boss is fought whole. `Run.leave_zone_boss` is the one way out of a boss's card (button, sim, resume).
- Cairnmoss Poultice buys back the base and adds nothing of its own.
- A weight gates frequency, a requirement gates relevance: do not gate twice. A boon conditioned on what just happened carries a high weight (the Cairn is at the pool's top weight). A requirement on party shape (chosen by the player) keeps its ordinary weight (Old Trapper's Camp, Humming Obelisk: 8).
- Lasting wounds [LD]: a hero still down when a fight is won takes one random wound (`Run.wound_the_fallen`, after the return at both victory sites, off `FELL_LAST_FIGHT`); a raised hero takes none; at the limit (a fourth fall) none is drawn. A Deep Gash lowers his max for the next fight. A zone boss treats each hero's oldest wound; the end boss is fought whole in health. JD's three reasons and JE §0.1 stand in LD's RULINGS OWED with LD's provisional figures, for the balancing pass. Treatments: the Peddler, three events, every zone boss.

### A rune is 150g flat and sells back for a third [EZ §0; HK §3, designer; HR §1; FG §3; HP §3]
Every authored rune costs 150g; price does not signal power. The Peddler buys back an unworn rune (bag or hero's holding) for a third, `Run.RUNE_SELL_FRACTION` = 1/3 (50g at list). Price is read live off the data at one door (`Runes.price_of`; `Run.rune_price` / `rune_sell_value`, relic discount on both halves). Retired runes keep their authored prices (68: 50g ×1, 75g ×14, 100g ×43, 120g ×3, 160g ×6, 150g ×1 Fellowship); the generated stat family keeps `TEMPLATE_PRICE` = 50. Neither is a second pricing rule. `check_ez` §0 and `check_go` §0 assert the flat price; the lineage and spine engine runes' price no gate asserts.

### A rune drops after every normal fight; class runes live with their hero; the bag is the Crest's [HK §1, designer; HR §1; IA §3; IB §0.1/§0.3; IF §3; LJ §2; LK §2/§3; HO]
One rune after every `fight` node victory only (elite, mini-boss, boss pay their own spoils), random, never chosen: `Run.roll_fight_drop`, called in the victory branch under `node_type == "fight"` (RunSim through the same door) — flat over the union of every hero's `Runes.eligible_ids`, less what is held, deduped. Do not re-pool class runes into a shared bag.
- `Run.party_rune_names` is the one held list (bag, crest, waiting drops, every hero's runes and engine runes, worn or held); a new roll door excludes it, a new rune location joins it.
- Every rune is put down at `Run.hold_rune`, routed by scope: crest rune → crest if asked and free, else the bag (crest runes only, `BAG_CAP` = 6); class/core rune → worn if asked and a slot is free, else held unworn on the hero of its class (`Run.hold_on_hero`, `Run.holder_index`), `HERO_HOLD_CAP` = 8 (both kinds counted). A rune no hero can wear stays in the bag (`Run.bag_strays`). Worn runes count toward no cap.
- A full holding is a choice for a grant (queued on `pending_rune_drops`, shown on the map's picks screen, `map_screen._pk_road_row`, against the holding it is bound for via `Run.pending_holder`: drop one or leave it) and a wall for a purchase (`Run.buy_refusal`). Never lost silently, never sold. An unequip into a full holding is refused; a SWAP is the way through.
- A hero's rune panel lists only his own rows (`Run.rune_rows`, `engine_rows`); the bag's are the crest's (`party_rune_rows`). Sections in the designer's order: CORE (every core slot, empty ones too), then WORN, then HELD, NOT WORN (core runes first); the sections are the state, so no row repeats it. Since LJ §2 the hero window's Runes tab shows cards under CORE RUNES, RUNES, HELD, NOT WORN; the held list is paged; one click moves a rune. The crest window: THE CREST then IN THE BAG, a card each. The Abilities tab: STARTING KIT, ENABLERS (headed FROM CORE RUNES), CARRIED, BENCHED (`check_if` §3). An empty slot reads *— empty —*; HN §2.6's where-it-comes-from line stands in the first empty core slot only when he holds no core rune.
- The nameplate shows his unworn held count (`Run.held_count`), read at every draw; the bag's row shows the crest's. A drop is announced on the map naming the hero (`Run.last_drop`, read once).
- Migration: `Run._hand_out_the_bag` on every load gives each class/core rune in a v14 bag to its class's hero, unworn; a hero may open over cap (the cap binds at intake).
- The waiting drop rides the save; the map answers it, so no resume branch is owed.

### No peddler, smith or event in the run's first three nodes [HR §3; HS §0; HW §2; IN §2, designer]
- The map generator deals no merchant, blacksmith or event (`Run.GATED_NODE_TYPES`) into the first `Run.SHOP_GATE_NODES` (3) columns of the run's FIRST zone only (`Run.shop_gated`: zone 0, columns 1..N); those columns hold fights and elites only. Reasons, both ruled: the first nodes teach combat before shopping, and the gold (a run opens with 60; a rune and the smith's first pairing cost 150). THE RULING IS THE REASON, NOT THE FIGURE: a change to placement order moves the figure that satisfies it.
- The zone still deals its full count (six smiths, five merchants, five events) into the remaining eleven columns, one of a kind a column (`check_hr` §3, `check_hs` §0).
- A bargain's bought merchant is gated at the same nodes: `Run.roll_offer` drops the merchant from a severity's rewards there; the option still comes and pays from the rest.
- The merchant is the reward of a rung's MILDEST DEALT severity, not severity 1: no row of `Run.REWARDS`; `Run.rewards_for` puts `MERCHANT_REWARD` behind the gold of the severity `Run.mildest_dealt_severity` reads off the rung's bands (1 on Wanderer and Warden, 3 on Ruin), never off the rung's name. At a gated elite, that severity's own reward.

## Difficulty

### Elites being the shortest fights is intended [EN §5, ruled]
Elites are burst checks; ramp specs having least room there is the intended tension, not a finding. Figures (EN, `--run 30` a rung, fully talented, first lane, companions excluded): rounds per fight elite 3.4 / 3.7 / 4.0, trash 3.9 / 4.3 / 4.4, boss 3.8 / 4.4 / 5.4 at rungs 1/2/3. CY's figures and the "no longer holds at rung 3" caveat are retired.

### The difficulty ladder [BM §5; BN §2; IM §1; IN §1]
`Run.difficulty` (saved String, chosen at the draft, armable by `DOD_SIM_DIFFICULTY`) keys into `Run.DIFFICULTIES`, folded into one multiplier at `zone_base_mult`. The old id "standard" maps to rung 2. EVERY SCALING NUMBER IS PROVISIONAL; the structure is what shipped.

| rung | name | mult | twist |
|---|---|---|---|
| 1 | Wanderer | x0.50 | played with zero talents; the gate the meta layer sits behind (target ~70% untalented first-run win; 0.50 is the nearest sampled value on a cliff between 0.60 and 0.50, not a figure to defend) |
| 2 | Warden | x1.00 | present balance byte for byte; safe slot may be severity 3 |
| 3 | Ruin | x1.30 | no mild option: safe slot severity 3–4, gambles severity 5; fixed encounters carry a modifier |

Each rung names two bands, `safe_band` (the safe slot) and `gamble_band` (the gambles); no fallback.

### Ruin's fixed modifier [BM §5; IN §1; IO §0.4; JC §0.6, designer]
At Ruin the mini-boss and every boss carry a modifier (`Run.arm_fixed_modifier`, armed at BOTH walk sites): no offer, no choice, no reward. It draws from `Run.FIXED_MODIFIER_BAND` (severity 3–4), never severity 5, and never a modifier whose `opening_burst` field is set (a free run of warband turns does not belong on a fixed encounter). The band reads the field, never a name. Which modifiers stand there follows the grades; a batch that re-grades says what fixed encounters and the Decay's marks draw after.

### A node that arms a fixed modifier offers no bargain [IR §1a, designer]
The meeting is removed, not arbitrated. `Run.offers_bargain` is the one question the map's press, the sim and `resume_scene` ask; a Ruin run loses one offer per mini-boss reached.

### The Decay's twist [LC, designer]
Past a mark of the run's clock (`Run.decay`), every ordinary fight draws one no-reward modifier (`Run.arm_decay_twist`, armed at both walk sites right after `arm_fixed_modifier`) from `Run.DECAY_TWIST_BANDS` (per mark: 1–2, 1–3, 1–4). It arms only where `offers_bargain` is false and nothing is pending ("Never two at once: a fight you bargained for keeps its own"): an elite fights its bargain, a Ruin boss its fixed modifier. Draws as the fixed modifier does: never severity 5, never `opening_burst`. (The bands per mark and the elite's twist being taken by its bargain are LC's reading.)

### Severity 5 is Ruin's alone; no modifier zeroes a class's kit [IN §1, designer]
No other rung's band reaches severity 5 (`check_in` §1 asserts over the data). A modifier that makes one hero's whole hand dead is unplayable, and severity 5 does not cross that line. The former rule that the top modifiers "bind ONE side" was OVERTURNED at IO §0.2 by the designer — do not re-propose it.

### A bargain may not pay the party [JB §0.1, designer]
Every modifier in the deck costs the party; severity says how much. A card that binds the party alone and says so is honest. A card that reads as binding both sides and binds one is a defect (like a misnamed modifier), so a modifier's words are read against what it does in the batch that authors it. Famine and Cruel Order were removed, not disabled (IO); their shape and measurements are in `docs/design-notes.md`, read before authoring a rule that resembles either.

### What makes a rule cost the party [JB §0.2, designer]
A rule costs the party when it adds to the warband's pressure on the party's health, or takes from what the party absorbs it with. The share sets how much the party's own output claws back — never the sign (the measurement, party health at fight end, is one-way). Shapes that paid the party (Hungering Dark, removed IP §1a; Dull Edge; Inverted at JB) are recorded in `docs/design-notes.md`.

### The deck is closed at twenty-five; a grade is found after building [JC §0.1, designer]
Nothing comes off the deck and nothing more goes on. A grade is found after a mechanic is built, never chosen before it; no target count per grade.

### High grades belong to absorption rules [JC §0.4, designer]
Pressure is absorbable, capacity is not. A rule that only adds to or reorders the blows stops short of the top grades. Every modifier at 4 or 5 either takes from what the party absorbs with (health, healing, resource, recoil), scales with the party's own action, or outruns the recovery rate (a burst). Damage, Break, the hand, status duration, barrier and turn order stop between 1 and 3.

### No fourth grade on turn order, Break or a barrier [JC §0.2, designer]
A 4 there would need a new shape. Porous stays a 2 at 0.4 and its range is not driven (a 3 is not worth removing a mechanic from play).

### A new modifier names both sides' shares first [JA §3; JC §0.3; JD §0.4, designer]
Before it is built, a new modifier names the two sides' shares of its quantity, read off `docs/reports/JA-shares.tsv` (a missing quantity is read the same way and added first). A quantity the warband produces none of binds the party alone however the words read. A census prices the GROSS; read it on the population the card acts on and check a capacity multiplier against what that capacity absorbs. Dividing the gross by ~2.5 to get cost is a PRIOR, not a rule: spread x1.5–x3.8 raw, x2.3–x2.8 on the right population, and it breaks where healing saturates.

### A class passive outranks a modifier [IO §0.5, designer]
Where they contradict, the class passive wins (worked example: the Tracker's/Hunter's opening turn stands under Ambushed and Outpaced). Binds the next modifier that meets a class passive.

### A modifier's severity: definition and scale [IO §2; IX §3, §0.2; IZ §1; JF §2, designer]
Severity is a rank by what a modifier costs, not how it reads (IO §2's fixed-count cut and three-deep cliff are SUPERSEDED at IX §3). Severity = cost to the reference party's health at a bargain fight's end, vs the same party with no modifier, in points (percent of max health of a party that opened with NO relic — `DOD_SIM_RELICS` none by default; the bot wears the first crest rune it draws). Reference party: Berserker, Cryomancer, Devout, Beastmaster, untalented, at Wanderer. Cuts (derived midpoints, never chosen; re-derived IZ §1):

| none | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| < 0.48 | to 1.78 | to 3.74 | to 6.88 | to 12.22 | from 12.22 |

Every grade falls out of its reading by arithmetic; counts move with costs; a re-measure re-grades by the same arithmetic, never a re-cut. A modifier that costs nothing has no severity: in no band, dealt by no rung, drawn by no fixed encounter until re-authored. Rung bands are read, never re-set to reach or fill a grade. Exemption: a modifier reading near baseline only because the bot cannot use what it removes keeps a severity. Derivation and grades: IX's report §3, `docs/reports/IZ-scale.tsv`, `docs/state.md`.

### A grade's band must be wider than its instrument [IY §0.1, designer]
A cost inside two standard errors of none is no cost and carries no severity, whatever its midpoint. The answer to a band finer than the instrument is a sharper instrument, never a wider band.

### A grade may overstate cost, never understate it [IY §0.3; JC §0.5, designer]
The grade is the highest cost measured on any population (default four or the talented incumbent, each against its own none arm, each test-bound) — what it was measured to cost, not what its error bar permits (`docs/instrument-rules.md`). Only a reading of the modifier as it stands counts. Every grade names its population and batch in `Run.MODIFIERS`' `graded` field. No modifier's words carry the build swing. Readings: `docs/reports/IY-grades.tsv`, `docs/reports/IZ-grades.tsv`.

### Two readings of one fact [IZ §0.1; JE §0.3; JF §0.1; JG §0.1, designer]
Two populations are two facts (grade takes the higher). Two readings of ONE population: a sharper instrument's replaces the blunter (grade re-graded off it). Two readings of one quantity on one population on the SAME instrument are pooled inverse-variance; the pooled mean is the grade's. Where arms share a seed block they are named correlated, and where such a tie decides a grade the covariance is computed before the grade is written. (The eight old-way ties — Ambushed, Porous, Fleeting, Encumbered, Fractured, Slick Footing, Feverish, Warded — are settled; no arm is re-read.)

### Build-keyed modifiers; free modifiers leave the deck [IZ §0.3, designer]
A modifier keyed on something only some builds do is graded on a derived, named build that does it. One keyed on something every build does that still costs nothing has no reach and leaves the deck, removed not disabled (Dull Edge, Tinderbox; shapes in `docs/design-notes.md`). The deck holds no free modifier.

### The bot's ally pools [IS §4; JO §0, designer]
Every bot ally pool is heroes-only where the player's picker admits a companion (`_bot_drafted_pick`, `_bot_class_kit_pick`, `_autoplay_pick_kit`) — a known constant bias, not a defect to fix on noticing. Superseded reading (JO §0): a batch that changes a bot ally pool re-measures no ladder; the ladder is the designer's to judge by playing.

### No rung discounts the end boss [GJ, designer]
The end boss's health and Attack read one multiplier, `Run.end_boss_mult` — the zone ladder with the rung multiplier FLOORED AT 1.0 — so rung 1 meets it at rung 2's figures; rungs 2 and 3 unchanged. Keyed on the NODE (`encounter.type == "endboss"`), never the creature. A floor, not a removal (rung 3's x1.30 stays); which reading the ruling meant is owed a confirmation (`docs/state.md`).

### The starter rung is a meta-progression gate [EN §3]
Rung 1 may not be removed as a balance change. Chain: `_resolve_boss` → `Profile.note_end_boss(Run.difficulty_rung())` → `talent_tier = rung` → `Talents.tiers_open(tier)` off `TIERS_OPEN [0, 1, 2, 3]`. Tier 0 opens nothing; `Talents.can_buy` refuses locked cells ("Locked: beat the end boss on difficulty N"). Beating the end boss on any rung opens that tier; the draft deals all three rungs ungated, so rung 1 is the only door an untalented profile can walk (EN: 97% / 3% / 0% untalented by rung). Relics (`Relics.unlock_random()` on every boss kill) are difficulty-independent. `def["rung"]` IS the talent tier index (`draft_screen`, `enemies.json` `"rung"` tags, `Enemies.config`); re-homing an unlock is a design decision, not a batch's. Do not invent a second refusal path for a renumbered ladder (`run_state.gd` already refuses pre-v10 saves).

### A rung scales enemy damage, never whether the question is asked [EO §2; GJ, ruled]
The rung may change enemy DAMAGE; not enemy health, ability sets, intents, statuses, Break thresholds or encounter counts.
`Run.zone_base_mult` (attack) and `Run.zone_base_mult_hp` (health) multiply the same `_zone_ladder(slot)`; the health path
wraps the rung in `maxf(difficulty_mult(), 1.0)`, so only a rung below 1.0 is affected. The end boss's spawn takes the health
path's floor for Attack too (the one encounter the damage discount does not reach). Measure on rounds, not completion.

### The difficulty ladder's fields [EO §2; IL §2; IM §1]
Exactly five fields with a consequence: `rung` (meta gate, enemy-ability filter), `mult`, `safe_band`, `gamble_band`,
`fixed_modifier` (rung 3's unduckable nodes). A sixth needs a reader. No band falls back; every band is non-empty over
`MODIFIERS` (`check_im` §1). Nothing else reads the difficulty: encounter counts, elite/boss composition, gold and the relic
ladder are rung-independent; `Run.difficulty` elsewhere is display and save only. Rungs: wanderer x0.50, warden x1.00, ruin x1.30.

### A rung changes mechanics only by adding a `"rung": N` ability [EO §2]
Tag in `data/enemies.json`; `Enemies.config` defaults untagged to rung 1 (baseline kit); higher rungs add. Exactly two tags,
both on the end boss. A tag removing an ability from rung 1 breaks this rule.

### Rung verification is a live untalented measurement [EO §2]
`DOD_SIM_ROWS=0` with `--run 30` a rung; a rung scaling a number nothing reads passes every static check.

### A rung may only scale a system every spec can participate in [EP §2, designer]
A rung-wide multiplier on a system with uneven participation is a spec gate. Rung-aware Break (enemy `stability`) is
REJECTED: pressure-bearing cards are uneven and the Devout held none. Before scaling any system with the rung, count the
specs that can participate (damage taken: all; a lever six specs meet is a gate).

### Spec ids vs display names [EP §2]
`inquisitor` is the Devout; `mystic` is the Survivalist. Print the display name beside the id in any spec-by-spec figure
for the designer.

## Screens and player-facing text

### The screen is 1536x864 UI units on a 1920x1080 window [feat/1080p, designer]
The window is 1920x1080 with a stretch scale of 1.25 (`project.godot`): every screen is laid out on `Look.SCREEN` (1536x864 units), so the UI draws a quarter larger than at 1280x720. A pixel-art body is drawn at its scale times `Look.SPRITE_FIT` and keeps 2 px a pixel; a background authored at 960x540 draws at exactly 2x. The battle stands two rows a side (`HERO_SLOTS`, `COMPANION_SLOTS`, `ENEMY_LAYOUTS`), the front row drawn over the back, about 400 px open in the middle, no body more than a third hidden. The pixel-art skin draws at 2 px an art pixel too (`Look.PixelBox`, `SKIN_PX`); a skinned box's words stand inside the rim drawn, and a button too small for the art's ends wears `Look.compact`. The map's lattice fits the view whole, never scrolling (`_lat_step`). [fix/1080p-polish]

### Terminology: Break damage [Working agreement]
Damage against the Break meter is "Break damage (BD)" everywhere.

### All player-facing text follows docs/text-standard.html [CJ; CL §1]
Applies to ability `description`/`perfect_text`, `passive_desc`, status/chip text, talent nodes, runes, relics, glossary, master.html's tables, and tuning from playtests. Hero/ally/party wording is §4.9 and §4.9b of the standard [JE §3, designer]. The old two-tier rule (percentages only on draft/glossary) is SUPERSEDED at CL §1 — do not apply it: a percentage is followed by its computed value in parentheses (`20% of maximum health (34)`) on every surface.

### The parenthetical is computed at render time, never authored [CL §1]
`Classes.resolve_values` expands the token; a literal digit inside parentheses in an authored field is a defect. A *final* percentage resolves to the resulting TOTAL on chips only; volatile stats resolve live; with nothing to resolve against (glossary, untargeted draft card) the percentage stands alone, no placeholder, no dash; resolution follows the owner the prose names (§4.2).

### A figure the code holds is read, never retyped [IJ §2; IY §0.5, designer; IU §0.4, designer]
Authored text stating a number a constant or its own entry holds writes a token (`{=Battle.VESPERS_PCT*100}`, `{=@damage}`, `{=@damage*Ability.GRADE_DMG_MULT.perfect}`), read by `Classes.resolve_figures` at the doors `Ability.make`, `Runes._load`, `Glossary._load`, `Classes.engine_desc`, `Talents.desc_for`, `Relics.desc_of`. A token elsewhere prints raw; one naming nothing stays visible and errors. A code table formats its figure inside its `const`. A figure no constant decides is pinned (`check_ij` §3); pins stay pinned, and a figure a batch re-tunes gets a constant then. A count the code can compute from a table is a `figure_` function taking nothing (`{=Run.figure_modifiers_dealt_beneath_top}`, via `Classes.figure_value`), never struck. A card still names no OTHER rule's figure (HO §0). `docs/master.html`'s card catalogue reads its figures through the same doors (`check_iq` §2f): a figure stated there with no door reds.

### Naming and valuing constants [IT §2a, designer; IU §0.1, designer]
Two equal literals are one constant only if a re-tune would move both (Good and Perfect figures are two; a recast table's copy of the same write is one). The test is a re-tune: move the constant at its source and only the texts that should move, move. Name a figure for what it is, card first (`MOCKING_BLOW_TURNS`, `UNBURDEN_CUT`); a figure genuinely shared by two effects is one constant and the pair is named (`BattleUnit.CHILLED_FREEZE_STACKS`). A constant a text reads holds the figure the text states — no `+ 1` between constant and text; the apply reads it bare, and another reader derives its own value at its line (`check_iu` §3).

### Card text rules [CJ; CL §1]
The player must never do math while choosing an action. No design rationale on a card (it goes in `changelog.html`); flavor at most one short, mechanically empty clause. No pronouns; always name whose percentage; `(Perfect: X)` gives the value alone; keywords capitalised (Break above all); never a bare "3 turns" (duration vs cooldown); state what a second cast does when one is possible.

### Line ceiling 44 characters [CJ]
Measured: Open Sans SemiBold, font 11, 258px draft card (45 overflows). Nothing measures the corpus against it since the width report was retired (19 Dec, the designer's: a report that could not fail).

### A status's chip tag is its own [HU §4, designer; HV §1, designer]
No two statuses show the same chip letters, counters included (Bleed `Bl<n>`, Chilled `C<n>`, Faith `Fa<n>` own theirs); case does not distinguish tags (`SL` vs `Sl` collide). A chip leading with a signed value (`+12%`) is a value, not a tag. Exempt: `BD` (Break damage) and `Ru` (Rupture). `check_hu` §4a walks every tag and counter.

### `\n` is load-bearing in tooltips [CJ; LQ]
No tooltip autowraps (Godot's default does not; `scripts/rich_tip.gd`'s keyword hover is unwrapped on purpose), so do not strip `\n` from tooltip text. `passive_desc` keeps its breaks for the chip tooltip; the hero sheet and spec screen flatten them when rendering. Removing breaks from ability descriptions needs a wrapping custom tooltip first (a code batch).

### The code's field is authoritative over master.html [CJ; EH §2]
master.html is corrected toward the code, never the reverse; its ability rows are independently authored (not the player's text), so never calibrate card wording from it. When a claim of fact is corrected, sweep every copy (master.html, code comments, the field) and sweep for the mechanism across the whole document, not just the edited section.

### Settled text fixes not to undo [CK]
The Warrior ability is `Ironclad`, not "Iron Will"; the Warden talent keeps `iron_will` / Iron Will — do not restore Iron Will to the ability. Battle Shout's registry fallback carries NO numbers — do not put a magnitude back. The end boss's `Regalia` is castable and its description names its mechanic. `docs/text-audit.html` (CJ pass + §CK pass) is the report of non-conforming text; bucket 1 (wrong) before grammar.

### Card text and comments do not name a magnitude another constant holds [HO §0, designer; HP §0, designer; HP §6; DJ §3]
Say it relative to the rule (*reaches the cap*, *the threshold*) or not at all. A card stating its own cost and payout is what a card is (Elevation's *gains 2 stacks* = `ELEVATION_STACKS`; a rune's *30% of it*); naming another rule's constant is the breach. Worked example: Elevation's *"A hero who reaches the cap with it RELEASES on the spot"* (`check_ho` §7). Forward-looking: existing instances are repaired with a literal sweep in the batch that touches their subject (Faith's thirteen cleared at HP §6, `check_hp` §6); a sweep reads every comment line, including batch-mark headers. A dated history record (*CZ moved it 5 → 3*) stays. (DF §1's sweep-on-move rule: `docs/text-standard.html` §4.13.)

### Screen flow reference [GK; KD]
main_menu → draft (pick 4 + relics) → class selection (`spec_choice.tscn`: three engine runes dealt, one taken — GK) → map (the hub: road, four hero cards, potions, burger; its first arrival hands the held relics, an event's at the next — KD) → offer (before every elite/mini-boss) → battle → sometimes shop and/or event → map. `party.tscn` is the hero sheet, opened from a card.

### A control the player needs to leave never moves with text [GT §1; LJ §2, designer]
Text whose height depends on what it says lives in a bounded scroller; the close/leave control sits OUTSIDE it. Make room for the longest text first and shrink nothing; only where the longest cannot fit, scroll the text and pin the button. Size a screen for every combination it can hold (`check_gt` §1 opens every pouch combination and presses Close; §2 buys every Peddler offer through its own button). Exception (LJ §2): the hero window's rune tiles draw a rule at font 11, cut at a word to the tile, read whole on hover (`check_ia` §3a legibility floor 11); the picks screen's tiles cut card text the same way, whole in the box beside them.

### The rune panel is the hero window's Runes tab and does not scroll [LJ §2, designer]
Its slots and held runes are cards (one click each), so HU §1's pager is their rule: held cards page at eight (the holding cap). Supersedes IB §0.1's sanctioned scroll.

### A list of cards pages; it never scrolls [HU §1; LM §1; HN §3d, designer]
When a list of discrete buttons outgrows the screen it PAGES (previous, next, *1 of 3*). The battle's abilities list (`battle.BAR_PAGE_ROWS`, `_bar_pager`; the list over *Abilities ▾*, pager a row of three under the page's last card): a page is the rows the hotkeys reach; the pager exists only on overflow; the list reopens on the page last shown for that hero; keys keep their slots whatever page shows, and no key turns a page. A card on page two is the same button through the same builder. In normal play the list fits one page (`check_hu` §1a reds when not); a crest rune granting a card adds outside the slot count and could reach a second page.

### The preview is read-only [HZ §1; LJ §2; IA §3, designer]
From a draft, Kit on each hero's row opens the hero window read-only (`_open_kit_preview`, meta `hero_window_ro`); it frees only itself, so staged choices stand. The Peddler keeps the flat list (`scripts/kit_preview.gd`), walking all four heroes; read-only, an overlay, text in a bounded frame with Close outside; it shows the state column, `(core)` suffix, ✦ marker; card hover is `Run.ability_hover`. A preview that can equip is the rune panel.

### The nameplate is a second hit area [HZ §1, designer]
A left click on a target's plate (chip or intent line included) during targeting is a click on its body (`BattleUnit._on_plate_input`); outside targeting it does nothing. It changes nothing about what is targetable. The enemy telegraph is a fight rule in `docs/combat-rules.md`.

### A chip is for a payout that turns on and off [HZ §1; IA §0.7; ID §3; IE §0.2, designer]
A chip has two states, ARMED and PAYING. A flat stat is the sheet's and the preview's. A rune chip is not a status: outlined, rune glyph, row's right end. A party effect is ONE chip, on the crest strip. Its words read every magnitude off the payload, never the authored line (`battle._refresh_rune_chips`). The crest strip shows the crest worn (so Tithe's always-PAYING chip is the strip's); a hero's plate takes a chip only for an on/off payout. The class passive has no chip (it is the sheet's *Class:* line and the class-selection card's).

### A chip is not a status [IE §0.2; IE §2a; IG §1, designer]
A chip tells the player something; it is not an event in the fiction. Engine chips (★ or a count; `BattleUnit.engine_chips`, `set_engine_chip`/`engine_chip`) are first in the row; display chips (`BattleUnit.display_chips`, `set_display_chip`/`display_chip`) sit between engine chips and statuses. Nothing ticks, dispels, purges or counts them; no Sanctity event, no float; they die with the body. Every `add_status` left is the status door's or one of fifteen named EFFECTS (`check_ig` §1a). A new chip is drawn by `set_display_chip`, never laid through the status door.

### The Vow's chip [ID §4]
It names what it silences that he holds (his ground's reflect, the Ruin draught, Suffering's heal, figure off his payload), each only while he holds what pays it; IN EFFECT while one is live, ARMED otherwise.

### A hero-side chip says which way it cuts [KF §1, designer]
On a hero's or companion's plate a harmful chip is framed red and thicker, a helpful one green and thin; the hover's first word names it. `BattleUnit.status_cut` is the one answer: *Debuff* (`DEBUFF_IDS`), *Cost* (a self-laid harmful uncleansable status, `PLATE_COST_IDS`), else *Buff*; display chips cut by id; a composition cuts as its worst ingredient. Engine chips stay unframed; the frame is never a second `ColorRect` and takes no mouse; enemy plates stay unframed. Every status in `STATUS_INFO` or laid by literal id has a row in `docs/reports/KF-cuts.tsv`, held by `check_kf` §1.

### The sheet shows what the hero is; the window shows what he wears [IH §0; LJ §2, designer]
Hero sheet: live stats, class passive, lineage's own engine, talents. What he WEARS is in the hero window (`map_screen._open_hero_window`, door: the card's Loadout button): name, two tabs (Abilities, Runes) that count what each holds, Close. Old names map: *Kit panel* = Abilities tab; *rune panel/Runes panel/rune pouch* = Runes tab; *Runes/Kit button* = Loadout; *kit preview from a draft* = the window read-only. `_open_loadout_panel`/`_open_rune_panel` open it on a tab. One click is the act (held rune wears, worn rune unwears, full kind asks the swap chooser, carried card benches; two-press Drop). Decide where a new thing is drawn before drawing it.

### The sheet's layout [IH §3, §5; II §0.6, designer]
Stats are the biggest thing on it (`party_screen.STAT_FONT`, `STAT_PITCH`), a row a line, split rather than reaching the talent board; the talent board is not widened. The sheet is titled "Class · Core" (LS). The passive block is the class passive plus the lineage's own engine (`Classes.engine_of_spec(spec)`) while its core rune is slotted, no scroller; a spine/rule-engine hero shows the class passive alone. Ability hover is `Run.ability_hover` off `Run.hero_live_config`; a worn core rune not the lineage's own shows on the Runes tab's CORE row via `Runes.shown_desc`.

### The card counts, the window names [LJ §3; HR §2; HC §5; II §0.4, designer]
The card's foot is two buttons: *◆ Choose — n waiting* while a pick is owed, and *Loadout* on every hero with a spec or awakened (hover counts ability slots, core runes, runes worn and runes held unworn). Each tab counts its own (*Abilities x / y*, *Runes x / y*). ✦ count is a line (*✦ n held, not worn*), not a door. A core rune that sits out marks Loadout ○ amber with GX's sentence on hover. Loadout carries `loadout_button` (excluded from rune-slot sweeps, `check_gx` §3); `check_ih` drives it.

### Nothing on a plate or card is drawn over anything else [IH §0, §6; IO §5; JJ §2; LB, designer]
A portrait reserves its own column; text begins where it ends. The one sanctioned overlap is a value inside its own bar, only if the bar contains it entirely. A value that won't fit sits beside or under; a plate is as wide as its longest line or the line wraps. A Label's rect is its LINE BOX, never its ink. `check_ih` §6 walks every battle plate (every class, lineage, enemy kind, longest values, full chip row, no intent, fallen), turn strip, crest strip, bargain strip, Malice strip, Resolve strip, skill-check bar, every map card state, every bargain card; a new plate or card joins that walk, naming its fullest and emptiest.

### The plate, measured [IH §6; II §0.5, designer]
Open Sans SemiBold line: 12 px at font 8, 13 at 9, 16 at 11; Pirata One 11: 16. Plate is `BattleUnit.PLATE_W` wide, portrait a 34-px column, each bar a font-8 line tall. A value too wide for its bar takes the next size down, floored at `BattleUnit.PLATE_VALUE_FLOOR`: still too wide, it drops its parenthetical (count stands) and its hover carries the whole line. A chip is as wide as its tag; the row ends with a `+N` chip whose hover names every one of the rest (`check_ii` §0.5). Heroes' stack pitched to the tallest plate; warband laid by each plate's height.

### One kind of face [IH §6b; II §0.3, designer]
Every lineage wears its class sheet's shared crop on plates, turn strip and cards (`Classes.class_icon`, `BattleUnit.portrait`). The Berserker's bust and Pyromancer's frame are kept, drawn nowhere as a face; busts for all twelve would be a commission.

### Draft label names a card's conjunction [KV, designer; KZ]
Every draft card that feeds a conjunction shows its recipe (`Classes.conjunction_lines`): a card laying an ingredient, a
rider that does (Stalking Horse), a snare whose spring does (Snare Trap's Poison); held to a driven census (`check_kv` §2),
which seats the Old Gods' engine off the caster so Ruin it marks is never a card's.

### A conjunction's weight is a *degree* on screen [HT §1.6, designer; HL §2]
Every player surface (chip, log, glossary, `docs/master.html`; `BattleUnit.tier_ordinal`) says *degree*: "Rupture is a
second-degree affliction". `tier_of` and identifiers keep *tier*. A new surface naming a conjunction's weight says degree
(`check_ht` §2).

### The computed block is the one builder for every static surface [CK §1; IH §5; KV; LJ §1; ID §1]
`Classes.computed_block(ab, attack, resource)` emits damage (school, Break damage, hit count), heal, cost, cooldown,
initiative, Perfect, and each conjunction recipe the card feeds. Callers: the draft card (`map_screen._pk_ability_row`,
attack 0 → scaling %; card shows cost and cooldown, the picks screen's detail box the whole block on hover); the ability
hover (`Run.ability_hover`, live Attack from `Run.hero_live_config`, plus its own `Scaling: N% of Attack` line outside the
block; one hover for every static surface listing a hero's cards — `check_ih` §5); an offered upgrade (`Run.upgrade_preview`,
old → new). Changing the block changes every surface. A boss's card draws through the draft card's builder.

### Two text tiers in map_screen.gd: do not make them consistent [CK §1; IB §2]
The draft card is an arithmetic-allowed surface. `map_screen._pick_button` (bench step) renders `description` alone (mid-combat
tier); the rune cache's offer renders a rune's text alone.

### The battle tooltip is the deliberate third copy [CK §1; HZ §1a]
`battle._ability_tooltip` reads a live `BattleUnit` (Surge, Empower, Resonance; "(ready in N)") and is not folded in. Its
damage line is `battle._damage_line`, shared with the enemy telegraph.

### Owed: the live-Attack prologue is written twice [CK §1; IH §5]
`Run.hero_live_config` vs the battle spawn's own sequence; folding the spawn in is its own batch. The draft card gets a real
range by changing ONE argument (`computed_block(ab, <live attack>, res_name)`).

### Layout and wrapping [CK §1; LJ §1; CJ]
If the block overflows, fix the layout: never shrink the font or truncate the block. CJ's 44-character ceiling binds
*description* lines, never `perfect_text` (autowraps).

### Owed picks open themselves on arrival, on one picks screen [IB §1; IC §0.1–0.3; ID §0.5, §1; IE §0.3, §5; LJ §1, designer]
- Every pick carried out of a fight or event (the party's picks first, then a hero's mini-boss upgrade, and an older save's per-hero draft, cache or zone boss ability) opens by itself when the party arrives at the map, in the order earned. A holding never does (a rune held unworn is shown by ✦ N).
- One picks screen for every hero (`map_screen._open_hero_draft`, z 62, meta `hero_draft`): a row per hero per kind owed (*new ability* — draft's or zone boss's offer, *upgrade*, *rune*), up to three compact cards a row (`pick_row` meta `"<hero>:<kind>"`), five rows a page, a hero's rows never split, full text and computed block in a box on hover. One click picks; Done (`_confirm_hero_draft`, *Done — n of m chosen*) takes what was chosen and leaves every undecided row owed; a kind answered and still owed reopens the screen at once. No Later button. The card's *◆ Choose — n waiting* opens it on that hero's rows. Pick counts not moved.
- Nothing on it scrolls: cards, actions and detail box inside 1,280 px; the box's text 258 px at font 11; Done and pager outside the rows (`check_id` §1b).
- A party pick is one row (`pick_row` meta `"party:<serial>"`): four tiles, 190 px, each naming its hero; Pass; the bench step for a card at its hero's cap; committed before any hero's row (`_commit_party_picks`). The map's *◆ Party pick — n waiting* under the hero cards opens the screen. A hero's row is still his own offer, pool and take; rules live in `run_state.gd`. The pick overlay is retired.
- Abilities: draft's and zone boss's offers together, each labelled with its door (*from the elite*, *from an event*, *from the zone boss* — `Run.pick_source`). Upgrades named *card: upgrade* with sentence and figures moved. Done commits rows in drawn order; the cap is counted across the two offers in that order (`_bench_needed`): the draft card takes a free slot first; a card one offer benches is not offered to the other; a card in both is drawn dead in the second.
- A section with nothing takeable now says why and stays owed; an offer with NOTHING LEFT AT ALL is SPENT (*Let it go*) (`map_screen._boss_spent`, `_upgrade_spent`; `check_ie` §5). A boss offer held back for an engine or the pet stays owed. ◆ may not stand on a pick that cannot be answered and cannot become answerable.
- Words: title *THE DRAFT* whenever the draft is on the screen, else names the kinds joined (*THE ABILITY*, *THE UPGRADE*, *THE CACHE*); never misnames its screen. The owed line enumerates precisely, then *One click picks a card; whatever you leave waits on the map.* Done counts chosen of answerable rows, in figures.

### A drop with no room is a row of the picks screen [LK §2; LK's call, ruling owed]
The pouch's swap offer and the full holding's panel are rows (`map_screen._pk_road_row`, meta `pouch:<k>` / `room:<k>`); one click on a tile gives that one up; *Leave it* declines; Done commits them first (`_commit_road`). A row undecided at Done is LEFT ON THE ROAD, never owed; the row says *— left on the road unless chosen —*. An offer finding room before the screen opens is taken quietly (`_settle_road`). Title *THE POUCH IS FULL* (item rows only) or *NO ROOM*; a rune pick landing on a full holding reopens the screen for its row.

### Reminder, not a nag [IB; IC §0.3, designer; KD]
- `Run.pending_picks` reads the four pick counters and nothing else (an unmade pick, never an unequipped holding).
- Dismissing loses nothing and opens again only at the next arrival (except a kind answered and still owed). A return from a screen the player chose to open (hero sheet, talents; `Run.map_reentry`) is NOT an arrival; a load IS. Every other way into the map is an arrival by default.
- It never covers another choice: the walk starts in the map's `_ready`, behind the framing card, each step waiting until no overlay is up (`map_screen._modal_open`). The held relics' hand-out goes first.
- Order stamped as a pick is earned (`Run.note_pick_earned`, `pick_serials` on the member): a new door awarding a pick stamps it; a new kind of pick owes the walk its screen. Unstamped picks open in party order.

### Glyphs: ◆ ↑ ✦ ○ [IC §0.4; ID §0.1, §3; IE §0.1, §4; II §0.4; IA §3; IF §3; IG §3; IH; LJ §3, designer]
- Four glyphs, four meanings, nothing else uses them; a holding and a pick never share one. ◆ a decision waits (pending pick's mark; the card's Choose). ↑ names an upgrade: map card corner (↑N), an upgraded ability's battle button, its Kit panel row, the Blacksmith's offer — those four only. ✦ names a rune: battle rune chip (`RUNE_CHIP_TAG`) and counts of runes held unworn (nameplate's and bag's `✦ N`, kit preview prose). ○ a thing you wear pays nothing: the map card's Loadout button for a slotted core rune that sits out, and a rune slot whose worn rune sits out. `check_id` §3a holds all.
- A glyph goes wherever it duplicates a state the surface already states. No panel states a row's state twice; a new panel listing things by state is sectioned by it from the start (`check_if` §3c).
- No word names two kinds of thing on two panels: CORE is a core rune wherever it appears; the Kit panel's first section is STARTING KIT (`check_if` §3c). A rare relic reads RARE on shelf and picker.

## Save and load

### Save and profile versions [BM; FX; GH; HL §5, designer; HR; IB §0.2, designer; KB; KD; LC; LD]
- `Profile` is v3 (ledger keyed to the class) and migrates v2 in one step; `MIN_VERSION` 2 (oldest with a migration), so v1 is refused, not zeroed. A v3 file is refused, not deleted, by a v2 build.
- Run save is v24 (`Run.SAVE_VERSION`, the one constant `save_run` writes); a pre-v10 save is refused and cleared (`MIN_SAVE_VERSION` 10). v11–v24 (CT, EG, GF, HK, HR, KB, KD, LC, the event engine, the event batches, MA) are tolerant; do not raise the threshold to match the version.
- A save from a newer build is refused and kept (HL §5): above `SAVE_VERSION`, `load_run` refuses and `save_run`/`clear_save` are no-ops while the file is on disk (`new_run` clears through `clear_save`); main menu says so, Continue dark.
- Bump only for a key an older build would write away, never for a value it would read generously (IB §0.2). New member keys with sane defaults (`companions_standing` GH, `wounds` LD) move no version; guard them at load.

### Load door: guard removed keys, map renames and removals, rebuild stale payloads [IQ §4, designer; IR §2, designer; IR brief §0.3, designer; KB; IS §2a/§2b, designer; HR §0]
- A key that comes off a save is guarded at every read, in `Run.load_run` (never at the drawing line). A stored offer option naming an id the table lacks is dropped, the offer dealt one fewer; an offer left empty is dropped whole and a fresh one dealt. Nothing else is re-rolled on load. An unknown class refuses the save (a hero cannot be dropped). A batch that removes or renames anything a save can name owes the guard in the same batch. A bargain already TAKEN needs nothing (`battle._active_modifier` asks the deck).
- A card renamed after the v10 save floor adds a row to `Run.RENAMED_CARDS`, read in `load_run`, append-only forever. A rename that hands an old name to ANOTHER card goes in `Run.RENAMED_CARDS_BY_VERSION`, applied only to saves older than that version (Holy's *Heal* → *Greater Heal*; the kit's Ministration took *Heal*).
- A card removed after the floor adds a row to `Run.REMOVED_CARDS` (append-only): dropped from pool, loadout, queued offers, draft refusals and upgrades, and said via `Run.load_notes`.
- A name in neither map nor any table is kept as saved and said out loud (evidence), never guessed or dropped.
- A saved rune payload rides as built; one naming a field path today's definition lacks is rebuilt whole from `Runes.definition` / `Runes.payload_fields` (keys, not values) and said; a rune defined nowhere is dropped and said. A batch that changes what a payload field MEANS records it in its report and beside the field.
- `Run.LOAD_DOOR_ANSWERS` (take, translate, drop, keep, rebuild) is one population; every key a save carries is sorted against it or a guard (`check_is` §2); a new kind of saved thing is sorted in the batch that adds it.

### A step in flight rides the save; `Run.resume_scene` places a resumed run [GF; GG; GH]
The save written on stepping onto a node carries the step; whatever it started (encounter, the bargain rolled and taken, the event drawn) rides the save until resolved.
- `Run.advance` marks visited and moves position at the click; do not move it to fix a resume.
- `claim_reward` marks the encounter `resolved` before any victory save; `resume_scene` never re-enters a resolved one. A new victory path must not save before `claim_reward`. A wipe or forfeit clears the save.
- The battle's own state is never saved; a resumed fight restarts from its opening. A mid-fight resume is a project, not a batch: snapshot only at a turn boundary (top of `_run_battle`'s loop); read `docs/reports/GG.md` §1/§2d first.
- What a resume shows again is frozen on the run (bargain via `encounter_offer`; `roll_offer` stays pure). The Peddler and forge roll in `_ready`, so a resume does not re-enter them (a quit there loses the node).
- The resume does what the abandoned button would have; every branch that changes the run saves before returning.
- A new pending thing owes the save its key and `resume_scene` its branch in the same batch (`check_gf`).
- v13 is tolerant: a v12 save lands where v12 did, except on a non-final zone boss, where it descends.

### A quit fight restarts; the party's losses do not [GH, designer; GI, designer]
The warband resets to full; the party returns as at the quit: health, Mana, pouch (`Run.items`), fallen heroes still down, a standing companion at its health.
- Losses reach the save as they land via `battle._bank_party_losses`, called from every loss door (the damage door, `_book_self_cost`, the spend line, the pouch, a companion call-in), the turn-loop top and *Exit to Main Menu*. A new party-loss source owes one of those doors.
- Only what outlives a fight today carries (health, Mana, pouch, plus the ruling's fallen hero and standing companion). Never carry a meter, status, cooldown, flag, ledger, turn order or dice. Rage resets.
- Accepted, not defects: a quit before any loss re-rolls the opening (turn order, enemies' first moves) and clears cooldowns and statuses (`docs/reports/GI.md` §4).
- A fallen hero is a member at 0 health: spawn floor 1, then `_lay_down_the_fallen`. A companion at zero is falling; one standing returns via `_do_summon`'s `returning` path with no announcement, arrival gain or effect.
- The last fall is saved as it lands; a quit before the defeat screen still loses.
- Absolute values, never deltas; nothing once the fight is decided. FK banks a spawn consumed go back onto the saved copy only.

## Code and architecture

### "Is anybody there to press?" is one question [CQ §1]
`battle._nobody_can_press()` = `sim or autoplay or DisplayServer.get_name() == "headless"`. Any modal that awaits a key press must ask it. `sim or autoplay` names the bots, not the absence of a player (a hand-driven suite clears both); a Profile flag is not a bot guard.

### Battle script split [LR]
The battle script was split at LR by subject across `scripts/battle*.gd` (no line inside a function moved); instruments read it as one text through `battle_source.gd`.

### A `--script` harness can only compile files that name no autoload [CT]
Never `preload` a script that names an autoload (`Run`, `Settings`, `Music`): autoloads are not registered when a `--script` SceneTree compiles its dependency chain, so the preload fails and cascades (CT's took `test_run_harness.gd` down while the battery still printed PASS). Read a const off the autoload at runtime instead. `Profile`, `Talents`, `Classes`, `Relics` are `class_name` scripts, not autoloads, and may be named at compile time. A gate that passes with throws did not pass: read the throw count beside the check count (live harness counts are in `baselines.json`, `harness_1`–`harness_3`).

### Item prices live in `run_state.gd` [CT]
`ITEM_PRICES` and `SELL_FRACTION` live in `run_state.gd` beside `ITEM_INFO` and the stack caps; every consumer reads them off the run node, never a copy or a preload.

### `Classes.ability_corpus()` is the only enumeration of abilities [CZ §0; GS §1]
"All the abilities in the game" is answered only by `Classes.ability_corpus()`: it walks the kits and the pools (the four former lineage-override basics are on their lineages' shelves since GS §1) and resolves talent grants through `Talents.granted_ability`. Never write a second copy in a gate. `check_cz.gd` keeps the old CL walk as a negative control asserting a set identity (the kit-override half of the difference is asserted empty). The live corpus size is in `docs/state.md`.

### Adding a name to `RECAST_GATED` does nothing unless the machinery reaches its shape [DV §3]
Before recording that an ability joins `RECAST_GATED`, drive the refusal live. The table reasons about STATUS writes; a payload of another shape (e.g. `ashes`, an integer field) gets `[]` from `_recast_targets` and is never refused. Such a card gets a bespoke condition inside `_ability_usable` (the one door, like `overcharge`, `preparation`, `reckless_abandon`) — not a pseudo-status, which `STATUS_INFO` cannot render. Every bespoke condition owes its tooltip line; two genuinely different causes get two sentences.

### The bot's refusal list is an oracle for player-door gaps, not a spec [DV §3]
Where a bot guard means "this cast would do nothing", the player's door has a defect; where it means "this cast is a bad idea", it is policy and is never promoted into a refusal. Test the handler, not the guard's shape (Hold Breath pays +40 Focus; Snare Trap fires `_hit_and_run`; Renewal's Perfect pays a burst). The bot's guard is not exact either (Deadfall): derive the exact condition from the handler.

### The bot plays by the player's rules [IL §3, designer; IN §3; IU §0.2, designer; IV §1a, §3b]
The bot may play worse than a player, never by different rules. A POLICY (a choice, e.g. not aiming support at a companion) is allowed and carries its reason; a RULE difference (price, cooldown, cap, door) is a defect, repaired in the batch that finds it. Census of record: `docs/reports/IU-bot-divergence.tsv` (held by `check_iu` §4b); RULE count is 0 and may not rise (`check_iv` §3b). Every MODEL row names the bot standing in for the player's hands. Concretely: pick qualifiers narrow only in `battle._enemy_pick_pool`, which picker and bot both ask; a card the bot could aim nowhere is skipped; every rotation arm and the enemy's three choices test `_eff_cost`, never list price; the bot swaps companions through `battle._swap_choice` at `SUMMON_SWAP_COST`/`SUMMON_SWAP_DELAY` under the shared cooldown; rune caches go through `Run.take_rune_pick` after the draft; a merchant buy asks the counter's door before gold moves; the rotation's pick asks `_ability_usable`.

### Establish why a structure is dead before deleting it [DV §1; DY §3]
A structure orphaned by a later change is a lost feature (a design question); one never wired is scaffolding (delete it). The test is provenance — name the batch that deleted the reader — not current reachability. Before deleting, count what is reachable only through it and re-home that first, then delete (DY §3: `CLASS_POOLS`' seven abilities went into live pools before the container went). Sweep for accessors (`class_pool()`) as well as the constant; re-point each reader or invert it to assert the container's absence off the source. A check that survives a deletion by asking an empty dict is worse than a red.

### A documented exception dies with its reasons [DR §2]
A suspension of a standing rule ("strictly worse, but acceptable because X and Y") is deleted when its reasons are, never re-justified around them. A comment recording a removal names the thing removed, so absence checks strip comments first (`check_dr` §4). A comment saying a file does not do X names X: before writing a comment that names a banned string, ask whether anything greps for it; never fix it with an exemption. (Instrument traps: `docs/instrument-rules.md`.)

### Names that look wrong and are right [CE; AY §6]
- The Devout's pool key is `inquisitor` (`SPEC_INFO["inquisitor"]` displays "Devout"); a `"devout"` key fails silently. test_batch_ce pins it.
- The Survivalist's spec id is `mystic`; never rename it (saves key on it).
- `wild_communion_step` is the Beastmaster's, `communion_ranks` the Devout's; they share no counter (`test_batch_ay` §6).
- `wild_communion_step`, `absolute_step`, `conduit_step` are floats and stay out of `Runes.STAT_INT_KEYS` (adding one silently truncates).

### A shared payload logs `ab.display_name`, never a literal [enemy_shield]
A payload branch used by two abilities must log `ab.display_name`; `_resolve_special` has `ab` in scope at every branch.

### Architecture reference [GH; GF; KD; FX; GK; LR, designer; refactor/battle-resolve]
All UI built in code, no editor scenes.
- `scripts/run_state.gd` (autoload `Run`): party, items, gold, the line, zones; save `user://run_save.bin` v19, auto-saved at every step onto a node, every resolution, and inside a fight as each party loss lands (GH); `resume_scene` places a resumed run (GF); relic slots (max 3) and who holds each held one (KD); the offer table (MODIFIERS/REWARDS); merchant and event scheduling; the ability-upgrade pool.
- `scripts/settings.gd` (autoload `Settings`): volume/fullscreen.
- `scripts/classes.gd`: hero configs, core kits, spec info/abilities, passives.
- `scripts/talents.gd`: one tree of 27 nodes, three tiers of nine, bought per CLASS (FX); `{id: ranks}` learned dicts (ranks always 1); `apply_payload` shared with shop runes and the one read site for a payload's `condition`; owns `ability_names` (`Run.owned_ability_names` forwards to it).
- `scripts/relics.gd`: permanent unlocks (`user://relics.json`), 1 per boss kill.
- The battle script is sixteen files, one `extends` chain, lowest first: `battle.gd` ← `battle_warband.gd` ← `battle_rules.gd` ← `battle_display.gd` ← `battle_statuses.gd` ← `battle_strike.gd` ← `battle_cast.gd` ← `battle_specials_warrior.gd` ← `_mage` ← `_cleric` ← `_hunter` ← `_enemy` (each `_resolve_special` arm is `_special_<name>`, reached through `SPECIAL_ARMS` in `battle.gd`) ← `battle_bot.gd` ← `battle_end.gd` ← `battle_menus.gd` ← `battle_scene.gd` (the one `scenes/battle.tscn` attaches). "`battle.gd`" in a rule or gate means all sixteen, read as one text through `battle_source.gd`; a function split into pieces reads as itself and its pieces (`composed_of`).
  - Every declaration (constant, variable, signal, static, and a static function the sim calls) is written in `battle.gd` only (`check_lr` §2).
  - A function goes in the lowest file that can see everything it calls; nothing is written twice (`check_lr` §3).
- `scripts/unit.gd`: combatant node (sheet animations, bars, status chips, bleed buildup meter, outline-shader hover).

### A loop over the board reads the board's size [GI]
Never `SLOTS_PER_ZONE`: every zone generates `SLOTS_PER_ZONE` slots and the final board one more (the end boss). `Run.map.size()` is the width of the board in front of the player; the tier ladder, budget ramp and `BOSS_SLOT` rightly read the constant. `check_gj` presses the end boss's own button every battery.

### An instrument that seats a lineage seats its engine rune [GK]
A member with `spec` set and no `engines` spawns a hero whose every engine read is ZERO, silently. Both fixtures seat it (`Runes.engine_pouch_for_spec`, and `awakened`); a hand-built seat must too; a check about a hero WITHOUT his engine empties `engines` after.

### Engine runes in a population walk [GK]
A population walking `data/runes.json` counts the engine runes beside it, never inside it; an exemption for them is a SET (all of them), never an id list. A payload rule exempts them by `Runes.is_engine_rune` and asserts the exempt population is non-empty.

### "Has chosen" is `awakened`, not a spec [GK]
A hero who took a spine has no spec and has chosen; a member not through class selection has neither.

### Three Godot facts for controls built in code [IH §6]
(1) A Control's theme overrides reach its minimum size only once in the tree: a `size` set before `add_child` is clamped to the default 16-px font line — parent it, then place and size it (`BattleUnit._put`). (2) A TextureRect's minimum is its texture until `expand_mode` is IGNORE_SIZE — set the expand mode before any size. (3) A wrapping Label given text before its width keeps a word-per-line height — size it, then give it text. A Container-laid control escapes all three.

### A display chip is never laid through the status door [ID §3; IG §1]
A display chip laid through `add_status` is a status to everything that counts statuses (Sanctity events, floats, dice). Draw chips via `set_rune_chips` / `set_display_chip`.

### Debug surfaces (reference) [BJ §1; HJ §3, designer; IH §0.2; IV §2; IW §0.3, designer; IF §1]
Gate for every UI surface: `Run.debug_enabled()` = dev build OR `DOD_DEBUG=1`; `DOD_DEBUG=0` forces it shut. Every use trips
`Run.debug_used` (run summary's "not a clean data point") and `Run.note_debug` (readout). Sims never reach UI surfaces
(`_debug_allowed()` excludes sim/autoplay/sim_run).
- Map burger (map_screen, ids 10-17/20-26): +200 Gold | Talent Points to 60 (spend gate applies) | Full Heal Standing Heroes |
  Jump to Boss Slot | Advance to Next Zone (never past the last) | Send Run to the Frozen Plains (`Run.debug_force_zone`) |
  Reroll Specs | All Class Abilities Unlocked = `Run.debug_grant_all` (pre-grant: class pool and class's boss pool; also
  `DOD_SIM_GRANT_ALL=1`) | Free Travel = `Run.debug_free_travel` | Test-a-Node: Shop / ??? Event / Fight / Elite / Mini-boss
  (`Run.debug_summon` books nothing).
- Battle `DEBUG ▾` (dev builds, not sim/autoplay): Full Restore | Kill All Enemies (a switch; killing-blow procs don't fire) |
  Cooldowns OFF | Enemy attacks OFF (`DOD_ENEMIES_OFF=1` headless) | per-hero Turn Lock.
- Sim env flags: `DOD_SIM`, `DOD_SIM_SWEEP` (3/6/9/12), `DOD_SIM_RUN`, `DOD_SIM_SPECS`, `DOD_SIM_ENEMIES`, `DOD_SIM_ZONE` /
  `DOD_SIM_THEME` / `DOD_SIM_BUDGET` (def 6), `DOD_SIM_TALENTS`, `DOD_SIM_ABILITIES`, `DOD_SIM_GRANT_ALL`, `DOD_SIM_ROTATE`,
  `DOD_SIM_ROUTE` (greedy|default|cautious|elites), `DOD_SIM_SHOPS`/`DOD_SIM_ITEMS` (def on), `DOD_SIM_TIERS` (def 3;
  `DOD_SIM_ROWS` reads as rows/3; `DOD_SIM_BUILDS` retired, warns), `DOD_SIM_TROPHIES`, `DOD_SIM_RELICS`, `DOD_SIM_RUNES`
  (full|stats|off, def full), `DOD_SIM_RUNE_ECON=rich` / `DOD_SIM_RUNE_POWER=<mult>`, `DOD_SIM_DIFFICULTY`
  (wanderer|warden|ruin; "standard" = warden; DEFAULTS TO RUNG 1 — set warden for a baseline row), `DOD_SIM_DEBUG` (echo log).
- A sim-family flag is read by a sim only (or a battle outside a run); `check_iv` §2 holds every env read, one row each. A flag
  that changes what a run contains is the sim's unless the player chooses that content elsewhere: `DOD_ZONE_ROTATION` is read
  by a run sim only (`=0` holds a sim to the order's first three zones).
- Non-sim: `DOD_AUTOPLAY` (one debug battle, echoes "[LOG]", never exits — kill it), `DOD_DEBUG`, `DOD_ENEMIES_OFF`,
  `DOD_READOUT` (`0` off in the player's game; `1` on in a harness, writing `user://readout_harness/`).
- Retired (recorded in `sim.sh`'s header and master.html; `scripts/` names none): `DOD_SIM_MAP`, `DOD_SIM_MINIBOSS`,
  `DOD_SIM_START_RUNE`, `DOD_SIM_SPEC_OPENING`.

### The playtest readout is a read, and it is the player's [IF §1, designer; IH §0.2]
`scripts/readout.gd` appends one JSON line a fight to `user://readout/run-<date>-<time>.jsonl` (beside the save), in the
player's own game only. It may not move a figure or spend a die. Every hook is one call behind `if _readout != null` in
`battle.gd`; the readout is a `RefCounted` naming no autoload; run-long state in `Run.readout`, which `save_run` does not
name (`check_if` §1e). On by default in the player's game, off in every harness — the save path decides (`Readout.wanted`); a
gate that turns it on removes its file. A change to it re-runs `check_if` §1b's off/on/off comparison at `--fixed-fps`.

### Readout line format [IF §1; IH §0.2]
A new figure is a new key; the line's own keys are not reused (node kind is `encounter` because `kind` names the line). Debug
actions are named (`Run.note_debug`): on the header if before the file existed, as a `debug` line after, and on the `debug`
list of every fight touched; a fight with a non-empty list prices nothing. A conjunction records `ended`/`ended_turn` (clock,
cleanse, consumer, death, or fight end; `BattleUnit.conj_end_cb`) and `break` after Constitution. Lineage is `spec` as
`Run.awaken` wrote it ("" on a spine or rule engine), with `lineage_name` and each core rune's `core_kind`
(lineage, spine, rule).

### `Runes` statics cannot reach autoloads [ES §4]
A static function on a `class_name` script cannot see an autoload (reaching `Run` is a compile error); pass data in.

### `for i in n` evaluates its range once [FK §6]
A clause that adds an iteration from inside the body needs a `while`. Converting: increment at the top, every `break` unchanged, and
`hit_i == total_hits - 1` then means the last hit including an added one. A suite that locates code by a string is a pin on that
string — re-point it, never delete it.
