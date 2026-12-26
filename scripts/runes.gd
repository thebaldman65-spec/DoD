# Runes (Batch X, re-shaped at BATCH ES): every authored rune lives in
# data/runes.json — name, scope, price, desc, and a payload in the
# Talents.apply_payload vocabulary (stat / ability / grant_ability /
# new_ability). Adding a rune is a JSON edit; there is NO new payload
# machinery here.
#
# ── BATCH ES §1 — RARITY IS GONE, ENTIRELY ─────────────────────────────────
# There are no tiers, no rarity odds and no zone progression in rune quality.
# What rarity used to do, and where each half went:
#
#   IT MEANT KIND — common was flat stat adds, rare altered an ability's
#     numbers, epic granted an ability or inverted a rule. **THAT WAS AN
#     AUTHORING CONVENTION AND NOT A BEHAVIOUR**, and every rune goes on doing
#     exactly what it did: the kind lived in the payload, never in the label.
#     The one place it was mechanical is the generated TEMPLATE family below.
#   IT DROVE THE OFFER ODDS — 60/30/10 at zone 1 deepening to 25/45/30 by
#     zone 3, which was the only thing making a late offer differ from an early
#     one. **GONE. `generate` draws FLAT** from the eligible authored pool plus
#     the template family.
#   IT SET THE PRICE for the generated family (50/100/160 by tier). Authored
#     runes have always carried their own `price` and are untouched; the
#     template family sits on TEMPLATE_PRICE, the Common floor it already had.
#     **NO PRICING RULE IS INVENTED HERE — that is the designer's.**
#
# ── BATCH ES §3 — "SCARRED" IS GONE AS A LABEL; EVERY COST CLAUSE STAYS ─────
# There is no `scarred` flag, no Scarred prefix and no Scarred colour. A rune
# that gives and takes is simply what that rune does, and its negative terms
# are byte-unchanged. **`is_cost()` BELOW IS A DIFFERENT THING AND SURVIVES**:
# it reads a field name and a sign, never a label, and it is what holds a cost
# at its authored value under the sim's power probe.
#
# ── ELIGIBILITY (the load-bearing part) ────────────────────────────────────
# "scope" is universal | class:<key>. **BATCH HC §1 — THERE IS NO SPEC SCOPE
# ANY MORE.** Every `spec:<id>` entry, live and retired, is `class:<key>` for the
# class its lineage belongs to, mapped by the code key (`inquisitor` is the
# Cleric's, `mystic` the Hunter's), so a rune reaches every hero of its class and
# the GATES decide what he can use: `ENGINE_READ` (an engine equipped), a
# `requires_ability` (a card in his kit), and `COMPANION_READ` (a pet present).
# It is GP's pool merge one layer over. **ES §2 ruled the five universals
# RE-SCOPED, not retired — the class each lands on is the designer's and is
# unmade, and ET §1 retired them — so `universal` still resolves here.** The day
# the five are re-homed it can go.
#
# **`written_for` IS HISTORY, AND NOTHING IN THE GAME READS IT (HC §1).** Each of
# the 110 entries that were `spec:<id>` carries the spec it was scoped to until
# HC, as `lane` carries its retired lane: the scope was the only record of which
# lineage a rune was authored for, and the instruments that ask about a lineage's
# authored set (`test_rune_battle`'s per-lineage drives, `test_runes`' retired
# coverage) read it there. **A game script that read it would be the spec scope
# back under another name**, which is why `test_runes` asserts no file in
# `scripts/` does. `Runes.build` does not copy it onto an instance.
# Ability-payload runes MUST carry "requires_ability": Talents.apply_payload
# matches on display_name and a rune naming an ability the hero does not own
# applies silently and does NOTHING. The derivable kit checked here: the one
# opening-kit builder (`Classes.opening_kit` — the class basic, the held
# engines' enablers and the class kit) + the member's bm_abilities (boss
# trophies and drafted cards).
class_name Runes

const DATA_PATH := "res://data/runes.json"

# ══ BATCH HE §4 — NO SCOPE BAND ON ANY SURFACE (ruled by the designer) ══════
#
# **ES §1 PUT A SCOPE BAND WHERE RARITY'S LABEL AND TINT HAD BEEN** — the word and
# the colour of how narrowly a rune was written: `[Universal]`, `[Class]` and
# `[Spec]`. HC §1 deleted the spec band with the spec scope, and from then on
# **every rune a hero can be offered read `[Class]`**, because a rune reaches only
# its own class: a Warrior only ever sees Warrior runes, so the band was on every
# rune and told nobody anything. **HE §4 drops it**, from the two surfaces that
# printed the word (the Peddler's row, a cache's or a bargain's button) and from
# the five that tinted a rune's text with it (those two, the map card's rune
# slot, the pouch row and the hero sheet's row). **`SCOPE_INFO` and `shown_scope`
# are deleted, not zeroed**, and `build` no longer writes `scope_label` /
# `scope_color` onto an instance: nothing reads either. An instance that rides a
# save from before HE still carries both, and nothing displays them.
#
# **ONE TINT IN THE BAND'S PLACE, AND IT IS THE ONE EVERY LIVE RUNE ALREADY
# WORE** — the class band's blue — so no rune a player can be offered changes
# colour; only a retired universal kept in an old save, which read grey, reads the
# same as the rest. A rune's own text still says what it does; `scope_band`
# survives for the sim's worn-rune report and the instruments, which read it off
# the data and show it to nobody.
const RUNE_TINT := Color(0.45, 0.65, 1.0)

# The generated family's price. It is the Common floor these six already sat
# on, carried over so nothing moves — NOT a new pricing rule.
const TEMPLATE_PRICE := 50

# The pre-Batch-X generated family: flat stat sticks.
#
# **BATCH FM §1 — THIS IS NO LONGER `generate`'S EXHAUSTION FLOOR, AND IT IS NO
# LONGER IN ANY OFFER.** The six entries are KEPT, unmoved and still resolving,
# under ET's retirement contract — removed from the offer, not from the code.
# `DOD_SIM_RUNES=stats` is the one thing that still reaches them.
#
# **BATCH ES §1 — THE ONE PLACE RARITY WAS MECHANICAL, AND THE ONE MAGNITUDE
# THIS BATCH MOVES.** `base` used to be multiplied by the tier's ×1/×2/×3 and
# the tier's prefix went into the name, so these six were EIGHTEEN runes across
# three grades. With the tiers gone they are six, at `base`, at TEMPLATE_PRICE
# — the Common grade they were authored at, unscaled. Nothing authored moved.
const TEMPLATES := [
	{"noun": "Vitality", "stat": "max_hp", "base": 10, "fmt": "+%d max HP"},
	{"noun": "Warding", "stat": "armor", "base": 0.02, "fmt": "+%d%% armor"},
	{"noun": "Swiftness", "stat": "speed", "base": 4, "fmt": "+%d Speed"},
	{"noun": "Poise", "stat": "constitution", "base": 12, "fmt": "+%d Constitution"},
	{"noun": "Precision", "stat": "crit_bonus", "base": 0.02, "fmt": "+%d%% crit chance"},
	{"noun": "Springs", "stat": "max_resource", "base": 8, "fmt": "+%d max Mana"},
]

# JSON parses every number as a float, and typed set() on Ability chokes
# on floats (the Enemies.AB_INT_KEYS lesson) — restore ints on load.
const AB_INT_KEYS := ["damage", "pressure", "cost", "cooldown", "resource_gain",
	"multi_hits", "random_hits", "faith_cost", "bleed_build"]
const STAT_INT_KEYS := ["max_hp", "attack", "constitution", "max_resource",
	"resource", "bleed_bonus", "mana_regen_bonus", "blood_pact",
	# Batch AA: int counters that do NOT end in "_ranks" and so would slip
	# through as floats — BattleUnit.setup() pushes cfg straight into typed
	# vars, and a float into an int var is a runtime error, not a rounding.
	"zealous_mercy", "mercy_cap_bonus",
	# Batch AB: the Hunter trees are full of these — flag talents whose
	# payload is a bare 1. Same trap, same list. BATCH AY REMOVED
	# `loyalty_cap_bonus`: §2 gave Loyalty no ceiling, so the field has no
	# meaning, no writer and no reader left — the Rune of the Deep Bond that
	# wrote it was re-pointed at the boon's step. NOTE THE OTHER HALF OF THE
	# RULE, because AY's two new Beastmaster counters are the exception that
	# proves it: `wild_communion_step` and `absolute_step` are FLOATS (the
	# Deep Bond pays 1.5), so they must stay OUT of this list or the coercion
	# rounds them and the rune goes quietly under-strength (AT's
	# `conduit_step` precedent).
	# BATCH AZ: these three STAY, and the reason CHANGED under them. They used
	# to be flag talents whose payload was a bare 1; they are int MAGNITUDES now
	# (`deep_focus` = points the conversion point drops, `perfect_form` = Focus
	# a crit grants, `opening_volley` = Focus he opens holding), and an int
	# magnitude whose name does not end "_ranks" needs this list exactly as much
	# as a flag did. THE CLASS OF CHANGE THAT FAILS SILENTLY IS THE OTHER ONE:
	# `opp_aim_step` is a FLOAT and is deliberately ABSENT, because the coercion
	# would round 4.0 and nothing would crash.
	"deep_focus", "perfect_form", "opening_volley",
	# BATCH BA: `vulture` STAYS, and the reason changed under it too. It was a
	# Survivalist flag whose payload was a bare 1; it is an int MAGNITUDE now
	# (60 = percentage points of damage against a three-affliction target) and
	# the Rune of the Carrion Wake pays 30 into it, so it needs this list
	# exactly as much as it did as a flag. `coated_blades` stays a genuine FLAG
	# — a rule, not an amount — and stays here for the original reason.
	"coated_blades", "vulture",
	# BATCH BA, the rest of the Survivalist's additive counters that do NOT end
	# in "_ranks". None is written by a rune TODAY — the four spec:mystic runes
	# ride `potent_ranks`, `cruel_ranks`, `wire_ranks`, `scavenger_ranks`,
	# `coated_blades` and `vulture` — and they are listed for the durability
	# AW/AX listed their unwritten ones with, so a later rune cannot land on one
	# and fail to spawn a hero. NOT HERE ON PURPOSE: `max_hp_pct` is FRACTIONAL
	# (Woodcraft's 0.20, the Carrion Wake's -0.12) and coercing it would flatten
	# both to zero.
	"necrosis", "quartermaster", "quick_rigging", "caught_fast", "bone_breaker",
	"deadfall_network", "hit_and_run", "field_medic", "ghillie", "improvised",
	"perfected_toxin", "force_of_nature",
	# Batch AR: the Rune of the Cinder Trail was re-pointed onto its own term
	# when the node took cinder_trail_ranks for a new meaning. Same trap, same
	# list — it is a bare 1 that does not end in "_ranks".
	"rune_cinder_ember",
	# Batch AV: the Holy tree's counters went ADDITIVE, so none of them end in
	# "_ranks" any more. THE RULE FOR THE NEXT AUTHOR: a rune writing an int
	# BattleUnit field whose name does not end "_ranks" must be listed here,
	# or JSON's float slides straight into a typed int var and the hero fails
	# to spawn. **NO RUNE WRITES ANY OF THESE THREE ANY MORE** — EM re-keyed
	# `triage_heal` and `last_hope_pct`, and EN re-keyed `divine_presence_pct`
	# with the last three of the 59. All three stay listed for the durability
	# AW and AX list their unwritten ones with; their `rune_` halves are in
	# EM's block below.
	"triage_heal", "divine_presence_pct", "last_hope_pct",
	# Batch AW: the Devout's counters went additive too. Most kept their
	# "_ranks" names (they are still int magnitudes, just in bigger units), but
	# those holding the INCREASE on a base the kit pays without the node are
	# named "_step" — and two of them are written by runes today (the Burning
	# Censer's righteous_step, the Binding Oath's faithful_step).
	# BATCH BH §2 REMOVED `fervor_step` FROM THIS LIST WITH THE FIELD ITSELF:
	# Fervor no longer deepens Consecrated Ground's drip, so the counter has no
	# meaning, no writer and no reader (the AY `loyalty_cap_bonus` precedent —
	# a field deleted with its premise leaves this list too, or the list decays
	# into a graveyard of names nothing can write).
	# `oath_opening` JOINS IT for the ordinary reason: the Rune of the Binding
	# Oath writes a bare 1 into it and the name does not end "_ranks", which is
	# exactly the AA float-into-int trap. `oath_faith` is NOT here — no rune
	# writes it, and node payloads are GDScript ints already.
	"stalwart_step", "righteous_step", "faithful_step", "oath_opening",
	"covenant_heal", "covenant_faith",
	"resolve_extra_turns", "bulwark_extra_turns",
	# Batch AX: the Occultist's counters went additive as well. Four hold the
	# INCREASE on a base the kit already pays and are named `_step`; `spread_ruin`
	# is the stack count Spread of Madness marks with (one counter cannot hold a
	# chance AND a stack count). THREE OF THESE FIVE ARE WRITTEN BY RUNES TODAY —
	# the Deepening Ruin's `deep_hex_step`, the Hollow Chalice's `soul_leech_step`
	# and the Whispering Dark's `spread_ruin` — and the other two are listed for
	# the same durability AW listed its unwritten ones with.
	# BATCH DP: TWO OF THE FIVE CHANGED WHAT THEY MEAN AND NOT ONE CHANGED SHAPE,
	# which is why this list did not move. `whispers_step` steps `OLD_GODS_MARK`
	# now instead of Psychosis's 50%, and `spread_ranks`/`spread_ruin` describe a
	# landing MARK leaping instead of a Psychosis leaping — all three still int,
	# still additive, still written by the Whispering Dark. `broken_mind` JOINS
	# for AW's durability reason: it is a Ruin DEPTH, no rune writes it today,
	# and it does not end in `_ranks` so nothing would coerce it if one did.
	# NOT HERE ON PURPOSE: `pleasure_pct` is FRACTIONAL (2.5), so coercing it to
	# an int would silently halve Pleasure from Pain.
	"deep_hex_step", "soul_leech_step", "whispers_step", "barter_step",
	"spread_ruin", "broken_mind",
	# BATCH BS §3: the re-authored Inferno lane's counters. NONE IS WRITTEN BY A
	# RUNE TODAY — the audit in §4 came back clean, and the four spec:pyromancer
	# runes ride `accelerant_ranks`, `conflagration_ranks`, `molten_ranks`,
	# `supernova_ranks`, `blast_radius_ranks`, `rune_cinder_ember`,
	# `rune_resist_pierce` and the inert `pyromaniac_ranks` — so these are
	# listed for the durability AW and AX listed their unwritten ones with: a
	# later rune landing on one must not fail to spawn a hero. They are int
	# MAGNITUDES whose names do not end "_ranks", which is exactly the AA trap.
	# THE SIX FIELDS THE LANE DELETED LEAVE NO ENTRIES BEHIND because they never
	# had any (`fire_walker`, `invigorating_ranks`, `heat_haze_ranks`,
	# `kiln_forged`, `ash_lung`, `cauterise`, and the old `forge_body`).
	"ember_shroud", "ashen_skin", "ashen_skin_heal", "heat_haze", "backblast",
	"kiln_forged_at", "ash_lung_pct", "forge_body_pct",
	# BATCH EM — THE RE-KEY'S HALF OF THIS LIST, AND IT IS THE SAME AA TRAP
	# WEARING A PREFIX. `rune_X` inherits nothing from `X`: a `rune_` field
	# whose name does not end "_ranks" needs a row here exactly as its partner
	# did, or JSON's float slides into a typed int var and the hero fails to
	# spawn. These are the FOURTEEN of the 50 re-keyed counters whose names do
	# not end "_ranks" — the other 36 are `*_ranks` and the suffix arm covers
	# them. **BATCH EN ADDED THE FOURTEENTH**, `rune_divine_presence_pct`, with
	# the last three of the 59 (see `unit.gd`'s header block).
	# **THE NINE FLOATS ARE DELIBERATELY ABSENT** and must stay absent:
	# `rune_wild_communion_step`, `rune_absolute_step`, `rune_conduit_step`,
	# `rune_companion_hp_pct`, `rune_bloodrage_step_bonus`,
	# `rune_swordsmanship_parry`, `rune_seasoned_off_bonus` and
	# `rune_seasoned_def_bonus` are floats, and EN's `rune_pleasure_pct` is the
	# NINTH. Coercing any of them would round the rune quietly under strength
	# (AT's `conduit_step` precedent) — and the Bared Guard's -0.15 and the
	# Whispering Dark's 0.5 would both flatten to 0 outright.
	"rune_coated_blades", "rune_vulture", "rune_deep_focus", "rune_perfect_form",
	"rune_opening_volley", "rune_triage_heal", "rune_last_hope_pct",
	"rune_zealous_mercy", "rune_righteous_step", "rune_faithful_step",
	"rune_soul_leech_step", "rune_deep_hex_step", "rune_spread_ruin",
	"rune_divine_presence_pct",
	# BATCH EZ — THE FIRST TWENTY-ONE'S OWN INT FIELDS. Nineteen of the
	# twenty-one write an int and NONE of the nineteen ends in "_ranks", so
	# every one needs this list for exactly the AA reason: JSON parses `1` as a
	# float and a float into a typed int var is a runtime error at spawn, not a
	# rounding. **THE TWO FLOATS ARE DELIBERATELY ABSENT AND NAMED HERE SO THE
	# ABSENCE READS AS A DECISION**: `rune_ruin_leech_cap` (the Standing Mark's
	# 0.20) and `rune_bared_fang` (0.30) would both flatten to 0 outright, which
	# is the failure that reads exactly like the rune working — the Bared
	# Guard's -0.15 precedent, one line up.
	"rune_hex_deepen", "rune_split_tongue", "rune_wide_rite",
	"rune_open_wound",
	# BATCH FC — the Shared Ruin's flag, on the list for the same AA reason
	# as the four above it: JSON parses `1` as a float and a float into a
	# typed int var is a runtime error at spawn, not a rounding.
	"rune_shared_ruin",
	"rune_standing_wall", "rune_bracing_line",
	"rune_split_shield", "rune_long_watch", "rune_no_block",
	"rune_keen_focus", "rune_heavy_bolts", "rune_ambush", "rune_wide_watch",
	# BATCH FO — the Shared Mark's flag, on the list for the same AA reason as
	# every int above it: JSON parses `1` as a float and a float into a typed
	# int var is a runtime error at spawn, not a rounding.
	"rune_shared_mark",
	"rune_long_draw_presses", "rune_long_leash", "rune_shared_hide",
	"rune_answering_pack", "rune_second_whistle", "rune_shared_scent",
	# BATCH FK — THE EIGHT UNAUTHORED SPECS' OWN INT FIELDS. Thirty-eight of
	# the thirty-nine write an int and NONE of the thirty-eight ends in
	# "_ranks", so every one needs this list for exactly the AA reason: JSON
	# parses `1` as a float and a float into a typed int var is a runtime error
	# at spawn, not a rounding.
	#
	# **THE ONE FLOAT IS DELIBERATELY ABSENT AND NAMED HERE SO THE ABSENCE
	# READS AS A DECISION**: `rune_seasoned_off_bonus` (the Whetstone's 0.03
	# per-turn step) is a FRACTION and coercing it would flatten it to 0
	# outright — the failure that reads exactly like the rune working, which is
	# the Bared Guard's -0.15 precedent two blocks up. It is already in the
	# nine named there and stays out for the same reason.
	"rune_last_word", "rune_blood_debt", "rune_butchers_bill", "rune_open_vein",
	"rune_bleedout_action",
	# BATCH LP §6 — Bleed's three payoffs' fields, on the list for the same AA reason.
	"rune_red_sacrament", "rune_seared_veins", "rune_pale_prey",
	# BATCH LV — the designer's six (the crest's among them), on the list for the same reason.
	"rune_hunt_by_firelight", "rune_overflowing_grace", "rune_sanctified_ward",
	"rune_blood_for_rage", "rune_hold_the_breach", "rune_breaking_tide",
	"rune_long_fuse", "rune_ashfall", "rune_chain_fire", "rune_ember_leap",
	"rune_pyre_debt",
	"rune_second_winter", "rune_killing_cold", "rune_glass_prison",
	"rune_cold_snap", "rune_deep_cold",
	"rune_resonant_carry", "rune_half_note", "rune_overtone", "rune_dissonance",
	"rune_overflow",
	"rune_growing_edge", "rune_mirror_guard", "rune_open_line", "rune_long_blade",
	"rune_naked_blade",
	"rune_vigil", "rune_open_hand", "rune_long_watch_mercy", "rune_grace",
	"rune_martyr",
	"rune_layered_aegis", "rune_deep_absorb", "rune_fourth_stack",
	"rune_bare_altar",
	"rune_long_poison", "rune_second_barb", "rune_full_board", "rune_carrion",
	"rune_thin_blood",
	# BATCH HO §3 — the two crest runes' fields: each is the `rune_` half of an int
	# the one tree writes (`blood_communion`, `field_medic`), summed at its site.
	"rune_blood_communion", "rune_field_medic"]

