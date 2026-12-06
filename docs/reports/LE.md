# Batch LE — An Audit of Every Ability and Every Rune

**THE RECORD, SAID HERE FIRST**: the task came relayed from the design session, carrying the designer's ask verbatim —
*"id like an audit of all the runes and abilties"* — and the instruction to choose the scope and say what was chosen. **The
scope taken: CORRECTNESS AND TEXT, NOT BALANCE.** For every ability `Classes.ability_corpus()` returns (233 at `a3b8b9b`) and
every live rune in `data/runes.json` (106 of 174 entries; the other 68 carry `retired`), five questions: does the text say what
the code does; is every figure the text states read through a token or held by a pin, or typed in a second time; does the text
meet `docs/text-standard.html`; can a player reach the card or rune at all; and do `docs/master.html`'s catalogue, the recast
refusal and the sim bot agree with the code. **Balance is parked** by the designer's word at KR (*"dont worry about balancing,
we need to get all the core systems in before we do any balancing"*), so no figure here is called too high or too low, and the
few balance observations the reading turned up are listed as PARKED. **LE declares Lane C, record**: it changes no game code,
no gate, no rule file and not `docs/state.md` (§5 says why), and lands this report alone.

## IN PLAIN WORDS — WHAT THE AUDIT FOUND

Every ability (233) and every rune a player can get (106) was read, and each card's words were checked against what the game's
code actually does when the card is played. Nothing was judged too strong or too weak.

**Most of it is right.** Every card and rune can be reached in a run; no card beats another in its own pool on every count at
once (cost, cooldown, speed and effect);
and of the figures typed into card text, every one the readers could trace matches the code except the handful below. What is
wrong falls into four serious problems, one systemic gap, and a long tail of wording.

**The four serious problems (HIGH — the card tells the player something false that changes a choice):**

1. **Wheeling Cut hits nothing.** The card says every enemy takes 20% of Attack and 12 Break. In the game it deals no damage
   and no Break at all; it only lays its guard or edge buff on the Warrior and switches his stance. It has been this way since
   Batch DR, and the gate that tests the card checks only the buff.
2. **On five cards a Perfect throws away bonuses a Good keeps** — Fireball, Frostbolt, Razor Ice, Explosive Shot and Arcane
   Bolt. A Perfect replaces the hit's damage after the critical hit, the Resonance bonus and a few party buffs have already
   been applied, so it erases them. A Perfect critical Fireball pays less than a Good critical one, and once an Arcanist holds
   about eight Resonance a Perfect Arcane Bolt pays less than a Good one.
3. **Six cards pay more on a Perfect than they say** — Pyre Wake, Winter's Toll, Dawnbreak, Requiem, Reprisal and Arcane
   Bolt. Each states its Perfect figure, and the game then also applies the general Perfect bonus (×1.15) on top of it: a
   stated 12% of Attack pays 13.8%, and Dawnbreak's stated heal of 55 heals about 63.
4. **The Occultist's engine says every debuff it lays marks the enemy with Ruin.** Four of the Occultist's own debuff cards —
   Mass Hysteria, Umbral Sigil, Penance and Breaking Darkness — lay no Ruin at all.

**The systemic gap (MEDIUM):** nine draft cards only work for a hero holding one particular engine, but the draft offers them
to the class's hero whichever engine he holds — Formless and Discipline (Swordmaster), Rite of Return (Holy), Vow of Suffering
and Reliquary (Devout), Covenant of Ash and Anointing (Occultist), Fault Line and Dug In (Sharpshooter). Taken without the
engine, each pays nothing (Formless keeps one small use, §3a). The fix is one row per card in a table that already exists for
exactly this.

