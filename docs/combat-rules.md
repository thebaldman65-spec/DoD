# Dawn of Decay — COMBAT RULES

**THE FILE A BATCH IS REQUIRED TO READ IS `CLAUDE.md`, AT THE REPO ROOT. THIS FILE IS A REFERENCE
IT POINTS AT, OPENED WHEN A BATCH CHANGES HOW A FIGHT RESOLVES.** It holds the standing rules about
the fight's own machinery — the damage door and the attribution frame, the status door and what a
status carries, the crit roll, a multi-hit's charges, the collections a loop walks and the enemy's
declared turn — **and no rule that is also about a card, a rune, an engine, a talent, the ladder or
the run.** Those are in `docs/design-rules.md`.

**THE SEAM IS WHAT A RULE IS ABOUT (SET AT GR §2, RULED BY THE DESIGNER).** EF and FF split
`CLAUDE.md` by what a rule BINDS and sent the instrument rules to `docs/instrument-rules.md`; that
test kept every rule about the game in the required read, and FF measured that it had no third seam
of its kind. This file is the subject seam FU §1 named. **Its tiebreak is the old one's surviving half:
a rule that belongs to two subjects stays in `docs/design-rules.md`.** A rule about how a batch verifies itself
is in `docs/instrument-rules.md`, whatever it is about.

The two halves were asserted to rejoin byte for byte against the pre-split `CLAUDE.md`, beside a
heading partition, before either was trusted — **never by comparing sizes** — and the proof is in
`docs/reports/GR.md` §4. **Every block below was byte-identical to what stood in `CLAUDE.md` when it moved**, and stands in
the order it stood there; later batches have edited them here.

**WHEN A RULE MOVES BACK OR ACROSS, THE PIN MOVES WITH IT IN THE SAME BATCH.** None of the nine
carried a pin when it moved — measured against the pin manifest and a sweep of every suite and gate
before a byte moved. `build_pin_manifest.py`, `check_ec`, `check_ea` §3 and `check_fr` §2 treat this
file as a rule file, so a pin written against it is inside the instruments' territory, and `check_ff` asserts that no rule stands both here and in `CLAUDE.md`.

---

## THE CLAMPED CALL SITES, AND WHY `update_status` IS NOT CLAMPED (STANDING, SET AT CP §0)
**`update_status` ASSIGNS power where `add_status` MAXES it.** On the three sites whose power is
computed from LIVE STATE, that let a weaker recast overwrite a standing buff DOWNWARD — worse than
the waste CO's refusal was written to fix, and unreachable by that refusal because all three carry
a second payload.
- **THE CLAMP IS AT THE CALL SITE: Battle Shout, Stabilize, Eye of the Storm, and since CQ Blood
  Debt and Reckless Abandon**, and `_apply_elem_weak`, the one door the dormant rider and Magic Burst share. Each
  reads `status_power` BEFORE `_apply_status` and writes the chip only when the new value is at
  least as strong; Shieldwall and Split Shield reach the same end by writing `maxi(status_power(...), pct)`. `status_power` returns **-1** when nothing stands, so a fresh cast always
  writes. **THE CAST STILL PAYS** — the +5 Rage, the Mana and 5% heal, and the taunts all sit
  OUTSIDE the guarded branch, which is the whole reason the fix belongs here and not in the gate.
- **DO NOT CLAMP `update_status` GLOBALLY, AND TWO SITES SETTLE IT ALONE.** `held_breath` and
  `instinct` compute `status_power(...) - 1` and write it back — they are COUNTDOWNS, and a global
  `maxi` freezes them at their opening value forever, so neither is ever spent. Two more banks
  decrement through the same door, `mirror` and `arrows`; `feint_guard`, `berserk`, `deadfall` and
  `loyalty` are display chips (`set_display_chip`) and never touch it. **Nothing would crash and nothing would log.**
- **THE CENSUS IS IN CP's CHANGELOG ENTRY (IN `DoD-archive/changelog-archive.html` SINCE THE CUT)
  AND IS THE ARTEFACT TO READ BEFORE TOUCHING THIS**: 69
  call sites, 42 passing a power, and 29 of them calling `_apply_status` then `update_status` on
  one status (the shape that can downgrade). **`spite` is the trap in that list** — it passes a
  CAP as the power while its chip text carries the live figure, so a naive "never write a smaller
  number" rule would be WRONG there.
- **FIXED AT CQ — TWO MORE SITES HAD THE IDENTICAL DEFECT:** `blood_debt` (35 on a
  perfect, 25 otherwise, so a non-perfect re-mark dropped the standing share) and
  `reckless_abandon` (scales with Rage spent, and the cast ZEROES the bar, so a second cast in its
  own window is necessarily smaller — CM gates it below one full step, not below the standing
  value). Both took the same three-line clamp; CP had scoped itself to the three CO recorded.

## HARD CONTROL LANDS ON A BOSS ONLY ONCE IT IS BROKEN (STANDING, SET AT BATCH CR §1)
> **Hard control lands on a boss only once that boss is BROKEN. Never before.**

**THE CHECK ALREADY EXISTED AND THERE IS STILL ONLY ONE OF IT.** `_apply_status` refuses
`stunned`, `frozen`, `psychosis`, `bewitch` and `hysteria` on `target.is_boss and not
target.broken` — the same `broken` the Occultist's Madness lane rests on. **A SECOND CHECK MUST
NOT BE WRITTEN**; an ability obeys this rule by not passing `force`.
- **WHY IT HAD TO BE RE-RULED.** Flash Freeze and Snare Trap bought the boss carve-out with their
  PERFECTS. CN took the bar off both, their Perfect became their base, and **boss immunity to
  hard control silently ceased to exist** — the Occultist's whole gate rests on Broken meaning
  something. Neither could be restored to its old condition, because **"only on a Perfect" is not
  expressible on an ability with no bar.** So the gate moved to the mechanic that already exists.
  **THIS IS BETTER THAN THE PRE-FOLD BEHAVIOUR, NOT A RESTORATION OF IT: a bypass earned through
  play rather than through timing.**