static var _data := {}


# ============ BATCH EK §2 / EL §2 — THE RUNE'S ARCHETYPE TAGS ============
#
# **THE SAME WORDS THE CARDS CARRY**, keyed by rune id, so a rune and a draft
# card can be read as pointing the same direction. The vocabulary, why it is
# MECHANICS rather than status names, why EL renamed six of the seven, and the
# BR §1 name sweep are all in `Classes.CARD_TAGS`'s header — **one authored
# explanation, not two.**
#
# **DERIVED FROM THE READ SITE OF EACH PAYLOAD FIELD**, never from the rune's
# `desc` and never from its `lane`. A rune's payload is a set of FIELDS, so the
# field's read site is where the rune does its work — the instrument EJ used
# for the charter audit, one layer in. **A rune whose whole payload is an
# `ability` edit carries the tag of the EDIT rather than of the ability**: the
# Rune of Zealotry makes Smite hit harder, so it is OFFENSE, not BREAK.
#
# **EL'S SEVENTH TAG REACHES NO RUNE, AND THAT IS MEASURED RATHER THAN
# ASSUMED.** Every mark in the game is laid by a CARD; not one rune payload
# field reads `covenant`, `quarry`, `snare_line`, `feinted`, `hunt_mark`,
# `party_mark`, `blood_debt`, `vendetta`, `reacquire` or `arcane_echo`. The
# Rune of the Whispering Dark says *"each mark of Ruin"* in its `desc`, which
# is the ordinary English word for a stack and is exactly the reading this
# header forbids taking. **MARK therefore appears in `Classes.TAG_ORDER` and
# in no row below.**
#
# **MECHANICALLY INERT, AND FE §1 MEASURED HOW INERT.** `check_ek` asserts
# nothing reads these for anything but display — and the display does not exist
# yet either. The whole chain is `RUNE_TAGS` → `rune_tags()` →
# `rune_tag_line()` → **nothing**: that builder has ZERO callers in `scripts/`
# and in `scenes/`. `docs/reports/EK.md` is where it was deferred -- the rune
# offer *"wants its own rune-offer surface, which is the rune batch's work"*.
# **AND THERE IS NO LONGER A RUNE CONDITION TO READ IT (BATCH FN).** The two
# that existed counted `Classes.card_tag_primary` over the hero's DRAFTED CARDS
# (EZ §0c) and never touched this table; FN retired both, so a rune's own primary
# still feeds nothing at all — for a second reason now rather than for none.
# **EJ SIZED THE RE-KEY THAT WOULD USE THEM** — 59 clauses in 32 runes — and
# that is still a later batch.
#
# ══ BATCH FE §1 — THE RUNE ROWS FOLLOW THE CARDS ══════════════════════
#
# **NO RUNE CARRIES BREAK AS ITS PRIMARY EITHER**, ruled by the designer, and
# the population was DERIVED off this table rather than taken from a list:
# **five rows**, `long_watch` and `bared_plate` live, `comet`, `seventh_bolt`
# and `shattered_guard` retired. All five now read `["OFFENSE", "BREAK"]`.
#
# **FOUR OF THE FIVE CARRIED BREAK AS THEIR *ONLY* TAG** and cost nothing to
# move — one tag becomes two and nothing is displaced, exactly as the 20
# single-tag cards of FD's 54 did. **`bared_plate` IS THE ONE PER-RUNE
# JUDGEMENT**: it read `["BREAK", "DEFENSE"]`, and two tags is the ceiling
# (`check_ek` §2), so retaining BREAK displaces DEFENSE. **That DEFENSE was
# recording a DRAWBACK** — the rune spends the hero's Block for +25% Break
# damage — **and the drawback is already recorded one table down**, where
# `RUNE_SHAPES["bared_plate"]` reads `["STAT", "TRADEOFF"]`. Nothing is lost
# that is not written elsewhere, which is why this is a displacement rather
# than a collision. **NO ROW WAS A FEINT**: no standing ruling pins any of the
# five rows' second slot, so BREAK is retained on all five and the demotion
# never became a removal.
#
# **THE RETIRED THREE MOVE WITH THE LIVE TWO, DELIBERATELY.** The reason for
# the ruling is that one vocabulary with two rules is the defect — `inquisitor`
# displaying as Devout has misled three briefs — and a retired entry is kept
# precisely so it can be read. A row left behind is the second rule.
const RUNE_TAGS := {
	"binding_souls": ["DEFENSE"],  # Rune of Binding Souls
	"martyr": ["DEFENSE", "TEMPO"],  # Rune of the Martyr
	"zealotry": ["OFFENSE"],  # Rune of Zealotry
	"hoarfrost_points": ["DEBUFF", "OFFENSE"],  # Rune of Hoarfrost Points
	"true_flight": ["OFFENSE"],  # Rune of True Flight
	"wolfs_hunger": ["DEFENSE", "OFFENSE"],  # Rune of the Wolf's Hunger
	"comet": ["OFFENSE", "BREAK"],  # Rune of the Comet
	"reckless_channeling": ["DEFENSE", "OFFENSE"],  # Rune of Reckless Channeling
	"wellspring": ["RESOURCE"],  # Rune of the Wellspring
	"emberforged": ["DEBUFF", "OFFENSE"],  # Emberforged Rune
	"old_wrath": ["RESOURCE"],  # Rune of Old Wrath
	"warriors_edge": ["OFFENSE", "RESOURCE"],  # Rune of the Whetted Edge
	"resonant_core": ["OFFENSE"],  # Rune of the Resonant Core
	"seventh_bolt": ["OFFENSE", "BREAK"],  # Rune of the Seventh Bolt
	"unquiet_mind": ["RESOURCE", "TEMPO"],  # Rune of the Unquiet Mind
	"wide_current": ["RESOURCE", "OFFENSE"],  # Rune of the Wide Current
	"deep_bond": ["DEBUFF", "DEFENSE"],  # Rune of the Deep Bond
	"loosened_straps": ["DEFENSE"],  # Rune of the Loosened Straps
	"shared_wild": ["DEBUFF", "OFFENSE"],  # Rune of the Shared Wild
	"turning_pack": ["DEBUFF", "OFFENSE"],  # Rune of the Turning Pack
	"boiling_blood": ["DEFENSE", "OFFENSE"],  # Rune of Boiling Blood
	"broad_path": ["DEFENSE", "DEBUFF"],  # Rune of the Broad Path
	"exsanguination": ["DEFENSE", "OFFENSE"],  # Rune of Exsanguination
	"warpath": ["DEBUFF", "RESOURCE"],  # Rune of the Warpath
	"bitter_grip": ["DEBUFF"],  # Rune of the Bitter Grip
	"honed_lance": ["OFFENSE", "RESOURCE"],  # Rune of the Honed Lance
	"killing_cold": ["DEBUFF", "DEFENSE"],  # Rune of the Killing Cold
	"long_winter": ["DEBUFF"],  # Rune of the Long Winter
	"last_rites": ["DEFENSE", "TEMPO"],  # Rune of the Last Rites
	"open_hand": ["OFFENSE"],  # Rune of the Open Hand
	"sleepless_vigil": ["DEFENSE", "TEMPO"],  # Rune of the Sleepless Vigil
	"triage_ward": ["RESOURCE", "OFFENSE"],  # Rune of the Triage Ward
	"binding_oath": ["RESOURCE", "DEFENSE"],  # Rune of the Binding Oath
	"burning_censer": ["DEFENSE", "DEBUFF"],  # Rune of the Burning Censer
	"standing_vow": ["DEFENSE", "RESOURCE"],  # Rune of the Standing Vow
	"warded_robes": ["DEFENSE"],  # Rune of the Warded Robes
	"carrion_wake": ["DEFENSE", "DEBUFF"],  # Rune of the Carrion Wake
	"long_hunt": ["DEBUFF"],  # Rune of the Long Hunt
	"quick_spring": ["DEBUFF", "TEMPO"],  # Rune of the Quick Spring
	"weeping_wound": ["DEBUFF"],  # Rune of the Weeping Wound
	"deepening_ruin": ["DEBUFF", "DEFENSE"],  # Rune of the Deepening Ruin
	"flayed_mind": ["DEBUFF", "BREAK"],  # Rune of the Flayed Mind
	"hollow_chalice": ["DEFENSE", "DEBUFF"],  # Rune of the Hollow Chalice
	"whispering_dark": ["RESOURCE", "DEBUFF"],  # Rune of the Whispering Dark
	"blast_radius": ["DEBUFF"],  # Rune of the Blast Radius
	"cinder_trail": ["DEBUFF"],  # Rune of the Cinder Trail
	"long_burn": ["DEBUFF"],  # Rune of the Long Burn
	"white_flame": ["DEFENSE", "DEBUFF"],  # Rune of the White Flame
	"deep_sight": ["RESOURCE", "OFFENSE"],  # Rune of the Deep Sight
	"level_aim": ["RESOURCE", "OFFENSE"],  # Rune of the Level Aim
	"long_draw": ["TEMPO", "RESOURCE"],  # Rune of the Long Draw
	"narrow_gap": ["OFFENSE", "DEBUFF"],  # Rune of the Narrow Gap
	"bared_guard": ["DEFENSE"],  # Rune of the Bared Guard
	"duelist": ["DEFENSE", "BREAK"],  # Rune of the Duelist
	"shattered_guard": ["OFFENSE", "BREAK"],  # Rune of the Shattered Guard
	"still_wrist": ["DEFENSE", "RESOURCE"],  # Rune of the Still Wrist
	"grudges": ["OFFENSE"],  # Rune of Grudges
	"iron_promise": ["DEFENSE", "TEMPO"],  # Rune of the Iron Promise
	"sentinel": ["DEFENSE", "BREAK"],  # Rune of the Sentinel
	"standard": ["DEFENSE"],  # Rune of the Standard
	"anchor": ["DEFENSE", "TEMPO"],  # Anchor Rune
	"colossus": ["DEFENSE"],  # Rune of the Colossus
	"glass": ["OFFENSE", "DEFENSE"],  # Glass Rune
	"reaper": ["OFFENSE"],  # Rune of the Reaper
	"vampiric": ["DEFENSE", "OFFENSE"],  # Vampiric Rune
	# ── BATCH EZ — THE FIRST TWENTY-ONE, ON THE SAME VOCABULARY ─────────────
	# **THESE ARE THE ARCHETYPE TAGS AND THEY ARE NOT §0's PRIMARY TYPE.** EZ
	# §0 gives every rune a TYPE (ABILITY / PASSIVE / STAT) and an optional
	# SECONDARY (TRADEOFF / CONDITIONAL; THRESHOLD and BREADTH are retired words);
	# those live in `RUNE_SHAPES`
	# below and are a different axis entirely — one says what a rune touches,
	# this says what it is FOR, in the same seven words every card carries.
	# Both are wanted and neither derives the other: `standing_wall` is a
	# PASSIVE with no secondary, and it is a DEFENSE rune.
	"deepening_hex": ["DEBUFF", "BREAK"],      # Deepening Hex
	"standing_mark": ["DEBUFF", "DEFENSE"],    # Standing Mark — the draught heals
	"split_tongue": ["DEBUFF"],                # Split Tongue (RETIRED at FC)
	"shared_ruin": ["DEBUFF"],                 # the Shared Ruin — it MOVES the mark
	"wide_rite": ["DEBUFF"],                   # Wide Rite
	"open_wound": ["DEBUFF"],                  # Open Wound
	"standing_wall": ["DEFENSE"],              # Standing Wall
	"bracing_line": ["DEFENSE"],               # Bracing Line
	"split_shield": ["DEFENSE"],               # Split Shield
	"long_watch": ["OFFENSE", "BREAK"],        # Long Watch
	"bared_plate": ["OFFENSE", "BREAK"],       # Bared Plate — DEFENSE displaced (FE §1)
	"keen_focus": ["RESOURCE"],                # Keen Focus
	"heavy_bolts": ["RESOURCE", "OFFENSE"],    # Heavy Bolts
	"ambush": ["OFFENSE", "RESOURCE"],         # Ambush
	"wide_watch": ["RESOURCE"],                # Wide Watch — RETIRED at FO §2
	"shared_mark": ["RESOURCE"],               # Shared Mark
	"long_draw_press": ["RESOURCE"],           # Long Draw — the sequence pays Focus
	"long_leash": ["OFFENSE", "RESOURCE"],     # Long Leash
	"shared_hide": ["OFFENSE"],                # Shared Hide
	"answering_pack": ["DEFENSE"],             # Answering Pack
	"second_whistle": ["RESOURCE"],            # Second Whistle
	"shared_scent": ["RESOURCE"],              # Shared Scent
	"bared_fang": ["OFFENSE", "DEFENSE"],      # Bared Fang — it SPENDS the mending
	# ── BATCH FK — THE EIGHT UNAUTHORED SPECS, ON THE SAME VOCABULARY ───────
	# **DERIVED FROM THE READ SITE OF EACH PAYLOAD FIELD**, never from the
	# rune's `desc` — this table's own rule, one header up. Where a rune's whole
	# payload is an ABILITY edit it carries the tag of the EDIT rather than of
	# the ability, which is why the Cold Snap is OFFENSE and not DEBUFF: what it
	# changes is how many bodies the lance strikes.
	#
	# **MARK STILL REACHES NO RUNE**, and it is measured rather than assumed for
	# the second time: not one of these thirty-nine payload fields is read
	# anywhere near `covenant`, `quarry`, `snare_line`, `feinted`, `hunt_mark`,
	# `party_mark`, `blood_debt`, `vendetta`, `reacquire` or `arcane_echo`. The
	# Rune of Blood Debt is the near-miss and it is a real one — it shares a NAME
	# with the card that lays the `blood_debt` mark — but its payload re-points
	# Blood PRICE's cost and touches no mark at all.
	#
	# **AND NO RUNE CARRIES BREAK AS ITS PRIMARY**, which is FE §1's ruling
	# holding: three of these read BREAK as a SECOND tag and none as a first.
	# Berserker —
	"last_word": ["TEMPO", "DEFENSE"],         # the Last Word — a turn, taken at the line
	"blood_debt_rune": ["RESOURCE", "OFFENSE"],# Blood Debt — the bill moves, the meter fills
	"butchers_bill": ["OFFENSE", "DEBUFF"],    # the Butcher's Bill — a strike, bought with a wound
	"open_vein": ["RESOURCE", "OFFENSE"],      # the Open Vein — spend feeds the band
	"slaughterhouse_rune": ["TEMPO"],          # the Slaughterhouse — a bleedout IS a turn
	# BATCH LP §6 — Bleed's payoffs for the three classes that had none (Cleric, Mage, Hunter).
	"red_sacrament": ["DEFENSE"],              # Red Sacrament — a bleedout mends every hero
	"seared_veins": ["OFFENSE"],             # Seared Veins — the Burn bites deeper in a wound
	"pale_prey": ["OFFENSE"],             # Pale Prey — the bled-white body is open to a crit
	# BATCH LV — the designer's five
	"hunt_by_firelight": ["OFFENSE"],     # Hunt by Firelight — the burning body is open to a crit
	"overflowing_grace": ["DEFENSE"],     # Overflowing Grace — a Renewal's overflow, worn as a ward
	"sanctified_ward": ["OFFENSE"],       # Sanctified Ward — a broken ward, answered in holy damage
	"blood_for_rage": ["RESOURCE", "BREAK"],  # Blood for Rage — a Break of his, paid in Rage
	"hold_the_breach": ["DEFENSE", "BREAK"],  # Hold the Breach — a Break of his, and the blows come to him
	# Pyromancer —
	"long_fuse": ["DEBUFF"],                   # the Long Fuse — the clock stops
	"ashfall": ["DEFENSE", "DEBUFF"],          # the Ashfall — a shield that costs no fire
	"chain_fire": ["DEBUFF"],                  # the Chain Fire — the field consolidated
	"ember_leap": ["DEBUFF"],                  # the Ember Leap — the field widened
	"pyre_debt": ["RESOURCE", "DEFENSE"],      # the Pyre Debt — Mana bought with health
	# Cryomancer —
	"second_winter": ["DEBUFF"],               # the Second Winter — the release leaves the cold
	"killing_cold_fk": ["OFFENSE", "DEBUFF"],  # the Killing Cold — the pile bites
	"glass_prison": ["DEBUFF", "DEFENSE"],     # the Glass Prison — two held, both fragile
	"cold_snap_fk": ["OFFENSE", "BREAK"],      # the Cold Snap — the lance finds every body
	"deep_cold": ["DEBUFF"],                   # the Deep Cold — the cap comes off
	# Arcanist —
	"resonant_core_fk": ["RESOURCE"],          # the Resonant Core — the meter survives the fight
	"half_note": ["RESOURCE"],                 # the Half Note — the bolt takes less
	"overtone": ["RESOURCE"],                  # the Overtone — build rate, on a cadence
	"dissonance": ["OFFENSE", "DEFENSE"],      # the Dissonance — both curves, doubled
	"overflow": ["RESOURCE", "OFFENSE"],       # the Overflow — a crit banks deeper
	# Swordmaster —
	"whetstone": ["OFFENSE"],                  # the Whetstone — the guard held sharpens
	"mirror_guard": ["DEFENSE", "OFFENSE"],    # the Mirror Guard — the refusal answers
	"open_line": ["TEMPO", "OFFENSE"],         # the Open Line — the pivot without the pivot
	"long_blade": ["TEMPO", "BREAK"],          # the Long Blade — the cooldown, not the Break
	"naked_blade": ["OFFENSE", "DEFENSE"],     # the Naked Blade — both guards, doubled
	# Holy —
	"vigil": ["RESOURCE"],                     # the Vigil — the bar reads the rescue too
	"open_hand_fk": ["DEFENSE"],               # the Open Hand — the plea reaches the party
	"long_watch_holy": ["RESOURCE"],           # the Long Watch — the bar survives the fight
	"grace": ["DEFENSE", "TEMPO"],             # the Grace — the hymn, sung twice
	"martyr_fk": ["RESOURCE", "DEFENSE"],      # the Martyr — the wound is the offering
	# Devout —
	"layered_aegis": ["DEFENSE"],              # the Layered Aegis — two bodies warded
	"deep_absorb": ["RESOURCE", "DEFENSE"],    # the Deep Absorb — the absorb pays more
	"fourth_stack": ["DEFENSE", "OFFENSE"],    # Forbearance — the peak goes one higher
	"bare_altar": ["RESOURCE", "DEFENSE"],     # the Bare Altar — rate bought with size
	# Survivalist —
	"long_poison": ["DEBUFF"],                 # the Long Poison — the clock stops
	"second_barb": ["DEBUFF"],                 # the Second Barb — breadth off the counter-hit
	"full_board": ["DEBUFF", "OFFENSE"],       # the Full Board — billed, and left standing
	"carrion": ["DEBUFF"],                     # the Carrion — every body, not one
	"thin_blood": ["DEBUFF", "OFFENSE"],       # Thin Blood — certainty bought with the tick
	# ── BATCH HF — THE FIFTEEN THAT READ NO ENGINE, ON THE SAME SEVEN WORDS ──
	# Cleric —
	"abundance": ["DEFENSE"],                  # Abundance — the spill becomes a shield
	"returned_burden": ["DEBUFF", "DEFENSE"],  # Returned Burden — the cleanse sends it back
	"burning_ground": ["OFFENSE"],             # Burning Ground — the blessing burns
	"eleventh_hour": ["DEFENSE"],              # Eleventh Hour — the office doubles for the dying
	"vow_of_silence": ["DEFENSE"],             # Vow of Silence — heals for silence
	# Mage —
	"unravel": ["DEBUFF"],                     # Unravel — the weakness spreads
	"seeking_missiles": ["OFFENSE"],           # Seeking Missiles — a missile a weakened body
	"detonating_ward": ["OFFENSE", "DEFENSE"], # Detonating Ward — the ward gives it back
	"clarity": ["OFFENSE", "RESOURCE"],        # Clarity — a full bar, a harder spell
	"profligate": ["OFFENSE", "RESOURCE"],     # Profligate — harder spells at twice the price
	# Warrior —
	"goading_roar": ["DEFENSE"],               # Goading Roar — the taunted swing softer
	"rending_blows": ["DEBUFF"],               # Rending Blows — Sunder, three deep (armor, not Break)
	"grudge": ["OFFENSE"],                     # Grudge — the last one to strike him
	# Hunter —
	"opportunist": ["OFFENSE"],                # Opportunist — Powershot cashes the stun
	"tusk_and_bristle": ["DEBUFF", "OFFENSE"], # Tusk and Bristle — the boar, and its stun
	# BATCH KB — THE TRACKER AND THE SKIRMISHER, ORDINARY RUNES NOW (their ids kept; seventeen read no engine)
	"engine_quarry_hunt": ["OFFENSE"],         # Common Foe — every ally hits the tracked one harder
	"engine_opening_strike": ["OFFENSE"],      # Pounce — the first attack, and again after quiet turns
	# BATCH HO §3 — THE CREST. Read at the payload's read site, as every row is:
	# the heal on the lowest hero is what Tithe is FOR and Break is what it is paid
	# in (a secondary, FD §2); a cleanse is what Unburden's row already calls it.
	"tithe": ["DEFENSE", "BREAK"],             # Tithe — the four's Break, drunk by the lowest
	"breaking_tide": ["TEMPO", "BREAK"],       # Breaking Tide — a Break brings every hero's next turn sooner (LV)
	"fellowship": ["DEFENSE"],                 # Fellowship — a debuff off an ally, every turn (retired at HP §3)
	# BATCH HP §2 — THE THREE THAT READ WHO STANDS, AS THE FIGHT RUNS. What each is FOR
	# while its condition holds: less damage taken, more damage dealt.
	"empty_pulpit": ["DEFENSE"],               # Empty Pulpit — no Cleric stands, every hero takes less
	"dead_air": ["OFFENSE"],                   # Dead Air — no Mage stands, every hero deals more
	"dirge": ["OFFENSE"],                      # Dirge — a hero lies fallen, the rest deal more
	# BATCH JG §3 — what the party carries, not what has gone wrong.
	"communion": ["OFFENSE"],                  # Communion — every hero who stands wears two or more core runes, every hero deals more
}