**Also found:** the sim bot never casts seventeen of the cards (so the sims never test them); a handful of cards and engine
texts leave out a number or condition a player needs (Tripwire's 75%, Stalking Horse's 40% chance, Burning Ground's damage, the
Sharpshooter's press sequence); `docs/master.html` gives Smite's damage as 22 (an old flat number) where the game pays 44% of
Attack; and about ninety smaller wording findings (a reason written onto a card, a percentage with no owner, a duration not
given).

**What needs you** is under NEEDS A RULING: for each of the four serious problems, whether the card or the code is the one that
is wrong. LE's recommendation is given first each time, and none of them is a balance call — each asks which of two things the
designer meant.

## §1 — HOW IT WAS READ

- **The populations, enumerated once and kept**: the 233 abilities from `Classes.ability_corpus()` (Warrior 53, Mage 65,
  Cleric 55, Hunter 60) and the 106 live runes from `data/runes.json` (77 class runes, 5 crest runes, 24 engine runes —
  `Classes.SPEC_INFO`'s `passive_desc` texts, the rune's own `desc` being one line). Each entry was dumped with its fields, its
  resolved text, its containers, its `ENGINE_READ` row, its `RECAST_GATED` membership and its typed figures (227 typed figures in
  ability text: 146 held by `check_ij`/`check_it` pins, 81 held by nothing).
- **Seven readers, each with one population and one brief**, read every entry against its handler in `scripts/battle.gd`,
  `scripts/unit.gd` and `scripts/classes.gd` and wrote one finding row per defect, quoting the code. The usage limit stopped all
  seven once; each was resumed and finished. **Coverage: 53 of 53, 65 of 65, 55 of 55 and 60 of 60 abilities; of the 106 runes,
  82 by the rune reader, 12 (the Warrior and Mage engine texts) by its helper and 12 (the Cleric and Hunter engine texts) by
  their own reader — nothing is left NOT READ.**
- **Every HIGH and MEDIUM below was tested at source by the main session** before it was written here: the quoted code was found
  in the file and function named, and the reader's reading of it was re-done. Three reader claims did not survive that test
  (§6). One HIGH the Hunter reader missed (Explosive Shot) was found by the main session, and a fresh reader of this report found
  two of the three failed claims and a sixth H3 card (§7).
- **Known or new**: every finding was grepped against `docs/state.md` and `DoD-archive/state-archive.md`; a defect already
  recorded is marked KNOWN with the heading it stands under, and is not counted as LE's.
- **What LE did not do**: no fix, no gate, no sim, no drive of a card in a live fight. Each finding is a reading of the code,
  not a measurement, and the fix for each is owed to the batch that takes it (NEEDS A RULING, and the closing block).

## §2 — HIGH: THE TEXT TELLS THE PLAYER SOMETHING FALSE

**H1 — Wheeling Cut deals no damage and no Break (NEW).** The card (`scripts/classes.gd`, `draft_ability`, on the Swordmaster's
shelf) reads *"EVERY enemy takes 20% of Attack and 12 Break"* and carries `"aoe": true, "anim": "attack03", "special":
"wheeling_cut"`. `battle._resolve` sends every card with a `special` to its handler and never to the strike loop — `if
ab.special != "":` / `await _resolve_special(attacker, ab, target, grade, dmg_mult)` / `elif ab.heal > 0:` — and the
`"wheeling_cut":` arm only calls `_apply_status(attacker, "wheeling_guard", ...)` or `_apply_status(attacker, "wheeling_edge",
...)`. Its own comment, *"the strike pipeline has already hit every enemy by the time this runs"*, is false. Written at Batch DR
(`843e928`); `check_dr` drives the grant and the flip, never the blow, so nothing has asked since. **The recast refusal
rests on the same false premise**: the comment above `RECAST_GATED` keeps the card out because *"Wheeling Cut deals real AoE
damage and Break, so a recast is never wasted"*, and `docs/state.md` repeats it.

**H2 — A Perfect that overwrites the hit after its multipliers (NEW; five cards).** In `battle._resolve`'s strike loop,
`raw *= crit_mult`, the critical-mass talent's `raw *= 1.0 + 0.20 * attacker.critical_mass_ranks`, `raw *=
_resonance_dmg_mult(attacker)`, Arcane Surge's `raw *= 1.2` (`if attacker.has_status("surge"):`), Divine Wrath's and Blessing
of Zeal's `raw *= 1.15` (`"wrath"`, `"zeal"`), the Devout's Faith bonus (`raw *= 1.0 + 0.01 * FAITH_DAMAGE_PCT ...`) and the
volatility talent all stand ABOVE these assignments:
- Fireball, Frostbolt, Razor Ice: `raw = 0.25 * attacker.attack * randf_range(0.9, 1.1)`;
- Explosive Shot: `raw = 0.12 * attacker.attack * randf_range(0.9, 1.1)`;
- Arcane Bolt: `raw = ARCANE_BOLT_PERFECT_PCT * attacker.attack * randf_range(0.9, 1.1) * dmg_mult`, then `raw *=
  float(maxi(attacker.second_resource, 0))`.

A Perfect therefore loses each of those, while the buffs read further down the loop — Warcry's, Battle Shout's, Reckless
Abandon's among them — still land on it. A Good critical Fireball pays 20% × 1.5 = 30% of Attack; a Perfect critical one, 25%. Arcane Bolt's comment says the opposite of
the code (*"the compounding Resonance multiplier a dozen lines below still lands on it"* — it stands above): the Mage reader's
worked example at 12 stacks has a Good paying about 391% of Attack and a Perfect about 276%, and the crossing is near eight
stacks. Every Mage can draft Fireball and Frostbolt (one class shelf), so this reaches every Mage. `docs/state.md`'s *FOUND AT
GS* records only that these Perfects became reachable.

**H3 — A stated Perfect figure paid ×1.15 again (NEW; six cards).** `_resolve` hands `dmg_mult` to the handler
(`_resolve_special(attacker, ab, target, grade, dmg_mult)`, `Ability.GRADE_DMG_MULT` perfect 1.15), and these handlers multiply
their already-Perfect figure by it — and Arcane Bolt's Perfect line in the strike loop does the same (`raw =
ARCANE_BOLT_PERFECT_PCT * attacker.attack * randf_range(0.9, 1.1) * dmg_mult`, against its text's *"{atk:20} per stack"*):

| Card | Perfect text | The code | Paid |
|---|---|---|---|
| Pyre Wake | *"Each fire {atk:12}"* | `var pw_raw := 0.01 * pw_pct * attacker.attack * mult ...` | 13.8% of Attack |
| Winter's Toll | *"{atk:12} per turn held"* | `var wt_raw := 0.01 * wt_step * maxi(held.hold_turns, 1) * attacker.attack * mult` | 13.8% a turn |
| Dawnbreak | *"Heals 55"* | `var base := int((55 if is_perfect else 40) * mult * _healing_done_mult(attacker))` | about 63 |
| Requiem | *"{atk:10} per stack"* | `var rq_raw := rq_per * rq_stacks * attacker.attack * mult` | 11.5% a stack |
| Reprisal | *"75% of the healing"* | `var rp_raw := rp_healed * rp_share * mult * randf_range(0.9, 1.1)` | about 86% |
| Arcane Bolt | *"{atk:20} per stack"* | `raw = ARCANE_BOLT_PERFECT_PCT * attacker.attack * randf_range(0.9, 1.1) * dmg_mult` | 23% a stack |

Hunt's Perfect text already folds the multiplier into its token (`GRADE_DMG_MULT.perfect`), which is the convention CLAUDE.md's
*A FIGURE THE CODE HOLDS IS READ, NEVER RETYPED* names; these six do not. **Every instrument that holds them compares the text
with the figure before the multiplier**: Pyre Wake, Winter's Toll, Requiem and Reprisal read their constant through a token
(`{=Battle.REQUIEM_PERFECT_PER_STACK*100}` and its kin), Dawnbreak's typed *"Heals 55"* is pinned to the 55 in its handler, and
Arcane Bolt's typed 20 matches `ARCANE_BOLT_PERFECT_PCT` — so each is green while the payout is not the figure (FOUND AT LE).

**H4 — The Occultist's engine text: "every debuff the Occultist applies marks the target with 2 Ruin" (NEW).** Ruin is laid
by the strike loop's hook (`if attacker.has_engine("old_gods") and not strike_target.is_hero and
BattleUnit.DEBUFF_IDS.has(ab.applies_status["id"])`) and by a few named handlers. Four of the Occultist's own debuff cards
take the special path and lay their status with no mark: `"hysteria":` → `_apply_status(e, "hysteria", -1, 0, 0, attacker)`;
`"umbral_sigil":` → `_apply_status(target, "umbral_sigil", 4, 0, 0, attacker)`; `"penance":` → `_apply_status(target,
"penance", pn_turns, ...)`; `"breaking_darkness":` → `_apply_status(target, "breaking_darkness", an_turns, ...)`. All four ids
are in `unit.gd`'s `DEBUFF_IDS`, and all four cards are on the Occultist's own shelf or award pool. No arm calls `_gain_ruin`.

## §3 — MEDIUM

### §3a — Cards offered to heroes they pay nothing (NEW; the systemic gap)

`Classes.ENGINE_READ` keeps an engine-dependent card off the offers of a hero who does not hold the engine; a card missing its
row is offered to the class's hero whichever engine he holds. Nine are missing, each tested at its read site:

| Card | Shelf | Every effect reads | Without the engine |
|---|---|---|---|
| Formless | Swordmaster | `if attacker.has_engine("seasoned"):` / `if strike_target.has_engine("seasoned"):` | neither upside nor recoil; its one use left is `_stance_satisfies`' `if u.has_status("formless"): return true`, which opens Battle Poise and Counter Time |
| Discipline | Swordmaster | `_discipline_bonus`'s two paying callers sit inside the same two gates (a third only stamps the chip) | pays nothing |
| Rite of Return | Holy | `_on_rite_return`: `var cleric := _mercy_holder()` / `if cleric == null or cleric.dead:` | never saves anyone |
| Vow of Suffering | Devout | `_on_vow_share`: `var devout := _living_devout()` / `if devout == null or devout == ally: return 0` | shares nothing |
| Reliquary | Devout | `if rq_h.dead or rq_h.is_companion or rq_h.faith_peak <= 0: continue`; no Devout, no peak | pays nothing |
| Covenant of Ash, Anointing | Occultist | `_gain_ruin`: `var occ := _living_occultist()` / `if occ == null ...: return` | lays no Ruin |
| Fault Line, Dug In | Sharpshooter | `second_resource_name == "Focus"`, installed only `if engines.has("lethal_aim")` | pays nothing |

The party holds one hero per class, so a living Devout, Occultist or Mercy holder elsewhere in the party cannot rescue a card
held by a second Cleric; GP's RULINGS OWED item 3 (*the engine gate is the holder's and the code's producers are party-level*)
is the case where that stops being true, and it does not change today's answer.

### §3b — Card text that misstates or omits a mechanic (NEW)

| Card | The text | The code |
|---|---|---|
| Bestial Wrath | an arm for Ursus, Canis and Aguila; *"Requires a living companion"* | `_ability_usable` asks only that a beast is out; the arm has no `"aper"` case and `_bestial_dmg_mult` none either — with only Aper standing it casts and pays nothing |
| Bestial Wrath | Ursus *"taunts 3 random enemies"* inside a 3-turn window | `_apply_status(bw_e, "mocked", 2, 100 + bw_idx, ...)` against `var bw_turns := 3` — the taunt lasts two of the three turns |
| Called Volley, Calibrating Shot, Trophy Shot, Drumfire | a Focus rider each | only a Lethal Aim holder carries the Focus meter: Calibrating Shot's and Drumfire's gains meet `_gain_focus`'s `if u.second_resource_name != "Focus":` / `return`, and Called Volley's and Trophy Shot's *"Focus … survive(s) untouched"* guard a meter a hero without Lethal Aim never holds; the card's main effect stands and the rider is dead |
| Overcharge, Inner Arcane (and Kindled Mind's bank) | Resonance gained | `_gain_resonance`: `if caster.has_status("threshold_lock"): return` — the only read of the lock; `_ability_usable` asks only `if ab.special == "overcharge" and not u.overcharge_ready():`, so a once-a-battle Overcharge cast under Threshold is spent for nothing |
| Rimebinding | *"Copy the prison … Four stacks put it in the ice too"* | `_hold_limit` starts at one (`var hl := 1`), so the copy's freeze passes the limit and `_hold_freeze` releases the oldest prison — the one copied |
| Glacial Prison | *"the target is Frozen OUTRIGHT … and joins the Glacial Hold"* | without a living Cryomancer `_freeze_holds` is false (`return _living_hero_passive("permafrost") != null and not target.is_hero`), so `_freeze_turns` returns `ORDINARY_FREEZE_TURNS` (1): the target is frozen for one turn and joins no hold. The card is not offered only to the Cryomancer |
| Cryoclasm | *"The lockdown relocates without being spent"* | the source is released first (`_holds.erase(cc_from)`), then `_hold_freeze(target, ...)` meets the unbroken-boss refusal in `_apply_status`; aimed at an unbroken boss, the prison is lost |
| Greater Heal | Perfect *"Also recovers {mhp:5}"*, on a heal aimed at an ally | `var hh_self := maxi(int(round(attacker.max_hp * 0.05)), 1)` / `attacker.heal_amount(hh_self)` — the caster, not the ally |
| Tripwire | *"retaliate against EVERY attacking melee enemy"* | `maxi(int(total_dealt * 0.75), 1)` — 75% of what the attacker dealt, never stated (inline literal) |
| Stalking Horse | *"enemies are drawn to swing at YOU"* | a 40% chance at the enemy's aim (`const STALKING_PULL := 40`; `if randf() < 0.01 * maxi(sh_h.status_power("stalking_horse"), 0):`), never stated |
| Battle Shout, Reckless Abandon, Blood Price, Divine Wrath | a damage buff on the heroes | read only in the strike loop (`raw *= 1.0 + attacker.status_power("warcry") / 100.0` and its kin); a card with a `special` never enters it. Warcry, Exhortation, Blessing of Zeal and Hunter's Mark are the KNOWN instances (FOUND AT GL); these four are the same shape, not named there |

### §3c — A cooldown the card does not show (NEW)

**Mass Hysteria** shows cooldown 4 (`pending_talent_ability`: `"cooldown": 4`). `unit.start_cooldown` writes `ab.cooldown + 1`,
and `_resolve` then overwrites it: `attacker.cooldowns[ab.display_name] = 4  # 3 + the same-turn tick`. The card comes back
after three turns and says four.

### §3d — The recast refusal (NEW)

- **Bring It Down** is outside `RECAST_GATED` and writes `_apply_status(bid_h, "bring_it_down", bid_turns, bid_pct)` then
  `bid_h.update_status("bring_it_down", ..., bid_pct)`; `update_status` assigns power (`if power >= 0:` / `s.power = power`), so
  a recast on a shallower bond LOWERS the buff every hero holds — the CP §0 shape, unclamped.
- **Choking Smoke** is a member, and `_recast_writes` proposes only the Blind (`"choking_smoke": return [{"id": "blind", ...}]`)
  while the handler also lays Burn on every enemy, which ADDS its turns: a recast that would add Burn reads as no improvement and
  is refused.

### §3e — The sim bot never casts seventeen cards

`_bot_drafted_pick` skips every card `Classes.draft_ability` does not define (`if Classes.draft_ability(ab.display_name) ==
null and ab.special != "tripwire":` / `continue`), and no bot function names these by name or by special: **Retaliation,
Rallying Shout; Mana Shield, Fireball, Frostbolt, Stabilize, Arcane Surge, Reality Fracture, Arcane Explosion; Dawnbreak,
Sanctuary, Umbral Sigil, Divine Wrath, Shadowrend; Quick Draw, Pinning Shot, Explosive Shot.** (Ashes of Al'ar, which the Mage
reader listed, is cast: `_autoplay_pick_kit` opens `var ashes := _find_ability(u, "Ashes of Al'ar")`.) The mechanism is KNOWN (FOUND AT GS, *the sim bot
cannot cast most of the 29 outside their own rotations*), and Mana Shield and the four drafted basics (Fireball, Frostbolt,
Arcane Explosion, Shadowrend) are named there; **the other twelve are named nowhere**. No sim figure describes a fight in which
any of the seventeen is played, and five of the HIGH cards are among them — Fireball, Frostbolt and Explosive Shot of H2,
Dawnbreak of H3 and Umbral Sigil of H4.

### §3f — Engine and rune texts (NEW unless marked)

| Rune | The text | The code |
|---|---|---|
| Rune of the Cryomancer | *"Nothing else thaws it"* | Cryoclasm releases a hold (`_holds.erase(cc_from)`), and the Glass Prison rune does when the held body takes damage (`_on_glass_shatter` → `_hold_release(...)`) |
| Rune of the Vanguard (Momentum) | *"… 4% quicker, up to 8."* | the 8 is exchanges (`const MOMENTUM_MAX_STEPS := 8`), so the cap is 32%; with no noun it reads as 8% |
| Burning Ground | *"Consecration also deals holy damage to every enemy each turn it lasts."* | `_burning_ground_tick`: `var bg_base := u.max_hp * u.rune_burning_ground` (payload 0.05) — 5% of the Cleric's maximum health, never stated |
| Rune of the Occultist | *"Each stack: +2% damage taken"* | read only in the hero strike loop; `_companion_hit` and the tick damage read no Ruin |
| Rune of the Occultist | marks, amplification, leech and detonation stated unconditionally | each needs a living Occultist (`_gain_ruin`: `if occ == null ...: return`; `_detonate_ruin`: `if occ == null or target.dead: return`); with the Occultist down the stacks stand and do nothing |
| Rune of the Devout | *"The Devout recovers 3%,"* | 3% of the Devout's maximum Mana (`devout.max_resource * FAITH_RELEASE_MANA`); the `{res:...}` token resolves with no context and prints a bare *3%*, naming neither owner nor resource |
| Rune of the Devout | *"PAID ON THE HIGHEST COUNT HELD THIS BATTLE"* | both read sites pay only while the Devout lives (`var fd_dv := _living_devout()` / `if fd_dv != null:`; the mitigation the same) |
| Rune of the Sharpshooter | crits, Focus, pity | never says that holding Lethal Aim turns the basic attack into a press sequence (`_is_sharpshooter_basic` reads `u.has_engine("lethal_aim")`; up to four presses, `SS_SEQ_FOCUS_PER_PRESS` 8 a landed press) |
| Rune of the Beastmaster | *"the boon itself grows 20% a stack … PAST 8 … feed the boon instead"* | `_bond_mult`: `return _bond_curve(hunter, l + _bond_converted(hunter, kind, l)) * reach` — a stack past 8 counts twice, so the boon grows 40% a stack there; Ursus's converted stacks fall back to the strike once the boon saturates (`_bond_fallback`), and the mitigation caps at 75% (`BOND_MITIGATION_MAX`); none is told |

### §3g — `docs/master.html` (NEW)

**§5.2 says *"Smite — 22 holy"*, an old flat figure; `classes.gd`'s Cleric kit has `"damage": 44`, which is 44% of Attack.**
Stale since Batch 12's conversion to percent of Attack (`7d13943`), and green through every battery since.

### §3h — MEDIUMs already on record (KNOWN; not counted as LE's)

Shatterpoint needs a drafted Overpower (FOUND AT GS); Covering Guard lends a non-Warden 0% (FOUND AT GP); Battle Poise and
Counter Time dead without a stance swap (FOUND AT GP); Warcry, Hunter's Mark, Exhortation and Blessing of Zeal pay on strikes only
(FOUND AT GL); Quick Shot's Perfect reachable only by the Sharpshooter (FOUND AT GL); Shrapnel Charge, Hamstring, Pinning Shot's
Daze, Called Shot and Venom Coating carry riders only an engine lays (FOUND AT GL, HF); Hold Breath's Focus (FOUND AT GM); Kill
Command's *"The Pack"* (FOUND AT GL, JZ); Summon Companion and Call the Wilds on Aper, and Twin Hunt and Primal Surge's Aper blows
(FOUND AT HF, JZ); Divine Shield's recast under Bare Altar (FOUND AT GL); Shadowrend never cast (FOUND AT GS); Open Line owes an
`ENGINE_READ` row (FOUND AT HV); the Rune of the Cryomancer names Ice Lance, Shatter and Blizzard, which no longer travel with it
(FOUND AT GS).

## §4 — LOW: STANDARD BREACHES THAT MISLEAD NOBODY

Grouped; each reader's row names the card, the clause and the code, and the group's next text pass owes them.

- **A reason written onto a card (`docs/text-standard.html` §2)**: Charge, Cleave, Warcry, Blood Price; fourteen Mage cards
  (Phoenix Rebirth, Mana Well, Blink, Mana Shield, Shatter, Arcane Bolt, Threshold, Inner Arcane, Overcharge, Death Ray,
  Pyroblast, Deep Winter, Hoarfrost Armor, Dispel); Shared Grief, Breaking Darkness, Ordination, Suffering; Field
  Dressing, Powershot, Aimed Shot, Aimed Volley, Drumfire, Choking Smoke, Hunter's Mark, Stalking Horse, Downwind, Shrapnel
  Charge. KNOWN: Blood Offering, Chastise, Magic Missiles (GQ), Pommel Strike (GS).
- **A percentage whose owner is not named (§4.2)**: the Perfect lines of Heal, Divine Plea, Fortified Spirit and Dark Pact;
  Renewal's Perfect; Ghostpack; Summon Canis; the core runes of the Berserker, Warden, Swordmaster, Pyromancer, Invoker, Holy
  Cleric and Beastmaster. Pronouns in 102 ability texts and 30 rune texts are KNOWN (`docs/text-audit.html` bucket 3) and were not
  re-counted.
- **A duration, a condition or a limit not given**: Precision Strike and Feint (Break damage); Eye of the Storm (cut 4 turns,
  taunt 3); Battle Trance's stunned turn; Retaliation; Read the Tell; Hack and Slash; Feint's charges; Formless under Naked
  Blade; Discipline's reset on a second cast; Wildfire; Winter's Toll over several holds; Null Field's *"half again"* and its 95%
  cap; Frostbolt's *"A boss shrugs it after one turn"* (an unbroken boss never freezes; the shrug is a Broken boss's); Frostbind's
  second cast; Unmaking's example; Mirror Image per hit; Blink and Phoenix Rebirth castable for nothing; Sacred Resolve; Vespers'
  threshold; Umbral Sigil's echo; Reliquary's *"every ally"* (heroes only); Renewal; Reprisal's target; Summon Aguila; Explosive
  Shot's Poison; Stalking Horse's afflictions; Spirit Bond's *"Both"*; Hunter's Instinct; Snare Trap's one snare; Arcane Arrows'
  second cast; Preparation; Deadfall's *"FOUR times in all"*; Twin Hunt's and Hunt's figures; Abundance's two turns; Ember Leap
  landing back on its source; Long Poison and the Second Barb; Shared Hide reading Hexed; Naked Blade and Mirror Guard under Open
  Line's Formless; Detonating Ward and Seeking Missiles naming no card; Profligate's *"a Killing Frost"* (every Mana card with a
  special); Bracing Line's *"damage"* (strikes only); the Warden's climb (a miss, a counter or a Broken blow does not climb); the
  Warden's and Swordmaster's defensive bar (the glossary has it); the Arcanist's *"NO MAXIMUM"* (99, as its chip and the glossary
  say); the Devout's *"the ally's maximum health"* (the releasing hero's own); the Holy Cleric's Empower; the Sanctity texts' dedupe
  and their step count printed as turns; the Covenant's bond on the Cleric's fall; Judgment's heal needing the Cleric standing;
  the Survivalist's text naming its holder two ways; the Occultist's *"only an enemy's cleanse"* (Requiem and Transference take
  stacks too). KNOWN: Downwind's and Shrapnel Charge's *"engine"* (FOUND AT HL).