- **`force` HAS EXACTLY ONE CALLER NOW AND IT IS POMMEL STRIKE.** That card KEPT its bar (25
  damage, so `runs_skill_check()` is true), so "only on a Perfect" is still expressible there and
  its perfect still lands the Stun on an unbroken boss. **REPORTED AND DELIBERATELY NOT CHANGED
  AT CR** — it is the one ability left applying hard control to a boss on a condition other than
  Broken, and whether it joins the rule is a designer's call, not a batch's.
  · **AND A COPY NEVER CARRIES IT (HU §3b, ruled by the designer).** Downwind's carry re-entered
    the door with the original's arguments, `force` among them, so a Perfect Pommel Strike's copy
    stunned a SECOND, unbroken boss — the one exception reaching a body its card never aimed at.
    The carry lays the status without it, as every other caller does or forwards a `force` no caller
    sets true (`_hold_freeze`, Frostbind's mate, `_spring_trap`); the Perfect still stuns its
    own target, and a Broken boss still takes the copy. **A carrier that forwards `force`
    re-opens this door** (`check_hu` §3b drives both).
- **`_spring_trap`'s `force_stun` PARAMETER SURVIVES WITH NO CALLER PASSING TRUE.** Left in place
  rather than removed (a shared helper's signature is adjacent scope), but **a future caller
  passing `true` is re-opening the door this rule closed.**
- **THE CONFORMING SET, CENSUSED AT CR AND WORTH NOT RE-DERIVING:** Mind Flay (`psychosis`),
  Bewitch, Mass Hysteria, Glacial Prison and Cryoclasm (both through `_hold_freeze` with no
  force) and Ricochet's
  stagger all already gate on Broken. **Flash Freeze and Snare Trap were the only two that did
  not.** *A Seize's lost turn (KU) is a Stun this door lays as the Seize forms, with no `force`, so an unbroken boss
  resists it here.*

## STANDING RULE — AN ENEMY's BREAK ESCALATES; BROKEN GIVES NO CRIT (Batch LT; the designer, 21 Dec)

- Each time an enemy is Broken, its Break meter needs `BattleUnit.BREAK_ESCALATION` (half) of its starting size more to
  Break again, cumulative, for the rest of the fight: 100, then 150, 200, 250 (`break_escalated_size`). The meter is raised
  as the enemy recovers (`recover_from_break`), so the size it rises to is the one the next blow is struck against. Heroes
  do not escalate. The bar's text names the step (*Break 0/150 (+50%)*).
- Broken costs the lost turn and 30% armor; a boss loses its stun and mind immunity; the heroes gain Resolve. It gives no
  crit chance (the `+0.25` that the strike loop, `_ghost_hit` and `_companion_hit` added is gone).

## STANDING REFERENCE — ENEMY INTENT: ONE DECLARED-ACTION STORE, THREE RE-VALIDATION BRANCHES (Batch BL §1)
**DECLARE ON SCHEDULE, RESOLVE ON TURN.** `_choose_enemy_action` is the SELECTION half lifted out
of `_enemy_turn` **byte-for-byte** — only *when* it runs moved, and a diff touching the rules
inside it breaks that promise.
· **KL MOVED THE POLICY, BY THE DESIGNER's ANSWERS** (KL's report): a ready move that cools before the basic, a move with
  no cooldown mixed with it (answers 4 and 6), and under Blood in the Water every body at the weakest hero, no taunt pulling it,
  the aim taken again as the blow goes (answer 3; `battle._kl_blood_water_aim`). Where this block says the policy does not
  move, or is untouched, it speaks of the selection before KL.
· **KS MOVED WHOM ONE KIND STRIKES, BY THE DESIGNER's PICK** (KS's report, *Thaw the Entombed*): a body whose data carries
  `cold_aim` — the Icewrought Titan alone — strikes among the heroes holding the deepest pile of Chilled (every body it could
  strike while no hero holds one), beneath a taunt and Singled Out and ahead of the Broken branch (`battle._cold_aim_pool`);
  Savage Presence, Stalking Horse and evasion still turn a blow from it. Where this block says at whom the policy aims does not move, it speaks of the selection before KS.
· **KT MOVED WHICH MOVE ONE KIND PREFERS, BY THE DESIGNER's PICK** (KT's report, *Heed the Edict*; the taunt clause KT's
  reading): a body holding Royal Edict —
  the Hollow Crown alone — issues it whenever it is ready and none of its own stands, ahead of every support and above a taunt's
  skip of the support half (`battle._edict_issue`, KL's shape for Blood in the Water); the Edict stands until that body's next
  turn, ended at the turn-start block (`battle._edict_lapse`). Where this block says which move the policy prefers does not move,
  it speaks of the selection before KT.
· **THE PROMISE BINDS THE POLICY, AND THE SELECTION ASKS THE DOOR's COOLDOWN AS IT ASKS ITS PRICE (JI §1).** Which move it
  prefers and at whom is the policy and does not move — the hexes, which joined its random pick at JL §2 and went only at a hero
  who did not carry one, ride blows the attack half reaches since JO §2, so the promise stands with no exception beside it (JL's
  ruling 7, accepted at JM §0, superseded at JO §2); a refusal the door makes is a rule, and IN §3 put the door's price
  in the selection (`_eff_cost`). **A cooldown is the same kind of thing**: `_intent_ability_usable` refuses a cooling move,
  so the choice reads the counter as it will stand on the turn the move resolves (`battle._enemy_ready`, the unit's own
  ticks `ticks_ahead` away — one from the end of a turn, two from a stunned or frozen branch, which declares before its own
  tick, none at re-validation, which chooses after it), the support half (`_enemy_support_action`) the same. **So the
  telegraph never shows a move that will still be cooling**, and re-validation has no cooldown to fall back from. **A cooldown
  ticks in the unit's own turns** — `BattleUnit.tick_cooldowns`, at its turn's start on all three of the loop's paths — and
  `start_cooldown` sets it one past the figure, so a move is refused for exactly its cooldown of the unit's turns after it;
  a held enemy, off the timeline, ticks none. **While one cools, its plate carries a `CD` chip** (`BattleUnit.sync_cooldown_chip`,
  written at the two doors that move the counter and by the debug clear): the fewest of its turns until a move is back, its hover
  naming each. A card that writes an enemy's counter any other way owes the chip a sync.
· **AN ENEMY MOVE WORTH 1.4 TIMES ITS OWN BASIC ATTACK OR MORE TAKES A COOLDOWN, AND A BASIC NEVER DOES (JI §1, the brief's
  rule; its line, *about 1.5x*, moved to the gap below it).** A basic is its kind's first free damaging move, `_cheapest_attack`'s —
  the move the Long Silence spares and re-validation falls back to. The price is what one cast does, in health: a blow's damage and
  the Burn, Poison or Fester it lays (`DOT_STATUSES`' share a tick, times its ticks — a Burn's and a Fester's turns, a Poison's
  one fewer, since it skips the turn it lands — and its chance) at the enemy's own Attack, **and since JO §1 its Break damage, a
  point at a hero turn's damage over the Break meter a hero fills, never scaled by Attack** (`check_ji`'s `break_figures` and
  `line_blow`, the one blow every gate on the line prices through), times the heroes it reaches (four for an area blow; a
  companion standing is not counted) — the move and its basic alike; a heal at the health it restores, on the median composable
  body or the caster's own for a self-heal, a whole-warband heal on four bodies. A ward and a cleanse are not priced, nor is
  anything a move denies — a hex on its blow among them, since JO §2; a Malice spend is, on its worth against its kind's basic
  (`check_jk` §2, the line read out of `check_ji`).
  **The figure is 2 under 2x, 3 under 3x and 4 past it**, in the enemy's own turns. A move a resource already bounds
  takes one too — DU §1's *priced twice* is weighed and set aside (JI's ruling 3, accepted at JJ §0). `check_ji` §1a derives the
  population off the data every battery and reds on a move the rule and the data disagree about, so **a new enemy move is
  priced in the batch that authors it** and its key written with it; a designer's hand-tune of one move goes in its `TUNED`, and a
  band the line moves on a move no brief named waits for the designer in its `HELD`.