# ══ BATCH EZ §0 — WHAT A RUNE IS AND WHAT GATES IT ═════════════════════════
#
# **THE PRIMARY TYPE — WHAT IT TOUCHES: ABILITY, PASSIVE or STAT. THE
# SECONDARY — WHAT GATES IT, IF ANYTHING.** A rune may carry more than one
# secondary, or none. Authored beside the entry it describes rather than derived
# from the payload, because the two answer different questions: `bared_plate`
# writes two `stat` fields and is a STAT rune with a TRADEOFF, while
# `standing_wall` also writes one `stat` field and is a PASSIVE with none — the
# payload's SHAPE cannot tell them apart.
#
# ── BATCH FN — THRESHOLD AND BREADTH ARE ON NO ROW ─────────────────────────
# **THRESHOLD and BREADTH were retired at FK going forward, and FN took them off
# the eight that still wore them** — the condition and the label together, so
# there is no longer a row in this table carrying either word. **The two words
# stay in `RUNE_SECONDARIES` deliberately**: the vocabulary is how the entries
# are DESCRIBED, and `check_fn` §2 asserts nothing uses them rather than the
# spelling being what makes it impossible. `check_ez` §0 and `check_fk` §2 hold
# the label half; `check_fn` §1 holds the payload half.
#
# ── BATCH HQ §2 — CONDITIONAL, THE SECONDARY FOR A GATED PAYLOAD (ruled) ──────
# **A CONDITIONAL rune's payload is gated on a condition, so it pays only while
# that condition holds — and FN's rule binds it: it pays more than the bare
# equivalent** (HP §5's relation, which `check_fn` §1b asserts). FN's two words were
# conditions on the hero's drafted tags and stay retired; CONDITIONAL is the word for
# ANY condition a payload carries — on who stands (the `heroes_…` keys, read as the
# fight runs), on a node he owns (`has_node`) or a card he holds (`owns_ability`).
# HP's three crest runes and Communion (JG §3) are the population, derived over every entry, live and
# retired: no other payload carries a `condition` of any kind. TRADEOFF and
# CONDITIONAL are the two secondaries a row may carry today.
#
# **THE SECONDARY IS NOT THE CONDITION AND MUST NOT BE READ AS ONE.** The
# condition lives in the payload, where `Talents.condition_met` reads it; this
# is the word that describes it, and the instruments alone read it — no screen
# shows a shape. They are asserted equal to each other by the gate rather than
# by one deriving the other, so a rune labelled with a gate whose payload
# carries no condition is a defect that can be caught, and so is a condition the
# label leaves out: for FN's two words that equality reads zero on both sides
# (`check_ez` §0), and for CONDITIONAL it is asked of every entry in the file
# (`check_fn` §1c).
const RUNE_SHAPES := {
	"deepening_hex": ["PASSIVE"],
	"standing_mark": ["PASSIVE"],
	"split_tongue": ["ABILITY"],
	"shared_ruin": ["PASSIVE"],
	"wide_rite": ["PASSIVE"],
	"open_wound": ["ABILITY", "TRADEOFF"],
	"standing_wall": ["PASSIVE"],
	"bracing_line": ["PASSIVE"],
	"split_shield": ["ABILITY"],
	"long_watch": ["PASSIVE"],
	"bared_plate": ["STAT", "TRADEOFF"],
	"keen_focus": ["PASSIVE"],
	"heavy_bolts": ["PASSIVE"],
	"ambush": ["ABILITY"],
	"wide_watch": ["PASSIVE"],
	# BATCH FO §2 — THE SHARED MARK replaces the Wide Watch, which is RETIRED
	# rather than deleted (the Melted Armor contract) and keeps its row here:
	# `RUNE_SHAPES` is keyed by id and a retired entry is still `config`- and
	# `build`-resolvable, so a saved run holding one still reads its shape.
	"shared_mark": ["PASSIVE"],
	"long_draw_press": ["ABILITY", "TRADEOFF"],
	"long_leash": ["PASSIVE"],
	"shared_hide": ["PASSIVE"],
	"answering_pack": ["PASSIVE"],
	"second_whistle": ["ABILITY"],
	"shared_scent": ["PASSIVE"],
	"bared_fang": ["STAT", "TRADEOFF"],
	# ── BATCH FK — THE EIGHT UNAUTHORED SPECS ──────────────────────────────
	# **NOT ONE THRESHOLD AND NOT ONE BREADTH, AND THAT IS A RULING RATHER THAN
	# A GAP.** The designer has retired both secondaries going forward: a gated
	# rune at a flat price is strictly worse than a bare one, and FJ measured
	# the constraints as unworkable besides (BREAK can never carry a threshold,
	# the Devout can never satisfy breadth, and a condition can be live at one
	# rung of the ladder and dead at the next). **TRADEOFF survives** — a cost
	# paired with a bigger upside is self-balancing and reads on the card — and
	# EIGHT of these carry one, against the four the first twenty-one had.
	#
	# **THE EIGHT ALREADY-SHIPPED GATED RUNES WERE NOT REPAIRED HERE — BATCH FN
	# TOOK THEM.** They were EIGHT and not six (four THRESHOLD, four BREADTH);
	# `check_fk.STILL_GATED` held the right list all along while eleven lines
	# across five files said six, and this was one of the eleven. Their rows
	# above now read `["PASSIVE"]` and carry no condition.
	"last_word": ["PASSIVE"],
	"blood_debt_rune": ["ABILITY", "TRADEOFF"],
	"butchers_bill": ["ABILITY"],
	"open_vein": ["PASSIVE"],
	"slaughterhouse_rune": ["PASSIVE"],
	"red_sacrament": ["PASSIVE"],
	"seared_veins": ["PASSIVE"],
	"pale_prey": ["PASSIVE"],
	"hunt_by_firelight": ["PASSIVE"],
	"overflowing_grace": ["PASSIVE"],
	"sanctified_ward": ["PASSIVE"],
	"blood_for_rage": ["PASSIVE"],
	"hold_the_breach": ["PASSIVE"],
	"long_fuse": ["PASSIVE"],
	"ashfall": ["ABILITY"],
	"chain_fire": ["ABILITY"],
	"ember_leap": ["PASSIVE"],
	"pyre_debt": ["PASSIVE", "TRADEOFF"],
	"second_winter": ["PASSIVE"],
	"killing_cold_fk": ["PASSIVE"],
	"glass_prison": ["ABILITY", "TRADEOFF"],
	"cold_snap_fk": ["ABILITY"],
	"deep_cold": ["PASSIVE"],
	"resonant_core_fk": ["PASSIVE"],
	"half_note": ["ABILITY"],
	"overtone": ["PASSIVE"],
	"dissonance": ["PASSIVE", "TRADEOFF"],
	"overflow": ["PASSIVE"],
	"whetstone": ["PASSIVE"],
	"mirror_guard": ["PASSIVE"],
	"open_line": ["ABILITY"],
	"long_blade": ["ABILITY"],
	"naked_blade": ["PASSIVE", "TRADEOFF"],
	"vigil": ["PASSIVE"],
	"open_hand_fk": ["ABILITY"],
	"long_watch_holy": ["PASSIVE"],
	"grace": ["ABILITY"],
	"martyr_fk": ["PASSIVE", "TRADEOFF"],
	"layered_aegis": ["ABILITY"],
	"deep_absorb": ["PASSIVE"],
	"fourth_stack": ["PASSIVE"],
	"bare_altar": ["PASSIVE", "TRADEOFF"],
	"long_poison": ["PASSIVE"],
	"second_barb": ["PASSIVE"],
	"full_board": ["ABILITY"],
	"carrion": ["ABILITY"],
	"thin_blood": ["PASSIVE", "TRADEOFF"],
	# ── BATCH HF — AS THE BRIEF LABELS THEM (PASSIVE; ABILITY → its card;
	# PASSIVE + TRADEOFF). Tusk and Bristle carried no label; it changes Summon
	# Companion, so it is an ABILITY rune, as the Second Whistle on the same card is.
	"abundance": ["PASSIVE"],
	"returned_burden": ["ABILITY"],
	"burning_ground": ["ABILITY"],
	"eleventh_hour": ["ABILITY"],
	"vow_of_silence": ["PASSIVE", "TRADEOFF"],
	"unravel": ["ABILITY"],
	"seeking_missiles": ["ABILITY"],
	"detonating_ward": ["ABILITY"],
	"clarity": ["PASSIVE"],
	"profligate": ["PASSIVE", "TRADEOFF"],
	"goading_roar": ["ABILITY"],
	"rending_blows": ["ABILITY"],
	"grudge": ["PASSIVE", "TRADEOFF"],
	"opportunist": ["ABILITY"],
	"tusk_and_bristle": ["ABILITY"],
	"engine_quarry_hunt": ["PASSIVE"],
	"engine_opening_strike": ["PASSIVE"],
	# BATCH HO §3 — THE CREST'S TWO. Each pays through a rule every hero already
	# passes and carries no gate: a condition on a flat-priced rune is FN's ruling,
	# and these two read the four without one (HL §4's test).
	"tithe": ["PASSIVE"],
	"breaking_tide": ["PASSIVE"],
	"fellowship": ["PASSIVE"],
	# BATCH HP §2 — A STAT ON EVERY HERO, WHILE THE FOUR STAND AS THE CONDITION SAYS.
	# BATCH HQ §2 — AND CONDITIONAL NAMES THE GATE: until HQ the vocabulary's gates were
	# the two retired tag conditions and TRADEOFF, and a condition on who stands was
	# none of them, so the three read `["STAT"]` with nothing to say they pay only
	# while their condition holds.
	"empty_pulpit": ["STAT", "CONDITIONAL"],
	"dead_air": ["STAT", "CONDITIONAL"],
	"dirge": ["STAT", "CONDITIONAL"],
	"communion": ["STAT", "CONDITIONAL"],
}