- **A keyword collision**: Rampage's *"each building 10 bloodloss"* — the keyword is Bleed (§4.4).
- **A figure written as a word that retypes a constant**: twelve Mage cards (*"two turns"*, *"FOUR"*, *"THREE"*, *"DOUBLED"*,
  *"plus one"*); the Occultist's *"every tenth stack"* (`RUIN_THRESHOLD`) and the Covenant's *"split evenly"*
  (`Classes.COVENANT_SHARE`). Deadfall's count reads `CHARGES + 1`.
- **A literal digit in parentheses (CL §1)**: Arcane Explosion's *"(2 on a critical strike)"*; the code's `2 +` is an inline
  literal with no constant.
- **The line ceiling**: Stabilize's draft line is 47 characters against 44; `check_cl_width` reports and does not fail (KNOWN).
- **A stale comment beside a handler**: Emberkeep, Deep Winter, Overcharge, and Umbral Sigil's *"VAULTED"*.
- **`docs/master.html`**: it says four drafted cards are *"described nowhere"* — it is five, Rallying Shout too (mentioned only
  in §7's hero/ally note); four boss-pool cards (Dawnbreak, Retaliation, Sanctuary, Umbral Sigil) are named in §6a's pool table
  and described in no §6.1–6.4 section; the basics' *"dmg"* figures are percent of Attack with no label.

## §5 — WHAT LE DID NOT TOUCH, AND WHY THE STATE IS NOT WRITTEN

- **No game file, gate, rule file or document other than this report moved.** The brief asked for the audit and its report;
  every fix is owed to a later batch, and LE writes none of them into the code.
- **`docs/state.md` is not written.** Writing it would make LE a full batch with a routing file (`check_iu` §8 reads the state's
  *Last batch* line and the routing file it names) and a close-read of the whole state, for a batch that moved nothing the state
  describes. **The state still reads `Last batch: LD`**, and LD's *the room comes first at LE* passes to the next batch that
  writes the state. **The findings are routed by this report**: FOUND AT LE below is the list a later batch carries into the
  state when it takes them.
- **The two ceiling readings, at LE's close**: `CLAUDE.md` 541,934 B, 51,986 B under its 580 KiB; `docs/state.md` 529,636 B,
  2,844 B (2.78 KiB) under its 520 KiB. Neither moved.

## §6 — WHAT CAME BACK CLEAN

- **Reach**: every one of the 233 abilities is in a kit, a shelf, an award pool or a talent grant a run can deal; the 41
  engine-gated cards are offered only on their own shelf to their engine's holder. Every live rune has a door: the drop, the
  Peddler, the elite cache, an event verb, the class selection (engine runes) or the crest's bag.
- **Dominance**: no card is strictly better than another in its own pool on cost, cooldown, delay and effect together.
- **Figures**: of the 81 typed figures no pin holds, every one the readers traced MATCHES the code (each reader lists them,
  with the constant a token could read where one exists); every rune figure the brief asked after matches (Deepening Hex's
  eighth, Standing Mark's 60%, Heavy Bolts' 80, Long Leash's 11, Deep Absorb's 3), each derived from a constant plus the rune's
  own payload. The engine texts' Volley, Ambusher and Field Kit came back with no finding.
- **Three reader claims did not survive the source test**: Intercession's Perfect is not advertised — its `perfect_text` is
  empty, and only a dead `(1 if is_perfect else 0)` branch stands in its handler, a code note rather than a player-facing defect;
  Glacial Prison is not dead without the Cryomancer — it freezes for one turn (§3b); and the bot does cast Ashes of Al'ar (§3e).

## §7 — VERIFICATION (LANE C's FLOOR)

- **The push check**: class-merge's remote was `a3b8b9b` at the open, equal to local HEAD, the tree clean but for the untracked
  `save-backups/`.
- **The routing of record**: not run — LE writes no state (§5); FOUND AT LE stands in its place, and the next batch that writes
  the state routes it. Named here as a departure from the floor, not a pass.
- **The close-read**: run as the KNOWN/NEW grep of every finding against `docs/state.md` and the archive (§1), not as a rewrite.
- **The documents replayed from HEAD**: the eight gates that list or read `docs/reports/` — `check_jt`, `check_jr`,
  `check_jc`, `check_is`, `check_jo`, `check_jp`, `check_iu`, `check_hx` — run on a copy of HEAD's tree with this report in it,
  against a prediction written before the launch: once on the draft and once, as the run of record, on this text. Both held
  the prediction gate for gate, with no parse error: `check_jt` 4 checks, `check_jr` 87, `check_jc` 70, `check_is` 96,
  `check_jo` 54, `check_jp` 33, `check_iu` 185 (its routing step reading `LD-routing.md`), `check_hx` 42, every one with 0
  failures. `check_jr` holds every citation spelling at its ceiling; this report adds none.
- **The new text's reader**: a fresh reader tested the draft against the code before the run of record: 121 claims read, 104
  held. The 17 that did not were each tested again at source and mended. Two were HIGH: §3a had Glacial Prison paying
  nothing without the Cryomancer (it freezes for one turn, §3b), and §3e had the bot never casting Ashes of Al'ar (it does).
  Among the MEDIUMs, Arcane Bolt joined H3 as its sixth card, and H2 now names the exact multipliers a Perfect loses.
- **The two ceiling readings**: §5.
- **The landing**: this report alone, staged by name.
- **The player's files** were hashed at the open and at the close, by md5 only and never opened: 90 files, both readings
  equal, and the user folders 624 at both.
- **No recon, no new game gate and no count**: no line a fight runs through moved.

## FOUND AT LE

Every finding in §2, §3 and §4 marked NEW is found at LE and not fixed. The ones a later batch should carry into the state
first, in order:

1. **Wheeling Cut deals nothing** (H1), and `check_dr` drives its buff and never its blow.
2. **Five Perfects overwrite their multipliers** (H2) — Fireball, Frostbolt, Razor Ice, Explosive Shot, Arcane Bolt; Arcane
   Bolt's comment says the reverse of the code.
3. **Six Perfect figures paid ×1.15 again** (H3) — and **a token or a pin that holds a text to the figure before the multiplier
   cannot see a payout multiplied after it**: every one of the six is green.
4. **The Occultist's every-debuff rule misses four of its own cards** (H4).
5. **Nine cards owe `ENGINE_READ` rows** (§3a), beside HV's Open Line.
6. **Mass Hysteria's cooldown** (§3c); **Bring It Down's and Choking Smoke's recasts** (§3d).
7. **The twelve cards the bot never casts that GS's record does not name** (§3e).
8. **The engine and rune texts of §3f**, and **`docs/master.html`'s Smite** (§3g).
9. **The LOW groups of §4**, for the next text pass.
10. **A KNOWN item gone stale in part**: the state's FOUND AT GS bullet *four engine rule texts name cards that no longer travel
    with them* still counts Seasoned Fighter's *"Guard Change swaps"*, and Guard Change travels with the Stances again —
    `PROTECTED_CORES`' `"swordmaster": {"slots": 1, "enablers": ["Guard Change"]` (HL §1). The bullet's own second half already
    counts Mercy's moved at IJ §2, so two of its four stand: Glacial Hold's and Conviction's.

## NEEDS A RULING — WHICH SIDE IS WRONG, FOUR TIMES; NO FIGURE IS PROPOSED

None of these is a balance question: each asks whether the card's text or the code is the one the designer meant. LE fixes none
of them; the recommendation is first, and the batch that takes the fix builds it unless the designer says otherwise.

1. **Wheeling Cut (H1).** **(a) Recommended**: make it strike every enemy for the 20% and 12 Break its card states, then lay
   its guard or edge — the card the designer wrote at DR. (b) Rewrite it as a pure buff with no blow; it would then take the
   buff's delay cap and owe a `RECAST_GATED` row. *Cost of reversing either*: one handler and one gate arm.
2. **The Perfect overwrite (H2).** **(a) Recommended**: move each Perfect's base above the multipliers, so a Perfect keeps the
   crit, the Resonance curve and the other multipliers H2 names, as a Good does — Arcane Bolt's own comment says that was the
   intent.
   (b) Keep the code and say on each Perfect that it ignores them. (a) moves what a Perfect pays; neither picks a figure.
3. **The ×1.15 (H3).** **(a) Recommended**: make the six texts state what is paid, by folding `GRADE_DMG_MULT.perfect` into
   each token as Hunt's does — no payout moves. (b) Divide the multiplier out in the six so the stated figure is paid — each
   Perfect pays about 13% less.
4. **The Occultist's rule (H4).** **(a) Recommended**: make the four cards mark Ruin as the engine text says — the text is the
   engine's rule, and the miss is the special path, the same shape as H1. (b) Narrow the text to the debuffs a strike lays and
   the cards that mark. Rune and engine text is the designer's to write, so (b) is a rewrite for the designer, not for a batch.

**Owed without a ruling** (a correctness fix with one answer, taken by the batch that touches it): the nine `ENGINE_READ` rows
(§3a); Bring It Down's clamp and Choking Smoke's Burn in `_recast_writes` (§3d); Glacial Prison's *"joins the Glacial Hold"*
without the Cryomancer, and Rimebinding's text;
Greater Heal's owner; Smite's 44 and the *five* in `docs/master.html`. **Mass Hysteria's cooldown** has a correctness half (the
card shows what it pays — recommended: show the 3 it has always paid) and a figure half (3 or 4), which is PARKED.