· **THE SELECTION ASKS THE POOL WHERE IT ASKS THE COOLDOWN, AND A HEAL THE WARBAND CASTS PAYS FOR WHAT IT RESTORES (JJ §3).**
  The warband shares one pool, Malice, filled at BL's two doors — the damage door by the frame's side, which hands on what a
  blow spends past a body's last (`past_last`), and the death door — and a heal on the warband's own side costs a point of it
  for every point of health it restores. **The refusal is the selection's, at `_enemy_ready`**: a heal names its body, and
  the door reads what the heal would restore there now (`_malice_price`, its figure off `_warband_heal_figure`, no more than
  the body is missing) against what the pool holds that no other declaration has set aside (`_malice_free`) — a third refusal
  of one door, so no second gate. **A declared heal sets its price aside**, and the cast restores no more than the pool can pay
  and pays the health its bodies gained (`_warband_heal`), so re-validation asks no pool and nothing falls back on it.
  **THE SUPPORT HALF's CONDITIONS MOVED AT JJ §3, AND THE PROMISE ABOVE STANDS BESIDE THE CHANGE RATHER THAN OVER IT**: the
  healers heal whenever the pool allows and a body is hurt — missing at least `MALICE_HEAL_WORTH` of what the heal would
  restore it — the policy the brief left to the batch (JJ §3). **A new heal on the warband pays through `_warband_heal`, or
  it is free; a new damage source that passes neither door fills nothing, and damage the frame credits to nobody — the Bomb, a
  spread Burn with no source, the Wasting bargain's tick — fills nothing but its kill.** **A heal on a blighted body restores
  nothing, so `_malice_price` prices it at nothing**: the pool never keeps a healer off Blight the Well.