const RUNE_TYPES := ["ABILITY", "PASSIVE", "STAT"]
const RUNE_SECONDARIES := ["THRESHOLD", "BREADTH", "TRADEOFF", "CONDITIONAL"]


# A rune's shape: `[type]` or `[type, secondary...]`, `[]` for an id the table
# does not carry — the retired sixty-five and the generated TEMPLATE family.
# **THE ONE READER**, `rune_tags`'s own shape one table up.
static func rune_shape(id: String) -> Array:
	return RUNE_SHAPES.get(id, [])


# "PASSIVE · THRESHOLD", or "" — what a surface prints beside the tag line.
static func rune_shape_line(id: String) -> String:
	var t: Array = rune_shape(id)
	if t.is_empty():
		return ""
	var parts: Array = []
	for x in t:
		parts.append(String(x))
	return " · ".join(parts)


# A rune's tags: `[primary]` or `[primary, secondary]`, `[]` for an id the
# table does not carry (a generated TEMPLATE rune is not authored and has no
# row). **THE ONE READER**, same shape as `Classes.card_tags`.
static func rune_tags(id: String) -> Array:
	return RUNE_TAGS.get(id, [])


# ══ BATCH ES §4/§5 — WHAT A RUNE ASKS ABOUT ITS HOLDER ══════════════════════
#
# **THE READING MACHINERY, AND NOT ONE RUNE READS IT YET.** Rune CONTENT is
# written with the designer one rune at a time; these are the two SHAPES a
# clause comes through when one is, and they are here rather than in
# `Classes` because the vocabulary is the rune layer's: a threshold and a
# breadth test are what a rune asks, where a census is what a screen shows.
# The arithmetic underneath is `Classes.tag_count` / `Classes.tag_breadth`, so
# a clause and the surface that displays its state can never be two numbers.
#
# ── THEY TAKE THE NAME LIST, NOT THE MEMBER ────────────────────────────────
# `Run.loadout_ability_names(member)` is what a caller passes. **THAT IS A
# CONSTRAINT AND NOT A PREFERENCE**: this file is a `class_name` script and
# these are STATIC, and a static function cannot see an autoload — reaching
# `Run` from here is a compile error, found by running it rather than reasoned
# about. Splitting it this way is what keeps `run_state.gd` free of every tag
# word, which `check_ek` §3 asserts at ZERO for that file by name.
#
# ── WHAT THE LIST IS, AND WHY THAT SET ─────────────────────────────────────
# **EQUIPPED, NEVER OWNED.** A hero's POOL is everything he has drafted and
# nothing ever leaves it, so a threshold read off the pool turns on once, late,
# and never off again — a flat increment with a delay. His LOADOUT is what he
# carries, it is capped at 7-to-10, and he can bench and carry freely between
# fights. Counting it is what makes the loadout a lever: a player can swap to
# switch a rune on or off, which is the decision the whole shape exists for.
#
# **THE PROTECTED CORE IS IN THE COUNT**, because it is equipped — it is half
# to two thirds of the bar, `Run.ability_slots_used` counts it, and a census
# that skipped it would answer a question about the hero's cards with a number
# about only the swappable ones. **THE CONSEQUENCE IS MEASURED RATHER THAN LEFT
# TO BE DISCOVERED: the core kit ALONE already meets a 2+ threshold on BREAK for
# TEN of the twelve specs and on DEBUFF for SEVEN, while MARK is zero for all
# twelve and TEMPO reaches 1 on exactly one.** So a threshold's magnitude has to
# be chosen against the per-spec core baseline or it is on from the first fight
# and no swap can turn it off. `check_es` §4 PRINTS that table every battery
# run, so the day a core kit moves the baseline is re-measured, not re-assumed.
#
# ── WHERE THE COUNT IS COMPUTED, AND HOW OFTEN ─────────────────────────────
# **ON DEMAND, UNCACHED, AND THAT IS THE RIGHT SHAPE TODAY.** The census is one
# dictionary lookup per carried card — 7 to 10 of them — and its two callers are
# both SCREEN DRAWS (the loadout panel and the hero sheet), which run once per
# open and once per swap. There is nothing to invalidate, so there is no cache
# to go stale, which is the failure mode a cached count would add.
# **WHEN A RUNE FINALLY READS IT IN A FIGHT, THE PLACE IS THE SPAWN AND NOT THE
# STRIKE LOOP** — the loadout cannot change during a battle (benching is a map
# screen), so the count is a per-hero constant for the whole fight and belongs
# on the unit beside every other rune field. A per-hit recount would be 84
# multiplier terms' worth of work for a number that cannot move.


# **THE DEFAULT SHAPE: hold `need` or more equipped cards of a tag, get the
# effect.** Other shapes stay available per rune — this is the one a rune
# reaches for unless it wants otherwise.
static func tag_threshold_met(loadout_names: Array, tag: String, need: int) -> bool:
	return Classes.tag_count(loadout_names, tag) >= need


# **BATCH ES §5 — A SPLASH PAYS FOR BREADTH.** A normal rune pays for DEPTH in
# one tag; a splash pays for cards spanning `need` or more DIFFERENT tags. That
# is the inverse shape, and it is what gives the category an identity again now
# that the lanes it used to reach across are severed: TAGS are the thing to
# reach across, and a hero who is spread rather than deep is who it is for.
static func breadth_met(loadout_names: Array, need: int) -> bool:
	return Classes.tag_breadth(loadout_names) >= need


# ══ BATCH FN — THE TWO CONDITIONS STOOD HERE AND THEY ARE GONE ═════════════
#
# **EZ §0 built two loadout conditions — a THRESHOLD (at least half his drafted
# cards carry tag X) and a BREADTH (no tag holds more than a third) — and eight
# runes were authored against them. FK retired both secondaries going forward;
# FN took them off the eight that still wore them, and with the last payload
# gone the machinery had no reader left.** Removed here rather than left
# standing at zero callers: `threshold_met`, `breadth_met_fraction`,
# `drafted_names`, `loadout_condition_met`, `threshold_line`, `breadth_line`.
# `Classes.primary_tag_count` / `primary_tag_census` / `primary_tag_peak` were
# added at EZ to serve exactly these and went with them; `Classes.tag_count`,
# `tag_census` and `tag_breadth` are OLDER and stay, because `check_es` §4 reads
# them for the per-spec core-kit table it prints every battery.
#
# **THE REASON THE CONDITIONS WENT, RECORDED WHERE THEY LIVED.** At a flat 100g
# a gated rune is strictly WORSE than a bare one — the price does not fall to
# pay for the clause — and FJ measured the shapes as unworkable besides: BREAK
# can never carry a threshold (zero of 227 cards hold it as a PRIMARY), the
# Devout can never satisfy a breadth (his reachable pool holds two distinct
# primaries against a rule needing three), and a condition can be live at one
# rung of the ladder and dead at the next, because the denominator moves with
# the slot ladder. **FN measured what the eight were actually costing and two of
# them were nearly dead**: Heavy Bolts' MARK threshold is UNREACHABLE at a full
# seven-card bar, and the Wide Rite's breadth is unreachable at five and at
# seven. `docs/reports/FN.md` §1 carries the per-rune table.
#
# **WHAT IS STILL HERE AND WHY.** `tag_threshold_met` and `breadth_met` above
# are ES §4/§5's ABSOLUTE-count shapes over the whole bar, not EZ's fractions
# over the drafted half — a different question, never read by a rune, and read
# by `check_es` §4. **They are the door a future rune would come back through**,
# so the vocabulary the designer kept is the one that survived.
#
# **AND THE STATE THAT WAS ON THE SCREEN WENT WITH IT.** The hero sheet and the
# loadout panel each carried a `RUNE CONDITIONS` line showing where a hero stood
# against the fractions. With nothing reading them the line was a number that
# decided nothing, so both are gone; the `CARRIED BY TAG` census line above each
# of them is untouched, because the tags themselves are player-facing (EK) and
# are not conditions. `check_fn` §3 drives both screens for exactly that pair.


# The tag line as a surface renders it — "DEFENSE · RESOURCE", or "".
static func rune_tag_line(id: String) -> String:
	var t: Array = rune_tags(id)
	if t.is_empty():
		return ""
	var parts: Array = []
	for x in t:
		parts.append(String(x))
	return " · ".join(parts)


static func _load() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open(DATA_PATH, FileAccess.READ)
		_data = JSON.parse_string(f.get_as_text())
		# BATCH HP §1b — A PAYLOAD THE LIVE DOOR CANNOT FOLLOW IS REFUSED WHERE THE TABLE
		# LOADS, not at the spawn: an entry whose condition is read as the fight runs
		# and whose stat is consumed once is an authoring fault, and the first process
		# that reads this file says so (`Talents.live_refusal`, the one answer).
		# BATCH IJ §2 — A RUNE's WORDS READ THEIR FIGURES HERE, ONCE (`Classes.resolve_figures`: a
		# token names a constant or one of the entry's own fields, `{=@payload.stat.x}`).
		for rid0 in _data:
			var e: Dictionary = _data[rid0]
			if e.has("desc"):
				e["desc"] = Classes.resolve_figures(String(e["desc"]), e)
		for rid in _data:
			var why := Talents.live_refusal((_data[rid] as Dictionary).get("payload", {}))
			if why != "":
				push_error("data/runes.json: '%s' is refused — %s" % [rid, why])
	return _data


static func ids() -> Array:
	return _load().keys()


static func config(id: String) -> Dictionary:
	return _load().get(id, {})


# The hero's derivable kit, by display name: core kit + spec abilities +
# kit-override renames + EARNED abilities (Batch AH: six a run, from either
# pool). Do NOT skip the earned list — several runes attach to abilities a
# hero only has because it picked them.
#
# **BATCH EG §2 — THIS IS THE OWNERSHIP QUESTION AND IT READS THE POOL, WHICH
# IS WHY `bm_abilities` IS THE RIGHT FIELD AND NOTHING CHANGED HERE.**
# `Talents.ability_names` is this list, `Talents.owns_ability` is that list, and
# `Run.owned_ability_names` is that — and the three callers that matter are the
# draft's `draft_pool_left`, the boss award's `roll_spec_ability_offer` and its
# fallback. Every one of them is asking "may this hero be OFFERED that card",
# and the answer for a card he holds and has BENCHED is no. Reading the loadout
# here would re-offer a benched card as if it were new, which is the defect
# `owned_ability_names` exists to prevent, arriving through the new field.
# The one reader that wants the LOADOUT is `battle.gd`'s spawn, and it names
# `Run.equipped_ability_names` directly rather than going through here.
static func kit_names(member: Dictionary) -> Array:
	# BATCH GK — THE KIT IS THE ENGINES' AS WELL AS THE LINEAGE'S: an enabler
	# travels with its engine, so the opening kit is `Classes.opening_kit`'s
	# answer for what this hero holds, never the spec's alone.
	var names: Array = []
	for ab in Classes.opening_kit(String(member["key"]),
			String(member.get("spec", "")), held_engines(member), member.get("traded_in", [])):
		names.append(ab.display_name)
	for trophy in member.get("bm_abilities", []):
		names.append(String(trophy))
	return names


# The final shop/pouch name. **BATCH ES §1/§3 — IT IS THE AUTHORED NAME NOW.**
# It used to wear a tier prefix (Cracked / Polished / Radiant) or the Scarred
# one, and both of those vocabularies are retired. The function is KEPT rather
# than inlined at its eleven call sites because it is still the one place a
# rune's display name is built, which is what stops a second surface drawing it
# a different way (CK §1's rule).
static func display_name(entry: Dictionary) -> String:
	return String(entry["name"])


# BATCH ES §1 — THE SCOPE BAND, "universal" | "class", off the same string
# `_scope_ok` reads (HC §1 deleted the third band with the scope). **Since HE §4
# no surface shows it** — `RUNE_TINT`'s block above — and it is read only by
# the sim's worn-rune report and the instruments.
static func scope_band(scope: String) -> String:
	if scope.begins_with("class:"):
		return "class"
	if is_party_scope(scope):
		return "party"
	return "universal"


# ══ BATCH HK §4 — THE PARTY SCOPE: THE MACHINERY (HO §3 put two runes in it) ══
#
# **A PARTY RUNE IS CLASS-NEUTRAL AND IS WORN BY THE PARTY, NOT BY A HERO** (ruled):
# it has its own slot (`Run.PARTY_RUNE_SLOTS`, one, and the cap is that one
# constant), it takes no hero's slot, and its payload is applied to every HERO at
# the spawn through the same `Talents.apply_payload` every rune uses — the one
# party-level door this game has, because nothing in it reads the party as a
# whole (`docs/reports/HK.md` §4 is the census of what a party rune could read).
# **It drops, is sold and sits in the bag exactly as any other rune** (ruled: the
# same source), so it rolls for every hero — `_scope_ok` passes it for all of
# them — and a roll that asks several heroes dedupes it by id.
#
# **HK AUTHORED NONE (ruled), AND HO §3 AUTHORED THE FIRST.** HK built every door
# below over zero of them — the scope, the slot, the drop, the bag, the Peddler
# and the display — and `check_hk` still drives the whole path with a party rune
# built in the fixture and never written to the file. The runes the file holds
# are driven through the same doors, on the real screens, by `check_ho`.
const PARTY_SCOPE := "party"


static func is_party_scope(scope: String) -> bool:
	return scope == PARTY_SCOPE


# Whether a rune instance is a party rune. **Read off the data by id where the
# id resolves** (GS §3's reason for `shown_desc`: an instance rides the save),
# and off the instance only for one the data does not hold — a fixture's.
static func is_party_rune(rune: Dictionary) -> bool:
	var id := String(rune.get("id", ""))
	if id != "" and _load().has(id):
		return is_party_scope(String(config(id).get("scope", "")))
	return is_party_scope(String(rune.get("scope", "")))


# ══ BATCH HK §2 — WHOSE RUNE IT IS, NOW THAT FOUR CLASSES SHARE ONE BAG ═══════
#
# The class a rune is written for, by its code key ("warrior"), or "" for a party
# rune and a universal one. **It is what the bag names beside a rune and what
# decides who may wear it** — `Run.can_wear` asks `_scope_ok`, and this is the
# same string read for a screen. HE §4 took the scope's BAND off every surface
# because a hero only ever saw his own class's runes and the band told him
# nothing; **the bag holds all four classes' runes at once**, so naming the one a
# rune is for is the information the bag's window exists to give. It is the class's
# name, never a band word and never a band's tint.
static func rune_class(rune: Dictionary) -> String:
	var id := String(rune.get("id", ""))
	var scope := String(config(id).get("scope", "")) if id != "" and _load().has(id) \
		else String(rune.get("scope", ""))
	if scope.begins_with("class:"):
		return scope.trim_prefix("class:")
	return ""


# Whether this hero may WEAR `rune` in one of his own slots — an ordinary rune or
# an engine rune of his class (`_scope_ok`, the scope the offer reads). A party
# rune is worn by the party slot and never by a hero, so it is never his to wear.
# Whether a slot is FREE is the caller's question (`Run.rune_toggle_refusal`).
static func wearable_by(rune: Dictionary, member: Dictionary) -> bool:
	if is_party_rune(rune):
		return false
	var id := String(rune.get("id", ""))
	var scope := String(config(id).get("scope", "")) if id != "" and _load().has(id) \
		else String(rune.get("scope", "universal"))
	return _scope_ok({"scope": scope}, member)


# ══ BATCH HK §3 — WHAT A RUNE COSTS, READ LIVE AT ONE DOOR ═══════════════════
#
# **THE PRICE IS THE DATA'S, READ OFF THE ENTRY BY ID** — the Peddler's Buy and
# his offer to buy it back both ask here, so the two cannot disagree, and an
# instance built before a price moved (a save carries every rune it holds) sells
# at today's price rather than the day it was built (GS §3's rule for a rune's
# text, one field over). A generated stat stick, which the data does not hold,
# carries its own `price` (`TEMPLATE_PRICE`). **Every live rune is 150g since HK**
# (ruled, `check_ez` §0 asserts it); the retired keep their authored prices.
static func price_of(rune: Dictionary) -> int:
	var id := String(rune.get("id", ""))
	if id != "" and _load().has(id):
		return int(config(id).get("price", rune.get("price", 0)))
	return int(rune.get("price", 0))


# **`shown_scope` STOOD HERE (HC §1) AND WENT WITH THE BAND AT HE §4.** It was the
# one door the screens asked for a rune's band, reading the data by id so an
# instance cached before the re-scope could not go on saying `Spec` — GS §3's
# `shown_desc` reason, one field over. With no surface drawing a band it had no
# caller, so it is deleted rather than kept for one.


# **BATCH HC §1 — A RUNE ROLLS FOR EVERY HERO OF ITS CLASS.** The spec branch
# that stood here passed a `spec:` rune only for a matching LINEAGE, and a hero
# who took a spine or a rule engine at class selection has none — so every one
# of the sixty live ordinary runes was out of his reach (HA §1g). **It is
# deleted, not kept for a scope nothing carries**: a branch that still resolved
# `spec:` would be a scope read as a spec after the data stopped being one, the
# half-repair the brief names. What narrows a class rune to the hero who can use
# it is the three gates `eligible_ids` asks below, never the lineage. A stray
# `spec:` entry is refused here, and `test_runes` holds the data to the two bands
# so one cannot be authored in silence.
#
# **BATCH HK §4 — AND A THIRD SCOPE IS RULED: `party`.** A party rune is
# class-neutral, so it passes for every hero, which is what lets every roll door
# offer it (ruled: it drops from the same source as any other rune). It names no
# class and no lineage, so the refusal of a `spec:` entry below is untouched.
static func _scope_ok(entry: Dictionary, member: Dictionary) -> bool:
	var scope := String(entry.get("scope", "universal"))
	if scope == "universal":
		return true
	if is_party_scope(scope):
		return true
	if scope.begins_with("class:"):
		return scope.trim_prefix("class:") == String(member["key"])
	return false