## PARKED — BALANCE, BY THE DESIGNER's WORD

Mass Hysteria's 3 or 4 (§3c); whether a Perfect Arcane Bolt should outpay a Good at depth (H2's figure, once the order is
ruled); the Beastmaster's doubled rate past eight stacks, if it is meant (§3f). Each waits for the designer's word that the core
systems are in.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

None new. LE ran no battery and adds no check, so it has no ten-batch reading of its own; the candidates LD named stand as LD
named them.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — LE ran Lane C, record, and its floor (§7): the push check, the close-read as a grep, the documents
   replayed through the eight report gates, the new text's reader, the two ceiling readings and the landing. **The routing of
   record was not run**, because LE writes no state (§5); that is a departure, named.
2. **What was decided, and what is out of scope** — the scope: correctness and text over all 233 abilities and 106 live runes.
   **Out of scope at LE**: every fix, every figure (balance is parked), the pronoun bucket (KNOWN), and the state. **Decided at LE,
   each the designer's to overturn**: the four recommendations under NEEDS A RULING, and the fixes owed without a ruling.
3. **What it was written from** — the designer's ask, relayed verbatim; the code at `a3b8b9b` as files and functions —
   `battle._resolve`, `battle._resolve_special` and its arms, `battle._recast_writes`, `battle._bot_drafted_pick`,
   `battle._gain_ruin`, `battle._bond_mult`, `unit.start_cooldown`, `unit.update_status`, `Classes.ENGINE_READ`,
   `Classes.draft_ability`, `data/runes.json` — each quoted where it is cited; `docs/state.md` and the archive for KNOWN;
   `docs/master.html` and `docs/text-standard.html`.
4. **The open questions, both branches decided** — the four rulings above, each with its recommendation taken as the default and
   its alternative priced; Mass Hysteria's figure, parked. **The next core system is still the designer's**, as LD left it.
5. **The room comes first at the next batch that writes the state** — LD's *the room comes first at LE* passes on untaken: the
   state closes 2.78 KiB under its 520 KiB, and LD's close-read named the blocks that can move.