· **WHAT ELSE THE POOL BUYS IS A MOVE ON ITS KIND's LIST, NEVER A SIDE's ACTION (JK §1, §2), AND IT COSTS ITS BODY NO TURN (JL §1).**
  A Raise, a Rally and an Entrench stand in `data/enemies.json`, and an Overrun on the four elites and the four zone bosses. **One rides a body's declaration beside its action** (`intent.spend`):
  `_declare_intent` asks `_warband_spend` after the action is chosen, so after every heal and ward and the healers' policy stands,
  and it asks `_enemy_ready` its cooldown and its price on the body it names beside what the action already sets aside (`held`) —
  **it is bought first on the body's turn** (`_warband_free_spend`: the door's refusals asked again, its cooldown started, its arm
  paying, no delay charged) and the body then acts as declared; one rides a declaration, so one a turn — **the pool buys health at one
  Malice a point** (a Raise costs the health it stands a body up with, `_raise_figure`) **and everything else flat** (a Rally
  `MALICE_RALLY_PRICE`, an Entrench `MALICE_ENTRENCH_PRICE`, an Overrun `MALICE_OVERRUN_PRICE`) — so a declared spend sets its price aside as a heal does (`_malice_free`
  reads the rider), and its arm in `_resolve_special` pays. **A Rally is read in the shared door (`_blow_lead`, the door's first multiplying piece) and nowhere a heal passes; an Entrench at `effective_armor()`,
  the one door**; a Raise is `revive`, once a body a fight, the body down un-Broken (JD §3) and its first turn a basic
  swing after it rises. **A spend is never the declared action, so `_revalidate_intent` never meets one**; a Raise's own body is
  asked still down and unraised when it is bought, and an Overrun's still down and of the warband, its caller not yet called
  (`_overrun_holds`, and `_overrun_called` for the caller). A
  Rally's clock counts down before its bearer acts, so a body strikes rallied one turn fewer than the clock — the body that bought it once more, since it acts on the turn it buys. A new body can join
  the warband once a fight has opened, an Overrun's, one a caller, and only through `_overrun_join`: it takes a fallen body's index, spot
  and plate, its first turn after every unit waiting (the next span under Outpaced; under Ambushed not held, so it may act before the heroes
  the ambush holds), and the fallen body leaves `enemies` for good, so every loop over
  the warband walks the new body and never the old (the designer's *Elites and zone bosses*; JK's ruling 1, accepted at JL §0).
· **~~A HEX IS A MOVE ON ITS KIND's LIST, CHOSEN AS AN AFFLICTION IS, AT A HERO WHO DOES NOT CARRY IT (JL §2)~~ — SUPERSEDED AT JO §2,
  BY THE DESIGNER's RULE BELOW, AND KEPT AS IT STOOD.** Gall, Sap, Mire and
  Fester (special *warband_hex*, its status the move's own `applies_status`) deal nothing, so the attack half's `damage > 0` never
  reaches one: `_choose_enemy_action` puts every ready hex some hero in reach lacks beside the attacks it picks from at random, and
  aims a hex it picks at a hero — never a companion — who does not carry it (*_hex_open*); no draw or evasion moves it, and as a
  `special` it rolls no miss. Its arm lays it through the status door
  with the enemy as source — **and a hex that reaches every hero (`aoe`, the data's reach key; Gall since JM §0) on every hero
  standing**, each through that one door, a hero who carries it taking its clock back. Each is an affliction in `DEBUFF_IDS`, and each is read at one door: Gall in `heal_amount`, Sap at the
  bar's own setter, Mire at `effective_speed()`, Fester in `_dot_pass`.
· **A HEX RIDES A BLOW: NO WARBAND MOVE LAYS A STATUS ON A HERO UNLESS IT DEALS DAMAGE (JO §2, the designer's).** A hex is a
  damaging move's own `applies_status`: Fester on the Rot Behemoth's Wretched Bellow, folded onto a damaging move of its carrier's
  that laid nothing; since KJ no move lays Gall, Sap or Mire, and each move that lays KJ's Silenced, Branded, Doomed or Singled Out
  deals its blow's damage as it lays it (the designer's answers 3 and 6).
  So each is an attack `_choose_enemy_action` picks among the moves that deal damage, aimed as a blow is, through the
  draws and the evasions, and a single blow rolls its miss in the strike loop as the warband's other status blows do (an area blow rolls none, as every area blow); on a hit it lays its
  status through the door at the move's `status_chance`, on every body an area blow strikes, a companion among them. No move is a
  hex that deals nothing, and nothing aims or lays one past the strike loop. Each is an affliction in `DEBUFF_IDS`, read at one
  door: Gall in `heal_amount`, Sap at the bar's own setter, Mire at `effective_speed()`, Fester in `_dot_pass`.
· **Declaration**: `_declare_intent(u)`, called from `_declare_all_intents()` at battle start
  (after the opening oath/Faith hooks, which move state the policy reads), from the turn loop
  **right after** `await _enemy_turn(u)` — **NOT from the bottom of `_enemy_turn`**, which returns
  from many places, and a declaration owed on all of them is a declaration owed by the caller — on
  each lost-turn branch after the discard, and in `_hold_release`.
· **Re-validation** at resolution, `_revalidate_intent(u)`, in this fixed order: (1) ability
  unusable → fall back to `_cheapest_attack` **AND LOG IT** (a silent substitution is the intent
  system lying); (2) target gone → **re-target within the SAME ability**. A unit that cannot act
  never reaches it: each lost-turn branch calls `_discard_intent`, **DISCARDED NOT BANKED**. **READ THE TARGET UNTYPED FIRST** — a declared
  companion can be `queue_free`d between declaration and resolution, and a typed assignment of a
  freed instance errors BEFORE `is_instance_valid` can run.
· **A FOURTH counter, deliberately not one of the three**: `intent_hijacked` — Hysteria, Bewitch
  and Psychosis take the turn, so the unit ACTS but not as declared. Counted at the moment each
  branch COMMITS, never on the status alone.
· **THE `charging` STATUS IS THE SAME MECHANISM, NOT A SECOND ONE.** The wind-up stores its blow
  in `intent` like everything else. `_declare_intent` returns early on `has_status("charging")` —
  that ONE line is why a charging enemy declares once, not twice. **A later batch wanting a
  multi-turn declaration sets `intent.turns` and adds a chip. IT DOES NOT ADD A SECOND STORE.**
· **Counters go through `_istat`, NOT `_stat`** — unconditional, not sim-gated, because the
  re-validation rates are a property of the MECHANISM and must be observable in real play.
· **Categories are DATA-DRIVEN** (`_intent_category`): windup → mend → ally-target → aoe →
  `pressure > damage` → applies-status-and-not-this-unit's-hardest-hit → strike. **Order IS the
  classification**, so an enemy added to `enemies.json` classifies itself and there is no name
  table.
**NO PREDICTED DAMAGE NUMBER MAY SHIP, AND THAT IS A FINDING RATHER THAN AN OMISSION.** The strike
block fails on two counts, either fatal alone: it MUTATES on the way through (`crit_streak`,
resource restores, `float_text`, three ledgers), and every hit rolls a crit and then
`randf_range(0.9, 1.1)` — **the same call with identical inputs returns a different
number.** Icon plus a word read off the declaration is shown instead — the ability's own name, the
status an affliction applies, or a wind-up's turns — so it cannot drift. **AND SINCE HZ §1a A HOVER ON
THAT LINE, AND ON THE TURN BAR'S GLYPH, DETAILS THE DECLARED ABILITY OFF ITS OWN DATA**
(`battle._intent_hover_text`): its name, the band the hero's own cards quote (`battle._damage_line` — the
attack's roll, before armor, resistance, Block and crit, so a band and never a prediction), what it
applies, its Break damage and how many it hits — **AND NEVER WHOM IT IS AIMED AT, BY THE DESIGNER'S
RULING**. **THE BAND IS KEPT (IA §0.3, the designer's)**: it is the one line every card in the player's
hand already speaks, and a telegraph stating damage another way would teach a second vocabulary for one
screen; the percentage alone was rejected — less information, in a unit nothing else on screen uses.
**THE BOUNDARY, WHERE A LATER BATCH WILL MEET IT: the telegraph quotes the attack's own line and never
reads a target's body. The day it reads armour it is a prediction, and the finding above bites.** On
whom it is aimed at: knowing what an attack does decides whether to pre-empt it; knowing which hero it will hit
turns every defensive decision into arithmetic and retires the guessing the turn order is built on.
The declaration keeps its target for re-validation and for nothing on screen. **`test_batch_bl` greps the intent block for `attacker.attack` / `effective_armor` /
`randf_range` / `resists.get` and fails if a later batch adds a preview by reimplementing the
maths.**
· **HIDDEN INTENT IS FLAGGED, NOT BUILT** — a good mechanic and a DIFFERENT one; author it once
  the baseline is legible.
· **STATE-SENSITIVE POLICIES NOW READ THE BOARD ONE TURN EARLIER**, reported and corrected
  nowhere: `_enemy_support_action`'s thresholds, the Broken-hero exploit (the most sensitive — a
  Break window is short and a declaration made before it opens will not take it), `_lowest_hp` /
  `_threat_pick`, the taunt narrowing and the presence rolls. **The selection's policy is
  untouched — the door's refusals it asks are rules (its price, IN §3; its cooldown, JI §1; the warband's pool, JJ §3); an AI rewrite is out of scope** — **but the support half's conditions moved at JJ §3**, the healers healing whenever the pool allows and a body is hurt (the selection's bullet above).

## STANDING REFERENCE — THE RECAP LEDGERS AND THEIR BOUND (Batch BL §2)
**DAMAGE TAKEN HANGS OFF ONE DOOR: `BattleUnit.damage_taken_cb`**, fired by `_report_taken` from
`take_hit` and `take_tick_damage`. It reports the **DELTA,
not the argument** (a 52 into a hero on 40 is 40 taken, or the column disagrees with the health
bar) and sits **BELOW ALL FOUR DEATH-REFUSALS** — above them it would count health handed straight
back AND file a refused death as a killing blow. **Five `_resolve_special` branches remove a
hero's own health directly** (`phoenix`, `dark_pact`, `blood_offering`, `blood_price`,
`shared_grief`) — a price paid, not a wound dealt, so none may feed an on-damage rider — **and each
books the delta through `_book_self_cost`, which reaches the recap's ledger (GF) and `_bank_party_losses`, which banks the party's health for
the save, and no rider.**
**Blood Price's price moves with the Blood Debt rune worn (IK §1)**: it is dealt through `take_hit` to the enemy with the
most health, under the Berserker's own frame — a wound he deals, with every reader of the frame reading him — and he pays nothing.
A new damage source goes through one of the two functions; a new direct cost calls
`_book_self_cost`. Anything else reports nothing.
· **ATTRIBUTION IS A FRAME**, `_dmg_frame(src, label, src_name)`, set at **`_resolve`'s entry** —
  one site covering the strike, its splash, echoes and the recoil it costs — **re-established after
  each nested `await _resolve`** (a counter leaves the frame pointing at itself) and set explicitly at
  the DoT tick loop, from the status's `src_name`, because the applier may be dead — **and since II §3 the tick's
  credit reads the same name** (`battle._layer_credit_name`: the hero who laid it, a companion's hunter, or nobody),
  where BL §2's line had booked a Burn to the hero named *Pyromancer* and a Poison to the one named *Survivalist*. **SELF-INFLICTED IS
  DECIDED BY IDENTITY** (`victim == _dmg_src`), which covers recoil and any self-cost that passes the
  door in one rule and cannot go stale the way a name list would; the five direct costs reach it
  through `_book_self_cost`, which frames the payer and the card around the one booking and restores
  the frame it found.
· **THE FRAME NAMES WHOEVER THE SITE CREDITS, AND ONLY WHILE IT DEALS (HY §1).** Since HF the frame
  decides damage — Vow of Silence refuses what it credits to a vowed hero, Penance bills the dealer it
  names, the rule engines pay and mark off it, the Reaver counts kills by it — so a frame naming the
  wrong body moves a gate and a magnitude, not only a recap row. Two halves:
  - **A SITE THAT BORROWS THE FRAME INSIDE ANOTHER UNIT'S ACTION PUTS BACK THE ONE IT FOUND** — save
    it, set its own, deal, restore. The four callbacks a blow or a heal calls (`_on_rite_return`,
    `_on_bloodbond_guard`, `_on_brunt_guard`, `_on_blight_heal`), the Killing Cold's
    bite at a cast's own line, and every retaliation dealt inside an enemy's swing — a Tripwire, a
    Feint's return, a Mirror Guard return, Consecrated Ground's reflect (its LAYER's, by the status's
    `src_name`), Spite and the Whole Forest's bite — deal under their owner's frame and hand the swing
    its own back. **Since II §2 two more borrow under a LAYER's frame**: Blight the Well's turned heal (the blight's
    `src_name`, where it stood on the Old Gods' holder) and Umbral Sigil's echo (`_umbral_sigil_echo`, the sigil's
    caster's, where it stood on the striker). Left standing, a borrowed frame gave its borrower the rest of the swing: HY found the
    vow's share giving the Devout an Orc Raider's, so his Vow of Silence blanked a teammate's Tripwire
    and the reflect, and Penance's mirror stopped paying.
  - **THE VOW'S SHARE BORROWS NOTHING: THE HALF THE DEVOUT CARRIES IS THE DEALER'S WOUND ON A SECOND
    BODY (HZ §0.1, the designer's ruling), so `_on_vow_share` keeps the frame it found** — the Covenant
    share's and One Soul's shape. The vow moves where a blow LANDS, not who swung it: the Devout's taken
    ledger books the raider, a Devout the share fells is the raider's kill, Penance's mirror pays on each
    body (the two sum to the whole blow's but for a point of rounding when both parts are odd), and a
    Covenant-bound Devout shares the carried half. **THAT POINT IS KEPT (IA §0.4, the designer's) AND IT IS
    NOT A DEFECT TO RE-FIND**: one point, on blows of 4k + 2 at power 50 (18 → 9 + 9 mirrors 5 + 5 against
    the whole's 9), in the player's favour — rounding per body is how every per-body effect rounds. *The
    whole blow's mirror less the kept part's* was rejected on its shape: a subtraction couples two bodies'
    mirrors so neither can be computed where it is dealt, the shape that gave 0.35 − 0.25 =
    0.09999999999999998, which is why reversal in this codebase is a recomputation. A frame names a dealer and re-runs nothing: the
    swing's riders fire once, in `_resolve`, off its result.
  - **A SITE OUTSIDE EVERY ACTION SETS ITS OWN** — Snare Line's spring (`_snare_line_tick`), an armed
    Deadfall's, a Ruin detonation (the Occultist's) and a bomb (the pouch's, so a frame naming nobody:
    it credits no hero). With none, a site at a turn's start dealt under whatever the last action left.
  - **TWO OWNERS CONFIRMED AT HZ, BY THE DESIGNER: A BOMB NAMES NOBODY, AND A LAID STATUS'S DAMAGE IS ITS
    LAYER'S.** An item's damage is the party's — nobody in the frame and nobody in the ledger, and the
    two must agree; naming the thrower would hand his own Vow of Silence the party's bombs. And a laid
    status pays as its layer wherever it lands — Consecrated Ground's reflect, Snare Line's spring, the
    Deadfall and Burning Ground alike (DI's rule), and since II §2 Blight the Well and Umbral Sigil's echo — so a vowed
    Cleric's ground reflects nothing for anybody, which is the trap the rune chips show (`battle._refresh_rune_chips`).
  - **A FIGURE PRINTED OR PAID OFF A BLOW IS THE BLOW THAT LANDED, NEVER THE BLOW THAT WAS COMPUTED (IA
    §0.6, the designer's; it generalises this frame's rule).** A reader that takes a damage figure above the
    gate that could refuse it pays, or prints, a blow that never landed — the frame's defect one layer out.
    The worked example is the ground's reflect: its log line and Lifewell read the figure computed above the
    vow's gate, so a reflect its layer's vow silenced still printed *reflects N* and still watered the
    party. **Both read what passes the gate now**, asked under the ground's own frame through the gate's
    own predicate (`battle._vow_silences`, which `_deal_gate` asks at the two doors) — one answer, so the
    line, the heal and the door cannot disagree.
  - **AND THE CHEAPEST WAY TO OBEY IT IS TO KNOW BEFORE YOU COMPUTE (IC §1b, the designer's; it completes the rule
    above).** `_resolve` asks `_vow_silences` ONCE a strike, above the computation, under the frame that credits the
    blow — the attacker's, which every site in the swing that borrows it has put back by the door — and one branch
    above the first reader turns a silenced blow into a zero blow for everything below it: the recap's credit,
    `total_dealt` (the card's lifesteal, the rune's, Siphon and recoil after the loop), the Ruin leech, the door, the
    float (SILENT alone) and the line (*silenced by Vow of Silence, +N BD* — no figure, not a 0). Readers each
    asking late is how the defect got the five members IA's census found. **A site inside the swing that deals under
    another frame asks for itself** and never inherits the strike's answer (the reflect, HY §1c). **WHETHER A BLOW
    REACHED ITS BODY IS NOT ITS FIGURE** (`connected`): a silenced hit was not missed, blocked or parried to nothing —
    its Break lands and a hit-count rider still fires on it (Anointing's Ruin). `take_tick_damage` floats its caller's
    label only for a tick the gate let land. **A DOOR CALL OUTSIDE THE STRIKE THAT PRINTS OR PAYS ITS OWN FIGURE ASKS
    `battle._landed` BEFORE ITS DOOR** — the figure, or 0 when the vow will refuse it under the frame standing then —
    and prints and pays that. IC's report, §2, partitioned the sites and left three live; **II §1 closed them** — the
    damage-over-time tick's line, Blight the Well's line and credit, the bleedout burst's float and line — and its five
    dormant members are still listed there.
  - **ROOTBOUND IS A CUT, NOT A GATE, AND OBEYS THE SAME RULE (KE §1).** A Rootbound body — the Withered Warden's,
    `data/enemies.json`'s `rootbound` — takes a share less of what reaches it while another body of its warband stands.
    The strike knows before it computes: `_resolve` cuts the blow beside Shielded and marks it (`rootbound_precut`), so the
    credit, `total_dealt`, the float and the line all read the figure that lands, and its door passes it uncut. **A door
    call outside the strike that prints or books its own figure cuts it on the line above its door**
    (`_rootbound_precut`, which marks the door the same way), or prints `_landed`'s answer where it already asks it; and
    **the two doors cut whatever reaches them whole**, so no source written later steps around the cut. The door floats
    nothing of its own. Break damage is never cut. FOUND AT KE names the seven dormant door calls and the three lines that
    state a rule's figure rather than a body's.
  - **THE SHAKE IS DAMAGE'S. A BLOW THAT LANDS NO DAMAGE DOES NOT SHAKE, EVEN A CRIT (ID §0.4, the designer's; it
    generalises the rule above from figures to feel).** A shake on a silenced crit promises damage that never happened —
    the same lie as a figure beside SILENT. *A silenced hit carries nothing* was REJECTED: its Break landed and the crit
    made that Break bigger, so its CRIT tag on the line and its Break figure are what the player keeps — a silenced hit
    floats SILENT, plays the plain impact and does not shake.
  - **A RECOIL'S FLOOR IS THE BARGAIN'S, NOT THE BLOW'S: IT BILLS FOR TAKING THE ACTION, NOT FOR LANDING IT (ID §0.3, the
    designer's).** `recoil = maxi(round(total_dealt × pct), 1)` bills 1 to an attack that dealt nothing — a blocked
    one, an absolute parry, a blow the vow refused — so a bargain's cost cannot be dodged by dealing nothing; **an
    exception list on a bargain's cost is how a bargain stops meaning anything**, and none is written. Only an attack that
    reaches the strike loop pays it: a single-target miss does not, and a card resolved as a `special` never recoils unless it strikes first
    (`Ability.STRIKES_FIRST`: Wheeling Cut, since LI).
    Mirrorbound's card says the floor and both sides since ID §4.
  **A NEW DAMAGE SITE SAYS WHOSE FRAME IT DEALS UNDER**: `check_hy` §6 holds the census of every function
  that deals damage, reds on one it does not know, and reds on a borrowed frame the function that borrowed it
  never puts back.
· **BY KIND, NEVER BY INSTANCE** — `_taken_source` reads `BattleUnit.enemy_kind`, stamped AFTER
  the "boss" alias resolves. `unit_name` happens to agree today; keying on that agreement would
  make the aggregation an accident the first uniquely-named enemy breaks.
· **THE BOUND: `TALLY_KEYS_PER_HERO = 24` rows per hero per map, INCLUDING the `(other)` row**;
  `TALLY_KILLS_MAX = 12`, oldest kept. **Overflow FOLDS into `(other)` rather than being
  dropped** — the total stays exact and only the breakdown gets coarser, which is the right way
  round when the panel reports a top five.
· **Banked by `_bank_run_ledgers()`**, from `_check_end`'s run branch AND from `_do_forfeit` (a
  forfeit never reaches `_check_end`, and the abandoned fight is exactly what the tester wants
  explained). **Idempotent** — it clears the slices as it banks.
· Renderer `_append_breakdown(...)` is written ONCE and called TWICE (whole run, final battle);
  everything goes into the SAME line list `_summary_plain_text` walks, so the Copy button stays
  complete. **Not a defeat-only screen** — wipes, forfeits and completions all get it.
## STANDING RULE — CRIT CHANCE ABOVE A CERTAINTY BECOMES CRIT MULTIPLIER (Batch EW; rate ruled at EX)

> **A total crit chance over 100% cannot make a hit more certain, so the surplus is paid as
> critical DAMAGE instead — from every source, game-wide, at `battle.CRIT_EXCESS_STEP`.**
> **It converts the ASSEMBLED TOTAL and never a single source**, because the ceiling belongs to no
> one term.

**THIS IS NOT FOCUS'S CONVERSION AND MUST NOT BE FOLDED INTO IT.** Focus converts at a DEPTH IN ONE
METER (`unit.focus_convert`, still 100, still `FOCUS_STEP`); this converts a TOTAL assembled over
thirteen statements, carrying fourteen terms, since HB added the pity meter. **A hero at 80 Focus is below his own split point, is still contributing +40% crit
chance, and can be past 100% TOTAL once a talent or two are added — both conversions
fire on that blow and nothing is counted twice**, because the sub-split Focus is inside
`crit_chance` and was never paid as multiplier.

- **THE ROLL HAPPENS AT FOUR SITES AND THE BRIEF ASSUMED ONE. THIS IS THE THING TO KNOW BEFORE
  TOUCHING CRIT.** `_resolve`'s strike loop is the only one that assembles more than three terms;
  `_ghost_hit` and `_companion_hit` each assemble the base rate and `crit_bonus` (a Broken
  target's 25% was a third term until LT removed it), `_heal_crit_mult` the same two, and all three **wear none of the strike loop's other terms** — measured over
  202,000 crit rolls at three loadouts, the deepest any of the three reached was **0.37**. **So the
  RULE has one body and the four rolls spend it.** A fifth roll that forgets the call is the defect
  `check_ew` §0 exists for, and it is derived rather than listed: a crit roll is a `randf() <`
  against a NAMED variable whose declaration carries `CRIT_CHANCE`.
- **THE CHANCE MUST BE NAMED AT EVERY ROLL SITE, AND THAT IS A PROPERTY RATHER THAN A STYLE.** A
  roll comparing against an inline expression cannot hand the SAME value to the conversion — it
  would have to recompute it, which is a second copy of the assembly, which is the drift
  `_bot_boon_worth` already cost this project once.
- **THE RATE IS `CRIT_EXCESS_STEP` AND IT WAS RULED AT EX: 1.0 → 0.50.** EW shipped it at Focus's
  own exchange rate (0.005 of chance below the split for 0.005 of multiplier above it, so one for
  one) and flagged it rather than tuning it. **The designer ruled 0.50, and the reasoning is
  recorded so the priced alternative is not re-proposed later as a discovery:** 1.0 is a rate tuned
  for ONE meter that one spec builds on one target, and this constant prices a total assembled over
  **thirteen statements — fourteen terms since HB** — and fed by the whole party. Nothing has ever tested that
  those two answers should be the same number. **It is still deliberately NOT written as a
  derivation from `FOCUS_STEP`**: a derivation would assert they must stay equal, and one line is
  what makes this constant movable. `docs/reports/EX.md` §1.
- **THE MEAN IS NOT WHERE THIS LIVES — PRICE IT ON THE TAIL.** At 0.50 and a fully-talented loadout
  the party's crit output rises about **+1.2%** live (±0.11 floor); at rows 1–3 and rows 0 the
  conversion is **below the noise floor and the arms cannot see it**. **But the blows that do land
  past a certainty go from ×1.5 to a mean ×2.5** — and the term feeding that tail (Aguila's boon on
  an uncapped Loyalty meter) has no ceiling anywhere. **A rate chosen off the party mean is a rate
  chosen at the wrong statistic.**
- **AND THE WORST-BLOW FIGURE IS A SAMPLE MAXIMUM, SO IT DOES NOT CONVERGE — DO NOT QUOTE ONE AS A
  BOUND.** Four independent rows-1–9 arms read worst totals of **7.20 / 11.12 / 12.24 / 18.09**,
  a 2.5× spread, because the term feeding them is unbounded. **The stable figures are the RATIO
  (0.50 buys exactly half of 1.00, at every arm) and the aggregate band.** EX §1c.
- **ROWS 0 IS A NEAR-ZERO, NOT A STRUCTURAL ZERO, AND EW's REPORT SAYS OTHERWISE.** The conversion
  **can** fire with no talents equipped: measured **2 crossings in 40,437 hero strikes**, totals to
  **1.09**, with 208 strikes at or past 0.50. **`_party_crit_bonus()` is gated on
  `has_engine("pack")` and NOTHING ELSE** — no talent, no row — so Aguila's boon on an uncapped
  meter reaches a certainty at rows 0. It is still a sound noise floor (the crossings move that
  arm's mean by +0.0002% against a ±0.11% floor), **but it is a rare event and must not be asserted
  as impossible.** EX §2.
- **IT CANNOT REACH AN ENEMY, AND THAT IS STRUCTURAL.** `_party_crit_bonus()` is hero-gated at its
  read site; `crit_bonus` is written on the HERO spawn path and inherited only by a companion (the
  one other writer it had, a battle modifier that subtracted, was removed at IZ §3); every remaining term is a talent counter and an enemy is
  allocated no tree. **Measured: 69,932 enemy crit rolls, deepest total 0.3500, none at a
  certainty.** A future enemy ability that raised one would need this checked again.
- **THE ROLL IS DELIBERATELY NOT CLAMPED.** `randf()` returns [0,1), so `randf() < 1.93` and
  `randf() < minf(1.93, 1.0)` are the same blow. A `minf` there would change no behaviour and would
  add a SECOND place the ceiling is written down, which is the drift this rule exists to avoid.
- **ONE DISPLAY SURFACE SHOWS A PARTIAL CRIT TOTAL AND IT IS NOT A ROLL.**
  `party_screen`'s hero card prints the base rate (spelled as a literal) plus `crit_bonus`; five
  `battle.gd` sites store `CRIT_CHANCE + crit_bonus` as Burn's `power` rather than roll it as a chance (two of them since Stoke
  and Cinderfall set an unlit enemy Burning), and nothing reads that power. **None can know the assembled
  total** — it depends on the ability, the target and the board — so none was changed, and a sweep
  for "places that read `CRIT_CHANCE`" must not mistake any of the six for a roll site.

## STANDING RULE — CHARGES AND ON-HIT EFFECTS COUNT HITS, NOT CASTS (Batch BR §1)
**A multi-hit ability spends one charge PER HIT and fires its on-hit effects PER HIT.** Aimed
Volley is three shots; under Arcane Arrows it spends **three** of its charges and forks **three**
times. Magic Missiles and Called Volley behave the same way. **This is a real power increase for
multi-hit abilities and it is deliberate — it is what makes a multi-hit kit and a charge bank a
BUILD rather than a coincidence.** A strike that MISSED or was BLOCKED spends nothing, and neither
does one an absolute parry zeroed: a charge rides a blow that landed.
· **WHERE IT LIVES**: `_arcane_arrow_splash` is called from INSIDE `_resolve`'s hit loop,
  after the strike resolves, and ONE function both spends the charge and deals
  the blow. It reads `final` — the damage THIS hit actually dealt — rather than re-deriving from
  the ability's nominal damage, which would drift the moment a crit, a resist or an armor read
  differed.
· **APPLIED RETROACTIVELY, AND WHAT CHANGED IS ONE THING: MIRROR IMAGE** (BQ) now spends one image
  per hit of a multi-hit attack. The gate is `multi_hits` ALONE, which keeps the card's promise
  true — each strike of a multi-hit ability lands on one target (the one it aims at, or, for Seeking
  Missiles' extra missiles, the body each seeks), i.e. single-target, while an area
  attack, a random scatter, a chosen pair and a chosen three are not and still spend nothing. **IT CHANGES NOTHING
  IN PLAY TODAY**: no enemy in enemies.json carries `multi_hits` or `random_hits` (asserted, not
  assumed) and heroes do not attack the Mage. It is the rule made TRUE ahead of its use.
· **THE OTHER THREE CHARGE BANKS ALREADY COUNTED HITS** — Interpose's `shield_charges` (the block
  branch), Waiting Guard's `banked_guards` and Feint's `feint_guards` (both on the parry roll).
  All three sit inside the strike loop. Verified at their sites; no change.
· **ONE PLACE THE RULE WAS DELIBERATELY NOT APPLIED, AND IT IS A FINDING RATHER THAN AN OMISSION:
  SPRAY OF ARROWS**, gated `ab.multi_hits == 0 and ab.random_hits == 0` by Batch AZ's own design
  (`spray` is how many extra ENEMIES a single shot finds; a multi-hit already finds its target
  three times). Firing it per hit would TRIPLE a shipped talent's magnitude — a balance change the
  standing testing scope forbids measuring. The same shape applies to the Survivalist's post-loop
  on-hit package (Coated Blades, Venom Coating): moving it inside the loop would triple its output
  AND change whether a missed or blocked strike still applies it, a second unasked change riding
  along. Spray's is pinned in test_batch_br so a later batch reads the reasoning first.

## STANDING RULE — A STATUS IS APPLIED WITH ITS `src` (Batch DI)
**`_apply_status`'s sixth argument is not optional in spirit.** It has stamped `src_name` onto the
status since Batch W, and a site that omits it does not fail — it silently mis-credits everything
that reads the source. **A missing `src` is invisible by construction**: an unstamped status and
one the reader applied himself are the same value to every consumer, so the defect can only ever
be found by counting call sites, never by playing.
· **DH's HARVEST CLAUSE IS THE FIRST THING IN THE GAME WHOSE MAGNITUDE DEPENDS ON IT**, and it
  shipped one batch ahead of the plumbing. It pays 12% a status rising to 18% when the whole board
  is the party's work; against a realistic board DI measured the under-payment at **3923 → 5308,
  a 35% correction**. It was not a rounding error and it was not visible anywhere.
· **A CLAUSE WHOSE MAGNITUDE DEPENDS ON INCOMPLETE PLUMBING IS WORSE THAN ONE THAT DOES NOT
  EXIST**, because it looks like it works. When a clause starts reading a field, the same batch
  owes a count of how many writers actually write it.
· **WHERE THE TRUE SOURCE IS AMBIGUOUS, REPORT IT — DO NOT PICK.** A status applied BY a status, a
  reflected effect, an item nobody holds, an environmental stamp. **Getting the source wrong is
  worse than leaving it absent**: absent under-pays, wrong mis-credits. DI left fourteen sites
  unstamped for exactly this reason and named every one in `docs/reports/DI.md` §2.
· **AND RESOLVE THE NAME AGAINST THE PARTY, NEVER MERELY COMPARE IT TO YOUR OWN.** `_apply_status`
  stamps for ANY source, an enemy's included, so `src != self.unit_name` reads one enemy's debuff
  on another as the party's work.
· **`heroes` DOES NOT CARRY THE COMPANIONS** — see the standing rule of its own below, which DJ
  earned by closing this. Harvest's ally loop walked `heroes`, so a wound Aguila opened paid the
  base rate however it was stamped; **DI left the seven companion sites unstamped rather than let
  the sweep look complete while the wound still paid nothing**, and DJ stamped them with the loop.
· **AND MEASURE COVERAGE WITH A WALK, NOT A `grep`** — see the standing rule DJ earned from this, which
  stands in `docs/instrument-rules.md`. `check_di` §1 balances parens, skips comments, and PRINTS the live figure
  on every battery run.
· **AND A STATUS A CLERIC LAYS ON HIS OWN SIDE CARRIES HIM AS WELL (IL §1; the Hierophant's *each status the
  Cleric applies*, IJ's ruling 9).** The batches after DI left hero-side grants unstamped because nothing read their
  source — not Harvest, not the sim report's `st/b` column of statuses landed on others — and that stopped being true at FT, when Sanctity's payout began
  reading the applier at this door. **IL partitioned the hundred and four sourceless calls by whether a Cleric can be
  the source**, and passed him at every live call he can source: seventeen, every one a grant, a ward or a barrier.
  **Four a Cleric can cause stay sourceless under this block's ambiguity rule**: the Defense Potion's and the Cursed
  Visage's (the party uses items), a charmed enemy's Daze (DI §2's own row) and the Ruin primer (the engine's own
  clock). The partition and its command are IL's report, §1; `check_il` §1a holds it.

## STANDING RULE — `heroes` DOES NOT CONTAIN THE COMPANIONS; `companions` DOES (Batch DJ §1)
> **Any loop implementing the *ally* convention must read BOTH.** A loop over `heroes` alone
> silently excludes companions and **reports nothing** — it looks like a balance quirk, not a bug.

**`heroes.append` is reached at exactly ONE site**, the party spawn; a summoned beast is appended
to `companions` at the one place a companion is built. Nothing else ever adds to either array.
**The line numbers that used to stand here are deleted rather than re-numbered** — DK's own edits
moved one of them, which is DJ's number-quoting rule in `docs/instrument-rules.md` met in the wild.
· **THE THREE IDIOMS, AND THEY ARE NOT INTERCHANGEABLE.** `heroes + companions` is the union **dead
  or alive**; `_hero_side()` is the union **of the living only**; bare `heroes` is the four, and no
  `not h.is_companion` clause on it changes that — **every such filter on a `heroes` walk in `battle.gd` is
  filtering an array that cannot hold one** — and `_ally_pick_pool`'s, on `_hero_side()`, is the one that does exclude, for
  the cards whose words say *hero*. They record the author's INTENT, which is worth
  reading. They are not what does the excluding.
· **AND A PER-TURN EFFECT IS A FOURTH EXCLUSION NOBODY WRITES DOWN.** `_next_unit()` walks
  `heroes + enemies`, so a companion takes no turns — a "each ally, each turn" clause can never
  reach one however its collection is spelled.
· **PICKING THE UNION IS A DECISION ABOUT `dead`, NOT ONLY ABOUT COMPANIONS.** `docs/reports/DI.md`
  proposed DJ's fix as *"one word: `heroes` → `_hero_side()`"*. **That word would have been
  wrong.** Harvest's loop deliberately does not filter `dead` — a hero who has since fallen still
  opened the wound — and `_hero_side()` does. Measured: the suggested fix passes the companion
  check at 1.5000 and drops a fallen opener's board to **0.6664**, a fresh 33% under-payment in the
  same loop, in the same shape, introduced by the fix for the first one. **`check_dj` §4 is the
  control that catches it.**
· **THE COST OF GETTING IT WRONG IS SILENCE.** Before DJ, a companion-opened board paid **exactly
  1.0000** of a self-opened one — the bonus simply did not arrive, and no log, no test and no
  battery said so. It now pays **1.5000**, which is what a hero's wound pays.
· **DJ SWEPT ELEVEN AND RULED ON NONE; DK RULED ON ALL ELEVEN AND THEY SPLIT FOUR AND SEVEN.**
  **FOUR had their CODE corrected** and now read `_hero_side()` — Rally, Hold the Line, Sanctuary,
  Field Medic. **SEVEN had their TEXT corrected to "hero"** — Rallying Cry, War Stomp and Rallying
  Shout's RESOURCE clause (a beast has no resource bar — **its Pressure clause is a separate
  ruling and DL §1 widened it**), Devoutness and Last Hope (stamped at party spawn, before a
  beast exists), Cleansing Waters (per-turn, and a companion takes none) and Tank and Spank (the
  chip landed and paid nothing); Rallying Cry, Cleansing Waters and Tank and Spank were talent nodes the one
  tree no longer has, so their text is gone and their dormant read sites stay. **The reason is recorded beside each one whose text still stands in the source**, because
  "hero" alone is a decision the next author re-litigates. `check_dk` §1 pins both populations by
  their own read lines, so neither half can rot without saying so.

## STANDING RULE — A WIDENING IS DONE WHEN THE EFFECT ARRIVES, NOT WHEN THE COLLECTION WIDENS (Batch DK §1)
> **Widen the loop, then walk the chain to the number that moves, then measure it on a live body.**
> A widening that changes no measurement is not a smaller fix — it is **worse than the narrow
> word**, because a chip appears on the unit and it reads as working.

DK widened five candidates and **only four of them landed**. The fifth, `wd_tank_spank` (a node the one tree no longer has), applied
`empower` to a companion perfectly cleanly: the status attached, the chip rendered, the tooltip
read. **It paid exactly nothing**, and `empower` on a beast still pays nothing. A beast strikes through `_companion_hit`, which is its own
damage path and reads only a handful of the hero strike loop's multiplier terms (`empower` only
when its hunter holds the Shared Hide rune) — measured over 40 seeded blows with the chip
standing, **ratio 1.0000.** Its TEXT was corrected
instead.
· **THE THREE PLACES A WIDENING DIES, AND ONLY THE FIRST IS THE COLLECTION.** (1) the loop walks
  bare `heroes`; (2) a filter downstream removes it — this is the one CV §4 believed was the
  mechanism and it never was, since **every `is_companion` filter DK met walked `heroes` and removed
  nothing** (`_ally_pick_pool`'s, on `_hero_side()`, is one that removes); (3) **the READ SITE below simply never runs for that body.** The third is invisible to
  every source grep and to every check that asserts on a collection.
· **SO THE EVIDENCE IS A LIVE MEASUREMENT ON THE ACTUAL BODY, NOT A COLLECTION ASSERTION.**
  `check_dk` §2 summons a real bear and reads what each of the four pays it: Sanctuary heals it
  **1200 of a 10000 body**, Hold the Line leaves it at **20 Break from a 40-BD blow** against an
  unheld 40 and holds it at 1 HP through a lethal one, Rally turns a 1000 heal into **1300**, and
  the Field Medic's pool holds it once it is poisoned.
· **AND THE CONTROL IS NOT OPTIONAL, BECAUSE THE BUG WAS INVISIBLE.** Four effects paid four units
  instead of five for the life of the project and no log, no suite and no battery ever said so — so
  a check that passes on the fixed tree proves nothing. `check_dk` §2 empties `companions` for the
  length of one arm, which is exactly the pre-DK collection, and asserts the beast is untouched:
  **Sanctuary heals it 0, Hold the Line leaves it the full 40.**
· **PIN THE REASON YOU DID *NOT* WIDEN, AS A MEASUREMENT.** `check_dk` §4 re-measures Tank and
  Spank's 1.0000 on every battery run. A ruling of the form "we left this narrow BECAUSE widening
  would pay nothing" is a claim about a code path, and a claim about a code path rots — pinned this
  way, the day `_companion_hit` reads `empower` without the Shared Hide rune, the gate says the ruling is stale
  instead of staying quietly true.
· **A RECEIVE-SITE TAKES `_hero_side()`; A SITE ASKING WHO *DID* SOMETHING TAKES `heroes +
  companions`.** All four of DK's widenings ask who RECEIVES an effect, and a corpse receives
  nothing — so all four take the living, by the authored name rather than by a fifth hand-rolled
  copy of the predicate. **Harvest is the counter-case and must not be dragged along**: it asks who
  *opened* a wound, and a hero who has since fallen still opened it, so it spells its union out.
  Both are `heroes + companions`; only one filters `dead`.