# BATCH EO §3 — A RETIRED RUNE IS RETIRED THE WAY MELTED ARMOR IS RETIRED:
# KEPT, AND SAID TO BE KEPT.
#
# Twelve of the sixteen the charter emptied carry a `retired` string in
# `runes.json` naming WHAT IS LOST. The entry is not deleted: `config`, `build`
# and `display_name` all still resolve it, so a saved run holding one keeps
# working and a later batch can point something at it again — the same contract
# `data/glossary.json` gives Melted Armor, which `docs/text-audit.html` calls
# the most honest string in the game.
#
# **THE FILTER LIVES HERE BECAUSE THIS IS THE ONLY DOOR.** Both offer paths —
# `generate` above and `run_state.grant_rune` — reach the authored pool through
# `eligible_ids` and nothing else, so one `continue` retires a rune everywhere
# it could be offered without touching either caller.
#
# **BATCH FM §1 — AND BOTH CAN BE BLANKED BY IT NOW, DELIBERATELY.** This block
# used to end *"neither can be blanked: `generate` falls back to the generated
# stat family, and `grant_rune` falls back to `generate_rune`"*. The second half
# still holds and the first is what FM removed: with the family out of the offer
# `generate` returns `{}` on an exhausted pool, so `grant_rune`'s fallback lands
# on an empty too. **An empty offer is a ruled outcome, not a fault** — the
# authored pool is finite, so a hero who has seen what his gates let through has
# seen the pool. The four offer sites each say so (FM §2). *(FM wrote "every
# authored rune is spec-scoped and five per hero"; since HC §1 every one is
# class-scoped, and what a hero can be offered is his class's set less what the
# gates withhold — `docs/reports/HC.md` §3 counts it per class.)*
static func is_retired(id: String) -> bool:
	return String((_load().get(id, {}) as Dictionary).get("retired", "")) != ""


# ══ BATCH HR §0 — A RUNE THE GAME CANNOT PAY IS NOT OFFERED (ruled) ═════════════
#
# **WITHHELD AT THE ROLL, RULED AT HR AND LEFT OPEN AT HQ §5.** There is no reading
# where offering it is better: the player spends a drop, a slot or 150 gold on a rune
# that pays nothing. `_load` reports a refused entry and keeps it (HP §1b's contract:
# a retired-style kept entry, so a save holding one still resolves), and until HR the
# roll offered it like any other (HQ §1.5's first route). **The answer is
# `Talents.live_refusal`'s, the one door, asked of the entry as it stands** — so a
# fixture added to the table after it loaded is asked too. `eligible_ids` skips it,
# and so do the three lists that say why an offer came back short, so a refused rune
# is never named as one that waits on a card, an engine or the pet. **The spawn's
# refused tail stays** (`battle.gd`'s roll call), as the net for a rune already worn
# when a build began refusing it — a save carries the payload it was built with.
static func is_refused(entry: Dictionary) -> bool:
	return Talents.live_refusal(entry.get("payload", {})) != ""


# ══ BATCH GV — A RUNE THAT READS AN ENGINE IS OFFERED ONLY TO A HERO WHO HAS IT
#                EQUIPPED ════════════════════════════════════════════════════════
#
# **THE CARD GATE'S RULE, ONE LAYER OVER** (`Classes.ENGINE_READ`, GP): a rune
# that cannot pay without its engine is not offered to a hero whose engine slots
# do not hold it, because offering it is offering a rune that does nothing. *(A crest rune is on no row: a row is one
# hero's gate and the crest is worn by all four. Communion names a core and is offered with none slotted, JG §3.)*
#
# **THE POPULATION WAS DERIVED AT THE READ SITE AND DRIVEN, NOT TAKEN FROM A
# FIELD OR FROM FP's 43.** Every one of the sixty live ordinary runes had each
# payload field traced to every line that reads it, with the guard chain above
# that line and the callers' gates; `check_gv` §1 then drives each rune with its
# engine equipped and without, and a row is here only if the rune pays in the
# first arm and moves nothing in the second. **Three groups, and only the first
# is in this table** — the rest are named, with the reading that sorts them, in
# `docs/reports/GV.md` §1:
#   · CANNOT WORK WITHOUT THE ENGINE — the field is read only inside the engine's
#     block, or through a meter only the engine installs (Resonance, Mercy,
#     Focus, Ruin, Faith, Loyalty, the holds), or it modifies a card that is
#     itself refused without the engine — or, since HC §2, a card that only the
#     engine brings. **Gated: GV's 35 and HC's one (Layered Aegis), 36 — and
#     the seven RULED rows below (HE §1), 43 — and 42 since HF §6 took Long
#     Poison out (Snare Trap lays the Poison it reads in every Hunter's kit).**
#   · HALF-WORKS — Glass Prison still freezes a second body for a turn, Blood
#     Debt still bills the target. **NOT gated**, GP's reading. *(Killing Cold
#     stood here until HE §1, below.)*
#   · WORKS WITHOUT ONE, OR FEEDS ONE — a rune reading a card the class pool
#     offers, a companion Call the Wilds fields, or nothing at all. **NOT
#     gated.** *(The runes that read a status any card lays and the one that read
#     the stance stood here until HE §1.)*
#
# **BATCH HE §1 — SEVEN ROWS ARE THE DESIGNER'S RULING, NOT THE DERIVATION, AND
# EACH SAYS SO IN ITS OWN `ruled` FIELD.** Six read a status or a stance no class
# kit lays — Burn (Long Fuse), Chilled (Killing Cold, Deep Cold), his own Poison
# (Long Poison), the Defensive guard (Mirror Guard) and a bleedout
# (Slaughterhouse) — so HC found them offered to heroes who could not use them;
# **each is gated on the engine that authored what it reads**, and Bared Plate on
# Heavy Plating, because its price is Block chance and only that engine gives a
# Warrior Block to lose. *Gating on ANY source of the status — engine or drafted
# card — was weighed and rejected: more accurate, and a fourth gate for six runes.*
# A hero who drafts a status applier without the engine cannot use them; that
# is the accepted cost. **HF §6 TOOK LONG POISON BACK OUT**: HC's census missed that
# Snare Trap — every Hunter's kit card — lays the very Poison it reads when its
# snare springs, so the row withheld a rune every Hunter could use. Six rows stood;
# **LP §4 took Slaughterhouse to Bleed's gate** (`MECHANIC_READ`, below), and **LT took Long Fuse to Burn's**; four stand.
#
# **AND EACH READ SITE ASKS THE SAME ENGINE, SO A ROW HERE IS TRUE AT THE SEAT AS
# WELL AS AT THE OFFER.** A row sits out with its engine gone (`sits_out`, GX), and
# GX's sentence — *"Sits out of every fight while the … is not equipped"* — is
# true only because every row's read site refuses without the engine. None of
# these seven did: Long Fuse held a Burn a drafted Firestorm lit, Mirror Guard
# returned blows in a guard Feint reached. So each read site now asks the row's
# engine — no engine, no payout, and for Bared Plate no price either (GW §3's
# ruling: the cost is gated with the payout). **Bared Plate's +25% moved to a
# field of its own** (`rune_bared_plate_bd`, the same 0.25 read at the same line):
# `rune_bd_bonus` is also written by three RETIRED runes a saved run may still
# hold, and a gate on the shared field would have withheld theirs.
#
# **THE MAPPING, VERIFIED AT EACH READ SITE** (`docs/reports/HE.md` §1): four
# engines lay what their rows read — Flamewave (Overburn's enabler) lays Burn,
# Razor Ice (Permafrost's) lays Chilled, and Trapper's barb and on-hit package lay
# the Survivalist's Poison. **The Stances lay no guard** — a swap card does, and
# Guard Change is the Stances holder's since HD §1 — they are the engine the
# stance's numbers are read under. **Slaughterhouse was gated on the Berserker's
# engine here until LP §4**: at HE no engine laid a Bleed (Volley has laid a share
# since KB), and since LP a bleedout is a shared mechanic, so the rune is offered
# while someone here builds Bleed (`MECHANIC_READ`, the designer's *Build it,
# Bleed first*).
#
# **TWO OF THE ROWS ARE WORSE THAN NOTHING WITHOUT THEIR ENGINE**, which
# is a second reason for the row rather than the first: the Martyr's price (no
# heal but his own) and Thin Blood's (his poison stops biting) are read with no
# engine at all, while what each pays for is read only under it.
#
# **"HAS IT EQUIPPED", NEVER "OWNS IT".** The fight reads the equipped set
# (`held_engines`, the spawn's `engines`), and so do the card gate and a rune's
# `requires_ability` on an engine's enabler. *GV's second reason — that a hero was
# offered a spec rune only for his LINEAGE, so every hero who could be offered
# Deepening Hex owned the Rune of the Occultist and a gate on ownership would
# withhold nothing — went with the spec scope at HC §1.* A row is class-scoped
# now, so it reaches heroes who do not own its engine at all, and this table is
# what withholds it from them: **it is the whole of the narrowing a lineage used
# to do, and a second engine opens its runes** (`docs/reports/HC.md` §2).
const ENGINE_READ := {
	# OLD GODS — `_gain_ruin` returns at once with no Occultist equipped, and it
	# is the one door a Ruin stack is laid through (Transference only MOVES one).
	"deepening_hex": {"engine": "old_gods", "why": "moves the Ruin threshold; no Ruin is laid without the engine"},
	"standing_mark": {"engine": "old_gods", "why": "raises the Ruin draught's cap; the draught reads a living Occultist"},
	"shared_ruin": {"engine": "old_gods", "why": "a detonation's jump; `_detonate_ruin` returns with no Occultist"},
	"wide_rite": {"engine": "old_gods", "why": "adds a stack to the passive's mark; `_old_gods_mark` reads a living Occultist"},
	"open_wound": {"engine": "old_gods", "why": "Shadowrend marks every enemy through `_gain_ruin`; the decay reads Ruin"},
	# MERCY — the bar is installed at the spawn only for a holder, and Divine
	# Plea and Hymn of Hope are priced in it and refused against an absent bar.
	"vigil": {"engine": "mercy", "why": "pays a Mercy stack; no Mercy bar without the engine"},
	"open_hand_fk": {"engine": "mercy", "why": "widens Divine Plea, which costs 2 Mercy and is refused without the bar"},
	"long_watch_holy": {"engine": "mercy", "why": "carries the Mercy bar between fights; there is none to carry"},
	"grace": {"engine": "mercy", "why": "echoes Hymn of Hope, which costs 1 Mercy and is refused without the bar"},
	"martyr_fk": {"engine": "mercy", "why": "pays a Mercy stack when struck; its price (no heal but his own) reads no engine"},
	# CONVICTION — `_gain_faith` and the absorb's payout both read a living Devout.
	"deep_absorb": {"engine": "conviction", "why": "adds Faith to an absorb; `_gain_faith` returns with no Devout"},
	"fourth_stack": {"engine": "conviction", "why": "moves the Faith release; `_gain_faith` returns with no Devout"},
	"bare_altar": {"engine": "conviction", "why": "doubles an absorb's Faith; its price lands on Divine Shield, the engine's enabler"},
	# BATCH HC §2 — RE-SORTED FROM GV's CARD GROUP. Its `requires_ability` is Divine
	# Shield, which is in no pool, no boss pool and no kit: it is the engine's
	# ENABLER and travels with it, so the requirement was an engine gate that only
	# the ROLL asked. The cache's answer (`_engine_seated`) and the seat
	# (`sits_out`) ask this table and not the requirement, so a hero who unslots the
	# engine between a cache's drop and its answer was handed a rune that modifies
	# nothing, and one who unslots it while wearing the rune got no tell. A row here
	# is the same gate at all three doors; the roll withholds exactly what it did.
	"layered_aegis": {"engine": "conviction", "why": "adds to Divine Shield, the engine's enabler; the card leaves with the engine"},
	# OVERBURN — both ride `_overburn_refund`, whose first line refuses a hero
	# without the engine.
	"ember_leap": {"engine": "overburn", "why": "consumed fire leaps inside `_overburn_refund`, which refuses without the engine"},
	"pyre_debt": {"engine": "overburn", "why": "doubles the Overburn refund; the refund and its recoil both need the engine"},
	# PERMAFROST — a hold exists only while a Glacial Hold holder stands
	# (`_freeze_holds`); without one every freeze is ordinary ice.
	"second_winter": {"engine": "permafrost", "why": "reads a hold's release; nothing is held without the engine"},
	# RESONANCE — the meter is installed only for a holder, and `_gain_resonance`
	# refuses every source without it.
	"resonant_core_fk": {"engine": "resonance", "why": "carries Resonance between fights; there is none to carry"},
	"half_note": {"engine": "resonance", "why": "Arcane Bolt keeps more Resonance; the bolt is refused without the meter"},
	"overtone": {"engine": "resonance", "why": "doubles a Resonance build; `_gain_resonance` refuses without the engine"},
	"dissonance": {"engine": "resonance", "why": "doubles the Resonance curve; the curve is zero without the meter"},
	"overflow": {"engine": "resonance", "why": "a crit builds more Resonance; `_gain_resonance` refuses without the engine"},
	# BLOOD FRENZY — every caller of `frenzy_bonus()` that uses its return is
	# inside the engine's block (Unslaked's row in `Classes.ENGINE_READ`).
	"open_vein": {"engine": "bloodrage", "why": "doubles Blood Frenzy's Rage term; the band is read only under the engine"},
	# HEAVY PLATING — both are read inside the plating block.
	"standing_wall": {"engine": "heavy_plating", "why": "halves the plating reset on a block; the climb is the engine's"},
	"bracing_line": {"engine": "heavy_plating", "why": "reads the plating level; the holder must have the engine"},
	# SEASONED FIGHTER — the stance's numbers are read only under the engine; a
	# stance itself is every Warrior's, and the rune that reads only the stance
	# (Mirror Guard) was not here until the designer ruled it the Stances holder's
	# (HE §1, below with the other six).
	"whetstone": {"engine": "seasoned", "why": "grows the Aggressive term; the stance's numbers are read only under the engine"},
	"naked_blade": {"engine": "seasoned", "why": "doubles both stances' terms; read only under the engine"},
	# PACK BOND — `_gain_loyalty` returns at once without the engine, so a
	# companion from Call the Wilds stands at the Loyalty it arrived with.
	"long_leash": {"engine": "pack", "why": "moves the Loyalty conversion point; Loyalty does not grow without the engine"},
	"shared_scent": {"engine": "pack", "why": "carries a fallen companion's Loyalty; Loyalty does not grow without the engine"},
	# LETHAL AIM — Focus is installed only for a holder, and both
	# `_sharpshooter_focus` call sites sit inside the engine's block.
	"keen_focus": {"engine": "lethal_aim", "why": "a switch halves Focus; there is no Focus without the engine"},
	"heavy_bolts": {"engine": "lethal_aim", "why": "moves the Focus conversion point; there is no Focus without the engine"},
	"ambush": {"engine": "lethal_aim", "why": "Called Volley scales with Focus; there is no Focus without the engine"},
	"shared_mark": {"engine": "lethal_aim", "why": "an ally's blow pays Focus; there is no Focus without the engine"},
	"long_draw_press": {"engine": "lethal_aim", "why": "a press more on his sequence; the sequence is the engine's"},
	# TRAPPER — the barb is read inside the engine's block on the struck hero.
	"second_barb": {"engine": "trapper", "why": "a second barb on the counter-hit; the barb is the engine's"},
	"thin_blood": {"engine": "trapper", "why": "a barb on every strike; its price (poison stops biting) reads no engine"},
	# ── BATCH HE §1 — RULED, NOT DERIVED: the header's last three paragraphs. ──
	# BATCH LT — LONG FUSE's RULED ROW IS GONE (Slaughterhouse's way at LP): Burn is a shared mechanic since LT, and the rune
	# holds the clock of every enemy's Burn whoever lit it, so it is gated on someone here building Burn (`MECHANIC_READ`).
	"killing_cold_fk": {"engine": "permafrost", "ruled": "HE §1",
		"why": "bills an enemy at maximum Chill; Chilled is the Cryomancer's, laid by his engine's Razor Ice, and the bill asks the engine"},
	"deep_cold": {"engine": "permafrost", "ruled": "HE §1",
		"why": "uncaps the Chilled he lays; Chilled is the Cryomancer's, laid by his engine's Razor Ice, and the stamp asks the engine"},
	# BATCH HF §6 — LONG POISON'S RULED ROW (HE §1) IS GONE. HE gated it because HC
	# found no class kit laying Poison; **Snare Trap is in every Hunter's kit, and its
	# spring lays Poison 4 through the same `_apply_poison` with the Hunter as its
	# source** — the status this rune reads, not a different one. HC's census cast
	# each card once onto a clean enemy and a snare springs only when the enemy
	# next acts, so the census could not see it. The rune works for every Hunter;
	# it is un-gated, and its read site stops asking Trapper.
	"mirror_guard": {"engine": "seasoned", "ruled": "HE §1",
		"why": "returns blows in the Defensive guard; the stance's numbers are the Stances holder's, and the return asks the engine"},
	# BATCH LP §4 — THE SLAUGHTERHOUSE's RULED ROW IS GONE: it reads a bleedout, and since LP a rune that reads a SHARED MECHANIC
	# is gated on someone here building it (`MECHANIC_READ`, the designer's *Build it, Bleed first*), not on its own hero's engine.
	"bared_plate": {"engine": "heavy_plating", "ruled": "HE §1",
		"why": "trades Block for Break damage; only Heavy Plating gives a Warrior Block to lose, and the price and the payout both ask it"},
}


