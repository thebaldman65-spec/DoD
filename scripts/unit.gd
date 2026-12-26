# One combatant on the battlefield: sprite, animations, stats, HP/Pressure bars,
# and status effects (buffs/debuffs). Built in code from horizontal strip
# sprite sheets (square frames; 100px for the stock sheets, per-unit sizes ok).
class_name BattleUnit
extends Node2D

signal clicked

const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")
# BATCH LQ — THE KEYWORD DOOR (`scripts/keywords.gd`): an engine chip's hover draws Bleed bold and red.
const Keywords := preload("res://scripts/keywords.gd")
const Look := preload("res://scripts/look.gd")  # ART PREVIEW — the status icons a chip may wear (`_draw_chip`)
const OUTLINE_SHADER := preload("res://shaders/outline.gdshader")

# Weakness mechanic: a unit WEAK to a damage type takes 25% extra damage
# from it (stored as a negative resist, so resists and weaknesses stack).
const WEAKNESS_EXTRA := 0.25

# ---- BATCH IT §2: THE CATALOGUE's FIGURES A UNIT DECIDES, NAMED (battle.gd holds the rest; IT §2) ----
const UNSLAKED_KEEP := 1.0                    # Unslaked
const FRENZY_FLOOR_KEEP := 0.5                # Unslaked
const MERCY_WINDOW_AT := 0.5                  # Vespers
const VOW_OF_SUFFERING_SHARE := 2             # Vow of Suffering
const CHILLED_FREEZE_STACKS := 4              # Killing Frost: the chill that freezes, and the pile's ceiling — one figure, a re-tune moves both
const SECOND_WIND_WINDOW_TURNS := 2           # Second Wind: the turns it reads (the ledger keeps them)
const REPRISAL_WINDOW_TURNS := 2              # Reprisal: the turns it reads (the ledger keeps them)

# Buff/Debuff keywords: a DEBUFF is any negative status, a BUFF any positive
# one. This registry backs talents that count debuffs (Dominant Presence,
# Iron Will — its chip updates live in _refresh_chips) and future dispels.
const DEBUFF_IDS := ["slow", "chilled", "frozen", "frostbite", "burn", "poison",
	# BATCH KJ — the warband's four new afflictions on a hero, each one a cleanse lifts (the designer's picks); none is a hex (`HEX_IDS`).
	"silenced", "branded", "doomed", "singled_out",
	"bleed", "sunder", "mocked", "stunned", "exposed", "cripple", "dazed",
	# BATCH LP §5 — Blood Loss, what a bleedout leaves on the body that survives it: an affliction a cleanse lifts.
	"blood_loss",
	"bewitch", "psychosis", "decay", "ruin", "hysteria",
	"umbral_sigil", "elem_weak", "melted", "blind", "snared", "caught", "broken",
	"slow_burn",
	# BATCH CB — `frostbind` AND `unmade` are the tranche-3 Mage draft's two
	# enemy-side statuses and both are genuine AFFLICTIONS, so both are listed.
	# Same two consequences as `slow_burn` and `blight` above: a mender's
	# Cleansing Rite can take either (real counterplay, and neither is
	# battle-long so neither is picked first every single time), and — the half
	# that actually matters — listing them keeps them OUT of the derived
	# `_dispellable_buffs` set, so a Mage's own Dispel can never strip the
	# party's work off the enemy carrying it. `emberkeep`, `resonant_field` and
	# `threshold_lock` are NOT here and must not be: all three sit on a HERO.
	# BATCH DS — `heads_down` IS THE ONLY ONE OF THE HUNTER SIX THAT BELONGS
	# HERE, and the other five are named below as deliberate absences. It is a
	# genuine ENEMY-SIDE affliction — the first silence in the project, holding
	# an enemy to its basic attack for three turns — so it is listed for both of
	# the usual two consequences: a mender's Cleansing Rite can take it (real
	# counterplay, and it is not battle-long so it is never picked first every
	# time), and listing it keeps it OUT of the derived `_dispellable_buffs`
	# set, so a Mage's own Dispel can never strip the party's work off the
	# enemy carrying it. It also means a SURVIVALIST in the same party counts it
	# toward his Trapper breadth, which is intended and is the shared-axis rule
	# working: the Sharpshooter's card feeds another spec's engine.
	#
	# `bear_brunt`, `bring_it_down`, `dug_in`, `thick_hide` AND `salve` ARE NOT
	# HERE AND MUST NOT BE — all five sit on a HERO, and listing any of them
	# would put a hero's own buff inside the cleansable set and hand a mender's
	# Cleansing Rite the party's work. Same rule as `emberkeep`,
	# `resonant_field` and `threshold_lock` above and `anointed`/`fortified`
	# below; DS's brief asked for all six here and that was over-broad.
	"heads_down",
	# BATCH JL §2 — THE FOUR HEXES the warband lays on a hero are afflictions, so every cleanse the party owns reaches them —
	# the Cleric's Unburden, the Cleansing Draught, a Dispel — and none is sticky: Fester, which grows until it is cleansed,
	# must have an answer (the brief's). Listed, each also counts toward what counts a hero's debuffs (Iron Will).
	"gall", "sap", "mire", "fester",
	# BATCH JW §3 — THE DROWNED BARROW's TWO AFFLICTIONS ON A HERO, cleansed as the hexes are: Black Rot, which never runs out,
	# must have an answer (the record's *cleansed, as Fester is*), and Noxious Fumes. `submerged` sits on a warband body and is
	# not here.
	"black_rot", "noxious_fumes",
	"frostbind", "unmade",
	# BATCH CE — `breaking_darkness` (Anathema, renamed at CG §3) AND `penance`
	# are the tranche-3 Cleric draft's two enemy-side statuses and both are
	# genuine AFFLICTIONS, so both are listed, for the same two consequences: a
	# mender's Cleansing Rite can take either (real counterplay, and neither is
	# battle-long so neither is picked first every single time), and — the half
	# that matters — listing them keeps them OUT of the derived
	# `_dispellable_buffs` set, so a Mage's own Dispel can never strip the
	# party's work off the enemy carrying it. `divine_presence`, `alms` and
	# BATCH CG's `vespers` are NOT here and must not be: all three sit on the
	# PARTY — the first two on Holy herself, the third a ward she lays on an
	# ally.
	"breaking_darkness", "penance",
	# BATCH CT §5 — `hexed` is the Cursed Visage's battle-long -15% damage-dealt
	# curse, laid on every living ENEMY. Listed here for both of the usual two
	# consequences, and the second is the one that matters: a Survivalist's
	# Trapper counts it toward his breadth (intended — §5 says so), and listing
	# it keeps it OUT of the derived `_dispellable_buffs` set, so a Mage's own
	# Dispel can never strip the party's own hundred-gold work back off the
	# enemy carrying it. That is the rule CE set for `breaking_darkness`/`penance`.
	#
	# WHY `hexed` AND NOT `crippled`, WHICH IS WHAT THE BRIEF ASKED FOR: the
	# status two lines up this list is already `cripple` — "Cripple", -25%
	# damage dealt — and the glossary's own entry for it reads "A CRIPPLED unit
	# deals 25% less damage", as does battle.gd's Corrupted Channeling comment.
	# Shipping a second status displayed "Crippled" that also reduces damage
	# dealt, differing only by ten points and a duration, is two chips a player
	# cannot tell apart and twelve `has_status("cripple")` call sites one typo
	# away from a silent bug. The MECHANISM is exactly what §5 specified —
	# -15%, battle-long, in this list, out of the dispellable set; only the name
	# moved, and "Hexed" is what the Cursed Visage would lay anyway.
	"hexed",
	# BATCH BT — `slow_burn` IS a genuine debuff and is listed as one, which
	# makes it CLEANSABLE by a mender's Cleansing Rite. That is the counterplay
	# rather than an oversight (Blight the Well's precedent): a card that makes
	# an enemy's own fire last longer should be answerable by that warband
	# spending a turn not healing. `arcane_echo` is deliberately NOT here — it
	# is a MARK, and it joins `covenant`/`quarry`/`snare_line`/`feinted` below
	# for the same reason.
	# BATCH BO §5 — Blight the Well is a genuine DEBUFF and is listed as one,
	# which makes it CLEANSABLE by a mender's Cleansing Rite. That is the
	# counterplay, not an oversight: an ability written to punish a healing
	# warband should be answerable by that warband spending a turn not healing.
	# `covenant`, `quarry` and `snare_line` are deliberately NOT here — a MARK
	# is not a debuff (the Beastmaster's `hunt_mark` has never been one) and a
	# trap line is on the ground rather than on the enemy.
	# BATCH BP: `feinted` joins that list of deliberate absences for the same
	# reason and for one more. It is a mark — a misdirection the Swordmaster
	# committed, not an affliction on the body — AND it waits until spent, i.e.
	# battle-long, which `_cleansable_debuffs` reads as 999 turns remaining. A
	# mender's longest-first pick would therefore take it EVERY time, which is
	# the exact fault Batch AS carved the Glacial Hold out for.
	# BATCH BU: `suffering` is a genuine affliction and is listed, for the same
	# reason `slow_burn` and `blight` are. `anointed` and `fortified` are NOT
	# here and must not be — both are BUFFS the Cleric lays on his own party,
	# and listing either would make an ally's own Dispel strip it.
	"suffering",
	"blight",
	# BATCH HS §2 — `rupture` IS A CONJUNCTION (Burn + Chilled) AND AN AFFLICTION,
	# so it is listed, for the usual two consequences and one more: a cleanse —
	# Dispel One, a purge — can take it, WHOLE, as the one status it is (a mender's
	# rite is listed too, and since HT §1.4 it thaws the chill inside a stack at a
	# time rather than lifting it: it reads `chilled`); it is kept OUT of the derived
	# `_dispellable_buffs`, so a Mage's Dispel
	# never strips the party's work off the enemy wearing it; and a BREADTH reader
	# must not count it, which is why every one reads `base_statuses()` — the
	# Burn and the Chilled inside it are what count, two, and the composition none.
	"rupture",
	# BATCH KU — `seize` (Chilled + Cripple), the second conjunction, listed for Rupture's three reasons.
	"seize",
	# BATCH KX — `marrowfire` (Sunder + Burn), the third, listed for the same three.
	"marrowfire",
	# BATCH KY — `foxglove` (Poison + Mocked), the fourth, listed for the same three.
	"foxglove",
	# BATCH KZ — `reckoning` (Ruin + Stunned), the fifth, listed for the same three.
	"reckoning",
	# BATCH LV — `tarred` (Tar Pit), an affliction; and `pitchfire` (Tarred + Burn), the sixth, listed for the same three.
	"tarred", "pitchfire"]

# BATCH JQ §2 — THE FOUR HEXES, AS A LIST. The data does not mark the family: each hex is a row of `DEBUFF_IDS` (JL §2)
# beside every other affliction, the status rows of three say *(a hex the warband laid)* in their prose and Fester's says
# nothing, and the warband moves that lay them carry no key a hero's moves lack. So these are FOUR IDS WRITTEN DOWN, NOT A
# DERIVATION. What would make it one is a mark on the data — a `hex` key on each hex's status row, or on the warband moves'
# `applies_status` — read here in place of the list. `check_jq` §2 holds every id here in `DEBUFF_IDS`, and reds the day a
# warband move's `applies_status` carries a key beyond its id and its turns, so a mark there is met while this list stands.
const HEX_IDS := ["gall", "sap", "mire", "fester"]

var frame_size := 100      # square frame edge of this unit's sprite strips
# THE WAY A SPRITE SET IS DRAWN FACING: "right" or "left". A unit is flipped only when its set is drawn facing
# away from its side (heroes face right, the warband faces left). Read off the config's `drawn_facing`, else
# `SHEET_FACING` by sheet folder; a set in neither is new art, drawn facing its own side, and is never flipped.
var drawn_facing := ""
# The old placeholder sheets are all drawn facing right, so the warband's are flipped as they always were.
# New art (the sprite-artist's) is drawn facing its own side: heroes right, enemies left.
const SHEET_FACING := {
	"res://assets/sprites/soldier": "right",
	"res://assets/sprites/orc": "right",
	"res://assets/sprites/berserker": "right",
	"res://assets/sprites/pyromancer": "right",
	"res://assets/sprites/test/warrior": "right",
	"res://assets/sprites/mage": "right",
	"res://assets/sprites/hunter": "right",
	"res://assets/sprites/cleric": "right",
	"res://assets/sprites/test/orc_archer": "left",
}
var portrait_path := ""    # dedicated portrait art (falls back to a sheet crop)
var hero_key := ""         # class id ("warrior"...) — display name may be the spec
# {ability display_name: [upgrade names]} — the mini-boss upgrades that landed
# on this hero's kit at spawn. Read by the ability tooltip alone; the upgrades
# themselves are already baked into the Ability objects.
var ability_upgrades := {}
var walks_to_target := false  # real locomotion: walk to melee range and back (nobody's art sets it since the class sprites)
var counter_attacks := 0      # Counter Attack: answers a parry with a basic attack
var unit_name := ""
var is_hero := true
var max_hp := 100
var hp := 100
var attack := 100          # ability damage = ability % × this (scales per node)
var armor := 0.15          # fraction of damage blocked (0.25 = 25%)
var speed := 100.0         # 100 = average; higher acts more often
var stability := 100       # Break meter size (universal 0-100 scale)
var constitution := 100    # resistance to Break: incoming Pressure × 100/constitution
var pressure := 0
var resource_name := ""    # "Rage" or "Mana" (heroes only)
# BATCH JL §2 — SAP's DOOR IS THE BAR ITSELF. Some fifty lines in the game add to it — the turn-start drip, a cast's own
# gain, Rage on a blow taken, a potion, a refund, every card that hands some back — and none of them passes a function, so
# the one place every gain passes is this setter: while Sap stands, what the bar would rise by is cut by `SAP_CUT`,
# rounded in the bearer's favour. A write that lowers the bar is untouched; a write that pays and gains at once (`_resolve`'s
# price line) is cut on what is left of the rise. A spec's own meter is not the bar: Focus, Mercy and Resonance ride
# `second_resource`, and Faith is a counter of its own.
#
# BATCH JN §0.1 — AND THE CLERIC GAINS HALF, AT THIS SAME DOOR (the designer's, cold since JH). His class cuts every rise
# of his bar in a fight by `CLERIC_MANA_CUT`, rounded in his favour as Sap's is — the turn-start drip, a card's gain, a
# potion drunk in the fight, a refund, all of it, because all of it passes here. The cut is the field `mana_gain_cut`,
# armed by `battle._spawn_units` once his opening bar is settled: the bar he walks in with is no gain. Sap and the cut
# both stand on a galled-and-sapped Cleric, each on what the other leaves. What a bar gains outside a fight (the
# map's potion, an event, a zone's restoring) never reaches this setter and is not cut.
var resource := 0:
	set(v):
		if v > resource and has_status("sap"):
			v -= int((v - resource) * SAP_CUT)
		if v > resource and mana_gain_cut > 0.0:
			v -= int((v - resource) * mana_gain_cut)
		resource = v
var max_resource := 100
# Secondary class resource: Holy Cleric Mercy (0-5), Mage Arcane Resonance
# (0-5; 0-8 while Overcharge is active).
var second_resource_name := ""
var second_resource := 0
var second_max := 100
# BATCH GK — THE ENGINES THIS UNIT HOLDS, in engine-slot order, replacing the
# one `passive_id` a spec stamped. An engine's id is its passive id (`bloodrage`,
# `pack` …) and a hero may hold TWO, so every read is `has_engine(id)` — a single
# string could only ever answer for one of them. Heroes get theirs from their
# engine runes at spawn; companions and enemies hold none.
var engines: Array = []
var crit_bonus := 0.0      # from talents
var parry_bonus := 0.0     # from talents
var parry_chance := -1.0   # spec stat-block base; -1 = role baseline (battle.gd) — a hero's config carries the baseline itself (HO §0)
var block_chance := 0.0    # Block: fully negates an incoming attack (pure tanks)
var dmg_bonus := 0.0       # global damage multiplier bonus (relics)
var type_dmg_bonus := {}   # dmg_type -> bonus fraction (relics)
var bleed_buildup := 0     # bleeds out at 100
var renewal_early := false # feat/mender-core — a living Mender stands, so this hero's Renewal answers a hit (stamped by `battle._reread_menders`)
var wounds_hold := false   # feat/butcher-core — a living Butcher holds this enemy's wounds (stamped by `battle._wounds_hold`'s readers)
var resists := {}          # dmg_type -> fraction reduced (negative = vulnerable)
var abilities: Array = []
var cooldowns := {}        # ability display_name -> turns until usable again
var mana_regen_bonus := 0        # class passive: Mage Evocation
var healing_received_mult := 1.0 # class passive: Cleric Holy Conduit
var mana_gain_cut := 0.0         # class: the Cleric's Mana gain cut (JN §0.1), armed at spawn once the bar is settled

var broken := false         # Broken: defenses down (since feat/shared-mechanics no longer crit vulnerable)
# feat/shared-mechanics — BREAK ESCALATION (`design/draft-and-builds.md` §4, *Break changes*, the designer's, 21 Dec): each time
# the same ENEMY is Broken in a fight, its meter needs 50% more pressure to Break again — 50% of its STARTING size, added per
# Break (100, then 150, then 200). `break_base` is the size it started the fight with (taken at its first Break), `times_broken`
# how often it has Broken; the new size is written where the Break ends (`recover_from_break`), so the bar reads `Break n/150`
# from the turn it stands up. A hero's meter does not escalate (the rule is about Break loops on an enemy).
const BREAK_ESCALATION := 0.5
var times_broken := 0
var break_base := 0
var broken_pending := false # will lose its next turn
var broken_extra_turns := 0 # Overpower holds the Broken window open longer
var dead := false
var next_time := 0.0        # position on the initiative timeline
var is_ranged := false      # ranged units can't be parried; Tripwire skips them
var is_boss := false        # bosses cannot be Stunned unless Broken
# BATCH KE §1 — ROOTBOUND (the Withered Warden's; the designer's ruling, *Kill the grove first*): the share of the damage that
# reaches this body it does not take while any other body of its warband stands (`rootbound_cb` answers that, asked at the two
# doors by `_rootbound_cut`). 0 on every body whose data does not carry it. Break damage is never cut.
var rootbound := 0.0
# BATCH KS — THE ICEWROUGHT TITAN's QUESTION (the designer's *Thaw the Entombed*), two fields of its data, false on every other
# body: `cold_aim`, its damaging blows aim at the hero with the most Chilled stacks (`battle._cold_aim_pool`); and `entombs`, a
# hero its own chill freezes stays Frozen until cleansed or until this body falls (`battle._freeze_turns`, `_thaw_entombed`).
var cold_aim := false
var entombs := false
# BATCH KT — THE HOLLOW CROWN's QUESTION (the designer's *Heed the Edict*): true from the moment this body's Royal Edict resolves
# until the start of its own next turn, or its fall (`battle._edict_lapse`); while any living body's is true, each ability a hero
# uses but its basic attack costs that hero a share of its maximum health (`battle._edict_stands`, read in `_resolve`). False on
# every body that never issued one.
var edict_standing := false
var enemy_role := ""        # "tank"/"support"/"damage" — heal-AI priorities
# BATCH BL §2 — the enemy's KIND ("shieldmaster"), set from the roster config so
# the recap can aggregate three Shieldmasters into one row. `unit_name` happens
# to be shared by instances of a kind today, but that is a name collision rather
# than an attribution: this field is the one the ledger keys on.
var enemy_kind := ""
# BATCH BL §1 — THE DECLARED ACTION. ONE store for both flavours of declaration:
# an ordinary intent lands on this unit's next turn, and a WIND-UP is simply a
# declaration with `turns` 2. The `charging` status survives as the visible chip
# and the cancel hook the turn loop already checks, but it no longer carries a
# stored ability name of its own — that would be a second declared-action
# mechanism sitting beside the first, which is exactly what §1 forbids.
# Keys: ability (Ability), target (BattleUnit), category, detail, turns, logs.
var intent := {}
var is_companion := false   # Beastmaster summon: no turns, fights alongside
var companion_kind := ""    # "ursus" / "canis" / "aguila"
var beasts: Array = []      # the Beastmaster's active summons (on the hunter;
							# one element normally, two under The Pack)
var pack_master: BattleUnit  # the hunter this companion belongs to (on the beast)
var loyalty := {}           # Beastmaster: per-beast Loyalty stacks (on the hunter)
var bestial_hp_bonus := 0    # Bestial Wrath (Ursus): doubled health, reverted on expiry
var bestial_armor_bonus := 0.0
var vigor_hp_bonus := 0      # Spirit Bond perfect: +10% max health, reverted on expiry
# ---------- THE `rune_` COUNTERS (BATCH EM) ----------
#
# **THE CHARTER: A RUNE IS DISCONNECTED FROM THE TALENT TREES.** It modifies
# stats and resources, and the mechanics and values of core abilities, draft
# abilities and passives — never a talent node. EJ sized the gap at 59 clauses
# in 32 runes writing a live node's own counter; EM re-keyed 56 of them onto
# fields of their own. **A `rune_X` beside an `X` below is one of those 56**,
# and the pattern is BATCH AL's, shipped three times before this batch existed
# (`rune_grudge_bonus`, `rune_vigil_bonus`, `rune_on_edge_ranks`).
#
# **THE RULE THAT TRAVELS WITH IT, AND GETTING IT BACKWARDS IS SILENT:**
# a THRESHOLD takes the MAX of the two sources and a PAYOUT SUMS them. A summed
# threshold fires early and a maxed payout underpays, and neither throws.
# **All 56 are payouts** — every one is a magnitude its read site sums, and the
# `> 0` tests beside them are presence tests rather than thresholds. On the Edge
# is still the only threshold any rune shares, and it is still AL's.
#
# **A PRESENCE TEST MUST READ BOTH HALVES OR THE RUNE PAYS NOTHING.** `if
# u.spread_ranks > 0` on a hero holding the rune and NOT the node is false, and
# nothing throws — DP's Whispering Dark case, where two of a 100g rune's four
# clauses would have gone silently dead. Every guard on a re-keyed field sums.
#
# **THE LAST THREE LANDED AT BATCH EN AND THE SET IS CLOSED.**
# `divine_presence_pct`, `entropy_ranks` and `pleasure_pct` are per-turn drips
# that exist only as their node, so EM had nothing underneath them to re-point
# onto and put four options to the designer instead. **EN took option A: each
# gets a field of its own, and the drip's existing tick sums the pair** — there
# is no second tick, because a hero holding the rune AND the node would then be
# paid twice, which is a magnitude moving and the one thing the re-key forbids.
# **All 59 are re-keyed now, so `check_em` §4 asserts the set is EMPTY rather
# than naming three.** All three are PAYOUTS and all three guards are presence
# tests, exactly as EM's 56 were — measured, not assumed by analogy.
# ---- Beastmaster lane-tree talents (Batch 30; re-specced by BATCH AY) ----
# EVERY COUNTER BELOW IS ADDITIVE (the AR/AS/AT/AV/AW/AX form): the payload
# holds the MAGNITUDE in the units its read site sums, and the read site
# applies no step of its own. The two named `_step` hold the INCREASE on a
# base the kit already pays without the node (AV's `guardian_step` precedent).
var wild_communion_step := 0.0  # +% on the passive's own 5% strike step per
                             # stack. A FLOAT, and deliberately NOT in
                             # Runes.STAT_INT_KEYS: the Rune of the Deep Bond
                             # pays 1.5 and an int coercion would round it to 1
                             # with nothing crashing (AT's `conduit_step`).
var rune_wild_communion_step := 0.0 # rune-owned: the Deep Bond +1.5, the Shared Wild +1.5
var unbroken_watch := 0      # Loyalty gained on a turn the beast took no damage
var absolute_step := 0.0     # +% on the Pack Bond boon's own 20% step per
                             # stack. A FLOAT for the same reason.
var rune_absolute_step := 0.0 # rune-owned: the Deep Bond +3.0
var devoted_fury := 0        # Bestial Wrath: +N turns per Loyalty stack
var steadfast_bond := 0      # % of a dead beast's Loyalty that endures
var ancient_pact := 0        # the boon step DOUBLES; the beast is unhealable
var lone_bond := 0           # one beast per fight — AND the Loyalty it arrives
                             # at (the gate and the magnitude in one field,
                             # AW's `judgement` / AX's `avatar_ruin` precedent)
var quick_whistle_ranks := 0 # turns shaved off the shared Swap cooldown
var rune_quick_whistle_ranks := 0 # rune-owned: the Turning Pack +1
var momentum_ranks := 0      # +% companion dmg per distinct beast fielded
var rune_momentum_ranks := 0  # rune-owned: the Turning Pack +8, the Shared Wild +8
var shared_devotion := 0     # Loyalty every OTHER beast gains on summon/swap
var herald := 0              # ADDITIONAL targets an arrival effect strikes
var menagerie := 0           # % of the boon an absent summoned beast keeps
var no_beast_left := 0       # free summons armed by a beast's death
var no_beast_left_loyalty := 0  # Loyalty a free-summoned beast arrives at
var wild_rotation := 0       # swap has no cooldown — AND the Loyalty cap it
                             # imposes as its cost (gate and magnitude in one)
var masters_aim_ranks := 0   # Quick Shot +% of Attack
var rune_masters_aim_ranks := 0 # rune-owned: the Loosened Straps +12
var companion_hp_pct := 0.0  # Beast Within: +% companion max health
var rune_companion_hp_pct := 0.0 # rune-owned: the Shared Wild +0.05
var deep_reserves_ranks := 0 # Spirit Bond +% max Mana
var instinctive := 0         # Quick Shots Hunter's Instinct empowers (total)
var symbiosis := 0           # % max Mana restored per companion strike
var vengeance := 0           # beast death -> inherit its boon for the BATTLE
var vengeance_dmg := 0       # ... and +% damage for as long as it holds
var lone_hunter := 0         # no companion: % less cost (gate AND magnitude)
var lone_hunter_dmg := 0     # ... and +% damage
var one_soul := 0            # capstone: shared health pool, double Loyalty
var apex := 0                # capstone: extra Quick Shot strike, KC resets
var the_pack := 0            # capstone: two beasts active at once
var vengeance_kind := ""     # which boon Vengeance carries while it lasts
var kinds_summoned := {}     # beasts fielded this fight (Feral Momentum et al)
var beast_committed := false # Lone Bond: a REAL summon has been spent (Call
                             # of the Wild writes kinds_summoned but never this)
var free_summons := 0        # No Beast Left: how many summons are still free
var no_heals := false        # Ancient Pact: this beast rejects all healing
# ---- Batch AN §3: the battle modifier ----
# A modifier holds for one battle, so it is stamped on every body it binds —
# unit at spawn rather than checked per-unit at a read site. Each field has
# exactly ONE read site, named beside it — which is what lets a modifier be
# authored as a stamp rather than as six conditionals scattered through the
# damage pipeline. Defaults are the no-modifier values, so a battle with no
# modifier runs the pre-AN code path byte for byte.
var mod_ignore_armor := false  # Brittle    — read in effective_armor()
var mod_speed_add := 0.0       # Leaden     — read in effective_speed()
var mod_break_recovery := 1.0  # Fractured  — read in recover_from_break()
var mod_barrier_mult := 1.0    # Porous     — read in _barrier_absorb()
var mod_no_heals := false      # Bloodless  — read in heal_amount()
var mod_cost_mult := 1.0       # Warded     — read in battle._eff_cost()
# Batch AQ's six, same rule: one field, one read site, default = no modifier.
# mod_bd_mult is an INTEGER PERCENT (100 = unchanged) so the Break block can
# stay integer arithmetic end to end — see the hold_bd cut it sits beside for
# why that matters there.
var mod_bd_mult := 100         # Muffled    — read in take_hit()'s Break block
var mod_status_turns := 0      # Fleeting   — read in laid_turns()
var mod_no_break := false      # Deadened   — read in take_hit()'s Break block
var mod_no_regen := false      # Thin Air   — read in battle._player_turn()
var mod_bleed_add := 0         # Bloodletting — read at battle's on-hit bleed
var mod_recoil := 0.0          # Mirrorbound  — read at battle's recoil site
# BATCH IO §1 — THE LONG SILENCE, one flag and its two pieces of bookkeeping, all read in `silenced()`:
# the abilities this unit has used this fight (booked at `battle._resolve`'s spend line, a cast and
# never a counter) and the one it may always use, its basic attack (stamped with the flag).
var mod_silence := false       # The Long Silence — read in silenced()
var silence_spent := {}        # display_name -> true, this fight
var silence_basic := ""        # the one ability the Silence never refuses
# One Soul: EVERY member of the bond, self included — the hunter and each of
# his living beasts. BATCH AY §1 made it an Array because The Pack fields two
# beasts, so the bond spans THREE bodies and a single partner pointer could
# only ever hold the newest (the older beast kept a stale link the hunter no
# longer answered). Empty = no bond. battle._sync_soul_bond is the ONE writer.
var soul_bond: Array = []
var _soul_guard := false     # re-entry guard while splitting
var damaged_since_turn := false  # Unbroken Watch bookkeeping
# ---- Sharpshooter Focus + lane talents (Batch 32, RE-AUTHORED BY BATCH AZ) ----
# EVERY COUNTER BELOW HOLDS ITS OWN MAGNITUDE IN THE UNITS ITS READ SITE SUMS
# (the AR/AS/AT/AV/AW/AX/AY form). §6 named three that had to be converted;
# every other node whose §3 magnitude is a NUMBER took the same treatment, which
# is reported rather than silently generalised (the AW/AX call). The four that
# are still honest FLAGS are marked as such — they buy a rule, not an amount.
var last_attack_target: BattleUnit = null  # Focus: the enemy worked last turn
# ── BATCH HB §4 — THE SHARPSHOOTER'S PITY METER, AND WHERE IT LIVES ──────────
# **A FIELD OF ITS OWN, NEVER `second_resource`.** FT found that field is already
# three currencies wearing one name (Mercy, Resonance, Focus), and Focus is the
# Sharpshooter's — a second meter folded into it would make every Focus reader
# pay the pity and every pity reader lose it on a target switch. **IT IS HEAVY
# PLATING'S SHAPE POINTED AT CRIT** (`plating_bonus` above): every ATTACK he
# lands that does not crit adds `PITY_CRIT_STEP` to his crit chance, and a crit
# resets it to zero — per cast since HC §5 (ruled), per hit before it. Like the
# plating it is fresh every battle (a unit is built per battle) and it has ONE
# writer, `battle._note_pity`, called once a cast. **AND IT IS FOCUS'S
# COMPLEMENT, NOT ITS COPY**: Focus is per TARGET and clears on a switch; this is
# per ATTACK and survives one. No cap is written: the reset is the governor, and
# an attack that meets a total at or past a certainty crits and zeroes it, so the
# meter can buy at most one certain crit before it starts again.
var crit_pity := 0.0         # crit chance, as a fraction, the misses since his last crit bought
var same_target_turns := 0   # Unwavering: consecutive turns on that same enemy
var lethal_eye_ranks := 0    # Executioner's Eye: percentage POINTS of crit mult
var consistent_aim := 0      # Consistent Aim: percentage POINTS SUBTRACTED from it
var deep_focus := 0          # Deep Focus: points the CONVERSION POINT drops
var rune_deep_focus := 0      # rune-owned: the Deep Sight +8
var unwavering := 0          # Unwavering: extra Focus per consecutive turn (ramp)
var perfect_form := 0        # Perfect Form: Focus granted by a crit
var rune_perfect_form := 0    # rune-owned: the Deep Sight +20
var tunnel_vision := 0       # Tunnel Vision: percentage POINTS of crit chance, ±
var bonecracker_ranks := 0   # Bonecracker: percentage points of damage vs Broken
var rune_bonecracker_ranks := 0 # rune-owned: the Narrow Gap +12, the Level Aim +12
var opp_aim_step := 0.0      # Opportunist's Aim: the INCREASE on Powershot's own
                             # 2% per full Break point (a `_step`, and a FLOAT —
                             # it must stay OUT of Runes.STAT_INT_KEYS)
var sundering_shot := 0      # Sundering Shot: Break damage applied by a crit
var exposed_nerve := 0       # Exposed Nerve: gate AND magnitude — crits apply
                             # Exposed, and he deals +N% to Exposed enemies
var no_cover := 0            # FLAG: attacks cannot be made to miss (a bypass)
var overkill := 0            # FLAG: kill overflow carries, and keeps Focus whole
var muscle_memory_ranks := 0 # Muscle Memory: Focus added to each attack's gain
var rune_muscle_memory_ranks := 0 # rune-owned: the Long Draw +10, the Level Aim +10
var opening_volley := 0      # Opening Volley: the Focus he opens a fight holding
var rune_opening_volley := 0  # rune-owned: the Long Draw +60
var follow_through := 0      # Follow-Through: cooldown turns a crit ticks off
var second_nature := 0       # Second Nature: TOTAL held-breath shots (base 1)
var snap_shot := 0           # Snap Shot: how many free abilities each fight
var snap_used := 0           # how many of them have been spent
var spray := 0               # Spray of Arrows: extra random enemies struck
var one_shot := 0            # capstone: the Focus THRESHOLD One Shot fires at —
                             # gate and magnitude in one field (AW's `judgement`)
var through_and_through := 0 # FLAG: ignore ALL armor; crits refund Mana
var rapid_fire := 0          # capstone: % chance an ability skips its cooldown
# ---- Survivalist lane talents + trap state (Batch 33, RE-AUTHORED BY BA) ----
# EVERY COUNTER IS ADDITIVE: it writes its own magnitude in the units its read
# site sums, so a node and a rune each pay what they advertise, alone and
# stacked. FLAGS (a bare 1) are RULES, not amounts — they are named as such.
var potent_ranks := 0        # Potent Toxins: FLAT poison damage per stack (8)
var rune_potent_ranks := 0    # rune-owned: the Weeping Wound +2, the Long Hunt +1
var coated_blades := 0       # FLAG: basic attacks apply Poison 2t + Cripple 2t
var rune_coated_blades := 0   # rune-owned: the Weeping Wound +1
var virulence_ranks := 0     # Distillate: EXTRA poison stacks per application (2)
var slow_acting := 0         # FLAG: half tick, double turns, sticky, +Slowed 3t
var creeping_death := 0      # FLAG: any status on a Poisoned enemy refreshes it
var necrosis := 0            # Poisoned enemies take +N% from ALL sources (35)
var quartermaster := 0       # FLAG: allies' basic attacks apply HIS Poison
                             # (the id sv_plague carries it; PLAGUE BEARER, and
                             # the concept, are GONE — see the Batch BA block)
var wire_ranks := 0          # Reinforced Wire: tripwire +N% of Attack (35)
var rune_wire_ranks := 0      # rune-owned: the Long Hunt +10
var quick_rigging := 0       # Snare Trap cooldown reduction (2) + snares Cripple
var cruel_ranks := 0         # traps deal +N% damage (50)
var rune_cruel_ranks := 0     # rune-owned: the Long Hunt +15
var snap_shut := 0           # FLAG: tripwire also bites ranged attackers
var caught_fast := 0         # trap victims cannot be healed for N turns (5)
var bone_breaker := 0        # traps apply N Break damage (90)
var deadfall_network := 0    # the trap CAP it installs (3) — gate AND magnitude
var hit_and_run := 0         # applying a status grants Elusive for N turns (2)
var scavenger_ranks := 0     # +N% max Mana on enemy death (25)
var rune_scavenger_ranks := 0 # rune-owned: the Carrion Wake +16
var field_medic := 0         # turn start: cleanse N debuffs from random allies (2)
var rune_field_medic := 0    # rune-owned: the crest Fellowship's cleanses, summed at the same site (HO §3b)
var vulture := 0             # +N% vs enemies with 3+ different statuses (60)
var rune_vulture := 0         # rune-owned: the Carrion Wake +30
var ghillie := 0             # N% less likely to be targeted while allies live (65)
var improvised := 0          # how many opening abilities start no cooldown (2)
var improvised_used := 0     # how many of them have been spent (AZ's `snap_used`)
var perfected_toxin := 0     # capstone: his Poison is sticky, never expires, and
                             # its tick RISES by N each turn it persists (2).
                             # The id sv_epidemic carries it; EPIDEMIC's
                             # field-wide infection is GONE (reserved space)
var whole_forest := 0        # capstone: tripwire never expires, bites everything
var force_of_nature := 0     # capstone: Trapper's bonus as a percentage (20),
                             # and it applies to the WHOLE party
# BATCH BD — SAME FIELD, DIFFERENT UNIT, which is the class of change that
# fails silently: this counted ARMED TRAPS and now counts CHARGES REMAINING on
# the ONE deadfall a cast places (3, or 4 on a perfect rig). Every read site
# moved with it — the spring decrements it, and the trap cap counts a deadfall
# with charges left as exactly ONE occupant rather than as three traps.
var deadfall_armed := 0      # charges left on the placed deadfall (0 = none out)
var deadfall_dormant := 0    # turns it must rest before it can spring again (2)
var tar_pit_armed := false   # BATCH LV — a Tar Pit is out, waiting for the next enemy to act
# `deadfall_aims` IS DELETED, not left unreachable (the BA precedent): the
# perfect no longer names a victim, so the array could never be non-empty and a
# later batch could otherwise write one.
var companion_power := 0      # talents: extra damage on companion attacks
# Fixed-tree talent stats (0/0.0 = not learned). See talents.gd for sources.
var bleed_bonus := 0          # Savagery: extra Bleed on bleed-building abilities
var bloodrage_step_bonus := 0.0  # Unstoppable: adds to Blood Frenzy's 2%/step
var rune_bloodrage_step_bonus := 0.0 # rune-owned: the Boiling Blood +0.5, the Broad Path +0.25
var frenzy_floor := 0.0  # Blood Frenzy v2: half the peak bonus this battle
                         # (fraction; ratchets up, never resets mid-battle —
                         # units are built fresh each battle)
var rage_spent := 0      # Blood Frenzy v3 (Batch CZ §1): Rage that has LEFT
                         # this unit's bar this battle — the second term, and
                         # the only one he controls. Fresh per battle, like
                         # `frenzy_floor`, because units are built each battle.
var scar_tissue_ranks := 0    # Scar Tissue: floor keeps 85% of the peak; 2 =
                              # Unstoppable was taken too, so it keeps 100%
var deathwish_ranks := 0      # Deathwish: +25% damage below 35% health
var bloodied_momentum_ranks := 0  # Bloodied Momentum: 40 Rage per kill
var second_wind := 0          # Second Wind: first drop below 25% grants 60 Rage
                              # and clears every cooldown
var second_wind_used := false
# Batch AJ fields — each read at exactly ONE site, the discipline the rune
# fields above follow (the changelog names the sites):
var opening_rage := 0         # First Blood: Rage in the tank at battle start
var overkill_reset := 0       # Overkill (Berserker): a kill clears Hack and
                              # Slash and Wildstrikes cooldowns. NOT `overkill`
                              # — the Sharpshooter's talent of the same name
                              # has owned that field since Batch 32, and the
                              # two do entirely different things
var measured_cancels_reckless := 0  # Measured Rage + Reckless Fury: the
                              # damage-taken term is cancelled outright
var battle_shout_node := 0    # Battle Shout node: 1 = granted here, 2 =
                              # upgraded onto an already-earned copy
var rampage_upgraded := 0     # Rampage capstone onto an earned copy: the
                              # kill-recast may chain twice a turn, not once
var rampage_chains := 0       # runtime: chains used this turn (reset each turn)
# Batch X authored-rune fields — each read at exactly ONE battle.gd site
# (the relics hook-audit discipline; the changelog lists the sites):
var blood_pact := 0           # Exsanguination rune: NEGATIVE threshold shift —
                              # enemy bleedouts pop at 100+pact and pay 15%
var rune_lifesteal := 0.0     # Vampiric Rune: attacks heal this fraction of damage dealt
var rune_execute_bonus := 0.0 # Reaper rune: bonus damage vs targets under 35% HP
var rune_bd_bonus := 0.0      # Breaker runes: Break-damage multiplier bonus
# Batch AA authored-rune field, same discipline:
var rune_resist_pierce := 0.0 # White Flame rune: thins a target's POSITIVE
                              # resistance to the attacker's damage type; a
                              # weakness (negative resist) is left alone
var exsanguination := 0       # capstone: 35% bleedouts, full buildup chains on
var undying_rage := 0         # capstone: below 25% cannot die, +50% damage
var undying_rage_used := false
var bleedouts_this_battle := 0  # enemies bled out so far
var pierce_bonus := 0.0       # flat armor penetration from talents
var dmg_taken_bonus := 0.0    # Reckless Fury: takes more damage
var enraged_ranks := 0        # Enraged: stacks when dropping below 50% HP
var enraged_stacks := 0       # current Enraged stacks (max 3)
var enraged_timer := 0        # turns left on the Enraged buff
var unrelenting_ranks := 0    # Unrelenting Assault: +con when dropping below 25%
var unrelenting_cd := 0
var precision_ranks := 0      # Precision Strikes: crit vs dazed/crippled/exposed
var opportunist := 0          # Opportunist: counter enemy misses AND parries with Overpower
var blade_crit_ranks := 0     # Seasoned Fighter node: crit for Lunge/Overpower
var swordsmanship_parry := 0.0 # Swordsmanship: the perfect Guard Change parry spike
var rune_swordsmanship_parry := 0.0 # rune-owned: the Still Wrist +0.05
var high_guard := 0           # High Guard: -40% damage 3 turns after parrying
var dominant_ranks := 0       # Dominant Presence: armor per debuff applied
var debuffs_applied := 0
var unkillable_ranks := 0     # Unkillable: heal on block
var elem_weak_ranks := 0      # Elemental Weakness: Crushing Blow resist shred
var tank_spank_ranks := 0     # Tank and Spank: Mocking Blow always empowers an ally
var ricochet_ranks := 0       # Richocet: chance to stun on block
var endurance_ranks := 0      # Endurance: +3%/rank armor per unhealed turn
var endurance_stacks := 0
var healed_externally := false
var iron_will_ranks := 0      # Iron Will: -12%/rank damage taken per own debuff
var sundering_ranks := 0      # Sundering: Crushing Blow BD splash to Adjacent
var tenacity := 0             # Tenacity: +15 max HP per Heavy Plating block
var tenacity_hp_gained := 0   # battle-long gains (excluded from the run save)
var rally := 0                # Rally: party +30% healing for 3t per HP block
var shield_mastery_ranks := 0 # Shield Mastery: Shieldwall's stance +2 turns/rank
var plating_bonus := 0.0      # Heavy Plating v2: +8% Block per unblocked hit
                              # (cap +40%; any Block resets it; fresh per battle
                              # like frenzy_floor — units are built each battle)
# Warden lanes (Batch H; magnitudes re-authored in Batch AL, where a node
# became a whole exclusive row instead of one of three ranks). See talents.gd
# for the node text.
var plate_discipline_ranks := 0  # Plate Discipline: the plating climbs +12%/rank faster
var battered_ranks := 0       # Battered Not Broken: blocks shed 30/rank own Break
var provoke_ranks := 0        # Provoke: Mocking Blow taunts +2 foes/rank
var spite_ranks := 0          # Spite: attackers take 30%/rank of dealt damage back
var bruising_ranks := 0       # Bruising Guard: blocks deal 30/rank BD to the attacker
var spite_break := 0          # …and its cross-row half: Spite's reflect builds Break too
var grudge_ranks := 0         # Grudge: +25%/rank damage vs enemies he taunts
var rune_grudge_bonus := 0.0  # the Rune of Grudges' own, smaller share of the same term
var rallying_cry := 0         # Rallying Cry: allies regain N% resource at his turn
var bulwark_ally_block := 0   # Bulwark Line: Shieldwall grants allies +N% Block chance
var shared_vigil_ranks := 0   # Shared Vigil: allies -12%/rank damage while he's >50% HP
var rune_vigil_bonus := 0.0   # the Rune of the Standard's own, smaller share of it
var steadfast_ranks := 0      # Steadfast: absorbs 60%/rank of a blow felling an ally
var immovable := 0            # Immovable (capstone): cannot be Broken
var immovable_noted := false  # one proc log per battle, not one per hit
var hold_line_upgraded := 0   # Hold the Line capstone landing on an earned copy
var vengeful_guardian := 0    # Vengeful Guardian (capstone): first block each turn
var vengeful_ready := true    # answers with Crushing Blow; re-arms at his turn
var seasoned_def_bonus := 0.0 # Defensive Stance: deeper damage-taken cut
var rune_seasoned_def_bonus := 0.0 # rune-owned: the Bared Guard -0.15
var seasoned_off_bonus := 0.0 # Aggressive Stance: bigger damage-dealt bonus
# BATCH HL §3 — THE AGGRESSIVE GUARD'S DAMAGE DEALT, RULED AT +30% (it was +15%).
# The Defensive guard's cut stays 15%, and both downsides stay 10%. One constant,
# read by the strike loop, the chip, and Formless's upside in `battle.gd`.
const SEASONED_AGG_DEALT := 0.30
var rune_seasoned_off_bonus := 0.0 # rune-owned: the Bared Guard +0.1
var stance := "aggressive"    # Swordmaster guard (aggressive|defensive), fresh each battle
# Swordmaster lanes (Batch F; magnitudes re-authored in Batch AK, where a
# node became a whole exclusive row instead of one of three ranks). See
# talents.gd for the node text.
var killing_edge_ranks := 0   # Killing Edge: +15% crit while Aggressive
var overwhelm_ranks := 0      # Overwhelm: +8% damage per debuff on the target
var tempo_ranks := 0          # PIVOT (EL: was named Tempo): stance switch grants +30% damage 2 turns
var bracing_ranks := 0        # Bracing: +30 Constitution while Defensive
var deflection := 0           # Deflection: parry works against ranged attacks
var pressure_point_ranks := 0 # Pressure Point: Pommel Strike +30 BD
var guard_change_bd := 0      # Sunder Guard: Guard Change's BD, to EVERY enemy
var no_quarter_ranks := 0     # No Quarter: Breaking an enemy grants 45 Rage
var punishment_ranks := 0     # Punishment: Overpower +60% vs Broken
var off_balance_ranks := 0    # Off Balance: all damage +20% vs Broken
var off_balance_wide := 0     # Off Balance + Punishment: Exposed/Crippled count too
var lunge_upgraded := 0       # Lunge node on an earned Lunge: both debuffs, any stance
var execute_upgraded := 0     # Execute capstone on an earned Execute: 35%, free vs Broken
var untouchable := 0          # Untouchable: Defensive parries negate + Pommel counter
var guard_breaker := 0        # Guard Breaker: Broken recovery refills the meter to 50
# Pyromancer tree (Batch AR — the Overburn re-author). All 24 ids survived
# and re-specced in place; these are the fields the new nodes read. Several
# are ADDITIVE MAGNITUDES rather than rank counts, so a node and a rune can
# both feed one and each still pays exactly its advertised number: the node
# writes 4 into accelerant_ranks and the Rune of the Long Burn writes 1, and
# the read site adds percentage points. See talents.gd for the node text.
var accelerant_ranks := 0     # Accelerant: Burn ticks +N points of Attack
var rune_accelerant_ranks := 0 # rune-owned: the Long Burn +1
var cinder_trail_ranks := 0   # Cinder Trail: Fireball's Burn lasts +N turns
var conflagration_ranks := 0  # Conflagration: Flamewave applies +N turns
var rune_conflagration_ranks := 0 # rune-owned: the Cinder Trail +1
var explosive_ranks := 0      # Explosive Force: a fire crit extends Burn +N turns
var wildfire_spread := 0      # Wildfire Spread: Wildfire lights the unburnt first
var ember_wind := 0           # Chain Ignition: a burning death splits its Burn
var ember_consumed := false   # Chain Ignition already released this corpse
var burn_at_death := 0        # Burn turns left when this unit died
var burn_tick_at_death := 0   # tick snapshot for the Chain Ignition transfer
# BATCH BS §3 — THE INFERNO LANE, RE-AUTHORED AS DEFENCE. The eight node ids
# survived; SIX FIELDS DID NOT, and they were DELETED WITH THEIR READ SITES
# rather than re-pointed in place, because every one of them changed what it
# MEANS and that is the failure mode nothing complains about (the BH
# `fervor_step` / BA `plague_bearer` precedent). Gone with Overburn's drain:
# `fire_walker`, `invigorating_ranks`, `heat_haze_ranks`, `kiln_forged`,
# `ash_lung`, `cauterise` — and the old `forge_body`, which measured a bill
# that no longer exists. NO RUNE WROTE ANY OF THE SEVEN (audited, BS §4), so
# nothing needed re-pointing; a later rune landing on one of the names below
# would be writing a field with a new meaning, which is why the names moved.
var ember_shroud := 0         # Ember Shroud: -N% damage taken while ANY enemy Burns
var ashen_skin := 0           # Ashen Skin: +N points of fire resistance (lands at spawn)
var ashen_skin_heal := 0      # Ashen Skin: a Burn tick HE applied heals him N% of it
var heat_haze := 0            # Heat Haze: a BURNING attacker has an N% chance to miss him
var backblast := 0            # Backblast: heals N% of maximum, once, under 40% health
var backblast_used := false   # once per battle, and the flag is what makes that true
var kiln_forged_at := 0       # Kiln-Forged: no single hit kills while N+ enemies Burn
var ash_lung_pct := 0         # Ash Lung: N points both ways, per burning enemy, uncapped
var focused_flame := 0        # Focused Flame: Detonation's Burn bonus 250% -> 325%
var pressure_cooker := 0      # Pressure Cooker: +25 Break damage on a Burning target
var aftershock := 0           # Aftershock: Detonation re-lights what it consumed
var crucible := 0             # Crucible: consumed Burn refunds 2 Mana a turn, not 1
var total_commitment := 0     # Total Commitment: the neighbours' Burn goes in too
var cataclysm := 0            # capstone: Detonation eats the WHOLE field's Burn
# --- Pyromancer machinery with NO NODE behind it since Batch AR. ---
# The first four are RUNE-ONLY content now and keep their read sites, because
# a rune whose node is gone wants re-authoring, not silent death (AR §4): the
# Rune of the Blast Radius and the Rune of the Long Burn feed supernova_ranks,
# the Long Burn also feeds molten_ranks, the Blast Radius feeds
# blast_radius_ranks, and the Rune of the Cinder Trail was RE-POINTED onto
# rune_cinder_ember when the node took cinder_trail_ranks for a new meaning.
# pyromaniac_ranks is the one counter with no read site left — Inferno Master's
# per-turn step does not exist under Overburn, and inventing one would be the
# guess AR §4 forbids, so the White Flame's middle clause is FLAGGED as inert.
# The rest is unreachable machinery, kept the way the vault keeps an ability.
var supernova_ranks := 0      # RUNE-ONLY: Detonation crit chance
var molten_ranks := 0         # RUNE-ONLY: burning enemies bite softer
var blast_radius_ranks := 0   # RUNE-ONLY: Detonation consumes 25%/point more Burn
var rune_cinder_ember := 0    # RUNE-ONLY: Fireball embers a second enemy
var pyromaniac_ranks := 0     # INERT: the White Flame writes it, nothing reads it
var seeding_ranks := 0        # no node: Seeding Embers
var seeding_consumed := false
var melt_ranks := 0           # no node: Melt Armor
var melted := 0.0             # armor shredded off THIS unit by Melt Armor
# ASHES OF AL'AR (Batch BB §6). It was a Pyromancer talent until AR removed
# every defensive option from that spec, and its field sat here with NO WRITER
# AT ALL — kept, gated `> 0`, waiting for a home. It has one now: the ability of
# the same name in all three MAGE SPEC POOLS, earnable by any Mage from a zone
# boss. (BB put it in `CLASS_POOLS["mage"]` as well; DY §3 deleted that dict,
# and the three spec-pool entries are the ones the live draw has always read.)
# `ashes_return` HOLDS A REAL MAGNITUDE (the percentage of maximum health handed
# back) rather than the old rank count behind a `randf() < 0.11 * ranks` roll —
# the additive form every batch since AR has used, and the roll had no business
# sitting behind a cast that costs a turn and a boss pick.
var ashes_return := 0         # Ashes of Al'ar: % of max HP the phoenix returns at
var ashes_used := false       # the phoenix rises once per battle
# feat/fight-modifiers — a hero's fight-only maximum-health gain (`hero_max_hp`), taken back off at the victory's sync as
# `tenacity_hp_gained` is; and the killing-blow ward (`death_ward`), the battle's, asked below every death refusal.
var mod_hp_gained := 0
var fight_ward_cb := Callable()
# feat/event-duel — THE ESSENCES a hero won at the Duel at the Cairn, copied from the party member at spawn: one entry a
# champion, {champion, name, kind, chance, words}. Read only through `essence_of` (the battle's three doors roll it, `_essence_roll`).
var essences: Array = []
var scorched_ranks := 0       # no node: Scorched Earth
var living_flame_ranks := 0   # no node: Living Flame
var implosion_ranks := 0      # no node: Implosion
var fuse_ranks := 0           # no node: Fuse
var white_heat_ranks := 0     # no node: White Heat
# Cryomancer tree (Batch AS lanes: Winter / Deep Freeze / Thaw).
# EVERY COUNTER BELOW IS ADDITIVE, not ranked: the node writes its own
# magnitude in the units the read site sums, so a rune writing the same field
# pays its advertised number alone AND stacked. Under the old `1 x step` form
# a rune's value silently inherited the node's multiplier.
var hungering_ranks := 0      # Hungering Cold: -N% damage per Chilled stack
var rune_hungering_ranks := 0 # rune-owned: the Long Winter +1
var hold_turns := 0           # Batch AT: turns this enemy has spent HELD. Written
                              # ONLY by battle._hold_sync (walking `_holds`) and
                              # zeroed at _hold_freeze; Shatter's damage reads it.
var frostbite_ranks := 0      # Brittle Ice: +N% crit chance against a HELD enemy
var rune_frostbite_ranks := 0 # rune-owned: the Bitter Grip +2
var piercing_ice_ranks := 0   # Piercing Ice: Ice Lance +N% critical damage
var hypothermia_ranks := 0    # Hypothermia: +N% damage taken per Chilled stack
var rune_hypothermia_ranks := 0 # rune-owned: the Killing Cold +2
var frigid_ranks := 0         # Frigid Grip: every Chilled stack slows N% harder
var rune_frigid_ranks := 0    # rune-owned: the Bitter Grip +3, the Long Winter +3
var frigid_bonus := 0.0       # ...stamped on the VICTIM when Chilled lands
var deep_chill_ranks := 0     # Deep Chill: Frostbolt applies +N stacks of Chilled
var splinter_ranks := 0       # Splintering Shards: Razor Ice ALWAYS strikes a 4th time
var whiteout_ranks := 0       # Whiteout: Blizzard applies N stacks to every enemy
var killing_frost := 0        # Killing Frost: +N points on the held-enemy window
var cold_snap_ranks := 0      # Cold Snap: a held enemy's Break fills N per turn
var bitter_cold_ranks := 0    # Bitter Cold: a freeze chills every OTHER enemy N times
var glacial_ranks := 0        # Glacial Economy: N% of max Mana back per freeze
var crystal_edge_ranks := 0   # Crystal Edge: Ice Lance +N% of Attack per Chilled stack
var rune_crystal_edge_ranks := 0 # rune-owned: the Long Winter +5
var honed_shards_ranks := 0   # Honed Shards: a release leaves N stacks of Chilled
var icy_resolve_ranks := 0    # Icy Resolve: Rime lasts N additional turns
var grasp_ranks := 0          # Winter's Grasp: N random Chilled enemies gain a stack
var second_prison := 0        # Second Prison: he can hold TWO enemies at once
var shattered_tempo := 0.0    # SHOCKWAVE (EL: was Shattered Tempo): a release pushes every OTHER enemy back
var absolute_zero := 0        # capstone: NO limit on how many enemies he holds
var eternal_winter := 0       # capstone: every enemy gains a stack each of his turns
# RUNE-ONLY (Batch AS §5). Numbing Veil's node became Glacial Prison; the
# read site is KEPT because the Rune of the Killing Cold still writes it.
var numbing_ranks := 0        # Chilled enemies miss N% more often
# UNREACHABLE BUT KEPT (the AR vault pattern — no node writes these and no
# rune does either, so each is gated `> 0` and can never be non-zero. Listed
# in the changelog so a later batch can re-node or delete them deliberately
# rather than rediscovering them.)
var icy_veins_ranks := 0      # no node: Icy Veins
var icy_veins_charge := 0.0   # no node: Icy Veins' armed bonus
var emp_frostbolt_ranks := 0  # no node: Empowered Frostbolt
var frost_ward_ranks := 0     # no node: Frost Ward
# Arcanist rework + tree (07-20). See talents.gd for the node text.
var overcharge_uses := 0      # Overcharge casts spent this battle
# BATCH AU: Overcharge's AUTHORED FALLBACK. When the ar_overcharge node lands on
# an Overcharge he already earned from the spec pool, the node buys a SECOND use
# instead of doing nothing. The allowance is decided in exactly one place —
# `overcharge_ready()` below — so the gate, the tooltip and the bot agree.
var overcharge_extra := 0     # extra uses per battle (the node's fallback)
var overcharge_mult := 0.5    # fraction of current stacks it grants (1.0 perfect)
var crit_streak := 0          # crits since the last Critical Mass proc
var res_cast_this_turn := false  # Resonant Core: has he cast yet this turn?
# Arcanist tree, RE-AUTHORED IN BATCH AT around escalation. Every counter is
# ADDITIVE — it writes its own magnitude in the units its read site sums.
var harmonics_ranks := 0      # Harmonics: extra Resonance from Arcane Explosion
var attunement_crit := 0      # Attunement: extra Resonance from a crit
var charged_bolts_ranks := 0  # Charged Bolts: % max Mana per cast, per 4 stacks
var resonant_core_ranks := 0  # Resonant Core: extra Resonance, first cast of a turn
var rune_resonant_core_ranks := 0 # rune-owned: the Resonant Core +1
var critical_mass_stacks := 0 # Critical Mass: Resonance on every 3rd crit
var cascade_stacks := 0       # Cascade: extra Resonance per cast at 10+ stacks
var conduit_step := 0.0       # Conduit: POINTS on the damage curve's step (FLOAT —
                              # never name this "_ranks" or Runes coerces 0.5 to 0)
var rune_conduit_step := 0.0  # rune-owned: the Resonant Core +0.5
var volatility_ranks := 0     # Volatility: % damage on Arcane Cannon
var volatility_recoil := 0    # Volatility: Cannon's recoil %, as a SET not an add
var temporal_ranks := 0       # Temporal Rift: % of a crit echoed at a random enemy
var suppressing_ranks := 0    # Suppressing Fire: % of Attack each Barrage bolt gains
var cannoneer_ranks := 0      # Cannoneer: extra Break damage per stack on Cannon
var terminal_velocity := 0    # Terminal Velocity: stacks above which Death Ray is free
var conversion_ranks := 0     # Conversion: % of damage taken paid as Mana
var on_edge_threshold := 0.0  # On the Edge: health % below which surviving pays
var on_edge_stacks := 0       # On the Edge: Resonance it pays
var feedback_ranks := 0       # Feedback Loop: % of recoil paid as Mana
var rune_feedback_ranks := 0  # rune-owned: the Unquiet Mind +20
var stable_ranks := 0         # Stable Alignment: single-hit cap, % of max health
var backlash_stacks := 0      # Backlash: Resonance per hit received
var siphon_ranks := 0         # Siphon: % of damage dealt restored as Mana
var event_horizon := 0        # Event Horizon: stacks above which he cannot be killed
# THE TWO CAPSTONES SWAPPED LANES IN BATCH AU. The step-doubling was
# Singularity's (Resonance) and the plain AoE was Magi's Wrath's (Overload) —
# crossed, because doubling the STEP is the Overload lane's entire thesis.
# Uncrossed now: Magi's Wrath carries the step, Singularity carries build rate.
var wrath_step_double := 0    # Magi's Wrath capstone: the damage curve's step doubles
var singularity_crit_build := 0 # Singularity capstone: extra Resonance per crit
var singularity_kill_build := 0 # Singularity capstone: Resonance per enemy killed
var perfect_conversion := 0   # capstone: ALL self-inflicted damage paid as Mana
# UNREACHABLE BUT KEPT (the AR vault pattern — gated `> 0`, reported rather
# than silently deleted, so a later batch can re-node or remove them
# deliberately). mindfulness_ranks, arcane_mastery_ranks and
# critical_mass_ranks are RUNE-ONLY: the Runes of the Unquiet Mind and the
# Wide Current still pay them and their read sites are kept on purpose.
# mana_attune_ranks and still_mind_ranks have no writer at all — the first
# because Siphon replaced it, the second because Still Mind's whole subject
# (Stabilize's floor) left the opening three, though Stabilize itself is
# earnable and still reads the floor.
var mindfulness_ranks := 0    # RUNE-ONLY: periodic extra cooldown tick
var mindfulness_counter := 0
var arcane_mastery_ranks := 0 # RUNE-ONLY: +1%/rank crit per stack, on top of 1%
var critical_mass_ranks := 0  # RUNE-ONLY: every 3rd crit hits harder + Mana
var mana_attune_ranks := 0    # no writer: Mana per stack gained
var still_mind_ranks := 0     # no writer: Stabilize leaves extra stacks
# The Rune of the Wide Current's OWN On the Edge term (the AR Cinder Trail
# pattern): the node took on_edge_* for new units, so the rune keeps its old
# formula on its own field rather than being silently re-tuned by the node's.
var rune_on_edge_ranks := 0


# ---------- BLOOD FRENZY'S BAND (Batch CZ §1) ----------
#
# **TWO TERMS, ONE BAND.** `frenzy_bonus()` sums the steps and clamps them here.
#
# `FRENZY_MAX_STEPS` IS NOT A NEW CEILING — it is the one the health term
# already had. `int((1 - hp/max_hp) * 100 / 5)` reaches exactly 20 at zero
# health, so writing it down changes nothing about a Berserker who has never
# spent a point of Rage. It exists so the SECOND term cannot deepen the band:
# CZ §1 is a floor, not a raise, and the difference has to be enforced rather
# than intended.
#
# **`FRENZY_RAGE_PER_STEP` IS FLAGGED, NOT TUNED, AND THE FIGURE IS REPORTED.**
# The brief asks for a rate that reaches a meaningful share of the band in an
# average fight — CY measured a fight at 3.5 to 4.5 turns depending on rung —
# and asks for the number to be stated rather than moved quietly.
#
# **FIVE, BECAUSE THE TWO TERMS THEN READ AS ONE SENTENCE.** The health term is
# one step per 5% of the health bar; a Berserker's Rage maximum is 100, so five
# Rage IS 5% of the Rage bar. The passive says *+2% per 5% of health missing,
# +2% per 5% of Rage spent* — the same rate off either bar, which is a rule
# rather than a tuning constant and survives a retune of both.
#
# **WHAT IT MEASURES OUT AT, over four 25-run sims: 37.3 / 39.5 / 47.9 / 57.8
# Rage spent a battle** at rungs 1 / 2 / 3 / the Sharpshooter party — 7.5 to
# 11.6 of the 20 steps. **Blood Frenzy's measured peak goes 13.4 -> 20.9 of 40
# points at rung 2 (33% -> 52% of the band) and 12.1 -> 22.8 at rung 3**, which
# is the regression CY reported closed and then some. The full before/after is
# in `docs/reports/CZ.md`; this is the figure to argue with if the rate is
# wrong.
#
# THE ONE CASE WORTH NAMING: RECKLESS ABANDON dumps the whole bar, so a full
# 100 books all twenty steps at once and the clamp eats any that a wound had
# already bought. That is the coupling the batch is FOR — his own card feeding
# his own passive — and it costs a turn and every point of his resource. It
# cannot take him past a band a dying Berserker already reaches.
const FRENZY_MAX_STEPS := 20     # the band: 20 steps, +40% at the default 2% step
const FRENZY_RAGE_PER_STEP := 5  # Rage that must leave the bar to buy one step
                                 # — 5% of a full bar, the health term's rate


# ---------- RUNAWAY RESONANCE (Batch AT) ----------
#
# THE ONE PLACE THE CURVE IS DECIDED. battle.gd reads it through
# `_resonance_dmg_mult` / `_resonance_taken_mult` and the nameplate below reads
# it directly, so a change here can never leave one of them behind.
#
# T(N) = N(N+1)/2 — the triangular number, and the whole design. A linear
# per-stack term is a SLOPE; this is a CURVE, which is the difference between
# a ramp and an escalation. Both ends are uncapped.
# **BATCH EH §2 CORRECTED THE SECOND HALF OF THIS SENTENCE, WHICH READ "and
# nothing removes stacks":** two earned cards do. STABILIZE floors the meter at
# 2 and pays for every stack above it, and ARCANE BOLT halves it after the blow
# it is paid out of (`ARCANE_BOLT_KEEP`). Nothing else in the game touches it —
# no decay, no cleanse, no enemy.
#   5 stacks  +22% dmg / +11% taken      8 stacks  +54% / +27%
#  12 stacks +117% dmg / +59% taken     16 stacks +204% / +102%
const RESONANCE_BAR_REF := 15.0     # what the second-resource bar fills toward:
                                    # the depth Terminal Velocity and Event
                                    # Horizon both switch on at
const RESONANCE_DMG_STEP := 1.5     # % damage per point of curve
const RESONANCE_TAKEN_STEP := 0.75  # % damage TAKEN per point — nothing modifies
                                    # this, deliberately: Conduit and Singularity
                                    # name the damage curve only


# **BATCH FK — THE RUNE OF THE DISSONANCE READS THE METER TWICE, HERE.** That
# placement is the whole rune and it is not a convenience: `RESONANCE_TAKEN_STEP`
# has NO bonus term and that is an authored decision recorded six lines up
# (Conduit and Singularity name the DAMAGE curve only), so a rune reaching the
# taken curve by ADDING a field would reverse it. Doubling the INPUT reaches
# both curves through the one function they already share, adds no term to
# either step, and the nameplate chip follows for free because it reads the
# same two bonuses.
#
# **IT IS QUADRATIC IN THE DOUBLING, NOT LINEAR** — n(n+1)/2 at 2n is a little
# over FOUR times the curve, not twice it — which is why it carries a TRADEOFF
# and why the taken half is the price rather than a footnote.
func resonance_curve() -> float:
	var n := float(second_resource * (2 if rune_dissonance > 0 else 1))
	return n * (n + 1.0) * 0.5


# THE ONE PLACE Overcharge's per-battle allowance is decided (Batch AU). One
# cast, or two once the ar_overcharge node has landed on an already-earned copy.
func overcharge_ready() -> bool:
	return overcharge_uses < 1 + overcharge_extra


# Conduit adds 0.5 points; MAGI'S WRATH adds another 1.5 (the additive reading of
# "the step doubles, 1.5% -> 3%", which is the form this tree uses throughout).
#
# BATCH AU MOVED THE DOUBLING FROM SINGULARITY TO MAGI'S WRATH and nothing else
# may write this term — Singularity pays build rate now, which is quadratic in
# the payout where the step is only linear (AT's measured finding). A negative
# control putting the doubling back on Singularity has to trip the test.
func resonance_dmg_step() -> float:
	var step := RESONANCE_DMG_STEP + conduit_step + rune_conduit_step
	if wrath_step_double > 0:
		step += RESONANCE_DMG_STEP
	return step


func resonance_dmg_bonus() -> float:
	return 0.01 * resonance_dmg_step() * resonance_curve()


func resonance_taken_bonus() -> float:
	return 0.01 * RESONANCE_TAKEN_STEP * resonance_curve()


# ---------- LETHAL AIM: FOCUS CONVERTS (Batch AZ) ----------
#
# THE ONE PLACE THE SPLIT IS DECIDED. battle.gd reads it through its crit-chance
# block and its crit-multiplier block, the nameplate below reads it directly,
# and the sim instrument reads it too — so a change here can never leave one of
# them behind. (The AT Resonance discipline, arriving through the Hunter's door.)
#
# FOCUS HAS NO CEILING. The first FOCUS_CONVERT points each buy +0.5% CRITICAL
# CHANCE; every point past it buys +0.5% of CRITICAL MULTIPLIER instead, and
# that half never stops paying. Patience buys certainty first, then force.
#
# THE THRESHOLD IS A FIXED NUMBER, NOT "whenever chance reaches 100%". A built
# marksman (Steady Hands + Consistent Aim + Tunnel Vision) passes 100% chance at
# very low Focus, which would make the chance half of his own passive vestigial
# and make the conversion depend on what else he had stacked. A fixed threshold
# is legible in a tooltip — the first hundred is your aim, everything past it is
# your force — and it keeps those three nodes meaningful, because they are what
# buy reliable crits while Focus is still shallow.
#   100 Focus  +50% chance / x2.5     200 Focus  +50% / x3.0
#   300 Focus  +50% / x3.5            400 Focus  +50% / x4.0
# (the multipliers are HB's — `SHARPSHOOTER_CRIT_MULT` added +0.5 to each; they
# read x2.0 / x2.5 / x3.0 / x3.5 from AZ to HB)
const FOCUS_CONVERT := 100      # where chance stops and multiplier starts
const FOCUS_STEP := 0.005       # what one point of Focus buys, either side
# BATCH HB §4 — the Sharpshooter's two new terms, the designer's figures: +5%
# crit chance for every hit he lands that does not crit (a crit resets it), and
# +50% crit MULTIPLIER — bigger crits rather than more of them. The multiplier is
# written as POINTS added to Lethal Aim's own x2, the unit this file already
# writes every multiplier term in (Executioner's Eye, Consistent Aim, the Focus
# past the split), so his crit opens at x2.5.
const PITY_CRIT_STEP := 0.05
const SHARPSHOOTER_CRIT_MULT := 0.50
const FOCUS_BAR_REF := 200.0    # what the second-resource bar fills toward when
                                # the meter is uncapped: One Shot's threshold and
                                # Coup de Grâce's reading cap, which are the two
                                # depths that mean anything


# Deep Focus does not raise a ceiling any more (there is none) — it moves the
# CONVERSION POINT DOWN, so his patience turns into force sooner. The counter
# holds the DROP, which is what makes it additive: the node pays 40 and the Rune
# of the Deep Sight pays 8 on top.
func focus_convert() -> int:
	# BATCH EZ §3 — HEAVY BOLTS DROPS THE POINT 100 -> 80, and it comes through
	# THIS function beside Deep Focus rather than as a second rule. ER's
	# standing rule is the reason it is written as a subtraction from the point
	# and not as a change to `FOCUS_STEP`: **a rune moves WHERE the meter
	# changes kind, never what a point of it pays.**
	return maxi(FOCUS_CONVERT - deep_focus - rune_deep_focus
		- rune_heavy_bolts, 1)


func focus_crit_chance() -> float:
	if second_resource_name != "Focus":
		return 0.0
	return mini(second_resource, focus_convert()) * FOCUS_STEP


func focus_crit_mult() -> float:
	if second_resource_name != "Focus":
		return 0.0
	return maxi(second_resource - focus_convert(), 0) * FOCUS_STEP


# Lethal Aim's multiplier, whole: the base x2, the Sharpshooter's +0.5 (HB §4),
# Executioner's Eye's percentage POINTS on top, Consistent Aim's points taken back
# off, and the converted half of Focus. Written as +/- POINTS rather than as a `set` deliberately — Batch AZ
# §4 dissolved the Executioner's Eye <-> Consistent Aim fork (they sit in rows 4
# and 5 of ONE lane, so row exclusivity lets a player hold both), and the old
# wording SET the multiplier to 1.5, which contradicts the other node outright.
# Held together they cancel (x2.5 since HB), which is the whole point of the rewording.
func lethal_crit_mult() -> float:
	return 2.0 + SHARPSHOOTER_CRIT_MULT + 0.01 * (lethal_eye_ranks - consistent_aim) \
		+ focus_crit_mult()


# Holy tree — RE-AUTHORED IN BATCH AV. Every counter is ADDITIVE: it holds
# its own magnitude in the units its read site sums (percentage POINTS unless
# said otherwise), never a rank the read site multiplies. See talents.gd.
var triage_heal := 0          # Triage: +N% healing, and heals may CRIT at all
var rune_triage_heal := 0     # rune-owned: the Triage Ward +3, the Open Hand +3
var heavenly_step := 0        # Heavenly Aura: the INCREASE on Mercy's base 5%/stack
var holy_light_pct := 0       # Holy Light: N% of max Mana back on a perfect cast
var guardian_step := 0        # Guardian Angel: the INCREASE on the Mercy window (`MERCY_WINDOW_AT`)
var mercy_threshold := MERCY_WINDOW_AT    # party-wide stamp (Guardian Angel raises it)
var divine_presence_pct := 0  # Divine Presence: end-of-turn drip heal, N% of max HP
var rune_divine_presence_pct := 0 # rune-owned: the Sleepless Vigil +2. An INT whose
                              # name does not end "_ranks", so it is in
                              # Runes.STAT_INT_KEYS (the AA float-into-int trap)
var last_hope_pct := 0        # Last Hope: the nearly-dead heal N% deeper
var rune_last_hope_pct := 0   # rune-owned: the Open Hand +5
var last_hope_bonus := 0      # party-wide stamp (receiver side of Last Hope)
var last_overheal := 0        # overheal of the most recent heal_amount call
# BATCH HF — whether Abundance has already shielded THIS heal's overheal. A heal
# can be booked twice (a card that credits a healer through two doors), and the
# overheal it spilled is one number, so the shield is paid once: set when
# Abundance spends it, cleared by the next heal that recomputes the spill.
var overheal_shielded := false
var on_mend_pct := 0          # On the Mend: N% chance a Renewal tick dispels
var sanctified_pct := 0       # Sanctified: N% chance a Mercy spend refunds
var cascade_pct := 0          # Radiant Cascade: crit heals splash N% onward
var overflow_pct := 0         # Overflow: N% of overhealing spills onward
var zealous_mercy := 0        # Zealous Light: battle-opening Mercy (a COUNT)
var rune_zealous_mercy := 0   # rune-owned: the Open Hand +1
var grace_pct := 0            # Grace: a wasted stack heals the ally N% of her max HP
var ardor_at := 0             # Ardor: hold this many Mercy and Empower is free
var mercy_cap_bonus := 0      # Martyr's Vigor: the INCREASE on the base cap of 5
var holy_vigil_pct := 0       # Shared Vigil: party takes N% less while anyone is low
var vestments_pct := 0        # Blessed Vestments: her heals leave an N%-value shield
var intercession_long := 0    # authored fallback: the refusal window lasts a turn more
var martyrdom := 0            # capstone: the first hero to fall returns at 30%
var sanctum := 0              # capstone: +60% healing, ALL overheal spills
var avatar_of_mercy := 0      # capstone: Empower is free and GRANTS a stack
# Party-wide stamps for the two reversal effects. `intercession` is a STATUS
# (the one answer to "is the refusal live", so it expires by itself); the
# callback returns FALSE when the Cleric cannot pay, and only then does the
# hero die. Martyrdom is once per battle and free, so a plain latch is enough.
var intercession_cb := Callable()
var martyrdom_guard := false
var martyrdom_cb := Callable()
# RUNE-ONLY, READ SITES KEPT ON PURPOSE (the AR vault pattern): Batch AV
# retired the Holy Capacitor and Beacon NODES, but the Rune of the Triage Ward
# and the Rune of the Sleepless Vigil still write these. Flagged for
# re-authoring — never silently deleted.
var capacitor_ranks := 0      # Holy Capacitor: overheal banks for next Greater Heal
var stored_overheal := 0      # the banked amount (released by Greater Heal)
var beacon_ranks := 0         # Beacon: turn-start pulse on the nearly-dead
# Devout Conviction + tree (07-23; magnitudes and units re-authored in Batch
# AW). EVERY COUNTER BELOW IS ADDITIVE — it holds its own magnitude in the
# units its read site sums, so a node and a rune each pay what they advertise
# alone AND stacked. FOUR of them hold the INCREASE on a base the kit already
# pays without the node (stalwart_step on Divine Shield's 30%, righteous_step
# on the ground's 10%, faithful_step on the release's 15%); those are named
# `_step` for that reason, AV's `guardian_step` precedent. (A fourth,
# `fervor_step`, went with Batch BH §2's re-spec.) See talents.gd for the
# node text.
# BATCH BH §2 — FAITH IS NO LONGER ONLY AN ALLY'S. The Devout carries stacks of
# his own, and HIS NEVER RELEASE: they hold, paying him the same mitigation and
# damage they pay everyone else. That is a change to what the resource IS rather
# than to one node, which is why it is written here and in the passive text
# rather than only in Binding Oath's tooltip. THE BRIEF'S PREMISE FOR IT WAS
# STALE and is corrected toward the code: it says "Faith has only ever existed
# on allies — the Devout has no meter of his own anywhere in his kit", but
# `_gain_faith` has never excluded him (he is a hero), so Consecrated Ground has
# been dripping Faith onto its own caster since Batch AW §2 and he has been
# releasing at five like anybody else. THAT release was a frequency source
# nobody had counted, and closing it is part of §2's job, not a side effect.
var faith_stacks := 0         # Conviction: Faith, capped at `FAITH_RELEASE`. Allies
                              # release on reaching it; THE DEVOUT'S OWN HOLD THERE
                              # (Batch BH §2).
# BATCH BI §1 — THE HELD HALF READS THE PEAK, AND THIS FIELD IS WHY THE LANE'S
# TWO AXES STOP FIGHTING. Fed by ONE meter, releases want it EMPTY and held
# value wants it FULL, so the second axis BG and BH added to break the
# compounding was not independent of the release engine — it was antagonistic
# to it. That is a design fault rather than a magnitude, and it is why BH's
# leave-one-out grid came back flat with Communion and Binding Oath both
# dormant.
# The peak is the highest Faith this unit has held THIS BATTLE. It rises with
# `faith_stacks` and NEVER falls — a release resets the stacks and leaves the
# peak standing, so the release stops erasing the held benefit and becomes pure
# upside. Frequency and depth can both be real at the same time.
# TWO READ SITES, both in battle.gd's damage pipeline (the mitigation term at
# the strike-target block and the damage-dealt term at the attacker block), and
# ONE RESET, `battle._reset_faith_meters()` at battle start, which zeroes it
# ALONGSIDE the stacks so the two can never drift. Everything else about the
# meter is unchanged: releases still fire at the threshold, still reset the
# stacks to zero, still heal.
var faith_peak := 0           # highest Faith held this battle (never falls)
# Batch AW §1 — CONVICTION'S THIRD CLAUSE: every Faith release raises the
# Devout's maximum by 3% of the maximum he brought to the fight. Linear on
# base, never on current. `conviction_hp_gained` is the LEAK GUARD: the
# victory sync subtracts it before writing max_hp back onto the party member,
# beside tenacity_hp_gained.
# CORRECTION TO THE BATCH BRIEF, recorded rather than glossed: it says the two
# fields "do opposite things at the same site" because Tenacity's growth is
# permanent. IT IS NOT — tenacity_hp_gained has been excluded from the save
# sync since Batch W (the ~127,000 max-HP runaway), exactly like this one, and
# the line above has said so all along. The instruction NOT TO MERGE THEM
# stands anyway, for a better reason: tenacity_hp_gained has a SECOND consumer,
# the Unkillable mend at battle.gd's block site, which reads "the pool he
# brought into the battle" and must mean TENACITY'S growth alone. Folding
# Conviction's growth into it would change what a Warden's Unkillable heals for
# whenever a Devout stands beside him.
var conviction_hp_gained := 0 # battle-long growth (excluded from the run save)
var conviction_base_hp := 0   # the base the 3% reads, captured at first release
# BATCH BB §5 — ROT'S LEAK GUARD, AND THE SIGN IS THE OPPOSITE OF THE TWO ABOVE.
# The severity-4 bargain HALVES maximum health for both parties; without a guard
# the victory sync would write the halved maximum onto the party member and a
# one-fight bargain would cost half the party's HP for the rest of the run —
# exactly why Batch AQ authored `rot`, implemented it, and dropped it.
#
# THREE FIELDS NOW MEET AT THAT ONE SITE AND THEIR SIGNS DIFFER. The sync ADDS
# this one back and SUBTRACTS the other two; `tenacity_hp_gained` is subtracted
# and additionally has the second consumer named above. Do not fold any of the
# three into another — the one site is sync_victory_state, directly below.
var rot_hp_lost := 0          # Rot: max HP taken for one fight (added back at the sync)


# THE VICTORY SYNC — what a won battle writes back onto the saved party member.
# ONE implementation, TWO callers (battle.gd's victory branch and
# RunSim.on_battle_end), extracted in Batch BJ §1: they were two copies whose
# comments begged each other not to drift, which is exactly how drift happens.
#
# THREE FIELDS MEET HERE AND THEIR SIGNS DIFFER. STATE THE ORDER BEFORE
# TOUCHING THIS LINE — it is the arithmetic with a ~127,000 max-HP runaway in
# its history (Batch W) and the reason `rot` was dropped from Batch AQ:
#
#   tenacity_hp_gained   SUBTRACTED. A one-fight gain, off since W. IT HAS A
#                        SECOND CONSUMER — Unkillable's mend reads
#                        `max_hp - tenacity_hp_gained` as "the pool he brought
#                        into the battle" — so nothing may be folded INTO it.
#   conviction_hp_gained SUBTRACTED. A one-fight gain (Batch AW).
#   rot_hp_lost          ADDED BACK. A one-fight LOSS (Batch BB §5). The only
#                        one of the three with this sign, which is exactly why
#                        it is its own field.
#
# ALL THREE STAY SEPARATE. Two of them happen to cancel arithmetically in a
# fight that carries both, and that is a coincidence of the numbers, not a
# licence to merge them: they answer different questions and one of them is
# read somewhere else.
#
# BATCH JD §2 — A MEMBER KEY: THIS HERO WAS DOWN WHEN THE LAST WON FIGHT ENDED. After the return below his
# health no longer says so.
const FELL_LAST_FIGHT := "fell_last_fight"
# BATCH JD §1 — THE FLOOR A WON FIGHT RETURNS A HERO AT, NAMED SO A TEXT CAN READ IT (the glossary's fallen entry does).
const RETURN_FLOOR_PCT := 0.2
func sync_victory_state(member: Dictionary) -> void:
	# BATCH BU — FORTIFIED SPIRIT IS FORCED TO EXPIRE HERE, AND THE CHOICE
	# BETWEEN THIS AND A FOURTH FIELD IS THE WHOLE DECISION. The Devout's loan
	# raises an ally's `max_hp` mid-battle, which is exactly the leak that got
	# `rot` dropped from Batch AQ and the leak the three fields below exist to
	# plug: if the last enemy dies while the loan is up, the sync writes the
	# INFLATED maximum onto the party member and the ally walks out of the fight
	# permanently larger, one battle at a time, with nothing crashing.
	#
	# A FOURTH SIGN AT THIS SITE WAS REFUSED. The effect is EXPLICITLY temporary
	# — it decays to nothing over three turns by design — so unlike Tenacity's
	# and Conviction's gains there is nothing to preserve and no question the
	# field would answer. Adding one to arithmetic with a ~127,000 max-HP runaway
	# in its history buys a permanent hazard to avoid a cleanup. UNWINDING IT
	# FIRST means `max_hp` is already true by the time the line below reads it,
	# so the three signs are untouched and stay comparable with every batch that
	# reasoned about them.
	expire_fortified_spirit()
	var save_max: int = max_hp - tenacity_hp_gained - conviction_hp_gained \
		+ rot_hp_lost - mod_hp_gained
	# The fallen refuse to stay down: heroes return from a won fight at the floor,
	# and hp is clamped under the restored maximum in the same step.
	member["hp"] = clampi(maxi(hp, int(save_max * RETURN_FLOOR_PCT)), 1, save_max)
	# BATCH JD §2 — AND THE RETURN SAYS WHOM IT RETURNED (the designer's ruling, JD §0.1). A hero still down here
	# walks out at the floor above and takes the relics and not the base (`Run.clearing_heal`, JE §1); a hero raised
	# inside the fight stands, and the whole heal reaches him. The key rides the party dict as `companions_standing` does, so
	# no save version moved, and it goes rather than reads false, so a fight nobody fell in leaves a member's
	# keys as they were.
	if dead:
		member[FELL_LAST_FIGHT] = true
	else:
		member.erase(FELL_LAST_FIGHT)
	member["max_hp"] = save_max
	if resource_name == "Mana":
		member["mana"] = resource
		# BATCH IG §4 — AND THE MAXIMUM THE BAR WAS BUILT TO (IF's ruling 5, the designer's): the
		# member's `max_mana` was a fixed 100, so a +20 node's twenty points were reachable in a fight
		# and clipped at every door between fights — the Hourglass's restore, a new zone's refill, a
		# map potion, an event. `max_resource` is built at the spawn from the class, the nodes and the
		# runes, and nothing in a fight writes it, so it carries out whole. A hero with no node reads 100.
		member["max_mana"] = max_resource
	# BATCH FK — THE RUNE OF THE RESONANT CORE BANKS ITS SHARE HERE, at the one
	# site a battle's end writes anything back onto the party member. It is
	# written beside `mana` because it is the same kind of fact — a meter that
	# survives the fight — and it obeys the same discipline the three signs
	# above exist to enforce: what is banked is a SHARE of what stood, computed
	# once, so nothing compounds across fights by being re-read.
	#
	# **`second_resource` IS SHARED MACHINERY** (Mercy, Resonance, Focus), so
	# the name is what is tested and not the field. A Holy Cleric's Mercy and a
	# Sharpshooter's Focus are untouched by this line, and the Rune of the Long
	# Watch below writes its own key for exactly that reason: one field, three
	# meters, three separate carries.
	if rune_resonant_carry > 0 and second_resource_name == "Resonance":
		member["fk_resonance_carry"] = int(floor(second_resource
			* 0.01 * rune_resonant_carry))
	# ...and the Rune of the Long Watch (Holy), which carries the WHOLE bar
	# rather than a share of it — "Mercy no longer clears between battles" is
	# the rune, and a share would be a different card.
	if rune_long_watch_mercy > 0 and second_resource_name == "Mercy":
		member["fk_mercy_carry"] = second_resource


# BATCH BU — FORTIFIED SPIRIT: hand the lent health back and clamp under it.
# Called at every turn the loan runs out (battle.gd's `_fortified_tick`) AND
# unconditionally from `sync_victory_state` above, so a victory taken while the
# loan still holds cannot carry it out of the battle. IDEMPOTENT: with no loan
# standing it is a no-op, which is what makes the unconditional call safe.
func expire_fortified_spirit() -> void:
	var f := get_status("fortified")
	if f.is_empty():
		remove_status("fortified")
		return
	var lent := int(f.get("lent", 0))
	if lent > 0:
		max_hp = maxi(max_hp - lent, 1)
		hp = mini(hp, max_hp)
	remove_status("fortified")


var communion_ranks := 0      # Communion: (N x their own stacks)% to spread
var faithful_step := 0        # Blessed are the Faithful: +N pts on the 15% heal
var rune_faithful_step := 0   # rune-owned: the Binding Oath +5
var devoutness_ranks := 0     # Devoutness: party-wide BD cut, percentage POINTS
var rune_devoutness_ranks := 0 # rune-owned: the Standing Vow +5
var afterglow_ranks := 0      # Afterglow: heal N% of Devout max on shield break
var covenant_heal := 0        # Sacred Covenant: lethal-save heal, % of max
var covenant_faith := 0       # Sacred Covenant: Faith granted by that save
var aegis_ranks := 0          # Radient Aegis: N% chance Divine Shield echoes
var blessed_barrier_ranks := 0 # Blessed Barrier: N% of absorbs become healing
var rune_blessed_barrier_ranks := 0 # rune-owned: the Warded Robes +4, the Standing Vow +4
var waters_ranks := 0         # Cleansing Waters: N% chance/turn to be cleansed
var pulse_ranks := 0          # Healing Pulse: N% of Devout max healed per turn
var rune_pulse_ranks := 0     # rune-owned: the Standing Vow +2
# Devout Batch K lanes (07-30): the purpose-designed tree's new hooks.
# BATCH BH §2 — TWO FIELDS WERE DELETED HERE RATHER THAN RE-POINTED IN PLACE,
# BECAUSE BOTH NODES CHANGED WHAT THEY MEAN AND NOT ONLY WHAT THEY PAY. That is
# the harder failure (the BA precedent: `plague_bearer` and `epidemic` went with
# their read sites so a later batch could not write one, and BD's `deadfall_armed`
# is the counter-example — same field, new unit, silently). Gone:
#   · `fervor_step`, the +N on Consecrated Ground's 1 Faith/turn drip. Fervor is
#     not a drip node any more, so the field has no meaning, no writer and no
#     reader. The BASE drip of 1 stays exactly as Batch AW §2 shipped it.
#   · `oath_ranks`, the remnant a release left standing. THAT REMNANT WAS ONE OF
#     THE THREE FREQUENCY MULTIPLIERS §2 EXISTS TO REMOVE — keeping 3 of 5 means
#     the next release costs two stacks instead of five — so it is deleted, not
#     re-priced. A release resets to zero again, as it did before Batch K.
var fervor := 0               # Fervor: a GATE. While Consecrated Ground holds,
                              # every ally's Faith stacks are worth double. It
                              # multiplies the HELD half and adds no releases at
                              # all; stacks with Apostle for quadruple. Shaped
                              # like `apostle` deliberately — one multiplier, one
                              # gate, one read site (`_faith_stack_mult`).
var oath_faith := 0           # Binding Oath: the Devout gains N Faith of HIS OWN
                              # whenever an ally's Faith releases.
var oath_opening := 0         # Rune-only (the Rune of the Binding Oath): N Faith
                              # the Devout opens the battle already holding. The
                              # rune's old clause bought a release remnant, which
                              # the re-spec deleted; this keeps the RELATIONSHIP
                              # — Faith that persists — through the door that
                              # still exists (the AZ Deep Sight / AY Deep Bond
                              # precedent). It is in `Runes.STAT_INT_KEYS`
                              # because a rune writes it and it does not end
                              # "_ranks" (the AA float-into-int trap).
var warded_ranks := 0         # Warded Robes: +N% armor while the shield holds
var rune_warded_ranks := 0    # rune-owned: the Warded Robes +10
var stalwart_step := 0        # Stalwart: +N pts on Divine Shield's 30% absorb
var unyielding_ranks := 0     # Unyielding Aegis: re-forms at N% of strength
var righteous_step := 0       # Righteous Fire: +N pts on the ground's 10%
var rune_righteous_step := 0  # rune-owned: the Burning Censer +10
var crusade_ranks := 0        # CRUSADE (EL: was Crusader's Tempo): Zeal ticks N extra cooldown
var purity_ranks := 0         # Purity: Zeal carries a shield of N% Devout max
var lifewell_ranks := 0       # Lifewell: reflected damage heals N% of itself
var rune_lifewell_ranks := 0  # rune-owned: the Burning Censer +20
var apostle := 0              # capstone: each held Faith stack is worth
                              # DOUBLE (Batch BG §2 — it no longer touches
                              # what a release consumes; see _faith_stack_mult)
var judgement := 0            # capstone: Cons. Ground BD, % of damage dealt
                              # (the gate AND the magnitude — one field)
# Batch AW §5 — the two authored talent fallbacks (AU §1). Each is the extra
# a node pays when the hero already earned the ability it would have granted.
var resolve_extra_turns := 0  # Sacred Resolve owned: its split lasts +N turns
var bulwark_extra_turns := 0  # Bulwark of Fortitude owned: +N turns of effect

# Barrier-lethal hook (set by the battle scene): fires when a Divine
# Shield absorbs a hit that would otherwise have killed this unit.
var lethal_saved_cb := Callable()
# Conviction hook: fires whenever a Divine Shield barrier absorbs damage
# for this unit (the only source of Faith).
var shield_absorbed_cb := Callable()
var prevented_cb := Callable()  # Batch W sim ledger: barrier absorbs → (src_name, absorbed, holder, divine)
# BATCH CE — MANTLE (Devout draft, tranche 3): the ONE new unit-side field for
# nine abilities, and it is a door rather than a number. Fires when a barrier is
# EXHAUSTED AND REMOVED, so the battle scene can decide whether anything should
# happen next — which for the Mantle means passing to another ally.
#
# ITS POSITION IS THE WHOLE CONTRACT: it fires in the `else` branch below
# UNYIELDING AEGIS, so a shield the Aegis re-forms has NOT broken and does not
# pass. A shield cannot both re-form here and leave, and deciding that at the
# one site is what stops the two nodes disagreeing about what "broken" means.
var barrier_broken_cb := Callable()
# BATCH BC §1 — the sim ledger's door out of unit.gd, for effects computed
# HERE that the battle scene cannot see. Three ride it, and none of the three
# had ever been credited to anybody: Blessed Barrier's conversion, Afterglow's
# mend and Devoutness's Break reduction. Fires as (src_name, amount, term) —
# THE TERM IS NAMED AT THE SITE THAT COMPUTES THE NUMBER, so the ledger prints
# terms rather than a pool and a later effect added here has to say which term
# it belongs to instead of silently vanishing the way these three did.
var credit_cb := Callable()
# BATCH BL §2 — THE DAMAGE-TAKEN DOOR, and there is exactly one because there
# are exactly two places health leaves a unit: `take_hit` (every strike) and
# `take_tick_damage` (every DoT, recoil and self-inflicted cost). Fires as
# (victim, hp_lost, hp_before) with the HP ACTUALLY REMOVED — after barriers,
# Conversion, Stable Alignment and Event Horizon have each had their say — so
# the ledger books what the player felt rather than what was aimed at them.
# `hp_before` rides along because the killing-blow line needs the number the
# hit landed against, and only this scope still has it. BATCH JJ §2 — and a
# fourth figure, what the blow spent past the body's last (0 unless it left
# the body at zero), for the warband's Malice.
var damage_taken_cb := Callable()
# BATCH HF — VOW OF SILENCE'S DOOR, AT THE SAME TWO PLACES AND ABOVE EVERYTHING
# THEY DO. Fires as (victim, amount) BEFORE a barrier, a split or a death
# refusal sees the number, and returns what is left of it. **The battle answers
# off the attribution frame** (`_dmg_frame`) — the frame the recap already reads
# to say who dealt a blow — so "he deals no damage" means "nothing the game
# credits to him lands", one definition for every source he has rather than a
# list of his cards that a later card would slip past.
var deal_gate_cb := Callable()
# BATCH KE §1 — ROOTBOUND's QUESTION, asked at the same two doors just below the deal gate: (body) -> does any other body of
# its warband stand? The battle answers off its own lists, live, so the cut can never read a board that has moved.
var rootbound_cb := Callable()
# BATCH KE §1 — THE STRIKE CUT IT ALREADY: `_resolve` cuts a blow on a Rootbound body inside its own computation (IC §1b's
# rule, know before you compute), so the figure it floats, books and drains is the one that lands, and sets this just above
# its door call; the door spends it and does not cut that blow twice.
var rootbound_precut := false

# BATCH BS §3 — KILN-FORGED asks the BOARD a question, which is the one thing
# this file cannot answer for itself, so it asks back the way every other
# cross-unit effect here does. Returns how many living enemies are Burning;
# stamped on every spawned unit at `battle._make_unit`, so the count is read
# fresh at the moment a hit lands rather than sampled at the top of a turn.
# It is a METHOD reference rather than a lambda deliberately — a nested lambda
# inside a call argument is this project's oldest parse trap.
var burning_foes_cb := Callable()

# ---------- BATCH BO §5 — the drafted abilities' unit-side state ----------
#
# FOUR FIELDS AND THREE CALLBACKS, one read site each (it was FIVE until BATCH
# BS §4 deleted Ember Debt's — see directly below). The callbacks exist for
# the same reason every other one on this file does: unit.gd cannot see the
# board, so an effect that has to reach ANOTHER unit hands the number back to
# battle.gd rather than reaching across.
#
# EMBER DEBT (Pyromancer) — BATCH BS §4 DELETED ITS FIELD WITH THE DRAIN.
# `ember_debt` was a bool on the ENEMY read by `_drain_burn_turns` alone, and
# it exempted that enemy from a bill that no longer exists. The ability was
# RE-AUTHORED rather than replaced (see `Classes.draft_ability`): it now pays
# Overburn's REFUND up front, through the same one door Detonation, Wildfire
# and Cinderfall share, so it needs no state on either side.
# AEGIS REVERSAL (Devout) — the consumed shield's remaining power, waiting on
# the ALLY. Spent by their next damaging strike and zeroed there.
var aegis_bonus := 0
# TWIN HUNT (Beastmaster) — free casts owed because the BEAST landed the kill.
# A count rather than a bool, on the `free_summons` precedent: two kills in a
# row owe two free casts and a bool would silently swallow the second.
var free_ability := 0
# SECOND WIND (Holy) — damage taken, by battle turn index. Written by
# `_report_taken` (so it books what was ACTUALLY removed, below every death
# refusal, exactly like the recap ledgers) and read by the ability across the
# last two indices. Bounded: only the two most recent turns are kept, so a
# 90-round stalemate cannot grow it.
var dmg_by_turn := {}
var battle_turn := 0        # stamped by battle.gd each turn; the key above
# BATCH BR — BATTLE TRANCE (Warrior). Damage taken SINCE HIS LAST TURN, and it
# is its own accumulator rather than a read of `dmg_by_turn` above because the
# two ask different questions: that one is a fixed two-turn window keyed on the
# GLOBAL turn index, this one is the span between one hero's turns, which is
# however long the timeline makes it. Written by `_report_taken` (the one door,
# so it books what was ACTUALLY removed, below every death refusal) and CLEARED
# BY BATTLE.GD AT EACH TICK OF THE TRANCE — a share of MISSING HEALTH is the
# alternative reading and it is a different, worse ability.
var trance_taken := 0
# BATCH BU — REPRISAL (Holy). Healing this unit has DONE, by battle turn index:
# the exact mirror of `dmg_by_turn` above, and it reads the same two-turn window
# the ability it serves reads.
#
# WHAT GOES IN IS HEALING LANDED, NOT HEALING ATTEMPTED, and that is the whole
# reason the ledger exists rather than the ability reading the contribution
# stat. `heal_amount` returns what the heal was WORTH after multipliers, which
# includes the part that spilled off a full health bar; battle.gd's
# `_book_healing` subtracts `last_overheal` before writing here. Counting the
# spill would pay Sanctum twice — once as the overheal it came from and again as
# the heal that overheal becomes.
#
# BOUNDED TO TWO KEYS for `dmg_by_turn`'s reason: the ability reads two turns
# and nothing else reads it at all, so a 90-round stalemate must not grow a
# dictionary nobody looks at.
var heal_by_turn := {}
# VOW OF SUFFERING (Devout) — fired from take_hit with (victim, share) when
# the vow redirects half a wound. battle.gd bills the Devout and kindles the
# ally's Faith; unit.gd only decides the split.
var vow_cb := Callable()
# BLIGHT THE WELL (Occultist) — fired from heal_amount with (victim, amount)
# when healing has to become damage instead. The heal returns 0 here and the
# DAMAGE is dealt battle-side, so the death it can cause routes through
# `_on_enemy_death` like every other one.
var blight_cb := Callable()
# RITE OF RETURN (Holy) — asked whether the promised reversal can be paid.
# Returns true when it was, exactly like `intercession_cb`: "the caster is
# gone" and "the rite is spent" are then the same line of code.
var rite_cb := Callable()

# ---------- BATCH BP — the Warrior draft's unit-side state ----------
#
# ONE FIELD. The other five abilities are carried entirely by STATUSES, which
# is the cheaper answer wherever an effect has a duration and a chip: `feinted`
# and `open_guard` and `covering_guard` and `eye_storm` all expire by
# themselves and cannot leak past a battle.
#
# FEINT, DEFENSIVE BRANCH (Swordmaster) — parries banked, each of which returns
# its attack's damage to the attacker. A COUNT plus a chip, exactly like
# Waiting Guard's `banked_guards` beside it, and for the same reason: charges
# WAIT UNTIL SPENT rather than expiring, so a Feint cast into a lull is not
# wasted and it cannot be dodged by an enemy simply not attacking that turn.
# It is deliberately NOT folded into `banked_guards`: only this one reflects,
# and one counter holding two rules is how the reflect would go missing.
var feint_guards := 0

# ------- BATCH BW — the Warrior draft's tranche-2 unit-side state -------
#
# ONE FIELD FOR NINE ABILITIES, and it is a CHARGE COUNT rather than a duration
# (BQ's standard: everything with a clock is a STATUS, which expires by itself
# and cannot leak past a battle). The other eight carry statuses alone.
#
# BERSERK, THE DOUBLED STRIKES. The `feint_guards` / `banked_guards` shape,
# and for their reason: charges WAIT UNTIL SPENT rather than expiring, so a
# Berserk cast on a turn he cannot reach anybody is not wasted. It is
# deliberately NOT folded into either of those — they are PARRIES and this is
# an attack multiplier, and one counter holding two rules is how a rule goes
# missing (BP's own note about not folding Feint's charges into Waiting
# Guard's, one door along).
#
# PER BR §1 IT COUNTS **HITS**, so a multi-hit ability spends one per strike
# and a three-hit flurry can empty the bank in a single cast. The 30%-more-
# damage half of the card is a SEPARATE 3-turn status (`berserk_risk`) — two
# clocks on one card, which is the thing the description has to say plainly.
var berserk_strikes := 0

# ------- BATCH CI — the tranche-3 Warrior's two unit-side fields -------
#
# TWO FIELDS FOR NINE ABILITIES, and both are cases a STATUS genuinely cannot
# hold (BQ's standard: anything with a duration is a status, which expires by
# itself and cannot leak past a battle).
#
# DISCIPLINE'S ACCUMULATION. A COUNT OF CONSECUTIVE TURNS HELD IN ONE STANCE,
# which is not a duration and does not tick down — it climbs while he refuses
# to switch and is ZEROED BY THE PIVOT ITSELF. It lives on the unit rather
# than in the status's power because the status is the WINDOW (5 turns, or 7)
# and this is the streak inside it; one number holding both would make a
# Guard Change end the card rather than reset its accumulation.
#
# **THE RESET LIVES IN `_swordmaster_switch`, THE ONE PIVOT WITH THREE
# CALLERS**, so Guard Change, Precision Strike and Feint all reset it by doing
# nothing — which is the whole tension the card is sold on.
var discipline_turns := 0
# FORMLESS'S OWED DOWNSIDE. A FLAG, NOT A CLOCK: the window is an ordinary
# 3-turn status and this only records that a recoil is owed when it lapses.
# Read (and cleared) immediately after `tick_statuses` in the turn loop, beside
# Vigor's and Vengeance's own just-expired checks — the one position where the
# status has genuinely gone and the two windows cannot overlap or leave a gap.
var formless_pending := 0

# ------- BATCH BQ — the class-wide draft's unit-side state -------
#
# ONE CALLBACK AND NO NEW FIELDS AT ALL, for twelve abilities. Everything with
# a duration is a STATUS (`barrier`, `mana_well`, `consecration`, `unburdened`,
# `vigil`), which is the cheaper answer wherever an effect has a chip: they
# expire by themselves and cannot leak past a battle.
#
# AND THE TWO THAT ARE *BANKED* RATHER THAN TIMED — Mirror Image's images and
# Exhortation's share — LIVE IN THEIR STATUS'S `power`, BATTLE-LONG, on the
# INTERPOSE precedent (`shield_charges` has held its charges that way since
# Batch AB). A field plus a chip would be the same number written twice, and
# Batch BP's Eye of the Storm is what that costs: the chip silently won and a
# wrong figure in the apply was unobservable. One place decides; the chip IS
# the place. Battle-long (-1 turns) is what makes "banked, not timed" true —
# they wait until SPENT, whatever the fight does in between.
#
# UNDYING VIGIL (Cleric) — fired from heal_amount with (healed, amount) AFTER
# the heal has landed, so it sees healing FROM ANY SOURCE (a cast, a Renewal
# tick, an item, a lifesteal) rather than from one named ability. battle.gd
# picks the second ally and does the forking, because unit.gd cannot see the
# board — the `blight_cb` rule, through a friendlier door.
var vigil_cb := Callable()

# ------- BATCH BV — the Hunter draft's unit-side state -------
#
# ONE CALLBACK AND ONE COUNTER for nine abilities. Everything with a duration is
# a STATUS (`bloodbond`, `ghostpack`, `crossfire`), per BQ's standard; the other
# six carry no state at all — Savage Sweep, Calibrating Shot, Trophy Shot,
# Loaded Shot and Hunt all resolve inside the cast that fires them.
#
# BLOODBOND (Beastmaster) — fired from take_hit with (companion, amount) when a
# blow would put a beast below 1. battle.gd bills the hunter HALF of it and
# spends the guard; unit.gd only asks the question, because the redirect can
# KILL the hunter and a death has to route through the battle's own handling.
# It is the `vow_cb` shape aimed at the other side of the bond.
var bloodbond_cb := Callable()
# BATCH DS — BEAR THE BRUNT (Beastmaster) — the same shape pointed the other
# way, and a SECOND Callable rather than a flag on the first, because the two
# guards ask about different bodies: this one is asked when a blow would fell
# the HUNTER, and battle.gd bills his deepest companion the whole of it. Two
# hooks means a hunter holding both cards is covered in both directions and
# neither can be mistaken for the other at the read site.
var brunt_cb := Callable()
# PREPARATION (Survivalist) — the first extra-turn mechanic in the game.
#
# A COUNTER RATHER THAN A BOOL, AND THAT IS WHAT MAKES THE DELAY EXACT: the cast
# sets it to 2, the end of every one of his turns decrements it, and the extra
# turn is granted the moment it reaches 0. So the turn he CAST on burns 2 -> 1
# and fires nothing, and his NEXT turn burns 1 -> 0 and fires. A bool would have
# needed a second "was it cast this turn" flag to say the same thing.
#
# IT IS ALSO THE NO-CHAIN GATE: `_ability_usable` refuses the cast whenever this
# is above zero, so Preparation can never be cast on the extra turn it bought.
# That refusal is load-bearing rather than tidy — without it the ability is an
# unbounded loop, which is a hang and not a balance problem.
var prep_pending := 0

# Occultist tree (07-24; lanes re-specced Batch L 07-30; every counter went
# ADDITIVE in Batch AX — the field holds the MAGNITUDE, not a rank, and the
# read site applies no step of its own). See talents.gd for the node text.
#
# THREE HOLD THE INCREASE ON A BASE THE KIT ALREADY PAYS and are named `_step`
# for it (AV's `guardian_step` precedent, AW's four): `deep_hex_step` on the
# passive's 2%-per-stack, `soul_leech_step` on its 2%-per-stack lifesteal,
# `whispers_step` on `OLD_GODS_MARK`, the 2 Ruin every debuff he applies marks
# (BATCH DP re-pointed it there off Psychosis's own 50% — the SHAPE of the
# field is unchanged, which is why it keeps its `_step` name and its
# STAT_INT_KEYS entry). A FOURTH has the same shape and takes
# the same treatment — `barter_step` on Dark Pact's base 15% — reported in the
# changelog rather than silently generalised.
var emp_hex_ranks := 0        # Empowered Hex: % chance Hex applies Decay (100 = always)
var soul_leech_step := 0      # Soul Leech: +% per Ruin stack on the base 2%
var rune_soul_leech_step := 0 # rune-owned: the Hollow Chalice +3
var pleasure_pct := 0.0       # Pleasure from Pain: % max HP per unique debuff (FRACTIONAL
                              # — must NOT end in "_ranks" or STAT_INT_KEYS coerces it)
var rune_pleasure_pct := 0.0  # rune-owned: the Whispering Dark +0.5. FRACTIONAL for the
                              # same reason its partner is, and absent from
                              # STAT_INT_KEYS for the same reason
var channeling_ranks := 0     # Corrupted Channeling: crippled attackers feed
var murderous_ranks := 0      # Murderous Intent: bewitched kills heal
var invigoration_ranks := 0   # Invigoration: Dark Pact mana regen
var spread_ranks := 0         # Spread of Madness: % chance a landing mark leaps
var rune_spread_ranks := 0    # rune-owned: the Whispering Dark +15
var spread_ruin := 0          # Spread of Madness: Ruin the enemy it leaps to catches
var rune_spread_ruin := 0     # rune-owned: the Whispering Dark +1
var mirror_ranks := 0         # Umbral Mirror: % chance enemy debuffs reflect
var broken_will_ranks := 0    # Broken Will: +% Break damage dealt
var rune_broken_will_ranks := 0 # rune-owned: the Whispering Dark +5
var deep_hex_step := 0        # Deeper Hex: +% damage per Ruin stack on the base 2%
var rune_deep_hex_step := 0   # rune-owned: the Deepening Ruin +1
var grim_ranks := 0           # Grim Focus: +% detonation damage
var entropy_ranks := 0        # Entropy: Break damage any Ruin grinds each turn
var rune_entropy_ranks := 0   # rune-owned: the Deepening Ruin +5
var unravel_ranks := 0        # Unraveling: Ruin a detonation seeds in others
var whispers_step := 0        # Whispers: +Ruin per debuff on the passive's base 2
var delirium_ranks := 0       # Delirium: Ruin an enemy-on-enemy strike marks
var cackling_ranks := 0       # Cackling Mirror: % of a fellow-strike healed
var torment_ranks := 0        # Lingering Torment: Decay turns expired madness leaves
var gluttony_ranks := 0       # Gluttony: +% per Ruin stack (its own dial)
var rune_gluttony_ranks := 0  # rune-owned: the Hollow Chalice +3

# ══ BATCH EZ — THE FIRST TWENTY-ONE RUNES' OWN FIELDS ═══════════════════════
#
# **EVERY ONE OF THESE IS RUNE-OWNED AND HAS `data/runes.json` AS ITS ONLY
# WRITER**, which is the shape ET §4 measured across the retired pool (72 of
# its 84 fields) and the shape EM's charter rules for: no rune writes a live
# talent node's counter. **A rune reading one of these is dead the day nobody
# writes it, and that is the intended failure** — a field with no writer is
# visible; a shared counter quietly inflated by two owners is not.
#
# **THEY DO NOT CARRY THE `condition`.** A payload gated on EZ §0's THRESHOLD
# or BREADTH is refused whole at `Talents.condition_met`, at the spawn, so a
# field below is either written at its authored value or is zero — there is no
# third state and no read site needs to ask a second question.
#
# Occultist —
var rune_hex_deepen := 0      # rune-owned: Deepening Hex SUBTRACTS 2 (FO §1)
var rune_ruin_leech_cap := 0.0 # rune-owned: the Standing Mark +0.20
var rune_split_tongue := 0    # rune-owned: Split Tongue 1 (a FLAG)
var rune_wide_rite := 0       # rune-owned: the Wide Rite +1 to the mark
var rune_open_wound := 0      # rune-owned: Open Wound 1 (a FLAG)
# BATCH FC — THE RUNE OF THE SHARED RUIN replaces Split Tongue in the
# Occultist's five. It is a FLAG: the SHARE is authored in the read site
# (half, rounded down), not carried here, so there is one copy of it.
var rune_shared_ruin := 0     # rune-owned: the Shared Ruin 1 (a FLAG)
# BATCH FC §2 — THE CHAIN BOUND, AND IT IS ENGINE STATE RATHER THAN A RUNE
# FIELD (`weight_of_ruin`'s precedent one screen up: stamped by the battle,
# read by the battle, written by no payload). TRUE while THIS unit's pending
# detonation is one a Shared Ruin jump ARMED. A detonation carrying it does
# not jump onward, and it clears the moment that detonation resolves — so a
# mark the Occultist primed HIMSELF always jumps, and a fed one never chains.
var ruin_shared_in := false
# Warden —
var rune_standing_wall := 0   # rune-owned: the Standing Wall 1 (a FLAG)
var rune_bracing_line := 0    # rune-owned: Bracing Line 5 (percentage POINTS)
var rune_split_shield := 0    # rune-owned: the Split Shield 1 (a FLAG)
var rune_long_watch := 0      # rune-owned: the Long Watch 1 (a FLAG)
var rune_no_block := 0        # rune-owned: Bared Plate 1 (a FLAG) — he cannot Block
var rune_bared_plate_bd := 0.0 # rune-owned: Bared Plate 0.25 (a FRACTION) — its Break
                              # damage, on a field of its own since HE §1: it rode
                              # `rune_bd_bonus`, which retired runes write too, and
                              # it is read only under Heavy Plating (ruled)
# Sharpshooter —
var rune_keen_focus := 0      # rune-owned: Keen Focus 1 (a FLAG)
var rune_heavy_bolts := 0     # rune-owned: Heavy Bolts 20 (points off the split)
var rune_ambush := 0          # rune-owned: Ambush 1 (a FLAG)
var rune_wide_watch := 0      # rune-owned: the Wide Watch 1 (a FLAG) — RETIRED at
                              # FO §2, and the field and its read site are KEPT:
                              # a saved run holding the rune keeps working, the
                              # `rune_split_tongue` contract
var rune_shared_mark := 0     # rune-owned: the Shared Mark 1 (a FLAG)
var rune_long_draw_presses := 0 # rune-owned: the Long Draw +1 press at every stage, and a missed press then drains `SS_SEQ_MISS_DRAIN` (GE)
# Beastmaster —
var rune_long_leash := 0      # rune-owned: the Long Leash +3 to the split point
var rune_shared_hide := 0     # rune-owned: the Shared Hide 1 (a FLAG)
var rune_answering_pack := 0  # rune-owned: the Answering Pack 1 (a FLAG)
var rune_second_whistle := 0  # rune-owned: the Second Whistle 3 (Loyalty on arrival)
var rune_shared_scent := 0    # rune-owned: the Shared Scent 1 (a FLAG)
var rune_bared_fang := 0.0    # rune-owned: the Bared Fang +0.30 companion damage

# ══ BATCH FK — THE EIGHT UNAUTHORED SPECS, THIRTY-NINE FIELDS ══════════════
#
# **SAME CONTRACT AS THE TWENTY-ONE ABOVE**: rune-owned, written by a payload
# and by nothing else, and no live talent node's counter is among them. Every
# INT here is in `Runes.STAT_INT_KEYS` for the AA reason (JSON parses `1` as a
# float and a float into a typed int var is a runtime error at SPAWN, not a
# rounding) — and the FLOATS are deliberately absent from that list, named in
# its own block so the absence reads as a decision rather than an omission.
#
# **NONE OF THE FORTY CARRIES A THRESHOLD OR A BREADTH.** The designer retired
# both secondaries going forward (a gated rune at a flat price is strictly
# worse than a bare one), so no field below is ever refused at the spawn and
# every read site reads a written value or a zero. TRADEOFF survives and eight
# of these carry one — a cost paired with a bigger upside, priced in the same
# payload rather than in a condition.
#
# **THE SEVEN FIELDS THAT ARE STAMPED ON A UNIT THAT DOES NOT WEAR THE RUNE**
# are marked STAMPED below. `rune_long_fuse` is the clearest: the Burn it holds
# open stands on an ENEMY, and `tick_statuses` is unit-side and cannot see the
# party (`_add_bleed_with_burst`'s own note, one file over). They ride
# `mercy_threshold`'s idiom — a party-wide stamp written at the spawn — rather
# than a per-tick party walk.
#
# Berserker — one idle field existed (`rune_bloodrage_step_bonus`) and none of
# these five reaches it: the Last Word and the Slaughterhouse are turn-order,
# Blood Debt re-points a cost, the Butcher's Bill adds a strike, and the Open
# Vein doubles CZ's SECOND term rather than the step the idle field holds.
var rune_last_word := 0       # rune-owned: the Last Word 1 (a FLAG)
var rune_blood_debt := 0      # rune-owned: Blood Debt 1 (a FLAG)
var rune_butchers_bill := 0   # rune-owned: the Butcher's Bill 50 (percent, the roll)
var rune_open_vein := 0       # rune-owned: the Open Vein 1 (a FLAG)
var rune_bleedout_action := 0  # rune-owned: the Slaughterhouse 1 (a FLAG)
var rune_red_sacrament := 0    # rune-owned: Red Sacrament, % of maximum health every hero heals on a bleedout (LP)
var rune_seared_veins := 0   # rune-owned: Seared Veins, % more on his Burn's tick at a body with Bleed on its meter (LP)
var rune_pale_prey := 0   # rune-owned: Pale Prey, crit chance % against a body in Blood Loss (LP)
var rune_hunt_by_firelight := 0   # rune-owned: Hunt by Firelight, crit chance % against a Burning body (LV)
var rune_overflowing_grace := 0   # rune-owned: Overflowing Grace, the ward's cap in % of the bearer's maximum (LV)
var rune_sanctified_ward := 0     # rune-owned: Sanctified Ward, % of a broken ward's full value dealt back (LV)
var rune_blood_for_rage := 0      # rune-owned: Blood for Rage, the Rage a Break of his pays (LV)
var rune_hold_the_breach := 0     # rune-owned: Hold the Breach 1 (a FLAG) (LV)
var rune_breaking_tide := 0       # rune-owned: the crest Breaking Tide, % off every hero's wait on a Break (LV)
# NOT a rune's: a Cleric whose Brand of Judgment lays Ruin answers for it when no Old Gods holder stands (`_living_occultist`).
var ruin_keeper := false
# **NOT RUNE FIELDS, and deliberately not**: the Last Word's re-arm latch and
# the Slaughterhouse's per-turn bound are ENGINE STATE — battle-scoped, written
# by the battle, read by the battle, written by no payload (`ruin_shared_in`'s
# precedent directly above). A per-battle SPEND is not a per-rune MAGNITUDE.
var last_word_armed := true   # re-arms on healing back above the quarter
var free_action_taken := false # one granted turn a turn, however many bleed out
# Pyromancer —
var rune_long_fuse := 0       # rune-owned: the Long Fuse 1 (a FLAG)
var rune_ashfall := 0         # rune-owned: the Ashfall 1 (a FLAG)
var rune_chain_fire := 0      # rune-owned: the Chain Fire 1 (a FLAG)
var rune_ember_leap := 0      # rune-owned: the Ember Leap 1 (a FLAG)
var rune_pyre_debt := 0       # rune-owned: the Pyre Debt 10 (percent of the refund, as recoil)
# Cryomancer — NONE of these five writes `rune_frigid_ranks`,
# `rune_frostbite_ranks`, `rune_hungering_ranks` or `rune_hypothermia_ranks`.
# Those four arrive through `_max_hero_rank(field, rune_field)`, which takes the
# highest node+rune across LIVING HEROES, so a rune written against one COMPETES
# with a talent node on another hero rather than stacking with it.
var rune_second_winter := 0   # rune-owned: the Second Winter 1 (a FLAG)
var rune_killing_cold := 0    # rune-owned: the Killing Cold 5 (percent of max HP per stack)
var rune_glass_prison := 0    # rune-owned: the Glass Prison 1 (a FLAG)
var rune_cold_snap := 0       # rune-owned: the Cold Snap 1 (a FLAG)
var rune_deep_cold := 0       # rune-owned: the Deep Cold 1 (a FLAG)
# Arcanist — `rune_resonant_core_ranks` is IDLE and is NOT what the Rune of the
# Resonant Core writes. That field means "the first cast of each turn builds
# more" (battle.gd's build block, beside the node of the same name); this rune
# carries the METER between battles, which is a different thing entirely and
# needs its own field or the two meanings would share one name.
var rune_resonant_carry := 0  # rune-owned: the Resonant Core 10 (percent carried)
var rune_half_note := 0       # rune-owned: the Half Note 25 (points added to KEEP)
var rune_overtone := 0        # rune-owned: the Overtone 3 (every Nth cast builds double)
var rune_dissonance := 0      # rune-owned: the Dissonance 1 (a FLAG)
var rune_overflow := 0        # rune-owned: the Overflow +1 stack on a crit
# **ENGINE STATE, not a rune field**: the Overtone's cast counter is per-battle
# and the carried meter is per-RUN, so the carry lives on the run's member dict
# (`run_state`) and only the counter is here.
var overtone_casts := 0
# Swordmaster — the Whetstone writes `rune_seasoned_off_bonus`, the idle field
# the Rune of the Bared Guard used to write, AND its own flag. The flag is what
# advances the counter, so the read site reads exactly `rune_seasoned_off_bonus`
# when the counter is zero and a flat writer is unchanged by this batch.
var rune_growing_edge := 0       # rune-owned: the Whetstone 1 (a FLAG — it arms the growth)
var rune_mirror_guard := 0    # rune-owned: the Mirror Guard 50 (percent returned)
var rune_open_line := 0       # rune-owned: the Open Line 1 (a FLAG)
var rune_long_blade := 0      # rune-owned: the Long Blade 1 (a FLAG)
var rune_naked_blade := 0     # rune-owned: the Naked Blade 1 (a FLAG)
var whetstone_turns := 0      # engine state: turns held in Aggressive, reset on a switch
# Holy — written against `second_resource_name == "Mercy"` at every read site,
# never against the FIELD: `second_resource` is also Resonance and Focus, so a
# rune written against the field reaches two other specs.
var rune_vigil := 0           # rune-owned: the Vigil 1 (a FLAG)
var rune_open_hand := 0       # rune-owned: the Open Hand 1 (a FLAG)
var rune_long_watch_mercy := 0 # rune-owned: the Long Watch (Holy) 1 (a FLAG)
var rune_grace := 0           # rune-owned: the Grace 50 (percent of the echo)
var rune_martyr := 0          # rune-owned: the Martyr 1 (a FLAG)
# Devout —
var rune_layered_aegis := 0   # rune-owned: the Layered Aegis 1 (a FLAG)
var rune_deep_absorb := 0     # rune-owned: the Deep Absorb +1 Faith an absorb
var rune_fourth_stack := 0    # rune-owned: Forbearance +1 to the release
var rune_bare_altar := 0      # rune-owned: the Bare Altar 1 (a FLAG)
# Survivalist — none of these five is written against Trapper's +8% step.
# FORCE OF NATURE REPLACES that term via `elif` rather than adding to it, so a
# rune written against the 8% is silently worth nothing to a Survivalist holding
# that capstone. All five are written elsewhere on purpose.
var rune_long_poison := 0     # rune-owned: the Long Poison 1 (a FLAG), read off the Poison's SOURCE at `_apply_poison`.
var rune_second_barb := 0     # rune-owned: the Second Barb 1 (a FLAG)
var rune_full_board := 0      # rune-owned: the Full Board 1 (a FLAG)
var rune_carrion := 0         # rune-owned: the Carrion 1 (a FLAG)
var rune_thin_blood := 0      # rune-owned: Thin Blood 1 (a FLAG)
# ══ BATCH HF — THE FIFTEEN THAT READ NO ENGINE ══════════════════════════════
# **EVERY ONE IS A FLOAT, AND DELIBERATELY OFF `Runes.STAT_INT_KEYS`.** A flag
# carried as 1.0 reads `> 0.0` exactly as an int flag reads `> 0`, and a float
# field needs no row in that list — a `rune_` int whose name does not end
# `_ranks` does (EM's rule), and forgetting it is a runtime error at the spawn.
# Each reads only its class's kit, its class resource, a status its own kit
# lays, or healing and damage in general (HF §0); the read sites say which.
# Cleric —
var rune_abundance := 0.0         # Abundance 1.0: his overheal becomes a shield on them
var rune_returned_burden := 0.0   # Returned Burden 1.0: what Unburden lifts is cast onto an enemy
var rune_burning_ground := 0.0    # Burning Ground 0.05: the burn's share of his maximum health (PROPOSED)
var rune_eleventh_hour := 0.0     # Eleventh Hour 1.0: Heal's increase below Battle.ELEVENTH_HOUR_AT of the ally's health
var rune_vow_of_silence := 0.0    # Vow of Silence 0.50: his heals' increase — and he deals no damage
# Mage —
var rune_unravel := 0.0           # Unravel 1.0: Magic Burst's weakness reaches every enemy
var rune_seeking_missiles := 0.0  # Seeking Missiles 1.0: a missile more per weakened enemy
var rune_detonating_ward := 0.0   # Detonating Ward 1.0: the share of what the ward absorbed it deals back
var rune_clarity := 0.0           # Clarity 0.50: a spell cast at full Mana deals this much more
var rune_profligate := 0.0        # Profligate 0.40: his spells deal this much more — and cost twice the Mana
# Warrior —
var rune_goading_roar := 0.0      # Goading Roar 0.25: what an enemy his taunt binds deals less
var rune_rending_blows := 0.0     # Rending Blows 3.0: the deepest Sunder a Crushing Blow can stack to
var rune_grudge_struck := 0.0     # Grudge 0.40: more against the last enemy that struck him
var rune_grudge_rest := 0.0       # Grudge -0.20: against every other enemy — ITS COST, a real term
# Hunter —
var rune_common_foe := 0.0        # Common Foe 1.0 (the Tracker until KB): the first enemy he damages is tracked
var rune_pounce := 0.0            # Pounce 1.0 (the Skirmisher until KB): the opening attack, and again after quiet turns
var rune_opportunist_shot := 0.0  # Opportunist 1.0: Powershot's increase against a stunned enemy.
# (NOT named after the rune alone: `opportunist` is the Swordmaster node counter FX
# left dormant, and `rune_X` beside `X` is the re-keyed pair `check_em` holds
# together — a name that shadowed it would claim a kinship the two do not have.)
var rune_tusk_and_bristle := 0.0  # Tusk and Bristle 1.0: Summon Companion can call Aper
# **AND THE BATTLE STATE THEY NEED, NONE OF IT NAMED `rune_*`** (`check_ez` §4:
# a `rune_*` field is written by `runes.json` and by nothing else).
# Grudge — the enemy whose blow last reached him, through the one door every
# blow that reaches a body passes (`note_blow_met`'s line in the strike loop).
# Null until one does, and null again when it falls: no grudge, no penalty.
var grudge_foe: BattleUnit = null
# Detonating Ward — armed when he casts Nexus Ward wearing the rune, and what
# every barrier absorb books while it is armed; spent when the barrier breaks
# or ends. On the UNIT and not on the status, because the expiry door hands the
# battle an id and not the status that left.
var ward_det_armed := false
var ward_det_absorbed := 0
# Aper — its charges since it was fielded. On the BODY, so a fresh summon, a
# swap and a new fight each start it over (a returning companion is a fresh
# body; `_do_summon`).
var aper_strikes := 0
var second_barb_next := 0     # engine state: where the barb's cycle stands
# **ENGINE STATE AND NOT A RUNE FIELD**: the Glass Prison stamps this on the
# BODIES it seals, not on the Cryomancer, so a prison laid while the rune was
# worn stays glass even if the wearer falls — and an ordinary hold laid by the
# same hero on another turn is not retroactively made fragile. `ruin_shared_in`'s
# precedent: stamped by the battle, read by the battle, written by no payload.
var glass_hold := false
# **THE TWO ENEMY-SIDE STAMPS, AND THEY ARE DELIBERATELY NOT NAMED `rune_*`.**
# `check_ez` §4 asserts that a `rune_*` field is written by `runes.json` and by
# NOTHING ELSE, and the rule is right: a rune field whose value can arrive from
# a script is a field whose value is not the rune's. **An enemy never wears a
# rune**, so what is stamped onto one is a BATTLE FACT about that body and not a
# rune's payload — the Long Fuse holds THIS enemy's burn clock, the Deep Cold
# lifts THIS enemy's chill cap. The rune's own field stays on the hero where the
# payload wrote it. (`mercy_threshold`'s idiom, and `ruin_shared_in`'s naming.)
var burn_clock_held := false  # stamped: a Long Fuse Pyromancer stands, so Burn does not tick down
var chill_uncapped := false   # stamped: a Deep Cold Cryomancer stands, so Chilled does not cap
# **ENGINE STATE**: the Rune of the Grace's owed echo, as a PERCENTAGE of each
# hero's own maximum rather than a healed total — the hymn is a fraction of each
# body and a banked total would pay the smallest hero the largest one's number.
# Banked at the cast, spent at the turn's end, zeroed as it is read.
var grace_echo_pct := 0.0

# **NOT A RUNE FIELD AND DELIBERATELY NOT ONE: the Answering Pack's spend.**
# The rune says "once a fight", so what is per-BATTLE is the SPEND and not the
# holding — `battle.gd`'s spawn writes the field above once and never again,
# and this is reset beside it. A rune field doubling as its own spent-flag
# would be a rune that stops being held.
var answering_pack_spent := false

# **AND NOT A RUNE FIELD EITHER: the Shared Scent's carry.** The rune field is
# the HOLDING; this is the meter a fallen companion left behind, written at
# `_on_beast_death` and spent at the next `_do_summon`. It is per-battle state
# in the same sense `loyalty` itself is.
var shared_scent_bank := 0
var pact_flesh_ranks := 0     # Pact of Flesh: percentage POINTS off Dark Pact's 20%
var barter_step := 0          # Dark Barter: +% on Dark Pact's base 15% party heal
var avatar_ruin := 0          # capstone: the Ruin threshold it installs (5), gate AND
                              # magnitude in one field (AW's `judgement` precedent)
var soul_glut := 0            # capstone: the Ruin lifesteal feeds everyone

# ---- BATCH BM §2: the thirty-six ROW-8 fields, one read site each ----
# Every one of these is an ADDITIVE magnitude in the units its read site
# sums, the house form since AR. The read site is named on each line.
# --- Warrior ---
var slaughterhouse := 0       # Slaughterhouse: the buildup a bleedout leaves
                              # behind instead of zero — the bleedout site
var last_rites := 0           # Last Rites: Rage paid per point of damage under
                              # 25% health — take_hit, above every other cut
var bloodwake := 0            # Bloodwake: Rage per +1% damage — the attacker block
var whetstone := 0            # Whetstone: Attack a crit adds, permanently — the crit site
var waiting_guard := 0        # Waiting Guard: parries he may BANK — turn start
var banked_guards := 0        # ...and how many he is holding right now
var overpressure := 0         # Overpressure: % of wasted Break dealt as damage —
                              # the pressure_add block in take_hit
var iron_debt := 0            # Debt of Iron: % of the bank Crushing Blow spends
var iron_bank := 0            # ...the bank itself, filled at the mitigation site
var whole_room := 0           # The Whole Room: his taunts never expire — tick_statuses
var standard_bearer := 0      # Standard Bearer: % of his armor every ally wears
# --- Mage ---
var sea_of_flame := 0         # Sea of Flame: +% fire damage per BURNING enemy
var forge_body_pct := 0       # Forge Body: -N% damage taken per remaining Burn TURN
                              # on the field (capped), the prevented damage thrown
                              # at a burning enemy. It REPLACES `forge_body`, which
                              # measured the drain BS §2 deleted.
var powder_keg := 0           # Powder Keg: % of a Detonation banked into the next
var keg_bank := 0             # ...the bank itself
var winters_depth := 0        # Winter's Depth: -% Constitution per Chilled stack
var cold_storage := 0         # Cold Storage: % max resource per HELD enemy, to allies
var frostbound_hours := 0     # Frostbound Hours: turns held per cooldown turn refunded
var convergence := 0          # Harmonic Convergence: stacks per +1 Resonance gained
var blowback := 0             # Blowback: % of recoil dealt outward instead
var entropy_toll := 0         # Entropy's Toll: Resonance banked at the end of his turn
# --- Cleric ---
var font_of_light := 0        # Font of Light: Mana per 2 points of overheal
var mercy_aegis := 0          # Communion of Mercy: party -% damage per Mercy held
var watchtower := 0           # Watchtower: the health % that pulls her turn forward
var watchtower_used := false  # ...at most once a turn
# BATCH DR §3 — BATTLE POISE's free Guard Change, spent at most once a turn.
# Cleared at the top of each of HIS turns in `_player_turn`, beside
# `watchtower_used`, which is the same shape for the same reason.
var poise_pivot_used := false
var layered_faith := 0        # Layered Faith: a shield ADDS rather than replaces
var creed := 0                # Creed: Faith is paid on the party's highest peak
var eternal_ground := 0       # Eternal Ground: Consecrated Ground never expires
var weight_of_ruin := 0       # Weight of Ruin: the Ruin depth that halves and seals
var broken_mind := 0          # Ruined Mind: the Ruin depth past which a boss
                              # can no longer resist his Bewitchment
var blood_communion := 0      # Blood Communion: % of his Break dealt, healed
var rune_blood_communion := 0 # rune-owned: the crest Tithe's share, summed at the same site (HO §3a)
# --- Hunter ---
var cocktail := 0             # Cocktail: other statuses per extra Poison stack
var set_and_forget := 0       # Set and Forget: a sprung trap re-arms next turn
var trap_rearm := 0           # ...the trap owed a re-arm (0 = none)
var practised_hands := 0      # Practised Hands: cooldown turns every cast refunds
var continuous_aim := 0       # Continuous Aim: +0.1% damage per Focus, per point
var sunder_shot := 0          # Sunder Shot: % of his armor pen applied to Constitution
var metronome := 0            # Metronome: % of Focus that survives a payout
var kindred := 0              # Kindred: the Loyalty depth that re-fires the arrival
var free_swap := 0            # Instinctive Rotation: a swap costs no turn
var ghost_pack := 0           # Ghost Pack: % power of a beastless companion strike
# BATCH CH — the four the Hunter nine needed. Everything else those cards do is
# carried by a STATUS, which expires by itself and cannot leak past a battle
# (BQ's standard); these four are the cases a status cannot hold.
var last_howl := 0            # Last Howl: % strike damage per Loyalty stack a
                              # falling companion had earned (0 = not sworn).
                              # ARMED, not timed — it stands for the rest of the
                              # battle, so it cannot ride a duration.
var last_howl_dmg := 0        # ...the buff it has paid out so far, accumulated.
                              # SEPARATE FROM THE ARMING VALUE on purpose: one is
                              # the rate, the other the total, and a single
                              # counter holding both is AW's two-magnitudes trap.
var reacquire_bank := 0       # Reacquire: the Focus banked while he is away from
                              # the named mark. A BANK, not a duration — it waits
                              # until he returns, however many turns that takes.
var stalking_next := 0        # Stalking Horse: which affliction the NEXT attacker
                              # takes. It must survive the status's own refresh,
                              # so a re-cast does not restart the cycle at Poison
                              # and hand the same enemy the same status twice.

# Active statuses: {id, label, short, color, turns}
var statuses: Array = []

# BATCH IE §2a — A CHIP IS NOT A STATUS (ID's ruling 2, the designer's). An engine's chip
# (★) is drawn to tell the player what his engine is doing, so it lives here and never in
# `statuses`: nothing ticks, dispels or counts it, it books no Sanctity event and floats
# nothing. Same shape as an entry in `statuses` (id, label, short, color, turns -1, desc),
# so the chip row draws both; `set_engine_chip` is its one writer, `engine_chip` its reader.
var engine_chips: Array = []

# BATCH IG §1 — AND EVERY OTHER DISPLAY CHIP IS DRAWN THE SAME WAY (IF's ruling 5, the designer's).
# A display chip is one whose status nothing read for its payout: the payout is a unit field
# (`iron_will_ranks`, `berserk_strikes`, `faith_peak` …) and the chip only draws it. Laid through
# the status door, each was a Sanctity event arriving and leaving and a float that spent a die;
# drawn here, nothing ticks, dispels, cleanses or counts one, and none books an event or floats.
# Same shape as a status entry (id, label, short, color, turns, desc, power), so the row draws all
# three lists; `set_display_chip` is the one writer, `display_chip` the reader. A chip's `turns`
# is shown and never counted down here — its owner's field is the clock (Enraged's timer).
var display_chips: Array = []
# BATCH KL — A WARBAND KIND's PASSIVES, off its `passives` in enemies.json ({id, display_name, description}): a passive takes a
# move's place in the kit, works without a turn, and shows itself when it works (`Battle._kl_fired`, `_kl_refresh_passives`).
var passives: Array = []

# Battle-log hook (set by the battle scene) so talent procs that happen
# inside this unit (Enraged, Unrelenting Assault) reach the combat log.
var log_proc := Callable()

# Status-expiry hook (set by the battle scene): fires once per status
# that ticks out naturally, AFTER the expired entries are filtered away —
# so a handler may safely apply new statuses (Lingering Torment).
var status_expired_cb := Callable()

# BATCH IH §0.2 — A CONJUNCTION's END, AND WHY (set by the battle scene): fires once when a
# composition leaves this body, with its id and the reason the log line already names — the
# clock, a cleanse, a consumer, the body dying. The playtest readout keeps it; nothing else reads it.
var conj_end_cb := Callable()

# Mercy hook (set by the battle scene on heroes): fires when this unit
# crosses below 50% health, from any damage source.
var below_half_cb := Callable()
# BATCH FK — the Rune of the Last Word's hook, beside the Mercy one because it
# is the same kind of thing at a different line: the battle scene owns what
# happens (a turn granted is turn-order state and the unit cannot see the
# timeline), the unit owns WHEN.
var last_word_cb := Callable()
# ...and the Rune of the Vigil's, which is the Mercy line crossed UPWARD. Same
# split as `below_half_cb`: the unit owns when, the battle owns who pays.
var heal_above_half_cb := Callable()
# ...and the Rune of the Glass Prison's. A glass cell shatters on the first
# point of damage from ANY source, and a release is turn-order work the unit
# cannot do — same split again.
var glass_cb := Callable()
# The two Holy reversal hooks (Batch AV) are declared with the rest of her
# state above: `intercession_cb` (asked whether the refusal can be PAID, so it
# returns a bool) and `martyrdom_cb` (reports a spent latch).


# The threshold is 50% by default; Guardian Angel stamps a higher one on
# the whole party at spawn.
#
# **BATCH FK — THE LAST WORD'S QUARTER IS CHECKED HERE AND NOT AT A SITE OF ITS
# OWN.** Both crossings the game can make — `take_hit` and `take_tick_damage` —
# already funnel through this one function with `was_above` computed against the
# health BEFORE the subtraction, so a second threshold is two lines here rather
# than a third and fourth call site that could drift out of step with these two.
# The quarter is a LITERAL and the half is a party-wide stamp, deliberately:
# Guardian Angel moves the Mercy line and nothing moves this one.
const LAST_WORD_AT := 0.25
func _check_below_half(was_above: bool) -> void:
	if is_hero and not is_companion and was_above \
			and hp <= max_hp * mercy_threshold and below_half_cb.is_valid():
		below_half_cb.call(self)
	# **THE LATCH IS WHAT MAKES IT REPEATABLE RATHER THAN CONTINUOUS.** Without
	# it every subsequent hit taken below the quarter is another crossing as far
	# as `was_above` is concerned only on the first one — but a heal back over
	# the line and a second dive must pay again, and that re-arm is in
	# `heal_amount` where the line is crossed upward. Disarming here is what
	# stops one dive paying twice through two different damage doors in the
	# same turn.
	if rune_last_word > 0 and is_hero and not is_companion and last_word_armed \
			and hp > 0 and hp <= max_hp * LAST_WORD_AT and last_word_cb.is_valid():
		last_word_armed = false
		last_word_cb.call(self)


# The health Martyrdom hands back — named so the test can read the number the
# capstone text promises rather than a literal buried in a branch.
const MARTYRDOM_RETURN := 0.30


# THE ONE PLACE THE HOLY CLERIC'S TWO REVERSALS ANSWER A LETHAL BLOW (Batch
# AV). Called from take_hit AND take_tick_damage, so a tick death is refused
# exactly as an attack death is, and it sits AFTER a unit's own saves
# (Undying, Undying Rage, Ashes of Al'ar) — her net is the party's last one.
# THE ORDER IS DELIBERATE: Intercession is a cast with a two-turn window and
# a price, so it goes first. Letting a paid, expiring refusal lapse while a
# permanent capstone sat unused is the worse failure.
func _holy_reversal() -> void:
	if hp != 0:
		return
	# BATCH BO §5 — RITE OF RETURN GOES FIRST, and the reason is AV's own
	# ordering argument taken one step further: the more SPECIFICALLY BOUGHT
	# and the shorter-lived a refusal is, the sooner it should spend. The Rite
	# was cast on THIS ally by name, holds 3 turns and costs Holy 30% of her
	# health; Intercession blankets the whole party for a window; Martyrdom is
	# a permanent capstone. Letting the named, expiring, already-paid-for
	# promise lapse while a blanket window covered the same death is the
	# failure this order refuses.
	#
	# `rite_cb` decides whether it can be PAID — it returns false when the
	# Cleric who swore it is gone — so "the rite is spent" and "there is nobody
	# left to spend it" are the same line of code (the intercession pattern).
	#
	# UNLIKE INTERCESSION AND MARTYRDOM, THE HANDLER PERFORMS THE RESTORE AS
	# WELL AS THE PRICE, AND THE REASON IS A SPECIFIC RE-ENTRANCY: Holy may
	# swear this on HERSELF. The toll is 30% of her health paid through
	# `take_tick_damage`, which re-enters this very function — so the rite has
	# to be SPENT and the health RESTORED before the bill lands, or she answers
	# her own toll forever, and a bill collected while she still sat at zero
	# would mark her dead a line before the restore ran. Order is everything
	# here; the handler is the only scope that can hold all of it.
	if has_status("rite_return") and rite_cb.is_valid() \
			and bool(rite_cb.call(self)):
		return
	# Intercession: the STATUS is the one answer to "is the refusal live", so
	# the window expires by itself and nothing has to remember to clear a
	# flag. The callback decides whether the Cleric can PAY the stack — it
	# returns false when she holds none, and then the hero simply dies.
	if has_status("intercession") and intercession_cb.is_valid() \
			and bool(intercession_cb.call(self)):
		hp = 1
		float_text("INTERCESSION", Color(0.95, 0.9, 0.55), true)
		return
	# Martyrdom (capstone): the first hero to fall each battle is returned at
	# 30%. A refusal-and-restore, not a death followed by a revive — the same
	# machinery Undying Rage and Ashes of Al'ar use, so the hero never leaves
	# the initiative order and no death is booked against the party.
	if martyrdom_guard and martyrdom_cb.is_valid():
		hp = maxi(int(max_hp * MARTYRDOM_RETURN), 1)
		float_text("MARTYRDOM", Color(0.95, 0.9, 0.55), true)
		martyrdom_cb.call(self)


# ASHES OF AL'AR — the phoenix refuses the grave, once per battle. ONE
# IMPLEMENTATION, TWO CALLERS (take_hit and take_tick_damage), so a tick death
# is refused exactly as an attack death is. It was written out twice before
# Batch BB gave the ability a home; the duplication is what let the two copies
# be re-pointed independently, so they share a function now.
#
# IT SITS ABOVE `_holy_reversal` AT BOTH CALLERS AND THAT ORDER IS AV'S: a
# unit's OWN saves answer first, and the Holy Cleric's net is the party's last.
func _ashes_guard() -> void:
	if hp != 0 or ashes_return <= 0 or ashes_used:
		return
	ashes_used = true
	hp = maxi(int(max_hp * 0.01 * ashes_return), 1)
	float_text("REBORN IN ASH", Color(1.0, 0.6, 0.2), true)
	_proc_log("Ashes of Al'ar — %s rises from the ashes (%d%% HP)" % [
		unit_name, ashes_return])


# feat/fight-modifiers — THE WARD AN EVENT LAID: the party's last net, below the unit's own saves and the Holy Cleric's.
func _fight_ward() -> void:
	if hp == 0 and fight_ward_cb.is_valid() and bool(fight_ward_cb.call(self)):
		hp = 1


func _proc_log(text: String) -> void:
	if log_proc.is_valid():
		log_proc.call(text, "#b0a8e0")


# BATCH HS §2c — A BREADTH READER, SO IT COUNTS INGREDIENTS: a Rupture is the Burn
# and the Chilled it is made of, two debuffs, as the unmerged chips were.
# BATCH HU §4 — BROKEN IS NOT A DEBUFF IT COUNTS (RULED BY THE DESIGNER), matching the
# breadth count (`battle._status_count`), which has excluded it by rule since it was
# written. Broken is a meter state with a chip, not an affliction anybody laid (HT §2e),
# and this count is what *Iron Will* pays on (the node's name again since IK §4): counting it, a Broken
# hero holding the node took one debuff's worth less damage for being Broken.
func count_debuffs() -> int:
	var n := 0
	for s in base_statuses():
		if String(s.id) != "broken" and DEBUFF_IDS.has(s.id):
			n += 1
	return n

var sprite: AnimatedSprite2D
var _plate_root: Node2D    # nameplate container owned by the battle scene
var _plate_panel: Panel
var _plate_style: StyleBoxFlat
var _intent_label: Label   # BATCH BL §1: the declared action, on the plate
var _plate_active := false # gold border: it's this unit's turn
var _turn_ticked := false  # BATCH KN: its clock has ticked inside the turn the border marks (`bearer_turn_words`)
var _plate_hover := false  # light border: hovered / targeted
var _hp_fill: ColorRect
var _hp_text: Label
var _res_fill: ColorRect
var _res_text: Label
var _res2_fill: ColorRect
var _res2_text: Label
var _pressure_fill: ColorRect
var _pressure_text: Label
var _chips_root: Node2D
var _idle_texture: Texture2D
var _target_btn: Button
var _target_marker: Label
var _base_tint := Color.WHITE
var _base_scale := 2.6



# ═════════════════════════════════════════════════════════════════════════════
# BATCH FT — THE THREE CLASS SPINES, BUILT ON NOBODY
#
# MOMENTUM (Warrior), CHANNEL (Mage) and SANCTITY (Cleric) are the three cores
# the class merge needs and the game does not have. They are built here as
# MACHINERY WITH NO OWNER: every field below is declared, every payout below is
# reachable, and NOTHING in `scripts/` or `data/` turns any of them on.
#
# **THE THREE SWITCHES ARE THE WHOLE SAFETY PROPERTY.** Each spine's payout is
# guarded on its own `*_active` flag, every flag defaults FALSE, and no spec
# passive, talent payload, rune payload or card handler writes one. `check_ft`
# §0 asserts that — over the live spec table and over the whole of `scripts/`
# and `data/` — and it is the assertion that INVERTS the day a spine is
# attached, the way `check_ez` §1 and `check_fk` §2 both did.
#
# **THE BUILDING HALVES ARE NOT GUARDED AND THAT IS DELIBERATE.** `mana_spent`,
# the Momentum accumulators and the Sanctity event ledger fill for
# everybody, because a counter that only runs for its owner is a counter no gate
# can drive on an ordinary hero — and each of them costs one integer. **THE
# PAYOUTS ARE WHAT THE FLAGS STOP**, and there are exactly three of them:
# `channel_bonus`, `momentum_delay_mult` and `sanctity_turn_bonus`.
#
# WHAT IS NOT HERE: no display. §0 of `docs/reports/FT.md` reports what these
# three will need when they are attached; the bar is a single fill and a single
# label and it is not widened here.
# ═════════════════════════════════════════════════════════════════════════════

# The three switches. **BATCH GK: THEY FOLLOW THE ENGINES** — the three spines
# are engine runes now, and `_sync_engine_switches` is the one place a switch is
# written, off `engines` at `setup`. A hero who holds the rune has the switch on
# and nobody else does; `check_ft` §0 is the gate that says so.
var momentum_active := false
var channel_active := false
var sanctity_active := false


func has_engine(pid: String) -> bool:
	return engines.has(pid)


# feat/event-duel — the chance this hero's Essences give an action of `kind` ("negate_attack", "physical_twice",
# "magic_twice"), and the Essence that gives it. Two Essences of one kind do not add: the larger is read. {} when none.
func essence_of(kind: String) -> Dictionary:
	var best := {}
	for e in essences:
		if e is Dictionary and String(e.get("kind", "")) == kind \
				and float(e.get("chance", 0.0)) > float(best.get("chance", 0.0)):
			best = e
	return best


# The chip an engine's live text lives on. The first engine keeps the id the one
# spec passive always used, so a single-engine hero's chip is exactly what it
# was; the second slot's engine gets its own.
func engine_chip_id(pid: String) -> String:
	var at := engines.find(pid)
	return "spec_passive" if at <= 0 else "spec_passive_%d" % (at + 1)


# BATCH IE §2a — THE ENGINE CHIP's ONE WRITER. It lays the chip in `engine_chips` and draws
# the row: no `note_status_event`, no `float_text` — the two things the status door does for a
# status ARRIVING, which a chip is not.
func set_engine_chip(pid: String, label: String, short: String, color: Color,
		desc := "") -> void:
	var id := engine_chip_id(pid)
	var s := engine_chip(pid)
	if s.is_empty():
		engine_chips.append({"id": id, "label": label, "short": short, "color": color,
			"turns": -1, "desc": desc})
	else:
		s.label = label
		s.short = short
		s.color = color
		s.desc = desc
	_refresh_chips()


func engine_chip(pid: String) -> Dictionary:
	var id := engine_chip_id(pid)
	for s in engine_chips:
		if s.id == id:
			return s
	return {}


# Rewrites a standing engine chip's words; false when he holds no chip for that engine.
func update_engine_chip(pid: String, short: String, desc: String) -> bool:
	var s := engine_chip(pid)
	if s.is_empty():
		return false
	s.short = short
	s.desc = desc
	_refresh_chips()
	return true


# BATCH IG §1 — THE DISPLAY CHIP's ONE WRITER: lays it, or rewrites the one standing, and draws the
# row. No `note_status_event`, no `float_text` — the status door's two acts for a status arriving.
func set_display_chip(id: String, label: String, short: String, color: Color, desc := "",
		power := 0, turns := -1) -> void:
	var s := display_chip(id)
	if s.is_empty():
		display_chips.append({"id": id, "label": label, "short": short, "color": color,
			"turns": turns, "desc": desc, "power": power})
	else:
		s.label = label
		s.short = short
		s.color = color
		s.desc = desc
		s.power = power
		s.turns = turns
	_refresh_chips()


func display_chip(id: String) -> Dictionary:
	for s in display_chips:
		if s.id == id:
			return s
	return {}


func has_display_chip(id: String) -> bool:
	return not display_chip(id).is_empty()


# Rewrites a standing display chip's words (and its power or shown turns, when given) — false when
# none stands, `update_status`'s contract, so a caller that lays one on a miss reads as it did.
func update_display_chip(id: String, short: String, desc: String, power := -1,
		turns := 0) -> bool:
	var s := display_chip(id)
	if s.is_empty():
		return false
	s.short = short
	s.desc = desc
	if power >= 0:
		s.power = power
	if turns > 0:
		s.turns = turns
	_refresh_chips()
	return true


# Takes a display chip off the row; nothing when none stands. It books nothing: a chip leaving is
# not a status leaving.
func remove_display_chip(id: String) -> void:
	var before := display_chips.size()
	display_chips = display_chips.filter(func(s): return s.id != id)
	if display_chips.size() < before:
		_refresh_chips()


func _sync_engine_switches() -> void:
	momentum_active = engines.has("momentum")
	channel_active = engines.has("channel")
	sanctity_active = engines.has("sanctity")

# ── CHANNEL (Mage) — builds per Mana spent, pays spell damage ────────────────
#
# **IT READS THE COST AND NEVER THE ABILITY, WHICH IS WHAT MAKES IT A CORE.**
# The build half is `note_resource_spent` below: it takes a plain integer that
# `battle.gd` computed as the NET off the bar, and the only other thing it looks
# at is `resource_name`. It cannot see the element, the school, the target or
# the card, so a Pyromancer and a Cryomancer build it identically — which is the
# rule a core engine has to satisfy. `check_ft` §1 asserts that property against
# the function's own source rather than trusting this paragraph.
#
# **THE RATE IS RULED AT FU §2; THE PAYOUT AND THE CAP ARE STILL FT's.** The
# designer ruled that FREE CASTS BUILD and set a target rather than a number: a
# Mage reaches ROUGHLY HALF the cap by the end of a normal fight, with the cap
# left to long fights and bosses. The step below is the one that lands all three
# Mage specs' median at three steps on driven rung-1 trash fights; the reading,
# and the spread between the specs that one step cannot close, are in
# `docs/reports/FU.md` §2. FT's 40 was a placeholder chosen so it could drive.
const CHANNEL_MANA_PER_STEP := 42
const CHANNEL_MAX_STEPS := 6
const CHANNEL_STEP_BONUS := 0.03
# **A FREE CAST COUNTS AS A FLOOR VALUE OF MANA RATHER THAN ZERO (FU §2).** One
# term, not two: every CAST books `max(net, floor)` at `note_resource_spent`, so
# the engine keeps its stated shape — builds per Mana spent — and a cast that
# took nothing off the bar carries a nominal value. A parallel cast-counter
# would be a second mechanism for one question. **THE FLOOR IS THE CHEAPEST
# PRICE A MAGE CAN PAY (Blink, 10), SO IT LIFTS NO CARD HE PAYS FOR** — a Mage's
# price is 10 or more, or zero under Effortless — and in play it touches the
# free casts and nothing else. That relation is the number's reason, and
# `check_ft` §5 asserts it rather than trusting this comment.
const CHANNEL_CAST_FLOOR := 10
# **AND "SPELL DAMAGE" IS A RULING, NOT MACHINERY.** There is no `is_spell` flag
# on `Ability`. The available partition is `dmg_type`, so *spell* has to mean
# *not physical* — or Channel pays into all damage and buys the basic attack
# with it. The constant is the ruling's one line; `channel_bonus()` reads it.
const CHANNEL_SPARES_PHYSICAL := true
var mana_spent := 0        # NET Mana off the bar, by `note_resource_spent` — a CAST books at least the floor

# ── MOMENTUM (Warrior) — builds per exchange, pays initiative ────────────────
#
# **BOTH HALVES, IN THE SAME TURN.** An EXCHANGE is booked only for a turn in
# which he BOTH dealt damage and the fight reached him — a blow met him, or he
# lost health — which is what makes a Berserker and a Warden build it
# identically: it reads the exchange, not the style. **THE METER STEPS ON EVERY
# `MOMENTUM_EXCHANGES_PER_STEP`-th EXCHANGE (FV §2), AND A HERO NO BLOW REACHES
# AND WHO LOSES NO HEALTH BOOKS NO EXCHANGE, HOWEVER MUCH HE DEALS.** That is a
# consequence of reading the exchange rather than the output, stated here so it
# is not discovered.
#
# **AND "A TURN" IS THE SPAN BETWEEN HIS TURNS, NOT THE GLOBAL INDEX.** That is
# the one decision in this engine that a reader will get wrong. `battle_turn` is
# stamped from `_turns_taken`, which counts UNIT turns across the whole field —
# so a hero deals on index N and is struck back on N+3, and a meter keyed on
# that index would see the two halves of one exchange as different turns and
# never book anything. `trance_taken`'s own comment argues this out in full and
# picks the span; Momentum wants the same window, so it carries the same shape.
#
# **TWO ACCUMULATORS RATHER THAN A READ OF `trance_taken`**, because Battle
# Trance CONSUMES that field — `battle.gd` zeroes it at every tick — and two
# readers of one consumed accumulator is one of them getting a zero it did not
# earn. The taken half rides `_report_taken`, the one door below every death
# refusal; the dealt half rides `battle.gd`'s `_book_dealt`, which hangs off the
# `dmg_hero_` branch of `_stat` — the single site every hero damage credit in
# the game already passes through, with companions routed to their hunter by
# `_contrib_name` for free. All of them are zeroed when the span is closed.
#
# **AND THE TAKEN HALF HAS A SECOND DOOR, BECAUSE HEALTH LOST IS NOT THE SAME AS
# BEING STRUCK (FV §1).** `momentum_taken` books health actually removed, so a
# blow his defence turned booked NOTHING: a BLOCK, an absolute PARRY (Feint,
# Untouchable) and a barrier that ate the whole blow each left the span empty —
# driven, not argued — which is FT's `battle_turn` failure in a new place, and
# it bit hardest on the spec that stands in front. `momentum_met` counts every
# blow that REACHES him, whatever his defence then does with it, and it is
# written at the one line in `battle.gd`'s strike loop that every such blow
# passes, above the Block roll. A MISS never reaches that line and books
# nothing. **IT IS A SECOND FIELD RATHER THAN A FLOOR ON THE HEALTH LEDGER**,
# which is how Channel's free cast was handled (FU §2): a free cast and a costed
# one are ONE population — casts — differing in amount, while a blow turned
# aside and a Burn tick taken are two, and folding a count into
# `momentum_taken` would make a health figure lie to the first thing that reads
# its size.
const MOMENTUM_MAX_STEPS := 8
const MOMENTUM_STEP_HASTE := 0.04
# **FV §2 — THE RATE IS EXCHANGES A STEP, AND IT IS AT ITS STOP.** The
# designer's target was ROUGHLY A THIRD OF THE CAP by the end of a normal fight,
# on the premise that the meter would outrun it. Measured on driven untalented
# rung-1 fights it does the reverse: at one step an exchange a normal fight ends
# around that third, two of the three Warrior specs under it, and the cap is a
# long-fight event. An exchange is booked at most once a turn, so FT's rate is
# the fastest this shape offers and any slower one moves every spec further from
# the target. The constant is named so a ruling is one line; the reading, and
# the spread between the specs that no single rate can close, are in
# `docs/reports/FV.md` §2.
const MOMENTUM_EXCHANGES_PER_STEP := 1
var momentum := 0
var momentum_exchanges := 0  # exchanges booked this battle; the meter steps on every Nth
var momentum_dealt := 0    # damage DEALT since his last turn
var momentum_taken := 0    # damage TAKEN since his last turn
var momentum_met := 0      # blows that REACHED him since his last turn (FV §1)

# ── SANCTITY (Cleric) — builds per status transition, pays duration ──────────
#
# **IT IS NOT TRAPPER'S READER AND THE DIFFERENCE IS THE WHOLE DESIGN.**
# `battle._status_count` reads a target's status LIST at strike time over the
# curated `DEBUFF_IDS` allowlist — a STATE reader, debuffs only, one body.
# Sanctity counts APPLICATION EVENTS: any status, any body, any source, as they
# happen. A state reader cannot see a status that landed and left, and an event
# counter cannot see a status that has been standing since turn one. Reusing
# Trapper's would have measured the wrong thing quietly.
#
# **THE LEDGER IS STATIC BECAUSE THE EVENT STREAM IS GLOBAL.** "From any source,
# on anyone" means every Sanctity holder sees the same stream, so there is one
# count rather than one per holder. `battle.gd` resets it at every battle start.
#
# **WHAT STOPS APPLY-AND-REMOVE FARMING: A (TURN, BODY, STATUS) DEDUPE.** A
# status arriving and leaving the same body inside one turn books ONE event, not
# two, and a re-application of a status already standing books NONE — only a
# status that was not on that body and now is, or was and now is not, counts.
# So churning one status on one body is worth one event however many times it is
# done, while a Consecration landing on four allies is worth four, which is the
# breadth the engine is supposed to reward. The ledger holds one turn's keys.
#
# **AND A NATURAL EXPIRY IS NOT A REMOVAL.** `tick_statuses` running a clock out
# is time passing, not a hero acting, and a meter that builds from it would
# build for a hero doing nothing. The removal half is the ACTIVE paths only —
# `remove_status` and `purge_debuffs` — and the ruling is in the report.
#
# **FV §3 — THE RATE IS SET AGAINST THE DESIGNER'S TARGET: ROUGHLY HALF THE CAP
# BY THE END OF A NORMAL FIGHT**, Channel's target, on driven untalented rung-1
# fights beside each Cleric spec. FT's placeholder put the meter AT THE CAP in
# most fights, because the ledger counts every status anyone applies to anyone.
# **AND IT IS SET AGAINST HALF A PAYOUT** — duration only — so the day the
# potency half lands this number is owed a re-reading rather than trust. The
# reading, the spread between the specs and what each half can reach are in
# `docs/reports/FV.md` §3.
#
# BATCH IG §2 — RE-SET TO FV §3's OWN TARGET ON THE HONEST COUNT. FV's figure was
# read while display chips were statuses, so the ledger counted a talent's chip
# landing on four heroes at every spawn and a companion's at every call; IE took
# the engine chips off it and IG the other nineteen, and the same population (a
# Hierophant beside the default lineages, untalented, rung 1, a normal fight's
# end) is read again in `docs/reports/IG.md` §2. IG moved it 16 → 13. It is the
# designer's to confirm from play: the readout carries his steps a fight.
const SANCTITY_PER_STEP := 13
const SANCTITY_MAX_STEPS := 5
const SANCTITY_STEP_TURNS := 1
static var sanctity_events := 0
static var _sanctity_seen := {}
static var _sanctity_turn := -1


# THE ONE DOOR into the Sanctity ledger. `body` is who the status moved on and
# `id` is which status moved; the caller has already decided that it MOVED.
static func note_status_event(body, id: String) -> void:
	if body == null or not is_instance_valid(body):
		return
	var turn: int = int(body.battle_turn)
	if turn > _sanctity_turn:
		_sanctity_turn = turn
		_sanctity_seen.clear()
	var key := "%d:%s" % [body.get_instance_id(), id]
	if _sanctity_seen.has(key):
		return
	_sanctity_seen[key] = true
	sanctity_events += 1


# Called by `battle.gd` when a battle begins. The ledger is static, so without
# this the second battle in a process would start on the first one's count.
static func reset_sanctity() -> void:
	sanctity_events = 0
	_sanctity_seen = {}
	_sanctity_turn = -1


# ── THE THREE METERS, AND THE THREE PAYOUTS ─────────────────────────────────
#
# Every `*_steps()` returns the METER and is readable on any hero; every payout
# returns its IDENTITY value unless that spine's switch is on. The split is
# `frenzy_rage_steps()`'s: a sampler can read the meter without the payout, and
# a payout can be turned off without blinding the meter.

func channel_steps() -> int:
	return mini(mana_spent / CHANNEL_MANA_PER_STEP, CHANNEL_MAX_STEPS)


# Channel's payout, read at the ONE general damage multiplier in the game
# (`battle.gd`'s `raw *= 1.0 + attacker.dmg_bonus + ...`). `dmg_type` is taken
# so the *spell* ruling above has somewhere to live; the BUILD half never sees
# it. Returns 0.0 for everybody until a hero is given the spine.
func channel_bonus(dmg_type: String) -> float:
	if not channel_active:
		return 0.0
	if CHANNEL_SPARES_PHYSICAL and dmg_type == "physical":
		return 0.0
	return channel_steps() * CHANNEL_STEP_BONUS


# CALLED AT THE TOP OF THIS UNIT'S TURN, once, by the turn loop. It closes the
# span that has just ended: an EXCHANGE is booked only if BOTH halves landed
# inside it — he dealt, and the fight reached him (health lost, or a blow met) —
# and the accumulators are cleared either way so the next span starts empty.
# **AND turns is a SPAN, so it is closed whether or not an exchange was
# earned** — leaving the counters standing on a quiet span would let a turn he
# only dealt on and a later turn he only took on add up to an exchange between
# them, which is the opposite of what "both, in the same turn" means.
#
# **THE METER STEPS ON EVERY `MOMENTUM_EXCHANGES_PER_STEP`-th EXCHANGE AND IS
# CAPPED IN THE FIELD (FV §2)**, so it still never holds a value past its
# ceiling and still moves at most one step a turn.
#
# Returns true when an EXCHANGE was booked, so a driver can see it and so this
# can be read without a second accessor.
func note_momentum_turn() -> bool:
	var earned := momentum_dealt > 0 and (momentum_taken > 0 or momentum_met > 0)
	momentum_dealt = 0
	momentum_taken = 0
	momentum_met = 0
	if not earned:
		return false
	momentum_exchanges += 1
	if momentum_exchanges % MOMENTUM_EXCHANGES_PER_STEP == 0:
		momentum = mini(momentum + 1, MOMENTUM_MAX_STEPS)
	return true


# BATCH FV §1 — THE TAKEN HALF'S SECOND DOOR. `battle.gd` calls this for every
# blow that REACHES this unit — above the Block roll, so a blocked, parried or
# wholly absorbed blow books it as surely as one that lands. A miss never gets
# here. It books a count and never a size: the field's own comment says why this
# is not a floor written into the health ledger.
func note_blow_met() -> void:
	momentum_met += 1
	# BATCH GO — OPENING READS THE SAME DOOR: "no enemy has struck him" is "no
	# blow has reached him", so a blocked, parried or absorbed blow ends a quiet
	# span and a miss does not. Its own flag, because Momentum clears its
	# accumulators at the turn start and the two must not read each other's zero.
	opening_struck = true


# Momentum's payout, as a MULTIPLIER ON THE DELAY a scheduled turn costs — the
# one quantity `next_time` is written from. It is a multiplier rather than a
# seventh term in `effective_speed()` deliberately: that function is what all
# 23 `next_time` writes divide by, so a term there bends the whole timeline
# continuously and compounds with Chilled, Slowed, Quick Draw and Wrath. This
# scales the delay of the turn being scheduled and nothing else.
#
# **IT IS ONE FUNCTION AND THREE READ SITES, WHICH IS `_bond_convert`'S SHAPE
# AND NOT A SECOND WRITER OF TURN ORDER.** The three are the post-cast schedule,
# the gated-failure schedule (which exists to charge a lost cast the same tempo
# a landed one costs) and the initiative PREVIEW (which would otherwise draw a
# timeline the fight does not honour). A fourth read site is a batch that has to
# come back here.
func momentum_delay_mult() -> float:
	if not momentum_active:
		return 1.0
	return maxf(1.0 - momentum * MOMENTUM_STEP_HASTE, 0.1)


func sanctity_steps() -> int:
	return mini(sanctity_events / SANCTITY_PER_STEP, SANCTITY_MAX_STEPS)


# BATCH JZ §4 — THE THREE CLASS ENGINES SHOW THE STEPS BUILT (JY's ruling 7, the designer's): the count on
# the engine's own chip, `n/cap`, as the Weaver's count and Aper's Rhythm read; the rule text is
# `Classes.engine_desc`'s, resolved as the spawn resolves it, and the live line sits under it. Display
# only — no event, no float, no die — and it rewrites the chip only when the count or its line moved.
var _meter_seen := {}


func _meter_live(pid: String) -> Array:
	match pid:
		"momentum":
			return [mini(momentum, MOMENTUM_MAX_STEPS), MOMENTUM_MAX_STEPS, ""]
		"channel":
			var c := channel_steps()
			return [c, CHANNEL_MAX_STEPS, "Mana spent: %d." % mana_spent if c >= CHANNEL_MAX_STEPS
				else "Mana spent: %d; the next step at %d." % [mana_spent, (c + 1) * CHANNEL_MANA_PER_STEP]]
		"sanctity":
			var n := sanctity_steps()
			return [n, SANCTITY_MAX_STEPS, "Status changes: %d." % sanctity_events if n >= SANCTITY_MAX_STEPS
				else "Status changes: %d; the next step at %d." % [sanctity_events, (n + 1) * SANCTITY_PER_STEP]]
	return []


func refresh_meter_chips() -> void:
	for pid in ["momentum", "channel", "sanctity"]:
		if not engines.has(pid) or engine_chip(pid).is_empty():
			continue
		var live := _meter_live(pid)
		var short := "%d/%d" % [int(live[0]), int(live[1])]
		var line := "Steps built this battle: %d of %d." % [int(live[0]), int(live[1])]
		if String(live[2]) != "":
			line += "\n" + String(live[2])
		if String(_meter_seen.get(pid, "")) == short + "|" + line:
			continue
		_meter_seen[pid] = short + "|" + line
		update_engine_chip(pid, short, "%s\n%s" % [Classes.resolve_values(Classes.engine_desc(pid),
			Classes.value_ctx_from_unit(self)), line])


# Sanctity's payout: EXTRA TURNS on a status this unit applies. Read at
# `battle._apply_status`, off the APPLIER, and never off the victim — which is
# the read `mod_status_turns` (Fleeting) already occupies pointing the other way.
#
# **DURATION ALONE, AND THE REPORT SAYS WHY.** A general POTENCY multiplier does
# not exist and cannot be reached from one line. `STATUS_INFO` holds 156 ids and
# NOT ONE MAGNITUDE: strength arrives as the per-call `power` and `tick`
# arguments, and **93 of those 156 never carry one at any application site at
# all** — their numbers are written in the handler that reads the status. A
# multiplier at the funnel would reach about a third and read as working. `docs/reports/
# FT.md` §3 carries the census and the staged plan; this is the reachable stage.
func sanctity_turn_bonus() -> int:
	if not sanctity_active:
		return 0
	return sanctity_steps() * SANCTITY_STEP_TURNS


# ══ BATCH GO — THE NINE RULE ENGINES: WHAT A UNIT CARRIES FOR THEM ═══════════
#
# **NONE OF THE NINE TAKES `second_resource`** — that field is already three
# currencies (FT), and a hero may hold several engines. **FOUR STORE A NUMBER, AND
# EACH HAS A FIELD OF ITS OWN HERE**: the Reaver's kills, the Bastion's bank, the
# Weaver's cast count and the Skirmisher's quiet-turn count (with its armed flag).
# The Oathkeeper stores a REFERENCE (who is bound); the Arbiter's and the
# Tracker's state is a status on the enemy; the Leech and the Medic store
# nothing. Every one is battle-scoped: a unit is built afresh for every fight, so
# each opens at nothing, which is GH's rule for every meter.
#
# **THE NUMBERS ARE `Classes`'s** (`REAVER_KILL_PCT` and its neighbours), read
# here and in `battle.gd`, so the rule text a player reads is built off the same
# constants the arithmetic uses.
var reaver_kills := 0        # Savage Assault: enemies his own damage felled this battle
var redoubt_bank := 0.0      # Redoubt: damage kept off him, waiting for his basic attack (fractional cuts add up)
var echo_casts := 0          # Echo: casts made this battle; every Nth echoes
var opening_armed := false   # Pounce (a rune): the next attack is the enormous one
var opening_quiet := 0       # Pounce: his turns begun with no blow reaching him since
var opening_struck := false  # Pounce: a blow reached him since his last turn began
var siphon_returned := 0     # Siphon: Mana his damage has returned this battle (display only)
# Covenant: the hero this unit shares damage and healing with, on BOTH ends of the
# bond, and the guard that stops a shared half being shared again (One Soul's shape).
var covenant_with: BattleUnit = null
var _covenant_guard := false
# The two halves are billed battle-side, because a unit cannot see the party
# (the `vow_cb` shape). Each returns what it actually moved.
var covenant_cb := Callable()
var covenant_heal_cb := Callable()
# Every death in the game passes `_die()`, including the ticks that skip
# `battle._on_enemy_death` — so a kill, a mark to move and a bond to pass all
# hang off this one callback.
var died_cb := Callable()
# BATCH HP §1 — AND EVERY RETURN FROM DEATH PASSES `revive()`, whichever card or
# potion called it: `dead` is written in exactly those two functions, so the pair
# is every door a hero's standing changes through, and a condition read as the
# fight runs is re-read at both (`battle._reread_live`).
var revived_cb := Callable()
# BATCH LB — AND EVERY BREAK PASSES `take_hit`'s ONE `broken = true` LINE, which calls this with the body: the heroes' Resolve
# fills by a Break there (`battle._on_unit_broke`), whoever dealt it.
var broke_cb := Callable()


# SAVAGE ASSAULT's payout, read at the ONE general damage multiplier beside
# Channel's. Uncapped by the designer's ruling.
func reaver_bonus() -> float:
	if not has_engine("savage_assault"):
		return 0.0
	return 0.01 * Classes.REAVER_KILL_PCT * reaver_kills


func covenant_partner() -> BattleUnit:
	if covenant_with == null or not is_instance_valid(covenant_with) or covenant_with.dead:
		return null
	return covenant_with


# The live line a rule engine's chip carries under its rule text. Empty for the
# engines whose state is not the holder's to show.
func _rule_engine_live(pid: String) -> Array:
	match pid:
		"savage_assault":
			return ["+%d%%" % (Classes.REAVER_KILL_PCT * reaver_kills),
				"Now +%d%% from %d kill%s." % [Classes.REAVER_KILL_PCT * reaver_kills,
					reaver_kills, "" if reaver_kills == 1 else "s"]]
		"redoubt":
			return ["Bank %d" % int(round(redoubt_bank)),
				"Banked now: %d." % int(round(redoubt_bank))]
		"cast_echo":
			var into := echo_casts % Classes.ECHO_EVERY
			return ["%d/%d" % [into, Classes.ECHO_EVERY],
				"Casts toward the next repeat: %d of %d." % [into, Classes.ECHO_EVERY]]
		"siphon":
			return ["+%d" % siphon_returned,
				"Mana returned this battle: %d." % siphon_returned]
		"covenant_oath":
			var p := covenant_partner()
			return ["bound" if p != null else "unbound",
				("Bound to the %s." % p.unit_name) if p != null else "Bound to nobody."]
	return []


# ══ BATCH HO §0 — WHAT A HERO'S SPAWN CONFIG CARRIES BEFORE ANY PAYLOAD ═══════
#
# **A `stat` PAYLOAD ADDS INTO THE SPAWN'S CONFIG, AND THE ADD STARTS FROM WHAT THE
# CONFIG CARRIES** (`Talents.apply_payload`). Where the config carried no key the
# add started from nothing, so on a field whose declared default is not zero the
# payload REPLACED the default: healing received went to the payload's own figure
# on every hero but the Cleric, and a parry chance replaced the role's baseline
# (`docs/reports/HN.md` §3a). **SO A HERO'S CONFIG CARRIES EVERY NUMERIC DEFAULT
# THAT IS NOT ZERO, BEFORE ANY PAYLOAD** (ruled at HO §0), and `Classes.hero_config`
# is where it is handed over.
#
# **THE LIST IS DERIVED OFF THE DECLARATIONS ABOVE, NEVER TYPED.** A second copy of
# a default would go on setting the old number over the unit's the day one moved
# (DJ §3: fewer copies, not a better number), and a field declared later with a
# default that is not zero is carried by doing nothing.
#
# **THE ONE SENTINEL IS `parry_chance`**: −1 means *the role's baseline*, which is
# not a number a payload can add to, so a hero's config carries the baseline
# itself — `HERO_PARRY_CHANCE`, the one constant the parry roll reads for a hero
# (`battle.PARRY_CHANCE` is this). An enemy keeps the sentinel: nothing stamps a
# payload on one.
const HERO_PARRY_CHANCE := 0.05
static var _hero_spawn_defaults: Dictionary = {}


static func hero_spawn_defaults() -> Dictionary:
	if _hero_spawn_defaults.is_empty():
		var probe := BattleUnit.new()
		for p in probe.get_property_list():
			if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
				continue
			var v: Variant = probe.get(String(p["name"]))
			if (v is int or v is float) and float(v) != 0.0:
				_hero_spawn_defaults[String(p["name"])] = v
		probe.free()
		_hero_spawn_defaults["parry_chance"] = HERO_PARRY_CHANCE
	return _hero_spawn_defaults.duplicate()


func setup(config: Dictionary) -> void:
	for key in config:
		if key != "sheet_dir" and key != "sprite_scale" and key != "sheet_prefix" and key != "sprite_offset_y":
			set(key, config[key])
	_sync_engine_switches()
	# BATCH GO — Pounce (the Skirmisher's rule, an ordinary rune since KB) opens every fight with the attack armed.
	opening_armed = rune_pounce > 0.0
	# Weaknesses: listed damage types hit this unit 25% harder.
	for weak_type in config.get("weak", []):
		resists[weak_type] = float(resists.get(weak_type, 0.0)) - WEAKNESS_EXTRA
	hp = max_hp
	if drawn_facing == "":
		drawn_facing = SHEET_FACING.get(String(config.get("sheet_dir", "")), "right" if is_hero else "left")
	# Default scale sized for the 1:1 full-scene camera. feat/1080p: times `Look.SPRITE_FIT`, so a body keeps its pixel size
	# on screen under the UI's stretch scale.
	_build_sprite(config["sheet_dir"], float(config.get("sprite_scale", 3.2)) * Look.SPRITE_FIT, String(config.get("sheet_prefix", "")),
		float(config.get("sprite_offset_y", 0.0)))
	_build_target_zone()
	# Bars/name/chips live on an off-sprite nameplate: the battle scene calls
	# build_plate() with a root it positions in the party's plate stack.


# ART PREVIEW — `prefix` names the strips' files where the folder's name would not (`OrcArcher_Idle.png` in `orc_archer/`),
# and `offset_y` lifts the frame in its own pixels. A strip's frame count is its width over the unit's `frame_size`.
func _build_sprite(sheet_dir: String, sprite_scale: float, prefix := "", offset_y := 0.0) -> void:
	# Companions use a procedurally drawn sphere until real beast art exists;
	# a single white circle frame backs every animation so the rest of the
	# unit machinery (tint, highlight, hit flash) works unchanged.
	if sheet_dir == "sphere":
		_build_sphere_sprite(sprite_scale)
		return
	var frames := SpriteFrames.new()
	if prefix == "":
		prefix = sheet_dir.get_file().capitalize()
	# Animation name -> [file suffix, fps, loops]
	var anims := {
		"idle": ["Idle", 8, true],
		"walk": ["Walk", 10, true],
		"attack01": ["Attack01", 12, false],
		"attack02": ["Attack02", 12, false],
		"attack03": ["Attack03", 12, false],
		"hurt": ["Hurt", 12, false],
		"death": ["Death", 10, false],
	}
	for anim_name in anims:
		var info: Array = anims[anim_name]
		var path := "%s/%s_%s.png" % [sheet_dir, prefix, info[0]]
		if not FileAccess.file_exists(path):
			continue
		var tex: Texture2D = load(path)
		if tex == null:
			continue
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, info[1])
		frames.set_animation_loop(anim_name, info[2])
		var count := int(tex.get_width() / float(frame_size))
		for i in count:
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.filter_clip = true
			atlas.region = Rect2(i * frame_size, 0, frame_size, frame_size)
			frames.add_frame(anim_name, atlas)
		if anim_name == "idle":
			_idle_texture = frames.get_frame_texture("idle", 0)
	# Partial sheets (test art) borrow the closest available look: missing
	# attack variants replay Attack01; missing Hurt/Death hold the idle frame
	# (the death pause + dark modulate still read as a corpse).
	for attack_variant in ["attack02", "attack03"]:
		if not frames.has_animation(attack_variant) and frames.has_animation("attack01"):
			frames.add_animation(attack_variant)
			frames.set_animation_speed(attack_variant, 12)
			frames.set_animation_loop(attack_variant, false)
			for i in frames.get_frame_count("attack01"):
				frames.add_frame(attack_variant, frames.get_frame_texture("attack01", i))
	for still_anim in ["hurt", "death"]:
		if not frames.has_animation(still_anim) and _idle_texture != null:
			frames.add_animation(still_anim)
			frames.set_animation_speed(still_anim, 10)
			frames.set_animation_loop(still_anim, false)
			frames.add_frame(still_anim, _idle_texture)
	frames.remove_animation("default")
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.offset = Vector2(0.0, offset_y)
	var outline_mat := ShaderMaterial.new()
	outline_mat.shader = OUTLINE_SHADER
	sprite.material = outline_mat
	_base_scale = sprite_scale
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	sprite.flip_h = home_flip()
	add_child(sprite)
	sprite.animation_finished.connect(_on_anim_finished)
	sprite.play("idle")


# Whether this unit's art must be mirrored to face right (`face_right`) or left.
func flip_to_face(face_right: bool) -> bool:
	return face_right != (drawn_facing == "right")


# The flip that faces this unit toward the other side, where it stands at home.
func home_flip() -> bool:
	return flip_to_face(is_hero)


func _build_sphere_sprite(sprite_scale: float) -> void:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for x in 64:
		for y in 64:
			if (x - 32) * (x - 32) + (y - 32) * (y - 32) <= 28 * 28:
				img.set_pixel(x, y, Color.WHITE)
	var tex := ImageTexture.create_from_image(img)
	var frames := SpriteFrames.new()
	for anim_name in ["idle", "attack01", "attack02", "attack03", "hurt", "death"]:
		frames.add_animation(anim_name)
		frames.set_animation_loop(anim_name, anim_name == "idle")
		frames.add_frame(anim_name, tex)
	frames.remove_animation("default")
	_idle_texture = tex
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	var outline_mat := ShaderMaterial.new()
	outline_mat.shader = OUTLINE_SHADER
	sprite.material = outline_mat
	_base_scale = sprite_scale
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	add_child(sprite)
	sprite.animation_finished.connect(_on_anim_finished)
	sprite.play("idle")


# Nameplate dimensions (plain styling until final UI assets arrive).
#
# ══ BATCH IH §6 — NOTHING ON A PLATE IS DRAWN OVER ANYTHING ELSE ON IT (the designer's) ═════
# **A portrait reserves its own column and the text begins where it ends; a value is drawn inside
# its own bar only because the bar holds its whole line, top and bottom; a line that would not fit
# the plate's width is given the width.** Until IH: every value was a font-8 line (12 px) laid in a
# 9–10 px bar — and sized before its font, so it centred on a 22-px box and hung under its bar; the
# portrait was sized before its expand mode and drew at its texture's own size (the Berserker's
# 64-px bust over his name and his Rage line); the name's 16-px line sat in 14; the Focus readout
# (95–113 px) ran past a 98-px bar; and the intent line started under the portrait. MEASURED at IH
# (Open Sans SemiBold): a font-8 line is 12 px, font 9 13, Pirata One 11 16.
const PLATE_W := 172.0
# BATCH LM §3 — THE PLATE's GROUND IN THE FIGHT's LOOK (LJ's hero window's): its fill, its quiet edge, its corner. The acting
# hero's gold and the hovered plate's light edge stand as they were. (Fill 0.08, 0.06, 0.10 at 0.88, edge 0.32, 0.30, 0.38,
# corner 4 until LM.)
const PLATE_FILL := Color(0.07, 0.065, 0.09, 0.92)
const PLATE_EDGE := Color(0.30, 0.28, 0.35)
const PLATE_CORNER := 6
const PLATE_BAR_W := 124.0   # the fill; the track is two wider
const PLATE_BAR_X := 42.0    # bars sit right of the portrait column
const PLATE_BAR_H := 12.0    # a font-8 value's whole line
const PLATE_NAME_H := 16.0   # Pirata One 11's line
const PLATE_FACE := Vector2(34, 34)
const PLATE_FACE_POS := Vector2(4, 18)
const PLATE_VALUE_FONT := 8
# BATCH KM — THE ATTACK LINE, BIGGER AND BOLDER (the designer's, 28 November: *"make the text on the enemy attack on their
# nameplate a bit bolder. and bigger"*): 9 and 13 px until KM, its row font 11's measured line (16 px, `CLAUDE.md`'s THE
# PLATE, MEASURED), and the default font thickened (`_intent_font`).
const PLATE_INTENT_FONT := 11
const PLATE_INTENT_H := 16.0
const PLATE_INTENT_EMBOLDEN := 0.6
# BATCH KN — A LINE TOO LONG FOR ITS ROW AT 11 TAKES ONE SIZE DOWN, 10, AND NO FURTHER, rather than trim (27 of KM's 44 lines a
# spend rides trimmed at 11): the plate's own rule (II §0.5, the designer's — the next size down is the floor, never a font
# nobody can read). One still too long takes its short form, the spend's mark alone, as a value drops its parenthetical, and
# the hover names both.
const PLATE_INTENT_FONT_MIN := 10
const PLATE_CHIP_H := 12.0
const PLATE_PAD := 5.0       # the chip row's inset either side


# BATCH IH §6 — the plate's height as built, and its place in its stack (the battle lays the warband's).
func plate_height() -> float:
	return _plate_panel.size.y if _plate_panel != null and is_instance_valid(_plate_panel) else 0.0


func place_plate(pos: Vector2) -> void:
	if _plate_root != null and is_instance_valid(_plate_root):
		_plate_root.position = pos


# BATCH LA — A BODY AN OVERRUN REPLACED LEAVES THE FIELD: hidden with its sibling plate, never freed, so whatever still names it
# stays valid; the battle takes it out of `enemies`.
func leave_field() -> void:
	visible = false
	if _plate_root != null and is_instance_valid(_plate_root):
		_plate_root.visible = false


# Frees the sibling nameplate along with the unit — companion cleanup:
# a replaced beast must give its plate slot back (queue_free alone leaves
# the plate behind, because it is NOT a child of the unit).
func free_plate() -> void:
	if _plate_root != null and is_instance_valid(_plate_root):
		_plate_root.queue_free()
	_plate_root = null


# Builds this unit's nameplate (portrait, name, HP/resource/Break bars,
# status chips) into `root` — a node the battle scene positions in the
# party's plate stack, NOT a child of the unit (sprites move; plates don't).
func build_plate(root: Node2D) -> void:
	_plate_root = root
	_plate_style = StyleBoxFlat.new()
	_plate_style.bg_color = PLATE_FILL
	_plate_style.border_color = PLATE_EDGE
	_plate_style.set_border_width_all(1)
	_plate_style.set_corner_radius_all(PLATE_CORNER)
	_plate_panel = Panel.new()
	_plate_panel.add_theme_stylebox_override("panel", _plate_style)
	# Hovering a plate highlights its unit on the field (and vice versa is
	# unnecessary — the plate is always in the same stack slot).
	_plate_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_plate_panel.mouse_entered.connect(set_highlight.bind(true))
	_plate_panel.mouse_exited.connect(set_highlight.bind(false))
	# Hovering the plate also answers "what hurts this thing": the unit's
	# resist/vulnerability card (static snapshot — live shreds like
	# Elemental Weakness stay on their status chips).
	_plate_panel.tooltip_text = resist_summary()
	# BATCH HZ §1c — the plate is a second hit area for the same target (`_on_plate_input`).
	_plate_panel.gui_input.connect(_on_plate_input)
	root.add_child(_plate_panel)

	# EVERY CONTROL ON THE PLATE IS PARENTED BEFORE IT IS SIZED (`_put`): a Control's theme overrides
	# reach its minimum size only once it is in the tree, so a size set before then is clamped to the
	# default 16-px font's 22-px line and kept — every value under its bar until IH §6.
	var name_label := Label.new()
	name_label.add_theme_font_override("font", NAME_FONT)
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color(0.92, 0.88, 0.78))
	name_label.text = unit_name
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(_plate_panel, name_label, Vector2(5, 1), Vector2(PLATE_W - 10, PLATE_NAME_H))

	# THE PORTRAIT's COLUMN — expand mode BEFORE the size, so the texture scales into the column
	# whatever its own size (a 64-px bust, a 236-px frame's crop) and never draws past it.
	var face := TextureRect.new()
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.texture = portrait()
	face.position = PLATE_FACE_POS
	face.custom_minimum_size = PLATE_FACE
	face.size = PLATE_FACE
	face.flip_h = home_flip()
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.set_meta("plate_portrait", true)
	_plate_panel.add_child(face)

	var y := PLATE_FACE_POS.y
	var track := Vector2(PLATE_BAR_W + 2, PLATE_BAR_H)
	var fill_h := PLATE_BAR_H - 2
	_plate_panel.add_child(_make_bar_bg(Vector2(PLATE_BAR_X, y), track))
	_hp_fill = _make_fill(Vector2(PLATE_BAR_X + 1, y + 1), Vector2(PLATE_BAR_W, fill_h),
		Color(0.30, 0.78, 0.32))
	_plate_panel.add_child(_hp_fill)
	_hp_text = _make_bar_text(Vector2(PLATE_BAR_X, y), track, PLATE_VALUE_FONT)
	y += PLATE_BAR_H + 1
	if resource_name != "":
		_plate_panel.add_child(_make_bar_bg(Vector2(PLATE_BAR_X, y), track))
		var res_color := Color(0.85, 0.30, 0.25) if resource_name == "Rage" else \
			(Color(0.55, 0.85, 0.40) if resource_name == "Focus" else Color(0.30, 0.50, 0.90))
		_res_fill = _make_fill(Vector2(PLATE_BAR_X + 1, y + 1), Vector2(PLATE_BAR_W, fill_h), res_color)
		_plate_panel.add_child(_res_fill)
		_res_text = _make_bar_text(Vector2(PLATE_BAR_X, y), track, PLATE_VALUE_FONT)
		y += PLATE_BAR_H + 1
	if second_resource_name != "":
		_plate_panel.add_child(_make_bar_bg(Vector2(PLATE_BAR_X, y), track))
		var res2_color := Color(0.95, 0.80, 0.30) if second_resource_name == "Mercy" \
			else (Color(0.55, 0.85, 0.40) if second_resource_name == "Focus" \
			else Color(0.75, 0.40, 0.95))
		_res2_fill = _make_fill(Vector2(PLATE_BAR_X + 1, y + 1), Vector2(PLATE_BAR_W, fill_h), res2_color)
		_plate_panel.add_child(_res2_fill)
		_res2_text = _make_bar_text(Vector2(PLATE_BAR_X, y), track, PLATE_VALUE_FONT)
		y += PLATE_BAR_H + 1
	_plate_panel.add_child(_make_bar_bg(Vector2(PLATE_BAR_X, y), track))
	_pressure_fill = _make_fill(Vector2(PLATE_BAR_X + 1, y + 1), Vector2(PLATE_BAR_W, fill_h),
		Color(0.80, 0.35, 1.0))
	_plate_panel.add_child(_pressure_fill)
	_pressure_text = _make_bar_text(Vector2(PLATE_BAR_X, y), track, PLATE_VALUE_FONT)
	y += PLATE_BAR_H + 1

	# BATCH BL §1 — THE INTENT LINE, below the bars and above the chips. ENEMIES ONLY: a hero's next
	# action is the player's own choice, so the row would always be blank on one. BATCH IH §6 — it
	# starts where the bars do, right of the portrait's column, and takes their width.
	if not is_hero:
		_intent_label = Label.new()
		_intent_label.add_theme_font_override("font", _intent_font())
		_intent_label.add_theme_font_size_override("font_size", PLATE_INTENT_FONT)
		_intent_label.add_theme_constant_override("outline_size", 2)
		_intent_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		_intent_label.clip_text = true
		_intent_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_intent_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_intent_label.visible = false
		_put(_plate_panel, _intent_label, Vector2(PLATE_BAR_X, y), Vector2(PLATE_BAR_W + 2, PLATE_INTENT_H))
		y += PLATE_INTENT_H + 1

	# Chips run full width under the portrait's column and the bars.
	var chips_y := maxf(y, PLATE_FACE_POS.y + PLATE_FACE.y) + 1.0
	_chips_root = Node2D.new()
	_chips_root.position = Vector2(PLATE_PAD, chips_y)
	_plate_panel.add_child(_chips_root)
	_plate_panel.size = Vector2(PLATE_W, chips_y + PLATE_CHIP_H + 3.0)


# BATCH BL §1 — the intent line's ONE writer. Blank text hides the row outright
# rather than leaving an empty strip, so a Held or dead enemy (which declares
# nothing) reads as declaring nothing.
#
# BATCH HZ §1a — AND THE HOVER HANGS ON IT: `detail` is the declared action's
# effect, built by the battle off the ability's data (`battle._intent_hover_text`),
# never its target. The line takes the mouse only while it has something to say,
# and it PASSES a click on to the plate, so a click on it during targeting is a
# click on the plate (`_on_plate_input`).
func set_intent_plate(text: String, color: Color, detail := "", short := "") -> void:
	if _intent_label == null or not is_instance_valid(_intent_label):
		return
	_intent_label.text = text
	var kn_size := _intent_fit(text)
	if kn_size < 0 and short != "" and _intent_fit(short) >= 0:
		_intent_label.text = short
		kn_size = _intent_fit(short)
	_intent_label.add_theme_font_size_override("font_size", kn_size if kn_size >= 0 else PLATE_INTENT_FONT_MIN)
	_intent_label.add_theme_color_override("font_color", color)
	_intent_label.visible = text != ""
	_intent_label.tooltip_text = detail if text != "" else ""
	_intent_label.mouse_filter = Control.MOUSE_FILTER_PASS \
		if text != "" and detail != "" else Control.MOUSE_FILTER_IGNORE


# BATCH HZ §1c — THE NAMEPLATE IS A SECOND HIT AREA FOR THE SAME TARGET, and it is
# the other half of HW's finding: HW fitted the click zones around the sprites, and
# the plate is where a player's eye already is. A left click pressed and released on
# the plate WHILE THIS UNIT IS A TARGET — its zone is up, and `set_targetable` is the
# one switch for that — is the same click as one on the body: it emits `clicked`, and
# the battle's picker takes it. It is not a targeting mode and it changes nothing
# about what is targetable. **OUTSIDE TARGETING THE PLATE DOES EXACTLY WHAT IT DID
# BEFORE — NOTHING**: the Panel stops the click as it always has, and its hover,
# highlight and tooltip are untouched.
var _plate_press := false


func _on_plate_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	var targeting: bool = _target_btn != null and is_instance_valid(_target_btn) \
		and _target_btn.visible
	if ev.pressed:
		_plate_press = targeting
		if targeting:
			_plate_panel.accept_event()
		return
	var fire := _plate_press and targeting
	_plate_press = false
	if fire:
		_plate_panel.accept_event()
		clicked.emit()


# Border states: gold = this unit's turn; light = hovered/targeted.
func set_plate_active(on: bool) -> void:
	_plate_active = on
	_update_plate_border()
	# BATCH KN — a turn that opens or closes moves which turns a Brand or a Silence still binds, so their chips say it again
	var kn_was := _turn_ticked
	_turn_ticked = false
	if kn_was and statuses.any(func(s): return BEARER_TURN_STATUSES.has(String(s.get("id", "")))):
		_refresh_chips()


func _set_plate_hover(on: bool) -> void:
	_plate_hover = on
	_update_plate_border()


func _update_plate_border() -> void:
	if _plate_style == null:
		return
	if _plate_active:
		_plate_style.border_color = Color(0.95, 0.80, 0.30)
		_plate_style.set_border_width_all(2)
		_plate_style.bg_color = Color(0.13, 0.10, 0.14, 0.92)
	elif _plate_hover:
		_plate_style.border_color = Color(0.80, 0.82, 0.90)
		_plate_style.set_border_width_all(2)
		_plate_style.bg_color = PLATE_FILL
	else:
		_plate_style.border_color = PLATE_EDGE
		_plate_style.set_border_width_all(1)
		_plate_style.bg_color = PLATE_FILL


# Text label sized exactly to its bar so centering is pixel-true. BATCH IH §6 — PARENTED, THEN SIZED
# (`_put`, below): sized first it took the default font's 22-px line and hung below its bar.
func _make_bar_text(pos: Vector2, bar_size: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(1, 1, 1))
	label.add_theme_constant_override("outline_size", 2)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(_plate_panel, label, pos, bar_size)
	return label


# Invisible click zone over the sprite, shown only while picking a target.
# The hover card: what this unit shrugs off and what cuts deep. Reads the
# final resists dict (weaknesses already folded in as negative values).
func resist_summary() -> String:
	var hard := PackedStringArray()
	var soft := PackedStringArray()
	for dtype in resists:
		var v := float(resists[dtype])
		if v > 0.005:
			hard.append("%s %d%%" % [String(dtype).capitalize(), int(round(v * 100.0))])
		elif v < -0.005:
			soft.append("%s +%d%%" % [String(dtype).capitalize(), int(round(-v * 100.0))])
	if hard.is_empty() and soft.is_empty():
		return "%s\nNo resistances." % (unit_name + tier_tag())
	var text := unit_name + tier_tag()
	if not hard.is_empty():
		text += "\nResists: %s" % ", ".join(hard)
	if not soft.is_empty():
		text += "\nVulnerable: %s damage taken" % ", ".join(soft)
	return text


# BATCH KM — AN ENEMY's TIER, IN PARENTHESES AFTER ITS NAME on its hover card (the designer's, 28 November): tiers 1 to 3 are
# the kind's power (KJ's tier rule); an elite and a boss say so, the documents' own words. A hero, and a companion, has none.
func tier_tag() -> String:
	if is_hero or enemy_kind == "":
		return ""
	var km_roles: Array = Enemies.roles(enemy_kind)
	if km_roles.has("boss"):
		return " (Boss)"
	if km_roles.has("elite"):
		return " (Elite)"
	return " (Tier %d)" % Enemies.power(enemy_kind)


# BATCH KM — the attack line's font: the default one, thickened by `PLATE_INTENT_EMBOLDEN`, made once for every plate.
static var _intent_font_cache: FontVariation = null


# BATCH KN — the largest size from PLATE_INTENT_FONT down to PLATE_INTENT_FONT_MIN at which the line holds its row, read as the
# label's own font draws it; -1 where none does.
func _intent_fit(t: String) -> int:
	var f := _intent_font()
	for sz in range(PLATE_INTENT_FONT, PLATE_INTENT_FONT_MIN - 1, -1):
		if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x <= _intent_label.size.x:
			return sz
	return -1


static func _intent_font() -> FontVariation:
	if _intent_font_cache == null:
		_intent_font_cache = FontVariation.new()
		_intent_font_cache.base_font = ThemeDB.fallback_font
		_intent_font_cache.variation_embolden = PLATE_INTENT_EMBOLDEN
	return _intent_font_cache


func _build_target_zone() -> void:
	_target_btn = Button.new()
	_target_btn.position = Vector2(-70, -110)
	_target_btn.size = Vector2(140, 220)
	_target_btn.focus_mode = Control.FOCUS_NONE
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		_target_btn.add_theme_stylebox_override(state, empty)
	_target_btn.pressed.connect(func(): clicked.emit())
	_target_btn.mouse_entered.connect(_on_target_hover.bind(true))
	_target_btn.mouse_exited.connect(_on_target_hover.bind(false))
	# While picking a target, hovering a body shows its resist card too.
	_target_btn.tooltip_text = resist_summary()
	_target_btn.visible = false
	add_child(_target_btn)

	_target_marker = Label.new()
	_target_marker.text = "▼"
	_target_marker.add_theme_font_size_override("font_size", 22)
	_target_marker.add_theme_color_override("font_color", Color(1.0, 0.75, 0.25))
	_target_marker.add_theme_constant_override("outline_size", 4)
	_target_marker.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_target_marker.position = Vector2(-10, -102)
	_target_marker.visible = false
	add_child(_target_marker)


# BATCH HW §1d — THE BODY A CLICK ZONE IS FITTED TO: the idle frame's opaque pixels as
# they stand on screen, relative to this unit's origin and flipped as the sprite is.
# The zone above is a fixed 140x220 box, far wider and taller than any body on the field
# (66-105 px wide, 52-82 tall at idle), which is why neighbours' boxes overlapped. The
# zone as built is the answer where there is no frame to read.
func idle_body_rect() -> Rect2:
	var fallback := Rect2(_target_btn.position, _target_btn.size)
	if sprite == null or sprite.sprite_frames == null \
			or not sprite.sprite_frames.has_animation("idle"):
		return fallback
	var tex: Texture2D = sprite.sprite_frames.get_frame_texture("idle", 0)
	var img: Image = tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return fallback
	var used: Rect2i = img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return fallback
	var frame := Vector2(img.get_width(), img.get_height())
	var sc: Vector2 = sprite.scale
	var pos := (Vector2(used.position) - frame / 2.0 + sprite.offset) * sc
	if sprite.flip_h:
		pos.x = -(pos.x + used.size.x * sc.x)
	return Rect2(pos, Vector2(used.size) * sc)


# BATCH HW §1d — the click zone set by the battle, which alone sees the neighbours
# (`battle._fit_enemy_target_zones`). `r` is relative to this unit's origin.
func set_target_zone(r: Rect2) -> void:
	_target_btn.position = r.position
	_target_btn.size = r.size


func set_tint(tint: Color) -> void:
	_base_tint = tint
	sprite.self_modulate = tint


# Battlefield highlight driven by hovering the initiative bar, a nameplate,
# or Tab-targeting: grow the sprite, draw a white outline, light the plate.
func set_highlight(on: bool) -> void:
	var factor := 1.3 if on else 1.0
	sprite.scale = Vector2(_base_scale * factor, _base_scale * factor)
	sprite.material.set_shader_parameter("outline_on", on)
	_target_marker.visible = on or _target_btn.visible
	_set_plate_hover(on)


# Hovering a targetable unit lightens the sprite and lights its nameplate.
func _on_target_hover(on: bool) -> void:
	sprite.self_modulate = _base_tint.lightened(0.45) if on else _base_tint
	_set_plate_hover(on)


func set_targetable(on: bool) -> void:
	_target_btn.visible = on
	_target_marker.visible = on
	if not on:
		sprite.self_modulate = _base_tint
		_set_plate_hover(false)


# BATCH IK §2 — A BODY THE OPEN PICK CANNOT NAME SAYS WHY ON ITS HOVER. It covers the click zone
# with a Control that carries the reason as its tooltip and takes no press, so hovering shows the
# refusal and clicking does nothing; it draws no marker, and it is not the target button, so the
# keyboard's pool, the plate's click and `clicked` never see it. "" takes it down.
var _refusal_zone: Control = null


func set_target_refusal(reason: String) -> void:
	if reason == "":
		if _refusal_zone != null:
			_refusal_zone.visible = false
			_refusal_zone.tooltip_text = ""
		return
	if _refusal_zone == null:
		_refusal_zone = Control.new()
		_refusal_zone.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(_refusal_zone)
	_refusal_zone.position = _target_btn.position
	_refusal_zone.size = _target_btn.size
	_refusal_zone.tooltip_text = reason
	_refusal_zone.visible = true


func target_refusal() -> String:
	return _refusal_zone.tooltip_text if _refusal_zone != null and _refusal_zone.visible else ""


# BATCH IH §6 — PARENT, THEN PLACE. A Control's theme overrides reach its minimum size only once it is
# in the tree; a size set before that is clamped to the default font's and never shrinks back. Every
# label on a plate goes through here.
static func _put(parent: Node, c: Control, pos: Vector2, sz: Vector2) -> void:
	parent.add_child(c)
	c.position = pos
	c.size = sz


func _make_bar_bg(pos: Vector2, bar_size: Vector2) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = bar_size
	r.color = Color(0.08, 0.06, 0.1, 0.9)
	return r


func _make_fill(pos: Vector2, bar_size: Vector2, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = bar_size
	r.color = color
	return r


# BATCH IH §6 — A VALUE STAYS INSIDE ITS BAR WHATEVER IT SAYS: at the plate's font while its line fits
# the bar's width, a size down (font 7, an 11-px line, still inside the 12-px bar) when it does not —
# the uncapped meters' readouts (Resonance, Focus) grow without a ceiling.
# BATCH II §0.5 — AND THE FONT HAS A FLOOR, BECAUSE THE METERS HAVE NONE (the designer's): font 7 is the
# last size. A value still wider than its bar at the floor DROPS ITS PARENTHETICAL — the count stands,
# at the plate's own font, and the label's hover carries the whole line — rather than shrinking into a
# size nobody can read. The hover stops the mouse only while it carries something, and a click on it
# is the plate's (`_on_plate_input`, the chips' route).
const PLATE_VALUE_FLOOR := 7


func _fit_bar_text(label: Label) -> void:
	if label == null:
		return
	var font: Font = label.get_theme_font("font")
	var full := label.text
	var fs := PLATE_VALUE_FONT
	if font.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > PLATE_BAR_W:
		fs = PLATE_VALUE_FLOOR
	var shown := full
	if font.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > PLATE_BAR_W and full.contains(" ("):
		shown = full.substr(0, full.find(" ("))
		fs = PLATE_VALUE_FONT if font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1,
			PLATE_VALUE_FONT).x <= PLATE_BAR_W else PLATE_VALUE_FLOOR
	label.text = shown
	label.add_theme_font_size_override("font_size", fs)
	if shown != full:
		label.tooltip_text = full
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		if not label.gui_input.is_connected(_on_plate_input):
			label.gui_input.connect(_on_plate_input)
	else:
		label.tooltip_text = ""
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE


func refresh_bars() -> void:
	_hp_fill.size.x = PLATE_BAR_W * clampf(hp / float(max_hp), 0.0, 1.0)
	_hp_text.text = "%d/%d" % [hp, max_hp]
	_fit_bar_text(_hp_text)
	if _res_fill != null:
		_res_fill.size.x = PLATE_BAR_W * clampf(resource / float(max_resource), 0.0, 1.0)
		_res_text.text = "%s %d/%d" % [resource_name, resource, max_resource]
		_fit_bar_text(_res_text)
	if _res2_fill != null:
		# Resonance has NO MAXIMUM (Batch AT), so the bar cannot read against
		# one: it fills toward RESONANCE_BAR_REF and pins there. The number
		# beside it is the honest readout — the raw stack count and what the
		# compounding curve is currently paying, both ways.
		# Focus has no ceiling either (Batch AZ) unless Spray of Arrows imposes
		# one, and `second_max` carries -1 to say so. Same treatment as
		# Resonance: fill toward a REFERENCE depth and pin there, and let the
		# number beside the bar be the honest readout — how much chance the
		# first half has bought, and what the converted half is paying.
		var uncapped := second_max < 0
		var res2_ref := RESONANCE_BAR_REF if second_resource_name == "Resonance" \
			else (FOCUS_BAR_REF if uncapped else float(second_max))
		_res2_fill.size.x = PLATE_BAR_W * clampf(second_resource / res2_ref, 0.0, 1.0)
		if second_resource_name == "Resonance":
			_res2_text.text = "%d (+%d%% dmg / +%d%% taken)" % [second_resource,
				int(round(resonance_dmg_bonus() * 100.0)),
				int(round(resonance_taken_bonus() * 100.0))]
		elif second_resource_name == "Focus" and uncapped:
			_res2_text.text = "Focus %d (+%d%% crit / x%s)" % [second_resource,
				int(round(focus_crit_chance() * 100.0)),
				String.num(lethal_crit_mult(), 2)]
		else:
			_res2_text.text = "%s %d/%d" % [second_resource_name, second_resource, second_max]
		_fit_bar_text(_res2_text)
	if has_engine("bloodrage"):
		for s in engine_chips:
			if s.id == engine_chip_id("bloodrage"):
				var step := 2.0 + bloodrage_step_bonus + rune_bloodrage_step_bonus
				var live := frenzy_bonus() * 100.0
				var floor_pct := frenzy_floor * 100.0
				# Scar Tissue rewrites how much of the peak the floor keeps
				# (2 = Unstoppable was taken as well — it keeps all of it).
				var keep_pct: int = [50, 85, 100][clampi(scar_tissue_ranks, 0, 2)]
				s.short = "+%d%% (floor %d%%)" % [int(round(live)),
					int(round(floor_pct))]
				# BATCH CZ §1 — THE CHIP NAMES BOTH TERMS, because a passive
				# with a hidden half is a passive the player cannot play
				# toward. The Rage line reports what he has ALREADY BANKED,
				# in the band's own units, so "spend Rage to feed the band"
				# is legible from the bar rather than from the patch notes.
				s.desc = "Blood Frenzy: +%.1f%% damage per 5%% HP missing,\nand +%.1f%% per %d Rage spent (%d spent = +%.1f%%).\nCurrently +%.1f%%, capped at +%.1f%%. The floor —\n%d%% of the highest bonus reached this battle —\nis +%.1f%% and never falls." % [
					step, step, FRENZY_RAGE_PER_STEP, rage_spent,
					frenzy_rage_steps() * step,
					live, FRENZY_MAX_STEPS * step, keep_pct, floor_pct]
				_refresh_chips()
				break
	# Heavy Plating chip shows the LIVE total Block chance — the whole value
	# of the pity ramp is the player watching it climb toward the next Block.
	if has_engine("heavy_plating"):
		for s in engine_chips:
			if s.id == engine_chip_id("heavy_plating"):
				# Shieldwall's stance rides the same slice of the roll, so the
				# live total has to carry it or the readout lies while it holds.
				var wall := 0.0
				if has_status("shieldwall"):
					wall = 0.01 * maxi(status_power("shieldwall"), 0)
				var wall_line := ""
				if wall > 0.0:
					wall_line = "\n%s's stance adds +%d%% while it holds." % [
						String(get_status("shieldwall").get("label", "")), int(round(wall * 100.0))]
				var total := (block_chance + 0.15 + plating_bonus + wall) * 100.0
				s.short = "Block %d%%" % int(round(total))
				s.desc = "Heavy Plating: +15%% Block chance on top of the\n%d%% base. Every unblocked attack adds +8%% for the\nrest of the battle (now +%d%%, cap +40%%); Blocking\nresets the bonus.%s\nTotal Block chance: %d%%." % [
					int(round(block_chance * 100.0)),
					int(round(plating_bonus * 100.0)), wall_line,
					int(round(total))]
				_refresh_chips()
				break
	# BATCH HB §4 — THE SHARPSHOOTER'S CHIP CARRIES HIS PITY METER, for Heavy
	# Plating's reason one arm up: the whole value of a pity ramp is the player
	# watching it climb toward the next critical. The rule is `Classes.engine_desc`'s
	# and is not restated; the live line sits under it (GO's rule-engine shape).
	if has_engine("lethal_aim"):
		for s in engine_chips:
			if s.id == engine_chip_id("lethal_aim"):
				var pity_pct := int(round(crit_pity * 100.0))
				s.short = "Aim +%d%%" % pity_pct
				s.desc = "%s\nNow +%d%% critical chance from the attacks that\nlanded without a critical since the last one." % [
					Classes.engine_desc("lethal_aim"), pity_pct]
				_refresh_chips()
				break
	# Seasoned Fighter chip shows which guard is live; the tooltip carries
	# both stances' numbers so the swap is an informed choice.
	if has_engine("seasoned"):
		for s in engine_chips:
			if s.id == engine_chip_id("seasoned"):
				var aggressive := stance == "aggressive"
				var off_pct := int(round((SEASONED_AGG_DEALT + seasoned_off_bonus
					+ rune_seasoned_off_bonus) * 100))
				var def_pct := int(round((0.15 + seasoned_def_bonus
					+ rune_seasoned_def_bonus) * 100))
				s.short = "AGG" if aggressive else "DEF"
				s.desc = "Seasoned Fighter — current stance: %s.\nAGGRESSIVE: +%d%% damage dealt, +10%% damage taken.\nDEFENSIVE: %d%% less damage taken, -10%% damage dealt.\nGuard Change swaps (battles open Aggressive)." % [
					"AGGRESSIVE" if aggressive else "DEFENSIVE", off_pct, def_pct]
				_refresh_chips()
				break
	# BATCH CL §7 — THE ARCANIST'S CHIP CARRIES ITS OWN NUMBERS NOW, and the
	# algebra is gone from the authored block. It used to state the triangular
	# curve as `N(N+1)/2` on the hero sheet and then work two examples to make it
	# legible, which is the exhibit the no-arithmetic rule was written from. The
	# stack count is known every time this runs, so the live values replace the
	# formula outright. The three arms above are the pattern — the Arcanist was
	# the one Ramp passive that never got one, and its nameplate (`_res2_text`,
	# thirty lines up) has been printing these same two figures from these same
	# two functions all along.
	if has_engine("resonance"):
		for s in engine_chips:
			if s.id == engine_chip_id("resonance"):
				var dmg_pct := resonance_dmg_bonus() * 100.0
				var taken_pct := resonance_taken_bonus() * 100.0
				# Read off battle.gd's strike-loop crit expression rather than
				# restated: the Rune of the Wide Current deepens the per-stack
				# step through arcane_mastery_ranks, and this has to move with it.
				var crit_pct := (1.0 + arcane_mastery_ranks) * second_resource
				s.short = "+%d%%/+%d%%" % [int(round(dmg_pct)),
					int(round(taken_pct))]
				s.desc = "Runaway Resonance: %d stack%s held.\nDamaging casts build them (2 on a crit), up\nto %d; only Arcane Bolt, Stabilize and\nThreshold ever lower them.\nThe bonuses COMPOUND — now +%d%% damage and\n+%d%% damage taken — and each stack adds\n+%d%% critical chance on top." % [
					second_resource, "" if second_resource == 1 else "s", second_max,
					int(round(dmg_pct)), int(round(taken_pct)),
					int(round(crit_pct))]
				_refresh_chips()
				break
	# BATCH GO — A RULE ENGINE'S CHIP CARRIES ITS OWN STATE, the four arms above
	# being the pattern. The rule text is `Classes.engine_desc`'s, never restated
	# here, and the live line sits under it.
	for re_pid in engines:
		if not Classes.is_rule_engine(String(re_pid)):
			continue
		var re_live: Array = _rule_engine_live(String(re_pid))
		if re_live.is_empty():
			continue
		for s in engine_chips:
			if s.id == engine_chip_id(String(re_pid)):
				s.short = String(re_live[0])
				s.desc = "%s\n%s" % [Classes.engine_desc(String(re_pid)), String(re_live[1])]
				_refresh_chips()
				break
	# BATCH JZ §4 — and the three class engines' step count, display only.
	refresh_meter_chips()
	var pressure_ratio := clampf(pressure / float(stability), 0.0, 1.0)
	_pressure_fill.size.x = PLATE_BAR_W * pressure_ratio
	_pressure_text.text = "Break %d/%d" % [pressure, stability]
	_fit_bar_text(_pressure_text)
	# Shifts toward hot pink as the unit gets close to Breaking.
	_pressure_fill.color = Color(0.80, 0.35, 1.0).lerp(Color(1.0, 0.25, 0.55), pressure_ratio)


# ---------- status effects ----------

# ══ BATCH HS §2 — A CONJUNCTION IS ONE ENTRY THAT CARRIES ITS INGREDIENTS ══════
#
# **TWO AFFLICTIONS MEETING ON ONE BODY MAKE A THIRD** (the rule, the designer's).
# The table of what meets what is `battle.CONJUNCTIONS`, and the battle composes at
# its status door (`_apply_status` → `compose` below). What this file owns is the
# SHAPE, and it is one rule applied five ways:
#
# · **ONE ENTRY, ONE CHIP.** A composition is a single entry in `statuses` whose
#   `parts` are the two entries that met — each WHOLE, its own turns, power, tick,
#   stacks and `src_name` — so the bar draws one chip where it drew two.
# · **COMPONENTS ARE PRESENCE.** `has_status`, `get_status`, `status_power`,
#   `status_stacks`, `update_status`, `remove_status` and `set_chilled_stacks` find
#   an id INSIDE a composition as well as standing alone (`_find_status`), so every
#   reader that asks whether a body carries Burn sees the Burn inside a Rupture —
#   and `get_status` hands back the component's own live entry, so a reader that
#   writes its turns writes the component's.
# · **EACH COMPONENT KEEPS ITS OWN RULE AND ITS OWN CLOCK.** A re-application finds
#   the component and runs that status's own branch below on it: Burn ADDS its
#   turns, Chilled adds a stack and RESETS its clock. The composition's clock is
#   DERIVED — the SHORTER of its components', a permanent one counting as endless
#   (`composition_turns`) — so it is always "the shorter of the two" (HS §2e) and
#   never a number a write can carry past what its ingredients would have lasted.
# · **IT ENDS WHEN ITS SHORTER INGREDIENT DOES, AND THE LONGER ONE STANDS ALONE.**
#   A clock running out, or a consumer taking a component (`remove_status("burn")`
#   — Detonation, Firedraw, Wildfire), dissolves it: what is left goes back on the
#   bar as it was, its own turns and stacks. Composing is ADDITIVE: a body never
#   carries less affliction for having composed. A CLEANSE takes it WHOLE — it is
#   one status (`dispel_one_debuff`, `purge_debuffs_taken`) — all but an enemy
#   mender's rite, which reads `chilled` and so thaws the chill INSIDE one a stack at
#   a time, as it thaws a bare chill (HT §1.4, ruled: HS §2d applied, not a carve-out).
# · **TIER IS WEIGHT.** A composition's tier is the number of ingredients in it
#   (`tier_of`), and every reader that counts DISTINCT afflictions counts the
#   ingredients (`base_statuses`), so a Rupture is two to the Trapper exactly as an
#   unmerged Burn and Chilled were — and the composition itself counts for nothing.
#
# **NOTHING RUNS TWICE.** A composition is about what a reader SEES; the Burn tick
# fires once, as the composition's (`battle`'s DoT pass), never beside it.
func _find_status(id: String) -> Dictionary:
	for s in statuses:
		if s.id == id:
			return s
	for s in statuses:
		if s.has("parts"):
			var hit := _find_in_parts(s, id)
			if not hit.is_empty():
				return hit
	return {}


static func _find_in_parts(comp: Dictionary, id: String) -> Dictionary:
	for p in comp["parts"]:
		if p.id == id:
			return p
		if p.has("parts"):
			var hit := _find_in_parts(p, id)
			if not hit.is_empty():
				return hit
	return {}


# The standing composition (a top-level entry) that carries `id` as an ingredient,
# or {} when `id` stands alone or not at all.
func composition_of(id: String) -> Dictionary:
	for s in statuses:
		if s.has("parts") and not _find_in_parts(s, id).is_empty():
			return s
	return {}


# The base entries an entry is made of: itself, or every ingredient of a
# composition, depth first. A composition never appears in the list.
static func bases_of(entry: Dictionary) -> Array:
	if not entry.has("parts"):
		return [entry]
	var out: Array = []
	for p in entry["parts"]:
		out.append_array(bases_of(p))
	return out


# Every base status standing on this body — a composition read as its
# ingredients. THE VIEW A BREADTH READER COUNTS (HS §2c).
func base_statuses() -> Array:
	var out: Array = []
	for s in statuses:
		out.append_array(bases_of(s))
	return out


# A list of entries (as a cleanse hands them back) read as its base entries.
static func flatten_statuses(entries: Array) -> Array:
	var out: Array = []
	for e in entries:
		out.append_array(bases_of(e))
	return out


# How many ingredients a status is made of: 1 for a status standing alone, 2 for
# a composition of two, 3 for one of a composition and a third.
static func tier_of(entry: Dictionary) -> int:
	return bases_of(entry).size()


# BATCH HT §1.6 — ON SCREEN A CONJUNCTION'S TIER IS ITS DEGREE (ruled by the designer):
# *Rupture is a second-degree affliction.* The player already reads *tier* twice — the
# talent tree's (Tier Costs, Tier Gates) and the zones' (Zones & Tiers) — and a third
# meaning is one too many; and *degree* is better than a neutral word, because burns
# have degrees. **`tier_of` and every identifier keep their names** (HL §2's split:
# the words a player reads move, the code does not). This is the ordinal the text says
# a tier in — the chip's *(second degree)*, the log's *second degree*.
static func tier_ordinal(tier: int) -> String:
	var words := ["first", "second", "third"]
	return String(words[tier - 1]) if tier >= 1 and tier <= words.size() else "%dth" % tier


# The composition's clock: the SHORTER of its ingredients', a negative count
# (permanence) reading as endless; -1 only when every ingredient is permanent.
static func composition_turns(entry: Dictionary) -> int:
	if not entry.has("parts"):
		return int(entry.get("turns", 0))
	var best := -1
	for p in entry["parts"]:
		var t := composition_turns(p)
		if t < 0:
			continue
		best = t if best < 0 else mini(best, t)
	return best


# Builds a composition out of two entries standing alone on this body, in the slot
# the first of them held. Returns the new entry, or {} when either is not standing
# alone. The battle calls it from its status door, which owns the table and the
# words (`battle._conjoin`); nothing here books a Sanctity event, because the
# ingredient that arrived already booked its own landing and nothing else moved.
func compose(comp_id: String, id_a: String, id_b: String, label: String,
		short: String, color: Color, rider := "") -> Dictionary:
	var ea: Dictionary = {}
	var eb: Dictionary = {}
	for s in statuses:
		if s.id == id_a:
			ea = s
		elif s.id == id_b:
			eb = s
	if ea.is_empty() or eb.is_empty():
		return {}
	var at := mini(statuses.find(ea), statuses.find(eb))
	var entry := {"id": comp_id, "label": label, "short": short, "color": color,
		"parts": [ea, eb], "rider": rider, "power": 0, "stacks": 1, "tick": 0,
		"turns": 0, "full_turns": 0, "desc": ""}
	statuses.erase(ea)
	statuses.erase(eb)
	statuses.insert(at, entry)
	_resync_composition(entry)
	float_text(label, color)
	_refresh_chips()
	return entry


# The composition's derived fields, re-read off its ingredients: the clock and the
# chip's words. Called by `_refresh_chips`, which every status write ends in, so the
# chip can never show a clock its ingredients have moved past.
# BATCH LV — WHAT A STATUS IS DOING, IN ITS OWN CHIP's WORDS, ONE LINE: the chip's own text with its line breaks and its leading
# name taken off, so a composition's chip says each ingredient's effect as that ingredient's own chip would. A Burn's own
# words name its tick as it lands on this body (its fire resistance, or its weakness; a Pitchfire's is not resisted) — the one
# writer for the chip standing alone too (`_refresh_chips`).
func ingredient_words(s: Dictionary, comp_id := "") -> String:
	var said := String(s.get("desc", ""))
	if String(s.get("id", "")) == "burn":
		said = burn_words(s, comp_id)
	said = " ".join(PackedStringArray(Array(said.split("\n")).map(func(l): return String(l).strip_edges())))
	var head := "%s: " % String(s.get("label", ""))
	if said.begins_with(head):
		said = said.substr(head.length())
	return said.trim_suffix(".")


func burn_words(s: Dictionary, comp_id := "") -> String:
	var tick := int(s.get("tick", 0))
	if tick <= 0:
		return String(s.get("desc", ""))
	var res := float(resists.get("fire", 0.0))
	if comp_id == "pitchfire":
		res = minf(res, 0.0)
	return "%d fire damage at the start of each turn" % maxi(int(round(tick * (1.0 - res))), 0)


# A chip's line, broken where it would run past the hover's width (the chips' own lines run to about forty).
const CHIP_LINE := 42
static func _wrap_line(text: String) -> String:
	var out := ""
	var line := ""
	for w in text.split(" "):
		if line != "" and line.length() + 1 + w.length() > CHIP_LINE:
			out += line + "\n"
			line = "  " + w
		else:
			line = w if line == "" else line + " " + w
	return out + line


func _resync_composition(entry: Dictionary) -> void:
	entry["turns"] = composition_turns(entry)
	entry["full_turns"] = entry["turns"]
	var lines: Array = []
	for b in bases_of(entry):
		var span := "battle-long" if int(b.turns) < 0 \
			else "%d turn%s" % [int(b.turns), "" if int(b.turns) == 1 else "s"]
		var stack_tag := " x%d" % int(b.get("stacks", 1)) \
			if int(b.get("stacks", 1)) > 1 else ""
		# BATCH KX — a Sunder inside a composition says what it takes, so a Marrowfire's chip shows each step its fire burns.
		var cut_tag := " -%d%% armor" % mini(int(round(SUNDER_STEP * 100.0)) * maxi(int(b.get("power", 0)), 1), 100) \
			if String(b.id) == "sunder" else ""
		# BATCH KY — a Mocked its warband ignores (Blood in the Water, KN's words on it) says so here too, so a Foxglove's chip
		# never promises a pull the combo refuses.
		if String(b.id) == "mocked" and String(b.get("desc", "")) == MOCKED_UNPULLED_DESC:
			cut_tag = ", ignored by its warband"
		# BATCH LV — EVERY INGREDIENT's LINE SAYS WHAT IT IS DOING, in its own chip's words (the designer's); the two tagged above
		# say it already. A chill's own words open with its label and its stacks, so the line does not say them twice.
		var doing := "" if cut_tag != "" else ingredient_words(b, String(entry.get("id", "")))
		doing = doing.trim_prefix("%s%s: " % [String(b.label), stack_tag if stack_tag != "" else " x1"])
		lines.append(_wrap_line("%s%s%s: %s%s" % [String(b.label), cut_tag, stack_tag,
			doing + ", " if doing != "" else "", span]))
	var head := "%s, joined (%s degree)." % [" + ".join(
		bases_of(entry).map(func(b): return String(b.label))), tier_ordinal(tier_of(entry))]
	var out: Array = [head]
	var rider := String(entry.get("rider", ""))
	if rider != "":
		out.append(rider)
	out.append_array(lines)
	out.append("Ends when the shorter one would.")
	entry["desc"] = "\n".join(out)


# What is left of `entry` once the base `gone_id` leaves it: the entry itself
# unchanged, the surviving ingredient alone (a pair loses one), or null when the
# entry WAS that base. Never a composition of one.
static func _without(entry: Dictionary, gone_id: String) -> Variant:
	if not entry.has("parts"):
		return null if entry.id == gone_id else entry
	var kept: Array = []
	for p in entry["parts"]:
		var k: Variant = _without(p, gone_id)
		if k != null:
			kept.append(k)
	if kept.size() == entry["parts"].size():
		return entry
	if kept.is_empty():
		return null
	if kept.size() == 1:
		return kept[0]
	entry["parts"] = kept
	return entry


# Takes the base `gone_id` out of the composition `comp` standing on this body, and
# puts what is left back where the composition stood — the survivor alone, as it
# was. Says so in the combat log, naming why. Returns the survivor (or {}).
func _dissolve(comp: Dictionary, gone_ids: Array, why: String) -> Dictionary:
	var at := statuses.find(comp)
	if at < 0:
		return {}
	var left: Variant = comp
	var gone_labels: Array = []
	for b in bases_of(comp):
		if gone_ids.has(String(b.id)):
			gone_labels.append(String(b.label))
	for gid in gone_ids:
		if left == null:
			break
		left = _without(left, String(gid))
	statuses.remove_at(at)
	var survivor: Dictionary = {}
	if left != null:
		survivor = left
		statuses.insert(at, survivor)
		if survivor.has("parts"):
			_resync_composition(survivor)
	var tail := ""
	if not survivor.is_empty():
		var st := int(composition_turns(survivor))
		tail = "; %s stands alone (%s)" % [String(survivor.label),
			"battle-long" if st < 0 else "%d turn%s" % [st, "" if st == 1 else "s"]]
	_proc_log("   → %s ends on %s — %s: its %s %s%s" % [String(comp.label), unit_name, why,
		" and ".join(gone_labels), "ran out" if why == "the clock" \
			else ("is lifted" if why == "a cleanse" else "is consumed"), tail])
	if conj_end_cb.is_valid():
		conj_end_cb.call(self, String(comp.id), why)
	return survivor


# BATCH KP — THE TURNS THIS BODY IS LAID FOR A STATUS ASKED FOR `turns`: Fleeting's cut, never under one, and a
# battle-long status (a negative count is a permanence flag) untouched. `add_status` lays by it, and the battle log counts
# by it — a lengthening a source adds at the door reaches only the line the door writes (a Sanctity's turns the door's own,
# Emberkeep's double the Burn line).
func laid_turns(turns: int) -> int:
	if turns > 0:
		turns = maxi(turns + mod_status_turns, 1)
	return turns


# And those turns as the log words them: *1 turn*, *3 turns*, or *the battle* for a battle-long status.
static func turns_words(turns: int) -> String:
	if turns < 0:
		return "the battle"
	return "%d turn%s" % [turns, "" if turns == 1 else "s"]


# Adds (or refreshes) a status. `short` is the 1-2 char tag shown on the chip.
# `tick` = damage per turn for DoTs, snapshotted from the applier's Attack.
func add_status(id: String, label: String, short: String, color: Color, turns: int,
		desc := "", power := 0, tick := 0) -> void:
	# Fleeting (Batch AQ): every status applied lasts `Run.FLEETING_TURNS` turns less,
	# floored at one. `laid_turns` above is THE ONE read site for mod_status_turns (KP:
	# the log counts by it too), and it is called here rather than
	# in battle._apply_status because plenty of statuses (spec chips, Bracing,
	# Elusive, the beast's own marks) are added directly. BATTLE-LONG STATUSES
	# ARE EXEMPT: a negative turn count is a permanence flag, not a duration,
	# and shortening it would turn a permanent status into a 1-turn one.
	turns = laid_turns(turns)
	# BATCH HS §2 — THE STATUS MAY STAND INSIDE A COMPOSITION, and `_find_status`
	# finds it there too: its own rule below runs on its own entry (HS §2g), and
	# `_refresh_chips` re-derives the composition's clock from it.
	var s: Dictionary = _find_status(id)
	if not s.is_empty():
		# Poison stacks additively (each stack ticks again) and every
		# new application refreshes the timer (and the tick snapshot).
		if id == "poison":
			s.stacks = int(s.get("stacks", 1)) + 1
			s.turns = turns
			if tick > 0:
				s["tick"] = tick
			_poison_words(s)
			float_text("%s x%d" % [label, s.stacks], color)
		elif id == "black_rot":
			# BATCH JW §3 — BLACK ROT STACKS, an arm of its own beside Fester's: a stack for every application. It is battle-long
			# (turns -1), so there is no clock to refresh — Ruin's shape — and it does not grow on its own.
			s.stacks = int(s.get("stacks", 1)) + 1
			_black_rot_words(s)
			float_text("%s x%d" % [label, s.stacks], color)
		elif id == "fester":
			# BATCH JL §2 — FESTER STACKS as Poison does: a second hex adds a stack and refreshes its clock.
			s.stacks = int(s.get("stacks", 1)) + 1
			s.turns = turns
			if tick > 0:
				s["tick"] = tick
			_fester_words(s)
			float_text("%s x%d" % [label, s.stacks], color)
		elif id == "chilled":
			# Chilled STACKS (max 4): each application adds a stack and
			# RESETS the clock; 4 stacks = Frozen (handled by battle.gd).
			# Permafrost applications arrive with turns -1: the pile stops
			# thawing the moment the Cryomancer touches it.
			# BATCH FK — THE RUNE OF THE DEEP COLD lifts the cap and
			# NOTHING ELSE. Four stacks still flash-freezes (battle.gd's
			# branch is on the count, not on the cap), so the rune is worth
			# nothing on an enemy that can be held and everything on one
			# that cannot — a boss before the Break, and every enemy after
			# the hold limit of ONE is already spent. `rune_deep_cold` is
			# STAMPED on the enemy at the spawn for `rune_long_fuse`'s
			# reason: the pile stands on a body this file cannot ask the
			# party about.
			s.stacks = int(s.get("stacks", 1)) + 1
			if not chill_uncapped:
				s.stacks = mini(int(s.stacks), CHILLED_FREEZE_STACKS)
			s.turns = turns
			s.short = "C%d" % s.stacks
			s.desc = _chilled_desc(int(s.stacks), turns < 0)
			float_text("Chilled x%d" % s.stacks, color)
		elif id == "ruin":
			# Ruin STACKS battle-long, and since Batch AX it has NO MAXIMUM
			# and NEVER CLEARS: corruption that resets is not corruption. A
			# detonation takes the PRIMER, never the mark. The chip's text is
			# re-stamped by battle._gain_ruin, the only site that can see the
			# Occultist's talents (per-stack bite AND threshold both move).
			s.stacks = int(s.get("stacks", 1)) + 1
			s.short = "R%d" % s.stacks
			float_text("Ruin x%d" % s.stacks, color)
		elif id == "burn":
			# Reapplied Burn burns LONGER: the fresh application's turns
			# are ADDED to the running timer.
			s.turns += maxi(turns, 0)
			s.power = maxi(s.power, power)
			if tick > 0:
				s["tick"] = tick
			float_text("Burn +%d turns" % turns, color)
		else:
			s.turns = maxi(s.turns, turns)
			s.power = maxi(s.power, power)
			# BATCH LV — a ward's FULL VALUE is what it stood at when last laid or raised (Sanctified Ward reads it as it breaks).
			if id == "barrier" and power >= int(s.power):
				s["ward_full"] = power
			if tick > 0:
				s["tick"] = tick
		_note_full_turns(s, turns)
		_refresh_chips()
		return
	var entry := {"id": id, "label": label, "short": short, "color": color,
		"turns": turns, "desc": desc, "power": power, "stacks": 1, "tick": tick,
		"full_turns": turns}
	if id == "poison":
		entry["fresh"] = true  # no tick on the turn it lands
	if id == "barrier":
		entry["ward_full"] = power
	if id == "fester":
		_fester_words(entry)
	if id == "black_rot":
		_black_rot_words(entry)
	if id == "chilled":
		entry["short"] = "C1"
		entry["desc"] = _chilled_desc(1, turns < 0)
	statuses.append(entry)
	# BATCH FT — SANCTITY's LANDING half, and it is on THIS path deliberately.
	# The refresh branch above returns before here, so a Burn re-applied to a
	# body that is already burning books NOTHING: the event is a status ARRIVING
	# on a body that did not have it. That is the half of the anti-farming rule
	# that lives in the shape of the function rather than in the ledger.
	note_status_event(self, id)
	float_text(label, color)
	_refresh_chips()


# BATCH JL §2 — FESTER's CHIP: its counter and what it deals now, read off the stack it stands at.
func _fester_words(s: Dictionary) -> void:
	s["short"] = "Fr%d" % int(s.get("stacks", 1))
	s["desc"] = "Festering: takes %d damage at the start of\neach turn (%d per stack), and gains a stack\neach turn until it is cleansed." % [
		int(s.get("tick", 1)) * int(s.get("stacks", 1)), int(s.get("tick", 1))]


# BATCH JW §3 — BLACK ROT's CHIP: its counter and what it deals now, read off the stack it stands at and the bearer's maximum.
func _black_rot_words(s: Dictionary) -> void:
	var stacks := int(s.get("stacks", 1))
	s["short"] = "Rk%d" % stacks
	s["desc"] = "Black Rot: takes %d damage at the start of\neach turn (%d%% of maximum health a stack).\nIt never runs out; a cleanse lifts it." % [
		maxi(int(round(max_hp * BLACK_ROT_PCT * stacks)), 1), int(round(BLACK_ROT_PCT * 100))]


# BATCH KY — A POISON's ORDINARY WORDS, ONE WRITER (`_fester_words`' shape): the door's re-application and a Foxglove's stack
# (`poison_grow`) both write them, so those two cannot word one Poison two ways. Cocktail and a permanent Poison's own words
# (`battle._cocktail_tick`, `battle._perfected_chip`) are written over them by their own writers, after a stack as after a
# re-application.
static func _poison_words(s: Dictionary, words := true) -> void:
	s.short = "P%d" % int(s.stacks)
	if not words:
		return
	s.desc = "Takes %d nature damage at the start of each\nturn (%d per stack); new stacks refresh the timer." % [
		int(s.get("tick", 3)) * int(s.stacks), int(s.get("tick", 3))]


# BATCH KY — A FOXGLOVE's STACK (`battle._dot_tick_rider`, the designer's *Venom builds*): the Poison gains `steps` stacks
# where it stands — inside the composition too — and nothing else: its timer stands as it was, as Cocktail's stacks leave it
# (KY's reading; a refresh to the longest it was given would let a Foxglove under a battle-long Mocked grow all fight). A
# Perfected Toxin Poison's words are its own writer's (`battle._perfected_chip`, which the rider calls after the stack): only
# its count moves here. Any other Poison, a battle-long one included (the Long Poison rune's), is worded at its new count.
# Returns the stacks it now holds (0 with no Poison standing).
func poison_grow(steps: int) -> int:
	var s: Dictionary = _find_status("poison")
	if s.is_empty():
		return 0
	s.stacks = int(s.get("stacks", 1)) + steps
	_poison_words(s, not bool(s.get("sticky", false)))
	_refresh_chips()
	return int(s.stacks)


# BATCH JL §2 — FESTER GROWS: after each of its bearer's ticks it gains a stack and its full clock back — Poison's rule, a new
# stack refreshes the timer, pointed at its own growth — so it never runs out while its bearer takes turns: it stands until
# it is cleansed, or the fight ends. Under Fleeting its full clock is one turn, so it ticks once and goes.
func fester_grow() -> void:
	var s: Dictionary = _find_status("fester")
	if s.is_empty():
		return
	s.stacks = int(s.get("stacks", 1)) + 1
	s.turns = int(s.get("full_turns", s.get("turns", 1)))
	_fester_words(s)
	_refresh_chips()


# BATCH BV — THE `full_turns` LEDGER, written by the ONE function that applies a
# status so it can never drift from what was actually applied. It is the longest
# duration this status has EVER been given on this body, which is what LOADED
# SHOT (Survivalist draft) means by "reset to full": a table of defaults would be
# wrong the moment a talent lengthened something (Slow Acting doubles its
# poison's duration, Perfected Toxin makes it permanent), and re-deriving it at
# the read site would put the answer in two places.
#
# A PERMANENT STATUS PINS AT -1 AND NEVER CLIMBS OUT. Batch AS's Permafrost and
# BA's Perfected Toxin both arrive with `turns = -1`, where a negative count is a
# PERMANENCE FLAG rather than a duration (add_status says so at the top). Letting
# a later 3-turn application raise the ledger to 3 would let Loaded Shot write a
# real duration onto a permanent status and quietly UN-permanent it — the one way
# a refresh card could make a status shorter.
static func _note_full_turns(s: Dictionary, turns: int) -> void:
	if int(s.get("full_turns", 0)) < 0 or turns < 0:
		s["full_turns"] = -1
	else:
		s["full_turns"] = maxi(int(s.get("full_turns", 0)), turns)


static func _chilled_desc(stacks: int, permanent := false) -> String:
	var effect := "-25% speed"
	if stacks == 2:
		effect = "-50% speed"
	elif stacks >= 3:
		effect = "-50% speed, -15% damage dealt"
	var clock := "Permafrost: this chill never thaws" if permanent \
		else "Each stack resets the 3-turn clock"
	return "Chilled x%d: %s.\n%s;\nat %d stacks the victim FREEZES solid." % [
		stacks, effect, clock, CHILLED_FREEZE_STACKS]


# BATCH FT — SANCTITY's REMOVAL half is here and in `purge_debuffs`, and it
# counts a DELTA rather than a call. This function filters unconditionally: it
# is called on statuses that are not standing (a consumer that does not check
# first, a cleanse aimed at a clean body) and those calls must book nothing.
# Comparing the sizes is what makes "removed" mean removed.
#
# BATCH HS §2 — TWO MORE SHAPES, AND EACH BOOKS WHAT AN UNMERGED BODY WOULD HAVE.
# A COMPOSITION removed by its own id is a cleanse taking it WHOLE: every
# ingredient leaves, so each books its own removal — a Rupture lifted is a Burn and
# a Chilled lifted, two events, as the two chips would have been. An INGREDIENT
# removed by its id (a consumer eating the Burn) dissolves the composition and the
# other ingredient stands alone: one event, the one that left.
#
# BATCH HT §1.4 — `why` NAMES WHAT TOOK THE INGREDIENT, FOR THE LOG'S END LINE ONLY. A
# consumer is every caller but one: an enemy mender's rite thawing the last stack of a
# chill inside a Rupture is a cleanse taking one ingredient (`battle`'s rite branch),
# and the line says so rather than calling the rite a consumer. Nothing else reads it.
func remove_status(id: String, why := "a consumer") -> void:
	var comp := composition_of(id)
	if not comp.is_empty():
		_dissolve(comp, [id], why)
		note_status_event(self, id)
		_refresh_chips()
		return
	var whole: Dictionary = {}
	for s in statuses:
		if s.id == id and s.has("parts"):
			whole = s
	var before := statuses.size()
	statuses = statuses.filter(func(s): return s.id != id)
	if statuses.size() < before:
		if whole.is_empty():
			note_status_event(self, id)
		else:
			for b in bases_of(whole):
				note_status_event(self, String(b.id))
			_proc_log("   → %s ends on %s — lifted whole (%s)" % [String(whole.label),
				unit_name, " and ".join(bases_of(whole).map(func(b): return String(b.label)))])
			if conj_end_cb.is_valid():
				conj_end_cb.call(self, String(whole.id), why)
	_refresh_chips()


# Batch O: a Freeze no longer wipes the Chilled pile — battle.gd sets the
# surviving stack count directly (chip and tooltip follow along).
# BATCH HS §2 — the pile may stand inside a composition; `_find_status` finds it.
func set_chilled_stacks(n: int) -> void:
	var s: Dictionary = _find_status("chilled")
	if s.is_empty():
		return
	s.stacks = clampi(n, 1, 4) if not chill_uncapped else maxi(n, 1)
	s.short = "C%d" % s.stacks
	s.desc = _chilled_desc(int(s.stacks), int(s.turns) < 0)
	_refresh_chips()


# THE SINGLE-PICK CLEANSE: strip ONE harmful status (Broken excluded).
# Returns the removed status label, or "" if nothing was dispellable.
# BATCH JQ §2 — IT AIMS, AND NO LONGER ROLLS (the designer's): a hex if the body carries one, and otherwise the harmful
# status with the most turns left, the first laid on a tie (`aimed_cleanse_pick`). The filter is unchanged — only the pick
# moved. Seven sources reach it at six calls: Dispel on a hero, Field Dressing, the Rune of the Medic, the talent Cleanse
# Debuffs Each Turn and Fellowship's kept read (one call, its ally still drawn at random), and On the Mend's and Cleansing
# Waters', whose fields nothing writes.
func dispel_one_debuff() -> String:
	var candidates: Array = []
	for s in statuses:
		if s.id != "broken" and DEBUFF_IDS.has(s.id):
			candidates.append(s)
	if candidates.is_empty():
		return ""
	var pick: Dictionary = aimed_cleanse_pick(candidates)
	remove_status(pick.id)
	return pick.label


# BATCH JQ §2 — THE AIMED PICK among a cleanse's candidates: a hex before anything else, the most turns left within each
# group (`status_turns_left`), the first laid on a tie — two hexes on equal turns included. **THE BLEED CHIP RANKS LAST**: it
# is the warning of a meter (`log_bleed_chip`, battle-long), not a timed affliction, and taking it leaves the meter standing —
# the reason the Rite's filter refuses it — so it is taken only where nothing else stands. Static over a list, so a gate reads
# the rule without a body.
static func aimed_cleanse_pick(candidates: Array) -> Dictionary:
	var best: Dictionary = {}
	var best_hex := -1
	var best_left := -1
	for s in candidates:
		var hex := 1 if HEX_IDS.has(String((s as Dictionary).get("id", ""))) else 0
		var left := -1 if String((s as Dictionary).get("id", "")) == "bleed" else status_turns_left(s)
		if hex > best_hex or (hex == best_hex and left > best_left):
			best = s
			best_hex = hex
			best_left = left
	return best


# The turns a status has left, for every most-turns-left comparison (the aimed cleanse here, a mender's Rite through
# `battle._turns_left`): a battle-long status (turns < 0 — a Permafrost chill, Ruin) outlasts every timed one.
static func status_turns_left(s: Dictionary) -> int:
	var t := int(s.get("turns", 0))
	return 999 if t < 0 else t


# Cleanse: strip every harmful status. Broken stays — it's a Break-meter
# state, not a dispellable status. Returns how many were removed.
func purge_debuffs() -> int:
	return purge_debuffs_taken().size()


# BATCH HF — THE SAME CLEANSE, HANDING BACK WHAT IT TOOK. Returned Burden casts
# every harmful effect Unburden lifts onto an enemy, so it needs the effects and
# not their count; `purge_debuffs` is this function's size, so there is ONE
# filter deciding what a cleanse removes and a second copy of it cannot drift.
# Each entry is a COPY of the status as it stood (its turns, power, tick, stacks
# and who laid it) — the live one is gone by the time the caller reads it.
func purge_debuffs_taken() -> Array:
	# Sticky statuses (Slow Acting / Perfected Toxin poison) refuse every
	# cleanse. Batch BA leans on this: Harvest is now paid for what the purge
	# actually TOOK, so what survives here is what it is not billed for.
	# BATCH FT — SANCTITY's other removal door. The ids are captured BEFORE the
	# filter because a cleanse takes several at once and the ledger is keyed on
	# (body, status): three debuffs off one body is three statuses leaving, and
	# one already-clean body is none. A count alone could not say which.
	#
	# BATCH HS §2 — A COMPOSITION IS TAKEN WHOLE AND HANDED BACK WHOLE (a deep
	# copy, its ingredients inside it), and the ledger is read over the BASE ids, so
	# a Rupture lifted books its Burn and its Chilled as two chips lifted would. A
	# composition holding a sticky ingredient is sticky: it refuses the cleanse whole.
	var was: Array = []
	for s in base_statuses():
		was.append(String(s.id))
	var kept: Array = []
	var taken: Array = []
	for s in statuses:
		if s.id == "broken" or _is_sticky(s) or not DEBUFF_IDS.has(s.id):
			kept.append(s)
		else:
			taken.append((s as Dictionary).duplicate(true))
	statuses = kept
	for gone_id in was:
		if not has_status(gone_id):
			note_status_event(self, gone_id)
	for t in taken:
		if (t as Dictionary).has("parts"):
			_proc_log("   → %s ends on %s — lifted whole (%s)" % [String(t.label),
				unit_name, " and ".join(bases_of(t).map(func(b): return String(b.label)))])
			if conj_end_cb.is_valid():
				conj_end_cb.call(self, String(t.id), "a cleanse")
	_refresh_chips()
	return taken


# A status refuses every cleanse when it, or any ingredient of it, is sticky.
static func _is_sticky(entry: Dictionary) -> bool:
	for b in bases_of(entry):
		if bool(b.get("sticky", false)):
			return true
	return false


# Updates a live status chip's tag and tooltip (and optionally its power /
# remaining turns) without re-announcing it — for chips that show a counter,
# like Shieldwall charges or Battle Shout's damage bonus.
# Returns false if the status isn't active.
# BATCH HS §2 — the four below find an id inside a composition as well as standing
# alone (`_find_status`): COMPONENTS ARE PRESENCE, and `get_status` hands back the
# component's own live entry, so a consumer that writes its turns writes its own.
func update_status(id: String, short: String, desc: String, power := -1,
		turns := 0) -> bool:
	var s: Dictionary = _find_status(id)
	if s.is_empty():
		return false
	var was_turns := int(s.get("turns", 0))
	s.short = short
	s.desc = desc
	if power >= 0:
		s.power = power
	if turns > 0:
		s.turns = turns
	# BATCH HS §5 — A CARD THAT WRITES AN INGREDIENT'S CLOCK DIRECTLY (Flamewave on a
	# burning body, a skim, Stoke) moves the composition's clock with it, and the
	# conjunction log says so beside the card's own line — or a Rupture would end on
	# a clock the log never showed changing.
	var comp := composition_of(id)
	if not comp.is_empty() and turns > 0 and turns != was_turns:
		var ct := composition_turns(comp)
		_proc_log("   → %s inside %s's %s: its turns %d → %d; %s %s" % [String(s.label),
			unit_name, String(comp.label), was_turns, turns, String(comp.label),
			"battle-long" if ct < 0 else "%d turn%s" % [ct, "" if ct == 1 else "s"]])
	_refresh_chips()
	return true


func get_status(id: String) -> Dictionary:
	return _find_status(id)


func has_status(id: String) -> bool:
	return not _find_status(id).is_empty()


# Bleed is a buildup: wounding attacks add to it; at 100 the target bleeds
# out (caller applies the damage) and the meter resets. Returns true on
# bleedout.
func add_bleed(amount: int) -> bool:
	# feat/butcher-core — a held wound climbs past 100 to its cap and never bursts of itself; `spend_wound` spends it.
	if wounds_hold:
		bleed_buildup = mini(bleed_buildup + amount, Classes.WOUND_CAP)
		log_bleed_chip()
		return false
	bleed_buildup = mini(bleed_buildup + amount, 100)
	var bled := bleed_buildup >= 100
	if bled:
		bleed_buildup = 0
		remove_status("bleed")
	else:
		log_bleed_chip()
	_refresh_chips()
	return bled


# feat/mender-core — A RENEWAL'S TURN SPENT AHEAD OF THE CLOCK (its heal came early, `battle._mender_answers`): one turn off, and
# at its last it ends as the clock ends one, with the clock's line and the clock's hook. A battle-long one spends nothing.
const RENEWAL_EARLY_WORDS := "When an enemy's attack takes health from\nthis hero, the next heal comes at once."


func spend_renewal_turn() -> void:
	var s := get_status("renewal")
	if s.is_empty() or int(s.turns) < 0:
		return
	s.turns = maxi(int(s.turns) - 1, 0)
	if int(s.turns) > 0:
		_refresh_chips()
		return
	_proc_log("   → %s fades from %s" % [s.label, unit_name])
	statuses = statuses.filter(func(x): return x.id != "renewal")
	_refresh_chips()
	if status_expired_cb.is_valid():
		status_expired_cb.call(self, "renewal")


# feat/mender-core — the body lit green for a moment as its heal comes early, `hit_react`'s white turned to the heal's colour.
func mend_react() -> void:
	sprite.self_modulate = Color(0.9, 2.4, 1.0)
	create_tween().tween_property(sprite, "self_modulate", _base_tint, 0.45)


# feat/butcher-core — the wound opened by a hand and not by its own filling (the Butcher's basic attack, Gut Rip): the whole
# meter is spent, whatever it holds. The caller applies the bleedout, as it does for `add_bleed`.
func spend_wound() -> void:
	bleed_buildup = 0
	remove_status("bleed")


# feat/butcher-core — THE CHIP WHILE A BUTCHER STANDS, the designer's words. A held wound shows its number on the plate, where
# the meter's icon hides it (`_refresh_chips`), on red from 100 and on gold at the cap.
const BLEED_COLOR := Color(0.85, 0.25, 0.25)
const WOUND_OPEN_COLOR := Color(1.0, 0.30, 0.26)
const WOUND_FULL_COLOR := Color(1.0, 0.84, 0.30)


func _held_wound_chip(s: Dictionary) -> void:
	var cap := Classes.WOUND_CAP
	var head := "Bleed buildup: %d/%d.\n" % [bleed_buildup, cap]
	if bleed_buildup >= cap:
		s.color = WOUND_FULL_COLOR
		s.desc = head + ("The Warrior's basic attack opens the\nwounds: %d%% of maximum health, and the\nenemy loses its next turn (a boss only\n"
			+ "once Broken).") % Classes.WOUND_CAP_PCT
	elif bleed_buildup >= 100:
		s.color = WOUND_OPEN_COLOR
		s.desc = head + "The Warrior's basic attack opens the\nwounds: 20% of maximum health."
	else:
		s.color = BLEED_COLOR
		s.desc = head + "At 100 the wounds hold until the\nWarrior's basic attack opens them."


# The bleed chip, rebuilt from the live meter. Its own function since BATCH
# BM: Slaughterhouse re-seeds the meter AFTER add_bleed has zeroed it (it is
# a party-side read, so it happens in battle.gd), and the chip has to follow.
func log_bleed_chip() -> void:
	if bleed_buildup <= 0:
		remove_status("bleed")
		_refresh_chips()
		return
	var found := false
	for s in statuses:
		if s.id == "bleed":
			s.short = "Bl%d" % bleed_buildup
			s.desc = "Bleed buildup: %d/100.\nAt 100 the target bleeds out for\n20%% of max HP (ignores armor)." % bleed_buildup
			found = true
	if not found:
		statuses.append({"id": "bleed", "label": "Bleed", "short": "Bl%d" % bleed_buildup,
				"color": BLEED_COLOR, "turns": -1,
				"desc": "Bleed buildup: %d/100.\nAt 100 the target bleeds out for\n20%% of max HP (ignores armor)." % bleed_buildup,
				"power": 0, "stacks": 1})
		float_text("Bleed %d" % bleed_buildup, Color(0.85, 0.3, 0.3))
	if wounds_hold:
		_held_wound_chip(get_status("bleed"))
	else:
		get_status("bleed").color = BLEED_COLOR  # a held wound's own colour goes with its Butcher
	_refresh_chips()


func status_power(id: String) -> int:
	var s: Dictionary = _find_status(id)
	return -1 if s.is_empty() else int(s.get("power", 0))


func status_stacks(id: String) -> int:
	var s: Dictionary = _find_status(id)
	return 0 if s.is_empty() else int(s.get("stacks", 1))


# Called at the start of this unit's turn. Broken is managed separately;
# negative turn counts mean "lasts the whole battle".
func tick_statuses() -> void:
	# BATCH BT — SLOW BURN (Pyromancer draft). THE FIRE STILL BURNS; IT JUST
	# DOES NOT GET SHORTER. The DAMAGE tick is a separate pass entirely (the DoT
	# loop at the top of this unit's turn, which reads the status and never
	# touches its clock), so holding the countdown here leaves every tick of
	# damage intact — which is the whole card. Read ONCE, above the loop, so
	# the marker's own clock and the Burn it is holding cannot disagree about
	# this turn: `slow_burn` decrements normally on the same pass, which is
	# what makes three turns of marker exactly three turns of held fire.
	# **BATCH FK — THE RUNE OF THE LONG FUSE RIDES SLOW BURN'S OWN SENTENCE.**
	# Same clause, same position, same consequence: the DAMAGE tick is a
	# separate pass that never touches this clock, so holding the countdown
	# leaves every tick of damage intact. `rune_long_fuse` is STAMPED on the
	# enemy at the spawn (`mercy_threshold`'s idiom) because the Burn stands on
	# a body this file cannot ask the party about — the same reason
	# `_add_bleed_with_burst` had to move Slaughterhouse battle-side.
	#
	# **ONLY CONSUMPTION ENDS IT, WHICH IS THE RUNE'S SECOND HALF AND IS FREE**:
	# every consumer already calls `remove_status`/`update_status` directly
	# rather than waiting on the clock, so nothing had to be taught the
	# difference.
	var burn_held := has_status("slow_burn") or burn_clock_held
	_turn_ticked = _plate_active
	# BATCH HS §2 — EVERY INGREDIENT OF A COMPOSITION COUNTS DOWN ITS OWN CLOCK, a
	# held Burn held there too, and the composition's clock is re-derived as the
	# shorter of them (`_refresh_chips`). `bases_of` is the entry itself for a status
	# standing alone, so the loop is the one it always was for every other body.
	for s in statuses:
		for b in bases_of(s):
			if b.id == "burn" and burn_held:
				continue
			if b.id != "broken" and b.turns > 0:
				b.turns -= 1
	# Unrelenting Assault: the borrowed Constitution fades with the buff.
	for s in statuses:
		if s.id == "unrelenting" and s.turns == 0:
			constitution -= int(s.get("power", 0))
			float_text("Unrelenting fades", Color(0.6, 0.65, 0.8))
	# Expiries reach the combat log so timers are auditable at a glance.
	var expired: Array = []
	# BATCH HS §2 — A COMPOSITION ENDS ON THE CLOCK WHEN ITS SHORTER INGREDIENT DOES,
	# and the longer stands alone with what is left of its own (`_dissolve` says so).
	# The ingredients that ran out are expiries as an unmerged chip's would be.
	for comp in statuses.duplicate():
		if not comp.has("parts"):
			continue
		var ran_out: Array = []
		for b in bases_of(comp):
			if int(b.turns) == 0:
				ran_out.append(String(b.id))
		if ran_out.is_empty():
			continue
		_dissolve(comp, ran_out, "the clock")
		expired.append_array(ran_out)
		expired.append(String(comp.id))
	for s in statuses:
		if s.turns == 0 and s.id != "broken" and not s.has("parts"):
			_proc_log("   → %s fades from %s" % [s.label, unit_name])
			expired.append(s.id)
	statuses = statuses.filter(func(s): return s.id == "broken" or s.turns != 0 \
		or s.has("parts"))
	_refresh_chips()
	# The hook runs last: the list is already clean, so handlers can
	# apply fresh statuses without racing the filter above.
	if status_expired_cb.is_valid():
		for expired_id in expired:
			status_expired_cb.call(self, expired_id)


# ---------- cooldowns ----------

func tick_cooldowns() -> void:
	for ab_name in cooldowns.keys():
		cooldowns[ab_name] = maxi(int(cooldowns[ab_name]) - 1, 0)
	if unrelenting_cd > 0:
		unrelenting_cd -= 1
	if enraged_timer > 0:
		enraged_timer -= 1
		if enraged_timer == 0:
			enraged_stacks = 0
			remove_display_chip("enraged")
			float_text("Enraged fades", Color(0.7, 0.5, 0.4))
		else:
			# BATCH IG §1 — the chip shows the timer that governs the payout.
			var ec := display_chip("enraged")
			if not ec.is_empty():
				ec.turns = enraged_timer
				_refresh_chips()
	sync_cooldown_chip()


func ability_ready(ab: Ability) -> bool:
	if silenced(ab):
		return false
	return int(cooldowns.get(ab.display_name, 0)) <= 0


# BATCH IO §1 — THE LONG SILENCE's ONE ANSWER: this unit has used this ability this fight and it is
# not its basic attack. `ability_ready` asks it, so the hero's button, every arm of the bot and the
# usability door read one answer; the enemy's re-validation asks it directly (`_intent_ability_usable`).
# Keyed on the name, as a cooldown is — a summon's three calls are three names.
func silenced(ab: Ability) -> bool:
	return mod_silence and ab != null and silence_spent.has(ab.display_name) \
		and ab.display_name != silence_basic


func cooldown_left(ab: Ability) -> int:
	return int(cooldowns.get(ab.display_name, 0))


# +1 because the counter ticks at this unit's next turn start: the ability
# stays unusable for exactly `cooldown` of its turns after use.
func start_cooldown(ab: Ability) -> void:
	if ab.cooldown > 0:
		cooldowns[ab.display_name] = ab.cooldown + 1
		sync_cooldown_chip()


# BATCH JI §1 — AN ENEMY's COOLDOWN, ON ITS PLATE: one display chip, `CD` and the
# fewest of its own turns until a cooling move is back, its hover naming each move.
# Written at the two doors that move the counter (`start_cooldown`, `tick_cooldowns`)
# and by the debug clear, every writer of an enemy's counter today, so it never shows
# a clock the counter has moved past; a card that writes one any other way owes it a
# sync (every other writer is a hero's, and returns below). A hero's cooldowns are on
# the action buttons, so a hero has no chip. The counter is the turn the move is back on:
# set one past the cooldown, it reads 1 the turn before the move returns.
func sync_cooldown_chip() -> void:
	if is_hero or is_companion:
		return
	var soonest := 0
	var lines := PackedStringArray()
	for ab in abilities:
		var left := int(cooldowns.get(ab.display_name, 0))
		if left <= 0:
			continue
		soonest = left if soonest == 0 else mini(soonest, left)
		lines.append("%s: back on its next turn" % ab.display_name if left == 1
			else "%s: back in %d of its turns" % [ab.display_name, left])
	if soonest == 0:
		remove_display_chip("cooldown")
		return
	set_display_chip("cooldown", "Cooldown", "CD%d" % soonest, Color(0.62, 0.68, 0.82),
		"\n".join(lines))


# BATCH IZ §4 — LEADEN's FLOOR: a speed a flat amount moves never falls under a tenth of the unit's own, the deepest
# chill's floor below, so a subtraction slows a unit and never stalls it.
const MOD_SPEED_FLOOR := 0.1


func effective_speed() -> float:
	# Leaden (Batch AN; named so since JA §1): everyone acts more slowly. It moves the SPEED, not
	# the cooldowns — cooldowns tick in the unit's own turns, so a slower
	# unit reaches its next turn later but has lengthened nothing, which
	# is exactly what "cooldowns unchanged" asks for. **BATCH IZ §4 — IT ADDS,
	# IT DOES NOT MULTIPLY.** Every delay is divided by this speed, so a factor
	# on every unit rescales the whole timeline and moves no turn's order at
	# any value (IY §3's reach arm read none at three times). A flat amount
	# does not commute with that division — it moves a slow unit's schedule
	# more than a fast one's — so it changes who acts when, on both sides.
	var s := maxf(speed + mod_speed_add, speed * MOD_SPEED_FLOOR) * (0.75 if has_status("slow") else 1.0)
	# Chilled deepens with stacks: 1 = -25% speed, 2+ = -50%. Frigid Grip
	# stamps its extra slow on the victim when the stack lands, and it is PER
	# STACK (Batch AS): at 10 points a stack, one stack is -35%, two is -70%,
	# three is -80%. That is the node §0 exists for — it is what makes the
	# initiative bar visibly move — and the 0.1 floor is what stops a deep
	# pile turning the divisor into zero.
	var chill := status_stacks("chilled") if has_status("chilled") else 0
	if chill == 1:
		s *= maxf(0.75 - frigid_bonus, 0.1)
	elif chill >= 2:
		s *= maxf(0.5 - frigid_bonus * chill, 0.1)
	# BATCH JL §2 — MIRE: the warband's hex slows its bearer by `MIRE_SLOW`, read at the one speed every turn's delay is divided
	# by, so it reaches an action, a lost turn and a Sloppy cast alike. It multiplies with Slowed, which does the same.
	if has_status("mire"):
		s *= 1.0 - MIRE_SLOW
	if has_status("quickdraw"):
		s *= 1.5
	if has_status("wrath"):
		s *= 1.15
	return s


func effective_armor() -> float:
	# Brittle (Batch AN): all attacks ignore armor, on both sides. Returned
	# before every armor SOURCE rather than after them, so a build that
	# stacks Dominant Presence and Endurance is levelled with everyone else
	# instead of keeping a fraction of a bonus the modifier says is gone.
	if mod_ignore_armor:
		return 0.0
	var a := armor
	# Dominant Presence: armor value grows 15%/rank per debuff applied.
	if dominant_ranks > 0 and debuffs_applied > 0:
		a *= 1.0 + 0.15 * dominant_ranks * debuffs_applied
	# Endurance: +3%/rank armor per turn without an external heal, CAPPED at
	# +75% (Batch W, 08-02). The streak itself is uncapped, so a long fight
	# used to report absurd bonuses (+97,521% was measured); the final
	# minf(a, 0.85) below always clamped the real value, so the cap mostly
	# stops the chip and the log from lying — but it also bounds the term
	# for any future armor source that reads it before the clamp. Batch AL
	# tripled the step, which is what makes the cap a real ceiling: it is
	# reached on turn 25 rather than turn 75.
	a += minf(0.03 * endurance_ranks * endurance_stacks, 0.75)
	# Melt Armor: Burn ticks have eaten this much off for the battle.
	a = maxf(a - melted, 0.0)
	if has_status("fortify"):
		a += 0.10
	# Warded Robes (a Divine Shield rider): the barrier hardens its
	# holder while it holds.
	var ward := float(get_status("barrier").get("warded", 0.0))
	if ward > 0.0:
		a += ward
	# Bulwark of Fortitude: the unbreakable stand (+50% of current armor).
	if has_status("bulwark"):
		a *= 1.5
	# BATCH BM §2 — STANDARD BEARER (Warden, Banner row 8). The deepest number
	# in his tree stops being his alone: every ally wears a share of it. The
	# share is STAMPED on the ally as a "standard" status by the turn-start
	# block in battle.gd (which is the only place that can see the party), so
	# this remains a pure unit-side read and the ally's chip says where the
	# armor came from.
	if has_status("standard"):
		a += float(get_status("standard").get("armor", 0.0))
	# BATCH JK §1 — ENTRENCH: a body of the warband under its Entrench wears its armor `MALICE_ENTRENCH_MULT` times over, read at
	# this one door every blow's armor passes; the ceiling below still holds it.
	if has_status("warband_entrench"):
		a *= MALICE_ENTRENCH_MULT
	if broken:
		a *= 0.7
	# BATCH HF — RENDING BLOWS DEEPENS SUNDER, AND THE DEPTHS ADD. One Sunder is
	# the 35% it always was (x0.65, byte for byte); the status's power is how
	# many a Rending Blows Warrior has stacked (or a Marrowfire's fire has burned, KX), and each takes 35% more of the
	# armor this line started from — 70% at two, and three times 35% is past a
	# whole armor value, so the third is FLOORED AT ZERO rather than reading
	# negative. A Sunder laid by anything else carries power 0 and reads one deep.
	if has_status("sunder"):
		a *= maxf(1.0 - SUNDER_STEP * sunder_depth(), 0.0)
	return minf(a, 0.85)


# BATCH HF — one Sunder's share of armor, and how deep the Sunder on this body
# stands (1 unless a Rending Blows Crushing Blow or a Marrowfire deepened it). THE ONE ANSWER:
# the armor line above and the chip `battle.gd` stamps both read it.
const SUNDER_STEP := 0.35
# BATCH JK §1 — what a warband's Entrench multiplies its armor by (the battle's spend lays it; this door reads it).
const MALICE_ENTRENCH_MULT := 2
# BATCH JL §2 — THE HEXES' FIGURES, each read at its one door below: Gall cuts the healing a body receives (`heal_amount`),
# Sap what its resource bar gains (the bar's own setter), Mire its speed (`effective_speed`).
const GALL_HEAL_CUT := 0.5
const SAP_CUT := 0.5
# BATCH JN §0.1 — WHAT A CLERIC's BAR GAINS IN A FIGHT IS CUT BY THIS, at the bar's own setter (Sap's door).
const CLERIC_MANA_CUT := 0.5
const MIRE_SLOW := 0.25
# BATCH JW §3 — BLACK ROT's FIGURE: the share of its bearer's maximum health a stack ticks at each turn start (the battle's DoT
# pass reads it, and the chip below).
const BLACK_ROT_PCT := 0.01
# BATCH IK §3a — SUNDER's OWN DURATION: what its base application lays — Crushing Blow, the card every
# Warrior holds — and what a Perfect Sever lays on the body it cut, read here by both, never retyped.
const SUNDER_TURNS := 3
func sunder_depth() -> int:
	if not has_status("sunder"):
		return 0
	return maxi(int(get_status("sunder").get("power", 0)), 1)


# BATCH KX — THE DEPTH THAT LEAVES NO ARMOR, read off `SUNDER_STEP` and never written as a figure: the floor Marrowfire deepens
# a Sunder to (`battle._dot_tick_rider`), and the depth the armor line floors at none.
static func sunder_floor_depth() -> int:
	return ceili(1.0 / SUNDER_STEP)


func _refresh_chips() -> void:
	# BATCH HS §2 — every status write ends here, so this is where a composition's
	# clock and words are re-read off its ingredients: the chip never shows a clock
	# its ingredients have moved past.
	for s in statuses:
		if s.has("parts"):
			_resync_composition(s)
	# Iron Will's chip tracks the live debuff count (this runs on every
	# status change, so the readout can never go stale).
	# BATCH FX — the chip no longer says "the Warden": the counter is written
	# by a node every class can buy, and the chip rides the counter.
	# BATCH IG §1 — it is a display chip, so it is read off `display_chips`.
	if iron_will_ranks > 0:
		var iw := display_chip("iron_will")
		if not iw.is_empty():
			var n := count_debuffs()
			var pct := 12 * iron_will_ranks * n
			iw.short = "-%d%%" % pct
			iw.desc = "Iron Will: takes 12%% less damage\nfor every debuff carried.\nCurrently -%d%% (%d debuff%s)." % [
				pct, n, "" if n == 1 else "s"]
	for child in _chips_root.get_children():
		child.queue_free()
	# BATCH IE §2a — the engine chips are drawn first, where they stood when the spawn laid
	# them as the first statuses; they are not statuses (`engine_chips`).
	# BATCH IG §1 — the display chips next, ahead of every status: none of them is one.
	var row: Array = engine_chips + display_chips + statuses
	var count := row.size()
	if count == 0:
		return
	# Left-aligned inside the nameplate's chip row. BATCH IH §6 — EACH CHIP IS AS WIDE AS ITS TAG (a tag
	# wider than its chip drew outside it: Blood Frenzy's *+0% (floor 0%)* in a 26-px box), its tag is
	# parented before it is sized, and THE ROW NEVER RUNS PAST THE PLATE: it stops where the rune chips'
	# room begins, and a last chip, *+N*, carries the ones that did not fit — its hover names each.
	var limit := PLATE_W - 2.0 * PLATE_PAD - _rune_chip_room()
	var widths: Array = []
	for i in count:
		widths.append(_chip_width(String((row[i] as Dictionary).short)))
	var shown := count
	var used := 0.0
	for i in count:
		used += float(widths[i]) + (2.0 if i > 0 else 0.0)
	if used > limit:
		shown = 0
		var x0 := 0.0
		for i in count:
			var more_w := _chip_width("+%d" % (count - i - 1)) + 2.0 if i < count - 1 else 0.0
			if x0 + float(widths[i]) + more_w > limit:
				break
			x0 += float(widths[i]) + 2.0
			shown = i + 1
	var x := 0.0
	# BATCH KF §1 — the engine chips stand first and are never cut: each states a held engine, not something done to the hero.
	var first_cut := engine_chips.size()
	for i in shown:
		var s: Dictionary = row[i]
		# BATCH LV — a Burn's chip names its tick, in the words a composition's line says it in (`burn_words`)
		var s_desc := String(s.desc)
		if String(s.id) == "burn" and int(s.get("tick", 0)) > 0:
			s_desc = "Burning: %s.\nReapplying Burn extends the duration." % burn_words(s)
		var tip := "%s (%s turn%s left)\n%s" % [s.label, s.turns, "" if s.turns == 1 else "s", s_desc]
		if s.id == "broken" or s.turns < 0:
			tip = "%s\n%s" % [s.label, s.desc]
		elif BEARER_TURN_STATUSES.has(String(s.id)):
			tip = "%s (%s)\n%s" % [s.label, bearer_turn_words(int(s.turns)), s.desc]
		if renewal_early and String(s.id) == "renewal":
			tip += "\n" + RENEWAL_EARLY_WORDS
		var cut := status_cut(s) if is_hero and i >= first_cut else ""
		if cut != "":
			tip = "%s: %s" % [PLATE_CUT_WORDS[cut], tip]
		# Batch Z: a chip surfaces its glossary line when it has one and the
		# chip's own text doesn't already say the same thing — the highest-
		# value contextual door into the glossary.
		var gl_short := Glossary.status_short(String(s.id))
		# BATCH KN — a Mocked body that nothing pulls says so in its own words, which the glossary's *must attack* would deny
		# feat/butcher-core — and so does a held wound's: the glossary's *at 100 the target bleeds out* would deny it
		if gl_short != "" and gl_short != String(s.desc) and String(s.desc) != MOCKED_UNPULLED_DESC \
				and not (String(s.id) == "bleed" and wounds_hold):
			tip += "\n— %s (see Glossary)" % gl_short
		_chip_icon_id = String(s.id)
		if _chip_icon_id == "bleed" and wounds_hold and bleed_buildup >= 100:
			_chip_icon_id = ""  # feat/butcher-core — a held wound is read at a glance: its number, on its own colour
		x += _draw_chip(String(s.short), s.color, tip, x, float(widths[i]), cut, i < first_cut) + 2.0
	_chip_icon_id = ""
	if shown < count:
		var hidden := PackedStringArray()
		for i2 in range(shown, count):
			hidden.append(String((row[i2] as Dictionary).label))
		var more := "+%d" % (count - shown)
		_draw_chip(more, Color(0.62, 0.6, 0.66), "%d more:\n%s" % [count - shown, "\n".join(hidden)],
			x, _chip_width(more))


# BATCH KF §1 — A CHIP ON THE HERO SIDE SAYS WHICH WAY IT CUTS (the designer's ask, 24 November: *"a distinction on the hero
# name plates between buffs and debuffs"*). `status_cut` is the one answer, and it has three words. A DEBUFF is what
# `DEBUFF_IDS` names — the game's own registry, which *Iron Will* counts and most cleanses lift (Broken and the Bleed meter's
# chip are in it, and no cleanse lifts either: the word is the registry, not a promise of a cleanse). A COST is a status a
# hero's own card lays on him that harms him and that no cleanse may lift, outside that list: `PLATE_COST_IDS`, one of them
# (Boil Over's) with no writer today. A composition
# cuts as the worst of its ingredients. Every other status, and every display chip, is a BUFF (but a lasting wound's chip, a
# COST: `PLATE_WOUND_IDS`, LD). A debuff and a cost take the
# red frame, thicker, so harm reads apart from help without colour; the hover's first word tells the two harms apart.
# **The hero side only** — heroes and companions: on an enemy a status that is not a debuff is its own boon or the party's
# mark (`battle.gd`'s `DISPEL_NEVER`), which this file cannot tell apart, so an enemy's plate is drawn as it was. An engine
# chip states a held engine and is drawn unframed. Every status `STATUS_INFO` holds, and every one a line lays by its literal
# id, is classed in KF's census of record (`docs/reports/KF-cuts.tsv`), which `check_kf` §1 holds to this function, so a new
# status reds until it is classed.
const PLATE_COST_IDS := ["berserk_risk", "formless_recoil", "threshold_lock", "overcharged", "boil_over"]
# BATCH LD — the four lasting wounds' display chips (`battle._lay_wound_chips`): harms no cleanse lifts, drawn as costs.
const PLATE_WOUND_IDS := ["wound_gash", "wound_hand", "wound_leg", "wound_concussion"]
const PLATE_CUT_WORDS := {"debuff": "Debuff", "cost": "Cost", "buff": "Buff"}
const PLATE_DEBUFF_FRAME := Color(0.93, 0.20, 0.18)
const PLATE_BUFF_FRAME := Color(0.42, 0.88, 0.44)
const PLATE_DEBUFF_FRAME_W := 2.0
const PLATE_BUFF_FRAME_W := 1.0


static func status_cut(s: Dictionary) -> String:
	if s.has("parts"):
		var worst := "buff"
		for p in s["parts"]:
			var c := status_cut(p)
			if c == "debuff":
				return "debuff"
			if c == "cost":
				worst = "cost"
		return worst
	var id := String(s.get("id", ""))
	if DEBUFF_IDS.has(id):
		return "debuff"
	return "cost" if PLATE_COST_IDS.has(id) or PLATE_WOUND_IDS.has(id) else "buff"


# BATCH IH §6 — a chip's width is its tag's at the chip's font, with a margin; never under 12.
const CHIP_FONT_SHORT := 8   # a tag of two letters or fewer
const CHIP_FONT_LONG := 7


# BATCH KN — A BRAND's AND A SILENCE's CHIP SAYS THE TURNS IT BINDS (KK's finding: it read the clock — four on a Brand that
# binds three — from the moment it landed until the bearer's turn began). A clock ticks at its bearer's turn start, before it
# acts (`tick_statuses`), so outside its own turn it binds one turn fewer than its clock reads, and inside that turn, its
# clock ticked, the turn it is in and the rest. The intent hover says the same of the move that lays it (`battle.gd`).
const BEARER_TURN_STATUSES := ["silenced", "branded"]
# BATCH KN — a taunt on a body of a Blood in the Water warband, which nothing pulls (`battle._kn_status_desc`)
const MOCKED_UNPULLED_DESC := "Taunted, but its warband ignores taunts\n(Blood in the Water)."


func bearer_turn_words(turns: int) -> String:
	if _turn_ticked:
		if turns <= 1:
			return "this turn"
		return "this turn and its next" if turns == 2 else "this turn and its next %d" % (turns - 1)
	var bound := turns - 1
	if bound <= 0:
		return "fades before its next turn"
	return "on its next turn" if bound == 1 else "on its next %d turns" % bound


func _chip_width(tag: String) -> float:
	var fs := CHIP_FONT_SHORT if tag.length() <= 2 else CHIP_FONT_LONG
	var font: Font = _plate_panel.get_theme_font("font", "Label") if _plate_panel != null \
		else ThemeDB.fallback_font
	var w := font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	return maxf(12.0, ceilf(w) + 4.0)


# One chip on the row: a filled box and its tag, the tag parented before it is sized. Returns its width.
# BATCH KF §1 — `cut` ("debuff", "cost" or "buff"; "" for none) frames the box: a `ReferenceRect` between the fill and the
# tag, never a second `ColorRect` (the row's readers count a chip as one), and it takes no mouse, so a click is the chip's.
# BATCH LQ — `keywords`: the chip is an engine's (a core rune's rule), so its hover draws its keywords (`Keywords.give_tip`).
# ART PREVIEW — `_chip_icon_id`, set by `_refresh_chips` for the chip it is drawing: a status `look.gd` holds an icon for
# (Bleed, Slowed, Stunned) shows the icon in place of its letters wherever the skin is worn. The chip keeps every node, its
# colour, its tag and its hover — the box and the letters are only drawn clear, and the icon is the box's own child, at the
# chip's height.
var _chip_icon_id := ""


func _draw_chip(tag_text: String, color: Color, tip: String, x: float, w: float, cut := "", keywords := false) -> float:
	var chip := ColorRect.new()
	chip.color = color
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	# BATCH HZ §1c — a chip stops the mouse for its tooltip, so a click on it
	# during targeting is answered as the plate's own (`_on_plate_input`).
	chip.gui_input.connect(_on_plate_input)
	chip.tooltip_text = tip
	if keywords:
		Keywords.give_tip(chip)
	_put(_chips_root, chip, Vector2(x, 0), Vector2(w, PLATE_CHIP_H))
	if cut != "":
		var harms := cut != "buff"
		var frame := ReferenceRect.new()
		frame.editor_only = false
		frame.border_color = PLATE_DEBUFF_FRAME if harms else PLATE_BUFF_FRAME
		frame.border_width = PLATE_DEBUFF_FRAME_W if harms else PLATE_BUFF_FRAME_W
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.set_meta("chip_cut", cut)
		_put(_chips_root, frame, Vector2(x, 0), Vector2(w, PLATE_CHIP_H))
	var tag := Label.new()
	tag.add_theme_font_size_override("font_size", CHIP_FONT_LONG if tag_text.length() > 2 else CHIP_FONT_SHORT)
	tag.add_theme_color_override("font_color", Color(0.05, 0.05, 0.08))
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tag.text = tag_text
	_put(_chips_root, tag, Vector2(x, 0), Vector2(w, PLATE_CHIP_H))
	var icon_tex := Look.status_icon(_chip_icon_id)
	if icon_tex != null:
		chip.self_modulate = Color(1, 1, 1, 0)
		tag.self_modulate = Color(1, 1, 1, 0)
		var icon := TextureRect.new()
		icon.texture = icon_tex
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_SCALE
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(icon)
		# fix/1080p-polish — whole screen pixels for every art pixel: the icon is drawn at 1 px a pixel (its size times
		# `Look.SPRITE_FIT` in UI units), the whole multiple that fits a chip, centred on it.
		var side: Vector2 = icon_tex.get_size() * Look.SPRITE_FIT
		icon.size = side
		icon.position = ((Vector2(w, PLATE_CHIP_H) - side) * 0.5)
	return w


# The room the rune chips take at the row's right end, with the gap that keeps the statuses off them.
func _rune_chip_room() -> float:
	return 0.0 if _rune_chip_n == 0 else _rune_chip_n * (RUNE_CHIP_W + 2.0) + 4.0


# BATCH HZ §1d — LAST RITES' WINDOW, ASKED IN ONE PLACE: the node's field, a Rage bar,
# and a quarter's health or less. `take_hit` pays a wound out of the bar while it
# holds, and the battle's chip says whether it does — the two read one test.
func last_rites_window() -> bool:
	return last_rites > 0 and resource_name == "Rage" and hp <= max_hp * 0.25


# ══ BATCH HZ §1d — A RUNE'S CHIPS: WHAT IS PAYING RIGHT NOW ═════════════════
#
# Set by the battle (`battle._refresh_rune_chips`), drawn here. **A RUNE CHIP IS NOT A
# STATUS AND DOES NOT LOOK LIKE ONE**: a status is something done to the hero — a
# filled chip with its letters, at the row's left (`_refresh_chips`); a rune is
# something he brought — an OUTLINED chip carrying the rune glyph the map's nameplate
# already uses, at the same row's RIGHT end. Its label is its tooltip, which says
# whether it is PAYING or only ARMED, and the outline says it at a glance: bright
# while it pays, dim while it waits on its condition. **A hero with none draws none
# and loses no space** — the root is not built at all. A click on one during
# targeting is the plate's own (`_on_plate_input`).
const RUNE_CHIP_W := 14.0
const RUNE_CHIP_PAYING := Color(0.85, 0.6, 1.0)
const RUNE_CHIP_ARMED := Color(0.42, 0.36, 0.50)
var _rune_chip_root: Node2D = null
var _rune_chip_n := 0   # BATCH IH §6 — how many the row's right end holds; the statuses stop short of them


func set_rune_chips(chips: Array) -> void:
	if _rune_chip_root != null and is_instance_valid(_rune_chip_root):
		_rune_chip_root.queue_free()
	_rune_chip_root = null
	var was := _rune_chip_n
	_rune_chip_n = 0 if chips.is_empty() or _chips_root == null else chips.size()
	if _rune_chip_n != was and _chips_root != null:
		_refresh_chips()
	if chips.is_empty() or _plate_panel == null or not is_instance_valid(_plate_panel) \
			or _chips_root == null:
		return
	_rune_chip_root = Node2D.new()
	_rune_chip_root.position = Vector2(PLATE_W - PLATE_PAD, _chips_root.position.y)
	_plate_panel.add_child(_rune_chip_root)
	var x := 0.0
	for i in range(chips.size() - 1, -1, -1):
		x -= RUNE_CHIP_W
		var chip := rune_chip(chips[i])
		chip.position = Vector2(x, 0)
		chip.gui_input.connect(_on_plate_input)
		_rune_chip_root.add_child(chip)
		x -= 2.0


# ONE BUILDER FOR A RUNE CHIP, for the plate above and the battle's crest strip, so the
# crest's one chip and a hero's own look the same and say their state the same way.
static func rune_chip(rc: Dictionary) -> Panel:
	var on := bool(rc.get("paying", false))
	var chip := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.07, 0.14, 0.95)
	sb.border_color = RUNE_CHIP_PAYING if on else RUNE_CHIP_ARMED
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	chip.add_theme_stylebox_override("panel", sb)
	chip.size = Vector2(RUNE_CHIP_W, 12)
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	chip.tooltip_text = String(rc.get("tip", ""))
	chip.set_meta("rune_chip", String(rc.get("name", "")))
	chip.set_meta("paying", on)
	var tag := Label.new()
	tag.text = String(rc.get("tag", ""))
	# BATCH IH §6 — THE MARK IS DRAWN INSIDE ITS CHIP. HZ §1d gave the glyph an 18-px line lifted 4 px
	# above the chip, measured on a label sized before it was parented — the default font's clamp,
	# not the glyph's line. Parented, the ✦ at font 8 is a 12-px line: the chip's own height. The label
	# fills its chip by anchors, because this builder returns the chip before anything parents it.
	tag.add_theme_font_size_override("font_size", 8)
	tag.add_theme_color_override("font_color", RUNE_CHIP_PAYING if on else RUNE_CHIP_ARMED)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chip.add_child(tag)
	tag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return chip


# Portrait for the initiative bar and nameplate: dedicated art when the unit
# has it, otherwise a close-up crop of the idle frame (which is mostly empty
# space around a small figure). Crop scales with frame size.
# BATCH II §0.3 — A HERO WEARS HIS CLASS SHEET's SHARED CROP, WHATEVER HIS BATTLE ART (the designer's):
# the class sprites draw the figures on the field (`battle.gd`'s `CLASS_ART`), and the faces here are still the
# one crop of the shared sheet (`Classes.class_icon`, the map card's face too).
func portrait() -> Texture2D:
	if is_hero and not is_companion and hero_key != "":
		return Classes.class_icon(hero_key)
	if portrait_path != "" and FileAccess.file_exists(portrait_path):
		return load(portrait_path)
	var src := _idle_texture as AtlasTexture
	if src == null:
		return _idle_texture
	var crop := AtlasTexture.new()
	crop.atlas = src.atlas
	var f := float(frame_size)
	crop.region = Rect2(src.region.position + Vector2(f * 0.28, f * 0.18),
		Vector2(f * 0.44, f * 0.60))
	return crop


func play_anim(anim_name: String) -> void:
	if sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name)


func return_to_idle() -> void:
	if not dead:
		sprite.play("idle")


# ---------- damage / healing ----------

# ================== BATCH CZ §1 — THE SECOND TERM'S LEDGER ==================
#
# **RAGE THAT LEFT THE BAR.** One function, called from the three sites that can
# lower a Rage hero's resource, so there is exactly one answer to "how much has
# he spent" and a fourth site added later has one obvious place to report to.
#
# WHY THIS TERM AND NOT ANOTHER. Blood Frenzy is paid in health MISSING, which
# inverts it against the whole rest of the game: every improvement to party
# survivability — better healing, better mitigation, better play — makes the
# Berserker's own passive weaker. CY measured that happening. Capping buff
# delays made mitigation cheaper to hold, the Berserker took less damage, and
# his band got SHALLOWER (12.2 -> 11.8 at rung 2) in a batch aimed at helping
# him. That will keep happening to every future batch that helps the party.
# **Rage spent is the only term genuinely under his control**, and his pool
# already moves Rage constantly — Blood Offering, Reckless Abandon, Unslaked,
# Boil Over. His own cards start feeding his own passive.
#
# IT IS THE **NET** OUT OF THE BAR, NOT THE STICKER COST, and that is what makes
# it un-farmable: Battle Shout costs 15 and hands back 5, so it books 10. A card
# that refunded itself entirely would book nothing. Snap Shot and Twin Hunt
# waive the cost outright and book nothing, which is correct — he committed no
# Rage. Every one of those cases falls out of measuring the bar rather than
# reading `ab.cost`, which is the reason it is measured that way.
#
# LAST RITES IS COUNTED AND THAT IS A JUDGEMENT CALL, recorded rather than
# buried. Its Rage leaves the bar to pay for a wound rather than to cast
# something, so it is not "spent" in the ordinary sense — but it is Rage a
# talent HE chose converts into survival, it is the one node in the game that
# already couples his two resources, and excluding it would mean the deeper he
# invests in the Fury lane the less his own passive notices.
#
# **BATCH FT — THE SAME DOOR NOW BOOKS MANA, AND CHANNEL IS THE WHOLE REASON.**
# The paragraph above is a description of a property, not of Rage: measuring the
# NET off the bar catches the waivers, the discounts, the refunds and the clamp
# at zero for MANA exactly as it does for Rage, and there are only two primary
# resources in the game (`Classes.hero_config` decides `resource_name` once,
# Rage for the Warrior and Mana for the other three, with no spec override).
#
# **TWO FIELDS AND NOT ONE, WHICH IS EM'S CHARTER APPLIED.** `rage_spent`
# holding Mana is a name that lies — the objection FO §1 raised against
# `rune_hex_threshold` — and the two meters are read by two different engines
# with two different bands. A shared field would also make Blood Frenzy's second
# term readable by a Mage, which is the failure `check_em` §2 exists to catch in
# the other direction.
#
# **AND IT STILL CANNOT SEE WHAT WAS CAST.** The only things this function looks
# at are the integer the bar moved by, the name of the bar, whether its caller
# says the booking is a CAST, and the floor. `check_ft` §1 asserts that over this
# function's own source: no `ab`, no `dmg_type`, no ability name, no school. That
# is what makes Channel element-blind BY CONSTRUCTION rather than by intention.
#
# **BATCH FU — A FREE CAST BOOKS THE FLOOR, AND ONLY A CAST DOES.** `cast` is
# true from one caller: the spend line in `_resolve`, for a resolution that is
# not a counter. It defaults to FALSE, so the other three callers — Last Rites,
# Reckless Abandon and Blood Debt's Rage-equivalent — and every suite that calls
# this door directly book exactly what they always did. **The floor names Mana:
# Blood Frenzy's ledger is not Channel's and does not move.**
func note_resource_spent(amount: int, cast := false) -> void:
	if cast and resource_name == "Mana":
		amount = maxi(amount, CHANNEL_CAST_FLOOR)
	if amount <= 0:
		return
	if resource_name == "Rage":
		rage_spent += amount
	elif resource_name == "Mana":
		mana_spent += amount


# BATCH CZ §1 — THE SECOND TERM ITSELF, in steps of the same band. Its own
# function so the sim's read-only sampler can call it without touching the
# ratchet inside `frenzy_bonus()`, which is the property CY's instrument turns
# on. Returns STEPS, not a fraction — the caller owns what a step is worth,
# because Unstoppable moves that and this term rides the same step it does.
# **BATCH FK — THE RUNE OF THE OPEN VEIN DOUBLES THIS TERM AND ONLY THIS ONE.**
# It is written here rather than at the sum in `frenzy_bonus()` because this
# function IS CZ's second term, and the sampler (`_cy_sample`) calls it directly
# — a doubling written at the sum would be invisible to the instrument that
# exists to read this term apart from the health one.
#
# **THE BAND DOES NOT GROW AND THAT IS THE WHOLE SHAPE.** `frenzy_bonus()`
# clamps the SUM at `FRENZY_MAX_STEPS`, so the rune makes him reach +40%
# SOONER and never deeper — CZ §1's explicit design decision, unchanged. A
# Berserker already at the ceiling gets nothing from it, which is correct.
func frenzy_rage_steps() -> int:
	return (rage_spent * (2 if rune_open_vein > 0 else 1)) / FRENZY_RAGE_PER_STEP


# Applies damage + Pressure. Returns what happened so battle.gd can react.
# Blood Frenzy v2 (Berserker passive): +step per full 5% of health
# missing, with a RATCHETING FLOOR — half the highest bonus reached
# this battle; the live bonus never drops below it. Returns the bonus
# as a fraction (0.14 = +14%) and ratchets as a side effect: called
# where damage is read AND after every hit taken, so a dive that gets
# healed away before his next attack still banks its floor.
func frenzy_bonus() -> float:
	var step := (2.0 + bloodrage_step_bonus + rune_bloodrage_step_bonus) / 100.0
	# BATCH CZ §1 — TWO TERMS INTO ONE BAND, AND THE BAND DOES NOT GROW.
	# The steps are SUMMED and then clamped at `FRENZY_MAX_STEPS`, which is the
	# twentieth step the health term already tops out at, so the second term can
	# only ever fill the band SOONER — never make it deeper. That is the whole
	# shape of the fix: he is being given a FLOOR a well-played party cannot take
	# away, not a higher ceiling. A Berserker already in the red gets nothing
	# from it, which is correct — at that point the identity term is paying.
	var steps: int = int((1.0 - hp / float(max_hp)) * 100.0 / 5.0) \
		+ frenzy_rage_steps()
	var current: float = mini(steps, FRENZY_MAX_STEPS) * step
	# Scar Tissue: the floor keeps 85% of the peak instead of the base share — or ALL
	# of it at 2, which is the node plus its cross-row partner Unstoppable
	# (see the Batch AJ header in talents.gd). At 100% the floor tracks the
	# peak exactly, so the bonus never falls at all.
	var keep: float = [FRENZY_FLOOR_KEEP, 0.85, 1.0][clampi(scar_tissue_ranks, 0, 2)]
	# BATCH CI — UNSLAKED. The first card in the game to read this passive's
	# floor at all, and it reads the RATCHET RATE rather than the floor itself:
	# for its window the floor captures the FULL bonus he reaches instead of
	# half. `maxf` rather than an assignment, so a Scar Tissue Berserker who
	# already keeps 100% is never quietly lowered to it — the card can only
	# ever raise what is kept.
	if has_status("unslaked"):
		keep = maxf(keep, UNSLAKED_KEEP)
	if current * keep > frenzy_floor:
		frenzy_floor = current * keep
		if scar_tissue_ranks > 0:
			_proc_log("Talent: Scar Tissue — %s's Frenzy floor scars in at +%d%%" % [
				unit_name, int(round(frenzy_floor * 100.0))])
	# BATCH CI — BOIL OVER'S RECOVERY. **NOTHING HAS WRITTEN THE STATUS SINCE HZ §2**,
	# when the card became a Rage dump and its recovery went with the per-point term;
	# the read is kept, the shape `spite_ranks` and `whole_forest` have, and what
	# follows is what it did. He received ONLY the floor for two turns
	# after the strike that cashed the live bonus. **THE RATCHET ABOVE STILL
	# RUNS AND THAT IS DELIBERATE**: the floor is untouched by the card (a dive
	# inside the window still banks its floor exactly as it would outside one),
	# which is what makes UNSLAKED pair with it — a high floor makes the
	# recovery cost small. Written as a RETURN rather than as a write to
	# `frenzy_floor`, because a card that lowered the floor would be permanent
	# where this is two turns.
	if has_status("boil_over"):
		return frenzy_floor
	return maxf(current, frenzy_floor)


# BATCH BF §1 — ONE LINE PER BREAK REDUCER, and every one of them goes through
# here. `src` is whoever's work it was: a caster's name stamped on the status
# for party-wide effects, or the unit's own name for the ones a hero does to
# himself (Bracing, Immovable). An empty `src` is NOT silently swallowed — it
# reaches the ledger's "(unattributed)" bucket, because a known gap is useful
# and a silent one isn't (the `_contrib_name` rule).
#
# HERO-SIDE ONLY. Break refused on an ENEMY is not the party's work, and
# crediting it would put an enemy's Constitution in a hero's column.
func _credit_bd(cut: int, term: String, src: String) -> void:
	if cut > 0 and is_hero and credit_cb.is_valid():
		credit_cb.call(src, cut, term, self)


# BATCH GO — COVENANT'S SPLIT, AT BOTH DAMAGE DOORS. Half of what reaches this
# body is handed to the body it is bound to; the battle bills it and returns what
# landed, and only that is taken off here. A body whose guard is up is RECEIVING a
# half and never splits it again.
func _covenant_split(amount: int) -> int:
	if amount <= 1 or _covenant_guard or covenant_partner() == null \
			or not covenant_cb.is_valid():
		return amount
	var half := int(amount * Classes.COVENANT_SHARE)
	if half <= 0:
		return amount
	var moved: int = int(covenant_cb.call(self, half))
	if moved > 0:
		float_text("Oath -%d" % moved, Color(0.95, 0.82, 0.55))
	return amount - moved


# BATCH GO — SIPHON. Damage the Mage takes costs Mana first, at
# `SIPHON_MANA_PER_POINT` a point, and whatever the Mana cannot cover REACHES
# HEALTH — nothing is refused. At zero Mana the whole blow lands. **IT IS NOT MANA
# SPENT**: Conversion, the shape it copies, books nothing to the spend ledger, so
# Channel does not build off a blow the Mage paid for.
func _siphon_pay(amount: int) -> int:
	if amount <= 0 or not has_engine("siphon") or resource_name != "Mana" or resource <= 0:
		return amount
	var rate: int = maxi(Classes.SIPHON_MANA_PER_POINT, 1)
	var covered: int = mini(amount, resource / rate)
	if covered <= 0:
		return amount
	resource -= covered * rate
	float_text("-%d Mana" % (covered * rate), Color(0.5, 0.7, 1.0))
	_proc_log("Rune of the Leech (core) — %s pays %d of the damage in Mana" % [unit_name, covered])
	refresh_bars()
	return amount - covered


# BATCH JB §2d — POROUS, AT THE ONE LINE A BARRIER ABSORBS AT. It reads here rather than where a barrier is laid because several
# sites lay one and Layered Faith and Abundance add to what stands, so a cut at the lay would shave the held half again, and the
# recast gate reads face values: a face value spends faster here, and is the same number everywhere else. Returns what it took off the blow.
func _barrier_absorb(s: Dictionary, amount: int) -> int:
	if mod_barrier_mult >= 1.0:
		var whole: int = mini(s.power, amount)
		s.power -= whole
		return whole
	var holds := maxi(int(ceil(s.power * mod_barrier_mult)), 1)
	var absorbed: int = mini(holds, amount)
	s.power = 0 if absorbed >= holds else s.power - int(ceil(absorbed / mod_barrier_mult))
	return absorbed


func take_hit(amount: int, pressure_add: int) -> Dictionary:
	# BATCH HF — VOW OF SILENCE, first: a blow its source may not deal is not
	# dealt, so nothing below it — a barrier's absorb, One Soul's split, the
	# Unbroken Watch flag — ever sees it. The Break damage rides `pressure_add`
	# and is untouched (the rune says damage, and Break damage is its own word).
	if amount > 0 and deal_gate_cb.is_valid():
		amount = int(deal_gate_cb.call(self, amount))
	# BATCH KE §1 — ROOTBOUND, below the gate and above everything else this door does (`_rootbound_cut`).
	amount = _rootbound_cut(amount)
	if amount > 0:
		damaged_since_turn = true  # Unbroken Watch bookkeeping
	# One Soul (Beastmaster capstone): a wound to ANY member of the bond
	# divides across EVERY LIVING member of it. BATCH AY §1 decided this
	# explicitly rather than letting The Pack decide it by accident — with two
	# beasts the bond is three bodies and each takes a third, not a half. The
	# guard is set on the RECEIVER before the recursive call, so a mate can
	# never re-split the share it is being handed.
	if amount > 1 and not _soul_guard and not dead and not soul_bond.is_empty():
		var mates: Array = soul_bond.filter(func(m): return m != self \
			and is_instance_valid(m) and not m.dead)
		if not mates.is_empty():
			var shared: int = amount / (mates.size() + 1)
			if shared > 0:
				amount -= shared * mates.size()
				for mate in mates:
					mate._soul_guard = true
					mate.take_hit(shared, 0)
					mate._soul_guard = false
				float_text("Soul-split", Color(0.75, 0.6, 0.95))
				_proc_log("One Soul: %s shares %d of the wound with %s" % [
					unit_name, shared, ", ".join(
						mates.map(func(m): return m.unit_name))])
	# Barrier absorbs damage (not Pressure) before HP is touched. Divine
	# Shield barriers carry talent riders: Blessed Barrier (absorbs heal),
	# Sacred Covenant (lethal saves reward), Afterglow (heal on break).
	for s in statuses:
		if s.id == "barrier" and s.power > 0:
			var would_have_died := amount >= hp
			var absorbed := _barrier_absorb(s, amount)
			amount -= absorbed
			# BATCH HF — DETONATING WARD books what the ward eats while it is
			# armed; the battle spends the total when the barrier breaks
			# (`barrier_broken_cb`, below) or ends (`status_expired_cb`).
			if ward_det_armed:
				ward_det_absorbed += absorbed
			float_text("Absorbed %d" % absorbed, Color(0.4, 0.85, 0.95))
			var bb_pct := float(s.get("blessed_pct", 0.0))
			if bb_pct > 0.0 and absorbed > 0:
				var bb_heal := maxi(int(round(absorbed * bb_pct)), 1)
				# BATCH BC §1: the return was being DISCARDED, so a heal into a
				# full bar read the same as one into an empty one — and neither
				# reached the ledger at all. Both fixed here.
				var bb_got := heal_amount(bb_heal)
				float_text("+%d" % bb_got, Color(0.4, 0.9, 0.45))
				if bb_got > 0 and credit_cb.is_valid():
					credit_cb.call(String(s.get("src", "")), bb_got, "blessed", self)
				_proc_log("Talent: Blessed Barrier — %s converts %d absorbed into healing" % [
					unit_name, bb_got])
			# Conviction: only Divine Shield absorbs build Faith.
			if absorbed > 0 and s.get("divine", false) \
					and shield_absorbed_cb.is_valid():
				shield_absorbed_cb.call(self)
			# Batch W: the absorb is prevented damage — report it with the
			# caster stamped on the barrier ("" lands in the unattributed
			# bucket battle-side).
			# BATCH BC §1 carries the `divine` flag through, because "prevented"
			# pools every barrier in the game — Holy's Blessed Vestments ward
			# included — and the decomposition needs DIVINE SHIELD'S absorbs
			# alone. Read off the same flag the Faith trigger reads, one line up,
			# so the two can never disagree about what a Divine Shield is.
			if absorbed > 0 and prevented_cb.is_valid():
				prevented_cb.call(String(s.get("src", "")), absorbed, self,
					bool(s.get("divine", false)))
			if would_have_died and amount < hp and lethal_saved_cb.is_valid():
				lethal_saved_cb.call(self)
			if s.power <= 0:
				var glow := int(s.get("afterglow", 0))
				# Unyielding Aegis: the breaking shield re-forms once per
				# cast at a share of its original strength (Afterglow still
				# fires — the shield DID break).
				var reform_pct := float(s.get("unyielding_pct", 0.0))
				if reform_pct > 0.0:
					s.power = maxi(int(round(int(s.get("original", 0)) * reform_pct)), 1)
					s["unyielding_pct"] = 0.0
					float_text("Re-formed %d" % s.power, Color(0.4, 0.85, 0.95))
					_proc_log("Talent: Unyielding Aegis — %s's shield re-forms at %d" % [
						unit_name, s.power])
				else:
					var broke_stat: Dictionary = s.duplicate()
					remove_status("barrier")
					# BATCH CE — MANTLE passes here and only here. The status is
					# handed over as a COPY because `remove_status` has already
					# taken the live one, and the battle side needs the riders
					# (whose mantle it was, how many passes are left) to lay the
					# next shield with them.
					if barrier_broken_cb.is_valid():
						barrier_broken_cb.call(self, broke_stat)
				if glow > 0:
					var glow_got := heal_amount(glow)
					float_text("+%d" % glow_got, Color(0.95, 0.9, 0.6))
					if glow_got > 0 and credit_cb.is_valid():
						credit_cb.call(String(s.get("src", "")), glow_got,
							"afterglow", self)
					_proc_log("Talent: Afterglow — the breaking shield mends %s for %d" % [
						unit_name, glow_got])
			break
	# BATCH BO §5 — VOW OF SUFFERING (Devout). HALF the damage this ally takes
	# is redirected to the Devout for 3 turns. It sits DIRECTLY BELOW THE
	# BARRIER BLOCK and that position is load-bearing: a Divine Shield is the
	# Devout's own work and must eat first, so the vow relocates half of what
	# GETS THROUGH rather than half of what was aimed. Above the barrier it
	# would bill him for damage the shield was about to absorb — he would pay
	# twice for the same hit.
	#
	# `vow_cb` returns the share it managed to bill (0 when the Devout is gone
	# or already dead), and only THAT is subtracted here — a relocation that
	# never landed must not also vanish from the ally.
	if amount > 1 and has_status("vow") and vow_cb.is_valid():
		var share: int = int(vow_cb.call(self, amount / VOW_OF_SUFFERING_SHARE))
		if share > 0:
			amount -= share
			float_text("Vow -%d" % share, Color(0.98, 0.85, 0.45))
	# BATCH GO — COVENANT. The bound pair splits what GETS THROUGH, beside the Vow
	# and for the Vow's reason: a barrier is this body's own and eats first. The
	# half is billed battle-side and only what landed there is taken off here — a
	# relocation that never landed must not also vanish. `_covenant_guard` is set
	# on the RECEIVER, so a shared half is never shared back (One Soul's rule).
	# Break stays on the struck body, as Unity's does.
	amount = _covenant_split(amount)
	# BATCH BM §2 — LAST RITES (Berserker, Fury row 8). Below a quarter health
	# the Rage the lane spends seven rows filling starts paying for the damage
	# the lane spends seven rows inviting: 1 Rage a point, and health is only
	# billed once the tank is dry. It sits ABOVE Conversion because the two
	# are the same shape through different resources and the Berserker holds
	# neither the other's field nor the other's resource_name.
	if amount > 0 and last_rites_window():
		var paid := mini(int(round(amount * last_rites)), resource)
		if paid > 0:
			amount -= paid / maxi(last_rites, 1)
			resource -= paid
			note_resource_spent(paid)  # BATCH CZ §1 — it left the bar
			float_text("-%d Rage" % paid, Color(0.9, 0.35, 0.3))
			_proc_log("Talent: Pay a Lethal Hit out of Your Resource Pool — %s pays %d of the wound in Rage" % [
				unit_name, paid])
	# BATCH GO — SIPHON: the Mage's damage is paid from his Mana first. Beside
	# Conversion because it is Conversion's shape at every point of the hit.
	amount = _siphon_pay(amount)
	# Conversion (Arcanist talent): part of the pain bleeds off as Mana.
	# ADDITIVE — the counter is percentage POINTS of the hit (Batch AT).
	if conversion_ranks > 0 and resource_name == "Mana" and amount > 0:
		var converted := mini(int(round(amount * 0.01 * conversion_ranks)), resource)
		if converted > 0:
			amount -= converted
			resource -= converted
			float_text("-%d Mana" % converted, Color(0.5, 0.7, 1.0))
			_proc_log("Talent: Pay a Lethal Hit out of Your Resource Pool — %s pays %d of the hit in Mana" % [
				unit_name, converted])
	# Stable Alignment (Arcanist talent): one attack can only cut so deep.
	# ADDITIVE — the counter IS the cap as a % of max health (Batch AT).
	if stable_ranks > 0 and amount > 0:
		var stable_cap := maxi(int(round(max_hp * 0.01 * stable_ranks)), 1)
		if amount > stable_cap:
			float_text("ALIGNED -%d" % (amount - stable_cap), Color(0.75, 0.7, 0.95))
			_proc_log("Talent: Stable Alignment — the hit is capped at %d (%d%% max HP)" % [
				stable_cap, stable_ranks])
			amount = stable_cap
	# EVENT HORIZON (Arcanist capstone, Batch AT): the reward for escalating is
	# that escalating stops killing you. Deep enough into Runaway Resonance, no
	# SINGLE attack can put him down — it leaves him on 1. Deliberately sits
	# AFTER Stable Alignment (a capped hit is what it is asked to survive) and
	# before the subtraction, so nothing downstream sees a lethal number.
	if event_horizon > 0 and second_resource >= event_horizon \
			and amount > 0 and amount >= hp:
		amount = maxi(hp - 1, 0)
		float_text("EVENT HORIZON", Color(0.85, 0.55, 1.0))
		_proc_log("Talent: Event Horizon — %s cannot be reduced below 1 health" % unit_name)
	# KILN-FORGED (Pyromancer, Inferno row 6 — BATCH BS §3). Deliberately built
	# on Event Horizon's shape rather than on the four DEATH-REFUSALS below the
	# subtraction: the promise is that no SINGLE HIT reduces him below 1, so it
	# belongs above the subtraction where nothing downstream ever sees a lethal
	# number. That also makes it honest about what it is NOT — a Burn tick is
	# not a hit, and `take_tick_damage` deliberately carries no copy of this.
	# THE GATE IS THE BOARD, not a stat: it holds only while THREE OR MORE
	# enemies are Burning, so the lane's own work is what keeps him standing.
	if kiln_forged_at > 0 and amount > 0 and amount >= hp \
			and burning_foes_cb.is_valid() \
			and int(burning_foes_cb.call()) >= kiln_forged_at:
		amount = maxi(hp - 1, 0)
		float_text("KILN-FORGED", Color(1.0, 0.6, 0.3))
		_proc_log("Talent: Kiln-Forged — %s is fired hard and cannot fall (1 HP)" % unit_name)
	# BATCH BV — BLOODBOND (Beastmaster draft). It sits with Event Horizon and
	# Kiln-Forged rather than with the death-refusals below the subtraction, and
	# the position is the promise: "damage that would reduce his companion below
	# 1 is REFUSED", so nothing downstream may ever see a lethal number. Below
	# the barrier and One Soul for the Vow's reason — it relocates half of what
	# GOT THROUGH, never half of what was aimed.
	#
	# THE CALLBACK DECIDES, NOT THIS LINE. It bills the hunter half the blow and
	# spends the guard battle-side, and it returns false when there is nothing to
	# bill (the hunter is gone, or already dead) — a relocation that never landed
	# must not also refuse the wound.
	if is_companion and amount > 0 and amount >= hp and bloodbond_cb.is_valid():
		if bool(bloodbond_cb.call(self, amount)):
			amount = maxi(hp - 1, 0)
			float_text("BLOODBOND", Color(0.85, 0.30, 0.35))
	# BATCH DS — BEAR THE BRUNT, IMMEDIATELY BELOW BLOODBOND AND FOR ITS REASONS.
	# Same position for the same promise ("the blow that would fell him is
	# REFUSED", so nothing downstream may ever see a lethal number), same
	# callback-decides rule, same "a relocation that never landed must not also
	# refuse the wound".
	#
	# THE TWO CANNOT BOTH FIRE ON ONE BLOW AND THE GUARD IS THE `is_companion`
	# TEST EACH ALREADY CARRIES: a body is a companion or it is not. The other
	# direction is loop-proof at the battle side instead — both callbacks pay
	# through `take_tick_damage`, which never re-enters this function.
	if not is_companion and amount > 0 and amount >= hp and brunt_cb.is_valid():
		if bool(brunt_cb.call(self, amount)):
			amount = maxi(hp - 1, 0)
			float_text("BEAR THE BRUNT", Color(0.80, 0.55, 0.30))
	# BATCH CG §1 — VESPERS (Holy draft, tranche 3, replacing Observance). THE
	# BLOW THAT WOULD CROSS THE WINDOW IS THE ONE IT CATCHES, and its position is
	# the whole card: it sits ABOVE the subtraction and therefore above
	# `_check_below_half`, so an ally the ward keeps on the right side of the line
	# NEVER CROSSES — and HOLY EARNS NO MERCY FOR A CROSSING THAT NEVER HAPPENED.
	# That clause is not written anywhere; it falls out of standing here. Moving
	# this below the subtraction would leave the card working and quietly hand her
	# the stack anyway, which is the one way to make its price disappear.
	#
	# IT READS `mercy_threshold` RATHER THAN A LITERAL HALF for the same reason:
	# GUARDIAN ANGEL moves the Mercy line to 65%, and a ward watching a different
	# line from the generator would make the trade false in exactly the build
	# that cares most about it.
	#
	# ONE-SHOT — it is REMOVED as it fires ("or until it fires"), so a blow bigger
	# than the absorb still crosses, still pays her the Mercy, and still spends
	# the ward. A PARTIAL CATCH IS A REAL OUTCOME, not a failure state.
	#
	# NO COPY IN `take_tick_damage`, DELIBERATELY: the card says "the next BLOW",
	# and BS's Kiln-Forged set the precedent this file already follows — a Burn
	# tick is not a hit.
	if amount > 0 and has_status("vespers") \
			and hp > max_hp * mercy_threshold \
			and hp - amount <= max_hp * mercy_threshold:
		var vs_caught := mini(maxi(status_power("vespers"), 1), amount)
		amount -= vs_caught
		remove_status("vespers")
		float_text("VESPERS -%d" % vs_caught, Color(0.98, 0.80, 0.50))
		_proc_log("Vespers — the evening office catches %d of the blow on %s" % [
			vs_caught, unit_name])
	var was_above_half := hp > max_hp * 0.5
	var was_above_quarter := hp > max_hp * 0.25
	var was_below_deathwish := hp < max_hp * 0.35
	var was_above_mercy := hp > max_hp * mercy_threshold
	# BATCH BL §2: the health this hit landed against, captured before the
	# subtraction — the killing-blow line's whole point ("I was at 40 and it hit
	# for 52") and the one number no later scope can recover.
	var hp_before := hp
	hp = maxi(hp - amount, 0)
	_check_below_half(was_above_mercy)
	# BATCH FK — THE GLASS CELL SHATTERS HERE, beside the Mercy line and for the
	# same reason it is here: this is where damage has LANDED, and the rune's
	# promise is "breaks on any damage" — an ally's cleave, a stray AoE and a
	# DoT tick all have to spend it, or the TRADEOFF is not one. The battle
	# owns the release (a hold is turn-order state); this only says when.
	if glass_hold and amount > 0 and glass_cb.is_valid():
		glass_hold = false
		glass_cb.call(self)
	# Hold the Line: the party cannot die while the blessing holds.
	if hp == 0 and has_status("undying"):
		hp = 1
		float_text("HELD THE LINE", Color(0.95, 0.85, 0.4))
	# Undying Rage (capstone): once per battle, death itself is refused —
	# the killing hit ends the rage at 1 HP.
	if hp == 0 and undying_rage > 0 and not undying_rage_used:
		undying_rage_used = true
		hp = 1
		float_text("UNDYING RAGE", Color(0.95, 0.25, 0.2), true)
		_proc_log("Talent: Undying Rage — %s refuses to die (1 HP; the rage ends)" % unit_name)
	_ashes_guard()
	_holy_reversal()
	_fight_ward()
	# BATCH BL §2 — BOOKED BELOW ALL FOUR DEATH-REFUSALS (Hold the Line, Undying
	# Rage, Ashes of Al'ar, Intercession/Martyrdom), never above them. Above,
	# the delta would count health the hero got straight back, and a refused
	# death would be filed as a killing blow — the recap would name a hit that
	# killed nobody as the thing that killed you.
	var lost := _report_taken(amount, hp_before)
	if resource_name == "Rage":
		resource = mini(resource + 10, max_resource)
	# Enraged (talent): dropping below half HP grants a stacking damage buff,
	# shown as a chip that tracks the current bonus.
	if enraged_ranks > 0 and was_above_half and hp <= max_hp * 0.5 and hp > 0:
		enraged_stacks = mini(enraged_stacks + 1, 3)
		enraged_timer = 5
		var enr_pct := 12 * enraged_ranks * enraged_stacks
		var enr_desc := "Enraged: +12%% damage per stack, gained\nby dropping below half health\n(max 3 stacks). Currently +%d%% (x%d)." % [
			enr_pct, enraged_stacks]
		if update_display_chip("enraged", "+%d%%" % enr_pct, enr_desc, -1, 5):
			float_text("ENRAGED x%d" % enraged_stacks, Color(0.9, 0.35, 0.3))
		else:
			set_display_chip("enraged", "Enraged", "+%d%%" % enr_pct,
				Color(0.9, 0.35, 0.3), enr_desc, 0, 5)
		_proc_log("Talent: Enraged — %s rages (+%d%% damage, stack %d)" % [
			unit_name, enr_pct, enraged_stacks])
	# Unrelenting Assault (talent): dropping below 25% HP grants Constitution
	# for 3 turns (at most once every 5 turns).
	if unrelenting_ranks > 0 and was_above_quarter and hp <= max_hp * 0.25 \
			and hp > 0 and unrelenting_cd == 0:
		var con_gain := 40 * unrelenting_ranks
		constitution += con_gain
		unrelenting_cd = 5
		add_status("unrelenting", "Unrelenting Assault", "+%d" % con_gain,
			Color(0.7, 0.8, 0.95), 3,
			"Unrelenting Assault: +%d Constitution for\n3 turns (gained by dropping below 25%%\nhealth; at most once every 5 turns)." % con_gain,
			con_gain)
		float_text("+%d Constitution" % con_gain, Color(0.7, 0.8, 0.95))
		_proc_log("Talent: Unrelenting Assault — %s gains +%d Constitution (%s)" % [
			unit_name, con_gain, turns_words(laid_turns(3))])
	# Second Wind (talent): the first dive below 25% each battle becomes
	# a turn, not just a scare.
	if second_wind > 0 and not second_wind_used and was_above_quarter \
			and hp <= max_hp * 0.25 and hp > 0:
		second_wind_used = true
		resource = mini(resource + 60, max_resource)
		# Batch AJ: the node buys a whole TURN back, so the cooldowns go with
		# the Rage. Clearing the dict is the same thing the debug restore
		# does — nothing else on the unit tracks a cooldown.
		var sw_cleared := cooldowns.size()
		cooldowns.clear()
		float_text("SECOND WIND +60 Rage", Color(1.0, 0.5, 0.4))
		_proc_log("Talent: Second Wind — %s surges back (+60 Rage, %d cooldown%s cleared)" % [
			unit_name, sw_cleared, "" if sw_cleared == 1 else "s"])
	# Deathwish (talent): crossing under 35% health, the edge sharpens.
	if deathwish_ranks > 0 and not was_below_deathwish \
			and hp < max_hp * 0.35 and hp > 0:
		float_text("DEATHWISH +%d%%" % (25 * deathwish_ranks), Color(0.9, 0.3, 0.3))
		_proc_log("Talent: Deathwish — %s deals +%d%% damage below 35%% health" % [
			unit_name, 25 * deathwish_ranks])
	# Mana Shield: half the pain flows back as Mana.
	if has_status("mana_shield") and resource_name == "Mana" and amount > 0:
		var converted := maxi(int(amount * 0.5), 1)
		resource = mini(resource + converted, max_resource)
		float_text("+%d Mana" % converted, Color(0.5, 0.7, 1.0))
	# Constitution: break resistance (100 = neutral; higher takes less Pressure).
	# Bracing (Swordmaster talent): the raised guard is harder to Break.
	#
	# BATCH BF §1 — EVERY LINE FROM HERE DOWN THAT LOWERS `pressure_add` NOW SAYS
	# SO, through `_credit_bd` and the single door it reaches in battle.gd. Until
	# this batch exactly ONE of them did (Devoutness), so a Warden holding the
	# line and a Devout raising the Bulwark both measured zero. THE ARITHMETIC IS
	# UNTOUCHED: every credit reads a delta either side of a line that already
	# existed. Two classes are deliberately NOT booked and the reasons differ —
	#   base Constitution: a stat block is not a contribution, the same rule that
	#     keeps base armor and resists out of `prev_hero_`. BRACING *is* booked,
	#     because a stance a talent bought is exactly what the damage side counts.
	#   `mod_bd_mult` / `mod_no_break`: run modifiers. Nobody in the party did
	#     that, and a contribution ledger that credits the weather is worthless.
	var eff_con := constitution + ((30 * bracing_ranks) if stance == "defensive" else 0)
	# BATCH BM §2 — WINTER'S DEPTH (Cryomancer, Winter row 8) and SUNDER SHOT
	# (Sharpshooter, Penetration row 8). BOTH thin the DIVISOR rather than
	# adding to the numerator, because Break resistance is what each node
	# converts its lane's currency into: Chilled stacks for one, armor
	# penetration for the other. `winters_depth` / `sunder_shot` are STAMPED
	# ON THIS UNIT at the strike site (they belong to the attacker, and only
	# battle.gd can see who that is), so this stays a pure unit-side read.
	if winters_depth > 0 or sunder_shot > 0:
		var thin := 0.01 * float(winters_depth + sunder_shot)
		eff_con = maxf(eff_con * (1.0 - minf(thin, 0.75)), 10.0)
	var bd_raw := pressure_add
	pressure_add = int(round(pressure_add * 100.0 / maxf(eff_con, 1.0)))
	# BATCH CE — BREAKING DARKNESS (Occultist draft, tranche 3; it was ANATHEMA
	# until Batch CG §3, and the amplifier came down 50% -> 25% with the name):
	# ONE OF THE TWO PLACES THE BREAK A BODY TAKES IS AMPLIFIED — Overheated,
	# below, is the other, a body's own (KR); You Break Harder raises what a hero
	# deals, before this door. Every other line in this block REDUCES it, and
	# that asymmetry is exactly why the card exists — the Madness lane is gated
	# on Broken and nothing in the game had made a Break meter fill faster.
	#
	# IT SITS ABOVE THE REDUCERS DELIBERATELY. Bulwark still refuses the whole of
	# it, Devoutness still cuts its share and Ironclad still caps the meter at
	# 99 — the amplifier raises the number those then act on, which is the honest
	# reading of "every source lands 25% harder" and keeps every defence in the
	# game answering it.
	#
	# IT IS NOT BOOKED THROUGH `_credit_bd`: that ledger is Break REFUSED OR
	# REDUCED (BF §1), and an increase is neither of those things.
	if pressure_add > 0 and has_status("breaking_darkness"):
		pressure_add += int(round(pressure_add
			* maxi(status_power("breaking_darkness"), 1) / 100.0))
	# BATCH KR — OVERHEATED (the Ash-Wrought Tyrant's question, the designer's *Break the Verdict*): while this body's
	# declared move carries `overheat`, the Break damage that reaches it lands that share harder — after Constitution and
	# after Breaking Darkness (the two compound, each rounded where it is applied), above every reducer, so Muffled and
	# Deadened still answer it (Overpressure, a field nothing writes, would read the raised figure). It is not booked through
	# `_credit_bd` (an increase, as Breaking Darkness's).
	var oh_share := overheat_share()
	if pressure_add > 0 and oh_share > 0.0:
		pressure_add += int(round(pressure_add * oh_share))
	if bracing_ranks > 0 and stance == "defensive":
		# What the same hit would have cost at his UNBRACED Constitution: the
		# node's whole effect is the gap between the two divisors.
		_credit_bd(int(round(bd_raw * 100.0 / maxf(constitution, 1.0))) - pressure_add,
			"bd_bracing", unit_name)
	if has_status("ward"):
		var wd_was := pressure_add
		pressure_add = int(pressure_add * 0.5)
		_credit_bd(wd_was - pressure_add, "bd_ward",
			String(get_status("ward").get("src_name", "")))
	# Devoutness (talent, ex-Devotion Aura): power carries the % cut.
	if has_status("devotion"):
		# BATCH BC §1: the Break points this removes are NOT damage, so they
		# have never belonged in `prev_hero_` and were never counted anywhere
		# at all. They get their own term and their own units.
		var dvn_was := pressure_add
		pressure_add = int(pressure_add * (1.0 - status_power("devotion") / 100.0))
		_credit_bd(dvn_was - pressure_add, "devoutness_break",
			String(get_status("devotion").get("src_name", "")))
	# Hold the Line: the status carries its own cut, so the UPGRADED cast
	# (the capstone landing on an already-earned copy) is 80% rather than
	# 50% without a second status or a second read site here. Power 0 on a
	# pre-AL save's status falls back to the base 50.
	if has_status("hold_bd"):
		# Integer arithmetic on purpose: a float 1.0 - 80/100.0 lands at
		# 0.19999999 and an 80% cut on 100 Break would read 19, not 20.
		var hl_cut := maxi(status_power("hold_bd"), 50)
		var hl_was := pressure_add
		pressure_add = pressure_add * (100 - hl_cut) / 100
		_credit_bd(hl_was - pressure_add, "bd_hold_line",
			String(get_status("hold_bd").get("src_name", "")))
	# Muffled (Batch AQ): every meter fills slowly. Integer percent, for the
	# same reason its neighbour above is — and unguarded, because x100/100 on
	# an int is the identity, so the no-modifier path stays byte for byte.
	pressure_add = pressure_add * mod_bd_mult / 100
	# Bulwark of Fortitude: NO Break damage while the stand holds.
	if has_status("bulwark"):
		_credit_bd(pressure_add, "bd_bulwark",
			String(get_status("bulwark").get("src_name", "")))
		pressure_add = 0
	# Deadened (Batch AQ): the Break meter does nothing this fight. It zeroes
	# the same number `immovable` does, one line below, but through its OWN
	# field — Immovable logs a Warden capstone proc, and a modifier claiming to
	# be somebody's capstone is a lying log.
	if mod_no_break:
		pressure_add = 0
	# Immovable (Warden capstone): he cannot be Broken, ever.
	if immovable > 0 and pressure_add > 0:
		if not immovable_noted:
			immovable_noted = true
			_proc_log("Capstone: Immovable — %s cannot be Broken" % unit_name)
		_credit_bd(pressure_add, "bd_immovable", unit_name)
		pressure_add = 0
	# BATCH BM §2 — OVERPRESSURE (Swordmaster, Breaker row 8). Break dealt
	# into a full meter, or into an already-Broken enemy, is pure waste today.
	# The overflow lands as damage instead. Read BEFORE the meter is written,
	# because after it the excess is gone.
	if overpressure > 0 and pressure_add > 0 and not is_hero:
		var wasted := pressure_add if broken \
			else maxi(pressure + pressure_add - stability, 0)
		if wasted > 0:
			amount += int(round(wasted * overpressure / 100.0))
			float_text("OVERPRESSURE", Color(0.85, 0.7, 0.35))
	var just_broke := false
	var applied_bd := 0
	# BATCH JD §3 — A BODY ALREADY DOWN TAKES NO BREAK. `revive` does not clear `broken`, so a Break laid on a corpse
	# would rise with him; `_die()`'s second pass used to sweep it, and `_die()` runs once a body now.
	if not broken and not dead:
		applied_bd = pressure_add
		pressure += pressure_add
		# BATCH BR — IRONCLAD IS A CAP, NOT AN IMMUNITY, AND THIS LINE IS THE
		# WHOLE DECISION. The meter fills to `stability - 1` — 99 — and stops.
		# Pressure still ACCUMULATES; it simply cannot cross, so the moment the
		# status lapses he is sitting one hit from Broken and the enemy's three
		# turns of Break work are DEFERRED rather than erased.
		#
		# DO NOT REWRITE IT AS "the meter cannot fill" (zeroing `pressure_add`
		# up in the reducer block with Bulwark and Immovable) OR AS "Broken is
		# refused" (a guard on the `broken = true` line). Both read identically
		# in a short test and NEITHER leaves him at 99 afterwards — the first
		# throws the pressure away, the second lets the meter sit at 100 and
		# break on the very next point. The clamp is placed here, BELOW the
		# meter write and ABOVE the threshold, because that is the only
		# position where the pressure is both counted and refused.
		if has_status("ironclad") and pressure >= stability:
			applied_bd = maxi(applied_bd - (pressure - (stability - 1)), 0)
			pressure = stability - 1
		if pressure >= stability:
			broken = true
			broken_pending = true
			pressure = stability
			just_broke = true
			modulate = Color(0.85, 0.6, 1.0)
			add_status("broken", "BROKEN", "B", Color(0.8, 0.4, 1.0), 1,
				"Loses next turn. -30% armor, no Block or parry.")
			# feat/shared-mechanics — the Break counted where it is written, the size it started at kept (escalation).
			if not is_hero:
				if times_broken == 0:
					break_base = stability
				times_broken += 1
			# BATCH KJ — a Break ends a guard (the designer's pick: Breaking the guard is how it is played around).
			if has_status("guarding"):
				remove_status("guarding", "a Break")
			# BATCH LB — the Break reported, once, here where it is written.
			if broke_cb.is_valid():
				broke_cb.call(self)
	if hp <= 0:
		_die()
	elif not just_broke:
		play_anim("hurt")
	# Blood Frenzy v2: every hit taken banks its floor immediately.
	if has_engine("bloodrage") and not dead:
		frenzy_bonus()
	refresh_bars()
	return {"died": dead, "broke": just_broke, "bd": applied_bd, "lost": lost}


# Damage from DoT effects (Burn). No Pressure, no hurt animation. Returns true on death.
# BATCH BL §2 — the one report, called from BOTH subtraction sites with the
# health actually removed. It reports the DELTA rather than the argument: a hit
# for 52 into a hero on 40 is 40 points of damage taken, and booking 52 would
# make the taken column disagree with the health bar. `hp_before` is passed
# through unchanged because the killing-blow line wants what the hit landed
# against, not what survived it.
# feat/mender-core — and it hands back the health it reported, which `take_hit` returns as `lost`.
func _report_taken(amount: int, hp_before: int) -> int:
	if amount <= 0:
		return 0
	var lost := hp_before - hp
	if lost <= 0:
		return 0
	# BATCH BO §5 — SECOND WIND's ledger rides the ONE door BL already built,
	# so it books the health actually removed, below every death refusal, and a
	# future damage source cannot forget to report to it. BOUNDED TO TWO KEYS:
	# the ability reads two turns and nothing else reads it at all, so anything
	# older is deleted rather than accumulated (a 90-round stalemate must not
	# grow a dictionary nobody reads).
	dmg_by_turn[battle_turn] = int(dmg_by_turn.get(battle_turn, 0)) + lost
	for stale in dmg_by_turn.keys():
		if int(stale) < battle_turn - (SECOND_WIND_WINDOW_TURNS - 1):
			dmg_by_turn.erase(stale)
	# BATCH BR — BATTLE TRANCE's accumulator rides the SAME one door, for the
	# same reason: a future damage source cannot forget to report to it, and it
	# books health actually removed rather than damage aimed. It is unbounded
	# only between two of his turns; battle.gd zeroes it at every tick.
	trance_taken += lost
	# BATCH FT — MOMENTUM'S TAKEN HALF rides the SAME one door for the same two
	# reasons: a future damage source cannot forget to report to it, and it
	# books health actually removed rather than damage aimed. It is its own
	# accumulator rather than a read of `trance_taken` above because that one is
	# CONSUMED — battle.gd zeroes it at every tick of the Trance — and a second
	# reader of a consumed field reads zeros it did not earn.
	momentum_taken += lost
	# BATCH JJ §2 — AND WHAT THE BLOW SPENT PAST THE BODY's LAST: what it carried less what it removed, when it left the
	# body at zero below every death refusal. The battle's Malice fills by it (`_malice_on_damage`); nothing else reads it.
	var past_last := maxi(amount - lost, 0) if hp <= 0 else 0
	if damage_taken_cb.is_valid():
		damage_taken_cb.call(self, lost, hp_before, past_last)
	return lost


# The damage this unit has taken across the CURRENT turn and the one before
# it — Second Wind's whole subject, and its own function so a test can read it
# without driving a heal.
func damage_taken_recent() -> int:
	var total := 0
	for key in dmg_by_turn:
		if int(key) >= battle_turn - (SECOND_WIND_WINDOW_TURNS - 1):
			total += int(dmg_by_turn[key])
	return total


# BATCH BU — REPRISAL's subject: the healing this unit has LANDED across the
# current turn and the one before it. Written by battle.gd's `_book_healing`
# (the one credit door, so every heal her kit produces reaches it and a heal
# added later cannot forget) and its own function for `damage_taken_recent`'s
# reason — a test can read it without driving a cast.
func healing_done_recent() -> int:
	var total := 0
	for key in heal_by_turn:
		if int(key) >= battle_turn - (REPRISAL_WINDOW_TURNS - 1):
			total += int(heal_by_turn[key])
	return total


# BATCH BU — TRANSFERENCE (Occultist). The ONE place a Ruin pile is MOVED rather
# than GAINED, on `set_chilled_stacks`'s precedent directly above, and the reason
# it exists at all is that `battle._gain_ruin` arms the detonation threshold on
# every stack it adds. Stacks that were already earned once must not arm it a
# second time simply for changing bodies, so relocation cannot go through the
# gain path — the same argument that keeps Cryoclasm out of `_hold_release`.
# `n <= 0` REMOVES the mark outright, which is what empties the source.
func set_ruin_stacks(n: int) -> void:
	if n <= 0:
		remove_status("ruin")
		return
	# BATCH KZ — THE RUIN IS FOUND WHERE IT STANDS, INSIDE A RECKONING TOO (FOUND AT HS: this walked the top level only, so
	# Transference onto a body whose Ruin a Reckoning holds would have set it nowhere) — `set_chilled_stacks`' shape.
	var rs: Dictionary = _find_status("ruin")
	if rs.is_empty():
		return
	rs.stacks = n
	rs.short = "R%d" % n
	_refresh_chips()


# BATCH KE §1 — ROOTBOUND's CUT, IN THE TWO DOORS (`take_hit`, `take_tick_damage`), right below the deal gate and above
# everything else either does — One Soul, a barrier, the covenant, the siphon, Vespers, the health write — so every damage
# source meets it: a blow, a spell, a splash, an echo, a reflect, a tick, and a source written later without knowing it is
# here (BL §2's and GO's one-door reason) — but a strike, which `_resolve` cut in its own computation and marked
# (`rootbound_precut`), passes once uncut. It holds while `rootbound_cb` says another body of the warband stands. What lands
# rounds to the nearest and is never under 1 (the strike's floor), so a cut never silences a blow. It floats nothing: a
# figure a site floats is the one that lands (IA §0.6) — the sites cut first (`battle._rootbound_precut`) or print
# `_landed`'s answer — so the door only logs what it kept. Break damage rides `pressure_add` and never reaches here.
func _rootbound_cut(amount: int) -> int:
	if rootbound_precut:
		rootbound_precut = false
		return amount
	var landed := rootbound_landed(amount)
	var kept := amount - landed
	if kept > 0:
		_proc_log("Rootbound — %s's warband stands: %d of the %d lands" % [unit_name, landed, amount])
	return landed


# BATCH KE §1 — WHAT THE CUT WOULD LAND, with nothing floated: the door's figure, asked by the battle's `_landed` (IC §2) so a
# site that prints or books its own figure before the door prints and books what the door will land.
func rootbound_landed(amount: int) -> int:
	if amount <= 0 or rootbound <= 0.0 or not rootbound_cb.is_valid() or not bool(rootbound_cb.call(self)):
		return amount
	return maxi(int(round(amount * (1.0 - rootbound))), 1)


# BATCH KR — OVERHEATED: the share more Break damage this body takes now — its declared move's `overheat`, read off the
# one declaration store (`intent`), so it holds from the moment the move is chosen until its turn re-reads the declaration;
# 0 for a hero and for any body whose declaration carries none.
func overheat_share() -> float:
	if is_hero:
		return 0.0
	var oh_ab: Variant = intent.get("ability")
	return maxf((oh_ab as Ability).overheat, 0.0) if oh_ab is Ability else 0.0


func take_tick_damage(amount: int, label: String, color: Color) -> bool:
	# BATCH HF — VOW OF SILENCE, as in `take_hit`: a tick its source may not
	# deal is not dealt.
	#
	# BATCH IC §1c — AND ITS LABEL IS NOT FLOATED. The caller built `label` above this
	# door, so it carries the figure computed (`-N Reflect`); the label carries what
	# landed, and a tick the gate refused landed nothing — the gate's SILENT stands
	# alone. The gate answers all or nothing, so 0 after a positive figure is a refusal.
	var silenced := false
	if amount > 0 and deal_gate_cb.is_valid():
		amount = int(deal_gate_cb.call(self, amount))
		silenced = amount <= 0
	# BATCH KE §1 — ROOTBOUND, as in `take_hit`: a tick is damage taken. It never takes a figure to nothing, so `silenced`
	# above still means only the vow.
	amount = _rootbound_cut(amount)
	# BATCH GO — COVENANT AND SIPHON READ "DAMAGE TAKEN", AND A TICK IS DAMAGE
	# TAKEN. Both run here too, in `take_hit`'s order. The half a bond hands the
	# other body arrives through THIS function with the receiver's guard up, so it
	# is paid in Mana by a Leech but never split again.
	amount = _covenant_split(amount)
	amount = _siphon_pay(amount)
	var tick_was_above := hp > max_hp * mercy_threshold
	var tick_hp_before := hp
	hp = maxi(hp - amount, 0)
	_check_below_half(tick_was_above)
	if glass_hold and amount > 0 and glass_cb.is_valid():
		glass_hold = false
		glass_cb.call(self)
	if hp == 0 and has_status("undying"):
		hp = 1
		float_text("HELD THE LINE", Color(0.95, 0.85, 0.4))
	if hp == 0 and undying_rage > 0 and not undying_rage_used:
		undying_rage_used = true
		hp = 1
		float_text("UNDYING RAGE", Color(0.95, 0.25, 0.2), true)
		_proc_log("Talent: Undying Rage — %s refuses to die (1 HP; the rage ends)" % unit_name)
	_ashes_guard()
	_holy_reversal()
	_fight_ward()
	# BATCH BL §2 — same rule as take_hit: below every death-refusal.
	_report_taken(amount, tick_hp_before)
	# Blood Frenzy v2: tick-driven dives bank their floor too.
	if has_engine("bloodrage") and not dead:
		frenzy_bonus()
	if not silenced:
		float_text(label, color)
	if hp <= 0:
		_die()
	refresh_bars()
	return dead


func _die() -> void:
	# BATCH JD §3 — ONE DEATH A BODY. A strike can fell its own target between the pick and the blow: a Sacred Resolve
	# share handed to a hero under the Oathkeeper's bond comes back on the struck hero as a tick, and the strike then
	# lands on the corpse. The second pass ran the death callback again (a second fall in the readout, and it would be a
	# second kill for the Reaver on an enemy) and played the animation again. The one thing it swept that mattered, a
	# Break that blow laid on the corpse, `take_hit` no longer lays.
	if dead:
		return
	dead = true
	broken = false
	broken_pending = false
	broken_extra_turns = 0
	# Unrelenting's borrowed Constitution can't outlive its buff (revives).
	var ua := get_status("unrelenting")
	if not ua.is_empty():
		constitution -= int(ua.get("power", 0))
	# Chain Ignition reads the Burn this unit died with — turns AND tick — so
	# it can split the flame among the survivors whole rather than re-rolling
	# a fresh one. (Seeding Embers read the same snapshot; its node is gone.)
	var burn_stat := get_status("burn")
	if not burn_stat.is_empty():
		burn_at_death = maxi(int(burn_stat.get("turns", 0)), 0)
		burn_tick_at_death = maxi(int(burn_stat.get("tick", 0)), 0)
	# BATCH GO — THE ONE PLACE EVERY DEATH PASSES. The battle decides what a death
	# means to the rule engines: a kill for the Reaver, a mark that moves, a bond
	# that passes. Called once `dead` is set and BEFORE the statuses are cleared,
	# because a mark that moves is read off the body it is leaving.
	if died_cb.is_valid():
		died_cb.call(self)
	# BATCH HS §5 — A COMPOSITION ENDS WITH THE BODY, AND THE LOG SAYS WHY.
	for comp in statuses:
		if comp.has("parts"):
			_proc_log("   → %s ends on %s — the body died" % [String(comp.label), unit_name])
			if conj_end_cb.is_valid():
				conj_end_cb.call(self, String(comp.id), "the body died")
	statuses.clear()
	# BATCH IG §1 — the display chips go with the body, as they did while they were statuses.
	display_chips.clear()
	_refresh_chips()
	if _plate_root != null:
		_plate_root.modulate = Color(0.52, 0.47, 0.55)
	play_anim("death")


# White flash + knockback nudge when struck. `dir` points away from the attacker.
func hit_react(dir: Vector2) -> void:
	sprite.self_modulate = Color(2.5, 2.5, 2.5)
	var flash := create_tween()
	flash.tween_property(sprite, "self_modulate", _base_tint, 0.25)
	var origin := position
	var nudge := create_tween()
	nudge.tween_property(self, "position", origin + dir * 10.0, 0.06)
	nudge.tween_property(self, "position", origin, 0.12)


# Brings a KO'd unit back at a fraction of max HP.
func revive(pct: float) -> void:
	dead = false
	hp = maxi(int(max_hp * pct), 1)
	pressure = 0
	modulate = Color.WHITE
	if _plate_root != null:
		_plate_root.modulate = Color.WHITE
	sprite.self_modulate = _base_tint
	sprite.play("idle")
	refresh_bars()
	if revived_cb.is_valid():
		revived_cb.call(self)


# BATCH JB §2c — FRACTURED: THE SHARE OF THE METER A RECOVERY EMPTIES IS THE HANDLE, because a Broken body has no rate: it loses one
# turn and this line empties it. Held under `stability`, as Ironclad holds it, so the body stands un-Broken until Break damage
# lands: a meter left AT `stability` would be read as a Break by `take_hit` on a blow carrying none. A body nobody strikes recovers
# its turn, so a board of Broken bodies still plays out.
func recover_from_break() -> void:
	broken = false
	broken_extra_turns = 0
	pressure = 0
	# feat/shared-mechanics — BREAK ESCALATION: the next Break of this enemy needs 50% of its starting size more, per Break so far.
	if not is_hero and times_broken > 0 and break_base > 0:
		stability = escalated_stability()
	if mod_break_recovery < 1.0:
		pressure = mini(int(round(stability * (1.0 - mod_break_recovery))), stability - 1)
	modulate = Color.WHITE
	remove_status("broken")
	refresh_bars()


# The size this enemy's Break meter has after `times_broken` Breaks: its starting size, +50% of it a Break (feat/shared-mechanics).
func escalated_stability() -> int:
	if is_hero or break_base <= 0:
		return stability
	return int(round(break_base * (1.0 + BREAK_ESCALATION * times_broken)))


# Heals respect Holy Conduit (healing_received_mult), the Rally blessing
# (+15% while Rallied), and Frostbite (-50%). `external` marks heals from
# another unit or an item — the Warden's Endurance talent resets on them.
# Returns the healing that actually landed (after multipliers).
func heal_amount(amount: int, external := false) -> int:
	# Bloodless (Batch AN): no healing for anyone. It sits at the top of the
	# heal pipeline with the other absolute refusals — Bleed and every
	# damage-over-time run through take_hit and are untouched by it, which is
	# the whole shape of the modifier.
	if mod_no_heals:
		if amount > 0:
			float_text("BLOODLESS", Color(0.7, 0.2, 0.25))
		return 0
	# Ancient Pact: the beast has forsaken all mending.
	if no_heals:
		if amount > 0:
			float_text("PACT", Color(0.6, 0.45, 0.7))
		return 0
	# Caught Fast: the trap's teeth keep every wound open.
	if has_status("caught"):
		if amount > 0:
			float_text("CAUGHT", Color(0.75, 0.6, 0.3))
		return 0
	# BATCH CB — UNMAKING (Arcanist draft, tranche 3). It joins the ABSOLUTE
	# refusals rather than the multiplier block below for Weight of Ruin's
	# stated reason: "cannot be healed" is a RULE, not an amount, and a card
	# whose whole justification is that a boss cannot answer it must not be
	# answerable by a large enough heal.
	#
	# IT IS A STATUS RATHER THAN A FIELD so it expires by itself and cannot leak
	# past a battle (BQ's standard), and it is in `DEBUFF_IDS` so a mender's
	# Cleansing Rite is real counterplay — the warband can spend a turn not
	# healing to buy back the ability to heal.
	if has_status("unmade"):
		if amount > 0:
			float_text("UNMADE", Color(0.75, 0.45, 0.95))
		return 0
	# BATCH BM §2 — WEIGHT OF RUIN's second half (Occultist, Ruin row 8). It
	# sits with the other ABSOLUTE refusals rather than in the multiplier
	# block, because "cannot be healed" is a rule and not an amount.
	if weight_of_ruin > 0 and status_stacks("ruin") >= weight_of_ruin:
		if amount > 0:
			float_text("RUINED", Color(0.6, 0.3, 0.6))
		return 0
	# BATCH BO §5 — BLIGHT THE WELL (Occultist). Healing this enemy receives
	# DAMAGES it instead. It joins the absolute refusals for the same reason
	# Weight of Ruin does — "healing does not heal here" is a rule, not a
	# multiplier — and it is deliberately ABOVE them in intent but BELOW them
	# in order: a target that already cannot be healed at all has nothing to
	# invert, and billing it damage as well would pay the Occultist twice for
	# two different nodes refusing the same heal.
	#
	# THE DAMAGE IS DEALT BATTLE-SIDE, through `blight_cb`. Calling
	# take_tick_damage from inside heal_amount would kill a unit at a site that
	# cannot reach `_on_enemy_death`, so the kill's payoffs (Ruin, Scavenger,
	# Overkill, the loot) would silently not fire.
	if has_status("blight") and amount > 0 and blight_cb.is_valid():
		float_text("BLIGHTED", Color(0.55, 0.25, 0.45))
		blight_cb.call(self, amount)
		return 0
	# BATCH FK — THE RUNE OF THE MARTYR's cost, and it joins the ABSOLUTE
	# refusals rather than the multiplier block for Weight of Ruin's stated
	# reason: "can no longer be healed by anyone but himself" is a RULE, not an
	# amount, and a large enough heal must not answer it.
	#
	# **IT READS `external`, WHICH IS ALREADY EXACTLY THE QUESTION.** Every
	# caller passes `target != attacker`, so his own casts, his own lifesteal
	# and his own barrier conversion all land and every ally's heal is refused
	# — no second predicate, and nothing to keep in step with the rest of the
	# heal pipeline. A self-heal that arrived with `external` true would be a
	# bug at the CALLER and is caught there, not softened here.
	#
	# **BATCH GW §3 — AND IT IS GATED ON THE ENGINE, BECAUSE THE PAYOUT IS.**
	# `_on_martyr_struck` pays a Mercy stack and Mercy is the Holy Cleric's
	# ENGINE, installed at the spawn for a holder and for nobody else — so a
	# Cleric who unequipped Mercy kept the refusal and lost the bar it buys, and
	# was playing a strictly worse game than a Cleric wearing no rune at all
	# (GV §3b drove it: an ally's heal of 40 landed 0 with the rune worn and 46
	# without it, on a board where the engine was merely owned). **No engine, no
	# cost and no payout** — the ruling, and the one shape a player cannot reason
	# about is a price with nothing behind it.
	#
	# **`has_engine("mercy")` RATHER THAN THE BAR ITSELF.** `second_resource_name
	# == "Mercy"` is written at the spawn off exactly this set, so the two agree
	# by construction; what they do NOT agree about is a FULL bar, which refuses
	# the stack for one blow and must not take the price off with it. The engine
	# is the thing the rune's own row in `Runes.ENGINE_READ` names.
	if rune_martyr > 0 and external and has_engine("mercy"):
		if amount > 0:
			float_text("MARTYR", Color(0.95, 0.8, 0.3))
		return 0
	# BATCH GO — COVENANT'S HEALING HALF. Below the absolute refusals, so a heal
	# this body cannot take is not passed on; above the multipliers, so each body
	# takes its half through its OWN pipeline — the other's refusals, multipliers
	# and clamp included. What the other body refused comes back to this one (the
	# Vow's rule, pointed at a heal).
	if amount > 1 and not _covenant_guard and covenant_partner() != null \
			and covenant_heal_cb.is_valid():
		var heal_half := int(amount * Classes.COVENANT_SHARE)
		if heal_half > 0:
			amount -= int(covenant_heal_cb.call(self, heal_half))
	var mult := healing_received_mult
	if has_status("rally_heal"):
		mult *= 1.30
	if has_status("frostbite"):
		mult *= 0.5
	# BATCH JL §2 — GALL: the warband's hex cuts the healing this body receives by `GALL_HEAL_CUT`, read here beside Frostbite's
	# half, so it reaches every heal in the game and multiplies with Frostbite and Miasma.
	if has_status("gall"):
		mult *= 1.0 - GALL_HEAL_CUT
	# Last Hope (Holy talent, party-wide stamp): the nearly-dead heal deeper.
	# ADDITIVE units (Batch AV) — the stamp is percentage POINTS, so the
	# node's 40 and the Rune of the Open Hand's 5 each pay what they say.
	if last_hope_bonus > 0 and hp < max_hp * 0.25:
		mult *= 1.0 + 0.01 * last_hope_bonus
	# Batch AA guard: healing may be reduced to nothing, never INVERTED. The
	# multiplier is a running sum of rune terms (Vampiric, Killing Cold, the
	# Hollow Chalice…) and a negative one would quietly turn every heal into
	# damage that bypasses death handling. **THE SUM STARTS FROM THE DEFAULT EVERY
	# HERO'S CONFIG CARRIES, SINCE HO §0** (`hero_spawn_defaults`): until then a hero
	# whose config carried no healing key took a rune's price as his WHOLE
	# multiplier, and this clamp cut his healing to nothing — so the sentence that
	# stood here, that no loadout reached it, was false of a saved run holding
	# Vampiric or the Killing Cold on anyone but the Cleric (`docs/reports/HN.md`
	# §6). `test_runes` asserts the costs one hero can hold stay above the floor;
	# this is here so a future rune cannot open the hole silently.
	mult = maxf(mult, 0.0)
	var final := int(round(amount * mult))
	# BATCH FK — the two UPWARD crossings, captured before the bar moves for the
	# same reason `take_hit` captures `was_above_mercy` before the subtraction:
	# after the write there is no way to know which side of either line he was
	# on. Both are read at the bottom of this function, below the clamp.
	var heal_was_below_mercy := hp <= max_hp * mercy_threshold
	var heal_was_below_quarter := hp <= max_hp * LAST_WORD_AT
	last_overheal = maxi(final - (max_hp - hp), 0)
	overheal_shielded = false
	# BATCH BM §2 — FONT OF LIGHT (Holy, Radiance row 8). Overhealing is the
	# lane's waste product and seven rows make more of it; here it becomes the
	# resource that pays for casting. The field is on the CASTER, so battle.gd
	# stamps `font_of_light` onto the healer and calls `_bank_overheal` — this
	# line only makes the number available.
	hp = mini(hp + final, max_hp)
	if external and final > 0:
		healed_externally = true
	refresh_bars()
	# BATCH BQ — UNDYING VIGIL. It fires HERE, at the bottom of the one function
	# every heal in the game passes through, and that position is what makes
	# "healed BY ANY SOURCE" true rather than "healed by the abilities we
	# remembered to list" — a cast, a Renewal tick, an item, a lifesteal and a
	# Blessed Barrier conversion all arrive at this line. BELOW the multipliers
	# and the clamp on purpose: what forks is what LANDED, so a heal into a full
	# bar forks nothing, exactly as it books nothing. The fork itself is
	# battle.gd's (unit.gd cannot see the board) — this hands over the number.
	if final > 0 and has_status("vigil") and vigil_cb.is_valid():
		vigil_cb.call(self, final)
	# BATCH FK — THE RUNE OF THE LAST WORD RE-ARMS HERE, at the one line every
	# heal in the game passes through (Undying Vigil's own position argument,
	# one clause up). The rune is repeatable — "healing back up and diving again
	# re-arms it" — and this is the only place the quarter can be crossed
	# UPWARD, so a latch re-armed anywhere else would be a list of heal sources
	# that goes stale silently. **IT RE-ARMS ON THE UNIT THAT WAS HEALED**, not
	# on the healer, which is why it is here rather than at the cast.
	if rune_last_word > 0 and heal_was_below_quarter \
			and hp > max_hp * LAST_WORD_AT:
		last_word_armed = true
	# ...and the RUNE OF THE VIGIL's accrual, which is the Mercy line crossed
	# the other way. The unit that crossed is an ALLY and the Mercy is the
	# CLERIC'S, so this hands the crossing over rather than paying it: unit.gd
	# cannot see the party, and `_on_hero_below_half` is battle-side for exactly
	# the same reason. Guarded on `final > 0` so a heal into a full bar forks
	# nothing, exactly as it books nothing.
	if final > 0 and heal_was_below_mercy \
			and hp > max_hp * mercy_threshold and heal_above_half_cb.is_valid():
		heal_above_half_cb.call(self)
	return final


var _float_stack := 0  # staggers rapid floating texts so they don't overlap


# BATCH KL — `steady` holds the label at the middle of its row, so a float that names a passive draws no die: a die drawn
# there would move every seeded fight it shows in.
func float_text(text: String, color: Color, big := false, steady := false) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 46 if big else 22)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 8 if big else 4)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.position = Vector2(-20.0 if steady else randf_range(-34, -6),
		(-96 if big else -80) - _float_stack * 20)
	label.z_index = 10
	add_child(label)
	_float_stack += 1
	if is_inside_tree():
		get_tree().create_timer(0.55).timeout.connect(
			func(): _float_stack = maxi(_float_stack - 1, 0))
	var tween := create_tween()
	if big:
		# Crit pop: number explodes onto the screen, hangs, then fades.
		label.pivot_offset = Vector2(30, 25)
		label.scale = Vector2(0.2, 0.2)
		tween.tween_property(label, "scale", Vector2(1.35, 1.35), 0.18) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(label, "scale", Vector2(1.0, 1.0), 0.12)
		tween.tween_interval(0.35)
		tween.set_parallel(true)
		tween.tween_property(label, "position:y", label.position.y - 55, 0.6)
		tween.tween_property(label, "modulate:a", 0.0, 0.6)
		tween.chain().tween_callback(label.queue_free)
	else:
		tween.set_parallel(true)
		tween.tween_property(label, "position:y", label.position.y - 45, 0.9)
		tween.tween_property(label, "modulate:a", 0.0, 0.9).set_delay(0.3)
		tween.chain().tween_callback(label.queue_free)


func _on_anim_finished() -> void:
	if not dead and sprite.animation in ["hurt", "attack01", "attack02", "attack03"]:
		sprite.play("idle")
	if dead and sprite.animation == "death":
		sprite.pause()
		modulate = Color(0.45, 0.4, 0.5)


# The plate lives outside this node's tree; take it along when freed
# (e.g. a Beastmaster companion being replaced).
func _exit_tree() -> void:
	if _plate_root != null and is_instance_valid(_plate_root):
		_plate_root.queue_free()
		_plate_root = null