# Whether a row is the designer's ruling rather than the derivation's finding
# (BATCH HE §1) — `Classes.engine_read_ruled`'s question one layer up.
# `offerable` and `sits_out` gate both kinds the same way; only the instruments
# that DERIVE the table need to tell them apart.
static func engine_read_ruled(id: String) -> String:
	return String((ENGINE_READ.get(id, {}) as Dictionary).get("ruled", ""))


# The engine a rune reads, or "" for a rune that reads none. **THE ONE ANSWER**,
# so the offer, the re-ask at a cache's answer and `check_gv` cannot disagree.
static func engine_read(id: String) -> String:
	return String((ENGINE_READ.get(id, {}) as Dictionary).get("engine", ""))


# Whether a hero whose EQUIPPED engines are `engines` may be offered rune `id`.
# A rune reading no engine always may; one reading an engine only with it
# equipped. **BATCH HB — AND ONE THAT NEEDS A COMPANION ONLY WHILE HE FIELDS ONE**
# (`COMPANION_READ` below): withheld from a hero who has dismissed the pet.
static func offerable(id: String, engines: Array) -> bool:
	var e := engine_read(id)
	if e != "" and not engines.has(e):
		return false
	return not (reads_companion(id) and Classes.dismisses_pet(engines))


# ══ BATCH HB §3/§4 — A RUNE THAT NEEDS A COMPANION ═══════════════════════════
#
# **`Classes.COMPANION_READ`'s question one layer up, and the same negative.**
# Every Hunter but the Sharpshooter fields a companion from his class kit since
# HB, so a rune that reads only A COMPANION is no longer gated on Pack Bond — and
# none of these ever was (GV sorted the three below that read a companion alone
# into its CARD group: *a companion, which Call the Wilds fields with no engine*).
# The two that read the BOND are `ENGINE_READ`'s PACK rows above and stay gated
# on Pack Bond; they need a companion as well, so they are here too. **The
# Sharpshooter fields none**, so every row is withheld from a hero holding the
# engine that dismisses the pet, and one he already wears SITS OUT (`sits_out`,
# GX's rule) — its payload still applied at the spawn, and nothing to pay it
# into.
#
# **DERIVED AT THE READ SITE** (`docs/reports/HB.md` §3): every field each of
# the six writes traced to the lines that read it — the companion's blow
# (`_companion_hit`), its arrival (`_do_summon`), its death (`_on_beast_death`),
# the guard that hands it the Hunter's lethal blow (`_deepest_bond`), and the
# bond's split point — and every one of those lines sits in a companion's own
# path. The spec's four other companion runes are retired (ET §1).
const COMPANION_READ := {
	"shared_hide": {"why": "the companion's blows read the buffs it wears; there is no companion to strike"},
	"bared_fang": {"why": "+30% to the companion's blows, paid in its heals; there is no companion"},
	"answering_pack": {"why": "the deepest bond takes the lethal blow; there is no companion to take it"},
	"second_whistle": {"why": "a summoned companion arrives holding 3 Loyalty; nothing is summoned"},
	"long_leash": {"why": "moves the companion's Loyalty split point; there is no companion to hold Loyalty"},
	"shared_scent": {"why": "carries a fallen companion's Loyalty to the next; none falls and none is called"},
	# BATCH HF §4 — TUSK AND BRISTLE adds Aper to Summon Companion, a card the one
	# Hunter who dismisses the pet does not hold; HB's pet gate is what withholds it
	# from him, and a copy he already wears sits out beside his engine (GX's tell).
	"tusk_and_bristle": {"why": "adds a fourth companion to Summon Companion; there is no companion to call"},
}


# Whether rune `id` cannot pay without a companion on the field. THE ONE ANSWER
# for an ORDINARY rune — the offer asks it, so a row is withheld from a hero who
# has dismissed the pet.
static func reads_companion(id: String) -> bool:
	return COMPANION_READ.has(id)


# **BATCH HC §5 — AND FOR ANY RUNE, AN ENGINE RUNE INCLUDED.** An engine rune whose
# engine needs a companion (`Classes.engine_needs_pet`: Pack Bond) is dead beside a
# dismisser, and the designer ruled that pairing LEGAL AND VISIBLE — so it is not
# a `COMPANION_READ` row, which the OFFER reads, and the Rune of the Beastmaster is
# still offered to a Lethal Aim holder. It is asked only where a rune already HELD
# is shown: `sits_out` below and the one sentence (`Run.rune_sits_out_note`).
static func needs_companion(id: String) -> bool:
	if reads_companion(id):
		return true
	return Classes.engine_needs_pet(String(config(id).get("engine", "")))


# ══ BATCH GX — A RUNE ALREADY IN A SLOT, WITH ITS ENGINE OUT ════════════════
#
# **THE SAME QUESTION AS `offerable`, ASKED OF A RUNE HE ALREADY HOLDS**, and it
# goes through `engine_read` for the reason that function is THE ONE ANSWER: a
# rune the offer withholds and a rune the pouch says is sitting out must be the
# same rune, and two predicates deriving the engine separately is how they come
# apart. GV gated the OFFER; a rune bought while the engine was slotted is
# already past that door, and unequipping the engine afterwards leaves it in one
# of the three ordinary slots paying nothing.
#
# **GT's RULE, ONE LAYER UP** (`Classes.sits_out`, which this mirrors clause for
# clause): the rune is NOT taken away, NOT unequipped and NOT retired — its
# payload is still applied at the spawn exactly as before, and every read site
# inside it still refuses for want of the engine. **This function changes
# nothing about what a rune does; it is what the screens ask so they can say
# so.** Re-slot the engine and the rune pays again, because nothing was moved.
#
# **BATCH HC §5 — AND AN ENGINE RUNE THAT NEEDS THE PET SITS OUT BESIDE THE ONE
# THAT DISMISSES IT** (`needs_companion`): the Rune of the Beastmaster slotted beside
# the Rune of the Sharpshooter. Ruled legal and visible, so nothing is written and
# nothing is withheld; the same four surfaces say so with the same sentence.
static func sits_out(id: String, engines: Array, worn: Array = [], builds: Variant = null) -> bool:
	var e := engine_read(id)
	if e != "" and not engines.has(e):
		return true
	# BATCH LP §4 — AND A RUNE THAT FEEDS ON A MECHANIC NOBODY HERE BUILDS.
	if builds != null and not mechanic_ok(id, builds):
		return true
	if cancelled_by(id, worn) != "":
		return true
	return needs_companion(id) and Classes.dismisses_pet(engines)


# ══ BATCH HF §5 — A RUNE ANOTHER RUNE HE WEARS CANCELS ══════════════════════
#
# **VOW OF SILENCE AND BURNING GROUND.** The vow says he deals no damage, and the
# burn is all Burning Ground does — the only damage a Cleric's kit can deal — so a
# Cleric wearing both has wasted one. **A BAD PAIRING IS MADE VISIBLE, NOT A TRAP**
# (the designer's ruling, the one that marked Pack Bond as sitting out beside
# Lethal Aim, HC §5): both are still offered, bought and worn, and the one that
# pays nothing SITS OUT with GX's sentence on GX's four surfaces. Its read site
# refuses too (`battle._burning_ground_tick`), so the sentence is true.
#
# **KEYED TO WHAT HE WEARS, NOT TO WHAT HE OWNS**: `worn` is the ids of the
# ordinary runes he has equipped — a Vow of Silence in the pouch and off his
# slots forbids nothing. A table rather than a clause, so the next pair the
# designer rules is a row.
const CANCELLED_BY := {
	"burning_ground": "vow_of_silence",
	# BATCH LV — and the blow is all Sanctified Ward does (`battle._sanctified_ward` refuses it too).
	"sanctified_ward": "vow_of_silence",
}


# The id of the worn rune that cancels `id`, or "" — THE ONE ANSWER, asked by
# `sits_out` and by the sentence (`Run.rune_sits_out_note`).
static func cancelled_by(id: String, worn: Array) -> String:
	var c := String(CANCELLED_BY.get(id, ""))
	if c != "" and worn.has(c):
		return c
	return ""


# ══ BATCH LP §4 — A RUNE THAT FEEDS ON A SHARED MECHANIC: OFFERED WHILE SOMEONE HERE BUILDS IT ═════════════════════
#
# **HE §1 OVERTURNED IN PART (the designer's *Build it, Bleed first*, on a proposal that named it).** HE §1 gated a rune that
# reads a status on the ENGINE that authored it, and weighed and rejected gating it on any source of the status. For a SHARED
# MECHANIC that is turned round: the point is that another hero builds it, so a rune that feeds on Bleed is offered while
# someone here has a card or a core rune EQUIPPED that builds Bleed (`Classes.MECHANIC_CARDS` and `MECHANIC_ENGINES`, read
# through `Run.party_builds`). HE §1's engine gate stands for every other rune.
#
# **ASKED AT EVERY DOOR, AS THE ENGINE GATE IS**: the roll (`eligible_ids`), a queued cache's answer (`Run._engine_seated`) and
# the seat (`sits_out`, GX's rule: a worn one sits out with a sentence, and its read sites refuse) — because a lineage's opening
# cards leave with its engine (`Classes.opening_kit`), so what a hero has equipped that builds Bleed can shrink. **A caller that
# passes no builds (`null`) is not asked** — the instruments that census the pool by class; every door of the game passes them.
const MECHANIC_READ := {
	"slaughterhouse_rune": {"mechanic": "bleed", "why": "a bleedout buys the Warrior an action"},
	"red_sacrament": {"mechanic": "bleed", "why": "a bleedout mends every hero"},
	"seared_veins": {"mechanic": "bleed", "why": "the Mage's Burn reads the body's Bleed meter"},
	"pale_prey": {"mechanic": "bleed", "why": "the crit reads Blood Loss, which only a bleedout lays"},
	# BATCH LT — BURN's one payoff rune today: it stops every enemy's Burn counting down, whoever lit it.
	"long_fuse": {"mechanic": "burn", "why": "holds the clock of every Burn on the enemies, whoever lit it"},
	# feat/shared-mechanics — the payoff runes of the other six that no engine already gates.
	"long_poison": {"mechanic": "poison", "why": "the Hunter's Poison never runs out"},
	"detonating_ward": {"mechanic": "ward", "why": "Nexus Ward's absorb is dealt back when it ends"},
	"burning_ground": {"mechanic": "renewal", "why": "Consecration's ground also burns the enemies"},
	# BATCH LV
	"hunt_by_firelight": {"mechanic": "burn", "why": "the crit reads a Burn on the enemy, whoever lit it"},
	"overflowing_grace": {"mechanic": "renewal", "why": "a Renewal's overflow becomes a ward"},
	"sanctified_ward": {"mechanic": "ward", "why": "a ward an enemy breaks is answered in holy damage"},
}

# ══ feat/shared-mechanics — EVERY RUNE's MECHANICS, FOR THE ACCESS GATE AND THE REPORT ═══════════════════════════════
#
# What each live rune builds or feeds on among the eight, read off its words and its read site (`docs/reports/LU.md` §2):
# `MECHANIC_READ` above is the payoff half that the builder gate asks; this is the whole, which the ACCESS gate asks
# (`access_ok`): a hero is never offered a rune for a mechanic his class has no access to (the design's *no access*). A core
# rune's mechanics are its engine's (`Classes.MECHANIC_ENGINES`, `MECHANIC_ENGINE_FEEDS`), read in `rune_mechanics`.
const MECHANIC_RUNES := {
	"slaughterhouse_rune": {"feeds": ["bleed"]}, "red_sacrament": {"feeds": ["bleed"]},
	"seared_veins": {"feeds": ["bleed", "burn"]}, "pale_prey": {"builds": ["crit"], "feeds": ["bleed"]},
	"butchers_bill": {"builds": ["multihit"], "feeds": ["bleed"]},
	"long_fuse": {"feeds": ["burn"]}, "ember_leap": {"feeds": ["burn"]}, "pyre_debt": {"feeds": ["burn"]},
	"chain_fire": {"feeds": ["burn"]}, "ashfall": {"builds": ["ward"], "feeds": ["burn"]},
	"long_poison": {"feeds": ["poison"]}, "thin_blood": {"builds": ["poison"]}, "second_barb": {"builds": ["poison"]},
	"heavy_bolts": {"feeds": ["crit"]}, "overflow": {"feeds": ["crit"]},
	"seeking_missiles": {"builds": ["multihit"]},
	"mirror_guard": {"builds": ["retaliation"]},
	"abundance": {"builds": ["ward"]}, "layered_aegis": {"builds": ["ward"]}, "detonating_ward": {"feeds": ["ward"]},
	"deep_absorb": {"feeds": ["ward"]}, "bare_altar": {"feeds": ["ward"]},
	"grace": {"builds": ["renewal"]}, "burning_ground": {"feeds": ["renewal"]},
	# BATCH LV (Blood for Rage, Hold the Breach and the crest Breaking Tide feed on Break alone, which is never gated)
	"hunt_by_firelight": {"builds": ["crit"], "feeds": ["burn"]},
	"overflowing_grace": {"builds": ["ward"], "feeds": ["renewal"]},
	"sanctified_ward": {"builds": ["retaliation"], "feeds": ["ward"]},
}


# The mechanics among the eight rune `id` builds or feeds on: its row, its payoff row, and a core rune's engine's.
static func rune_mechanics(id: String) -> Array:
	var row: Dictionary = MECHANIC_RUNES.get(id, {})
	var got: Array = (row.get("builds", []) as Array) + (row.get("feeds", []) as Array)
	var m0 := mechanic_read(id)
	if m0 != "":
		got.append(m0)
	var eng := String(_load().get(id, {}).get("engine", ""))
	if eng != "":
		got += Classes.engine_builds(eng) + (Classes.MECHANIC_ENGINE_FEEDS.get(eng, []) as Array)
	var out: Array = []
	for m in Classes.MECHANICS:
		if got.has(m) and Classes.MECHANIC_KINDS.has(m):
			out.append(m)
	return out


# The class a rune is for: its `class:` scope, else the hero's who would take it.
static func access_class(id: String, member_key := "") -> String:
	var scope := String(_load().get(id, {}).get("scope", "universal"))
	return scope.trim_prefix("class:") if scope.begins_with("class:") else member_key


# **THE ACCESS GATE FOR A RUNE**: whether `id` may be offered to a hero of class `member_key` — no mechanic it FEEDS ON lies
# outside that class's access (no access means no payoffs, the designer, 23 Dec: Red Sacrament and Seared Veins stay held back;
# the Rune of the Ambusher, which only builds Multi-hit, is offered and counts toward nothing). A party rune is the party's, and
# every party holds all four classes.
static func access_ok(id: String, member_key: String) -> bool:
	if is_party_scope(String(_load().get(id, {}).get("scope", "universal"))):
		return true
	return Classes.out_of_access(access_class(id, member_key), rune_feeds(id)).is_empty()


# The mechanics among the eight rune `id` feeds on: its row's feeds, its payoff row, and a core rune's engine's feeds.
static func rune_feeds(id: String) -> Array:
	var got: Array = ((MECHANIC_RUNES.get(id, {}) as Dictionary).get("feeds", []) as Array).duplicate()
	var m0 := mechanic_read(id)
	if m0 != "":
		got.append(m0)
	var eng := String(_load().get(id, {}).get("engine", ""))
	if eng != "":
		got += (Classes.MECHANIC_ENGINE_FEEDS.get(eng, []) as Array)
	return Classes.MECHANICS.keys().filter(func(m): return got.has(m) and Classes.MECHANIC_KINDS.has(m))


# The shared mechanic rune `id` feeds on, or "" — THE ONE ANSWER.
static func mechanic_read(id: String) -> String:
	return String((MECHANIC_READ.get(id, {}) as Dictionary).get("mechanic", ""))


# Whether rune `id` may be offered, or pays, where `builds` is what someone here builds: a rune that feeds on nothing always.
# BATCH LT — a mechanic in `Classes.MECHANIC_ALWAYS` (Break: every attack builds it) never withholds its rune.
static func mechanic_ok(id: String, builds: Array) -> bool:
	var m := mechanic_read(id)
	return m == "" or builds.has(m) or Classes.MECHANIC_ALWAYS.has(m)


# The mechanics core rune `id` builds — its engine's (`Classes.MECHANIC_ENGINES`: Volley's Bleed) — or [].
static func mechanic_builds(id: String) -> Array:
	var e: Dictionary = _load().get(id, {})
	return Classes.engine_builds(String(e.get("engine", "")))


# The runes left for this member that the mechanic gate alone withholds — what the empty offer's clause and the cache's note name.
static func locked_by_mechanic(member: Dictionary, held: Array, builds: Array) -> Array:
	var equipped := held_engines(member)
	var owned := owned_names(member, held)
	var out: Array = []
	var data := _load()
	for id in data:
		var e: Dictionary = data[id]
		if String(e.get("retired", "")) != "" or is_refused(e) or not _scope_ok(e, member):
			continue
		if owned.has(display_name(e)):
			continue
		if offerable(String(id), equipped) and not mechanic_ok(String(id), builds):
			out.append(id)
	return out


# The mechanics, by name, that the runes `ids` wait on — "Bleed".
# BATCH LT — in `Classes.MECHANICS`' order (Bleed, Burn, Break), whatever order the runes come in.
static func mechanics_waited_on(ids: Array) -> String:
	var waited: Array = []
	for id in ids:
		var m := mechanic_read(String(id))
		if m != "" and not waited.has(m):
			waited.append(m)
	var names: Array = []
	for m2 in Classes.MECHANICS:
		if waited.has(m2):
			names.append(String(Classes.MECHANICS[m2]))
	for m3 in waited:
		if not Classes.MECHANICS.has(m3):
			names.append(String(m3))
	return " or ".join(names)


# Authored entries this member may roll, excluding names already in their pouch
# and every retired entry.
#
# **BATCH ES §1 — THE `rarity_key` PARAMETER IS GONE AND SO IS THE FILTER IT
# FED.** Every caller passed either a tier or "" (any), and with the tiers
# retired only the second reading survives; the signature drops the argument
# rather than keeping a parameter that can only be given one value, because a
# vestigial parameter is a place a later batch re-invents a tier. Its four
# callers — `generate`, `grant_rune`, `_start_rune_pool` and this file's own
# fallback — all passed "".
# **feat/party-picks — `waiting`**: true returns instead the runes the offer gate holds back ONLY for a core the hero does
# not wear, or (feat/shared-mechanics, the designer, 23 Dec) only for a builder nobody here seats (every other door passes),
# which a party pick may offer labelled: `Needs: <core> core`, `Needs: a <mechanic> builder`.
static func eligible_ids(member: Dictionary, owned_names: Array, builds: Variant = null, waiting := false) -> Array:
	var kit := kit_names(member)
	var out: Array = []
	var data := _load()
	# BATCH GK — an engine rune the hero already holds, slotted or not, is his:
	# it lives in `member["engines"]`, which the pouch names above never see.
	var held_ids: Array = []
	for r in member.get("engines", []):
		held_ids.append(String((r as Dictionary).get("id", "")))
	# BATCH GV — the engines his slots hold, read once: the gate below asks it
	# per entry, and it is the set the fight itself will read.
	var equipped := held_engines(member)
	for id in data:
		var e: Dictionary = data[id]
		if String(e.get("retired", "")) != "":
			continue
		# BATCH HR §0 — A RUNE THE GAME CANNOT PAY IS NOT OFFERED (ruled; `is_refused`).
		if is_refused(e):
			continue
		if not _scope_ok(e, member):
			continue
		if held_ids.has(String(id)):
			continue
		var req := String(e.get("requires_ability", ""))
		if req != "" and not kit.has(req):
			continue
		# BATCH GV — A RUNE THAT READS AN ENGINE HE HAS NOT EQUIPPED IS NOT ROLLED.
		# BATCH LP §4 — A RUNE THAT FEEDS ON A MECHANIC NOBODY HERE BUILDS IS NOT ROLLED.
		# feat/shared-mechanics (the designer, 23 Dec) — `waiting` takes both: the runes held back only for a core he does not
		# wear, or only for a builder nobody here seats, which a party pick offers labelled (`Run.party_pick_waits_label`).
		var eng_ok := offerable(String(id), equipped)
		var mech_ok := builds == null or mechanic_ok(String(id), builds)
		if waiting:
			if eng_ok and mech_ok:
				continue
			if not eng_ok and (not _engine_withheld(String(id), equipped) \
					or (reads_companion(String(id)) and Classes.dismisses_pet(equipped))):
				continue
		elif not eng_ok or not mech_ok:
			continue
		# feat/shared-mechanics — A RUNE FOR A MECHANIC HIS CLASS HAS NO ACCESS TO IS NEVER ROLLED, whoever asks.
		if not access_ok(String(id), String(member.get("key", ""))):
			continue
		if owned_names.has(display_name(e)):
			continue
		out.append(id)
	return out


# ══ BATCH FM §2 — WHY AN OFFER CAME BACK EMPTY, ASKED IN ONE PLACE ══════════
#
# **FOUR SITES HAVE TO SAY THE SENTENCE AND THERE IS ONE SENTENCE.** With the
# generated family out of the offer an empty draw is a ruled outcome, and CO
# §3's rule binds it: a refusal with no reason reads as a bug. The reason is
# derived here rather than written four times, so the Peddler, the elite cache,
# the bargain and the event verb cannot drift into telling the player three
# different things about one state.
#
# **AND THERE ARE GENUINELY TWO CAUSES, WHICH IS WHY THIS IS NOT A CONSTANT.**
# Measured at FM §2 over all twelve specs: a hero who has drafted nothing
# reaches **3 to 6** of his spec's authored runes, not all of them — SEVENTEEN
# live entries carry `requires_ability`, and eight of those name a DRAFT card
# rather than core kit. The Pyromancer's Ashfall waits on Funeral Pyre and his
# Chain Fire on Firedraw, so he opens a run able to roll THREE of five. **His
# pool deepens as he EARNS abilities** (`kit_names` reads `bm_abilities`, which
# is where a drafted card AND a boss trophy both land), so "he has seen them
# all" would be a LIE told to a hero with two runes still waiting behind cards.
# The two states get two sentences, and the second one is actionable.
#
# **THE WORD IS "EARNED" AND NOT "DRAFTED", FOR TWO REASONS.** `bm_abilities`
# holds boss trophies as well as drafted cards, so "earned" is the more accurate
# of the two — and `check_fh` §3 asserts the Peddler's screen carries no
# `"draft"`, FD's defect, on a bare SUBSTRING that "drafted" satisfies. The
# needle is coarser than the defect it guards and that is recorded at FM §6
# rather than loosened; the wording here was wrong on its own terms anyway.
#
# The filter chain below is `eligible_ids`' own with the `requires_ability`
# clause INVERTED — the exact complement, so a rune cannot be missing from both
# lists or present in both.
# The member's pouch by display name — the array `eligible_ids` takes as its
# second argument. Four sites built it inline; one is enough.
#
# **BATCH HK §2 — AND WHAT THE PARTY HOLDS BESIDE IT.** `held` is every rune the
# party holds that is not on this hero (`Run.party_rune_names`: the bag, the party
# slot, a drop waiting for its row with no room, every hero's worn runes and engines).
# A static function here cannot see the `Run` autoload, so the caller passes it;
# the default is empty, which is the pre-HK reading, byte for byte.
static func owned_names(member: Dictionary, held: Array = []) -> Array:
	var out: Array = []
	for r in member.get("runes", []):
		out.append(String(r["name"]))
	for nm in held:
		if not out.has(String(nm)):
			out.append(String(nm))
	return out


# **THE ONE QUESTION ALL FOUR OFFER SITES ASK BEFORE THEY DRAW.** "Is there a
# rune left for this hero" — the pouch and the kit both read, so it is the same
# test `generate` itself applies rather than a second opinion about it.
static func pool_empty_for(member: Dictionary, held: Array = [], builds: Variant = null) -> bool:
	return eligible_ids(member, owned_names(member, held), builds).is_empty()


static func locked_by_kit(member: Dictionary, held: Array = []) -> Array:
	var kit := kit_names(member)
	var owned := owned_names(member, held)
	var out: Array = []
	var data := _load()
	for id in data:
		var e: Dictionary = data[id]
		if String(e.get("retired", "")) != "":
			continue
		if is_refused(e):
			continue  # HR §0 — never offered, so it waits on nothing
		if not _scope_ok(e, member):
			continue
		if owned.has(display_name(e)):
			continue
		var req := String(e.get("requires_ability", ""))
		if req != "" and not kit.has(req):
			out.append(id)
	return out


# **BATCH GV — THE THIRD CAUSE, AND ITS OWN LIST.** A rune in the hero's scope,
# not owned and not retired, that reads an engine his slots do not hold — kit or
# no kit, because equipping the engine is necessary for it either way. This is
# NOT the complement of `eligible_ids` the way `locked_by_kit` is: a rune can be
# on both lists (Half Note waits on Arcane Bolt AND on Resonance), and the
# sentence below says so rather than naming only one of the two.
static func locked_by_engine(member: Dictionary, held: Array = []) -> Array:
	var equipped := held_engines(member)
	var owned := owned_names(member, held)
	var out: Array = []
	var data := _load()
	for id in data:
		var e: Dictionary = data[id]
		if String(e.get("retired", "")) != "":
			continue
		if is_refused(e):
			continue  # HR §0 — never offered, so it waits on nothing
		if not _scope_ok(e, member):
			continue
		if owned.has(display_name(e)):
			continue
		# BATCH HB — WITHHELD FOR THE ENGINE, NOT FOR THE PET. `offerable` refuses
		# both, and a rune the pet's dismissal withholds waits on nothing being
		# EQUIPPED, so it is `locked_by_pet`'s and the sentence names it apart.
		if not offerable(String(id), equipped) and _engine_withheld(String(id), equipped):
			out.append(id)
	return out


# BATCH HB — the runes left for this member that the dismissed pet withholds: a
# rune whose engine half passes and which needs a companion he does not field.
static func locked_by_pet(member: Dictionary, held: Array = []) -> Array:
	var equipped := held_engines(member)
	var owned := owned_names(member, held)
	var out: Array = []
	var data := _load()
	for id in data:
		var e: Dictionary = data[id]
		if String(e.get("retired", "")) != "":
			continue
		if is_refused(e):
			continue  # HR §0 — never offered, so it waits on nothing
		if not _scope_ok(e, member):
			continue
		if owned.has(display_name(e)):
			continue
		if not offerable(String(id), equipped) and not _engine_withheld(String(id), equipped):
			out.append(id)
	return out


# Whether `offerable` withholds rune `id` for its ENGINE half — an engine it
# reads that is not equipped — rather than for the pet.
static func _engine_withheld(id: String, equipped: Array) -> bool:
	var e := engine_read(id)
	return e != "" and not equipped.has(e)


# **BATCH HC §5 — THE OTHER HALF, BY NAME.** Whether `offerable` withholds rune
# `id` for the PET — it needs a companion the equipped engines dismiss — and not
# for an engine. The cache's overlay asks it to split what a queued triple holds
# back into its two causes, because the engine sentence (*"wait on X being
# equipped"*) is false of a rune that waits on a dismisser being UNequipped.
static func pet_holds_back(id: String, equipped: Array) -> bool:
	return not offerable(id, equipped) and not _engine_withheld(id, equipped)


# The engine runes, by name, that the runes `ids` wait on — "the Rune of the
# Occultist", or two joined by "or". **BATCH HC §1 — THE JOIN IS LIVE NOW.** A
# spec rune read its own lineage's engine, so this was always one name; a class
# rune reads any of the class's engines, so what a hero is waiting on can be
# two of them at once.
static func waited_on(ids: Array) -> String:
	var names: Array = []
	for id in ids:
		var rid := engine_rune_id(engine_read(String(id)))
		var nm := String(config(rid).get("name", "")) if rid != "" else ""
		if nm != "" and not names.has(nm):
			names.append(nm)
	if names.is_empty():
		return "the core rune they read"
	return "the " + " or the ".join(names)


# **BATCH HE §3 — THE SAME NAMES FOR CARDS.** The engine runes, by name, that the
# cards `names` wait on through GP's card gate (`Classes.engine_read`), joined as
# `waited_on` joins them — for the zone boss's overlay and the draft's column,
# which since HE hold back a card whose engine is out and must say which rune
# brings it back. A second builder rather than a widened `waited_on`, because
# the two tables are keyed by different things (a rune id, a card name) and a
# name collision between them would read one table through the other.
static func cards_wait_on(names: Array) -> String:
	var runes_named: Array = []
	for n in names:
		var rid := engine_rune_id(Classes.engine_read(String(n)))
		var nm := String(config(rid).get("name", "")) if rid != "" else ""
		if nm != "" and not runes_named.has(nm):
			runes_named.append(nm)
	if runes_named.is_empty():
		return "the core rune they read"
	return "the " + " or the ".join(runes_named)


# The clause every empty offer site prints after its own em-dash. Kept as a
# CLAUSE rather than a whole sentence because each site frames it differently —
# a merchant has nothing to sell, a cache has nothing to drop — and only the
# reason is shared.
#
# **BATCH GV — THREE CAUSES NOW, AND A FOURTH SENTENCE FOR TWO AT ONCE.** A hero
# whose last runes read an engine he has not equipped has not "seen them all",
# and telling him so would be the lie FM §2 wrote this function to stop. Each
# sentence is true of every rune it covers: where some wait on a card and some
# on the engine, the sentence names both doors.
static func empty_offer_reason(member: Dictionary, held: Array = [], builds: Variant = null) -> String:
	var base := _mech_clause(member, held, builds, _empty_offer_base(member, held))
	# BATCH HB — A FOURTH CAUSE: what is left needs a companion the hero has
	# dismissed. It is added AFTER the three the sentence already had, so each of
	# those still reads byte for byte as it did, and it says which rune to take
	# off rather than which to put on.
	if locked_by_pet(member, held).is_empty():
		return base
	var clause := "need a companion, which the %s dismisses" % dismisser_name(held_engines(member))
	if base == "they already carry every rune written for that class":
		return "the runes left for that class %s" % clause
	return "%s, or %s" % [base, clause]


# BATCH LP §4 — A FIFTH CAUSE, ADDED AFTER THE OTHERS AS HB's WAS: what is left feeds on a mechanic nobody here builds. Each
# sentence before it reads byte for byte as it did when nothing is withheld so.
static func _mech_clause(member: Dictionary, held: Array, builds: Variant, base: String) -> String:
	if builds == null:
		return base
	var by_mech := locked_by_mechanic(member, held, builds)
	if by_mech.is_empty():
		return base
	var clause := "wait on someone here equipping a card or core rune that builds %s" % mechanics_waited_on(by_mech)
	if base == "they already carry every rune written for that class":
		return "the runes left for that class %s" % clause
	return "%s, or %s" % [base, clause]


# The three causes the sentence had before HB, unchanged.
static func _empty_offer_base(member: Dictionary, held: Array = []) -> String:
	var by_engine := locked_by_engine(member, held)
	var by_kit := not locked_by_kit(member, held).is_empty()
	if not by_engine.is_empty() and by_kit:
		return "the runes left for that class wait on abilities not yet in their kit, or on %s being equipped" % \
			waited_on(by_engine)
	if not by_engine.is_empty():
		return "the runes left for that class wait on %s being equipped" % waited_on(by_engine)
	if by_kit:
		return "the runes left for that class wait on abilities not yet in their kit"
	return "they already carry every rune written for that class"


# The name of the equipped engine rune that dismisses the pet (HB), or a plain
# fallback when none is.
static func dismisser_name(engines: Array) -> String:
	for pid in Classes.PET_DISMISSERS:
		if engines.has(String(pid)):
			var rid := engine_rune_id(String(pid))
			var nm := String(config(rid).get("name", "")) if rid != "" else ""
			if nm != "":
				return nm
	return "core rune that dismisses it"


# One rune for this member. **BATCH ES §1 — THE DRAW IS FLAT AND THE ZONE SLOT
# NO LONGER CHANGES IT.** Every eligible authored entry goes into one pool and
# one is picked; there is no tier to roll, no pool-of-that-tier to be
# exhausted, and therefore no widening step.
#
# ══ BATCH FM §1 — THE GENERATED FAMILY IS OUT OF THE OFFER, AND `{}` IS WHAT
#    AN EXHAUSTED POOL RETURNS NOW ═══════════════════════════════════════════
#
# **TWO LINES READ THE FAMILY HERE AND BOTH ARE GONE**: the `tpl:` markers that
# were appended into the pool beside the authored ids, and the exhaustion floor
# that returned a stat stick when the pool came back empty. **THIS FUNCTION IS
# THE WHOLE REMOVAL.** The population was DERIVED rather than taken from FD's
# four: `scripts/` holds exactly one `Runes.generate(` and one
# `Runes.template_rune(` in the entire directory, both inside
# `run_state.generate_rune`, which is the single choke point every offer site
# reaches the pool through — so one function closes the Peddler, the elite
# cache, the bargain and the event verb at once, and a fifth site added later
# is closed by construction rather than by a list being kept up to date.
#
# **THE GENERATOR AND ITS ENTRIES ARE KEPT, AND SAID TO BE KEPT** — ET's own
# retirement contract, the one `data/glossary.json` gives Melted Armor.
# `TEMPLATES`, `template_rune` and `_template_markers` all still stand and all
# still resolve. **`_template_markers` HAS NO CALLER TODAY AND THAT IS THE
# POINT**: restoring a floor is these two lines coming back, not a family being
# re-authored. **The one place the family is still reachable is
# `DOD_SIM_RUNES=stats`** — an environment flag no player sets, whose whole
# purpose is to run on exactly this family; see `run_state.generate_rune`.
#
# **AN EMPTY RETURN IS A CONTRACT THAT ALREADY EXISTED.** `generate_rune` has
# returned `{}` under `DOD_SIM_RUNES=off` since Batch X and every call site
# already skips an empty. What FM changes is that the state is REACHABLE IN A
# REAL RUN — a hero who has seen his five draws nothing — so "skips it" stopped
# being good enough and all four sites now SAY so instead (FM §2).
#
# `zone_slot` IS KEPT IN THE SIGNATURE AND IS DELIBERATELY UNREAD. Its four
# call sites pass `Run.zone_idx + 1` and it is the one hook a later batch would
# want if a zone is ever allowed to change an offer again — removing it costs
# four callers and a save-shaped question, and keeping it costs a comment. The
# ruling is that quality is FLAT across the run, and a parameter nothing reads
# cannot break that.
#
# Dedupe against the pouch is by final display name (call-site retry loops keep
# working on top). exclude_names (Batch AI fix): names that are unavailable for
# this draw even though the hero does not own them — in practice, the candidates
# already sitting in the triple being rolled. It rides the SAME channel as the
# owned pouch because it is the same question: a rune already in the offer is
# exactly as unavailable as one already worn. Threading it here makes a
# multi-draw roll a draw WITHOUT REPLACEMENT, which is what the callers always
# wanted; the alternative — roll and retry on a collision — is only
# probabilistically right and fails outright on a small pool.
static func generate(member: Dictionary, _zone_slot: int,
		exclude_names: Array = [], builds: Variant = null) -> Dictionary:
	var owned: Array = []
	for r in member.get("runes", []):
		owned.append(String(r["name"]))
	owned.append_array(exclude_names)
	var pool := eligible_ids(member, owned, builds)
	if pool.is_empty():
		return {}
	return build(String(pool.pick_random()))


# eligible_ids returns authored ids only (never a "tpl:" marker), so this
# filter can read each entry's scope straight off the config.
static func _scoped_ids(ids: Array, scope: String) -> Array:
	var out: Array = []
	for id in ids:
		if String(config(id).get("scope", "")) == scope:
			out.append(id)
	return out


# **BATCH FM §1 — ZERO CALLERS, KEPT ON PURPOSE.** `generate` appended these
# markers into the offer pool and no longer does. It is left standing so that
# restoring a floor is one `append_array` coming back rather than a family being
# re-authored — the same "kept, and said to be kept" contract the retired
# entries in `runes.json` carry.
static func _template_markers(member: Dictionary, owned_names: Array) -> Array:
	var out: Array = []
	for t in TEMPLATES:
		if t["stat"] == "max_resource" and String(member["key"]) == "warrior":
			continue
		if owned_names.has("Rune of %s" % t["noun"]):
			continue
		out.append("tpl:%s" % t["noun"])
	return out


# The generated stat family — DOD_SIM_RUNES=stats runs on exactly this.
# `noun` pins the template (pool draws).
#
# **BATCH FM §1 — `generate` NO LONGER CALLS THIS AND NOTHING IN A REAL RUN
# DOES.** Its one surviving caller is `run_state.generate_rune`'s `"stats"`
# branch, which is an environment-flag sim arm; the `noun` and `exclude_names`
# parameters are unreached from there and are kept for the same reason the
# family is.
#
# **BATCH ES §1 — THE `rarity_key` PARAMETER IS GONE WITH THE TIERS, AND SO IS
# THE ×1/×2/×3 MAGNITUDE LADDER AND THE 60/30/10 ROLL THAT PICKED AMONG THEM.**
# These six were eighteen runes across three grades wearing three prefixes;
# they are six now, at their authored `base` and at TEMPLATE_PRICE — the Common
# grade, unscaled. **THIS IS THE ONLY MAGNITUDE THIS BATCH MOVES AND IT MOVES
# NOTHING AUTHORED**: the ladder was `RARITIES[rk]["mult"]`, so it went with the
# table that held it.
#
# The two-branch shape survives because the exclusion branch is still needed:
# `exclude_names` makes a multi-draw roll a draw WITHOUT REPLACEMENT, and a
# stat stick's name is now its noun alone, so the filter reads the noun
# directly instead of having to roll a tier first to know what the name will be.
static func template_rune(class_key: String, noun := "",
		exclude_names: Array = []) -> Dictionary:
	var pool := TEMPLATES.filter(
		func(t): return not (t["stat"] == "max_resource" and class_key == "warrior"))
	var template: Dictionary
	if exclude_names.is_empty():
		template = pool.pick_random()
	else:
		var open_pool := pool.filter(func(t): return not exclude_names.has(
			"Rune of %s" % t["noun"]))
		# Every noun spent is the exhausted case; six nouns against at most two
		# exclusions means it cannot happen today.
		template = (open_pool if not open_pool.is_empty() else pool).pick_random()
	if noun != "":
		for t in TEMPLATES:
			if t["noun"] == noun:
				template = t
	var value = template["base"]
	var shown: int = int(value * 100) if template["base"] is float else int(value)
	return {
		"id": "tpl_%s" % String(template["noun"]).to_lower(),
		"name": "Rune of %s" % template["noun"],
		"price": TEMPLATE_PRICE,
		"desc": template["fmt"] % shown,
		"payload": {"stat": {template["stat"]: value}},
		"scope": "universal",
		"lane": "",
		"equipped": false,
	}


# An authored entry as a pouch-ready rune instance (payload int-restored).
#
# **BATCH ES §1/§3 — `rarity`, `rarity_color` AND `scarred` ARE GONE FROM THE
# INSTANCE**, and **since HE §4 so are `scope_label` / `scope_color`**, the two
# display slots ES gave the scope band: no surface draws a band. The payload,
# the price and the desc are byte-unchanged, so what the rune DOES and what it
# COSTS are exactly what they were.
# ══ BATCH IS §2b — WHAT TODAY's GAME SAYS A RUNE IS (the load door's derived answer, the designer's) ══
#
# **A FIELD CAN BE DERIVED WHERE A NAME CANNOT.** A save's *Iron Will* holds no pointer to today's
# *Ironclad*, so a card's name needs a row written by hand (`Run.RENAMED_CARDS`); a rune's payload needs
# none, because today's definition names its own fields. `definition` is the one answer to "what does
# today's game say this rune's payload is": an authored entry's payload as `build` types it, or a
# generated TEMPLATE rune's (`tpl_<noun>`, at its noun's stat and authored base) — and `defined` false
# for an id today's game defines nowhere, which the load door drops and says out loud.
static func definition(id: String) -> Dictionary:
	if _load().has(id):
		return {"defined": true, "payload": _typed_payload((_load()[id] as Dictionary).get("payload", {}))}
	for t in TEMPLATES:
		if "tpl_%s" % String(t["noun"]).to_lower() == id:
			return {"defined": true, "payload": {"stat": {t["stat"]: t["base"]}}}
	return {"defined": false, "payload": {}}


# Every field a payload names, as a path — `stat.rune_hex_deepen`, `add.cooldown`, `also[].grant_ability` —
# keys and never values, and a list's members under one `[]`, so an order is not a field. A saved payload
# whose paths today's definition all names rides the save as built (HR §0: the rune you resume is the rune
# you were playing); one naming a path today's definition does not is stale (`Run._rebuild_stale_payloads`).
static func payload_fields(p: Variant) -> Dictionary:
	var out := {}
	_payload_paths(p, "", out)
	return out


static func _payload_paths(p: Variant, prefix: String, out: Dictionary) -> void:
	if p is Dictionary:
		for k in (p as Dictionary).keys():
			var path := String(k) if prefix == "" else "%s.%s" % [prefix, String(k)]
			out[path] = true
			_payload_paths((p as Dictionary)[k], path, out)
	elif p is Array:
		for v in p:
			_payload_paths(v, prefix + "[]", out)


static func build(id: String) -> Dictionary:
	var e: Dictionary = _load()[id]
	var scope := String(e.get("scope", "universal"))
	return {
		"id": id,
		"name": display_name(e),
		"price": int(e["price"]),
		"desc": String(e["desc"]),
		"payload": _typed_payload(e["payload"]),
		"scope": scope,
		"lane": String(e.get("lane", "")),
		"requires_ability": String(e.get("requires_ability", "")),
		"equipped": false,
	}.merged(_engine_fields(e), true)


# ══ BATCH GK — THE ENGINE RUNES ════════════════════════════════════════════
#
# **AN ENGINE RUNE IS A RUNE THAT CARRIES AN ENGINE.** Its entry in `runes.json`
# names the engine by id in `engine` and carries an empty payload: what it does
# is the engine, which the spawn reads off the held set, not a stat written
# through `apply_payload`. It is scoped to its class, so a Warrior is only ever
# offered a Warrior's, and it rolls through `eligible_ids` like any other rune —
# which is the charter's "the second comes from the ordinary rune pool".
#
# **HELD ENGINE RUNES LIVE IN `member["engines"]`, NOT IN THE POUCH**, so the
# three ordinary slots and everything that counts them are untouched; an engine
# rune's own `equipped` flag is its place in one of the core slots (`Run.ENGINE_SLOTS`).

# The instance's engine fields: the id, and a desc that is the engine's rule —
# read off `Classes`, never copied into the data.
#
# **BATCH GS §3 — THE ENTRY'S OWN LINE IS NOT READ ANY MORE.** GK wrote the desc
# as the entry's line FOLLOWED by the engine's text, and every one of the
# twenty-four lines is a placeholder — *"The Occultist's engine."*, *"A Cleric
# engine."* — so a player buying a rune met the placeholder first. The engine's
# rule text is the whole desc now, and the placeholder stays in `runes.json`
# unread (ruled: no data change).
static func _engine_fields(e: Dictionary) -> Dictionary:
	var pid := String(e.get("engine", ""))
	if pid == "":
		return {}
	return {"engine": pid, "desc": engine_text(pid)}


# **THE ONE BUILDER OF AN ENGINE RUNE'S TEXT (GS §3)**: the engine's rule, the
# same words the class-selection card shows, flattened for a surface that
# soft-wraps. Nothing resolves against a hero here, so an Attack token stands as
# its bare percentage, CL §1's rule for a surface with no one to resolve against.
static func engine_text(pid: String) -> String:
	return Classes.resolve_values(Classes.engine_desc(pid), {}).replace("\n", " ")


# **WHAT A SURFACE SHOWS FOR A RUNE'S TEXT, AND THE ONE DOOR EVERY SURFACE ASKS
# (GS §3, ruled).** An engine rune shows its engine's rule, read LIVE rather than
# off the instance: an instance rides the save, so a desc written onto one when
# it was built would go on showing that day's words after a constant moved — the
# shop, the pouch, the offers and the hero sheet would each show whichever copy
# they held. Read here, there is one source and nothing to diverge. An ordinary
# rune shows its own desc, unchanged.
static func shown_desc(rune: Dictionary) -> String:
	var pid := String(rune.get("engine", ""))
	if pid == "" and rune.has("id") and _load().has(String(rune["id"])):
		pid = String(config(String(rune["id"])).get("engine", ""))
	if pid != "":
		return engine_text(pid)
	return String(rune.get("desc", ""))


static func is_engine_rune(id: String) -> bool:
	return String(config(id).get("engine", "")) != ""


# The rune that carries engine `pid`, or "". An EMPTY id names no engine and
# returns "" — every ordinary rune's `engine` is empty too, so without the
# guard a member with no spec was handed the first ordinary rune as his engine.
# The core's short name for engine `pid`, as a label says it: *Berserker* for the Rune of the Berserker (core).
static func core_name(pid: String) -> String:
	var rid := engine_rune_id(pid)
	var nm := String(config(rid).get("name", "")) if rid != "" else ""
	nm = nm.replace(" (core)", "").trim_prefix("Rune of the ").trim_prefix("Rune of ")
	return nm if nm != "" else pid.capitalize()


static func engine_rune_id(pid: String) -> String:
	if pid == "":
		return ""
	var data := _load()
	for id in data:
		if String((data[id] as Dictionary).get("engine", "")) == pid:
			return String(id)
	return ""


# BATCH JG §3 — THE NAME A PLAYER KNOWS A CORE BY: its rune's, less the `(core)` the name wears on a slot, for a condition
# that names one core (`heroes_hold_core`). `Classes.engine_title` answers a spine with its meter (*the Momentum*), which
# is nothing a hero wears. **No live rune names a core since JH §1 re-keyed Communion onto a count**; the key and this
# noun stand for the next, and a core no rune carries still reads empty here (FOUND AT JG).
static func core_noun(pid: String) -> String:
	return String(config(engine_rune_id(pid)).get("name", "")).trim_suffix(" (core)")


# The engines a member HOLDS: the engine runes in his two slots, by engine id,
# in slot order. **THE ONE ANSWER** — the spawn, the kit, the sheet and the map
# all ask it.
static func held_engines(member: Dictionary) -> Array:
	var out: Array = []
	for r in member.get("engines", []):
		var rd: Dictionary = r
		var pid := String(rd.get("engine", ""))
		if bool(rd.get("equipped", false)) and pid != "" and not out.has(pid):
			out.append(pid)
	return out


# What class selection hands a hero who takes spec `spec`'s engine: that rune,
# slotted. A save written before the engines moved is migrated through this,
# and so is every sim and fixture that seats a party by spec.
static func engine_pouch_for_spec(spec: String) -> Array:
	var id := engine_rune_id(Classes.engine_of_spec(spec))
	if id == "":
		return []
	var r := build(id)
	r["equipped"] = true
	return [r]


# ---------- Batch AD: the power probe (DOD_SIM_RUNE_POWER) ----------
#
# A blanket multiplier on the numeric MAGNITUDES of an authored payload,
# for the stage-1 experiment arm only (Run.rune_power gates it on sim_run —
# nothing here reads the environment). It scales the UPSIDE and holds every
# COST at its authored value, deliberately: the arm asks "are the entries
# too weak", and a multiplier that grew the drawbacks in step would answer
# a different question. That makes the arm strictly generous to a rune that
# CHARGES for its upside, which is why it is a probe and not a design.
# (BATCH ES §3: the word for those used to be "scarred". The label is retired
# and this machinery is not — `is_cost` below reads a field and a sign, never a
# label, so every cost is held at its authored value exactly as before.)
#
# A cost is found two ways. Usually it is a NEGATIVE value on an ordinary
# field (-10 Speed, -0.3 healing received, -8% armor). Sometimes it is a
# POSITIVE value on a field where positive IS the cost — PENALTY_FIELDS,
# which exists entirely because of the Glass Rune's dmg_taken_bonus. A
# naive `v * mult` would scale that penalty up and quietly make the rune
# worse the harder the arm pushed.
#
# NOT SCALED, each for a reason worth stating out loud rather than hiding:
#   grant_ability / new_ability — there is no magnitude to scale. Four
#     entries (Comet, Binding Souls, Last Rites, Flayed Mind) are therefore
#     identical in every arm, and the power arm cannot speak for them.
#   "set" fields — absolute assignments (a damage TYPE, a status duration),
#     not magnitudes.
#   ability "cost" / "cooldown" — INVERTED fields, where the benefit is
#     already a negative number. Scaling -5 Rage to -15 makes an ability
#     nearly free and -1 cooldown to -3 makes it negative: that measures
#     "what if abilities were free", not "what if runes were stronger". One
#     rune (Rune of the Quick Spring) is wholly unscaled as a result.
# Fields where a POSITIVE number is the rune's price: "+15% damage taken"
# is a cost even though the term reads +0.15. The Glass Rune is why this
# list exists.
const PENALTY_FIELDS := ["dmg_taken_bonus"]
# Fields that run BACKWARDS — a negative number is the rune's promise, not
# its price. blood_pact shifts the bleedout threshold DOWN from 100 (the
# Rune of Exsanguination's -15 pops enemy veins at 85), so sign alone reads
# its whole benefit as a drawback and holds it: without this list that rune
# is inert in every arm, which is how it was caught (the power arm's
# positive control failed on it).
const INVERTED_STAT_FIELDS := ["blood_pact"]
const INVERTED_AB_FIELDS := ["cost", "cooldown"]


# True when this value is the payload's price rather than its promise. Both
# named lists invert the sign test for the same reason from opposite ends —
# on either, a positive number is what the rune charges you.
static func is_cost(field: String, value: float) -> bool:
	if PENALTY_FIELDS.has(field) or INVERTED_STAT_FIELDS.has(field):
		return value > 0.0
	return value < 0.0


# Type is PRESERVED, not re-derived: by the time a payload reaches here
# _typed_payload has already restored the ints, and pushing a float into a
# typed BattleUnit var is a runtime error, not a rounding (the Batch AA
# trap). An int field therefore scales to a rounded int.
static func _scaled(v, mult: float):
	if v is int:
		return int(round(float(v) * mult))
	return float(v) * mult


static func scale_payload(payload: Dictionary, mult: float) -> Dictionary:
	if is_equal_approx(mult, 1.0):
		return payload
	var out: Dictionary = payload.duplicate(true)
	for field in out.get("stat", {}):
		var v = out["stat"][field]
		if not (v is int or v is float) or is_cost(String(field), float(v)):
			continue
		out["stat"][field] = _scaled(v, mult)
	for field in out.get("add", {}):
		var av = out["add"][field]
		if not (av is int or av is float) or INVERTED_AB_FIELDS.has(field):
			continue
		if float(av) < 0.0:
			continue  # a negative add on a normal field is a cost
		out["add"][field] = _scaled(av, mult)
	return out


static func _typed_payload(p: Dictionary) -> Dictionary:
	var out: Dictionary = p.duplicate(true)
	if out.has("stat"):
		for field in out["stat"]:
			var v = out["stat"][field]
			if v is float and (STAT_INT_KEYS.has(field)
					or String(field).ends_with("_ranks")):
				out["stat"][field] = int(v)
	if out.has("ability"):
		for part in ["add", "set"]:
			for field in out.get(part, {}):
				if AB_INT_KEYS.has(field) and out[part][field] is float:
					out[part][field] = int(out[part][field])
		if out.has("status_turns"):
			out["status_turns"] = int(out["status_turns"])
	if out.has("new_ability"):
		var d: Dictionary = out["new_ability"]
		for field in AB_INT_KEYS:
			if d.has(field):
				d[field] = int(d[field])
		if d.has("applies_status") and d["applies_status"].has("turns"):
			d["applies_status"]["turns"] = int(d["applies_status"]["turns"])
		if str(d.get("target", "")) == "ally":
			d["target"] = Ability.Target.ALLY
	return out
