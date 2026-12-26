# Shared class data: hero configs, ability kits, and specialization flavor.
# Used by both the battle scene and the party screen.
class_name Classes

# Per-slot tints distinguish heroes until distinct class sprites arrive.
const HERO_TINTS := [Color.WHITE, Color(0.65, 0.75, 1.0), Color(1.0, 0.9, 0.6),
	Color(0.7, 1.0, 0.75)]

# Class passives: one per CLASS, active for every spec of that class (and
# before awakening). Mechanics live in battle.gd, keyed by hero_key.
const CLASS_PASSIVES := {
	"warrior": {"name": "Threatening Presence",
		"desc": "Enemies choosing a target at random weigh the Warrior 20% more."},
	"cleric": {"name": "Holy Conduit",
		"desc": "All healing the Cleric receives is increased by 15%. Mana the Cleric gains in a fight is cut by 50%."},
	"hunter": {"name": "Tracker",
		"desc": "Always attacks first in every fight."},
	"mage": {"name": "Evocation",
		"desc": "Regenerates an additional 10 Mana per turn."},
}


# Dedicated spec portrait art, KEPT AND DRAWN NOWHERE (BATCH II §0.3, the designer's): every
# lineage wears the class sheet's shared crop on the battle plates and the map cards — at 44 px
# on a card and 34 on a plate a bust reads as a face and the shared figure as a small figure, so a
# party of two kinds read as two faces and two little men. The illustration is the art for a
# surface that shows a portrait at size, and none does today. Busts for all twelve are the other
# path: a commission, and the designer's.
const SPEC_PORTRAITS := {
	"berserker": "res://assets/sprites/berserker/Berserker_Portrait.png",
}


# List icon: a cropped close-up of the class's idle sprite — THE SHARED CROP every lineage wears
# (II §0.3). `spec` is accepted and chooses nothing: the plate and the card read one kind of face.
static func class_icon(key: String, spec := "") -> Texture2D:
	var sheet_dir: String = hero_config(key)["sheet_dir"]
	var prefix: String = sheet_dir.get_file().capitalize()
	var tex: Texture2D = load("%s/%s_Idle.png" % [sheet_dir, prefix])
	if tex == null:
		return null
	var crop := AtlasTexture.new()
	crop.atlas = tex
	crop.region = Rect2(28, 18, 44, 60)
	return crop


# Class bases: since the lineage ruling the class carries the hero's one stat block
# (`CLASS_STATS`), whatever cores he holds. Hunters and Mages attack from range —
# their hits can't be parried (parry is a melee answer).
#
# **BATCH HO §0 — AND IT CARRIES EVERY NUMERIC DEFAULT THE UNIT DECLARES THAT IS
# NOT ZERO, BEFORE ANY PAYLOAD** (ruled). A `stat` payload adds into this config
# and the add starts from what the config carries, so a field it did not carry was
# REPLACED by a payload's figure rather than added to (`docs/reports/HN.md` §3a:
# healing received, the parry chance). The defaults are the unit's own, read off
# its declarations (`BattleUnit.hero_spawn_defaults`), never a second list here;
# a class's own figure below always wins; a held core adds its Block or parry
# (`apply_core_stats`). Every reader of a hero's config
# comes through here — the spawn, the hero sheet and the map — so they agree.
static func hero_config(key: String) -> Dictionary:
	var cfg := _class_config(key)
	var defaults := BattleUnit.hero_spawn_defaults()
	for field in defaults:
		if not cfg.has(field):
			cfg[field] = defaults[field]
	return cfg


static func _class_config(key: String) -> Dictionary:
	var soldier := "res://assets/sprites/soldier"
	var cfg: Dictionary
	match key:
		"hunter":
			cfg = {"unit_name": "Hunter", "is_hero": true, "sheet_dir": soldier,
				"speed": 105.0, "stability": 100, "is_ranged": true,
				"resource_name": "Mana", "resource": 100, "max_resource": 100,
				"abilities": kit(key)}
		"warrior":
			cfg = {"unit_name": "Warrior", "is_hero": true, "sheet_dir": soldier,
				"speed": 95.0, "stability": 100,
				"resource_name": "Rage", "resource": 0, "max_resource": 100,
				"abilities": kit(key)}
		"mage":
			cfg = {"unit_name": "Mage", "is_hero": true, "sheet_dir": soldier,
				"speed": 110.0, "stability": 100, "is_ranged": true,
				"resource_name": "Mana", "resource": 100, "max_resource": 100,
				"abilities": kit(key)}
		_:
			key = "cleric"
			cfg = {"unit_name": "Cleric", "is_hero": true, "sheet_dir": soldier,
				"speed": 85.0, "stability": 100,
				"resource_name": "Mana", "resource": 100, "max_resource": 100,
				"abilities": kit(key)}
	var stats: Dictionary = CLASS_STATS[key]
	cfg["max_hp"] = int(stats["max_hp"])
	cfg["constitution"] = int(stats["constitution"])
	cfg["armor"] = float(stats["armor"])
	cfg["attack"] = int(stats["attack"])
	cfg["resists"] = (stats["resists"] as Dictionary).duplicate()
	return cfg


# LINEAGE RULING (the designer, 20 Dec) — STATS BELONG TO THE CLASS. One stat block a class:
# health, Constitution, armor, Attack and resistances, whatever cores the hero holds. Each
# figure is a PLACEHOLDER, the middle value of that figure across the class's three old
# lineage blocks (a resistance missing from a block counted as 0), to be tuned in play.
# Speed and the resource stay where they were, on the class config above. Block and parry
# are not here: they belong to the core that grants them (`CORE_STATS`).
const CLASS_STATS := {
	"warrior": {"max_hp": 175, "constitution": 120, "armor": 0.22, "attack": 100,
		"resists": {}},
	"mage": {"max_hp": 135, "constitution": 85, "armor": 0.08, "attack": 100,
		"resists": {}},
	"cleric": {"max_hp": 155, "constitution": 100, "armor": 0.10, "attack": 50,
		"resists": {"holy": 0.15, "shadow": -0.10}},
	"hunter": {"max_hp": 160, "constitution": 100, "armor": 0.15, "attack": 100,
		"resists": {"nature": 0.20}},
}


# LINEAGE RULING — BLOCK AND PARRY FOLD INTO THE OWNING CORE'S PASSIVE. A hero holding Heavy
# Plating carries its base Block chance and a hero holding Seasoned Fighter its parry chance,
# whichever class lineage he opened with; drop the core and the figure goes with it. The
# figures are the old Warden and Swordmaster blocks' own. Applied by `apply_core_stats`, which
# the battle spawn and the hero sheet both call.
const CORE_STATS := {
	"heavy_plating": {"block_chance": 0.10},
	"seasoned": {"parry_chance": 0.12},
}


static func apply_core_stats(cfg: Dictionary, engines: Array) -> void:
	for pid in engines:
		var add: Dictionary = CORE_STATS.get(String(pid), {})
		if add.has("block_chance"):
			cfg["block_chance"] = maxf(float(cfg.get("block_chance", 0.0)),
				float(add["block_chance"]))
		if add.has("parry_chance"):
			cfg["parry_chance"] = maxf(float(cfg.get("parry_chance", 0.0)),
				float(add["parry_chance"]))


# LINEAGE RULING — A HERO IS SHOWN AS "CLASS · CORE": his class, then the first core he holds
# (slot order; a core's player-facing name, `engine_title`); with no core, the class alone.
# Every surface that names a hero reads it here, so they cannot disagree.
# A hero is shown as "Class · Core" [LS, designer 20 Dec]: the core taken at class selection
# (`chosen`) while he holds it; dropped, the first core he holds, in slot order; none, the class.
static func hero_title(class_key: String, engines: Array, chosen: String = "") -> String:
	var cls := class_key.capitalize()
	var order: Array = engines
	if chosen != "" and engines.has(chosen):
		order = [chosen] + engines
	for pid in order:
		var t := engine_title(String(pid))
		if t != "":
			return "%s · %s" % [cls, t]
	return cls


# The core a hero took at class selection: `class_core`, written by `Run.awaken`. A save from
# before LS has none, and reads his lineage's core (what `awaken` slotted for a lineage).
static func class_core(member: Dictionary) -> String:
	var c := String(member.get("class_core", ""))
	if c != "":
		return c
	return engine_of_spec(String(member.get("spec", "")))


static func member_title(member: Dictionary) -> String:
	return hero_title(String(member.get("key", "")), Runes.held_engines(member), class_core(member))


static func kit(key: String) -> Array:
	match key:
		"warrior":
			return warrior_kit()
		"mage":
			return mage_kit()
		"hunter":
			return hunter_kit()
		_:
			return cleric_kit()


static func hunter_kit() -> Array:
	return [
		Ability.make({"display_name": "Quick Shot", "cost": 0, "damage": 20, "pressure": 14,
			"delay": 2.0, "anim": "attack01",
			"perfect_id": "mana", "perfect_text": "+10 bonus Mana",
			"description": "Basic ranged shot."}),
	]


static func warrior_kit() -> Array:
	return [
		Ability.make({"display_name": "Strike", "cost": 0, "damage": 23, "pressure": 18,
			"resource_gain": 20, "delay": 2.0, "anim": "attack01",
			"perfect_id": "rage", "perfect_text": "",
			"description": "Basic attack. Builds {=@resource_gain} Rage."}),
	]


# VAULTED — Mana Shield (removed from ALL mage specs 07-16, kept for
# future return): {"display_name": "Mana Shield", "cooldown": 3, "cost": 15,
#   "special": "mana_shield", "delay": 2.0, "anim": "attack03",
#   "perfect_text": "Initiative cost 1.5 instead of 2",
#   "description": "50% of damage taken converts into Mana (3 turns)."}
static func mage_kit() -> Array:
	return [
		Ability.make({"display_name": "Magic Bolt", "dmg_type": "arcane", "cost": 0, "damage": 25, "pressure": 14,
			"delay": 2.0, "anim": "attack01",
			"perfect_id": "mana", "perfect_text": "",
			"description": "Basic arcane projectile."}),
	]


# ---------- VAULT: removed from kits, kept for future return ----------
# Arcane Surge (was mage core): {"display_name": "Arcane Surge", "cost": 15,
#   "special": "surge", "delay": 3.0, "anim": "attack03",
#   "perfect_text": "+2 Resonance instead of +1",
#   "description": "+20% attack on your next turn. Guarantees +1 Resonance."}
# Reality Fracture (was arcanist): {"display_name": "Reality Fracture",
#   "dmg_type": "arcane", "cost": 20, "damage": 15, "pressure": 14,
#   "delay": 2.0, "anim": "attack03", "delay_push": 6.0,
#   "perfect_text": "Also +1 Resonance",
#   "description": "Shove the target far down the initiative order."}


static func cleric_kit() -> Array:
	# VAULTED — kept for future return: Mend Wounds (25 Mana flat 45 heal).
	# Resurrection now belongs to the Holy tree (pending_talent_ability).
	return [
		# damage 44 = 44% of the Cleric's 50 Attack -> the familiar 22.
		Ability.make({"display_name": "Smite", "dmg_type": "holy", "cost": 0, "damage": 44, "pressure": 16,
			"delay": 2.0, "anim": "attack01",
			"perfect_id": "self_heal", "perfect_text": "",
			"description": "Basic holy strike."}),
	]


# ---------- the earnable pools (Batch AH) ----------
#
# Every hero starts with its core attack plus exactly 3 spec abilities and
# EARNS 6 more over a run — two per zone, one from the mini-boss and one
# from the zone boss. Nothing here is new content: a pool entry is either an
# ability trimmed out of a starting kit, an ability a talent node grants, an
# ability another spec of the same class starts with, or a vaulted ability
# whose machinery never left battle.gd.
#
# **BATCH AH'S AWARD DREW 1 FROM `SPEC_POOLS` AND 2 FROM A SECOND DICT,
# `CLASS_POOLS`, THROUGH `Run.roll_ability_offer`. BATCH AN §4 RE-POINTED THE
# AWARD AT THE SPEC POOL ALONE AND DELETED THAT ROLLER; BATCH DY §3 DELETED
# `CLASS_POOLS` ITSELF.** It stood for eighteen batches as a manifest nothing
# read, and it held seven finished abilities listed in no other pool — so
# every population sweep in the project audited cards no run could reach, and
# three separate batches spent measured engineering on them. The seven were
# re-homed into live draft and boss pools by DY §1/§2 FIRST, so the corpus
# never moved: **227 before, 227 after.** `pool_ability()` never read the
# container, so nothing else needed re-pointing to keep resolving.
#
# **THE VAULT'S EXIT IS THE POOLS NOW.** `vault_ability()` still holds the
# definitions, and a definition that leaves it leaves for a named pool.
#
# SPEC_POOLS — what only THIS spec can earn: its own trims, its own
# talent-granted abilities, and its own vaulted ones. THE ZONE-BOSS AWARD
# READS THIS DICT AND NOTHING ELSE.
const SPEC_POOLS := {
	# Warrior.
	"berserker": ["Blood Price", "Battle Shout", "Rampage"],
	"warden": ["War Stomp", "Interpose", "Hold the Line", "Retaliation"],
	# Batch AK: Guard Change came OUT of this pool and back into the opening
	# three; Shatterpoint went the other way.
	"swordmaster": ["Sweeping Strikes", "Shatterpoint", "Lunge", "Execute"],
	# Mage. Batch AR re-specced Flame Shield into IMMOLATE, which reads
	# Overburn and so can only ever be a spec pick.
	#
	# ASHES OF AL'AR IS IN ALL THREE MAGE POOLS (Batch BB §6), AND THAT IS A
	# CORRECTION TO THE BRIEF RATHER THAN A LIBERTY. §6 said the ability "joins
	# CLASS_POOLS["mage"]" and called that one array entry — but **BATCH AN §4
	# HAD ALREADY RETIRED THE CLASS DRAW**, and `award_ability_pick` has read
	# `roll_spec_ability_offer` (SPEC POOLS ONLY) ever since, so a class-pool
	# entry ALONE would have given the ability a home no boss could reach. The
	# three entries here are what the LIVE draw needs, one per Mage spec.
	# **BATCH DY §3 DELETED `CLASS_POOLS`, AND THESE THREE ARE WHY NOTHING WAS
	# LOST WHEN IT WENT**: Ashes of Al'ar was already reachable from all three
	# Mage boss pools. "Any Mage may earn it" is the design either way.
	"pyromancer": ["Immolate", "Firestorm", "Ashes of Al'ar"],
	"cryomancer": ["Rime", "Shatter", "Ashes of Al'ar"],
	# Batch AT: STABILIZE joins the pool — it left the opening three because it
	# is the escape hatch from the escalation, and earning it back is the right
	# shape for a safety valve. Every entry here reads Resonance, so none of
	# them can ever be class-pool-eligible (AH's curation rule).
	"arcanist": ["Overcharge", "Magi's Wrath", "Stabilize", "Ashes of Al'ar"],
	# Cleric. The Mercy/Faith spenders can only ever be spec picks — a sibling
	# has no stacks to pay them with. BATCH AV: RESURRECTION LEFT THIS POOL
	# because it joined her opening kit — a boss cannot offer what she starts
	# with. Intercession is deliberately NOT here: it is the Vigil row-4 node's
	# grant and reads Mercy on trigger, so a sibling could not pay it either.
	# BATCH DY §2 — HOLY'S BOSS POOL GOES 1 -> 3, AND IT CLOSES A STRUCTURAL
	# SHORTFALL WITHOUT AUTHORING ANYTHING. DV §2 measured it: a run has THREE
	# zone bosses and each awards ONE pick from this pool, so a pool of one
	# card meant **two of the Holy Cleric's three zone-boss awards gave her
	# nothing** — and worse, Divine Plea is also DRAFTABLE, so a hero who
	# drafted it emptied the pool outright and all three awards paid nothing.
	# Dawnbreak and Sanctuary are Cleric heals out of the vault with live
	# handlers, card text and a Perfect apiece, so this costs no new mechanics.
	# **SANCTUARY OVERLAPS HYMN OF HOPE**, her own protected core party-heal —
	# a different shape (12% of max against Hymn's 20/35%, Mana against Mercy)
	# doing the same job. Reported in `docs/reports/DY.md` §1, ruled on nowhere.
	"holy": ["Divine Plea", "Dawnbreak", "Sanctuary"],
	"inquisitor": ["Sacred Resolve", "Bulwark of Fortitude"],
	"occultist": ["Mind Flay", "Mass Hysteria", "Umbral Sigil"],
	# Hunter — the three pools that shipped in Batch 30/32, unchanged.
	"beastmaster": ["Bestial Wrath", "Spirit Bond", "Primal Surge",
		"Call of the Wild", "Mark of the Hunt"],
	"sharpshooter": ["Quick Draw", "Triple Shot", "Coup de Grâce",
		"Pinning Shot", "Called Shot"],
	"mystic": ["Explosive Shot", "Venom Coating", "Hamstring",
		"Deadfall", "Harvest"],
}

# **`CLASS_POOLS` STOOD HERE UNTIL BATCH DY §3 AND IT IS DELETED, NOT ZEROED.**
# It listed, per class, "the sibling specs' abilities plus the class's VAULTED
# ones" — 61 entries across four classes, every one authored and resolving. It
# fed Batch AH's award (2 of every 3 offers); **AN §4 re-pointed that award at
# `SPEC_POOLS` alone and deleted `roll_ability_offer`**, and from that day it
# was a manifest nothing read.
#
# WHAT IT COST TO LEAVE STANDING, MEASURED RATHER THAN ASSERTED: **SEVEN of
# the 61 were listed in no other pool**, so they were finished, resolving,
# maintained abilities no run could reach — and DK, DL and DM each spent
# measured engineering on one of them without anything saying so. **DY §1/§2
# re-homed all seven into live pools BEFORE this was deleted**, which is why
# `ability_corpus()` reads 227 on both sides of the batch.
#
# WHAT WAS LOST WITH IT IS THE MANIFEST — the only place the seven were
# enumerated as a group — **AND THAT IS THE POINT: THEY ARE NO LONGER A
# GROUP.** Each one lives in the pool of the spec or class that draws it.
# `pool_ability()` never consulted this dict (it resolves by name through
# `vault_ability()` and the live kits), so deleting it changed no resolution.
#
# **DO NOT RE-CREATE IT.** A second dict of ability names keyed by class is
# the shape this project spent eighteen batches carrying for nothing. If the
# class draw is ever re-opened, it reads `CLASS_DRAFT_POOLS` below — which is
# live, curated, and already drawn from. **BATCH GP — AND SINCE THE POOL MERGE
# THE THING KEYED BY CLASS IS `draft_pool()`, which is DERIVED from the shelves
# below rather than being a third dict.** That is the rule met, not bent: the
# hazard was a second authored container to curate, and a function that walks
# the one that exists adds none.


# ---------- THE ABILITY DRAFT (Batch BO) ----------
#
# A SECOND POOL, DELIBERATELY SEPARATE FROM `SPEC_POOLS` ABOVE. The zone-boss
# pick is unchanged and still reads SPEC_POOLS; the DRAFT is what elites,
# merchants and events offer, and it reads the two dicts below. Keeping the two
# apart is the only thing that makes "the existing pick, unchanged" true rather
# than nearly true — a shared pool would have re-weighted every boss offer in
# the game the moment eighteen entries landed.
#
# WHAT A DRAFTED ABILITY IS, MECHANICALLY: exactly what an earned one already
# was. It lands in `member["bm_abilities"]`, the same list the boss pick writes,
# so the battle spawn, the hero sheet, `Talents.ability_names`, the rune
# eligibility filter and the upgrade pairing all pick it up with no new
# plumbing and NO SAVE VERSION MOVES (still v10). What the draft adds beside it
# was `member["draft_refused"]` — the names that run might never offer again (retired at feat/party-picks).
#
# **THE DRAFT IS COMPLETE AT 120 OF 120 (BATCH CI): TWELVE SPECS AT EIGHT
# APIECE (96) PLUS FOUR CLASS POOLS OF SIX (24), AND NOTHING IS OWED.** BO
# opened with eighteen against that target, so an offer of three routinely came
# up two or one; tranche 2 took every spec to five (BT/BU/BV/BW) and tranche 3
# to eight (CB the Mage, CE the Cleric, CH the Hunter, CI the Warrior).
#
# AN OFFER STILL FILLS **SHORT** RATHER THAN PADDING WITH REPEATS — AP §3's
# existing rule for upgrade offers, applied unchanged — but **the only thing
# that can make it fill short now is a run that has already REFUSED or taken
# most of a pool.** It can no longer happen because of which hero drew it, and
# there is no thin pool left anywhere in the game to build one on. The draft
# suites assert the flatness, so a pool quietly EMPTYING would trip rather than
# reading as the old asymmetry coming back.
const SPEC_DRAFT_POOLS := {
	# WARRIOR — EIGHT APIECE SINCE BATCH CI, AND THE WARRIOR IS THE FOURTH AND
	# LAST CLASS COMPLETE. All three pools were NAMED AND EMPTY at BO, so one of
	# four heroes in every party had no draft at all; BP put two apiece in, BW's
	# tranche-2 third took them to five, and CI lands tranche 3's last third
	# here. **THE ASYMMETRY THAT HAS SHAPED EVERY BATCH SINCE BO IS GONE, AND SO
	# IS THE DEBT** — twelve specs at eight apiece plus four class pools of six
	# is 120 of 120, and nothing is owed.
	#
	# THE WARRIOR IS THE ONE CLASS WHOSE KEYS NEVER LIED: `berserker`, `warden`
	# and `swordmaster` are the real keys AND the real display names, unlike the
	# Devout (`inquisitor`) and the Survivalist (`mystic`) above.
	"berserker": ["Blood Offering", "Gut Rip", "Reckless Abandon", "Berserk",
		"Blood Debt", "Unslaked", "Spite", "Boil Over",
		# BATCH DO — moved out of the talent tree, unchanged.
		"Battle Shout", "Rampage",
		# BATCH GS §1 — OUT OF THE OPENING KIT: the engine brings Bloodlust and
		# no bleed ability, so the two bleed cards are drafted here.
		"Wildstrikes", "Hack and Slash"],
	"warden": ["Covering Guard", "Eye of the Storm", "Shield Slam", "Vendetta",
		"Aegis Wall", "Anvil", "Recompense", "Turn the Blade",
		# BATCH DO — moved out of the talent tree, unchanged.
		"Hold the Line",
		# BATCH DY §1 — OUT OF THE VAULT, INTO THE SHALLOWEST POOL IN THE GAME.
		# Rallying Shout was one of seven abilities listed nowhere but
		# `CLASS_POOLS`, whose only exit (the class draw) AN §4 closed — so it
		# was finished, resolving, maintained content no run could reach. This
		# pool was the shallowest at nine, which is why it takes the one
		# WARRIOR card of the seven.
		#
		# THE OVERLAP IS PARTIAL AND THE MEASUREMENT IS THE POINT: its two
		# clauses exist separately in the WARDEN'S TALENT TREE (Battered Not
		# Broken sheds banked Break, Rallying Cry refuels allies) and its
		# refuel clause exists on a BOSS card (War Stomp) — but **NOTHING IN
		# THIS DRAFT POOL DOES EITHER**, and no card anywhere does both. It
		# brings two axes the Warden's draft has never offered.
		"Rallying Shout",
		# BATCH GS §1 — OUT OF THE OPENING KIT: Heavy Plating reads no ability.
		"Shieldwall"],
	"swordmaster": ["Precision Strike", "Feint", "Sever", "Battle Poise",
		"Feigned Guard", "Discipline", "Answering Steel", "Formless",
		# BATCH DO — moved out of the talent tree. EXECUTE IS STILL VERBATIM;
		# LUNGE IS NOT, and DR §4 re-authored it (see its def).
		"Lunge", "Execute",
		# BATCH DR §4 — THE POOL GAINS FOUR AXES ON THREE CARDS. DQ measured
		# this as the most concentrated pool in the game: ten cards making FOUR
		# decisions, so a player who has drafted four has seen everything it
		# decides. Lunge re-authored carries BREAK, Wheeling Cut carries AREA
		# DAMAGE and SELF-MITIGATION, and Counter Time carries CONTROL.
		"Wheeling Cut", "Counter Time",
		# BATCH GS §1 — OUT OF THE OPENING KIT: the stances run on the Aggressive
		# guard every battle opens in. Pommel Strike went to the class kit (§2).
		# BATCH HL §1 — AND GUARD CHANGE WENT BACK INTO IT: the designer played the
		# Stances with no way to change stance, so the swap travels with the engine
		# again (`PROTECTED_CORES`) and an enabler sits in no pool.
		"Overpower"],
	# MAGE — EIGHT APIECE SINCE BATCH CB, AND THE MAGE WAS THE FIRST CLASS
	# COMPLETE. BT took the three Mage pools to five (tranche 2's first third),
	# BU the Cleric three, BV the Hunter three and BW the Warrior three; CB
	# landed tranche 3's first third here, CE its second, CH its third and CI
	# its last. **ALL TWELVE SPECS NOW DRAFT FROM EIGHT** — the asymmetry that
	# ran from BO to CH pointed at the Warrior for its whole life and is dead.
	"pyromancer": ["Cinderfall", "Ember Debt", "Slow Burn", "Stoke",
		"Funeral Pyre", "Firedraw", "Pyre Wake", "Emberkeep",
		# BATCH DO — moved out of the talent tree, unchanged.
		"Backdraft", "Immolate", "Pyroblast", "Firestorm", "Phoenix Rebirth",
		# BATCH GS §1 — OUT OF THE OPENING KIT: the engine brings Flamewave and
		# nothing else. Fireball was the lineage's Magic Bolt and is a free attack
		# drafted beside it now (`basic_override_ability`).
		"Fireball", "Detonation", "Wildfire",
		# BATCH IF §2 — the second Burn applier a draft without Overburn reaches when
		# Fireball does not come; authored on this shelf because it is a fire card (the
		# class-wide shelf's rule keeps a lineage's element off it), drawn by every Mage
		# because the pool is one (GP) and no `ENGINE_READ` row gates it.
		"Smoulder"],
	# BATCH DR — FLASH FREEZE IS RETIRED. DQ's Finding 1: comments and cosmetics
	# stripped, its handler and Glacial Prison's were the same three steps in the
	# same order, and Glacial Prison is cheaper (25 v 30), shorter on cooldown
	# (4 v 5), faster (2.5 v 3.0) AND in `RECAST_GATED` where Flash Freeze was
	# not — so the dearer card was also the only one of the two that could be
	# spent on an enemy already held. The pool can afford the loss at twelve.
	"cryomancer": ["Winter's Toll", "Rimebinding",
		"Killing Frost", "Hoarfrost Armor", "Deep Winter", "Cold Iron",
		"Frostbind",
		# BATCH DO — moved out of the talent tree, unchanged.
		"Rime", "Glacial Prison", "Cryoclasm", "Shatter",
		# BATCH GS §1 — OUT OF THE OPENING KIT: the engine brings Razor Ice.
		# Frostbolt was the lineage's Magic Bolt (`basic_override_ability`).
		"Frostbolt", "Blizzard", "Ice Lance"],
	"arcanist": ["Null Field", "Kindled Mind", "Arcane Bolt", "Inner Arcane",
		"Arcane Echo", "Resonant Field", "Threshold", "Unmaking",
		# BATCH DO — moved out of the talent tree, unchanged.
		"Overcharge", "Magi's Wrath",
		# BATCH DY §1 — TWO OF THE VAULTED SEVEN, AND THEY ARE HERE FOR
		# OPPOSITE REASONS.
		#
		# ARCANE SURGE is spec-locked IN EFFECT rather than by rule: its amp
		# clause overlaps Overcharge on the same axis, but its second clause
		# banks Resonance, which is this spec's own engine and nobody else's.
		# **ITS 3.0 INITIATIVE IS THREE TIMES `BUFF_DELAY_CAP` AND HAS NEVER
		# BEEN PRICED AGAINST IT.** It sits outside `PURE_BUFFS` legitimately —
		# the Resonance bank is a second, cast-time payload, so the cap does not
		# bind it — but "legitimately outside the cap" is not the same as
		# "priced", and it SHIPS AT ITS AUTHORED VALUE HERE. See
		# `docs/reports/DY.md` §1 for the question and its options.
		#
		# REALITY FRACTURE COVERS AN AXIS NOTHING ELSE IN THE GAME TOUCHES: it
		# is the only ability in the whole 227-card corpus carrying a non-zero
		# `delay_push`, derived rather than recalled. Its damage/Break profile
		# is ordinary; the initiative shove is the card.
		"Arcane Surge", "Reality Fracture",
		# BATCH GS §1 — OUT OF THE OPENING KIT: Resonance builds on the Mage's own
		# basic. Arcane Explosion was the lineage's Magic Bolt
		# (`basic_override_ability`); Death Ray reads the engine and is offered
		# only to its holder (`ENGINE_READ`).
		"Arcane Explosion", "Arcane Cannon", "Arcane Barrage", "Death Ray"],
	# CLERIC — EIGHT APIECE SINCE BATCH CE, AND THE CLERIC IS THE SECOND CLASS
	# COMPLETE. BU took the three pools to five (tranche 2's second third); CE
	# lands tranche 3's second third here. THE DEVOUT'S KEY IS `inquisitor` AND
	# HAS BEEN SINCE THE SPEC WAS NAMED — `SPEC_INFO["inquisitor"]` carries the
	# display name "Devout" and master.html's draft table prints "Devout", so
	# the docs and the code disagree BY DESIGN. A `"devout":` entry here would
	# raise nothing, resolve nothing, and ship three cards no hero could ever be
	# offered.
	"holy": ["Second Wind", "Rite of Return", "Recant", "Shared Grief",
		"Reprisal", "Divine Presence", "Alms", "Vespers",
		# BATCH DO — moved out of the talent tree, unchanged.
		"Divine Plea", "Intercession",
		# BATCH GS §1 — OUT OF THE OPENING KIT: Mercy pays on every heal, the
		# kit's Heal among them (Ministration until KB). Hymn of Hope and Resurrection are priced
		# in Mercy and are offered only to its holder (`ENGINE_READ`). BATCH KB — this shelf's heal is GREATER HEAL
		# (the designer's): its old name went to the kit card.
		"Greater Heal", "Renewal", "Hymn of Hope", "Resurrection"],
	"inquisitor": ["Vow of Suffering", "Aegis Reversal", "Ordination",
		"Fortified Spirit", "Reliquary", "Elevation",
		"Blessing of the Faithful", "Mantle",
		# BATCH DO — moved out of the talent tree, unchanged.
		"Sacred Resolve", "Bulwark of Fortitude",
		# BATCH DY §1 — THE LAST OF THE VAULTED SEVEN TO TAKE A DRAFT SEAT, AND
		# THE ONE CARRYING AN OPEN PRICING QUESTION INTO IT.
		#
		# **IT SHIPS AT ITS AUTHORED VALUES AND NOTHING IS RETUNED HERE.**
		# Divine Wrath is a flat party-wide +15% damage and +15% speed for 4
		# turns at initiative **1.0** (it is in `PURE_BUFFS`, so the cap
		# clamps it there). TWO LIVE COMPARISONS SAY THAT MAY BE UNDERPRICED,
		# and the sharper one is NOT the one recorded before this batch:
		#   · **BLESSING OF ZEAL IS THIS SPEC'S OWN PROTECTED CORE** — +15%
		#     damage on ONE ally at initiative 2.0. Divine Wrath is that card
		#     made party-wide at HALF the initiative, and it lands in the same
		#     hero's kit.
		#   · **BRING IT DOWN** (DS's party-wide amp) is priced at initiative
		#     **2.0** on PREPARATION's precedent that party-wide costs more —
		#     but it is a BEASTMASTER card, so the two are NOT siblings and
		#     never meet in one offer.
		# Reported with options in `docs/reports/DY.md` §1; ruled on nowhere.
		"Divine Wrath",
		# BATCH GS §1 — OUT OF THE OPENING KIT: the engine brings Divine Shield.
		"Consecrated Ground", "Blessing of Zeal"],
	"occultist": ["Blight the Well", "Covenant of Ash", "Suffering",
		"Transference", "Anointing", "Breaking Darkness", "Requiem", "Penance",
		# BATCH DO — moved out of the talent tree, unchanged.
		"Mind Flay", "Mass Hysteria",
		# BATCH GS §1 — OUT OF THE OPENING KIT: the engine brings Hex of Ruin.
		# Shadowrend was the lineage's Smite (`basic_override_ability`).
		"Shadowrend", "Bewitch", "Dark Pact"],
	# HUNTER — EIGHT APIECE SINCE BATCH CH, AND THE HUNTER IS THE THIRD CLASS
	# COMPLETE. BV took the three pools to five (tranche 2's third third); CH
	# lands tranche 3's third third here. THE SURVIVALIST'S KEY IS `mystic` AND
	# HAS BEEN SINCE THE SPEC WAS NAMED — `SPEC_INFO["mystic"]` carries the
	# display name "Survivalist" and master.html prints "Survivalist", so the
	# docs and the code disagree BY DESIGN, exactly as they do for the Devout.
	# A `"survivalist":` entry here would raise nothing, resolve nothing, and
	# ship three cards no hero could ever be offered.
	# BATCH DS — THE HUNTER CLASS GAP, AND ALL THREE POOLS GO 8 -> 10. DQ
	# measured the structural finding under the whole audit: these were the
	# three SHALLOWEST pools in the game, they received NONE of DO's
	# twenty-two, and **not one of the twenty-four cards below was a heal, a
	# shield or hero-side mitigation** — a hunter's entire defensive option set
	# for a run was two of the six Hunter CLASS cards he had to be lucky enough
	# to be offered. It compounded with the Sharpshooter holding no defensive
	# node in his 27, so both halves of his progression offered him nothing.
	#
	# EACH SPEC'S DEFENCE IS SHAPED BY ITS OWN ENGINE, which is DR's standing
	# rule applied: MIT-SELF is a shared AXIS and adding it dilutes nothing,
	# because the engine still gates every one of them. The companion pays for
	# the Beastmaster, the Focus meter pays for the Sharpshooter, and the
	# affliction board pays for the Survivalist.
	#
	# **THE SECOND CARD ON EACH POOL IS THE ONE THAT BUYS BREADTH**, and the
	# brief's proposal for the Beastmaster's was withdrawn on measurement: it
	# asked for BREAK, on the premise that "the Hunter class has no Break
	# generation anywhere". **TWELVE OF THE THIRTY HUNTER DRAFT CARDS GENERATE
	# BREAK** — Unleash already lands it behind the companion's strike on THIS
	# pool, and Fault Line is a dedicated Break card the audit scores as one of
	# the Sharpshooter's five distinct decisions. A Break card here would have
	# been a second copy of Unleash's own clause. AMP-TEAM was taken instead:
	# it is absent from all twenty-four, and it makes an 8-of-8 companion
	# binding pay the OTHER THREE HEROES, which is the sharpest available
	# answer to the concentration DQ measured.
	"beastmaster": ["Twin Hunt", "Call the Wilds", "Bloodbond", "Savage Sweep",
		"Ghostpack", "Last Howl", "Succession", "Unleash",
		# BATCH DS — MIT-SELF and AMP-TEAM, both read off Loyalty.
		"Bear the Brunt", "Bring It Down",
		# BATCH GS §1 — OUT OF THE OPENING KIT. The engine brought the three
		# summons as the ruling's stated exception until BATCH HB retired it:
		# every Hunter summons from the class kit's Summon Companion now, so
		# Pack Bond brings nothing (`PROTECTED_CORES`).
		"Hunter's Instinct", "Kill Command"],
	"sharpshooter": ["Called Volley", "Quarry's Mark", "Crossfire",
		"Calibrating Shot", "Trophy Shot", "Reacquire", "Fault Line",
		"Drumfire",
		# BATCH DS — MIT-SELF and CTRL, both read off Focus. THE NAMES ARE NOT
		# THE BACKLOG'S: `master.html` and `sharpshooter_pool_ability`'s header
		# record DISENGAGE, SUPPRESSING FIRE and PIERCING ARROW as designed and
		# unwritten, and those three are owed to the BOSS pool rather than to
		# the draft. Spending them here would have paid one debt with another.
		"Dug In", "Heads Down",
		# BATCH GS §1 — OUT OF THE OPENING KIT: Lethal Aim runs on the Hunter's
		# own basic. Powershot is the class kit's.
		"Aimed Shot", "Hold Breath"],
	"mystic": ["Choking Smoke", "Snare Line", "Loaded Shot", "Hunt",
		"Preparation", "Stalking Horse", "Downwind", "Cull",
		# BATCH DS — MIT-SELF and HEAL, both read off the affliction board.
		"Thick Hide", "Salve",
		# BATCH GS §1 — OUT OF THE OPENING KIT: Trapper reads no ability.
		# Snare Trap is the class kit's.
		"Shrapnel Charge",
		# BATCH HB §2 — OUT OF THE CLASS KIT, AND ONTO THE SHELF OF THE LINEAGE
		# THAT DEFINES IT (GS §1's rule: a card that stops travelling lands
		# somewhere, never nowhere). Summon Companion took its kit slot, ruled by
		# the designer: Tripwire only pays when enemies come to the Hunter, and a
		# companion is what brings them. Its one definition stays in
		# `spec_abilities("mystic")`, where `pool_ability` already resolves it.
		# It reads no engine: it was a class-kit card, which GN's rule proved on
		# a hero holding none (`check_gn` §1).
		"Tripwire"],
}

# CLASS-WIDE DRAFT ABILITIES — COMPLETE (Batch BR). Six per class at BR,
# twenty-four in all. BQ shipped the MAGE and CLERIC twelve and named the
# HUNTER and WARRIOR twelve as owed; BR pays that debt, so THE ONE-IN-FOUR
# CLASS SEAM NOW DRAWS A REAL ENTRY FOR EVERY HERO IN THE GAME. No class rolls
# an empty pool any more, and no offer loses its class card.
#
# **BATCH DY §1 ENDED THE FLATNESS: THE MAGE POOL DRAWS SEVEN AND THE OTHER
# THREE DRAW SIX.** Mana Shield joined it — one of seven finished abilities
# that lived only in `CLASS_POOLS`, which had no exit and is deleted (§3). It
# meets this block's own authoring rule without an argument: untied, general,
# reading no passive, and off-theme for no Mage spec. **THE PER-CLASS
# EXPECTATION IS A TABLE NOW RATHER THAN A MULTIPLE** —
# `test_batch_cd.PER_CLASS_DEPTH` — for the same reason the spec half became
# one at DO. **DO NOT WRITE `4 * 6` AGAIN.**
#
# **THE DRAFT IS 184 AS OF BATCH LV (159 spec + 25 class-wide), AND NOTHING IS
# OWED.** LV put Brand of Judgment and Bloom on the Cleric's class shelf and Tar Pit on the Hunter's; it was 181 at JQ. JQ put Forsake on the Cleric's class shelf and Read the Tell on the
# Warrior's; it was 179 from IF §2 (159 + 20). IF §2 put Smoulder, the designer's card, on the Pyromancer's shelf; it
# was 178 from HL §1, when Guard Change began travelling with the Stances again;
# HB §2 put Tripwire on the Survivalist's shelf when Summon Companion
# took its class-kit slot; it was 178 at GS (158 + 20), when GS §1 put the 29
# cards that stopped travelling with an engine on their
# lineages' shelves, none of them authored; it was 149 of 149 at GN (129 + 20).
# GN moved five class-wide cards into the class kits
# (`CLASS_KITS`), so the class half went 25 -> 20 without a card being deleted;
# it was 154 of 154 at DY (129 + 25) and 149 of 149 at DS (125 + 24). Tranche 3 closed with the Warrior third at 120 of 120,
# every spec pool eight deep; DO's twenty-two ex-talent-grants took the spec
# half to 118. **DR MOVED IT TWICE IN ONE BATCH AND THE NET WAS +1**: down one
# for the retirement of a strict duplicate in the Cryomancer's pool (§2), up
# two for the Swordmaster's new axes (§4). **DS ADDS SIX AT ONCE — two to each
# of the three HUNTER pools**, which were the three shallowest in the game and
# the only three still reading eight; they read TEN now, matching the Cleric
# class. **DY ADDS FOUR MORE TO THE SPEC HALF AND ONE TO THE CLASS HALF, NONE
# OF THEM AUTHORED** — Rallying Shout to the Warden (9 -> 10), Arcane Surge and
# Reality Fracture to the Arcanist (10 -> 12), Divine Wrath to the Devout
# (10 -> 11), Mana Shield to the Mage class pool (6 -> 7). **THE SHALLOWEST
# SPEC POOL IN THE GAME IS TEN NOW**, and no spec pool is below eight.
#
# THE TARGET IS 120, NOT ~96, AND BATCH CD CORRECTED IT HERE (§2). The ~96 came
# from an older assumption of SIX spec cards per spec; CB completed the Mage at
# EIGHT, which makes the spec target 12 x 8 = 96 and the whole draft 96 + 24 =
# 120. test_batch_bt has asserted depth 8 since CB, so the tests encoded the
# right figure while three comments in this file and master.html carried the
# old one.
#
# **WHAT A LATER BATCH CAN STILL BREAK IS NOT THE COUNT BUT THE FLATNESS.** This
# block read "48 ... spec pools remain thin at two apiece" from BR until BW
# corrected it toward the code, and every draft suite's per-spec depth loop has
# been re-pointed SEVEN times since BO — each earlier tranche's asymmetry, then
# the flatness tranche 2 achieved, then CB's new asymmetry, halved at CE,
# quartered at CH, and now GONE. It asserts a flat EIGHT now, so a pool that
# quietly empties trips rather than reading as the old debt returning.
#
# THIS IS A SEPARATE STRUCTURE FROM `SPEC_POOLS` ABOVE AND IT MUST STAY ONE.
# The reason is BO's own: `SPEC_POOLS` feeds the ZONE-BOSS pick, so dropping
# draft cards into it would silently re-weight every boss offer in the game as
# a side effect of a draft change. THE TIDY-LOOKING EDIT A LATER BATCH WOULD
# MAKE — folding the boss pools and the draft pools into one — IS EXACTLY THE
# ONE THIS COMMENT EXISTS TO REFUSE.
#
# **THE SISTER WARNING THIS BLOCK CARRIED FROM BQ TO DX NAMED A THIRD DICT,
# `CLASS_POOLS`, AND THAT DICT IS GONE (DY §3).** The warning is kept, pointed
# at the structure that is still live, because the hazard was never about which
# dict it was: it is that two pools feeding two different channels look like
# duplication to anyone who has not read which channel reads which.
#
# THE AUTHORING RULES, RECORDED WITH THE CONTENT THEY GOVERN: a class-wide
# ability is DELIBERATELY UNTIED AND GENERAL — Mirror Image, not Frostbolt.
# The test is whether it would read as off-theme for ANY spec of that class; if
# a Pyromancer drawing it would feel like he wandered into the wrong tree, it is
# a spec ability. **The rule's second half — that they are written WEAKER than
# spec abilities and unconditional — is RETIRED at HD §1, by the designer's
# ruling.** It read: they feed no passive (a Barrier does nothing for Overburn,
# a heal nothing for Ruin), so at equal power they would be a safe default that
# dilutes every build — the pick you took while your engine was not online. GP
# merged the pools and there is no such fallback: a class-wide card is just a
# card of its class's one pool. They are still authored weaker, and the
# rebalance GP recorded as owed stays owed (`CLAUDE.md` keeps the rule, struck).
const CLASS_DRAFT_POOLS := {
	"warrior": ["Battle Trance", "Rally", "Charge", "Cleave", "Warcry",
		"Ironclad",
		# BATCH JQ §3 — the punish on a cooling move (the designer's answer; the card and its class the batch's, ruled owed).
		"Read the Tell"],
	# BATCH DY §1 — THE CLASS HALF STOPS BEING A FLAT MULTIPLE, AND MANA SHIELD
	# IS WHY. It was one of the seven vaulted abilities reachable nowhere, and
	# it is the ONE of the seven that meets this block's own authoring rule
	# without an argument: untied, general, and off-theme for no Mage spec. It
	# reads no passive — damage taken becomes Mana — so it feeds nothing and
	# dilutes nothing, which is exactly what a class-wide card is for.
	# **NO DUPLICATION EXISTS ANYWHERE**: derived over the whole corpus, it is
	# the only ability in the game that converts damage taken into Mana.
	# The Mage pool reads SEVEN; the other three still read six. (DY's figures: since GN the Mage's reads five and the
	# Cleric's three, and since JQ the Warrior's seven and the Cleric's four.)
	# BATCH GN — FIVE CARDS LEFT FOR THE CLASS KITS, AND A POOL IS THE WHOLE
	# SUPPLY OF A HERO WHO TOOK A SPINE. Magic Barrier (Nexus Ward since GN) and
	# Magic Missiles left the Mage's, which reads FIVE; Ministration, Unburden
	# and Consecration left the Cleric's, which read THREE — so a Cleric who
	# took Sanctity drew his whole run from Chastise, Exhortation and Undying
	# Vigil. The ruling named that cost. `CLASS_KITS` is where they went. Since
	# JQ the Cleric's reads four, Forsake beside them.
	"mage": ["Mirror Image", "Mana Well", "Dispel", "Blink", "Mana Shield"],
	# BATCH JQ §1 — and Forsake, the kill that denies (the designer's answer; the card and its class the batch's, ruled owed).
	"cleric": ["Chastise", "Exhortation", "Undying Vigil", "Forsake",
		# BATCH LV — the designer's two (design/content-designs.md): the Retaliation dip that lays Ruin, and Renewal's harvest.
		"Brand of Judgment", "Bloom"],
	"hunter": ["Field Dressing", "Camouflage", "Aimed Volley", "Bola",
		"Hunter's Mark", "Arcane Arrows",
		# BATCH LV — the designer's: the Hunter's Burn feeder.
		"Tar Pit"],
}

# ══ BATCH GP — THE TWO DICTS ABOVE ARE SHELVES OF ONE POOL ══════════════════
#
# **RULED: THE THREE SPEC POOLS AND THE CLASS-WIDE POOL OF A CLASS ARE ONE
# POOL.** A hero draws from every card of his class. `draft_pool()` below is
# THE pool and the only thing a draw may read; `spec_draft_pool()` and
# `class_draft_pool()` still return exactly what they always returned, and what
# they return is now a SHELF — where a card was authored, not a channel it is
# drawn from. **A reader that takes `spec_draft_pool(his spec)` for "what this
# hero can be offered" is wrong and still passes**, which is why `check_gp` §1
# asserts the draw reads `draft_pool` and nothing else.
#
# **AND THE CLASS-WIDE CARDS LOSE THEIR SPECIAL STATUS WITH THE MERGE**
# (ruled). They are ordinary cards in the pool: no share, no seam, no separate
# tier. `CLASS_DRAFT_SHARE` and `Run.draft_card_is_class` STOOD HERE AND WENT
# WITH THE MERGE — one card in four was the rule that kept a six-card shelf
# reachable beside a twelve-card one, and one pool has nothing to ration.
#
# **WHAT THAT COSTS, RECORDED RATHER THAN DISCOVERED.** EB §1 ruled the
# protected core is the baseline, and the authoring rule above this dict said
# class-wide cards are **written WEAKER than spec cards** — deliberately, so a
# safe always-on default could not dilute every build (that half is RETIRED at
# HD §1). In a merged pool that
# reason is gone and they are simply **the worst cards in it**: seven for the
# Warrior (six until JQ), six for the Hunter, five for the Mage, four for the Cleric (three until JQ). **That is
# accepted and is NOT repaired here — it is a rebalance owed** (GN's ruling 7,
# `docs/state.md`). A later reader finding weak class-wide cards should know
# they were authored that way on purpose.
#
# **THE BOSS POOLS ARE NOT MERGED AND ARE NOT TOUCHED** (ruled). `SPEC_POOLS`
# stays spec-keyed and `roll_spec_ability_offer` still reads it, which is the
# whole of BO's warning above this dict still standing: two pools feeding two
# different channels look like duplication to anyone who has not read which
# channel reads which. THE MERGE JOINED THE DRAFT'S TWO, NOT THE GAME'S THREE.
#
# **THE DEPTHS, DERIVED** (`check_gp` §1 derives them again every battery, and
# no figure here is authored twice): Warrior 43, Mage 52, Cleric 46, Hunter 43
# — 184, which is `SPEC_DRAFT_POOLS`' 159 plus `CLASS_DRAFT_POOLS`' 25 with no
# card in both (LV put Brand of Judgment and Bloom on the Cleric's class shelf and Tar Pit on the Hunter's; JQ put Read the Tell on the Warrior's class shelf and Forsake on the Cleric's). **GP's merge made them 38 / 41 / 34 / 36 and GS §1 added the 29
# cards that stopped travelling with an engine** — 5 / 10 / 9 / 5 — each on the
# shelf of the lineage that opened with it; **HB §2 added Tripwire to the
# Hunter's** when it left his class kit; HL §1 took Guard Change off the
# Warrior's (it travels with the Stances); **IF §2 added Smoulder to the Mage's**. A hero drew from 13 to 18 before the
# merge (his lineage's shelf plus his class's) and a spine-taker from 3 to 6.
# **AND WHAT HE CAN BE OFFERED IS NARROWER THAN THE POOL**, because of the gate
# below: holding no engine at all he is offered 39 of the Warrior's 43 (38 of 42 until JQ; 40 of 43 until
# HD §1 ruled Guard Change and Lunge the Stances holder's), 39 of
# the Mage's 52, 32 of the Cleric's 46 (30 of 44 until LV) and 36 of the Hunter's 43 (35 of 42) — and a
# Sharpshooter, who fields no companion (HB §4), fewer again (`COMPANION_READ`).
static func draft_pool(class_key: String) -> Array:
	var out: Array = []
	for spec in SPEC_IDS.get(class_key, []):
		out.append_array(SPEC_DRAFT_POOLS.get(String(spec), []))
	out.append_array(CLASS_DRAFT_POOLS.get(class_key, []))
	return out


# ══ BATCH GP §2 — A CARD THAT READS AN ENGINE IS OFFERED ONLY TO A HERO WHO
#                 HOLDS IT ═══════════════════════════════════════════════════
#
# **RULED, AND IT IS WHAT KEEPS A WIDE POOL FROM BEING A POOL OF DEAD CARDS.**
# A Warrior draws from all 43; a card that READS an engine is offered only if he
# holds that engine, because offering a Ruin card to a Cleric without Ruin is
# offering a card that does nothing.
#
# **THE POPULATION WAS DERIVED AT THE READ SITE AND DRIVEN, NOT TAKEN FROM A
# FIELD.** CN found 137 abilities a field-level test misjudges because they
# resolve inside a special handler, and GL's own passes disagreed on three
# cards. Every one of the 149 was cast on a hero of its class holding NO engine,
# **and GS §1's 29 were cast the same way when they entered the pool — three
# rows came of it (Death Ray, Hymn of Hope, Resurrection)**,
# on a board dressed so that a no-op could only be the engine's fault (enemies
# burning, chilled and poisoned; allies at half health and afflicted; a
# companion standing); then each candidate was cast again with the engine held
# and its own meter open. **The table is what those two arms disagreed about**
# (`docs/reports/GP.md` §2). `check_gp` §2 drives both arms for every row.
#
# **THREE GROUPS, AND ONLY THE FIRST IS IN THIS TABLE — BUT FOR THREE RULED ROWS:**
#   · CANNOT WORK WITHOUT THE ENGINE — refused at the usability door, or it
#     resolves and the log says it did nothing. **Gated: these 39** (GP's 34,
#     GS's three, and HE §3's two zone-boss cards — the table's last block).
#   · HALF-WORKS — Drumfire and Calibrating Shot fire and bank no Focus. **NOT
#     gated**: a card that still does most of its job is a legitimate offer (GM's
#     narrowing). *Boil Over stood here until HZ §2 made it a Rage dump: it reads
#     no engine now, and pays every Warrior alike.*
#   · FEEDS an engine without reading it — Blight the Well marks Ruin through
#     the generic hook, Call the Wilds summons at 0 Loyalty, every fire card
#     builds the Overburn field. **NOT gated**: they work for anyone and they
#     pre-arm an engine a hero might later draft.
#
# **BATCH HD §1 — TWO ROWS ARE THE DESIGNER'S RULING, NOT THE DERIVATION, AND
# EACH SAYS SO IN ITS OWN `ruled` FIELD.** Guard Change and Lunge are offered only
# to a hero holding the Stances engine (`seasoned`). **Both HALF-WORK without it**
# — Guard Change still lands its 15 Break damage and flips a guard that only a
# card reads, and Lunge still strikes, always down its Aggressive branch — so the
# cast test that found the other 37 would have left both in the second group. They
# are here because the stance pieces are ruled the Stances holder's, and
# `check_gp` §2 drives them as rulings (the offer both ways, and the half they
# keep without the engine printed as the reason the row is a ruling) rather than
# as a pair that should read apart. **A row carrying `ruled` is never evidence
# for the derivation, and the derivation is never evidence against it.** *BATCH
# HE §2 ruled a third the same way — Mark of the Hunt, Pack Bond's holder's — and
# HF §7 undid it: the premise was wrong (the card half-works with a companion), so
# it is a `COMPANION_READ` row now. BATCH HF §7 rules Venom Coating Trapper's.*
#
# **THE GATE IS THE HOLDER'S, AND THAT IS EXACTLY RIGHT HERE FOR A REASON WORTH
# WRITING DOWN.** Five of the eight producers are PARTY-level in the code
# (`_living_hero_passive("permafrost")`, `_living_devout`, `_living_occultist`,
# the Mercy holder, the Focus holder), so the strict reading would be "somebody
# in the party holds it". The party is ONE HERO PER CLASS — `draft_screen`'s
# ROSTER greys a picked class out — and every engine belongs to one class, so
# the hero drafting IS the only possible holder of his class's engines. The two
# readings coincide. **They stop coinciding the day two heroes of one class can
# be seated**, and this comment is where that day is met.
#
# **WHAT IS DELIBERATELY NOT IN IT.** Covering Guard reads `block_chance`, a
# STAT — `_live_block_chance` is `block_chance + _plating_slice`, and only the
# Warden declares 0.10 — so a spine-taker lends a 0% block and a Warden without
# Heavy Plating lends 10%. That is FP's `block_chance` finding and `PROTECTED_CORES`'
# own documented hole (*the enabler concept has to cover STATS, not only
# abilities*), NOT an engine read, and gating on it would be a second mechanism.
# Battle Poise and Counter Time need the DEFENSIVE guard, which Formless,
# Precision Strike, Feint and Wheeling Cut all reach with no engine at all —
# four cards in the same merged pool — so they are conditional on a CARD, not on
# an engine.
const ENGINE_READ := {
	# PERMAFROST — `_holds` is filled only by `_hold_freeze`, and `_freeze_holds`
	# refuses to fill it unless a Glacial Hold holder lives. Four are refused at
	# the door; Deep Winter resolves and says "he holds nothing, so there is no
	# prison to copy".
	"Winter's Toll": {"engine": "permafrost", "why": "bills a hold; refused with `_holds` empty"},
	"Rimebinding": {"engine": "permafrost", "why": "copies a hold; refused with `_holds` empty"},
	"Cryoclasm": {"engine": "permafrost", "why": "moves a prison; refused with `_holds` empty"},
	"Shatter": {"engine": "permafrost", "why": "the mass release; refused with `_holds` empty"},
	"Deep Winter": {"engine": "permafrost", "why": "copies a prison; resolves into nothing without one"},
	# RESONANCE — the meter is installed by `_spawn_units` only for a holder
	# (`cfg["second_resource_name"] = "Resonance"`), so every one of these reads
	# a bar that does not exist. Two are refused at the door; five resolve and
	# pay zero (+0 Resonance, -0%, "nothing to share", "no Resonance to set").
	"Arcane Bolt": {"engine": "resonance", "why": "priced per stack; refused below 1"},
	"Unmaking": {"engine": "resonance", "why": "priced per stack; refused below 1"},
	"Threshold": {"engine": "resonance", "why": "sets the meter; \"he holds no Resonance to set\""},
	"Null Field": {"engine": "resonance", "why": "5% mitigation a stack; -0% at none"},
	"Inner Arcane": {"engine": "resonance", "why": "banks Resonance; +0 at none"},
	"Overcharge": {"engine": "resonance", "why": "the storm feeds on itself; +0 at none"},
	"Resonant Field": {"engine": "resonance", "why": "shares his own bonus; \"nothing to share\""},
	# BATCH GS §1 — out of the Arcanist's opening kit and into the pool, and
	# refused at the door below `DEATH_RAY_STACKS` exactly as GM's bound-card
	# table said; the gate is at the offer now rather than at the kit.
	"Death Ray": {"engine": "resonance", "why": "refused below 8 Resonance; only the engine gives a Mage the meter"},
	# MERCY — the same install, for the Holy Cleric. Divine Plea is priced in it
	# (`faith_cost` 2) and refused; the rest resolve and say they hold none.
	# Intercession's hook is stamped only when a hero carries Mercy
	# (`_spawn_units`) and `_on_intercession_save` needs 1 to pay.
	"Divine Plea": {"engine": "mercy", "why": "costs 2 Mercy; refused against an absent bar"},
	"Shared Grief": {"engine": "mercy", "why": "pays health FOR Mercy; \"holds no Mercy to gain\""},
	"Divine Presence": {"engine": "mercy", "why": "a Mercy drip; \"no Mercy to keep the watch for\""},
	"Alms": {"engine": "mercy", "why": "wards the ally who earned Mercy at the cap"},
	"Intercession": {"engine": "mercy", "why": "the refusal is paid in Mercy; unhooked without it"},
	# BATCH GS §1 — out of the Holy's opening kit and into the pool; both are
	# priced in Mercy and refused at the door against an absent bar (driven).
	"Hymn of Hope": {"engine": "mercy", "why": "costs 1 Mercy; refused against an absent bar"},
	"Resurrection": {"engine": "mercy", "why": "costs 1 Mercy; refused against an absent bar, a hero down or not"},
	# CONVICTION — `_gain_faith` returns at once with no Devout standing, and
	# `_grant_divine_shield` is the ONLY writer of a barrier's `divine` flag:
	# it is reached from Divine Shield (conviction's enabler, which travels with
	# the engine) and from Mantle, which itself refuses with no Devout.
	"Blessing of the Faithful": {"engine": "conviction", "why": "spends 3 Faith; refused below it"},
	"Aegis Reversal": {"engine": "conviction", "why": "spends a DIVINE barrier; nothing else stamps one"},
	"Elevation": {"engine": "conviction", "why": "hands over Faith; \"no Devout stands, so Faith pays nothing\""},
	"Mantle": {"engine": "conviction", "why": "a real divine shield; \"finds nobody to lay it on\""},
	"Ordination": {"engine": "conviction", "why": "grants Faith; \"finds nobody to ordain\""},
	# OLD GODS — `_gain_ruin` returns at once with no Occultist standing, so no
	# enemy carries a mark for either of these to spend. Both refused.
	"Transference": {"engine": "old_gods", "why": "moves a Ruin mark; refused with none on the field"},
	"Requiem": {"engine": "old_gods", "why": "consumes a Ruin mark; refused with none on the field"},
	# PACK — `_gain_loyalty` returns at once without the engine, so a companion
	# summoned without it — by Summon Companion, every Hunter's kit card since
	# HB, or by Call the Wilds — stands at 0 Loyalty forever. THE COMPANION IS
	# NOT THE GATE (Twin Hunt, Savage Sweep, Bloodbond and Call the Wilds itself
	# all work at 0 bond); the BOND is. Ghostpack's payout sits inside
	# `has_engine("pack")` in the strike loop — the status lands and does nothing.
	# **A COMPANION HAS A SECOND GATE SINCE HB, AND IT IS NOT AN ENGINE HELD BUT
	# ONE ABSENT**: the Sharpshooter dismisses the pet, so a row here also needs
	# a companion on the field, and `COMPANION_READ` below says which do.
	"Unleash": {"engine": "pack", "why": "spends a bond; refused below 1 Loyalty"},
	"Bring It Down": {"engine": "pack", "why": "\"no bond deep enough to call on\""},
	"Last Howl": {"engine": "pack", "why": "+3% a stack of Loyalty a fallen companion held"},
	"Succession": {"engine": "pack", "why": "50% of the outgoing bond, which is 0"},
	"Ghostpack": {"engine": "pack", "why": "its strike rides the Pack block in `_resolve`"},
	# LETHAL AIM — both `_sharpshooter_focus` call sites sit inside
	# `has_engine("lethal_aim")`, and Focus is installed only for a holder. Each
	# of these lays a mark whose WHOLE payload is Focus.
	"Quarry's Mark": {"engine": "lethal_aim", "why": "doubles Focus from the marked enemy"},
	"Reacquire": {"engine": "lethal_aim", "why": "banks Focus on leaving the named quarry"},
	# HEAVY PLATING — both are read at one site each, and each site is inside the
	# plating block in the strike loop. Anvil holds a climb that never climbs;
	# Recompense is paid for a reset that never happens.
	"Anvil": {"engine": "heavy_plating", "why": "holds the plating climb through a block"},
	"Recompense": {"engine": "heavy_plating", "why": "pays Rage for a plating reset"},
	# BLOOD FRENZY — **THE ROW A BOARD TEST CANNOT FIND, AND IT IS WHY THE TABLE
	# WAS DERIVED AT THE READ SITE AS WELL AS DRIVEN.** Unslaked lands its status
	# and moves the board identically with the engine and without: all it changes
	# is `keep` inside `BattleUnit.frenzy_bonus()`, so the FLOOR ratchets either
	# way. It is inert because nothing READS that floor without the engine —
	# every caller of `frenzy_bonus()` that uses its return is inside a
	# `has_engine("bloodrage")` block, the nameplate chip included. `check_gp`
	# §2c drives it as a damage pair rather than as a board delta for that reason.
	"Unslaked": {"engine": "bloodrage", "why": "raises the Blood Frenzy floor's ratchet; nothing reads the floor without the engine"},
	# THE STANCES — **RULED (HD §1), NOT DERIVED**: the header's last paragraph.
	# Every Warrior was offered both from GP to HD, because neither is refused and
	# neither resolves into nothing without the engine; the designer ruled the
	# stance pieces the Stances holder's. `ruled` names the ruling, so a reader of
	# the table can tell this one from the rows the cast test found.
	# **GUARD CHANGE'S ROW STOOD HERE UNTIL HL §1 AND IS DELETED, NOT ZEROED**: the
	# swap travels with the Stances as their enabler again (`PROTECTED_CORES`), so
	# it is in no pool and there is no offer left for a row to gate. HD's ruling
	# holds by construction — only a Stances holder has it.
	"Lunge": {"engine": "seasoned", "ruled": "HD §1",
		"why": "the stance-keyed thrust — ruled the Stances holder's; without the engine it still strikes, always down its Aggressive branch"},
	# ── BATCH HE §3 — THE ZONE BOSS ASKS THIS TABLE NOW, SO ITS BOSS-ONLY CARDS
	# OWE THEIR ROWS. ──────────────────────────────────────────────────────────
	# GP derived the table over the DRAFT pools, because the draft was the one
	# door that asked it; the boss's first tier asked only the pet half (HC §5).
	# **HE's ruling points the boss at the engine half** (the lineage outlives the
	# engine it was chosen with, so the boss went on offering cards that need one
	# the hero no longer holds), and two cards on a lineage's boss pool and on no
	# draft pool are refused at the usability door on every board without their
	# engine — GT §3's own derivation, which `check_gt` §3 re-derives every
	# battery, has had both in `SITS_OUT` since GT. **A card the door refuses
	# without its engine owes a row here** (the charter block's rule), and until
	# the boss asked this table the row would have gated nothing. Derived, not
	# ruled: each reads apart with its engine and without, as every row above.
	"Stabilize": {"engine": "resonance", "why": "vents Resonance above 2; refused without the meter, which only the engine installs"},
	"Primal Surge": {"engine": "pack", "why": "spends a companion's Loyalty; refused with none, and none is gained without the engine"},
	# ── BATCH HF §7 — MARK OF THE HUNT IS NO LONGER A ROW HERE. ────────────────
	# HE §2 ruled it Pack Bond's on the premise that it paid nothing without the
	# engine; HE itself found the companion's halves read no engine, so it
	# HALF-WORKS for every Hunter who fields a companion — and a card that
	# half-works is a legitimate offer (GP). The designer undid the gate: it is a
	# `COMPANION_READ` row below (HB's pet gate withholds it from a Sharpshooter),
	# and its Pack Bond half pays only while Pack Bond is equipped, as its read
	# site always did.
	# ── BATCH HF §7 — RULED, NOT DERIVED: VENOM COATING IS TRAPPER'S. ──────────
	# The cast lands with no engine — it lays its coating — so the cast test never
	# found it (GP's *a row whose payout is a later strike* shape): everything the
	# coating DOES is read inside Trapper's block in the strike loop, the
	# Survivalist's on-hit package. HE found it offered at his zone boss to heroes
	# who could not use it. The designer ruled it the rule every engine-reading
	# card takes — offered only while Trapper is equipped, at every door this table
	# is asked at, the zone boss's included (HE §3).
	"Venom Coating": {"engine": "trapper", "ruled": "HF §7",
		"why": "ruled Trapper's — the cast lays a coating with no engine, and every poison it promises is read inside Trapper's on-hit block"},
}


# Whether a row is the designer's ruling rather than the cast test's finding
# (BATCH HD §1). `offerable` gates both kinds the same way; only the instruments
# that DERIVE the table need to tell them apart.
static func engine_read_ruled(card_name: String) -> String:
	return String(ENGINE_READ.get(card_name, {}).get("ruled", ""))


# The engine a card reads, or "" for a card that reads none. THE ONE ANSWER, so
# the offer, the zone-boss fallback and `check_gp` cannot disagree.
static func engine_read(card_name: String) -> String:
	return String(ENGINE_READ.get(card_name, {}).get("engine", ""))


# What a hero holding `engines` may be offered out of `names`. A card reading no
# engine is always offered; a card reading one is offered only to its holder —
# and so is a card RULED its holder's (Guard Change and Lunge, HD §1), by the
# same row and the same test.
# **AND SINCE HB A CARD THAT NEEDS A COMPANION IS NOT OFFERED TO A HERO WHO HAS
# DISMISSED THE PET** (`COMPANION_READ`, `dismisses_pet`): the negative of the
# engine test, asked beside it rather than folded into it.
# **feat/shared-mechanics — AND A CARD FEEDING ON A MECHANIC ITS CLASS HAS NO ACCESS TO IS NEVER OFFERED** (`access_ok`, the
# design's *no access means no payoffs*), at this one door, which the roll and the answer both ask.
static func offerable(names: Array, engines: Array) -> Array:
	return names.filter(func(n):
		var e := engine_read(String(n))
		if e != "" and not engines.has(e):
			return false
		if not access_ok(String(n)):
			return false
		return not pet_withholds(String(n), engines))


# **THE PET HALF OF `offerable`, ON ITS OWN (BATCH HC §5).** Whether a hero whose
# slotted engines are `engines` is kept from `card_name` because it needs a
# companion and he has dismissed the pet. `offerable` asks it beside the engine
# test, and **the zone boss's first-tier offer asks it ALONE** — the designer
# ruled that the pet gate reaches that door while the boss pools stay spec-keyed
# (GP), so the engine half is not asked there. One answer, two doors.
static func pet_withholds(card_name: String, engines: Array) -> bool:
	return reads_companion(card_name) and dismisses_pet(engines)


# ══ BATCH HB §3/§4 — A CARD THAT NEEDS A COMPANION ═══════════════════════════
#
# **EVERY HUNTER HAS A PET, SO A CARD THAT NEEDS ONE IS NO LONGER GATED ON PACK
# BOND — EXCEPT WHERE IT READS THE BOND ITSELF.** Until HB the only companion
# a Hunter could field without Pack Bond came from an earned Call the Wilds,
# which is why GP left the companion cards ungated (GS: Kill Command was
# already offered to any Hunter). HB generalises that: the rows above that
# read LOYALTY or the BOND (`ENGINE_READ`'s PACK rows) stay gated on Pack Bond,
# and everything below that reads only A COMPANION is offered to every Hunter
# who fields one.
#
# **THE SHARPSHOOTER FIELDS NONE, SO THIS IS THE NEGATIVE GV'S GATE COULD NOT
# EXPRESS.** `ENGINE_READ` holds the one engine a card NEEDS; it has no slot for
# an engine that KILLS a card, and "is a pet present" is exactly that — no
# dismisser equipped. So it is a table of its own, asked by the same two doors:
# `offerable` withholds every row from a hero who has dismissed the pet, and
# `sits_out` benches the rows whose `door` is true — the cards the usability
# door refuses on every board with no companion standing — for as long as he
# holds the dismisser, on GT §3's rule (an earned card is kept and sits out; it
# is never destroyed). **A row with `door` false resolves and pays nothing**,
# which is an offer's business and not a seat's (GP's groups: CANNOT-work is
# gated; a card that half-works is not a row at all).
#
# **DERIVED BY CASTING, NEVER BY READING A NAME** (`docs/reports/HB.md` §3): every
# card a Hunter can earn cast on a hero holding Pack Bond, once with a companion
# standing and once with none, on the same board and the same dice; a row is a
# card that did something with the companion and nothing — or was refused —
# without it. The bond rows are here too, because a bond needs a companion as
# well as the engine: a hero holding Pack Bond AND Lethal Aim has no pet, and
# offering him a bond card would be offering a card that does nothing.
const COMPANION_READ := {
	# REFUSED AT THE DOOR WITH NO COMPANION STANDING — `_ability_usable` reads
	# `_beasts(u)`, `kinds_summoned` or the deepest bond, and since HB the summon
	# door refuses a hero who has dismissed the pet outright.
	"Kill Command": {"door": true, "why": "orders the companion; refused with none standing"},
	"Twin Hunt": {"door": true, "why": "the Hunter and the companion strike as one; refused with none standing"},
	"Savage Sweep": {"door": true, "why": "the companion sweeps; refused with none standing"},
	"Bestial Wrath": {"door": true, "why": "unleashes the companions' wrath; refused with none standing"},
	"Spirit Bond": {"door": true, "why": "binds the Hunter to the companions; refused with none standing"},
	"Ghostpack": {"door": true, "why": "every companion fielded this battle strikes as a ghost; refused with none fielded"},
	"Call the Wilds": {"door": true, "why": "fields a companion; the summon door refuses a Hunter who has dismissed the pet"},
	"Unleash": {"door": true, "why": "spends the deepest bond; refused with no companion to hold one"},
	"Primal Surge": {"door": true, "why": "spends a companion's Loyalty; refused with no companion to hold any"},
	# RESOLVES AND PAYS NOTHING — each lays a status or reads a bond whose payout
	# needs a companion on the field, so the card is dead for a Hunter who fields
	# none; it is an offer's business and not a seat's.
	"Bloodbond": {"door": false, "why": "the Hunter takes a blow meant to fell the companion; with none there is no blow to take"},
	"Bear the Brunt": {"door": false, "why": "the deepest bond takes the blow meant to fell the Hunter; with no companion the guard is never spent"},
	"Bring It Down": {"door": false, "why": "calls on the deepest bond; says there is none with no companion"},
	"Last Howl": {"door": false, "why": "pays for a companion that falls; none can fall with none fielded"},
	"Succession": {"door": false, "why": "hands a bond on at a swap; nothing is swapped with no companion"},
	# BATCH HF §7 — RULED (`ruled`), AND THE ONE ROW THAT SITS OUT THOUGH ITS DOOR
	# OPENS (`seat`). Offered to every Hunter who fields a companion — HB's pet gate
	# withholds it from a Sharpshooter, which also closes HE's finding that it was
	# offered beside Lethal Aim only to sit out. Its door never refuses it (the mark
	# lands with no companion), so `door` is false, as the cast finds; but beside a
	# dismisser it pays NOTHING — the companion's half has no companion, and the
	# hunter's half is Pack Bond's, which sits out there (HC §5) — so a copy
	# already carried sits out beside one, on GT §3's rule that a card that cannot
	# pay says so rather than sitting on the bar. That is the one half of HE §2 the
	# designer's correction did not reach: its wrong premise was about a Hunter
	# WITH a companion.
	"Mark of the Hunt": {"door": false, "seat": true, "ruled": "HF §7",
		"why": "marks the prey for the companion and the hunter; the companion's half needs a companion, and the hunter's half is Pack Bond's"},
}


# Whether a card cannot pay without a companion on the field. THE ONE ANSWER.
static func reads_companion(card_name: String) -> bool:
	return COMPANION_READ.has(card_name)


# Whether the usability door refuses the card on every board with no companion
# standing — the rows that SIT OUT, rather than merely are not offered.
static func companion_door(card_name: String) -> bool:
	return bool(COMPANION_READ.get(card_name, {}).get("door", false))


# BATCH HF §7 — whether a row sits out beside a dismisser: every row the door
# refuses (`companion_door`), and a RULED row whose door opens but which pays
# nothing there (`seat`: Mark of the Hunt). THE ONE ANSWER for the seat; the
# derivation's question stays `companion_door`'s.
static func companion_seat(card_name: String) -> bool:
	return companion_door(card_name) \
		or bool(COMPANION_READ.get(card_name, {}).get("seat", false))


# Whether a companion row is the designer's ruling rather than the cast's finding
# (BATCH HF §7) — `engine_read_ruled`'s question for this table.
static func companion_read_ruled(card_name: String) -> String:
	return String(COMPANION_READ.get(card_name, {}).get("ruled", ""))


# ══ BATCH GT §3 — A CARD THAT CANNOT BE CAST WITHOUT ITS ENGINE SITS OUT WHILE
#                 THE ENGINE IS GONE, AND RETURNS WHEN IT COMES BACK (ruled) ══
#
# **`ENGINE_READ` GATES THE OFFER; THIS GATES THE SEAT.** A card earned while its
# engine was held is the hero's for the run (EG: an earned card is never lost),
# and since GK an engine can be dropped. A card the usability door refuses on
# EVERY board without its engine is then a card he holds and can never cast —
# GL's dead button, back for the drafted copy. GM §2 ruled the shape for an
# engine's own cards (they left with it and came back when it was slotted); GT
# rules the same for an EARNED one, and it **must not destroy it**: the card
# stays in `bm_abilities` and, if carried, in `bm_equipped`, and the next fight
# simply does not seat it while none of the hero's slotted engines is its own.
# `Run.seated_ability_names` is the one door that asks.
#
# **THE POPULATION WAS DERIVED BY DRIVING THE DOOR, NOT BY READING `why`
# STRINGS.** Every card a hero of the class can earn — the class draft pool and
# every lineage's zone-boss pool, 204 cards — was asked `_ability_usable` on a
# hero holding NO engine, on a board dressed to allow everything an engine does
# not give. Twenty-seven were refused; TEN OF THOSE OPEN WITH NO ENGINE AT ALL
# and are NOT rows: Battle Poise and Counter Time (a drafted Guard Change turns
# the guard Defensive), Reprisal (a heal landed first), Execute (a target under
# 20% health, or Broken), and Kill Command, Twin Hunt, Savage Sweep, Ghostpack,
# Bestial Wrath and Spirit Bond (a companion from an earned Call the Wilds) —
# conditional on a card or a board, never on an engine. The other seventeen are
# below, each opened by its engine held (`check_gt` §3 drives both arms).
# **Two were zone-boss cards `ENGINE_READ` never swept** (Stabilize, Primal
# Surge) — **rows there too since HE §3**, when the zone boss began asking that
# table — and the other fifteen always were; the engines must agree.
#
# **BATCH HE §2 RULED ONE ROW HERE — MARK OF THE HUNT, SITTING OUT WITH PACK BOND —
# AND HF §7 TOOK IT OUT.** The door does not refuse it without the engine, and a
# companion's blows on the marked prey pay with none, so with a companion it
# half-works without Pack Bond and does not sit out. Beside a dismisser it pays
# nothing and still sits out: that is its `COMPANION_READ` row's `seat` (above),
# not a row here. `check_gt` §3 drives a ruled row as a ruling.
#
# **THE SLOT STAYS COUNTED**, as GM §2 left a dropped bound card's: a card that
# sits out is still CARRIED, so `Run.ability_slots_used` counts it. Benching it
# is the player's door to free the slot, and it is free and reversible (EG).
const SITS_OUT := {
	"Winter's Toll": {"engine": "permafrost", "why": "bills a Glacial Hold; only a holder of the engine can hold one"},
	"Rimebinding": {"engine": "permafrost", "why": "copies a Glacial Hold; only a holder of the engine can hold one"},
	"Cryoclasm": {"engine": "permafrost", "why": "moves a Glacial Hold; only a holder of the engine can hold one"},
	"Shatter": {"engine": "permafrost", "why": "releases every Glacial Hold; only a holder of the engine can hold one"},
	"Arcane Bolt": {"engine": "resonance", "why": "priced per Resonance stack; only the engine installs the meter"},
	"Unmaking": {"engine": "resonance", "why": "priced per Resonance stack; only the engine installs the meter"},
	"Death Ray": {"engine": "resonance", "why": "refused below 8 Resonance; only the engine installs the meter"},
	"Stabilize": {"engine": "resonance", "why": "vents Resonance above 2; only the engine installs the meter"},
	"Divine Plea": {"engine": "mercy", "why": "costs 2 Mercy; only the engine installs the meter"},
	"Hymn of Hope": {"engine": "mercy", "why": "costs 1 Mercy; only the engine installs the meter"},
	"Resurrection": {"engine": "mercy", "why": "costs 1 Mercy; only the engine installs the meter"},
	"Blessing of the Faithful": {"engine": "conviction", "why": "spends 3 Faith; no Faith is gained without the engine"},
	"Aegis Reversal": {"engine": "conviction", "why": "spends a divine barrier; only the engine's Divine Shield lays one"},
	"Transference": {"engine": "old_gods", "why": "moves a Ruin mark; no Ruin is laid without the engine"},
	"Requiem": {"engine": "old_gods", "why": "consumes a Ruin mark; no Ruin is laid without the engine"},
	"Unleash": {"engine": "pack", "why": "spends a companion's Loyalty; no Loyalty is gained without the engine"},
	"Primal Surge": {"engine": "pack", "why": "spends a companion's Loyalty; no Loyalty is gained without the engine"},
	# BATCH HF §7 — MARK OF THE HUNT'S RULED ROW (HE §2) IS GONE: with a companion
	# it half-works without Pack Bond, so it no longer sits out when Pack Bond is
	# merely unslotted. Beside a dismisser it still sits out, and that is its
	# `COMPANION_READ` row's `seat` now.
}


# The engine a card cannot be cast without, or "". THE ONE ANSWER.
# **feat/party-picks — EVERY CARD THAT READS A CORE SITS OUT WITHOUT IT** (`draft-and-builds.md` §2): a party pick may
# offer a card that needs a core its hero does not wear, labelled, and such a card sits out until the core is worn. So a
# card with no `SITS_OUT` row answers its `ENGINE_READ` engine here: nothing that cannot pay is seated.
static func sits_out_engine(card_name: String) -> String:
	var e := String(SITS_OUT.get(card_name, {}).get("engine", ""))
	return e if e != "" else engine_read(card_name)


# Whether a seat row is the designer's ruling rather than the derivation's
# finding (BATCH HE §2) — `engine_read_ruled`'s question for this table.
static func sits_out_ruled(card_name: String) -> String:
	return String(SITS_OUT.get(card_name, {}).get("ruled", ""))


# Whether a hero whose slotted engines are `engines` leaves `card_name` out of
# his next fight. **BATCH HB — OR WHETHER HE HAS DISMISSED THE PET THE CARD
# NEEDS**: a `COMPANION_READ` row the door refuses with no companion standing
# sits out while he holds a dismisser, on GT §3's rule, and is seated again the
# moment he unequips it.
#
# **BATCH HE §2 — AND A CARD SITS OUT WITH ITS ENGINE WHEN THE ENGINE ITSELF SITS
# OUT.** An engine that needs the pet (`engine_needs_pet`: Pack Bond) sits out
# beside the one that dismisses it (HC §5), so a row keyed to it sits out there
# too, slotted or not — the ruling's *"let it sit out with Pack Bond"*. **It
# moves no existing row**: Pack Bond's other two (Unleash, Primal Surge) are
# `COMPANION_READ` rows the door refuses with no companion, so each already sat
# out beside a dismisser by the clause above; Mark of the Hunt was the one it
# added. **SINCE HF §7 IT ADDS NONE** — Mark of the Hunt's seat row is gone and
# its sitting out beside a dismisser is the companion clause's (`seat`) — and it
# is KEPT, because it is the rule and not a patch for one card: the day a seat row
# names Pack Bond without being a companion row, it is what sits that row out.
static func sits_out(card_name: String, engines: Array) -> bool:
	var e := sits_out_engine(card_name)
	if e != "" and not engines.has(e):
		return true
	if e != "" and engine_needs_pet(e) and dismisses_pet(engines):
		return true
	# BATCH HF §7 — `companion_seat`, not `companion_door`: Mark of the Hunt's
	# ruled seat sits it out beside a dismisser though its door opens.
	return companion_seat(card_name) and dismisses_pet(engines)


# ---------- THE PROTECTED CORE (Batch BO §2) ----------
#
# EVERY SPEC KEEPS A PROTECTED CORE: its passive, its basic attack, and the
# minimum abilities its passive needs to function. Protected abilities can
# NEVER be dropped, so every drop decision is among EARNED abilities — which
# keeps the choice clean and makes the slot cap unable to break a passive.
#
# THE FAILURE MODE THIS TABLE EXISTS TO PREVENT IS SILENT: a spine that stops
# working because its enabler became draftable. Nothing crashes, nothing logs,
# the spec simply reads as weak. `enablers` is therefore AUTHORED rather than
# derived, and test_batch_bo asserts every named enabler is still in that
# spec's opening kit and in NO draft or spec pool.
#
# ══ BATCH GS §1 — AN ENGINE BRINGS ONLY WHAT IT CANNOT RUN WITHOUT ══════════
#
# **RULED BY THE DESIGNER, AND FOUND IN PLAY: an engine that brings four cards IS
# choosing a spec, which is the thing the merge dissolved.** GK's charter sent
# every card below with its engine, and a lineage opened with its whole opening
# kit besides — the Pyromancer took Fireball in place of Magic Bolt, Detonation,
# Wildfire and Flamewave. **A LINEAGE NOW OPENS WITH ITS ENGINE'S ENABLERS AND
# NOTHING ELSE** (`lineage_opening` below, read by the one kit builder), and every
# card that stopped travelling is on its lineage's shelf in `SPEC_DRAFT_POOLS`,
# where the class pool draws it and the engine gate decides who is offered it.
# The basic-attack overrides went with them: no lineage replaces its class's
# basic any more, and the four cards that did are drafted by name
# (`basic_override_ability`).
#
# **THE TEST, APPLIED PER ENGINE: without the card, and with the class basic and
# the class kit every hero holds, does the engine pay anything at all?** Where
# the answer is no, ONE card travels — the one that produces what the engine
# reads — and where several would each do, which one is the batch's derivation
# and stands PROPOSED until the designer rules it (`docs/reports/GS.md` §1).
# Three were the designer's from the start: Bloodlust for the Berserker,
# Flamewave for the Pyromancer, and the Beastmaster's three summons, the stated
# exception — RETIRED AT HB, when every Hunter's class kit took the pet; GS's
# three derivations were ruled at GT and stand.
#
# TWO COLUMNS:
# · `enablers` — the minimum. An EMPTY list is a real answer: the engine runs on
#   the class basic and the class kit alone. **Quick Shot is the Sharpshooter's
#   and is the Hunter's class basic**, so it is held by every Hunter already and
#   nothing travels with it.
# · `slots` — the bar entries the lineage's opening cards take, which since GS
#   are its enablers alone, so `lineage_slots` (this less the enablers) is zero
#   for every lineage: an enabler sits outside the slot count (the charter). THE
#   BEASTMASTER'S THREE SUMMONS WERE ONE ENTRY, AH's rule since the pools were
#   built; since HB they are one CARD, the class kit's Summon Companion, and
#   the Beastmaster's row has no enabler to count.
#
# THE FAILURE THIS TABLE PREVENTS IS STILL SILENT — an engine that stops working
# because its enabler became draftable — so `enablers` is AUTHORED, and
# test_batch_bo asserts every one is in the opening kit and in NO pool.
const PROTECTED_CORES := {
	# RULED (GS §1): the Berserker brings Bloodlust and no bleed ability. The
	# test alone would send nothing — Blood Frenzy reads his health bar and the
	# Rage he spends — so this row is the ruling, not the derivation.
	"berserker": {"slots": 1, "enablers": ["Bloodlust"],
		"why": "The designer's ruling (GS §1). Blood Frenzy itself reads only his health bar and the Rage he spends, so Bloodlust is the card the ruling sends with it."},
	"warden": {"slots": 0, "enablers": [],
		"why": "Heavy Plating is a Block-chance rule; it reads no ability."},
	# Guard Change travelled until GS as his only UNCONDITIONAL stance swap, and GS
	# sent it to the pool on the test's reading: every battle opens Aggressive, and
	# Aggressive pays from the first blow. **HL §1 SENT IT BACK, FROM PLAY**: the
	# designer took the Stances and could not change stance — the engine is a
	# toggle, and a toggle nobody can press is the engine missing. Which swap
	# travels is a ruling, and GUARD CHANGE IS RULED (HN §2, the designer's): the
	# one unconditional swap — the other three cost Rage, sit on 3- and 4-turn
	# cooldowns and switch as a side effect, so carrying one would bring a damage
	# card the engine can run without. Battle Poise's free pivot firing for every
	# Stances holder from the first fight is ACCEPTED with it.
	"swordmaster": {"slots": 1, "enablers": ["Guard Change"],
		"why": "Seasoned Fighter is a stance toggle, and no Warrior basic or kit card changes stance. Guard Change is the unconditional swap (found in play at HL §1, ruled at HN §2)."},
	# RULED (GS §1): the Pyromancer brings Flamewave and nothing else.
	"pyromancer": {"slots": 1, "enablers": ["Flamewave"],
		"why": "Overburn reads Burn standing on the field, and no Mage basic or kit card lays any. Flamewave lays it on every enemy (the designer's ruling)."},
	"cryomancer": {"slots": 1, "enablers": ["Razor Ice"],
		"why": "Glacial Hold needs four Chilled on one enemy, and no Mage basic or kit card lays any. Razor Ice lays three on one target in one cast (derived at GS, ruled at GT)."},
	"arcanist": {"slots": 0, "enablers": [],
		"why": "Runaway Resonance builds on every damaging cast, and the Mage's own basic is one."},
	"holy": {"slots": 0, "enablers": [],
		"why": "Mercy is gained when an ally falls below half health and pays on every heal she casts, the kit's Heal among them."},
	"inquisitor": {"slots": 1, "enablers": ["Divine Shield"],
		"why": "Conviction builds Faith when Divine Shield absorbs, which is what its own rule says, and no Cleric basic or kit card lays a divine shield (derived at GS, ruled at GT)."},
	"occultist": {"slots": 1, "enablers": ["Hex of Ruin"],
		"why": "Wrath of the Old Gods marks Ruin on debuffs he applies, and no Cleric basic or kit card applies one. Hex of Ruin curses three at once (derived at GS, ruled at GT)."},
	# RULED (GS §1) as the stated exception — "only the absolutely necessary,
	# like the Beastmaster summons" — and RETIRED AT HB, ruled by the designer:
	# every Hunter summons from the class kit's Summon Companion, so the engine
	# that needed a companion no longer has to bring one. It brings nothing and
	# deepens a bond the Hunter already has. The three calls keep their one
	# definition in `spec_abilities("beastmaster")`; they are what the kit card
	# chooses between at the cast (`companion_call`).
	"beastmaster": {"slots": 0, "enablers": [],
		"why": "Pack Bond reads a living companion, and every Hunter but the Sharpshooter summons one from the class kit's Summon Companion (HB). The engine brings nothing: it makes the bond grow."},
	"sharpshooter": {"slots": 0, "enablers": ["Quick Shot"],
		"why": "Lethal Aim counts consecutive single-target attacks, and the Hunter's own basic is the free one that keeps him on a mark."},
	"mystic": {"slots": 0, "enablers": [],
		"why": "Trapper's poison rides being struck, and its breadth term counts statuses from ANY source — including his allies'."},
}


# ══ BATCH GN — THE FOUR CLASS KITS ══════════════════════════════════════════
#
# **EVERY CLASS OPENS WITH THREE GUARANTEED ABILITIES, INSIDE THE SLOT COUNT**
# (ruled by the designer). A hero who took a spine at class selection opened
# with his basic attack alone (GK); a hero whose kit is drafted end to end —
# the pool merge, RULED, NOT BUILT — would too. The kit is the answer to both,
# and it is a protected core by another name: it takes slots, it cannot be
# benched, and it leaves no pool it was never in.
#
# **WHERE EACH CARD CAME FROM, AND WHAT THE MOVE COST.** The Warrior's three
# and the Hunter's three are lineage cores, so no pool moved for them. The
# Mage's Nexus Ward and Magic Missiles and all three of the Cleric's were
# class-wide draft cards, and a card moved into a kit LEAVES `CLASS_DRAFT_POOLS`
# — which is the whole supply of a hero who took a spine. Magic Burst is new
# and is defined in `class_kit_ability` below.
#
# **A CARD KEEPS ITS ONE DEFINITION WHERE IT WAS** (the AK resolver rule): the
# six cores in `spec_abilities`, the five former class-wide cards in
# `draft_ability`. This table names them and `class_kit` resolves them through
# `pool_ability`, so the kit and the lineage kit are the same objects.
#
# **A KIT CARD IS HELD ONCE, AND THE DEDUPE FOLLOWS THE CARD.** `opening_kit`
# skips a kit card the hero already opened with, by name, whatever route it
# arrived by. **SINCE BATCH GS NO LINEAGE OPENS WITH A KIT CARD** — a lineage
# opens with its engine's enablers and nothing else (`PROTECTED_CORES` below),
# and no enabler is a kit card — so the Warden's Mocking Blow and Crushing Blow,
# the Sharpshooter's Powershot, the Survivalist's Snare Trap and the
# Swordmaster's Pommel Strike are held as KIT cards by every hero of the class,
# and `kit_slots` counts all three.
#
# **BATCH HB — EVERY HUNTER HAS A PET (ruled by the designer).** The Hunter's
# third kit card is SUMMON COMPANION, one card that calls Ursus, Canis or Aguila
# — the Hunter chooses at the cast — and it took TRIPWIRE's slot: Tripwire only
# pays when enemies come to the Hunter, and a companion is what brings them, so
# it went to the Survivalist's shelf of the class pool (GS §1's rule: a card
# that stops travelling lands somewhere). **The kit is the one place the pet
# comes from**, so Pack Bond brings nothing (`PROTECTED_CORES`), and **the
# Sharpshooter is the one engine that dismisses it** (`PET_DISMISSERS` below):
# a hero holding Lethal Aim opens without the card, and the slot it held is
# free for a drafted one — `class_kit_names_for` is that kit and `kit_slots`
# counts it. `CLASS_KITS` itself still names all three: it is the CLASS's kit,
# and what a given hero opens with is the class's kit less what his engines
# dismiss.
#
# **BATCH GS §2 — BLOODLUST LEFT THE WARRIOR'S KIT AND POMMEL STRIKE TOOK ITS
# PLACE (ruled by the designer).** Bloodlust was a Berserker card wearing a
# class card's slot; it is the Berserker's enabler now, so it reaches a Warrior
# with the Rune of the Berserker and no other. Pommel Strike keeps its one
# definition where it was, the Swordmaster's `spec_abilities`, and resolves
# through `pool_ability` as the Warden's two always have.
#
# **THE CLERIC'S KIT HAS NO DAMAGE CARD, AND THAT IS THE RULING, NOT AN
# OVERSIGHT.** He is a support class: he attacks with Smite, his basic, and
# drafts damage if he wants it.
const CLASS_KITS := {
	"warrior": ["Crushing Blow", "Pommel Strike", "Mocking Blow"],
	"mage": ["Magic Burst", "Nexus Ward", "Magic Missiles"],
	"cleric": ["Heal", "Unburden", "Consecration"],
	"hunter": ["Powershot", "Snare Trap", "Summon Companion"],
}


# ══ BATCH HB — THE PET, AND THE ENGINE THAT DISMISSES IT ═════════════════════
#
# **`PET_CARD` IS THE ONE CARD A COMPANION COMES FROM.** One card, three calls:
# the Hunter chooses the companion at the cast, and a second cast with another
# chosen swaps the one standing out, exactly as the three separate summons did.
# The three calls keep their one definition each in `spec_abilities("beastmaster")`
# (`companion_call` reads them), so the arrival, the stats and the text of each
# companion did not move a byte; the card takes the price the three already
# shared (20 Mana, cooldown 3, initiative 3.0), so no magnitude moved either.
#
# **ONLY THE SHARPSHOOTER DISMISSES THE PET (ruled by the designer).** A hero
# whose slotted engines hold one of `PET_DISMISSERS` opens without `PET_CARD`, and
# the battle's summon door refuses him every other way to field one — Call the
# Wilds included — so a Sharpshooter has no companion at all. **The slot the card
# held is his for a drafted card**: `kit_slots` counts the kit he holds, not the
# class's.
const PET_CARD := "Summon Companion"
const COMPANION_KINDS := ["ursus", "canis", "aguila"]
const PET_DISMISSERS := ["lethal_aim"]
# **BATCH HF — A FOURTH CHOICE A RUNE ADDS, KEPT APART FROM THE THREE THE CARD
# ALWAYS OFFERS.** Tusk and Bristle adds Aper to Summon Companion; `COMPANION_KINDS`
# stays the three every Hunter with a pet can call, so every reader of "the three"
# still reads three, and this list is what the doors ask beside it — the summon
# door and `_ability_usable` (is this a companion at all) through
# `is_companion_kind`, and `battle._summon_choice` (may THIS hunter call it)
# through the rune — by `battle._pack_kinds` since JZ §3, which Ghostpack's ghosts and Call of
# the Wild ask too; Kill Command orders whatever stands, and Aper stands only through the call.
const RUNE_COMPANION_KINDS := ["aper"]


# Whether `kind` names a companion any Summon Companion cast can field — the
# three, or one a rune adds. THE ONE ANSWER for the doors that ask "is this a
# companion", which are not the doors that ask "may he call it".
static func is_companion_kind(kind: String) -> bool:
	return COMPANION_KINDS.has(kind) or RUNE_COMPANION_KINDS.has(kind)

# **BATCH HC §5 — THE ENGINES THAT NEED A COMPANION, AND ONE IS.** Pack Bond deepens
# a bond, and with a dismisser equipped there is no bond to deepen: the designer
# ruled the pairing LEGAL AND VISIBLE — offered, held and slotted as ever, and
# marked as sitting out with GX's tell (`Runes.sits_out`). **Derived at the read
# site, not from the brief**: every `has_engine("pack")` read in `battle.gd` goes
# through a companion — the three boons (`_bond_reach` reads a living, avenged or
# remembered companion), Loyalty's growth, the conversion, the ghost strikes and
# the party's crit share — **except one: Mark of the Hunt's Mana on every strike
# at the marked prey sits inside the engine test and needs no companion**, so a
# hero who carries that card (a Beastmaster boss-pool card) still draws it from
# Pack Bond beside Lethal Aim. That is reported (`docs/reports/HC.md` §5), not
# changed: no card or engine moves here.
const PET_ENGINES := ["pack"]


# Whether a hero whose SLOTTED engines are `engines` has dismissed the pet. The
# negative of GV's question — "is a pet present" is "is no dismisser equipped"
# — and THE ONE ANSWER to it: the kit builder, the slot count, the offer, the
# seat and the battle's summon door all ask here.
static func dismisses_pet(engines: Array) -> bool:
	for pid in PET_DISMISSERS:
		if engines.has(String(pid)):
			return true
	return false


# Whether engine `pid` cannot pay without a companion on the field (HC §5). THE ONE
# ANSWER; `Runes.sits_out` asks it of an engine rune.
static func engine_needs_pet(pid: String) -> bool:
	return PET_ENGINES.has(pid)


# The call a Summon Companion cast makes for `kind` — the companion's own
# definition, read out of `spec_abilities("beastmaster")` where it has always
# been, or null for a kind that is not one of the three.
static func companion_call(kind: String) -> Ability:
	var want := "Summon " + kind.capitalize()
	for ab in spec_abilities("beastmaster"):
		if ab != null and ab.display_name == want:
			return ab
	return null


static func class_kit_names(class_key: String) -> Array:
	return CLASS_KITS.get(class_key, [])


# The kit a hero of `class_key` whose slotted engines are `engines` opens with:
# the class's kit less the pet, where an engine he holds dismisses it (HB).
static func class_kit_names_for(class_key: String, engines: Array) -> Array:
	var out: Array = []
	for nm in class_kit_names(class_key):
		if String(nm) == PET_CARD and dismisses_pet(engines):
			continue
		out.append(nm)
	return out


static func class_kit_holds(class_key: String, display_name: String) -> bool:
	return class_kit_names(class_key).has(display_name)


# The kit as abilities, fresh on every call like `kit()`. A name that resolves
# to nothing is skipped here and asserted by `check_gn`.
static func class_kit(class_key: String) -> Array:
	return class_kit_for(class_key, [])


# The kit a hero holding `engines` opens with, as abilities (HB): `class_kit`
# less the pet where his engines dismiss it. `opening_kit` reads THIS.
static func class_kit_for(class_key: String, engines: Array) -> Array:
	var out: Array = []
	for nm in class_kit_names_for(class_key, engines):
		var ab := pool_ability(String(nm))
		if ab != null:
			out.append(ab)
	return out


# The kit cards the lineage's slots do not already count — a card the lineage
# opens with outside its enablers is one slot, not two. **SINCE GS A LINEAGE
# OPENS WITH ITS ENABLERS AND NOTHING ELSE** (`lineage_opening`), so it counts
# no kit card and every hero's kit is three slots; the walk stays derived so a
# lineage card put back into an opening kit is counted once.
#
# **BATCH HB — AND IT COUNTS THE KIT THE HERO HOLDS, SO IT READS HIS ENGINES.**
# Until HB the slot a card held did not move with an engine; the Sharpshooter's
# is the one that does — he opens without Summon Companion and its slot is his
# for a drafted card, so a Lethal Aim holder's kit is two slots. `engines` is
# the SLOTTED set; left empty it is a hero holding none, who dismisses nothing.
# BATCH MA — and a kit card given up at the Peddler (`given`) frees its slot.
static func kit_slots(class_key: String, spec: String, engines: Array = [], given: Array = []) -> int:
	var counted: Array = []
	for ab in lineage_opening(spec):
		if not core_enablers(spec).has(ab.display_name):
			counted.append(ab.display_name)
	var n := 0
	for nm in class_kit_names_for(class_key, engines):
		if not counted.has(String(nm)) and not given.has(String(nm)):
			n += 1
	return n


# A card that exists ONLY in a class kit is defined here, and `pool_ability`
# reads it. Two today: GN's Magic Burst and HB's Summon Companion.
static func class_kit_ability(display_name: String) -> Ability:
	match display_name:
		# AXIS: the Hunter's companion, for every Hunter but the Sharpshooter
		# (HB, ruled by the designer). ONE CARD, THREE CALLS: the cast opens a
		# choice of Ursus, Canis or Aguila, and what resolves is that
		# companion's own call (`companion_call`) at THIS card's price — so a
		# rune or an upgrade that moves the card moves all three calls. The
		# price is the one the three summons already shared, so nothing moved:
		# 20 Mana, initiative 3.0, cooldown 3, and the cooldown is KEPT PER
		# COMPANION exactly as three cards kept it (the call's own name keys it).
		# With a companion standing, a second cast is the swap, at the swap's
		# own price (`battle._open_summon_picker`). No bar: a summon deals no
		# damage and lays no Break, so the grade would have nothing to multiply.
		"Summon Companion":
			return Ability.make({"display_name": "Summon Companion",
				"cooldown": 3, "cost": 20, "special": "summon",
				"delay": 3.0, "anim": "attack01",
				"perfect_id": "", "perfect_text": "",
				"description": "Call a companion to fight beside the\nHunter: Ursus, Canis or Aguila, chosen\nat the cast. With one standing, casting\nit again swaps in another."})
		# AXIS: the Mage's opener for the whole party. Elemental Weakness lowers
		# the target's resistance to every school but physical, so a Cleric's
		# holy and a Survivalist's nature land harder too — ELEMENT-BLIND BY
		# CONSTRUCTION, because a Mage kit that pre-armed one engine is the
		# defect Flamewave was refused for. The weakness is laid in the strike
		# loop (`battle._apply_elem_weak`), after the blow lands.
		# PROPOSED, NOT RULED: the cost, cooldown, initiative, Break damage and
		# Perfect. The ruling named the 40% and the weakness; the rest is priced
		# against Crushing Blow (43% and a three-turn debuff on a two-turn
		# cooldown) and the Mage's other single-target casts (25 Mana, 3.0
		# initiative, 15-20 Break damage). The Perfect is the ordinary one.
		"Magic Burst":
			return Ability.make({"display_name": "Magic Burst",
				"dmg_type": "arcane", "cost": 25, "damage": 40, "pressure": 15,
				"delay": 3.0, "cooldown": 2, "anim": "attack02",
				"perfect_id": "", "perfect_text": "{atk:{=@damage*Ability.GRADE_DMG_MULT.perfect}}",
				"description": "Leaves the target with Elemental\nWeakness for {=Battle.ELEM_WEAK_TURNS} turns: {=Battle.ELEM_WEAK_PCT}% less\nresistance to every school but\nphysical. A second cast refreshes it."})
	return null


# ============ BATCH EK §1 / EL §2 — THE ARCHETYPE TAGS ============
#
# **A SHARED VOCABULARY THAT NAMES WHAT A CARD IS FOR.** Seven words, carried
# by the protected cores, all 154 draft cards, the boss-pick pools and all 65
# runes, and shown to the player on the draft card. **MECHANICALLY INERT AS
# SHIPPED**: nothing in the game reads a tag for anything but display, and
# `check_ek` asserts that every run.
#
# ── WHY MECHANICS AND NOT STATUS NAMES (EK §1, UNCHANGED) ───────────────────
# EK's brief named a status vocabulary in passing — *"the Pyromancer's Fireball
# is a Burn card"* — and the corpus was measured before anything was authored.
# **IT DOES NOT SUPPORT SIX STATUS NAMES.** Grouped into families, the six
# biggest status systems in the game (Burn, Frost, Bleed, Poison, Ruin, Mark)
# reach **40 of the 154 draft cards — 114 under no tag at all**, against the
# brief's own test that a large remainder means the vocabulary is wrong. The
# reason is structural rather than accidental: a status system belongs to ONE
# spec, so inside the pool a player is actually drafting from it does not vary
# — the Pyromancer's pool is 12 Burn cards out of 13, and a tag carried by
# twelve of the thirteen cards on offer tells the player nothing.
#
# **THE MECHANIC VOCABULARY BELOW COVERS 154 OF 154.** That is the property the
# tags exist for — a player can see a build forming — and it is why the
# distribution decided the set. **The status-family option is priced in
# `docs/reports/EK.md` §1 so the designer can overturn this.**
#
# ── THE NAMES, AND WHY THEY MOVED AT EL ─────────────────────────────────────
# **EK SHIPPED SIX WORDS CHOSEN UNDER A COLLISION, AND EL GAVE THE SET ITS REAL
# NAMES.** EK renamed WARD → SHELTER and TEMPO → CLOCK because `Ward` and
# `Tempo` were live status chips; SHELTER and CLOCK were the substitutes, not
# the words the mechanics are called. EL freed `Tempo` first (§1: the chip is
# PIVOT, the three nodes are Pivot / Shockwave / Crusade, and the
# Sharpshooter's lane is PACE) and then took the plain words:
#
#     AFFLICTION → DEBUFF      SHELTER → DEFENSE      METER → RESOURCE
#     AMP        → OFFENSE     CLOCK   → TEMPO        BREAK → BREAK
#
# **AND THE RENAME COST 292 ROWS, WHICH IS A FINDING ABOUT THE DESIGN.** EL's
# brief believed the rows referenced `TAG_ORDER`; they hold the words as
# literals, so every row moved. **What DID hold is the one that mattered**: no
# reader outside these two tables names a tag word, so the change was confined
# to `classes.gd` and `runes.gd` and no clause in the game had to be read.
#
# ── MARK, THE SEVENTH (EL §2) ───────────────────────────────────────────────
# **DERIVED FROM `battle.DISPEL_NEVER`, WHICH IS WHERE THIS PROJECT ALREADY
# WROTE DOWN WHAT ITS MARKS ARE** — *"the five MARKS the party applies —
# covenant, quarry, snare_line, feinted, hunt_mark"*, plus `blood_debt`,
# `vendetta` and `reacquire` named the same way, plus `party_mark` and
# `arcane_echo` whose own card text says *"one mark at a time"* — and those two
# joined the list itself at GM §3, because a mark left off it was a mark a
# Mage's Dispel could strip. **Ten cards lay one, nine of them in the draft.** EK named MARK as the strongest seventh
# candidate off six of those ten and missed Covenant of Ash, Snare Line and
# Feint, because it read the card texts rather than that list.
#
# **EIGHT OF THE TEN TAKE MARK AS THE PRIMARY, AND THAT IS A FINDING RATHER
# THAN A RELABEL** — each was tagged for what its mark PAYS, which is a reading
# of the payoff and not of the card. Snare Line and Feint keep their primaries:
# the first marks the whole field rather than one enemy, the second marks on
# one of its two stance branches. Both are argued in `docs/reports/EL.md` §2.
#
# **MARK COLLIDES WITH THREE LIVE ABILITY NAMES AND IS SHIPPED ANYWAY**, which
# is not what happened to WARD and TEMPO. Those two named DIFFERENT things
# wearing one word — `Ward` meant *takes 50% less Break damage*. Hunter's Mark,
# Quarry's Mark and Mark of the Hunt ARE marks, and all three carry the tag, so
# the word on the card and the word under it say the same thing. `check_ek` §4
# holds those four as NAMED exemptions, so a fifth collision still trips.
#
# ── HOW A TAG WAS DERIVED ───────────────────────────────────────────────────
# **FROM THE READ SITE, NEVER FROM THE NAME OR THE DESCRIPTION** — CN's rule,
# and it bites hard here: `heal` is **0 on all 154 draft cards** and 123 of
# them carry a `special`, so a field-level reading of this corpus produces
# almost nothing. The read site of a card is its arm in
# `battle._resolve_special`, PLUS every block keyed on its `display_name` in
# the hero strike loop or the door pieces it calls (since LI) (**58 abilities carry one, and Blood Debt's whole
# payload is one of them**), PLUS the card-specific helpers those call, PLUS —
# for a setup card that resolves nothing at cast — **whatever reads the status
# it lays**. Aegis Wall applies `aegis_wall` and does nothing else; its healing
# lives in the BLOCK handler, and without that last hop it reads as untagged.
#
# ── THE SEVEN ───────────────────────────────────────────────────────────────
# **AT MOST TWO PER CARD, THE FIRST IS THE PRIMARY.** A card with two tags of
# equal weight is a card whose primary has not been decided, so the table
# always states one.
#
# ── BATCH FD §2 — BREAK IS A SECONDARY TAG ONLY, AND NO CARD CARRIES IT FIRST ─
# **THE REASON IS THE VOCABULARY, NOT THE MECHANIC.** BREAK was the only one of
# the seven naming a MECHANIC where the other six name a ROLE — DEBUFF,
# DEFENSE, RESOURCE, OFFENSE, TEMPO and MARK are all what a card is FOR.
# Demoting it makes the primary vocabulary uniform. **A STRAIGHT REMOVAL WAS
# REJECTED**: BREAK stays as the secondary so a Break build is still visible on
# the draft card, which is the whole reason the word is on the card at all.
#
# **FIFTY-FOUR ROWS MOVED AND FIFTY-THREE BECAME `["OFFENSE", "BREAK"]`.** The
# population was DERIVED off the table rather than taken from a list: 54 of 227
# rows carried BREAK first, 20 of them as their ONLY tag. The primary spread
# went BREAK 54 → 0 and OFFENSE 16 → 70; the corpus is 227 both sides, and the
# cards carrying BREAK at all went 46 → 99.
#
# **THE FIFTY-FOURTH IS FEINT, AND IT IS THE ONE PER-CARD JUDGEMENT IN HERE.**
# EL §2 ruled that Feint carries MARK second — it marks on one of its two
# stance branches — so a ruling already owned the second slot. FD §2's binding
# half is that no card carries BREAK FIRST; the retained-secondary half loses
# to EL, and Feint reads `["OFFENSE", "MARK"]`. **It is the one card of the 54
# where the demotion became a removal**, and `check_el` asserts the MARK half
# from its own side so the two rulings cannot drift apart.
#
# **THIRTY ROWS LOST A SECONDARY AND THAT IS THE COST, STATED.** Two tags
# is the ceiling and BREAK takes the second slot, so `["BREAK", "RESOURCE"]`
# reads `["OFFENSE", "BREAK"]` — 18 RESOURCE, 9 DEBUFF, 2 DEFENSE and 1 TEMPO
# are displaced (20 rows had no secondary to lose and 3 already read OFFENSE
# second). **IT WAS CHEAP BECAUSE A SECONDARY FED NO CONDITION**: EZ §0c
# counted the PRIMARY only, so a displaced secondary moved `tag_census` — a
# SCREEN — and nothing a rune asked.
#
# **AND AT BATCH FN THERE IS NO CONDITION AT ALL.** FD's asymmetry is recorded
# here as history rather than as a live constraint: THRESHOLD was untouched by
# the fold (no live rune gated on BREAK), and BREADTH only ever got HARDER
# because the peak folded a hero's BREAK column into his OFFENSE one — measured
# in `docs/reports/FD.md` §2. **FN retired both shapes and removed the
# arithmetic that read them**, so the fold now moves a screen and nothing else.
#
# **`Runes.RUNE_TAGS` IS DELIBERATELY NOT TOUCHED.** The ruling names CARDS;
# five rune rows still carry BREAK first (`long_watch` and `bared_plate` live,
# `comet`, `seventh_bolt` and `shattered_guard` retired) and they are reported
# rather than moved, because widening a ruling is not implementing it.
const CARD_TAGS := {
	# --- boss:arcanist ---
	"Ashes of Al'ar": ["DEFENSE"],
	"Stabilize": ["DEFENSE", "RESOURCE"],
	# --- boss:beastmaster ---
	"Bestial Wrath": ["OFFENSE"],
	"Call of the Wild": ["OFFENSE", "BREAK"],
	"Mark of the Hunt": ["MARK", "OFFENSE"],
	"Primal Surge": ["OFFENSE", "BREAK"],
	"Spirit Bond": ["DEFENSE", "RESOURCE"],
	# --- boss:berserker ---
	"Blood Price": ["RESOURCE", "OFFENSE"],
	# --- boss:holy ---
	"Dawnbreak": ["DEFENSE"],
	"Sanctuary": ["DEFENSE"],
	# --- boss:mystic ---
	"Deadfall": ["DEBUFF", "BREAK"],
	"Explosive Shot": ["DEBUFF", "BREAK"],
	"Hamstring": ["DEBUFF"],
	"Harvest": ["OFFENSE", "BREAK"],
	"Venom Coating": ["DEBUFF"],
	# --- boss:occultist ---
	"Umbral Sigil": ["DEBUFF"],
	# --- boss:sharpshooter ---
	"Called Shot": ["DEBUFF", "BREAK"],
	"Coup de Grâce": ["OFFENSE", "BREAK"],
	"Pinning Shot": ["DEBUFF", "BREAK"],
	"Quick Draw": ["TEMPO"],
	"Triple Shot": ["OFFENSE", "BREAK"],
	# --- boss:swordmaster ---
	"Shatterpoint": ["OFFENSE", "BREAK"],
	"Sweeping Strikes": ["DEBUFF", "BREAK"],
	# --- boss:warden ---
	"Interpose": ["DEFENSE"],
	"Retaliation": ["DEFENSE", "BREAK"],
	"War Stomp": ["OFFENSE", "BREAK"],
	# --- class:cleric ---
	"Chastise": ["OFFENSE", "BREAK"],
	"Consecration": ["DEFENSE", "RESOURCE"],
	"Exhortation": ["DEFENSE", "OFFENSE"],
	"Heal": ["DEFENSE"],
	"Unburden": ["DEFENSE"],
	"Undying Vigil": ["DEFENSE"],
	"Forsake": ["MARK"],
	"Brand of Judgment": ["MARK", "DEBUFF"],
	"Bloom": ["DEFENSE"],
	# --- class:hunter ---
	"Aimed Volley": ["OFFENSE", "BREAK"],
	"Arcane Arrows": ["OFFENSE", "RESOURCE"],
	"Bola": ["DEBUFF"],
	"Camouflage": ["DEFENSE"],
	"Field Dressing": ["DEFENSE"],
	"Hunter's Mark": ["MARK", "OFFENSE"],
	"Tar Pit": ["DEBUFF"],
	# --- class:mage ---
	"Blink": ["TEMPO"],
	"Dispel": ["DEFENSE", "DEBUFF"],
	"Nexus Ward": ["DEFENSE"],
	"Magic Missiles": ["OFFENSE", "BREAK"],
	"Mana Shield": ["DEFENSE", "RESOURCE"],
	"Mana Well": ["RESOURCE"],
	"Mirror Image": ["DEFENSE"],
	# --- class:warrior ---
	"Battle Trance": ["DEFENSE", "RESOURCE"],
	"Charge": ["DEBUFF", "BREAK"],
	"Cleave": ["OFFENSE", "BREAK"],
	"Read the Tell": ["OFFENSE", "BREAK"],
	"Ironclad": ["DEFENSE"],
	"Rally": ["TEMPO", "RESOURCE"],
	"Warcry": ["OFFENSE"],
	# --- core:arcanist ---
	"Arcane Barrage": ["OFFENSE", "BREAK"],
	"Arcane Cannon": ["OFFENSE", "BREAK"],
	"Arcane Explosion": ["OFFENSE", "BREAK"],
	"Death Ray": ["OFFENSE", "BREAK"],
	# --- core:beastmaster ---
	"Hunter's Instinct": ["OFFENSE"],
	"Kill Command": ["OFFENSE", "BREAK"],
	"Quick Shot": ["OFFENSE", "BREAK"],
	"Summon Aguila": ["OFFENSE", "BREAK"],
	"Summon Canis": ["DEBUFF", "BREAK"],
	"Summon Ursus": ["OFFENSE", "BREAK"],
	# BATCH HF — Tusk and Bristle's call. A stun every third charge is what it is
	# FOR, and Summon Canis — the companion whose signature is an affliction —
	# is the precedent for DEBUFF first.
	"Summon Aper": ["DEBUFF", "BREAK"],
	# --- core:berserker ---
	"Bloodlust": ["OFFENSE", "BREAK"],
	"Hack and Slash": ["DEBUFF", "BREAK"],
	"Strike": ["OFFENSE", "BREAK"],
	"Wildstrikes": ["DEBUFF", "BREAK"],
	# --- core:cryomancer ---
	"Blizzard": ["DEBUFF", "BREAK"],
	"Frostbolt": ["DEBUFF", "BREAK"],
	"Ice Lance": ["DEBUFF", "BREAK"],
	"Razor Ice": ["DEBUFF", "BREAK"],
	# --- core:holy ---
	"Greater Heal": ["DEFENSE"],
	"Hymn of Hope": ["DEFENSE", "RESOURCE"],
	"Renewal": ["DEFENSE"],
	"Resurrection": ["DEFENSE"],
	"Smite": ["OFFENSE", "BREAK"],
	# --- core:inquisitor ---
	"Blessing of Zeal": ["OFFENSE", "TEMPO"],
	"Consecrated Ground": ["DEFENSE", "RESOURCE"],
	"Divine Shield": ["DEFENSE"],
	# --- core:mystic ---
	"Shrapnel Charge": ["OFFENSE", "BREAK"],
	"Snare Trap": ["DEBUFF"],
	"Tripwire": ["OFFENSE", "BREAK"],
	# --- core:occultist ---
	"Bewitch": ["DEBUFF"],
	"Dark Pact": ["DEFENSE", "RESOURCE"],
	"Hex of Ruin": ["DEBUFF", "BREAK"],
	"Shadowrend": ["DEBUFF", "BREAK"],
	# --- core:pyromancer ---
	"Detonation": ["DEBUFF", "BREAK"],
	"Fireball": ["DEBUFF", "BREAK"],
	"Flamewave": ["DEBUFF", "BREAK"],
	"Wildfire": ["DEBUFF", "BREAK"],
	# --- core:sharpshooter ---
	"Aimed Shot": ["OFFENSE", "BREAK"],
	"Hold Breath": ["RESOURCE", "OFFENSE"],
	"Powershot": ["OFFENSE", "BREAK"],
	# --- core:swordmaster ---
	"Guard Change": ["OFFENSE", "DEFENSE"],
	"Overpower": ["OFFENSE", "BREAK"],
	"Pommel Strike": ["DEBUFF", "BREAK"],
	# --- core:warden ---
	"Crushing Blow": ["DEBUFF", "BREAK"],
	"Mocking Blow": ["DEBUFF", "BREAK"],
	"Shieldwall": ["DEFENSE"],
	# --- other ---
	"Magic Bolt": ["OFFENSE", "BREAK"],
	# --- kit:mage (GN) — its read site lays Elemental Weakness after the blow ---
	"Magic Burst": ["DEBUFF", "BREAK"],
	# --- kit:hunter (HB) — its read site is the summon of the companion chosen at
	# the cast, and two of its three calls read OFFENSE / BREAK (the three rows
	# above, under core:beastmaster, are the calls it chooses between) ---
	"Summon Companion": ["OFFENSE", "BREAK"],
	# --- spec:arcanist ---
	"Arcane Bolt": ["OFFENSE", "BREAK"],
	"Arcane Echo": ["MARK", "OFFENSE"],
	"Arcane Surge": ["RESOURCE", "BREAK"],
	"Inner Arcane": ["RESOURCE"],
	"Kindled Mind": ["OFFENSE", "BREAK"],
	"Magi's Wrath": ["OFFENSE", "BREAK"],
	"Null Field": ["DEFENSE", "RESOURCE"],
	"Overcharge": ["RESOURCE"],
	"Reality Fracture": ["TEMPO", "BREAK"],
	"Resonant Field": ["OFFENSE"],
	"Threshold": ["RESOURCE"],
	"Unmaking": ["DEBUFF", "BREAK"],
	# --- spec:beastmaster ---
	"Bear the Brunt": ["DEFENSE"],
	"Bloodbond": ["DEFENSE"],
	"Bring It Down": ["OFFENSE"],
	"Call the Wilds": ["DEBUFF", "BREAK"],
	"Ghostpack": ["OFFENSE"],
	"Last Howl": ["OFFENSE"],
	"Savage Sweep": ["OFFENSE", "BREAK"],
	"Succession": ["TEMPO"],
	"Twin Hunt": ["OFFENSE", "BREAK"],
	"Unleash": ["OFFENSE", "BREAK"],
	# --- spec:berserker ---
	"Battle Shout": ["RESOURCE", "OFFENSE"],
	"Berserk": ["OFFENSE"],
	"Blood Debt": ["MARK", "DEFENSE"],
	"Blood Offering": ["RESOURCE"],
	"Boil Over": ["OFFENSE", "BREAK"],
	"Gut Rip": ["DEBUFF", "BREAK"],
	"Rampage": ["DEBUFF", "BREAK"],
	"Reckless Abandon": ["RESOURCE", "OFFENSE"],
	"Spite": ["DEFENSE", "RESOURCE"],
	"Unslaked": ["RESOURCE"],
	# --- spec:cryomancer ---
	"Cold Iron": ["DEBUFF", "BREAK"],
	"Cryoclasm": ["DEBUFF", "BREAK"],
	"Deep Winter": ["DEBUFF"],
	"Frostbind": ["DEBUFF"],
	"Glacial Prison": ["DEBUFF"],
	"Hoarfrost Armor": ["DEFENSE", "DEBUFF"],
	"Killing Frost": ["DEBUFF", "BREAK"],
	"Rime": ["DEBUFF"],
	"Rimebinding": ["DEBUFF"],
	"Shatter": ["DEBUFF", "BREAK"],
	"Winter's Toll": ["OFFENSE", "BREAK"],
	# --- spec:holy ---
	"Alms": ["DEFENSE", "RESOURCE"],
	"Divine Plea": ["DEFENSE", "RESOURCE"],
	"Divine Presence": ["RESOURCE"],
	"Intercession": ["DEFENSE"],
	"Recant": ["RESOURCE"],
	"Reprisal": ["OFFENSE", "BREAK"],
	"Rite of Return": ["DEFENSE"],
	"Second Wind": ["DEFENSE"],
	"Shared Grief": ["RESOURCE"],
	"Vespers": ["DEFENSE"],
	# --- spec:inquisitor ---
	"Aegis Reversal": ["OFFENSE", "DEFENSE"],
	"Blessing of the Faithful": ["DEFENSE", "RESOURCE"],
	"Bulwark of Fortitude": ["DEFENSE", "RESOURCE"],
	"Divine Wrath": ["OFFENSE"],
	"Elevation": ["DEFENSE", "RESOURCE"],
	"Fortified Spirit": ["DEFENSE"],
	"Mantle": ["DEFENSE"],
	"Ordination": ["DEFENSE", "RESOURCE"],
	"Reliquary": ["DEFENSE"],
	"Sacred Resolve": ["DEFENSE"],
	"Vow of Suffering": ["DEFENSE", "RESOURCE"],
	# --- spec:mystic ---
	"Choking Smoke": ["DEBUFF", "RESOURCE"],
	"Cull": ["OFFENSE", "BREAK"],
	"Downwind": ["DEBUFF"],
	"Hunt": ["OFFENSE", "BREAK"],
	"Loaded Shot": ["DEBUFF", "BREAK"],
	"Preparation": ["TEMPO"],
	"Salve": ["DEFENSE", "DEBUFF"],
	"Snare Line": ["DEBUFF", "MARK"],
	"Stalking Horse": ["DEFENSE"],
	"Thick Hide": ["DEFENSE"],
	# --- spec:occultist ---
	"Anointing": ["DEBUFF", "RESOURCE"],
	"Blight the Well": ["DEBUFF"],
	"Breaking Darkness": ["DEBUFF", "BREAK"],
	"Covenant of Ash": ["MARK", "DEBUFF"],
	"Mass Hysteria": ["DEBUFF", "BREAK"],
	"Mind Flay": ["DEBUFF", "BREAK"],
	"Penance": ["DEBUFF"],
	"Requiem": ["DEBUFF", "BREAK"],
	"Suffering": ["DEBUFF", "DEFENSE"],
	"Transference": ["DEBUFF"],
	# --- spec:pyromancer ---
	"Backdraft": ["DEBUFF", "RESOURCE"],
	"Cinderfall": ["DEBUFF", "BREAK"],
	"Ember Debt": ["DEBUFF", "RESOURCE"],
	"Emberkeep": ["DEBUFF"],
	"Firedraw": ["DEBUFF", "BREAK"],
	"Firestorm": ["DEBUFF", "BREAK"],
	"Funeral Pyre": ["DEBUFF", "DEFENSE"],
	"Immolate": ["DEFENSE", "DEBUFF"],
	"Phoenix Rebirth": ["RESOURCE"],
	"Pyre Wake": ["DEBUFF", "BREAK"],
	"Pyroblast": ["DEBUFF", "BREAK"],
	"Slow Burn": ["DEBUFF", "BREAK"],
	# BATCH IF §2 — Fireball's tags: it lays Burn on a landing hit, and Break rides it.
	"Smoulder": ["DEBUFF", "BREAK"],
	"Stoke": ["DEBUFF", "BREAK"],
	# --- spec:sharpshooter ---
	"Calibrating Shot": ["OFFENSE", "BREAK"],
	"Called Volley": ["OFFENSE", "BREAK"],
	"Crossfire": ["OFFENSE", "BREAK"],
	"Drumfire": ["OFFENSE", "BREAK"],
	"Dug In": ["DEFENSE"],
	"Fault Line": ["OFFENSE", "BREAK"],
	"Heads Down": ["DEBUFF", "BREAK"],
	"Quarry's Mark": ["MARK", "RESOURCE"],
	"Reacquire": ["MARK", "RESOURCE"],
	"Trophy Shot": ["OFFENSE", "BREAK"],
	# --- spec:swordmaster ---
	"Answering Steel": ["TEMPO", "DEFENSE"],
	"Battle Poise": ["TEMPO"],
	"Counter Time": ["DEBUFF", "DEFENSE"],
	"Discipline": ["OFFENSE", "DEFENSE"],
	"Execute": ["OFFENSE", "BREAK"],
	"Feigned Guard": ["OFFENSE"],
	"Feint": ["OFFENSE", "MARK"],
	"Formless": ["OFFENSE", "DEFENSE"],
	"Lunge": ["OFFENSE", "BREAK"],
	"Precision Strike": ["OFFENSE", "BREAK"],
	"Sever": ["OFFENSE", "BREAK"],
	"Wheeling Cut": ["OFFENSE", "BREAK"],
	# --- spec:warden ---
	"Aegis Wall": ["DEFENSE"],
	"Anvil": ["RESOURCE"],
	"Covering Guard": ["DEFENSE"],
	"Eye of the Storm": ["DEBUFF"],
	"Hold the Line": ["DEFENSE", "RESOURCE"],
	"Rallying Shout": ["OFFENSE", "BREAK"],
	"Recompense": ["RESOURCE"],
	"Shield Slam": ["OFFENSE", "BREAK"],
	"Turn the Blade": ["OFFENSE", "BREAK"],
	"Vendetta": ["MARK", "DEBUFF"],
}


# WHAT EACH TAG MEANS, IN ONE LINE, AND IT IS PLAYER-FACING TEXT.
# The glossary carries the long form; this is what a tooltip shows.
#
# **BATCH EL §2 REWROTE EVERY LINE TO FIT THE NEW WORD, NOT JUST THE WORDS.**
# "Puts a harmful effect on the enemy, or spends one" was written for
# AFFLICTION, a word that needed the sentence to explain it; DEBUFF does not,
# so the line says what the card does and stops. Two of them were circular
# under the new names — a RESOURCE tag reading "moves a resource" defines the
# word with the word — and both now name the meters instead.
# `docs/text-standard.html` governs these: state the effect, no rationale, no
# second person, keywords capitalised.
const TAG_INFO := {
	"DEBUFF": "Lands a harmful effect on an enemy, or spends one.",
	"DEFENSE": "Answers damage coming in: heals, absorbs or reduces it.",
	"BREAK": "Moves a Break meter.",
	"RESOURCE": "Moves Mana, Rage or a class meter.",
	"OFFENSE": "Raises the damage the holder deals.",
	"TEMPO": "Moves the initiative timeline or a cooldown.",
	"MARK": "Lays a lasting mark on one enemy.",
}

# The seven in display order. AUTHORED, so the draft card, the glossary and the
# gate all read one list and an eighth tag cannot arrive in only some of them.
#
# **SEVEN IS THE CEILING THE FIVE-OR-SIX REASONING ALREADY IMPLIED, AND EL
# RECORDS IT SO AN EIGHTH NEEDS AN ARGUMENT.** A tag only means something if
# HOLDING TWO IS NOTABLE. Every word added divides the corpus finer, and the
# point at which a pool of ten to thirteen cards stops producing a repeated
# combination is the point at which a second card on a tag stops being a
# signal. **Seven is where the next one starts costing meaning** — the spread
# `check_ek` §2 prints is how a later batch checks that claim rather than
# taking it.
const TAG_ORDER := ["DEBUFF", "DEFENSE", "BREAK", "RESOURCE", "OFFENSE", "TEMPO",
	"MARK"]


# An ability's tags: `[primary]` or `[primary, secondary]`, and `[]` for a name
# the table does not carry. **THE ONE READER OF `CARD_TAGS`**, so a later batch
# that keys anything off a tag has exactly one door to come through.
static func card_tags(display_name: String) -> Array:
	return CARD_TAGS.get(display_name, [])


# The primary alone, or "" — what the draft card leads with.
static func card_tag_primary(display_name: String) -> String:
	var t: Array = card_tags(display_name)
	return String(t[0]) if not t.is_empty() else ""


# The one line a tag shows, or "" for a name that is not a tag.
static func tag_meaning(tag: String) -> String:
	return String(TAG_INFO.get(tag, ""))


# ── BATCH ES §4 — THE COUNTING PRIMITIVES ───────────────────────────────────
#
# **A RUNE READS ITS HOLDER'S EQUIPPED CARDS**, and these two are the arithmetic
# half of that: they take a list of display names and say how much of each tag
# is in it. They know nothing about heroes, loadouts or runes — the LIST is
# assembled by `Run.loadout_ability_names` and handed here through
# `Runes.loadout_tag_census`, which is the one door a rune comes through.
# Keeping the arithmetic beside `CARD_TAGS` is what stops a second caller
# counting a two-tag card twice or reading only the primary.
#
# **BOTH TAGS ON A CARD COUNT, and that is a decision rather than a detail.**
# A card carries `[primary]` or `[primary, secondary]`, and the secondary is a
# real reading of what the card does — a card that both Breaks and lands a
# DEBUFF is a member of both populations. Counting the primary alone would make
# 61 of the corpus's second tags decorative, which is the opposite of why the
# secondary exists.
static func tag_count(display_names: Array, tag: String) -> int:
	var n := 0
	for nm in display_names:
		if card_tags(String(nm)).has(tag):
			n += 1
	return n


# Every tag's count at once, keyed by tag, with a ZERO row for every word in
# TAG_ORDER. **THE ZERO ROWS ARE THE POINT**: a surface showing "you hold two
# of seven tags" has to know which five are absent, and a census that omitted
# them would make an absent tag indistinguishable from a retired one.
static func tag_census(display_names: Array) -> Dictionary:
	var out := {}
	for t in TAG_ORDER:
		out[String(t)] = 0
	for nm in display_names:
		for t2 in card_tags(String(nm)):
			var k := String(t2)
			if out.has(k):
				out[k] = int(out[k]) + 1
	return out


# **BATCH ES §5 — BREADTH: how many DIFFERENT tags this list touches at all.**
# A normal rune pays for DEPTH in one tag; a splash pays for breadth across
# tags, and this is the number it reads. Derived from the census rather than
# counted separately, so the two can never disagree.
static func tag_breadth(display_names: Array) -> int:
	var census := tag_census(display_names)
	var n := 0
	for t in TAG_ORDER:
		if int(census[String(t)]) > 0:
			n += 1
	return n


# ══ BATCH FN — THE PRIMARY-ONLY ARITHMETIC STOOD HERE AND IT IS GONE ══════
#
# **EZ §0 added `primary_tag_count`, `primary_tag_census` and `primary_tag_peak`
# BESIDE the three above, for one reason: a rune CONDITION needs a partition and
# a census is not one.** The both-tags counts above sum to more than the card
# count, so under them a tag could exceed a third while every tag did, and
# "at least half" could be met by two tags at once on the same three cards.
# Counting the PRIMARY alone made the per-tag numbers partition the list, so
# EZ's two fractions read one denominator.
#
# **THERE ARE NO FRACTIONS LEFT TO READ.** FK retired THRESHOLD and BREADTH
# going forward and FN took them off the eight runes that still carried one, so
# the two predicates went, the two `RUNE CONDITIONS` lines went with them, and
# these three lost every caller they ever had. **They came in with the
# conditions and they go out with them.**
#
# **THE THREE ABOVE ARE OLDER AND STAY**, and the difference is not taste:
# `tag_count`, `tag_census` and `tag_breadth` are ES §4's, they answer what a
# SCREEN shows rather than what a rune asks, `check_es` §4 reads them for the
# per-spec core-kit table it prints every battery run, and both screens still
# draw their `CARRIED BY TAG` line off them. **`card_tag_primary` also stays**:
# it arrived at EK with the vocabulary itself, it is the accessor for the
# primary-first ordering `check_ek` §2 pins on `CARD_TAGS`, and it is the same
# shape as `rune_tag_line` — a tag-layer reader the deferred rune-offer surface
# will want, kept and asserted rather than deleted and re-derived.


# The tag line as the draft card renders it — "DEBUFF · BREAK", or "" when
# the card carries none. ONE BUILDER, so a second surface taking these on
# cannot draw them a second way (CK §1's rule, one layer down).
static func card_tag_line(display_name: String) -> String:
	var t: Array = card_tags(display_name)
	if t.is_empty():
		return ""
	var parts: Array = []
	for x in t:
		parts.append(String(x))
	return " · ".join(parts)


# **BATCH GP — A SHELF, NOT A POOL.** This returns exactly what it always
# returned and it is no longer what anybody draws from: the three spec shelves
# and the class-wide shelf of a class are ONE pool now (`draft_pool` above).
# It survives because WHERE A CARD WAS AUTHORED is still worth asking — every
# depth, flatness and no-card-in-two-shelves assertion in the battery asks it —
# and because its own header carries the authoring rules for that lineage.
# **A reader that takes this for "what this hero can be offered" is wrong and
# will still pass.**
static func spec_draft_pool(spec: String) -> Array:
	return SPEC_DRAFT_POOLS.get(spec, [])


# **BATCH GP — A SHELF, NOT A POOL**, and the same warning: these seven for the
# Warrior, six for the Hunter, five for the Mage and four for the Cleric (since JQ) are ordinary cards of the class pool now, with
# no share and no tier of their own.
static func class_draft_pool(class_name_key: String) -> Array:
	return CLASS_DRAFT_POOLS.get(class_name_key, [])


# How many of the cap's seven slots this spec's protected core occupies.
static func core_slots(spec: String) -> int:
	return int(PROTECTED_CORES.get(spec, {}).get("slots", 3))


# The minimum the passive cannot function without. Authored, not derived —
# see the block above for why.
static func core_enablers(spec: String) -> Array:
	return PROTECTED_CORES.get(spec, {}).get("enablers", [])


# Every display name the spec's protected core covers, READ OFF THE ONE KIT
# BUILDER so it can never drift from what the hero actually opens holding: what
# a hero of this lineage opens with while he holds its engine — the class basic,
# the lineage's enablers and the class kit (GS §1; before GS the whole lineage
# opening kit and its basic-attack override). This is the list the drop step
# refuses.
static func protected_names(spec: String) -> Array:
	var out: Array = []
	var class_key := class_of_spec(spec)
	if class_key == "":
		return out
	for ab in opening_kit(class_key, spec, [engine_of_spec(spec)]):
		if not out.has(ab.display_name):
			out.append(ab.display_name)
	return out


# ══ BATCH GK — THE ENGINE RUNES ═════════════════════════════════════════════
#
# **AN ENGINE IS WHAT A SPEC WAS, AND IT IS HELD NOW RATHER THAN CHOSEN.** The
# designer's charter is in `CLAUDE.md`: every spec's passive is an ENGINE RUNE,
# a hero is dealt three of his class's engines at class selection and takes one,
# he may hold two, and each engine's ENABLER travels with it and sits outside
# the slot count. **TWENTY-FOUR EXIST, SIX A CLASS** — the twelve spec passives,
# FT's three spines, and GO's nine rule engines (below) — and the Avenger, the Butcher and the Mender since, the
# Warrior's seventh and eighth and the Cleric's seventh: how many a class holds is its data's (`class_engines`), never a figure written anywhere.
#
# **AN ENGINE'S ID IS ITS PASSIVE ID**, the string `battle.gd` and `unit.gd`
# already branch on (`bloodrage`, `pack`, `lethal_aim` …), so nothing below is a
# second copy of the spec tables: a spec engine's id, text and enablers ARE
# `SPEC_INFO[spec]["passive"]`, its `passive_desc` and `PROTECTED_CORES[spec]`,
# and the three spines carry the only new rows.
#
# **AND THE SPEC ID SURVIVES AS A LINEAGE, NOT AN IDENTITY.** Four layers were
# not merged by GK — the opening kit, the stat block, the draft and boss pools,
# and the spec-scoped runes. **GP merged the draft pools and HC §1 the runes**
# (every rune is class-scoped and the gates narrow it), so what still keys on
# `member["spec"]` is the lineage's opening (its engine's enablers since GS), its
# stat block and its boss pool. The lineage is set by the engine taken at class
# selection and does not change in a run; a hero who takes a spine there has none
# and opens with his class kit. The stat line and the boss pools are what retire
# it.
#
# **THE SPINES' TEXT IS PROPOSED, NOT CONFIRMED** (GK): FT built them with no
# player-facing words at all, and a rune a player can hold has to say something.
const SPINE_INFO := {
	"momentum": {"class": "warrior", "name": "Momentum",
		"passive_desc": "Momentum: a span from the start of one of\nthe Warrior's turns to the start of the next\nin which the Warrior both deals damage and\nis struck — a blow reaching the Warrior,\neven one Blocked or Parried, or health lost\nto anything but a cost the Warrior pays —\nis an EXCHANGE. Every exchange makes the\nWarrior's later turns this battle {=Unit.MOMENTUM_STEP_HASTE*100}%\nquicker, up to {=Unit.MOMENTUM_MAX_STEPS} exchanges."},
	"channel": {"class": "mage", "name": "Channel",
		"passive_desc": "Channel: every {=Unit.CHANNEL_MANA_PER_STEP} Mana the Mage spends this battle adds\n+{=Unit.CHANNEL_STEP_BONUS*100}% damage to the Mage's non-physical attacks, up to {=Unit.CHANNEL_MAX_STEPS}\nsteps. Every cast counts as at least {=Unit.CHANNEL_CAST_FLOOR} Mana spent."},
	"sanctity": {"class": "cleric", "name": "Sanctity",
		"passive_desc": "Sanctity: every %d changes to statuses this\nbattle add {=Unit.SANCTITY_STEP_TURNS} turn to each timed status the\nCleric applies, up to %d times. A change is a\nstatus from any source landing on a unit\nwithout it, or removed (not expired), once a\nturn per status per unit."},
}


# ══ BATCH GO — THE NINE RULE ENGINES ══════════════════════════════════════════
#
# **THE CHARTER'S SIX A CLASS, BUILT.** The Warrior, the Mage and the Cleric each
# gain two, the Hunter three. **ALL NINE ARE RULES**: none carries a lineage, a
# spec, an enabler or a stat block, so each is a spine's shape — a hero who takes
# one at class selection opens with his basic and his class kit (GN), and a hero
# of any lineage can hold one second. `engine_spec` answers "" for all nine and
# `engine_enablers` answers [].
#
# **THE ENGINE NAMES NEVER REACH THE PLAYER** (the designer's ruling): Savage
# Assault, Redoubt, Echo, Siphon, Covenant, Judgment, Quarry, Opening and Field
# Kit are internal. **`name` below is the player-facing word** — the rune's own
# noun, which is what a spec engine's chip already shows (the Rune of the
# Berserker's chip reads *Berserker*) — and every text a player reads is built
# from it. The ids are the engine names in snake case, except where one would
# have equalled a live status id (`covenant`, `quarry`), a vaulted passive id
# (`echo`) or a word forty lines of `battle.gd` already use (`opening`).
#
# **THE NUMBERS LIVE HERE, AND THE RULE TEXT IS BUILT FROM THEM** (CL §1's rule:
# a number typed into prose is a second copy that drifts). `unit.gd` and
# `battle.gd` read the same constants. The designer gave half-strength, every
# third cast, 25%, 5% and halved; every other magnitude below is PROPOSED
# (`docs/reports/GO.md`, NEEDS A RULING) and is one line to change.
const REAVER_KILL_PCT := 10          # PROPOSED: +% damage dealt per enemy he fells, uncapped (ruled)
const ECHO_EVERY := 3                # ruled: every third cast
const ECHO_SHARE := 0.5              # ruled: at half strength
const SIPHON_RETURN_PCT := 25        # PROPOSED: % of damage dealt that returns as Mana
const SIPHON_MANA_PER_POINT := 1     # PROPOSED: Mana a point of damage taken costs
const COVENANT_SHARE := 0.5          # ruled: shared, halved
const JUDGMENT_HEAL_PCT := 5         # PROPOSED: % of the damage dealt each ally heals
const QUARRY_PCT := 25               # ruled: every ally deals 25% more to it
const OPENING_BONUS_PCT := 200       # ACCEPTED AS BUILT AT JZ (GO-1): "enormous" — the first attack deals triple
const OPENING_QUIET_TURNS := 2       # ruled: two turns unstruck
const FIELD_KIT_HEAL_PCT := 5        # ruled: the most wounded hero heals 5%
# BATCH KB — VOLLEY AND THE AMBUSHER: the designer wrote both rules with Claude in conversation and ruled every figure
# below (`docs/reports/KB.md` §0). QUARRY_PCT and the two OPENING figures above are COMMON FOE's and POUNCE's now,
# the Tracker and the Skirmisher made ordinary runes, their rules kept.
const VOLLEY_STEP := 4               # ruled: arrow k on a target adds k times this Bleed buildup (k counts the arrows
                                     # that landed, KB's reading: a miss does not advance it)
const VOLLEY_CLEAN_MULT := 2         # ruled: when every arrow at a target lands (two or more), the last one's counts twice
const VOLLEY_RIDER_FLOOR := 1.0      # ruled: from the second arrow on, the damage roll's floor (the second to land, KB's reading)
const OVERDRAW_MAX_ARROWS := 2       # ruled: at most two copies of the arrow a cast
const OVERDRAW_MAX_DELAY := 4.0     # ruled: no more than 4.0 initiative added in all
const PAYBACK_PCT := 20              # feat/avenger-core, the design's starting value: every hero's attacks deal 20% more to a marked enemy
# feat/butcher-core — THE BUTCHER, the design's starting values. The bleedout's own 100 and 20% stay where they were (`_add_bleed_with_burst`).
const BUTCHER_BLEED := 15            # Bleed each damaging hit of the Warrior's abilities adds
const WOUND_CAP := 200               # where a held wound stops climbing, and what the full bleedout asks
const WOUND_CAP_PCT := 40            # % of maximum health a bleedout opened at the cap deals
# feat/mender-core — THE MENDER, the design's starting values.
const MENDER_RENEWAL_TURNS := 3      # turns of the Renewal the Cleric's Heal leaves
const MENDER_RENEWAL_PCT := 5        # % of the Cleric's maximum health it heals a turn

const RULE_ENGINES := {
	"savage_assault": {"class": "warrior", "name": "Reaver"},
	"redoubt": {"class": "warrior", "name": "Bastion"},
	"avenger": {"class": "warrior", "name": "Avenger"},  # feat/avenger-core — the Warrior's Retaliation core, his seventh
	"butcher": {"class": "warrior", "name": "Butcher"},  # feat/butcher-core — the Warrior's Bleed core, his eighth
	"cast_echo": {"class": "mage", "name": "Weaver"},
	"siphon": {"class": "mage", "name": "Leech"},
	"covenant_oath": {"class": "cleric", "name": "Oathkeeper"},
	"judgment": {"class": "cleric", "name": "Arbiter"},
	"mender": {"class": "cleric", "name": "Mender"},  # feat/mender-core — the Cleric's Renewal core, his seventh
	"volley": {"class": "hunter", "name": "Volley"},
	"ambusher": {"class": "hunter", "name": "Ambusher"},
	"field_kit": {"class": "hunter", "name": "Medic"},
}


static func is_rule_engine(pid: String) -> bool:
	return RULE_ENGINES.has(pid)


# THE RULE TEXT, built from the constants above. Every line is written to the text
# standard: no pronoun, whose percentage is named, no line past 44 characters
# (`check_go` measures them), and the `\n` breaks are load-bearing because the
# chip's tooltip does not autowrap.
static func _rule_engine_desc(pid: String) -> String:
	var nm := String(RULE_ENGINES[pid]["name"])
	match pid:
		"savage_assault":
			return ("%s: every enemy that falls to the\nWarrior's own damage adds +%d%% to the\n"
				+ "damage the Warrior deals for the rest of\nthe battle, with no limit. Another ally's\n"
				+ "kill adds nothing.") % [nm, REAVER_KILL_PCT]
		"redoubt":
			# BATCH HL §3 — BLOCKED, PARRIED OR ABSORBED, AND NOTHING ELSE (ruled).
			return ("%s: damage the Warrior Blocks,\nParries, or absorbs with a barrier is\n"
				+ "banked, with no limit. Armor and other\nmitigation bank nothing, and a miss banks\n"
				+ "nothing. The Warrior's next basic attack\nthat lands adds the whole bank to its\n"
				+ "damage and spends it. A counter never\nspends it.") % nm
		"avenger":
			# feat/avenger-core — the designer's words, broken to the text standard. The mark is `payback` (`_avenger_mark`).
			return ("%s: an enemy whose attack hits the\nWarrior, even if it is Blocked, Parried or\n"
				+ "absorbed, is marked for Payback until its\nnext turn. Every hero's attacks deal\n"
				+ "%d%% more damage to it.") % [nm, PAYBACK_PCT]
		"butcher":
			# feat/butcher-core — the designer's words, broken to the text standard.
			return ("%s: each hit of the Warrior's\nabilities adds %d Bleed. An enemy at 100\nBleed doesn't bleed out: its wounds hold,\n"
				+ "and climb to %d. The Warrior's basic\nattack opens them. At %d, the bleedout\ndeals %d%% of maximum health instead of\n"
				+ "20%%, and the enemy loses its next turn\n(a boss only once Broken).") % [nm, BUTCHER_BLEED,
				WOUND_CAP, WOUND_CAP, WOUND_CAP_PCT]
		"cast_echo":
			return ("%s: every %s cast the Mage makes\nrepeats. Once it resolves, each enemy it\n"
				+ "damaged is struck again for %d%% of the\ndamage it took. A cast that deals no\n"
				+ "damage repeats nothing, and a repeat lays\nno Break damage and no effect.") % [
				nm, _ordinal(ECHO_EVERY), int(round(ECHO_SHARE * 100.0))]
		"siphon":
			return ("%s: %d%% of the damage the Mage deals\nreturns as Mana. Damage the Mage takes is\n"
				+ "paid from Mana first, %d Mana a point, and\nwhat the Mana cannot cover reaches health.") % [
				nm, SIPHON_RETURN_PCT, SIPHON_MANA_PER_POINT]
		"covenant_oath":
			return ("%s: the Cleric is bound to the other\nhero with the lowest maximum health.\n"
				+ "Damage either one takes is split evenly\nbetween the two, and so is healing either\n"
				+ "one receives; self-inflicted damage is not\nsplit. When the bound hero falls, the bond\n"
				+ "passes to the next such hero. While the\nCleric is down, there is no bond.") % nm
		"judgment":
			return ("%s: the first enemy the Cleric\ndamages each battle is judged. While the\n"
				+ "Cleric stands, an ally damaging the judged\nenemy heals every ally %d%% of that damage,\n"
				+ "and when it falls, the enemy with the most\nhealth is judged in its place.") % [
				nm, JUDGMENT_HEAL_PCT]
		"mender":
			# feat/mender-core — the designer's words, broken to the text standard.
			return ("%s: the Cleric's Heal also leaves\nRenewal on that hero for %d turns, healing\n%d%% of the Cleric's maximum health a turn.\n"
				+ "When an enemy's attack takes health from a\nhero with Renewal, that hero's next\nRenewal heal happens at once and uses up\n"
				+ "one of its turns, once per attack.") % [nm, MENDER_RENEWAL_TURNS, MENDER_RENEWAL_PCT]
		"volley":
			# BATCH KB — the designer's rule, rendered to the text standard (shown in `docs/reports/KB.md` for review).
			return ("%s: in an attack, each arrow the Hunter\nor a fielded companion lands on an enemy —\n"
				+ "no Ghostpack strike or splash — adds Bleed\nbuildup: %d for the first to land, %d for the\n"
				+ "second, %d for the third, and so on. If two\nor more arrows at an enemy all land, the\n"
				+ "last one's buildup counts %s. Once one\nlands, each later arrow at that enemy rolls\n"
				+ "at least %d%% of its damage.") % [
				nm, VOLLEY_STEP, VOLLEY_STEP * 2, VOLLEY_STEP * 3,
				"twice" if VOLLEY_CLEAN_MULT == 2 else "%d times" % VOLLEY_CLEAN_MULT,
				int(round(VOLLEY_RIDER_FLOOR * 100.0))]
		"ambusher":
			# BATCH KB — the designer's overdraw, rendered to the text standard (shown in `docs/reports/KB.md` for review).
			return ("%s: before an attack, the Hunter may\nadd up to %d copies of the attack's\n"
				+ "arrow, each shot at its main target.\nEach copy delays the Hunter's next\n"
				+ "turn by the attack's initiative divided\nby its arrows, no more than %.1f\n"
				+ "initiative in all, and costs no Mana.\nAn attack on every enemy, a companion's\n"
				+ "own attack, Twin Hunt, Harvest and Cull\ntake no copies.") % [nm, OVERDRAW_MAX_ARROWS, OVERDRAW_MAX_DELAY]
		"field_kit":
			return ("%s: whenever the Hunter lays an\naffliction on an enemy, the hero furthest\n"
				+ "from full heals %d%% of that hero's maximum\nhealth and sheds one harmful effect.") % [
				nm, FIELD_KIT_HEAL_PCT]
	return ""


static func _ordinal(n: int) -> String:
	var words := {2: "second", 3: "third", 4: "fourth", 5: "fifth", 6: "sixth"}
	return String(words.get(n, "%dth" % n))


# The engine a spec carried, or "" for none.
static func engine_of_spec(spec: String) -> String:
	if spec == "" or not SPEC_INFO.has(spec):
		return ""
	return String(SPEC_INFO[spec]["passive"])


# The spec an engine carries — its LINEAGE — or "" for a spine or an unknown id.
static func engine_spec(pid: String) -> String:
	for spec in SPEC_INFO:
		if String(SPEC_INFO[spec]["passive"]) == pid:
			return String(spec)
	return ""


static func engine_class(pid: String) -> String:
	if SPINE_INFO.has(pid):
		return String(SPINE_INFO[pid]["class"])
	if RULE_ENGINES.has(pid):
		return String(RULE_ENGINES[pid]["class"])
	return class_of_spec(engine_spec(pid))


# Every engine a class can hold: spec engines in SPEC_IDS order, then its spine,
# then its rule engines (GO): six for the Mage and the Hunter, eight for the Warrior since feat/butcher-core, and
# seven for the Cleric since feat/mender-core.
static func class_engines(class_key: String) -> Array:
	var out: Array = []
	for spec in SPEC_IDS.get(class_key, []):
		out.append(engine_of_spec(String(spec)))
	for pid in SPINE_INFO:
		if String(SPINE_INFO[pid]["class"]) == class_key:
			out.append(String(pid))
	for pid2 in RULE_ENGINES:
		if String(RULE_ENGINES[pid2]["class"]) == class_key:
			out.append(String(pid2))
	return out


# What a chip calls the engine: the spec's name for a spec engine, the spine's own,
# and a rule engine's rune noun — never its internal name (GO).
static func engine_title(pid: String) -> String:
	if SPINE_INFO.has(pid):
		return String(SPINE_INFO[pid]["name"])
	if RULE_ENGINES.has(pid):
		return String(RULE_ENGINES[pid]["name"])
	var spec := engine_spec(pid)
	return String(SPEC_INFO[spec]["name"]) if spec != "" else ""


static func engine_desc(pid: String) -> String:
	if SPINE_INFO.has(pid):
		# BATCH IH — SANCTITY's TWO FIGURES ARE ITS CONSTANTS', read here: IG moved the step and its
		# rule text went on naming the old one. The engine's own figures, filled at the one door.
		if pid == "sanctity":
			return resolve_figures(String(SPINE_INFO[pid]["passive_desc"]) % [BattleUnit.SANCTITY_PER_STEP,
				BattleUnit.SANCTITY_MAX_STEPS])
		return resolve_figures(String(SPINE_INFO[pid]["passive_desc"]))
	if RULE_ENGINES.has(pid):
		return _rule_engine_desc(pid)
	var spec := engine_spec(pid)
	return resolve_figures(String(SPEC_INFO[spec]["passive_desc"])) if spec != "" else ""


# **THE ENABLERS TRAVEL WITH THE ENGINE, AND THIS IS WHERE THEY ARE READ.** They
# are `PROTECTED_CORES`' own column for the engine's lineage — authored there,
# asserted by `test_batch_bo`, and not copied here. A spine has none.
static func engine_enablers(pid: String) -> Array:
	var spec := engine_spec(pid)
	return core_enablers(spec) if spec != "" else []


# **BATCH GS §1 — WHAT A LINEAGE OPENS WITH: ITS ENGINE'S ENABLERS, AND NOTHING
# ELSE.** Each is read out of its one definition in `spec_abilities`, which is a
# lineage's DEFINITION table now and no longer its opening kit: every other card
# in it is on the lineage's shelf in `SPEC_DRAFT_POOLS`. Quick Shot, the
# Sharpshooter's, is the Hunter's class basic rather than one of his definitions,
# so it is held by every Hunter and is not in this list.
static func lineage_opening(spec: String) -> Array:
	var names: Array = core_enablers(spec)
	var out: Array = []
	for ab in spec_abilities(spec):
		if ab != null and names.has(ab.display_name):
			out.append(ab)
	return out


# **`ENGINE_BOUND` STOOD HERE FROM GM §2 TO GS §1, AND IT IS DELETED, NOT
# ZEROED.** It named three lineage cards the usability door refuses without the
# engine — Death Ray, Resurrection, Kill Command — and this builder took them out
# of a lineage's opening kit when its engine was dropped (the designer's GM
# ruling: *an engine's cards leave when the engine leaves*). **GS §1 took every
# card but the enablers out of every opening kit, those three among them**, so
# the ruling holds by construction and the table had nothing left to act on. The
# three are on their lineages' shelves now; a card the door refuses without an
# engine is kept from a hero who does not hold it at the OFFER, by
# `ENGINE_READ` — Death Ray and Resurrection are rows there, and Kill Command is
# not, because an earned Call the Wilds opens its door with no engine at all
# (`docs/reports/GS.md` §1).


# **THE ONE BUILDER OF A HERO'S OPENING KIT** — the battle spawn, the hero sheet,
# `Runes.kit_names` and the class-selection panel all read it, so what a hero
# opens holding cannot be answered two ways (CK §1's rule, one layer down).
#
#   the class basic
#   + the lineage's enablers, while its engine is held (`lineage_opening`, GS)
#   + the class kit (`CLASS_KITS`, GN) — less the pet where a held engine
#     dismisses it (`class_kit_for`, HB)
#   + every OTHER held engine's enablers
#
# **THE DEDUPE FOLLOWS THE CARD, NOT THE KIT** (GS §2): every append asks
# `_kit_holds` by name, so a card that arrives by two routes is held once
# whichever of them it came by. **NO ENGINE REPLACES THE CLASS BASIC ANY MORE**:
# the four lineages that did (Fireball, Frostbolt, Arcane Explosion, Shadowrend)
# open on Magic Bolt and Smite like every other Mage and Cleric, and the four
# cards are drafted by name (`basic_override_ability`).
#
# **BATCH MA — LESS WHAT HE GAVE UP AT THE PEDDLER** (`given`, `TradeIn.given`): an opening card traded in is gone whichever
# route brings it. The class basic is never given up, so `abilities[0]` stays the basic.
static func opening_kit(class_key: String, spec: String, engines: Array, given: Array = []) -> Array:
	var cfg := {"abilities": kit(class_key)}
	var own := engine_of_spec(spec)
	if own != "" and engines.has(own):
		_hold_each(cfg, lineage_opening(spec))
	_hold_each(cfg, class_kit_for(class_key, engines))
	for pid in engines:
		var es := engine_spec(String(pid))
		if es == "" or es == spec:
			continue
		_hold_each(cfg, lineage_opening(es))
	if not given.is_empty():
		cfg["abilities"] = (cfg["abilities"] as Array).filter(func(a): return not given.has(a.display_name))
	return cfg["abilities"]


static func _hold_each(cfg: Dictionary, abilities: Array) -> void:
	for ab in abilities:
		if ab != null and not _kit_holds(cfg["abilities"], ab.display_name):
			cfg["abilities"].append(ab)


static func _kit_holds(abilities: Array, name: String) -> bool:
	for a in abilities:
		if a != null and a.display_name == name:
			return true
	return false


# **THE ENABLER SITS OUTSIDE THE SLOT COUNT**, so the slots a lineage's opening
# abilities occupy are `core_slots` less the enablers among them — derived off
# the live kit, with summons one bar entry as they always were (no lineage opens
# with one since HB: the pet is the class kit's). **SINCE
# GS A LINEAGE OPENS WITH ITS ENABLERS ALONE**, so `core_slots` is this figure
# for every lineage and `lineage_slots` is zero; `check_gs` §1 asserts both.
static func enabler_slots(spec: String) -> int:
	var n := 0
	var summons := false
	for ab in lineage_opening(spec):
		if ab.special == "summon":
			summons = true
		else:
			n += 1
	return n + (1 if summons else 0)


static func lineage_slots(spec: String) -> int:
	if spec == "" or not SPEC_INFO.has(spec):
		return 0
	return core_slots(spec) - enabler_slots(spec)


static func spec_pool(spec: String) -> Array:
	return SPEC_POOLS.get(spec, [])


# LINEAGE RULING (the designer, 20 Dec) — THE ZONE BOSS'S POOL IS NO LONGER SHAPED BY THE
# HERO'S CORES. It was his lineage's shelf of `SPEC_POOLS`, set by the core he took at class
# selection; it is now every boss card of his CLASS, the three shelves in one list in shelf
# order, a name on two shelves listed once. `SPEC_POOLS` stays as the shelves the cards were
# authored on; this is the one pool a zone-boss award reads (`Run.roll_spec_ability_offer`).
static func boss_pool(class_key: String) -> Array:
	var out: Array = []
	for spec in SPEC_IDS.get(class_key, []):
		for nm in SPEC_POOLS.get(spec, []):
			if not out.has(nm):
				out.append(nm)
	return out


# `class_pool()` STOOD HERE AND WENT WITH `CLASS_POOLS` AT BATCH DY §3. It was
# the container's only accessor and it had exactly two live callers left: the
# debug grant (deleted at AU §5) and `ability_corpus()` below. Nothing in a run
# ever called it after AN §4.


# The class a spec belongs to ("" when the spec is unknown/unawakened).
static func class_of_spec(spec: String) -> String:
	for class_key in SPEC_IDS:
		if SPEC_IDS[class_key].has(spec):
			return class_key
	return ""


# BATCH CM §1 — THE GATED TELL, ONE STRING, THREE SURFACES. The battle tooltip
# (`battle._ability_tooltip`), the ability button (`battle._ability_popup_button`)
# and the draft card (`computed_block` below) all say it, and they say the SAME
# words because a rule stated three ways is a rule the player has to reconcile.
# It lives here for `computed_block`'s reason: this file is the one both screens
# already call into.
#
# IT IS RENDERED FROM THE FLAG AND NEVER AUTHORED INTO A DESCRIPTION — CL §1's
# rule applied to a sentence rather than to a number. Five cards carrying their
# own copy is five places for the gate to outlive itself.
const GATED_TELL := "GATED: a Sloppy check loses the cast.\nOnly the turn is spent."


# ---------- BATCH HZ §2 — BOIL OVER IS A RAGE DUMP ----------
#
# **RULED AT HY AND BUILT AT HZ**: it spends the WHOLE bar, has no separate Rage cost and
# wants a minimum to cast; Blood Frenzy's per-point term and the two-turn recovery are gone.
# **THE RATE IS A TUNING HANDLE, THE DESIGNER'S TO RE-RULE** — `docs/state.md` carries it with
# the figures it was chosen against (`docs/reports/HZ.md` §2). These are the card's own figures,
# so its words are formatted from them and carry no second copy (HP §0).
# **BATCH JN §0.2 — FLAT, A POINT AT A TIME (the designer's, cold since JH).** It was 0.8% of the caster's ATTACK a point
# (HZ §2), so it grew with him; it is damage a point now, so it grows with the bar alone. Armour, resistance, a crit and
# every multiplier a strike meets still meet it — only Attack no longer scales it.
const BOIL_OVER_DMG_PER_RAGE := 1.5    # damage per point of Rage spent, flat
# The least of the bar it can be cast with — a FRACTION of the maximum, so the floor scales
# with a bigger bar.
const BOIL_OVER_MIN_BAR := 0.4


# The one name the dump is keyed on: it carries no `special` (it is an ordinary strike that
# needs the whole attack pipeline), so every site that treats it differently asks here.
static func is_rage_dump(ab: Ability) -> bool:
	return ab != null and ab.display_name == "Boil Over"


# The least Rage the dump can be cast with, off the hero's own maximum.
static func rage_dump_min(max_resource: int) -> int:
	return int(ceil(max_resource * BOIL_OVER_MIN_BAR))


# The dump's damage for `spent` Rage — flat, before the strike's variance and multipliers (JN §0.2).
static func rage_dump_damage(spent: int) -> float:
	return BOIL_OVER_DMG_PER_RAGE * maxi(spent, 0)


# ---------- THE COMPUTED BLOCK (Batch CK §1) ----------
#
# ONE BUILDER FOR EVERY STATIC SURFACE, AND THAT IS THE WHOLE POINT OF IT LIVING HERE.
# The draft card (`map_screen._draft_column`) and the ability hover
# (`Run.ability_hover` — the hero sheet's chips until IH §3; the Kit panel and the
# kit preview since) both put an ability's numbers under its description. Before CK the sheet held the only copy, so the draft card showed
# the description ALONE — and 30 of the 66 damaging abilities never state their
# damage in prose, because every other surface computes it (audit §2.1). Ice
# Lance was the sharpest: `damage: 35` in the dict and a card that reads only
# "+5% of Attack per Chilled stack", so it drafted as a per-stack ability. A
# SECOND COPY ON THE MAP SCREEN IS THE DRIFT THIS THREAD IS ABOUT, so both
# callers come here.
#
# THE THIRD SURFACE IS DELIBERATELY NOT FOLDED IN. `battle._ability_tooltip`
# reads a LIVE BattleUnit: Surge, Empower and the Resonance curve multiply its
# damage, and it prints "(ready in N)" off that unit's cooldown clock. It is a
# mid-combat tooltip with live state in it rather than a static card, and
# merging it would move numbers inside a fight. Recorded in CLAUDE.md as the one
# remaining copy, with this reason.
#
# `attack` IS THE HERO'S LIVE ATTACK STAT, OR 0 WHEN THE CALLER HAS NONE, AND
# THE TWO PRINT DIFFERENT LINES ON PURPOSE. With a figure it prints the real
# range the hit will roll; with 0 it prints the ability's own SCALING
# PERCENTAGE. Both are legal on these two screens and nowhere else — the draft
# screen and the glossary are the arithmetic-ALLOWED tier in
# `docs/text-standard.html`. The draft card passes 0 because THE MAP SCREEN HAS
# NO LIVE ATTACK TO READ: only `party_screen._draw_detail` and the battle spawn
# build one, each with its own sixty-line prologue (hero_config, kit overrides,
# passive, spec stats, tree, runes, upgrades, node scaling), and a third copy of
# THAT on the map screen would be a far worse duplication than the one this
# function exists to prevent. Extracting it is its own batch; when it lands,
# this call site changes by one argument and the range appears.
static func computed_block(ab: Ability, attack: int = 0,
		resource: String = "", ctx: Dictionary = {}) -> String:
	if ab == null:
		return ""
	var lines := PackedStringArray()
	# BATCH JN §0.2 — BOIL OVER's DAMAGE IS FLAT, A POINT OF RAGE AT A TIME, so its line is not a share of Attack.
	if is_rage_dump(ab):
		lines.append("Damage: %s a point of Rage (%s)   BD: %d" % [String.num(BOIL_OVER_DMG_PER_RAGE),
			ab.dmg_type.capitalize(), ab.pressure])
	elif ab.damage > 0:
		var bd := "   BD: %d" % ab.pressure
		# BATCH CQ §5 — THE HIT COUNT MOVES TO THE DAMAGE IT MULTIPLIES, and
		# that is what takes four of the eight overflowing lines off the card.
		# `   × 3 hits` at the END of the line put four multi-hit cards 7px
		# past the 258px column (Hack and Slash, Rampage, Sweeping Strikes,
		# War Stomp); the card autowraps, so those 7px cost a WHOLE EXTRA ROW
		# each — the block's cost to the column is its line count, and a line
		# that silently becomes two is an unbudgeted line. `×3` sitting against
		# the damage reads as the multiplier it is and lands 25px inside.
		var hits := ""
		if ab.random_hits > 0 or ab.multi_hits > 0:
			hits = " ×%d" % maxi(ab.random_hits, ab.multi_hits)
		if attack > 0:
			# The same 0.9/1.1 variance band the battle tooltip quotes, off the
			# same field — this is the range the strike loop will roll inside.
			var hit := ab.damage * 0.01 * float(attack)
			lines.append("Damage: %d–%d%s (%s)%s" % [int(hit * 0.9),
				int(round(hit * 1.1)), hits, ab.dmg_type.capitalize(), bd])
		else:
			lines.append("Damage: %d%% of Attack%s (%s)%s" % [ab.damage,
				hits, ab.dmg_type.capitalize(), bd])
	# BATCH LT — THE BREAKER MARK, under the damage line whose *BD* it is about (`is_breaker`); the word is Break's keyword.
	if is_breaker(ab.display_name):
		lines.append(BREAKER_MARK)
	if ab.heal > 0:
		lines.append("Heals: %d" % ab.heal)
	# NO COST LINE ON A FREE ABILITY rather than a "Costs nothing" line: the
	# card is 258px wide and the block already adds five lines to it, so a line
	# that says nothing is a line that pushes a real one out of view.
	if ab.cost > 0 and resource != "":
		lines.append("Costs %d %s" % [ab.cost, resource])
	elif ab.cost > 0:
		lines.append("Costs %d" % ab.cost)
	# `faith_cost` IS MERCY EVERYWHERE IT APPEARS — Resurrection, Divine Plea
	# and Hymn of Hope, all three Holy Cleric (see `pending_talent_ability`'s
	# header). `battle._ability_popup_button` names it off the live unit's
	# `second_resource_name` because a BattleUnit has one; neither caller here
	# does, and inventing a generic word for a resource with exactly one owner
	# would read worse than its name.
	if ab.faith_cost > 0:
		lines.append("Costs %d Mercy" % ab.faith_cost)
	if ab.cooldown > 0:
		lines.append("Cooldown: %d turn%s" % [ab.cooldown,
			"" if ab.cooldown == 1 else "s"])
	lines.append("Initiative cost: %.1f" % ab.delay)
	if ab.perfect_text != "":
		# §1 applies to `perfect_text` as much as to `description` — CK made the
		# draft card render Perfect, so all 190 of these are on the screen where
		# cards are compared and every one of them needs its value resolved.
		lines.append("Perfect: %s" % resolve_values(ab.perfect_text, ctx))
	# BATCH KV — THE DRAFT LABEL (HS §3e, the designer's *Yes, label next*): one line for each conjunction the
	# card feeds (`conjunction_lines`), above the tell, which stays last.
	lines.append_array(conjunction_lines(ab))
	# BATCH CM §1 — THE TELL, third of three surfaces, and LAST IN THE BLOCK on
	# purpose: it is the one line that is about whether the card resolves at all,
	# so it reads after everything it can take away. The draft card is where the
	# decision to carry one of these is actually made, which is why "the player
	# must know BEFORE committing" reaches this screen and not only the fight.
	if ab.gated:
		lines.append(GATED_TELL)
	return "\n".join(lines)


# ══ BATCH KV — THE DRAFT LABEL: WHICH CONJUNCTION A CARD FEEDS ════════════════════════════════════════════════
#
# **WHAT A CARD FEEDS**: the ingredients of a conjunction (`battle.CONJUNCTIONS`) that its OWN CAST lays on an
# enemy that lacked it — at any grade, in any guard, on a board that holds what it needs (Firedraw a Burn to move,
# Rimebinding a body held in the ice) — or that a status it lays on its caster lays on whatever strikes him (a RIDER:
# Immolate, Hoarfrost Armor, Stalking Horse's cycle) — or that a trap its cast sets lays as it springs (Snare Trap; since KZ
# Snare Line and Deadfall), or a beast lays at its word (an Ursus's arrival roar: Summon Ursus, Call the Wilds; a standing
# Ursus's drag: Bestial Wrath; since KZ an Aper's third charge: Savage Sweep). **BATCH KZ — or that its cast leaves to lay one
# later**: a wound it opens drips a Ruin (Suffering), and a blade it anoints marks what it strikes (Anointing). Counter Time's
# own cast lays its Stun on its one target (its handler; it takes no stance).
# **CLAUDE.md's DH rule decides the riders**: a synergy not on the
# draft card is a coincidence, not a design (KV's reading 2). **NOT FED**: a card whose own cast lays nothing and only
# makes another card's landing land twice (Downwind), one that only deepens a Chill already standing (Killing Frost),
# and anything a rune, a talent or an engine adds — the Ruin Wrath of the Old Gods marks beside every affliction its holder
# lays included (KZ: Hex of Ruin carries no label) — the condition is the card's own (KV's reading 3).
#
# **TWO SOURCES, NEVER TWO COPIES OF ONE FACT (the blocks' reader's M2)**: a card whose `applies_status` field lays
# the ingredient feeds it by that field; `CONJ_FEEDS` names only what no field says — a handler's write (Bola,
# Lunge, Stoke), a primed board's (Firedraw, Cryoclasm), a rider's. **BOTH ARE HELD EXACTLY TO A DRIVEN CENSUS**
# (`check_kv` §2: every card of the corpus cast on a clean board, on three primed ones, and struck back where it
# left its caster a status; a Beastmaster's card with each beast standing, §2c): a card added later that lays an ingredient reds there until it is named here, a name
# here that lays none reds, and a row here that repeats its card's field reds §1.
const CONJ_FEEDS := {
	"Flamewave": ["burn"], "Cinderfall": ["burn"], "Ember Debt": ["burn"], "Stoke": ["burn"], "Firedraw": ["burn"],
	"Pyre Wake": ["burn"], "Detonation": ["burn"], "Choking Smoke": ["burn"], "Immolate": ["burn"],
	"Blizzard": ["chilled"], "Glacial Prison": ["chilled"], "Rimebinding": ["chilled"], "Cryoclasm": ["chilled"],
	"Deep Winter": ["chilled"], "Hoarfrost Armor": ["chilled"],
	"Bola": ["cripple"], "Lunge": ["cripple"], "Stalking Horse": ["cripple", "poison"],
	"Called Shot": ["sunder"], "Sever": ["sunder"],
	"Mocking Blow": ["mocked"], "Eye of the Storm": ["mocked"], "Vendetta": ["mocked"],
	"Shrapnel Charge": ["poison"], "Loaded Shot": ["poison"], "Snare Trap": ["poison", "stunned"],
	"Call of the Wild": ["mocked"],
	"Summon Ursus": ["mocked"], "Bestial Wrath": ["mocked"], "Call the Wilds": ["mocked"],
	# BATCH KZ — Reckoning's halves (Ruin + Stunned), as the census found them; Pommel Strike's Stun is its field's.
	"Counter Time": ["stunned"], "Deadfall": ["stunned"], "Snare Line": ["stunned"], "Savage Sweep": ["stunned"],
	"Bewitch": ["ruin"], "Covenant of Ash": ["ruin"], "Suffering": ["ruin"], "Transference": ["ruin"], "Anointing": ["ruin"],
	# BATCH LV — Tar Pit's spring lays the Tarred, as a Snare's lays its own; the Burn that joins it is another cast's (the
	# Hunter's next attack, or anyone's), so the label names the one half. A branded enemy's attack lays Ruin on it.
	"Tar Pit": ["tarred"], "Brand of Judgment": ["ruin"],
}


# `battle.gd`'s constants, read where every figure the text resolves reads them (`FIGURE_SOURCES`' cache,
# `_figure_consts`): with `load` at runtime, never `preload` — that script names autoloads, and a `class_name` script
# that preloads it breaks every `--script` harness (CT's rule; a runtime `load` reads it even at a harness's first
# line — KV's probe).
static func _battle_consts() -> Dictionary:
	if not _figure_consts.has("Battle"):
		_figure_consts["Battle"] = (load(String(FIGURE_SOURCES["Battle"])) as Script).get_script_constant_map()
	return _figure_consts["Battle"]


# The ingredients a card feeds: its field's, then the table's — once each, in that order.
static func conj_feeds(ab: Ability) -> Array:
	var out: Array = []
	if ab == null:
		return out
	var table: Dictionary = _battle_consts().get("CONJUNCTIONS", {})
	var ingredients := {}
	for cid in table:
		for half in table[cid]:
			ingredients[String(half)] = true
	var field := String(ab.applies_status.get("id", ""))
	if ingredients.has(field):
		out.append(field)
	for id in CONJ_FEEDS.get(ab.display_name, []):
		if not out.has(String(id)):
			out.append(String(id))
	return out


# **THE LINES**: one for each conjunction a fed ingredient joins, in the table's order, written as the recipe in the
# block's own *Key: value* form — *Conjunction: Rupture (Burn + Chilled)* — every name off the data (the conjunction
# block's rule), the halves in the table row's order. A card feeding both halves of one shows its line once.
static func conjunction_lines(ab: Ability) -> PackedStringArray:
	var out := PackedStringArray()
	var feeds := conj_feeds(ab)
	if feeds.is_empty():
		return out
	var m := _battle_consts()
	var table: Dictionary = m.get("CONJUNCTIONS", {})
	var info: Dictionary = m.get("STATUS_INFO", {})
	for cid in table:
		var pair: Array = table[cid]
		if feeds.has(String(pair[0])) or feeds.has(String(pair[1])):
			out.append("Conjunction: %s (%s + %s)" % [String(info[cid][0]), String(info[pair[0]][0]),
				String(info[pair[1]][0])])
	return out


# ══ BATCH LP — SHARED MECHANICS: ONE HERO BUILDS, ANOTHER FEEDS ON IT ══════════════════════════════════════════════════
#
# **THE DESIGNER's WORDS (13 December)**: *"i want them to synergize with clearly saying it … a hero can cause bleed buildup and
# another benefits from the bleed stacks or a blood loss"*, then *"Build it, Bleed first"*. A SHARED MECHANIC is a thing one
# hero's cards make on an enemy and another hero's cards or runes cash in. One ships: BLEED (the meter `BattleUnit.bleed_buildup`,
# its bleedout, and the Blood Loss a bleedout leaves). The next wait on the designer's playtest of this one.
#
# **A card BUILDS one when its own cast raises an enemy's Bleed meter or opens a bleedout** — `check_lp` §1 casts every card in
# the corpus by its class on a clean board and on primed ones, the Hunter's refused cards on a board holding each companion
# (`check_kv`'s drive), and asserts this table's
# builders are exactly the cards that did, and that every card whose `bleed_build` field is set is one of them (the field the
# source, this table the answer the gate asks). **AND A CARD THAT CALLS A BUILDER BUILDS THROUGH IT**: Summon Companion is
# refused by that drive (its picker), and the companion it may call, Canis, opens Bleed with every blow — so it builds (`via` names
# the call); `check_lp` §1 drives Canis's blow. **A CORE RUNE BUILDS ONE TOO** when its engine lays it on a
# card's strike: Volley's share of Bleed (`MECHANIC_ENGINES`), so a Volley Hunter with no Bleed card still builds it. **A card FEEDS ON one when what it does reads the meter, a bleedout or Blood Loss**
# (Gut Rip consumes the meter, Battle Shout reads it summed across the enemies, Blood Debt pays at a bleedout);
# `check_lp` §1 holds each feeder's read site by its needle, and holds that no other card's handler reads the meter. The meter has no owner, so a feeder reads whatever any hero (or the wolf) built.
# A rune that feeds on one is `Runes.MECHANIC_READ`'s row, offered only while someone here builds it (HE §1 overturned in part).
# **LQ (14 December, the designer's *we dont want to spell it out so plainly*) TOOK LP's WORDS OFF THE SCREENS**: no card says
# *Builds* or *Feeds on* and no tile names who answers it; the word itself — Bleed, its forms, Blood Loss — is drawn bold and red
# wherever a card's or a rune's own text is shown (`scripts/keywords.gd`). These tables are the gate's, not the screens'.
#
# ══ BATCH LT — BURN AND BREAK JOIN (design/draft-and-builds.md §4, the designer's, 20 and 21 December) ══════════════════
#
# **BURN is the second family on the same machinery.** A card BUILDS Burn when its own cast lays Burn on an enemy that lacked
# it — `conj_feeds(ab).has("burn")`, which `check_kv` §2's driven census of the corpus holds exact (Burn is a conjunction
# half, so that census already casts every card for it: clean boards, primed boards, strike-backs on riders); `check_lt` §1
# holds this table's Burn builders equal to that answer. **A card FEEDS ON Burn when what it does reads a Burn already on an
# enemy** — its arm reads a foe's Burn before it lays any (Cinderfall, Firedraw, Pyre Wake, Funeral Pyre, Wildfire,
# Backdraft), its strike reads one (Pyroblast's bonus, Detonation's consumption, Flamewave's and Stoke's lengthening of a Burn
# already lit), or a status it lays reads every Burn on the board (Slow Burn holds its clock, Emberkeep doubles its arrival); `check_lt` §1 holds the arms and the two read sites. **The Pyromancer core is Burn's ENGINE**
# (the designer: *the Mage stays Burn's engine*): its opening Flamewave lays Burn and its Overburn refunds Mana for Burn its
# holder consumes, whoever lit it, so a hero holding it builds Burn with no card drafted (`MECHANIC_ENGINES`). The Hunter's
# Choking Smoke is today's one builder outside the Mage; the Hunter's and the Cleric's new feeders are content, authored with
# the designer one at a time.
#
# **BREAK is a family too, and the one that is never gated** (the designer, 21 December: *every attack carries pressure*):
# `MECHANIC_ALWAYS` names it, so a rune that feeds on it is offerable whatever the party seats (`Runes.mechanic_ok`). No rune
# feeds on it through `Runes.MECHANIC_READ` today. What marks a hero as good at it is the BREAKER mark (`is_breaker`, below).
#
# ══ feat/shared-mechanics — ALL EIGHT (design/draft-and-builds.md §4, *The eight shared mechanics*, decided 21 Dec) ══════
#
# **THE EIGHT, ON BLEED's MACHINERY, AND BREAK BESIDE THEM.** Poison, Crit, Multi-hit, Retaliation, Ward and Renewal join Bleed
# and Burn: each has its builders and feeders here (measured, `check_lu` §1), its engines (`MECHANIC_ENGINES`), its payoff runes
# (`Runes.MECHANIC_READ`, gated on someone here building it) and its keyword (`Keywords.FAMILIES`). What makes a card a builder,
# by kind (the measure `check_lu` §1 runs; `docs/reports/LU.md` §1 has the readings):
# - AN AFFLICTION (Bleed, Burn, Poison): its own cast lays it on an enemy that lacked it (Poison: `conj_feeds`, which
#   `check_kv` §2's driven census holds; Venom Coating through the attacks it coats).
# - A BOON (Ward, Renewal): its cast lays one of the mechanic's statuses (`MECHANIC_STATUSES`) on a hero — an absorb that eats a
#   blow (Ward) or a heal that comes at a turn's start (Renewal).
# - RETALIATION (a boon): after its cast an enemy that strikes a hero is hurt by that strike — health or Break, at once — on a
#   plain blow, a Blocked one or a Parried one. An affliction laid on the striker (Immolate's Burn, the barb's Poison) is not
#   Retaliation: it is the affliction's.
# - AN ACTION (Crit, Multi-hit), read from what the card does at an ordinary (Good) press: Multi-hit — it strikes more than once
#   (`multi_hits` or `random_hits` of 2 or more, or an arm that strikes again: Precision Strike, Berserk, Kill Command, Arcane
#   Arrows); Crit — the strike loop's crit roll names it or a status it lays (`CRIT_CARD_SITES`), or it raises every hero's crit
#   chance (Summon Aguila's bond). A Perfect press's crit (Execute, Triple Shot, Sweeping Strikes) is the press's, not the card's.
# A card FEEDS ON a mechanic when what it does reads it (`check_lu` §2 holds each at its read site).
const MECHANICS := {"bleed": "Bleed", "burn": "Burn", "poison": "Poison", "crit": "Crit", "multihit": "Multi-hit",
	"retaliation": "Retaliation", "ward": "Ward", "renewal": "Renewal", "break": "Break"}
const MECHANIC_ALWAYS := ["break"]
# The kind of each of the eight (the design's three): an affliction on the enemies, a boon on the heroes, an action.
const MECHANIC_KINDS := {"bleed": "affliction", "burn": "affliction", "poison": "affliction", "crit": "action",
	"multihit": "action", "retaliation": "boon", "ward": "boon", "renewal": "boon"}
# **WHO HAS ACCESS (the design's table, *By class*)**: each class leans into two and dips into two; the other four it has no
# access to. **NO ACCESS MEANS NO PAYOFFS** (the designer, 23 Dec; `design/draft-and-builds.md` §4): a class is never offered a
# card, core rune or rune that FEEDS ON one of them (`access_ok`, asked at every offer's door: `offerable` for a card,
# `Runes.eligible_ids` for a rune, and the party pick's answer). A card or core that only BUILDS one of them (the Hunter's
# volleys, Salve, Spirit Bond, Tripwire, the Ambusher; the Warrior's Interpose and Pommel Strike) is offered as ever and counts
# toward no mechanic for its class (`builds_of`, `class_mechanics`). Break is outside the eight: everyone.
const CLASS_ACCESS := {
	"warrior": {"lean": ["bleed", "retaliation"], "dip": ["multihit", "renewal"]},
	"mage": {"lean": ["burn", "multihit"], "dip": ["crit", "ward"]},
	"cleric": {"lean": ["ward", "renewal"], "dip": ["poison", "retaliation"]},
	"hunter": {"lean": ["poison", "crit"], "dip": ["bleed", "burn"]},
}
# The design's targets for a lean and a dip (*What lean, dip and no access mean*): core runes built on it, abilities that apply,
# feed or use it, runes for it. Read by the report's table (`docs/reports/LU.md` §6) and nothing in play.
const ACCESS_TARGETS := {"lean": {"cores": [1, 99], "cards": [4, 6], "runes": [2, 3]},
	"dip": {"cores": [0, 0], "cards": [1, 2], "runes": [1, 1]}}
# A boon's statuses — what its builders lay on a hero (`check_lu` §1 holds each: an absorb eats a struck blow, a renewal heals
# at the bearer's turn start). Mana Shield is no Ward (it pays Mana for a blow, it absorbs none).
const MECHANIC_STATUSES := {
	"ward": ["barrier", "shield_charges", "vespers"],
	"renewal": ["renewal", "consecration", "battle_trance", "bulwark", "salve", "spirit_heal"],
}
# The crit roll's own names (`battle._resolve_strike_loop`'s crit block): a card whose ordinary strike carries a crit of its own,
# or that lays the status the block reads. `check_lu` §1 holds the block's names to this table.
const CRIT_CARD_SITES := {
	"Pommel Strike": "POMMEL_STRIKE_CRIT if ab.display_name == \"Pommel Strike\"",
	"Ice Lance": "ab.display_name == \"Ice Lance\" and strike_target.has_status(\"frozen\")",
	"Hold Breath": "attacker.has_status(\"held_breath\")",
	"Summon Aguila": "best = maxf(best, 0.10 * _bond_mult(h, \"aguila\"))",
}
const MECHANIC_CARDS := {
	"Hack and Slash": {"builds": ["bleed", "multihit"]}, "Rampage": {"builds": ["bleed", "multihit"]}, "Wildstrikes": {"builds": ["bleed"]},
	"Gut Rip": {"builds": ["bleed"], "feeds": ["bleed"]},
	"Summon Canis": {"builds": ["bleed"]}, "Savage Sweep": {"builds": ["bleed"]},
	"Summon Companion": {"builds": ["bleed"], "via": "Canis"},
	"Call the Wilds": {"builds": ["bleed"]}, "Call of the Wild": {"builds": ["bleed"]},
	"Battle Shout": {"feeds": ["bleed"]}, "Blood Debt": {"feeds": ["bleed"]},
	# BATCH LT — BURN: the builders as `check_kv` §2's census finds them, the feeders as `check_lt` §1's read sites find them.
	"Fireball": {"builds": ["burn"]}, "Immolate": {"builds": ["burn"]}, "Firestorm": {"builds": ["burn", "multihit"]},
	"Ember Debt": {"builds": ["burn"]}, "Smoulder": {"builds": ["burn"]}, "Choking Smoke": {"builds": ["burn"]},
	"Flamewave": {"builds": ["burn"], "feeds": ["burn"]}, "Stoke": {"builds": ["burn"], "feeds": ["burn"]},
	"Detonation": {"builds": ["burn"], "feeds": ["burn"]},
	"Cinderfall": {"builds": ["burn"], "feeds": ["burn"]}, "Firedraw": {"builds": ["burn"], "feeds": ["burn"]},
	"Pyre Wake": {"builds": ["burn"], "feeds": ["burn"]},
	"Funeral Pyre": {"builds": ["ward"], "feeds": ["burn"]}, "Wildfire": {"feeds": ["burn"]}, "Backdraft": {"feeds": ["burn"]},
	# BATCH LV — the Hunter's own attacks light a Tarred enemy.
	"Tar Pit": {"builds": ["burn"], "via": "the Hunter's attacks on a Tarred enemy"},
	"Pyroblast": {"feeds": ["burn"]}, "Slow Burn": {"feeds": ["burn"]}, "Emberkeep": {"feeds": ["burn"]},
	# feat/shared-mechanics — POISON: `conj_feeds`' Poison (check_kv §2's census), and Venom Coating through the attacks it coats.
	"Snare Trap": {"builds": ["poison"]}, "Shrapnel Charge": {"builds": ["poison"]}, "Explosive Shot": {"builds": ["poison"]},
	"Loaded Shot": {"builds": ["poison"]}, "Stalking Horse": {"builds": ["poison"]},
	"Venom Coating": {"builds": ["poison"], "via": "the coated attacks"},
	# CRIT: the crit roll's own names (`CRIT_CARD_SITES`); Crossfire feeds on a crit (each one splashes).
	"Pommel Strike": {"builds": ["crit"]}, "Ice Lance": {"builds": ["crit"]}, "Hold Breath": {"builds": ["crit"]},
	"Summon Aguila": {"builds": ["crit"]}, "Crossfire": {"builds": [], "feeds": ["crit"]},
	# MULTI-HIT: two strikes or more by the card's own figures, or an arm that strikes again; Arcane Echo counts hits.
	"Aimed Volley": {"builds": ["multihit"]}, "Drumfire": {"builds": ["multihit"]}, "Triple Shot": {"builds": ["multihit"]},
	"Arcane Barrage": {"builds": ["multihit"]}, "Arcane Explosion": {"builds": ["multihit"]},
	"Magic Missiles": {"builds": ["multihit"]}, "Razor Ice": {"builds": ["multihit"]}, "War Stomp": {"builds": ["multihit"]},
	"Sweeping Strikes": {"builds": ["multihit"]}, "Precision Strike": {"builds": ["multihit"]},
	"Berserk": {"builds": ["multihit"]}, "Kill Command": {"builds": ["bleed", "multihit"]},
	"Arcane Arrows": {"builds": ["multihit"]},
	# THE DESIGNER, 23 DEC — Anointing is an ordinary card: it counts hits to lay Ruin, a class tool, and pays off no Multi-hit.
	"Arcane Echo": {"feeds": ["multihit"]},
	# RETALIATION: a strike on a hero hurts the striker after the cast; Grudge-like cards none yet.
	"Retaliation": {"builds": ["retaliation"]}, "Feint": {"builds": ["retaliation"]}, "Tripwire": {"builds": ["retaliation"]},
	"Consecrated Ground": {"builds": ["retaliation"]}, "Penance": {"builds": ["retaliation"]},
	"Turn the Blade": {"builds": ["retaliation"]},
	# BATCH LV — THE DESIGNER's READING, over the measure's: the design names it the Cleric's Retaliation dip, though what an
	# enemy's attack brings back on it is Ruin and not health or Break at once (`docs/reports/LV.md`).
	"Brand of Judgment": {"builds": ["retaliation"], "via": "the Ruin its attacks lay on it"},
	# WARD: an absorb on a hero (`MECHANIC_STATUSES.ward`); Aegis Reversal spends one.
	"Divine Shield": {"builds": ["ward"]}, "Mantle": {"builds": ["ward"]}, "Nexus Ward": {"builds": ["ward"]},
	"Interpose": {"builds": ["ward"]}, "Vespers": {"builds": ["ward"]}, "Aegis Reversal": {"feeds": ["ward"]},
	# RENEWAL: a heal at the turn's start on a hero (`MECHANIC_STATUSES.renewal`).
	"Renewal": {"builds": ["renewal"]}, "Dark Pact": {"builds": ["renewal"]}, "Consecration": {"builds": ["renewal"]},
	"Battle Trance": {"builds": ["renewal"]}, "Bulwark of Fortitude": {"builds": ["renewal"]}, "Salve": {"builds": ["renewal"]},
	"Spirit Bond": {"builds": ["renewal"]}, "Resurrection": {"builds": ["renewal"]},
	"Bloom": {"feeds": ["renewal"]},  # BATCH LV — it harvests every Renewal
}
# The engines that build a shared mechanic: Volley's arrows add Bleed on every card's strike (`VOLLEY_STEP`); the Pyromancer's
# Overburn builds Burn (BATCH LT: its opening Flamewave lays it, and its refund turns what its holder consumes into Mana).
const MECHANIC_ENGINES := {"volley": ["bleed"], "overburn": ["burn"],
	# feat/shared-mechanics: the Survivalist's barb Poisons a striker; Lethal Aim's Focus and the Arcanist's Resonance add crit
	# chance; the Weaver's every third cast strikes again and the Ambusher adds copies of an arrow.
	"trapper": ["poison"], "lethal_aim": ["crit"], "resonance": ["crit"], "cast_echo": ["multihit"], "ambusher": ["multihit"],
	# feat/avenger-core: THE DESIGNER's READING, as Brand of Judgment's row above: an enemy that hits the Warrior is marked, and what
	# comes back on it is every hero's harder blows, not health or Break at once.
	"avenger": ["retaliation"],
	# feat/butcher-core: each hit of the Warrior's abilities adds Bleed, and his basic attack opens what the heroes have filled.
	"butcher": ["bleed"],
	# feat/mender-core: the Cleric's Heal lays Renewal, and an enemy's hit brings its next heal at once.
	"mender": ["renewal"]}
# An engine BUILT ON a mechanic that does not build it: its passive feeds on it (the Devout's Conviction pays Faith for each absorb).
# The report's count of cores on a mechanic reads both tables; the builder gate reads `MECHANIC_ENGINES` alone.
const MECHANIC_ENGINE_FEEDS := {"conviction": ["ward"]}


# ══ BATCH LT — THE BREAKER MARK: WHO IS GOOD AT BREAK ═══════════════════════════════════════════════════════════════════
#
# **A card is a BREAKER when the Break one cast lays — its card's Break figure (`pressure`, the *BD* the card shows) times the
# hits it strikes (`multi_hits` or `random_hits`, one when it has neither) — is MORE than that of at least three quarters of
# its class's cards that lay any** (`BREAKER_SHARE`): the top quarter of the class, ties never splitting it, so a class with
# many cards at one figure marks none of them by accident. A card's class is where it is authored (`card_class`). The
# threshold is the batch's (the brief asked for one and for it to be listed: `docs/reports/LT.md`); the figure is the
# designer's to move. **What it does not read**: a talent or rune that adds Break (Pressure Point, Broken Will), a stance's
# split (Lunge), Overpressure — the card's own figures only, which is what the card shows.
const BREAKER_SHARE := 0.75
const BREAKER_MARK := "Breaker"

static var _card_class := {}
static var _breakers := {}


# The class a card is authored for — its kit, class kit, class shelf, or a lineage's shelf, pool, enablers and opening — or "".
static func card_class(display_name: String) -> String:
	if _card_class.is_empty():
		for ck in ["warrior", "mage", "cleric", "hunter"]:
			var names: Array = draft_pool(ck) + class_kit_names(ck)
			for sp in SPEC_IDS[ck]:
				names += spec_pool(sp) + core_enablers(sp)
				for a in spec_abilities(sp):
					if a != null:
						names.append(a.display_name)
			for kab in kit(ck):
				names.append(kab.display_name)
			for nm in names:
				if not _card_class.has(String(nm)):
					_card_class[String(nm)] = ck
	return String(_card_class.get(display_name, ""))


# The Break one cast of `ab` lays, by its card's own figures.
static func cast_break(ab: Ability) -> int:
	if ab == null:
		return 0
	return ab.pressure * maxi(1, maxi(ab.multi_hits, ab.random_hits))


# Every Breaker, by name — THE ONE ANSWER the card, its hover and `check_lt` §5 read.
static func breakers() -> Array:
	if _breakers.is_empty():
		var by_class := {}
		for ab in ability_corpus():
			var ck := card_class(ab.display_name)
			var b := cast_break(ab)
			if ck == "" or b <= 0:
				continue
			if not by_class.has(ck):
				by_class[ck] = []
			(by_class[ck] as Array).append([ab.display_name, b])
		for ck2 in by_class:
			var rows: Array = by_class[ck2]
			for r in rows:
				var below := 0
				for o in rows:
					if int(o[1]) < int(r[1]):
						below += 1
				if below >= ceili(BREAKER_SHARE * rows.size()):
					_breakers[String(r[0])] = ck2
	return _breakers.keys()


static func is_breaker(display_name: String) -> bool:
	breakers()
	return _breakers.has(display_name)


# The mechanics card `card_name` builds / feeds on — THE ONE ANSWER each, so the party's builders and the gate cannot
# disagree.
static func mechanic_builds(card_name: String) -> Array:
	return (MECHANIC_CARDS.get(card_name, {}) as Dictionary).get("builds", [])


static func mechanic_feeds(card_name: String) -> Array:
	return (MECHANIC_CARDS.get(card_name, {}) as Dictionary).get("feeds", [])


static func engine_builds(engine_id: String) -> Array:
	return MECHANIC_ENGINES.get(engine_id, [])


# The mechanics any of the cards `names` or the engines `engines` builds, in `MECHANICS`' order — what the heroes' seated
# cards and held engines, or a fight's heroes, can make (`Run.party_builds`, `battle._mech_builds`). **A build outside its
# class's access counts toward nothing** (the designer, 23 Dec): the Hunter's Drumfire builds no Multi-hit here.
static func builds_of(names: Array, engines: Array = []) -> Array:
	var out: Array = []
	for m in MECHANICS:
		var hit := false
		for n in names:
			if mechanic_builds(String(n)).has(m) and out_of_access(card_class(String(n)), [m]).is_empty():
				hit = true
				break
		for e in engines:
			if not hit and engine_builds(String(e)).has(m) and out_of_access(engine_class(String(e)), [m]).is_empty():
				hit = true
		if hit:
			out.append(m)
	return out


# The shared mechanics card `card_name` builds or feeds on (Break aside), in `MECHANICS`' order.
static func card_mechanics(card_name: String) -> Array:
	var row: Dictionary = MECHANIC_CARDS.get(card_name, {})
	var out: Array = []
	for m in MECHANICS:
		if MECHANIC_ALWAYS.has(m):
			continue
		if (row.get("builds", []) as Array).has(m) or (row.get("feeds", []) as Array).has(m):
			out.append(m)
	return out


# The mechanics class `class_key` has access to: its leans, then its dips.
static func class_access(class_key: String) -> Array:
	var a: Dictionary = CLASS_ACCESS.get(class_key, {})
	return (a.get("lean", []) as Array) + (a.get("dip", []) as Array)


# "lean", "dip" or "" (no access) — class `class_key`'s footing in mechanic `m`.
static func access_kind(class_key: String, m: String) -> String:
	var a: Dictionary = CLASS_ACCESS.get(class_key, {})
	for k in ["lean", "dip"]:
		if (a.get(k, []) as Array).has(m):
			return k
	return ""


# The mechanics of `mechs` class `class_key` has no access to. A class the table does not know, or a mechanic outside the eight
# (Break), is never out.
static func out_of_access(class_key: String, mechs: Array) -> Array:
	if not CLASS_ACCESS.has(class_key):
		return []
	var ok_list := class_access(class_key)
	return mechs.filter(func(m): return MECHANIC_KINDS.has(String(m)) and not ok_list.has(String(m)))


# **THE ACCESS GATE FOR A CARD**: whether `card_name` may be offered to a hero of its own class — no mechanic it FEEDS ON lies
# outside that class's access (no access means no payoffs, the designer, 23 Dec). `offerable` asks it for every card; the class
# is where the card is authored (`card_class`). No card is withheld today: what it guards is the next payoff authored.
static func access_ok(card_name: String) -> bool:
	return out_of_access(card_class(card_name), mechanic_feeds(card_name)).is_empty()


# The shared mechanics card `card_name` counts toward for its own class — `card_mechanics` less what lies outside the class's
# access, which counts toward nothing (the designer, 23 Dec). What the report's table counts.
static func class_mechanics(card_name: String) -> Array:
	var ck := card_class(card_name)
	return card_mechanics(card_name).filter(func(m): return out_of_access(ck, [m]).is_empty())


# ---------- BATCH CL §1 — THE VALUE RESOLVER ----------
# A percentage is followed by its computed value in parentheses:
# "20% of maximum health (34)". THE PARENTHETICAL IS COMPUTED HERE AND IS NEVER
# AUTHORED INTO A STRING. An authored "(34)" would be a second copy of a number
# the code already owns, in two hundred new places — which is the exact drift
# `text-audit.html` exists to catch, reintroduced at scale. A description
# carries a TOKEN and this expands it; a literal digit inside parentheses in any
# authored field is a defect.
#
#   {mhp:20}          20% of maximum health (34)
#   {mhp:20|target}   20% of the target's maximum health
#   {chp:20}          20% of current health (28)     — volatile, MOVES, correct
#   {res:3}           3% of maximum Mana (4)         — names the live resource
#   {atk:8}           8% of Attack (12)
#   {tot:25|block}    +25% Block chance (→ 35%)      — CHIPS ONLY
#
# `ctx` carries whatever bases the calling surface actually HAS, and nothing is
# required. A surface with no hero — the draft card, the offer picker, the
# glossary — passes {} and every token falls back to the bare percentage with
# no parenthetical, no placeholder and no dash, which is §1's third resolution
# case. This is why the resolver cannot fail: an absent base is a legal answer.
#
# THE OWNER SUFFIX IS WHAT MAKES §4.2 MECHANICAL. The words come from HERE, so
# the prose's "whose percentage" and the base the renderer divides into can no
# longer drift apart — naming the owner and resolving against it are one edit.
# A self-owned value is bare ("maximum health") because the pronouns are gone;
# an other-owned one says whose. Target- and ally-owned values are usually
# unresolvable at tooltip time (the tooltip is built for the CASTER, before a
# target is picked), so they correctly fall through to the bare percentage.
const _VALUE_WORDS := {
	"mhp": {"words": "maximum health", "key": "max_hp"},
	"chp": {"words": "current health", "key": "hp"},
	"atk": {"words": "Attack", "key": "attack"},
	"res": {"words": "maximum %s", "key": "max_resource"},
}

# The already-final case (§1, first resolution case). On a status chip a final
# percentage resolves to the resulting TOTAL, because mid-fight the useful
# number is what Block actually IS now. Everywhere else a final percentage
# stands alone — a card reading "+25% Block chance (25%)" is noise.
const _TOTAL_STATS := {
	"block": {"label": "Block chance", "key": "block_chance"},
	"parry": {"label": "Parry chance", "key": "parry_chance"},
	"crit": {"label": "critical chance", "key": "crit_bonus"},
}

# ══ BATCH IJ §2 — A FIGURE READ OFF ITS CONSTANT ══════════════════════════════
# **A NUMBER THE PLAYER READS IS FORMATTED FROM THE CONSTANT THE FIGHT USES** (II §0.7's rule,
# built at IJ). A text names its figure as a token and `resolve_figures` writes the value in
# at the table's ONE door — `Ability.make` (a card's description and its Perfect),
# `Runes._load` (a rune's text), `Glossary._load` (an entry's words) and `engine_desc` (a
# core rune's rule) — so every surface reads the resolved words and none reads a token:
#   `{=Battle.VESPERS_PCT*100}`  a constant of a game script (`FIGURE_SOURCES`), times a scale;
#   `{=@damage}`                 a field of the entry the text belongs to (a dotted path walks
#                                a dictionary or an array: `{=@payload.stat.max_hp_pct*100}`);
#   `{=@damage*Ability.GRADE_DMG_MULT.perfect}`  one reference times another;
#   `{=Run.figure_modifiers_dealt_beneath_top}`  a COUNT a figure source computes off its own constants (IY §0.5: a
#                                a count a door can compute belongs behind a door) — a static function of the source
#                                whose name begins `figure_` and takes nothing, called at the door.
# A figure prints whole when it is whole and to two places when it is not. **A token that
# names nothing stays on the screen and is pushed as an error**, and `check_ij` reds on any
# token left on any surface — a text can stop reading its constant only by saying so.
const FIGURE_SOURCES := {
	"Ability": "res://scripts/ability.gd",
	"Battle": "res://scripts/battle.gd",
	"Classes": "res://scripts/classes.gd",
	"Relics": "res://scripts/relics.gd",
	"Run": "res://scripts/run_state.gd",
	"Runes": "res://scripts/runes.gd",
	"Talents": "res://scripts/talents.gd",
	"Unit": "res://scripts/unit.gd",
}

static var _figure_consts := {}
static var _figure_rx: RegEx = null


static func resolve_figures(text: String, fields: Dictionary = {}) -> String:
	if text == "" or not text.contains("{="):
		return text
	if _figure_rx == null:
		_figure_rx = RegEx.new()
		_figure_rx.compile("\\{=([^{}*]+)(?:\\*([^{}]+))?\\}")
	var found := _figure_rx.search_all(text)
	var out := text
	# Spliced RIGHT TO LEFT, as `resolve_values` does, so every match's offsets stay valid.
	for i in range(found.size() - 1, -1, -1):
		var m: RegExMatch = found[i]
		var v: Variant = figure_value(m.get_string(1).strip_edges(), fields)
		var k: Variant = 1.0
		var ks := m.get_string(2).strip_edges()
		if ks != "":
			k = float(ks) if ks.is_valid_float() else figure_value(ks, fields)
		if v == null or k == null:
			push_error("A figure token names nothing: %s" % m.get_string(0))
			continue
		out = out.substr(0, m.get_start()) + figure_text(float(v) * float(k)) + out.substr(m.get_end())
	return out


# The value a token names, or null. `@path` reads the entry's own fields; `Source.NAME.path`
# reads a constant off the script `FIGURE_SOURCES` names, at runtime, so a script that names
# an autoload is read and never preloaded (CT's rule).
static func figure_value(ref: String, fields: Dictionary = {}) -> Variant:
	var parts: Array = Array(ref.split("."))
	var cur: Variant = null
	if ref.begins_with("@"):
		cur = fields
		parts[0] = String(parts[0]).substr(1)
	else:
		var src := String(parts.pop_front())
		if not FIGURE_SOURCES.has(src):
			return null
		if not _figure_consts.has(src):
			_figure_consts[src] = (load(String(FIGURE_SOURCES[src])) as Script).get_script_constant_map()
		cur = _figure_consts[src]
		# BATCH IY §0.5 — A COUNT A DOOR CAN COMPUTE: no constant of that name, so a `figure_` function of the source.
		if parts.size() == 1 and String(parts[0]).begins_with("figure_") and not (cur as Dictionary).has(parts[0]):
			return _figure_count(src, String(parts[0]))
	for p in parts:
		if cur is Dictionary and (cur as Dictionary).has(p):
			cur = cur[p]
		elif cur is Array and String(p).is_valid_int() and int(p) < (cur as Array).size():
			cur = cur[int(p)]
		else:
			return null
	return cur if typeof(cur) == TYPE_INT or typeof(cur) == TYPE_FLOAT else null


# BATCH IY §0.5 — the count a figure source computes: its static `figure_` function taking nothing, called on the script
# (read at runtime, never preloaded — CT's rule), its return an int or a float, or null.
static func _figure_count(src: String, fn: String) -> Variant:
	var sc := load(String(FIGURE_SOURCES[src])) as Script
	for m in sc.get_script_method_list():
		if String(m["name"]) == fn and (int(m["flags"]) & METHOD_FLAG_STATIC) != 0 and (m["args"] as Array).is_empty():
			var v: Variant = sc.call(fn)
			return v if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT else null
	return null


static func figure_text(x: float) -> String:
	var r := snappedf(x, 0.01)
	if is_equal_approx(r, roundf(r)):
		return "%d" % int(roundf(r))
	return String.num(r, 2).rstrip("0").rstrip(".")


static var _value_rx: RegEx = null


static func resolve_values(text: String, ctx: Dictionary = {}) -> String:
	if text == "" or not text.contains("{"):
		return text
	if _value_rx == null:
		_value_rx = RegEx.new()
		_value_rx.compile("\\{(mhp|chp|atk|res|tot):(\\d+(?:\\.\\d+)?)(?:\\|(\\w+))?\\}")
	var found := _value_rx.search_all(text)
	if found.is_empty():
		return text
	# Spliced RIGHT TO LEFT so every match's offsets stay valid: each expansion
	# only ever changes the string after the match being replaced, and the next
	# one worked on lies entirely before it.
	var out := text
	for i in range(found.size() - 1, -1, -1):
		var m: RegExMatch = found[i]
		out = out.substr(0, m.get_start()) \
			+ _expand_value(m.get_string(1), float(m.get_string(2)),
				m.get_string(3), ctx) \
			+ out.substr(m.get_end())
	return out


static func _expand_value(kind: String, pct: float, owner: String,
		ctx: Dictionary) -> String:
	# Whole percentages print whole; the Arcanist's 1.5 and 0.75 steps keep
	# their one decimal, which is the only place a fraction appears.
	var num := ("%d" % int(pct)) if is_equal_approx(pct, float(int(pct))) \
		else String.num(pct, 2).rstrip("0").rstrip(".")
	if kind == "tot":
		var stat: Dictionary = _TOTAL_STATS.get(owner, {})
		var bare := "+%s%% %s" % [num, String(stat.get("label", owner))]
		if stat.is_empty() or not ctx.has(stat["key"]):
			return bare
		# The chip's stat is carried as a fraction (0.10 = 10%); the token's
		# percentage is added to it, so the chip states what the stat became.
		var total := float(ctx[stat["key"]]) * 100.0 + pct
		return "%s (→ %d%%)" % [bare, int(round(total))]
	var spec: Dictionary = _VALUE_WORDS.get(kind, {})
	if spec.is_empty():
		return "%s%%" % num
	var words := String(spec["words"])
	var key := String(spec["key"])
	if kind == "res":
		# NO GENERIC WORD FOR A RESOURCE THAT HAS A NAME: a unit knows whether
		# it spends Rage or Mana, and "maximum resource" reads like a debug
		# string. With no unit the percentage stands alone anyway.
		if not ctx.has("resource_name") or String(ctx["resource_name"]) == "":
			return "%s%%" % num
		words = words % String(ctx["resource_name"])
	match owner:
		"target":
			words = "the target's " + words
			key = "target_" + key
		"ally":
			words = "the ally's " + words
			key = "ally_" + key
	var bare := "%s%% of %s" % [num, words]
	if not ctx.has(key):
		return bare
	return "%s (%d)" % [bare, int(round(float(ctx[key]) * pct * 0.01))]


# The ctx a live BattleUnit supplies. Kept HERE rather than in battle.gd so the
# hero sheet and the battle tooltip cannot disagree about what a token resolves
# against — the sheet builds the same dict from a config, and both go through
# one resolver.
static func value_ctx_from_unit(u) -> Dictionary:
	if u == null:
		return {}
	return {
		"max_hp": u.max_hp, "hp": u.hp, "attack": u.attack,
		"max_resource": u.max_resource, "resource_name": u.resource_name,
		"block_chance": u.block_chance, "parry_chance": maxf(u.parry_chance, 0.0),
		"crit_bonus": u.crit_bonus,
	}


# The same ctx off the hero sheet's side, where the hero is a config dict and a
# `Run.party` member rather than a spawned unit. The sheet's `cfg` has already
# been through the full sixty-line prologue (kit overrides, passive, spec stats,
# tree, runes, node scaling) by the time this is called, so the bases here are
# the same ones the battle spawn will produce. `member` carries the only thing
# `cfg` cannot: how much health the hero is actually on right now.
static func value_ctx_from_config(cfg: Dictionary, member: Dictionary = {}) -> Dictionary:
	var ctx := {
		"max_hp": int(cfg.get("max_hp", 0)),
		"attack": int(cfg.get("attack", 0)),
		"max_resource": int(cfg.get("max_resource", 0)),
		"resource_name": String(cfg.get("resource_name", "")),
		"block_chance": float(cfg.get("block_chance", 0.0)),
		"parry_chance": maxf(float(cfg.get("parry_chance", 0.0)), 0.0),
		"crit_bonus": float(cfg.get("crit_bonus", 0.0)),
	}
	if member.has("hp"):
		ctx["hp"] = int(member["hp"])
	return ctx


# Resolve a pool NAME to its Ability, from either pool. The `spec` argument
# survives from the Batch 30 signature and only steers the three hunter
# trophy tables; everything else resolves by name alone, because a display
# name is unique across the whole game.
static func spec_pool_ability(spec: String, display_name: String) -> Ability:
	if spec == "sharpshooter":
		var ss := sharpshooter_pool_ability(display_name)
		if ss != null:
			return ss
	if spec == "mystic":
		var sv := survivalist_pool_ability(display_name)
		if sv != null:
			return sv
	return pool_ability(display_name)


# THE resolver. Order matters only for speed — no name lives in two of
# these. Nothing here holds a second copy of an ability that exists
# elsewhere: kit pieces are read back out of the living kits and
# talent-granted ones out of the living trees, so a pool copy can never
# drift from the copy the kit or the talent hands out.
static func pool_ability(display_name: String) -> Ability:
	# BATCH BO: the draft's own defs come first — they are a plain match and
	# nothing else in the game holds a copy of them, so a drafted ability
	# resolves everywhere an earned one already did (battle spawn, hero sheet,
	# blacksmith pairing, upgrade eligibility) with no second resolver.
	var drafted := draft_ability(display_name)
	if drafted != null:
		return drafted
	# BATCH GN — a card that lives only in a class kit.
	var kit_only := class_kit_ability(display_name)
	if kit_only != null:
		return kit_only
	# BATCH GS §1 — the four cards that were a lineage's basic attack, drafted
	# by name now.
	var over := basic_override_ability(display_name)
	if over != null:
		return over
	var beast := beastmaster_pool_ability(display_name)
	if beast != null:
		return beast
	var ss := sharpshooter_pool_ability(display_name)
	if ss != null:
		return ss
	var sv := survivalist_pool_ability(display_name)
	if sv != null:
		return sv
	var pend := pending_talent_ability(display_name)
	if pend != null:
		return pend
	var trimmed := trimmed_kit_ability(display_name)
	if trimmed != null:
		return trimmed
	var vault := vault_ability(display_name)
	if vault != null:
		return vault
	# Another spec of the same class starts with it — read the live kit.
	for class_key in SPEC_IDS:
		for spec_id in SPEC_IDS[class_key]:
			for ab in spec_abilities(spec_id):
				if ab.display_name == display_name:
					return ab
	# A talent node grants it (new_ability payloads live in the trees).
	return Talents.granted_ability(display_name)


# ================== BATCH CZ §0 — THE ENUMERATION, IN ONE PLACE ==================
#
# **WHAT ARE ALL THE ABILITIES IN THE GAME?** Four gates asked that question and
# each carried its own copy of the answer — `check_cm`, `check_cn`, `check_co`
# and `check_cy` — and the first three copies were WRONG in the same way for as
# long as they have existed. This function is the only copy now.
#
# THE HOLE, AND WHY IT MATTERED. The Batch CL walk enumerates the kits, the
# class pools and the spec pools. **A talent node that GRANTS an ability which
# is in no pool is invisible to it**, and there are FIVE: Backdraft, Pyroblast,
# Glacial Prison, Cryoclasm and INTERCESSION. CY found them by walking
# `Talents.LANE_TREES` for its own population and reported the gap rather than
# closing it; CN's timing-bar table and CO's recast-refusal table were both
# derived over the 211 the CL walk reaches, so both were derived over an
# incomplete set. **`check_cz.gd` re-runs both criteria over the complete 216
# and reports what the five turn out to be.**
#
# IT LIVES ON `Classes` RATHER THAN IN A GATE because the question is about the
# GAME'S DATA, not about testing it: a gate that owns the answer is a second
# authority the game itself never consults. `pool_ability` already falls
# through to `Talents.granted_ability` for the same reason (see just above), so
# the reach into the trees is not a new dependency — it is the one this file
# already has, used a second time.
#
# NULLS ARE SKIPPED IN SILENCE HERE AND ASSERTED IN THE GATE. A grant naming an
# ability that resolves to nothing is a real defect, but this function's job is
# to return a corpus; `check_cz.gd` walks the same grant names and fails on any
# that does not resolve, so the defect still has exactly one place that shouts.
static func ability_corpus() -> Array:
	var out: Array = []
	var seen := {}
	var add := func(ab):
		if ab == null or seen.has(ab.display_name):
			return
		seen[ab.display_name] = true
		out.append(ab)
	# BATCH DY §3 — THE `class_pool(key)` LOOP THAT STOOD HERE IS GONE WITH
	# `CLASS_POOLS`. **THE CORPUS DID NOT MOVE**: it reads 227 before and after,
	# because §1 and §2 re-homed the seven names that were reachable through
	# this loop and no other into live draft and boss pools FIRST. Every other
	# name the loop reached is in a kit, a spec pool or a draft pool as well.
	# THE ORDER WAS THE WHOLE OF IT — deleting the container first would have
	# dropped the corpus to 220 mid-batch and moved the printed population of
	# roughly fifteen gates for no reason.
	for key in ["warrior", "mage", "cleric", "hunter"]:
		for ab in kit(key):
			add.call(ab)
		# BATCH GN — THE CLASS KITS, WALKED BEFORE THE POOLS THEY LEFT. Five
		# cards reached this walk only through `class_draft_pool` until GN moved
		# them into `CLASS_KITS`, so this loop is what keeps them in the corpus
		# (DY §3's order: re-home, then remove). Magic Burst is new, and it is
		# the corpus's one addition.
		for ab in class_kit(key):
			add.call(ab)
		for nm in class_draft_pool(key):
			add.call(pool_ability(String(nm)))
	for spec in SPEC_INFO:
		# BATCH DU §4 CLOSED A HOLE HERE: `apply_kit_overrides` replaced slot 0
		# for four lineages at spawn, none of the four sat in any pool or in
		# `spec_abilities()`, and a walk over the unoverridden class kit could
		# not see them — Fireball, Frostbolt and Arcane Explosion out of Magic
		# Bolt, and SHADOWREND, THE OCCULTIST'S, OUT OF SMITE (DV §5's
		# correction: two class kits, not one). The walk that closed it built a
		# cfg, applied the overrides and read what came out.
		# **BATCH GS §1 DELETED THE OVERRIDES AND THE WALK WENT WITH THEM.** The
		# four are drafted by name now, each on its lineage's shelf, so the
		# `spec_draft_pool` loop below reaches them through `pool_ability` —
		# the hole DU closed stays closed by a pool rather than by a replay.
		for ab in spec_abilities(spec):
			add.call(ab)
		for nm in spec_pool(spec):
			add.call(spec_pool_ability(spec, String(nm)))
		for nm in spec_draft_pool(spec):
			add.call(spec_pool_ability(spec, String(nm)))
	for nm in talent_granted_names():
		add.call(Talents.granted_ability(String(nm)))
	return out


# The display names every talent node GRANTS, in tree order. Split out from
# `ability_corpus` so a gate can walk the same names and assert that each one
# still resolves — the corpus itself skips a null, and something has to notice.
# Both grant shapes go through it: `new_ability` (the node carries the
# definition) and `grant_ability` (the node names a card defined elsewhere).
static func talent_granted_names() -> Array:
	var out: Array = []
	var seen := {}
	# BATCH FX — ONE TREE, AND IT GRANTS NOTHING (DO's rule and FX's line), so
	# this walk returns empty; it is kept because a grant authored into the
	# tree later is exactly what the corpus has to see.
	for node in Talents.TREE:
		var pay: Dictionary = node.get("payload", {})
		var nm := ""
		if pay.has("new_ability"):
			nm = String(pay["new_ability"]["display_name"])
		elif pay.has("grant_ability"):
			nm = String(pay["grant_ability"])
		if nm == "" or seen.has(nm):
			continue
		seen[nm] = true
		out.append(nm)
	return out


# -- THE DRAFTED ABILITIES — ONE HUNDRED AND EIGHTY-FOUR OF A TARGET 184 (BO..LV) --
#
# BATCH LV — 184: Brand of Judgment and Bloom joined the Cleric's class shelf and Tar Pit the Hunter's, the designer's
# (`design/content-designs.md`).
#
# BATCH JQ — 181: Forsake joined the Cleric's class shelf and Read the Tell the Warrior's, the batch's cards for the
# designer's answers to the warband (179 from IF §2).
#
# BATCH IF §2 — 179: Smoulder joined the Pyromancer's shelf (178 from HL §1, when
# Guard Change left the Swordmaster's to travel with the Stances).
#
# BATCH HB §2 — 179: Tripwire joined the Survivalist's shelf when Summon Companion
# took its class-kit slot, and its one definition stays in `spec_abilities`.
#
# BATCH GS §1 — THE DRAFT IS 178, AND THE 29 IT GAINED ARE NOT DEFINED HERE. They
# are the cards a lineage opened with until an engine stopped bringing them; each
# keeps its one definition where it was — `spec_abilities`, or
# `basic_override_ability` for the four that were a lineage's basic — and
# `pool_ability` resolves them there.
#
# BATCH GN — FIVE OF THE CLASS-WIDE DEFINITIONS BELOW ARE CLASS-KIT CARDS NOW
# (Nexus Ward, Magic Missiles, Ministration, Consecration, Unburden). They left
# the draft pools and their one definition stays here, where the resolver
# already reads it; `CLASS_KITS` names them.
#
# BATCH BO SHIPPED EIGHTEEN — six MAGE, six CLERIC, six HUNTER — and named the
# six WARRIOR entries as owed rather than pretending the pools were full.
# BATCH BP CLOSED THAT DEBT: six more, two per Warrior spec, so all twelve
# specs had a draft and `SPEC_DRAFT_POOLS` stood at 24 entries.
# BATCH BQ ADDED THE FIRST TWELVE CLASS-WIDE ONES — six MAGE, six CLERIC.
# BATCH BR ADDS THE OTHER TWELVE — six HUNTER, six WARRIOR — so
# `CLASS_DRAFT_POOLS` IS FULL AT 24 AND THE ONE-IN-FOUR CLASS SEAM DRAWS A REAL
# ENTRY FOR EVERY HERO IN THE GAME.
# TRANCHE 2 IS COMPLETE: BATCH BT the MAGE nine, BATCH BU the CLERIC nine,
# BATCH BV the HUNTER nine and BATCH BW the WARRIOR nine — nine spec cards
# apiece, three per spec — so all twelve specs drafted from at least FIVE and no
# offer fills short for a SPEC reason any more.
# TRANCHE 3 IS PAID IN FULL: BATCH CB took the three MAGE pools to EIGHT,
# BATCH CE the three CLERIC pools, BATCH CH the three HUNTER pools and BATCH CI
# the three WARRIOR pools. ALL FOUR CLASSES ARE COMPLETE AND THE DRAFT CARRIES
# NO DEBT AT ALL.
#
# **BATCH DO MOVED THE TOTAL FOR THE FIRST TIME SINCE CI, AND IT IS NOT A NEW
# TRANCHE.** Twenty-two TALENT NODES granted an ability; the charter forbids
# that outright now, so all twenty-two cards moved here rather than being
# deleted. THAT TOOK `SPEC_DRAFT_POOLS` TO 119 AND THE DRAFT TO 143 OF 143.
# **BATCH DS MOVES IT AGAIN AND THE THREE THAT DO's PASS COULD NOT REACH ARE
# EXACTLY THE THREE IT MOVES**: `SPEC_DRAFT_POOLS` IS 125 AND THE DRAFT IS 149
# OF 149. **NO POOL LOST ANYTHING AND THE FLOOR IS STILL EIGHT** — every pool
# is deeper than eight now except the Warden's nine, and beastmaster,
# sharpshooter and mystic read TEN, because DS gave each of them the two cards
# DO's twenty-two never could (their trees granted nothing to move). **THE PER-SPEC EXPECTATION IS A TABLE NOW,
# NOT A MULTIPLE** (`test_batch_cd.PER_SPEC_DEPTH` is the one authoritative
# copy); every other suite asserts the FLOOR and the TOTAL.
#
# BATCH DG §3 CORRECTED THIS HEADER, AND IT WAS FOUND BY A SWEEP RATHER THAN BY
# A FAILING CHECK. It read "ONE HUNDRED AND ELEVEN" in its first line, called
# tranche 3 "THREE QUARTERS PAID", and named the WARRIOR third as the last debt
# the draft carries — three statements superseded by CI, sitting in the file the
# count is derived FROM. The same sweep cut a BU-era snapshot out of CLAUDE.md's
# standing block. **A SIZE WRITTEN INTO A HEADER IS A SIZE NOBODY RE-DERIVES:
# grep for the NUMBER when a tranche lands, not for the array's name.**
#
# EVERY ABILITY NAMES THE AXIS IT SERVES, in its comment. That rule is here
# because the twelve tree batches spent themselves removing nodes that existed
# to fill a grid, and a hundred and twenty abilities has the same risk in a
# larger form.
# NO ABILITY MAY BE A STRICTLY BETTER VERSION OF ANOTHER IN THE SAME POOL —
# Batch BD found Deadfall had duplicated Snare Trap for fourteen batches.
#
# ONE NUMBER PER ABILITY IS THIS BATCH'S RATHER THAN THE BRIEF'S, AND IT IS
# FLAGGED HERE RATHER THAN BURIED: **Break damage**. §5 specifies cost,
# initiative, cooldown, target and effect for all eighteen and says nothing
# about `pressure`, exactly as Batch AT's brief said nothing about Death Ray's
# — and that omission became a thread that took three batches to close. The
# two that are ordinary attacks carry BD in line with their siblings; the rest
# are not attacks and carry none.
#
# BATCH BW APPLIED THAT RULE TO THE WARRIOR NINE AND REPORTED WHAT IT ASSIGNED,
# because §1 asked for BD to be decided rather than omitted. THREE OF THE NINE
# ARE ATTACKS and carry it; the other six are not and carry none, which is a
# decision on each of them and not an oversight on any:
#   · Shield Slam  40 — named by the brief.
#   · Sever        15 — 40% of Attack for 25 Rage, priced beside Feint (35%/12)
#                       and Precision Strike's Defensive branch (15%/15). Its BD
#                       is what OPENS the window its cooldown clause then
#                       exploits, so the number matters most on the first cast.
#   · Blood Debt   10 — 30% of Attack for 20 Rage, one step under Feint on the
#                       same curve; Gut Rip's 20 is the 30-Rage end of it.
#   · Reckless Abandon, Berserk, Battle Poise, Feigned Guard, Vendetta and
#     Aegis Wall land no blow at all, so BD would have nothing to ride.
static func draft_ability(display_name: String) -> Ability:
	match display_name:
		# ----- BERSERKER (Batch BP): how do you get low, and what do you do
		# with the blood. His damage scales with missing health and four
		# Bloodletting nodes fire off a bleedout event — AND HE CONTROLS
		# NEITHER. Enemy damage decides when he reaches his power band; a
		# 100-point buildup decides when four of his own nodes fire.
		#
		# AXIS: buying the frenzy band on purpose. Every other hero avoids
		# damage; he needs it, and today he waits for someone to give it to him.
		# PERCENT OF CURRENT HEALTH, NOT MAXIMUM — so it can never kill him and
		# its absolute cost shrinks as he drops, which is correct for a spec
		# that wants to live low rather than die low.
		"Blood Offering":
			return Ability.make({"display_name": "Blood Offering", "cost": 0,
				"damage": 0, "pressure": 0, "delay": 1.5, "cooldown": 3,
				"anim": "attack02", "special": "blood_offering",
				"perfect_id": "", "perfect_text": "",
				"description": "Open a vein on purpose: the Warrior\nloses {=Battle.BLOOD_OFFERING_PCT*100}% of CURRENT health and gains\n{=Battle.BLOOD_OFFERING_RAGE} Rage. It can never take the Warrior\nbelow 1."})
		# AXIS: the bleedout stops being the enemy's clock. Slaughterhouse,
		# Exsanguination, Blood Debt and the battle's bleedout tally all wait on
		# a bleedout EVENT. IT FIRES THE REAL BLEEDOUT PATH, not a copy,
		# so every talent that reads a bleedout sees this one — Slaughterhouse
		# included, which leaves the meter at 50 rather than 0.
		"Gut Rip":
			return Ability.make({"display_name": "Gut Rip", "cost": 30,
				"damage": 6, "pressure": 20, "delay": 2.5, "cooldown": 4,
				"anim": "attack03", "special": "gut_rip",
				"perfect_id": "", "perfect_text": "{atk:{=Battle.GUT_RIP_PERFECT_PCT}} per 10 buildup",
				"description": "Tear the wound wide: the target BLEEDS\nOUT at once whatever its buildup, and\ntakes {=@damage}% of Attack for every 10\nBleed buildup consumed."})
		# ----- BERSERKER, TRANCHE 2 (Batch BW): spend the rage, take the risk,
		# and finally get paid back. BP's pair were both single-target and both
		# about him getting LOW, and nothing in the spec paid him back for being
		# there. These three are the dump, the risk dial at maximum, and the
		# sustain hole filled by his own engine.
		#
		# AXIS: the dump. Rage is a resource he ACCUMULATES and spends in
		# 20-to-35 point sips; nothing in the kit ever asked what a full bar is
		# worth all at once. At 100 Rage this is +20% for three turns and it
		# costs him every ability he might have cast in that window — which is
		# the trade, not a drawback bolted on.
		#
		# SYNERGY: BLOOD OFFERING feeds it 40 Rage out of his own health, so the
		# two chain into a dump he can pay for on demand; BLOOD TITHE (45 Rage a
		# bleedout) and BLOODIED MOMENTUM (40 a kill) refill the bar he just
		# emptied, which is what turns a once-a-fight button into a rhythm. And
		# it is a DELIBERATE ANTI-SYNERGY WITH BLOODWAKE, which pays him for
		# HOLDING Rage — a Bloodwake build wants a different card entirely, and
		# that is what makes this a build decision rather than a strict pick.
		"Reckless Abandon":
			return Ability.make({"display_name": "Reckless Abandon", "cost": 0,
				"damage": 0, "pressure": 0, "delay": 1.5, "cooldown": 4,
				"anim": "attack02", "special": "reckless_abandon", "gated": true,
				"perfect_id": "", "perfect_text": "{=Battle.RECKLESS_PERFECT_PER_10}% per {=Battle.RECKLESS_STEP} Rage",
				"description": "Throw everything at it: spend ALL the\nWarrior's Rage, and for {=Battle.RECKLESS_TURNS} turns deal\n+{=Battle.RECKLESS_PCT_PER_10}% damage for every {=Battle.RECKLESS_STEP} points SPENT.\nA full bar is +20%."})
		# AXIS: the risk dial at maximum, and THE DRAWBACK IS THE PAYOFF. Blood
		# Frenzy scales his damage with missing health, so taking 30% more
		# damage drives him into his own power band — the only card in the game
		# whose downside feeds the passive of the hero holding it.
		#
		# TWO DIFFERENT CLOCKS ON ONE CARD and the description says so plainly:
		# the three doubled attacks are CHARGES that wait until spent (Feint's
		# and Waiting Guard's idiom), while the 30% is an ordinary 3-turn
		# status. A player who reads "3" twice and assumes one number is the
		# person this wording exists for.
		#
		# PER BR §1 IT COUNTS HITS, NOT CASTS, so a doubled multi-hit ability is
		# very large: Hack and Slash spends all three charges in one cast and
		# lands six. FLAGGED AS PROBABLY THE STRONGEST CARD IN THE WARRIOR SET
		# AND SHIPPED TO BE WATCHED RATHER THAN PRE-TUNED (§2).
		#
		# SYNERGY: HACK AND SLASH and WILDSTRIKES are three-hit and area blows
		# that spend the whole bank in one cast, and every doubled strike carries
		# his bleed buildup — so it fills meters for GUT RIP and BLOOD DEBT twice
		# as fast. BLOOD FRENZY is the other half of the trade: the 30% more
		# damage taken is the fastest way into his own missing-health band, and
		# DEATHWISH and UNDYING RAGE both pay again once he is there. SCAR TISSUE
		# is what makes the risk survivable.
		"Berserk":
			return Ability.make({"display_name": "Berserk", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 5,
				"anim": "attack03", "special": "berserk",
				"perfect_id": "", "perfect_text": "",
				"description": "Let it take the Warrior: the next {=Battle.BERSERK_STRIKES}\nweapon hits each land twice, and the\nbanked hits wait until spent. For {=Battle.BERSERK_RISK_TURNS}\nturns the Warrior takes {=Battle.BERSERK_RISK_PCT}% more damage."})
		# AXIS: a reason to survive being low. Blood Frenzy pays him for missing
		# health and NOTHING IN HIS KIT PAYS HIM BACK — that is the sustain hole,
		# and this fills it out of his own engine rather than with a heal.
		#
		# THE MARK IS BATTLE-LONG AND SURVIVES THE BLEEDOUT THAT PAYS IT. That
		# is the clause most likely to be built as one-shot by accident, and it
		# is the whole card.
		#
		# SYNERGY: SLAUGHTERHOUSE (Bloodletting row 8) drops a bleedout to 50
		# rather than 0, so the SAME marked enemy bleeds out repeatedly and one
		# mark pays three or four times — that pairing is the card's ceiling and
		# the reason the mark must persist. GUT RIP cashes it on demand,
		# HEMORRHAGE and SAVAGERY fill the meter faster, ARTERIAL SPRAY spreads
		# the buildup that fills it, BLOODCRAZE is the small unmarked version of
		# the same idea (holding both is a real sustain build), and BLOOD
		# OFFERING becomes near-free once a mark is out.
		"Blood Debt":
			return Ability.make({"display_name": "Blood Debt", "cost": 20,
				"damage": 30, "pressure": 10, "delay": 2.0, "cooldown": 4,
				"anim": "attack01",
				"perfect_id": "", "perfect_text": "{mhp:{=Battle.BLOOD_DEBT_PERFECT_HEAL*100}}",
				"description": "Name the debt and collect it: strike\nfor {=@damage}% of Attack and MARK the enemy\nfor the rest of the battle. Every time\nit bleeds out, the Warrior heals {=Battle.BLOOD_DEBT_HEAL*100}% of\nmaximum health — and the mark SURVIVES\nthe bleedout, so it pays again."})
		# ----- SWORDMASTER (Batch BP): what is a stance worth. Stances were a
		# binary toggle with passive numbers on each side and NOTHING in his kit
		# ever behaved differently depending on which one he was in. Both entries
		# read the stance and then SWITCH it.
		#
		# THE GOVERNING PRINCIPLE, AND IT IS WHAT MAKES THE SWITCH A FEATURE
		# RATHER THAN A TAX: EACH BRANCH BUYS WHAT THE STANCE HE IS ARRIVING IN
		# WANTS. Cast from Aggressive he lands in Defensive, so the ability hands
		# him defence; cast from Defensive he lands in Aggressive, so it hands
		# him offence. He is never stranded — he always arrives holding
		# something. A LATER STANCE ABILITY MUST BE AUTHORED THE SAME WAY ROUND;
		# it is the thing that would most easily be got backwards.
		#
		# AXIS: the same blade, two intentions. ARMOR IS BYPASSED OUTRIGHT rather
		# than penetrated by a percentage — a multiplier on a base of zero would
		# have been a clause that silently does nothing, which is the exact dud
		# AP §3's eligibility rule exists to prevent.
		"Precision Strike":
			return Ability.make({"display_name": "Precision Strike", "cost": 20,
				"damage": 0, "pressure": 0, "delay": 2.0, "cooldown": 3,
				"anim": "attack01", "special": "precision_strike",
				"perfect_id": "", "perfect_text": "The stance holds {=Battle.PRECISION_PERFECT_GRANT_TURNS} turns",
				"description": "Read the stance, then change it.\nFROM AGGRESSIVE: strike TWICE for {=Battle.PRECISION_AGGRO_PCT}%\nof Attack each, and gain +{=Battle.PRECISION_PARRY_PCT}% Parry\nfor {=Battle.PRECISION_GRANT_TURNS} turns.\nFROM DEFENSIVE: strike ONCE for {=Battle.PRECISION_DEF_PCT}%\nof Attack with {=Battle.PRECISION_DEF_BD} Break damage, and the\nWarrior's attacks ignore ALL armor for\n{=Battle.PRECISION_GRANT_TURNS} turns.\nEither way the stance then SWITCHES."})
		# AXIS: their swing lands somewhere they did not intend. From the front
		# foot he tricks them into a friend; from the back foot into themselves.
		# CHARGES, NOT TURNS — they wait until spent, so a Feint cast into a lull
		# is not wasted and it cannot be dodged by an enemy simply not attacking.
		"Feint":
			return Ability.make({"display_name": "Feint", "cost": 25,
				"damage": 0, "pressure": 0, "delay": 2.0, "cooldown": 4,
				"anim": "attack02", "special": "feint",
				"perfect_id": "", "perfect_text": "A third charge, or {=Battle.FEINT_PERFECT_PCT}% in Aggressive",
				"description": "Sell an opening.\nFROM AGGRESSIVE: strike for {=Battle.FEINT_STRIKE_PCT}% of\nAttack, and that enemy's next attack\nlands on one of its OWN allies.\nFROM DEFENSIVE: no strike — bank {=Battle.FEINT_GUARDS}\ncharges, each Parrying an attack\noutright and returning its damage to\nthe attacker.\nEither way the stance then SWITCHES."})
		# ----- SWORDMASTER, TRANCHE 2 (Batch BW): THE FIRST STANCE-GATED CARDS.
		#
		# THE STANDING RULE THIS BATCH ESTABLISHES, AND IT GOVERNS EVERY FUTURE
		# SWORDMASTER CARD: **READERS BRANCH AND FLIP. GATED ONES REQUIRE AND
		# STAY.** BP shipped the readers (Precision Strike, Feint) — they branch
		# on the stance and then switch it, and BP's arriving-stance principle
		# decides which branch buys what. A GATED card is a different animal: it
		# is REFUSED OUTRIGHT in the wrong stance (not a weaker branch —
		# unavailable), and casting it does not move him. Getting these two card
		# types backwards is the single easiest mistake to make here.
		#
		# `_ability_usable` IS THE DOOR, matching how Death Ray's Resonance gate
		# and BV's nine are refused — so the greyed button, the bot's pool and
		# the cast itself can never disagree.
		#
		# AXIS: the Break window rewards aggression. His Breaker lane opens a
		# one-turn window and NOTHING let him swing repeatedly inside it.
		# SYNERGY: SHATTERPOINT is what opens the window on demand, and
		# PUNISHMENT (+60% against a Broken target), OFF BALANCE, PRESSURE POINT
		# and GUARD BREAKER all live inside it — every one of them is worth more
		# per swing, and this is the card that buys extra swings. SUNDER GUARD's
		# party-wide Break off a free Guard Change is how the window arrives at
		# all against a boss. Any Pin-shaped effect that extends Broken makes the
		# clear fire more than once, which is the build this card is for.
		"Sever":
			return Ability.make({"display_name": "Sever", "cost": 25,
				"damage": 40, "pressure": 15, "delay": 2.5, "cooldown": 4,
				"anim": "attack03",
				"perfect_id": "sunder", "perfect_text": "Sunders armor by {=Unit.SUNDER_STEP*100}% for {=Unit.SUNDER_TURNS} turns",
				"description": "REQUIRES THE AGGRESSIVE STANCE.\nCut deep for {=@damage}% of Attack. If the\ntarget is BROKEN this ability's\ncooldown is cleared outright."})
		# BATCH DR §3 — THE DEFENSIVE GUARD NOW BUYS SOMETHING, AND THAT IS WHAT
		# ENDS DQ's FINDING 2. Its stance requirement was pure cost with nothing
		# bought by it, so ANSWERING STEEL — cheaper (20 v 25), longer (6 turns
		# v 4), ungated, and paying the SAME `_tick_cooldowns` constant PLUS
		# +20% parry and 15 Rage — held its whole payload as a subset. There was
		# no board state in which this was the better pick, which the standing
		# rule in this file already forbids.
		#
		# WHAT IT BUYS: **ONCE A TURN, A PARRY LETS HIM GUARD CHANGE WITHOUT
		# SPENDING AN ACTION.** Answering Steel cannot have it — it has no
		# stance requirement to reward — so the two are no longer nested. The
		# stacking-partners comment at the parry site stands and is still true;
		# it answered "do these combine" and never answered "which do you take",
		# and a three-card offer only ever asks the second.
		#
		# FOUR THINGS ARE DELIBERATELY BOUNDED, ALL FOUR THE DESIGNER'S RULING:
		# · **THE PIVOT ONLY.** `_swordmaster_switch`, not the Guard Change
		#   ability's payload — its 15 BD, SUNDER GUARD's 40 BD to every enemy,
		#   NO QUARTER and TEMPO are on that card and stay on it. A Defensive
		#   Swordmaster holding Sunder Guard and parrying twice a turn would
		#   otherwise land 80 free Break damage across the field every turn.
		# · **ONCE A TURN**, not once a parry, and it does not bank.
		# · **THE COOLDOWN TICK STAYS** and still pays on EVERY parry.
		# · **IT RESPECTS GUARD CHANGE'S OWN 1-TURN COOLDOWN.** That cooldown is
		#   what the core card's comment says "stops spam", and a free pivot
		#   that ignored it would delete the sentence.
		#
		# AND IT GOES THROUGH `_ability_usable`, THE SAME DOOR — so FORMLESS
		# still refuses it (there is no stance to change), and it refuses it in
		# ONE place rather than growing a second path that could disagree.
		#
		# THE COST IT CARRIES IS NOT FREE: the pivot runs `_swordmaster_switch`,
		# which THROWS AWAY DISCIPLINE'S ACCUMULATION. A Discipline build wants
		# the free change refused, and gets that for nothing by not pressing it.
		# AXIS: defence buys tempo. He is the only parry-STAT hero in the game —
		# 12% base, plus Sword Mastery and High Guard — and every point of it
		# currently just makes hits smaller. THIS IS THE CONNECTION HIS THREE
		# LANES HAVE NEVER HAD: Poise feeding Blade and Breaker.
		#
		# SYNERGY: the whole POISE lane is the enabler, because the card pays PER
		# PARRY — SWORD MASTERY and SWORDSMANSHIP raise the roll, HIGH GUARD
		# hardens it after every success, DEFLECTION lets him parry ranged
		# attacks at all, WAITING GUARD banks guaranteed parries and FEINT's
		# charges are two more. What it buys back is the other two lanes:
		# SEVER, SHATTERPOINT, EXECUTE and GUARD CHANGE all come off cooldown
		# faster. IT GOES THROUGH `_tick_cooldowns` — BQ's one implementation of
		# cooldown reduction — rather than writing a second walk of the same
		# dictionary. **AND SINCE DR §3 IT BUYS THE PIVOT ITSELF**, so FEIGNED
		# GUARD, DISCIPLINE and FORMLESS all argue with it: the first two want
		# the guard where it is, and the third refuses the change outright.
		"Battle Poise":
			return Ability.make({"display_name": "Battle Poise", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "battle_poise",
				"perfect_id": "", "perfect_text": "",
				"description": "REQUIRES THE DEFENSIVE STANCE.\nFor {=Battle.BATTLE_POISE_TURNS} turns every attack the Warrior\nPARRIES takes a turn off all the\nWarrior's other cooldowns — and ONCE A\nTURN a Parry also buys a free\nGUARD CHANGE that costs no action."})
		# AXIS: the only card in the game that lets a build have BOTH HALVES of
		# its own toggle.
		#
		# THE GATE-SATISFYING CLAUSE IS LOAD-BEARING, NOT A CONVENIENCE. Without
		# it this is a minor modifier on two abilities; with it, an Aggressive
		# build can cast Battle Poise and a Defensive build can cast Sever, and
		# THAT is what makes it worth a slot. It must satisfy the gate in
		# `_ability_usable` and not merely change the branch taken at
		# resolution — those are two different sites and only the first makes
		# the card true.
		#
		# IT DOES NOT SWITCH THE STANCE AND MUST NOT BE BUILT TO. A reader that
		# flips plus a window that does not is the whole distinction between the
		# two card types.
		#
		# SYNERGY: it is the card that makes the other four stance cards
		# compose. An AGGRESSIVE build gets BATTLE POISE plus two turns of
		# PRECISION STRIKE's armor bypass and FEINT's counter charges WHILE
		# KEEPING AGGRESSIVE'S DAMAGE BONUS AND KILLING EDGE the whole time —
		# his passive still reads the guard he is actually in, and only his
		# ABILITIES are fooled. Reversed, a DEFENSIVE build gets SEVER, LUNGE's
		# Exposed and Precision Strike's double hit while keeping SEASONED
		# FIGHTER's mitigation, BRACING and UNTOUCHABLE.
		"Feigned Guard":
			return Ability.make({"display_name": "Feigned Guard", "cost": 20,
				"damage": 0, "pressure": 0, "delay": 1.0, "cooldown": 3,
				"anim": "attack02", "special": "feigned_guard",
				"perfect_id": "", "perfect_text": "",
				"description": "Show the enemy the wrong stance. For\n{=Battle.FEIGNED_GUARD_TURNS} turns the Warrior's ABILITIES resolve\nas though cast from the OTHER stance —\nand satisfy that stance's requirement —\nwhile the Warrior keeps the current one.\nIt does NOT switch the Warrior's stance."})
		# ----- WARDEN (Batch BP): what does protection look like when it is not
		# his own. Block is his signature stat and it has only ever protected
		# him; Taunt brings damage to him one enemy at a time.
		#
		# AXIS: his stat protecting someone else. THIS IS NOT REDIRECTION —
		# nothing moves to him. The attack simply stops, which is what Block does
		# and what nothing else in the game does. It reads his LIVE Block chance,
		# so Shieldwall, Heavy Plating's climb and Bulwark Line all feed it.
		"Covering Guard":
			return Ability.make({"display_name": "Covering Guard", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "covering_guard",
				"target": Ability.Target.ALLY,
				"perfect_id": "", "perfect_text": "",
				"description": "Stand over another: for {=Battle.COVERING_GUARD_TURNS} turns the\nWARRIOR'S Block chance is rolled against\nevery attack aimed at one hero, and a\nsuccess negates it entirely. Nothing\nmoves to the Warrior — the blow just\nstops. It reads the Warrior's Block LIVE."})
		# AXIS: being outnumbered becomes the point. A party-wide defensive
		# cooldown that costs him everything, and it is self-balancing — a bigger
		# field means more mitigation as well as more incoming.
		"Eye of the Storm":
			return Ability.make({"display_name": "Eye of the Storm", "cost": 20,
				"damage": 0, "pressure": 0, "delay": 2.0, "cooldown": 4,
				"anim": "attack03", "special": "eye_of_storm",
				"perfect_id": "", "perfect_text": "",
				"description": "Take the whole field: EVERY enemy is\nMocked and must attack the Warrior for\n{=Battle.EYE_STORM_TURNS} turns, and the Warrior takes {=Battle.EYE_STORM_CUT_PCT}% less\ndamage for each one Mocked."})
		# ----- WARDEN, TRANCHE 2 (Batch BW): his bulk as a weapon, a permanent
		# duel, and Block that pays the party. BP's pair were BOTH DEFENSIVE and
		# he has no offense at all; the first of these three is the answer to
		# that, and it is offense made out of the stat he already stacks.
		#
		# TWO OF THE THREE READ HIS MAXIMUM HEALTH AND HEAVY PLATING GROWS IT
		# MID-BATTLE (Tenacity, +15 per Block). THEY MUST READ IT LIVE. A
		# snapshot at cast makes the whole Plate lane silently stop feeding
		# them, which is the class of bug that fails no test and reads as the
		# card merely being weak.
		#
		# AXIS: his bulk as a weapon. The Break contributes to a WARRIOR PARTY'S
		# central axis rather than to his own damage number, which is why 40 BD
		# sits on a card whose damage is a health percentage.
		# SYNERGY: the whole PLATE lane is its damage stat — HEAVY PLATING,
		# TENACITY (+15 maximum health a block) and UNWAVERING FAITH-shaped
		# max-health terms all make the blow bigger, and SHIELDWALL, BULWARK
		# LINE and INTERPOSE buy the blocks Tenacity grows on. The Break half
		# feeds SUNDERING, ELEMENTAL WEAKNESS and BATTERED NOT BROKEN, and hands
		# a Swordmaster's SEVER and PUNISHMENT the Broken target they want.
		"Shield Slam":
			return Ability.make({"display_name": "Shield Slam", "cost": 25,
				"damage": 0, "pressure": 40, "delay": 2.5, "cooldown": 3,
				"anim": "attack01", "special": "shield_slam",
				"perfect_id": "", "perfect_text": "{mhp:{=Battle.SHIELD_SLAM_PERFECT_PCT*100}}",
				"description": "Put the shield through the target:\ndamage equal to {=Battle.SHIELD_SLAM_PCT*100}% of the Warrior's\nMAXIMUM health, plus {=@pressure} Break damage. It\nreads that maximum LIVE."})
		# AXIS: a permanent duel. Eye of the Storm taunts EVERYTHING for two
		# turns; this locks ONE thing forever, which is the opposite trade and
		# the reason both are worth holding.
		#
		# NAMED VENDETTA AND NOT "GRUDGE" (Batch BW §1, reported): `wd_grudge`
		# is already a Warden THREAT-lane talent — the same spec, the same lane
		# — and the Rune of Grudges pays into the same term. Two things called
		# Grudge one row apart is exactly what BR §1's naming sweep exists to
		# catch. The talent keeps the name (its id is save-migrated); the
		# unshipped card moved. THEY COMPOSE: Grudge the talent pays +25%
		# against a target HIS taunt binds, and this is a taunt that never
		# lapses.
		#
		# IT REUSES THE TAUNT SYSTEM rather than writing a parallel one — the
		# `mocked` status at -1 turns, which is exactly the shape The Whole Room
		# already installs — so the lock RELEASES IF THE WARDEN FALLS for free:
		# `_choose_enemy_action` re-resolves the taunter live and ignores a dead
		# one.
		#
		# SYNERGY: GRUDGE THE TALENT pays +25% against a target HIS taunt binds,
		# and this is a taunt that never lapses — the two are written for each
		# other and now sit one row apart in the same lane. SPITE and BRUISING
		# GUARD reflect everything it throws, IMMOVABLE refuses the Break it
		# builds, HEAVY PLATING and SHIELDWALL turn its attacks into the blocks
		# TENACITY and AEGIS WALL feed on, and the 20% makes it a duel he wins.
		# EYE OF THE STORM is the opposite trade rather than a rival: the whole
		# field for two turns, or one enemy forever.
		"Vendetta":
			return Ability.make({"display_name": "Vendetta", "cost": 20,
				"damage": 0, "pressure": 0, "delay": 1.5, "cooldown": 4,
				"anim": "attack02", "special": "vendetta",
				"perfect_id": "", "perfect_text": "",
				"description": "Make it personal: for the REST OF THE\nBATTLE that enemy is Mocked and can\nattack nobody but the Warrior, and the\nWarrior takes {=Battle.VENDETTA_PERFECT_CUT*100}% less damage from it.\nIt ends only when one of the two does,\nthough an enemy's cleanse can lift Mocked."})
		# AXIS: his signature stat feeds the party. BLOCK NEGATES AN ATTACK
		# ENTIRELY AND PAYS HIM NOTHING BEYOND THAT — this is the first thing in
		# the game that makes a block worth something to anyone else.
		#
		# IT READS **BLOCKS**, NOT ATTACKS TAKEN, and that is the clause that
		# could silently be built wrong: a blocked attack is one that was
		# negated, and a hit that got through pays nothing.
		#
		# SYNERGY: SHIELDWALL and BULWARK LINE raise Block chance, INTERPOSE
		# gives guaranteed charges the wall pays off outright, and HEAVY PLATING
		# and TENACITY grow the maximum the heal reads — four things a
		# Plate/Banner build already stacks, all making one card larger. EYE OF
		# THE STORM and VENDETTA both drag attacks onto him, which is what turns
		# a Block chance into a heal RATE; RALLY (+30% healing received) and
		# UNBURDENED multiply what lands on the party.
		"Aegis Wall":
			return Ability.make({"display_name": "Aegis Wall", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 5,
				"anim": "attack03", "special": "aegis_wall",
				"perfect_id": "", "perfect_text": "",
				"description": "The wall answers for the heroes: for {=Battle.AEGIS_WALL_TURNS}\nturns every attack the Warrior BLOCKS\nheals every hero for {=Battle.AEGIS_WALL_PCT*100}% of the\nWarrior's maximum health. A blow that\ngets through pays nothing — only a Block."})
		# ===== BATCH CI — TRANCHE 3, THE WARRIOR NINE. THE DRAFT IS COMPLETE. =====
		#
		# A CONTIGUOUS BLOCK rather than interleaved with BP's and BW's entries
		# above (CB/CE/CH's shape — BW's had to interleave, these do not). The
		# AXIS/SYNERGY acceptance check still anchors PER ABILITY, because a
		# shared header must not be able to satisfy all nine at once.
		#
		# EIGHT OF THE NINE CARRY A `special`; BOIL OVER DELIBERATELY DOES NOT,
		# and that looks like an omission which is why it is recorded (the BV
		# five-of-nine / CB Cold Iron pattern). `_resolve` sends any ability
		# holding a `special` down `_resolve_special`, which means hand-rolling
		# the blow and losing the whole attack pipeline with it — crits, armor,
		# resists, Break, the parry roll AND Blood Frenzy's own multiplier at the
		# strike site. Boil Over is an ordinary strike that pours out the whole
		# Rage bar (HZ §2) and NEEDS that pipeline, so it keys on its name at the
		# ordinary sites, through `Classes.is_rage_dump`.
		#
		# ----- BERSERKER: the ratchet, the band, the payout. His two earlier
		# tranches asked how he gets LOW (BP) and what a full bar buys (BW).
		# These three are the first cards in the game that read the passive's own
		# FLOOR — the half of Blood Frenzy that has never had a lever on it.
		#
		# AXIS: the ratchet rate. Blood Frenzy's floor keeps HALF the peak he
		# reaches, and nothing in the game has ever touched that fraction —
		# Scar Tissue raises it from the tree, and a Berserker who did not buy
		# that node has no way to. This is the drafted answer, and it is a
		# WINDOW rather than a permanent raise, so the play pattern is the point:
		# cast it, THEN dive, and the floor locks in at double its usual value
		# for the rest of the battle.
		#
		# SYNERGY: BLOOD OFFERING is the dive he controls (20% of current health
		# on demand), so the two are a two-card combo that banks a floor on his
		# own schedule rather than waiting for an enemy to grant it; BERSERK's
		# 30%-more-damage-taken is the same dive from the other side and lands
		# him deeper. SCAR TISSUE composes rather than overlaps — the card can
		# only ever RAISE what is kept, so a Berserker holding both loses
		# nothing. UNDYING RAGE and DEATHWISH both pay again for living down
		# there.
		"Unslaked":
			return Ability.make({"display_name": "Unslaked", "cost": 30,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 5,
				"anim": "attack02", "special": "unslaked",
				"perfect_id": "", "perfect_text": "",
				"description": "Nothing settles it. For {=Battle.UNSLAKED_TURNS} turns Blood\nFrenzy's floor keeps the FULL bonus the\nWarrior reaches instead of half of it."})
		# AXIS: surviving the band he is paid for standing in. Blood Frenzy pays
		# him for missing health and every other answer to being low is a HEAL,
		# which lifts him straight back out of his own power band.
		#
		# **MITIGATION, NOT HEALING, AND THAT IS THE WHOLE CARD.** A version that
		# healed him here would fight his passive: it would take back the missing
		# health the passive is paying for, so the card would cancel itself. This
		# one keeps him exactly where he is and simply makes it survivable, and
		# it gets LARGER the deeper he goes — the first defensive card in the
		# game that rewards being nearly dead.
		#
		# SYNERGY: BLOOD FRENZY reads the same missing health this does, so
		# every point that makes this bigger makes his damage bigger too; BERSERK
		# and RECKLESS FURY both invite the damage this refuses, and SCAR TISSUE
		# and UNSLAKED bank the floor he earns on the way down. UNDYING RAGE and
		# ASHES-shaped death refusals are what the last 15% is for, and BLOOD
		# DEBT's bleedout heal is the deliberate opposite number — take that one
		# to leave the band, this one to live in it.
		"Spite":
			return Ability.make({"display_name": "Spite", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack02", "special": "spite",
				"perfect_id": "", "perfect_text": "",
				"description": "Out of pure spite. For {=Battle.SPITE_TURNS} turns take {=Battle.SPITE_PER_5_MISSING}%\nless damage for every 5% of maximum\nhealth MISSING, up to {=Battle.SPITE_PERFECT_CAP}%. It is\nmitigation and never healing."})
		# AXIS: the Rage dump (BATCH HZ §2, ruled at HY). Every other Rage card is
		# a sip; this one pours out the whole bar at once, so the decision it exists
		# to make is WAIT OR DUMP NOW. HZ shaped it so a full bar beat the best ordinary
		# turn and not two; since JN §0.2 it deals a flat figure a point of Rage, a full
		# bar beats two and a floor cast beats an ordinary card (the dump rule, superseded
		# for this card in `CLAUDE.md`).
		# It has no cost of its own and wants a floor to cast (`rage_dump_min`).
		#
		# **IT TURNS LAST RITES OFF AT THE WORST MOMENT, AND THAT IS ALLOWED**: the
		# tier-3 node that pays a wound out of Rage below a quarter's health reads
		# the bar this empties. The card says it spends the whole bar, and it is not
		# refused for it — refusing it would remove the decision.
		#
		# SYNERGY: BLOOD OFFERING fills the bar on demand, and every point poured
		# out feeds Blood Frenzy's second term before the blow lands, so the
		# Berserker's core multiplies the dump as it multiplies every strike.
		# RECKLESS ABANDON is the other whole-bar card — a window rather than a
		# blow — and the two compete for one bar. Anything that Breaks the target
		# first (SHIELD SLAM, a Swordmaster's SUNDER GUARD) lands it into the
		# Broken window (−30% armor; its +25% crit went at feat/shared-mechanics).
		"Boil Over":
			return Ability.make({"display_name": "Boil Over", "cost": 0,
				"damage": int(round(BOIL_OVER_DMG_PER_RAGE * 100.0)), "pressure": 15,
				"delay": 2.5, "cooldown": 5,
				"anim": "attack03", "gated": true,
				"perfect_id": "", "perfect_text": "",
				"description": "Spend the WHOLE Rage bar on one blow,\nfor %s damage per point spent —\n100 Rage is %d at any Attack.\nNeeds at least %d%% of the bar to cast." % [
					String.num(BOIL_OVER_DMG_PER_RAGE), int(round(BOIL_OVER_DMG_PER_RAGE * 100.0)),
					int(round(BOIL_OVER_MIN_BAR * 100.0))]})
		# ----- WARDEN: deny the reset, get paid for it, or turn it outward.
		# Heavy Plating climbs +8% Block per unblocked hit and a BLOCK THROWS THE
		# WHOLE CLIMB AWAY. That sawtooth is his passive's central cruelty and
		# nothing has ever had an answer to it. These three are three answers,
		# and two of them are deliberately incompatible.
		#
		# AXIS: the sawtooth becomes a staircase. The climb exists as bad-luck
		# protection, so throwing it away on success is the passive taxing him
		# for the thing it is meant to buy.
		#
		# **FLAGGED, NOT TUNED (§2): with the bonus free to climb to its +40%
		# ceiling and stay there, this is potentially the strongest card in the
		# batch.** It ships as written and play prices it — the same treatment
		# BW's Berserk and CH's Fault Line got, and for the same reason.
		#
		# SYNERGY: the whole PLATE lane compounds with it — PLATE DISCIPLINE
		# steepens the climb to +12% a hit so the ceiling arrives in two hits and
		# then STAYS, TENACITY banks +15 maximum health per block it keeps
		# buying, and UNKILLABLE mends on every one. SHIELDWALL and BULWARK LINE
		# add their own slice on top of a plating bonus that no longer falls.
		# AEGIS WALL and TURN THE BLADE both pay PER BLOCK, so a card that raises
		# how often he blocks raises everything they pay. **RECOMPENSE IS THE
		# DELIBERATE ANTI-SYNERGY** and both cards say so.
		"Anvil":
			return Ability.make({"display_name": "Anvil", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 5,
				"anim": "attack01", "special": "anvil",
				"perfect_id": "", "perfect_text": "",
				"description": "Do not move. For 4 turns BLOCKING no\nlonger resets the Heavy Plating bonus,\nso the climb keeps everything it earns.\nRECOMPENSE is paid nothing while this\nholds."})
		# AXIS: getting paid for the cruelty instead of preventing it. Anvil
		# refuses the reset; this one is FUNDED BY IT, and the deeper the climb
		# was the larger the payout — so the same term that makes the sawtooth
		# hurt is the term that makes this card good.
		#
		# **ANVIL AND RECOMPENSE ACTIVELY FIGHT EACH OTHER AND THAT IS INTENDED
		# (§2).** A Warden holding both gets nothing from the second while the
		# first is up. They are TWO ANSWERS TO THE SAME CRUELTY, not a stack, and
		# it must not be smoothed over — both descriptions say so outright, and
		# it falls out of the implementation rather than being a special case:
		# Anvil suppresses the reset, and no reset means nothing to pay for.
		#
		# SYNERGY: PLATE DISCIPLINE is worth more here than anywhere else — a
		# +12%-a-hit climb means the resets it feeds on are BIGGER, so the two
		# nodes that make the sawtooth worse make this card better. Everything he
		# spends Rage on is the payoff, and his own pool is 100: SHIELD SLAM,
		# VENDETTA, EYE OF THE STORM and AEGIS WALL all come back sooner off a
		# bar a single deep reset can refill by a third.
		"Recompense":
			return Ability.make({"display_name": "Recompense", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack02",
				"special": "recompense",
				"perfect_id": "", "perfect_text": "",
				"description": "Be paid for the loss. For {=Battle.RECOMPENSE_TURNS} turns,\nwhenever Blocking resets the Warrior's\nHeavy Plating bonus, the Warrior gains\nRage equal to the percentage points\nlost — a reset from +32% pays 32 Rage.\nANVIL prevents those resets, so the two\ndo not stack."})
		# AXIS: the block pointed outward. A Block NEGATES an attack entirely and
		# pays him nothing beyond that; Aegis Wall made it worth something to the
		# party, and this makes it worth something to the enemy that threw it.
		#
		# THIS MAKES **THREE SPECS ACROSS THREE CLASSES** GENERATING BREAK THAT
		# THE OCCULTIST'S BREAKING DARKNESS AMPLIFIES — the Warden here, the
		# Sharpshooter's FAULT LINE and the Occultist himself. That web is
		# deliberate (§2) and it is the reason this card is Break rather than
		# damage: a Warrior party's central axis is the Break meter, and he is
		# the hero standing where the blows land.
		#
		# SYNERGY: BREAKING DARKNESS (Occultist) lands every point of it 25%
		# harder, and SUNDERING, ELEMENTAL WEAKNESS and BROKEN WILL all multiply
		# it from his own tree. BRUISING GUARD pays flat Break on the same
		# trigger and the two ADD. ANVIL, SHIELDWALL, BULWARK LINE and INTERPOSE
		# all buy more blocks, which is the only thing that makes this scale.
		# What it hands over is a BROKEN target: a Swordmaster's SEVER clears its
		# own cooldown against one and PUNISHMENT pays +60% into it.
		"Turn the Blade":
			return Ability.make({"display_name": "Turn the Blade", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack03", "special": "turn_the_blade",
				"perfect_id": "", "perfect_text": "",
				"description": "Send it back. For {=Battle.TURN_THE_BLADE_TURNS} turns every attack\nthe Warrior BLOCKS deals Break damage to\nthe attacker equal to half the damage\nthe Block refused. A blow that gets\nTHROUGH pays nothing — only a Block."})
		# ----- SWORDMASTER: dwell, parry, and neither stance. BP gave him
		# readers that branch and flip, BW gated cards that require and stay.
		# These three are the first that argue with the switch itself.
		#
		# AXIS: paying him for REFUSING to switch. His whole spec is built on
		# the pivot — the passive is two stances, his enabler is the swap, and
		# five drafted cards read or require a guard — and nothing has ever
		# rewarded standing still.
		#
		# **IT FIGHTS HIS OWN READERS AND HIS OWN GATED CARDS, WHICH IS THE
		# TENSION WORTH HAVING (§3).** Precision Strike and Feint both flip him,
		# so casting either throws the accumulation away; Sever and Battle Poise
		# each demand a specific guard, so holding one means giving up the other.
		# That is a real decision rather than a drawback.
		#
		# SYNERGY: SEASONED FIGHTER is the thing it deepens, so it is worth
		# exactly as much as the stance he is standing in — and it composes
		# ADDITIVELY with the two nodes that already deepen that passive
		# (Aggressive Stance and Defensive Stance), because it writes into their
		# read sites rather than a third. FEIGNED GUARD is the card that resolves
		# the whole tension: it satisfies the OTHER stance's requirement WITHOUT
		# switching him, so a Discipline build can still cast Sever or Battle
		# Poise without losing a turn of accumulation. KILLING EDGE, BRACING and
		# UNTOUCHABLE all pay a build that has committed to one guard anyway.
		"Discipline":
			return Ability.make({"display_name": "Discipline", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 5,
				"anim": "attack01", "special": "discipline",
				"perfect_id": "", "perfect_text": "",
				"description": "Do not be moved. For {=Battle.DISCIPLINE_TURNS} turns, each\nconsecutive turn held in the SAME\nstance adds {=Battle.DISCIPLINE_PERFECT_STEP} points to that stance's\nupside, up to {=Battle.DISCIPLINE_CAP}. A GUARD CHANGE\nresets the accumulation to nothing —\nand so does any card that switches the\nWarrior, or a second cast."})
		# AXIS: the parry stat finally buying something. He is the only
		# parry-STAT character in the game — 12% base, plus Sword Mastery,
		# Swordsmanship and High Guard — and THIS IS THE FIRST CARD THAT READS
		# IT (Battle Poise pays per parry too, and this is the card that makes
		# the roll itself worth raising).
		#
		# **THE RIPOSTE TALENT ALREADY GRANTS A COUNTER-ATTACK ON PARRY AND THIS
		# MUST NOT DUPLICATE IT (§3).** Answering Steel pays TEMPO — Rage and
		# cooldowns — and never damage, so a hero holding both gets the counter
		# AND the tempo off one parry and the two stack cleanly.
		#
		# SYNERGY: the whole POISE lane raises the roll this doubles down on —
		# SWORD MASTERY and SWORDSMANSHIP raise the chance, HIGH GUARD hardens
		# it after every success, DEFLECTION lets him parry ranged attacks at
		# all, WAITING GUARD banks guaranteed parries and FEINT's charges are two
		# more, and RIPOSTE answers each one with a free Overpower. BATTLE POISE
		# is the deliberate stacking partner rather than a rival: both pay per
		# parry, so a single turned blade takes TWO turns off every cooldown he
		# holds. What the Rage buys back is FORMLESS, the most expensive card in
		# his pool at 35.
		"Answering Steel":
			return Ability.make({"display_name": "Answering Steel", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack02", "special": "answering_steel",
				"perfect_id": "", "perfect_text": "",
				"description": "Let the blade answer. For {=Battle.ANSWERING_TURNS} turns the\nWarrior's Parry chance is +{=Battle.ANSWERING_PERFECT_PARRY}%, and every\nattack the Warrior PARRIES grants {=Battle.ANSWERING_RAGE}\nRage and takes a turn off all the\nWarrior's other cooldowns."})
		# AXIS: being neither, and both. The stance is the spec's one binary and
		# every card in his pool sits on one side of it; this is the card that
		# refuses the question for three turns.
		#
		# TWO IMPLEMENTATION CALLS, BOTH DELIBERATE AND BOTH WRITTEN DOWN (§3):
		# · **HE COUNTS AS BOTH STANCES FOR STANCE-GATED ABILITIES**, so every
		#   gated card in his kit is usable during the window. THAT is what makes
		#   this a build-enabler rather than a stat buff, and it is decided at
		#   `_ability_usable` — the same door BW's gated cards are refused at —
		#   so the greyed button, the bot's pool and the cast cannot disagree.
		# · **GUARD CHANGE IS REFUSED WHILE IT HOLDS**, at that same door: there
		#   is no stance to change.
		#
		# SYNERGY: SEVER and BATTLE POISE are the two cards it exists for — an
		# Aggressive build gets the Defensive window and a Defensive build gets
		# the Aggressive one, without giving up the guard his passive reads.
		# FEIGNED GUARD is the cheaper, narrower version of the same idea (it
		# satisfies the OTHER gate; this satisfies BOTH) and they compose. It is
		# also the one window in which a DISCIPLINE build can cast its gated
		# cards without switching. The recoil is what SEASONED FIGHTER's own two
		# downsides look like paid at once, so a build that can spend the two
		# turns behind a WARDEN's taunt pays very little for it.
		"Formless":
			return Ability.make({"display_name": "Formless", "cost": 35,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 6,
				"anim": "attack03", "special": "formless",
				"perfect_id": "", "perfect_text": "",
				"description": "Hold no stance at all. For {=Battle.FORMLESS_TURNS} turns the\nWarrior deals +30% damage AND takes 15%\nless — both stances' upsides and neither\ndownside — and counts as BOTH stances\nfor anything that requires one. The\nWarrior cannot Guard Change. When it\nends the Warrior suffers BOTH downsides\nfor {=Battle.FORMLESS_RECOIL_TURNS} turns."})
		# ----- SWORDMASTER, BATCH DR §4: THE FOUR AXES HIS POOL NEVER HAD.
		#
		# DQ MEASURED THIS POOL AS THE MOST CONCENTRATED IN THE GAME: ten cards
		# making FOUR decisions — strike one enemy (four cards), change or hold
		# a stance (three), buy tempo off a parry (two), execute (one) — so a
		# player who had drafted four cards had seen everything it decides. His
		# healing, his area damage, his control and his party buff were all in
		# the WARRIOR CLASS pool, which is one card in four.
		#
		# THE FRAMEWORK THIS IS AUTHORED AGAINST, recorded in `CLAUDE.md`: an
		# ENGINE is the spec's own currency and is exclusive by construction —
		# here it is the STANCE, and it still gates everything below. An AXIS is
		# an effect type and is SHARED, deliberately. **Adding axes to a spec
		# does not dilute its identity**; a pool covering few axes holds one
		# build however strong its engine is. So all three cards read the
		# stance: Lunge and Wheeling Cut BRANCH on it, Counter Time REQUIRES it,
		# and BW's rule decides which is which — **READERS BRANCH AND FLIP;
		# GATED ONES REQUIRE AND STAY.**
		#
		# ----- AXIS: the blade goes round, and the guard decides what he comes
		# up holding. His pool had NO area damage at all — his only field-wide
		# option for a whole run was CLEAVE out of the Warrior class pool.
		#
		# **THE ARRIVING-STANCE PRINCIPLE DECIDES BOTH BRANCHES AND IT IS THE
		# THING THAT WOULD MOST EASILY BE GOT BACKWARDS** (BP's rule, on the
		# card that established it): cast from AGGRESSIVE he lands in DEFENSIVE,
		# so the branch hands him DEFENCE; cast from DEFENSIVE he lands in
		# AGGRESSIVE, so it hands him OFFENCE. He is never stranded — he always
		# arrives holding something.
		#
		# THE SWEEP ITSELF IS THE PIPELINE'S, not the handler's: `aoe` with real
		# `damage` and `pressure`, exactly as Cinderfall and Blizzard are, so
		# the crit, the armour read, the variance roll, OVERWHELM, OFF BALANCE
		# and WHETSTONE all come free and the handler only grants and flips.
		#
		# SYNERGY: DISCIPLINE argues with it, which is the tension worth having
		# — this is a reader, so casting it throws the accumulation away.
		# FEIGNED GUARD changes which branch fires without moving his real
		# guard; FORMLESS does not, because `_eff_stance` returns one guard and
		# a Formless Swordmaster is standing in neither. OVERPRESSURE cashes the
		# Break this spreads onto meters that are already full.
		"Wheeling Cut":
			return Ability.make({"display_name": "Wheeling Cut", "cost": 30,
				"damage": 20, "pressure": 12, "delay": 2.5, "cooldown": 4,
				"aoe": true, "anim": "attack03", "special": "wheeling_cut",
				# IT RUNS A BAR (real damage), SO IT MUST STATE A PERFECT —
				# `test_batch_bo` §5's biconditional, which DO left two debts
				# against and this card does not add a third. **THE PERFECT IS
				# BOTH GIFTS AT ONCE**, which is the one bonus that could only
				# belong to this card: the wheel came round so cleanly that
				# neither guard had to be given up. Implemented on the
				# `is_perfect` branch in the handler, on Precision Strike's
				# precedent (`perfect_id` empty, the clause in the code).
				"perfect_id": "", "perfect_text": "Both stances' gifts at once",
				"description": "Bring the blade all the way round:\nEVERY enemy takes {=@damage}% of Attack and\n{=@pressure} Break damage.\nFROM AGGRESSIVE: the Warrior comes up\ncovered — takes {=Battle.WHEELING_GUARD_PCT}% less damage for\n{=Battle.WHEELING_GRANT_TURNS} turns.\nFROM DEFENSIVE: the Warrior comes up on\nthe front foot — deals +{=Battle.WHEELING_EDGE_PCT}% damage for\n{=Battle.WHEELING_GRANT_TURNS} turns.\nEither way the stance then SWITCHES."})
		# ----- AXIS: taking the turn instead of the blow. **HIS POOL COULD NOT
		# TAKE AN ENEMY'S TURN AWAY AT ALL** — ten cards and not one of them was
		# control. POMMEL STRIKE is his only Stun and it is PROTECTED CORE, so
		# the whole of his control for a run was one core ability's one-turn
		# rider.
		#
		# GATED, NOT A READER: it is REFUSED OUTRIGHT in the wrong guard and
		# casting it moves nothing, which is BW's other half. `_ability_usable`
		# IS THE DOOR — the same one SEVER and BATTLE POISE are refused at — so
		# the greyed button, the bot's pool and the cast can never disagree, a
		# FEIGNED GUARD genuinely lets an Aggressive Swordmaster cast it, and a
		# FORMLESS one satisfies it outright.
		#
		# **IT MUST NOT BE A SECOND POMMEL STRIKE (§3), AND IT IS NOT.** Pommel
		# Strike is cheaper (20 v 25), ungated, deals 25% of Attack, lands 30
		# Break, builds 10 Rage, carries a keen 25% crit and Stuns for ONE turn.
		# This deals NOTHING — no damage, no Break, no Rage — and buys a SECOND
		# turn of it for a stance and a whole action. Neither dominates: the
		# core card is the better attack and this is the better answer, and the
		# only board on which this is the pick is one where a turn is worth more
		# than a blow.
		# **BATCH HW §3 — IT BUYS ONE TURN, AND THE CARD SAYS SO (ruled: the card goes
		# to the code).** The turn loop strips a stun whole at the first turn it costs,
		# so the two it lays cost one, as Pommel Strike's one does. Making a stun's
		# LENGTH real touches every stun in the game — a system change, not a card
		# repair — so `COUNTER_TIME_TURNS` is unmoved and the words moved instead.
		#
		# THE BOSS RULE IS INHERITED AND NOT RE-WRITTEN. `stunned` is one of the
		# five ids `_apply_status`'s carve-out refuses on an unbroken boss, and
		# this card passes no `force` — CR §1's standing rule is that hard
		# control lands on a boss only once it is Broken, and POMMEL STRIKE's
		# perfect is the one exception left in the game. The card says so, in
		# the corpus's standing phrasing.
		#
		# IT RUNS NO BAR AND SO ADVERTISES NO PERFECT (CV §3): no damage, no
		# heal, no Break damage and `counter_time` is in neither DAMAGE_SPECIALS
		# nor HEAL_SPECIALS, so `runs_skill_check()` is false and a promise here
		# would be unreachable.
		#
		# SYNERGY: the POISE lane is what makes the Defensive guard worth
		# standing in — WAITING GUARD, HIGH GUARD, RIPOSTE and OPPORTUNIST all
		# pay while he is there — and BATTLE POISE's free Guard Change (DR §3)
		# is now how an Aggressive build reaches this without spending a turn.
		# The stolen turn is the BREAKER lane's setup: it is a turn the enemy
		# does not spend closing the window LUNGE just opened.
		"Counter Time":
			return Ability.make({"display_name": "Counter Time", "cost": 25,
				"damage": 0, "pressure": 0, "delay": 2.0, "cooldown": 5,
				"anim": "attack02", "special": "counter_time",
				"perfect_id": "", "perfect_text": "",
				"description": "REQUIRES THE DEFENSIVE STANCE.\nRead the attack and answer it before it\nlands: one enemy loses its next turn.\nA BOSS RESISTS UNTIL BROKEN."})
		# ----- PYROMANCER: different answers to how do you commit -----
		# AXIS: spending wide instead of deep. Detonation empties one bank;
		# this skims every bank, and Overburn refunds every turn it takes. Since
		# IE §3b what is not alight catches (`battle.CINDERFALL_LIGHT_TURNS`).
		"Cinderfall":
			return Ability.make({"display_name": "Cinderfall", "dmg_type": "fire",
				"cost": 30, "damage": 20, "pressure": 8, "delay": 3.0,
				"cooldown": 3, "aoe": true, "anim": "attack03",
				"special": "cinderfall",
				"perfect_id": "", "perfect_text": "Takes {=Battle.CINDERFALL_PERFECT_TAKE} turns of Burn from each",
				"description": "Rake the whole field for {=@damage}% of Attack,\nthen tear {=Battle.CINDERFALL_TAKE} turns of Burn from EACH\nBurning enemy, and that enemy's hit is\ndoubled; an enemy not alight is set\nBurning for {=Battle.CINDERFALL_LIGHT_TURNS} turns. Overburn refunds\nevery turn taken."})
		# AXIS: PAID BEFORE IT BURNS (BATCH BS §4, re-authored). Its old axis was
		# "commitment without the bill" — an exemption from Overburn's Mana
		# drain — and BS deleted the drain, so the card's whole second sentence
		# had nothing left to say. Every other Burn payout in the kit EMPTIES
		# the bank (Detonation eats a stack, Wildfire and Cinderfall skim the
		# field); this is the deepest single-target Burn he can lay AND the only
		# card Overburn pays for without consuming anything.
		"Ember Debt":
			return Ability.make({"display_name": "Ember Debt", "dmg_type": "fire",
				"cost": 20, "damage": 0, "pressure": 0, "delay": 2.0,
				"cooldown": 4, "anim": "attack02", "special": "ember_debt",
				"perfect_id": "", "perfect_text": "",
				"description": "Set a debt alight: {=Battle.EMBER_DEBT_TURNS} turns of Burn on\none enemy — and Overburn pays the Mage\nfor every one of those turns NOW, as\nthough already consumed. The fire\nstill burns its full term."})
		# ----- CRYOMANCER: what do you do with the time you bought -----
		# AXIS: cashing in without releasing. Shatter and Ice Lance both end the
		# hold to be paid; this collects interest and leaves the prison standing.
		"Winter's Toll":
			return Ability.make({"display_name": "Winter's Toll", "dmg_type": "frost",
				"cost": 25, "damage": 8, "pressure": 0, "delay": 2.5,
				"cooldown": 4, "anim": "attack02", "special": "winters_toll",
				"perfect_id": "", "perfect_text": "{atk:{=Battle.WINTERS_TOLL_PERFECT_PCT}} per turn held",
				"description": "Collect the interest: each HELD enemy\ntakes {=@damage}% of Attack for every turn it\nhas spent held — AND THE HOLD\nCONTINUES. Unusable while no enemy is\nheld."})
		# AXIS: the hold as a template. One deep prison becomes the next one.
		"Rimebinding":
			return Ability.make({"display_name": "Rimebinding", "dmg_type": "frost",
				"cost": 20, "damage": 0, "pressure": 0, "delay": 2.0,
				"cooldown": 3, "anim": "attack02", "special": "rimebinding",
				"perfect_id": "", "perfect_text": "",
				"description": "Copy the hold: apply Chilled to one\nenemy equal to the stacks standing on\nthe enemy already held, plus one. Four\nstacks Freeze it too — and a Freeze\npast the limit frees the oldest hold."})
		# ----- ARCANIST: what carries you through the early game -----
		# AXIS: the ramp defends itself. Worthless at 2 stacks, enormous at 12 —
		# so it does not rescue his early game, it makes surviving TO the late
		# game the reward for ramping. Deliberately the opposite of Stabilize.
		"Null Field":
			return Ability.make({"display_name": "Null Field", "dmg_type": "arcane",
				"cost": 25, "damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP,
				"cooldown": 4, "anim": "attack03", "special": "null_field",
				"perfect_id": "", "perfect_text": "",
				"description": "Fold the storm inward: for {=Battle.NULL_FIELD_TURNS} turns the\nMage takes {=Battle.NULL_FIELD_PCT_PER_STACK*100}% less damage PER\nRESONANCE STACK — read live, so it\ndeepens as the Mage keeps casting. Just\n10% at 2 stacks; half at 10."})
		# AXIS: buying the ramp with tempo. His fastest early climb and a card
		# he would rather not cast late — the correct shape for escalation.
		"Kindled Mind":
			return Ability.make({"display_name": "Kindled Mind", "dmg_type": "arcane",
				"cost": 15, "damage": 15, "pressure": 6, "delay": 1.5,
				"cooldown": 2, "anim": "attack01",
				"perfect_id": "", "perfect_text": "Builds 4 Resonance",
				"description": "A small deliberate spark: {=@damage}% of\nAttack, and an Arcanist banks 3\nResonance instead of 1."})
		# ----- HOLY: what does reversal cost you -----
		# AXIS: undoing recent history rather than topping up. Enormous on
		# someone just spiked, worthless on someone healthy.
		"Second Wind":
			return Ability.make({"display_name": "Second Wind", "cost": 30,
				"special": "second_wind_holy", "target": Ability.Target.ALLY,
				"delay": 2.5, "cooldown": 4, "anim": "attack02",
				"perfect_id": "", "perfect_text": "Up to {mhp:{=Battle.SECOND_WIND_PERFECT_CAP_PCT*100}|ally}",
				"description": "Take back the last two turns on the\nturn order: heal an ally for ALL the\ndamage that ally has taken in those\nturns (a companion: all battle), up to {=Battle.SECOND_WIND_CAP_PCT*100}%\nof the ally's maximum health. Nothing on\nsomeone who has not been hit."})
		# AXIS: reversal bought in advance rather than reacted to. Resurrection
		# undoes a death and costs Mercy; this prevents one and costs her health.
		"Rite of Return":
			return Ability.make({"display_name": "Rite of Return", "cost": 35,
				"special": "rite_of_return", "target": Ability.Target.ALLY,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 5, "anim": "attack03",
				"perfect_id": "", "perfect_text": "",
				"description": "Promise one hero the road back: for {=Battle.RITE_OF_RETURN_TURNS}\nturns, the next blow or tick that would\nfell that hero restores the hero to {=Battle.RITE_OF_RETURN_RESTORE_PCT*100}%\nhealth instead — and the Holy Cleric\nloses {=Battle.RITE_OF_RETURN_TOLL_PCT*100}% of the Holy Cleric's maximum\nhealth when it pays."})
		# ----- DEVOUT: what else can he lend -----
		# AXIS: mitigation by relocation. Divine Shield absorbs a capped amount;
		# this has no cap, and every hit he eats builds that ally's Faith.
		"Vow of Suffering":
			return Ability.make({"display_name": "Vow of Suffering", "cost": 20,
				"special": "vow_suffering", "target": Ability.Target.ALLY,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 3, "anim": "attack02",
				"perfect_id": "", "perfect_text": "",
				"description": "Take one hero's wounds as the Devout's\nown: for {=Battle.VOW_OF_SUFFERING_TURNS} turns HALF the damage that\nhero takes is redirected to the Devout —\nand every share the Devout eats kindles\nthat hero {=Battle.VOW_OF_SUFFERING_FAITH} Faith."})
		# AXIS: unspent protection becomes offence. His shields expire unspent
		# constantly; this makes over-shielding a resource.
		"Aegis Reversal":
			return Ability.make({"display_name": "Aegis Reversal", "cost": 30,
				"special": "aegis_reversal", "target": Ability.Target.ALLY,
				"delay": 2.5, "cooldown": 4, "anim": "attack03",
				"perfect_id": "", "perfect_text": "",
				"description": "Spend the shield that was never spent:\nconsumes a hero's Divine Shield, and\nthat hero's next attack deals bonus damage\nworth half again what the shield had left."})
		# ----- OCCULTIST: what else can be corrupted -----
		# AXIS: corrupting recovery. DELIBERATELY SITUATIONAL — near-dead
		# against a warband with no healer, decisive against one with. A pool
		# needs a few cards that are excellent when the board calls for them,
		# or every pick is a safe generic.
		"Blight the Well":
			return Ability.make({"display_name": "Blight the Well",
				"dmg_type": "shadow", "cost": 25, "damage": 0, "pressure": 0,
				"delay": 2.5, "cooldown": 4, "anim": "attack03",
				"special": "blight_well",
				"perfect_id": "", "perfect_text": "",
				"description": "Poison the source: for {=Battle.BLIGHT_THE_WELL_TURNS} turns, any\nhealing that enemy receives DAMAGES\nit for the same amount instead."})
		# AXIS: corruption that compounds onto a chosen target. Spread pressure
		# becomes focused pressure without giving up the spread.
		"Covenant of Ash":
			return Ability.make({"display_name": "Covenant of Ash",
				"dmg_type": "shadow", "cost": 20, "damage": 0, "pressure": 0,
				"delay": 2.0, "cooldown": 4, "anim": "attack02",
				"special": "covenant_ash",
				"perfect_id": "", "perfect_text": "",
				"description": "Bind one enemy to the ash: for the rest\nof the battle, EVERY stack of Ruin\napplied to ANY enemy also lands here.\nTwo Ruin land there as it is bound.\nOne covenant at a time."})
		# ----- BEASTMASTER: what does the partnership give you -----
		# AXIS: the two bodies acting deliberately, where the rest of his kit
		# has the beast on its own clock.
		"Twin Hunt":
			return Ability.make({"display_name": "Twin Hunt", "cost": 25,
				"damage": 40, "pressure": 12, "delay": 2.5, "cooldown": 3,
				"anim": "attack02", "special": "twin_hunt",
				"perfect_id": "", "perfect_text": "Companion strikes at {atk:{=Battle.TWIN_HUNT_COMPANION_PERFECT_PCT*100}}",
				"description": "Strike as one: the Beastmaster and the\ncompanion each hit for {=@damage}% of Attack. If\nthe COMPANION'S blow is the killing one,\nthe Beastmaster's next ability costs\nnothing."})
		# AXIS: rotation without the tax. BJ measured swaps at 0.05 per trash
		# battle — the central verb of an entire lane barely happens.
		"Call the Wilds":
			return Ability.make({"display_name": "Call the Wilds", "cost": 20,
				"special": "call_wilds", "delay": 2.0, "cooldown": 5,
				"anim": "attack01",
				"perfect_id": "", "perfect_text": "The arriving companion strikes twice",
				"description": "Whistle the pack round: call in the\nabsent companion with the most Loyalty,\nkeeping its Loyalty AND paying no Swap\ncooldown — and it strikes the moment\nit arrives."})
		# ----- SHARPSHOOTER: what breaks the patience, and what pays for it -----
		# AXIS: hitting the field without breaking the bond.
		"Called Volley":
			return Ability.make({"display_name": "Called Volley", "cost": 30,
				"damage": 20, "pressure": 8, "delay": 3.0, "cooldown": 4,
				"aoe": true, "anim": "attack03",
				"perfect_id": "", "perfect_text": "Deals {atk:{=@damage*Ability.GRADE_DMG_MULT.perfect}}",
				"description": "Loose on the whole line for {=@damage}% of\nAttack — and the Hunter's Focus and\nmark survive it untouched."})
		# AXIS: patience that accelerates. It deliberately does NOT protect
		# Focus on the marked enemy's death — Overkill already does that, and an
		# ability duplicating a row-7 talent is the Deadfall fault.
		"Quarry's Mark":
			return Ability.make({"display_name": "Quarry's Mark", "cost": 15,
				"damage": 0, "pressure": 0, "delay": 1.5, "cooldown": 3,
				"anim": "attack01", "special": "quarrys_mark",
				"perfect_id": "", "perfect_text": "",
				"description": "Name the quarry for the rest of the\nbattle: Focus gained from attacking it\nis DOUBLED, and the mark pays 20 Focus\nat once. One mark at a time.\nSwitching away still clears the Focus."})
		# ----- SURVIVALIST: what else can be worn down -----
		# AXIS: an affliction his kit does not otherwise have. Blind is an
		# EXISTING status at +50% miss — used, not re-authored. Priced against
		# that: AoE attacks never miss, so it blanks single-target attacks only.
		"Choking Smoke":
			return Ability.make({"display_name": "Choking Smoke",
				"dmg_type": "nature", "cost": 25, "damage": 0, "pressure": 0,
				"delay": 2.5, "cooldown": 4, "aoe": true, "anim": "attack03",
				"special": "choking_smoke",
				"perfect_id": "", "perfect_text": "",
				"description": "Foul the air: EVERY enemy is Blinded\nfor {=Battle.CHOKING_SMOKE_TURNS} turns — {=Battle.BLIND_MISS_PCT*100}% more likely to miss.\nArea attacks never miss, so it blanks\nsingle-target blows only.\nThe smoke also sets EVERY enemy\nBurning for 2 turns."})
		# AXIS: the traps stop waiting.
		"Snare Line":
			return Ability.make({"display_name": "Snare Line",
				"dmg_type": "nature", "cost": 25, "damage": 0, "pressure": 0,
				"delay": 2.5, "cooldown": 4, "anim": "attack03",
				"special": "snare_line",
				"perfect_id": "", "perfect_text": "",
				"description": "Run a line across the whole field: for\ntwo turns EVERY enemy that acts springs\na Deadfall where it stands —\nteeth, Stun and all. It fills no trap\nslot and spends no placed trap."})
		# ================= BATCH BQ: THE CLASS-WIDE TWELVE =================
		#
		# SIX MAGE AND SIX CLERIC, filling half the seam BO opened: one card in
		# four is class-wide, and until BQ that seam rolled into an empty pool
		# for every hero in the game. THE HUNTER AND WARRIOR TWELVE FOLLOW
		# BELOW (Batch BR) and the seam is closed — see `CLASS_DRAFT_POOLS`.
		#
		# THEY WERE WRITTEN WEAKER THAN SPEC ABILITIES AND UNCONDITIONAL (a rule
		# RETIRED at HD §1 — they are still authored so), and the "weaker" half
		# was VERIFIED against the live spec kits rather than assumed — every
		# comparison is in the changelog with its arithmetic.
		# ONE OF THE TWELVE FAILS IT IN THE OTHER DIRECTION AND IS REPORTED
		# RATHER THAN RE-TUNED: see Chastise below.
		#
		# BREAK DAMAGE WAS ASSIGNED DELIBERATELY RATHER THAN BY OMISSION (the
		# correction BO made to its own predecessor, applied up front). The
		# brief names only Chastise's 20. TWO of the twelve are attacks and
		# carry BD; the other ten are not attacks, and Break from an ability
		# that never strikes is Break from nowhere.
		#
		# ----- MAGE: the tools every spine wants and no spine provides,
		# BECAUSE A SPINE THAT PROVIDED THEM WOULD STOP BEING A SPINE. The
		# Pyromancer has no defence at all by design (AR removed every option
		# deliberately), the Arcanist's went to the vault with Stabilize (AT),
		# and the Cryomancer's is a hold that a boss shrugs.
		#
		# AXIS: the floor beneath all three. ABSORPTION — it eats a share of
		# everything, area attacks included.
		#
		# BATCH GN — RENAMED FROM MAGIC BARRIER, AND IN THE MAGE'S CLASS KIT NOW
		# rather than his draft; the definition stays here, its one home. The
		# NAME moved and nothing else did: the `magic_barrier` special, the
		# `barrier` status it lays and every number are unchanged (CK's Ironclad
		# precedent — the id is internal).
		"Nexus Ward":
			return Ability.make({"display_name": "Nexus Ward",
				"dmg_type": "arcane", "cost": 25, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 4, "anim": "attack03",
				"special": "magic_barrier",
				"perfect_id": "", "perfect_text": "",
				"description": "Raise a ward of raw magic: absorbs\ndamage equal to {=Battle.NEXUS_WARD_PCT*100}% of the Mage's\nmaximum health for {=Battle.NEXUS_WARD_TURNS} turns. It eats every\nblow, area attacks included, but no\ntick, recoil or reflected damage."})
		# AXIS: evasion rather than absorption, and THE TWO MUST NOT BE A
		# STRICT UPGRADE OF EACH OTHER IN EITHER DIRECTION — §2's rule applied
		# inside one pool. Better than the Barrier against three big single
		# hits, worse against a swarm or an area attack: those roll no miss at
		# all, so they spend no image and the ward does nothing about them.
		"Mirror Image":
			return Ability.make({"display_name": "Mirror Image",
				"dmg_type": "arcane", "cost": 20, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 4, "anim": "attack03",
				"special": "mirror_image",
				"perfect_id": "", "perfect_text": "",
				"description": "Step behind four copies of the Mage:\nthe next FOUR hits of single-target\nattacks against the Mage MISS outright.\nArea attacks never miss, so never\nspend one. The images wait until spent."})
		# AXIS: the reliable filler. Multi-hit, so it plays with anything
		# reading HITS rather than casts, and cheap enough to cast while saving
		# for something bigger. DELIBERATELY THE LESSER of the Mage's multi-hit
		# fillers in damage, under Razor Ice and Arcane Barrage. Its Break
		# damage a bolt was raised at KA (JZ's ruling 1, the designer's): under
		# Razor Ice's, above Arcane Barrage's.
		"Magic Missiles":
			return Ability.make({"display_name": "Magic Missiles",
				"dmg_type": "arcane", "cost": 15, "damage": 12, "pressure": 5,
				"delay": 2.0, "cooldown": 2, "anim": "attack01",
				"multi_hits": 3,
				"perfect_id": "", "perfect_text": "A fourth bolt",
				"description": "Three bolts of raw force into one\nenemy, {=@damage}% of Attack each."})
		# AXIS: a read on the fight rather than a free button. It costs Mana to
		# make Mana, so it is net-positive only if the fight lasts — and the
		# pool's own ceiling is what keeps it honest when he casts it full.
		"Mana Well":
			return Ability.make({"display_name": "Mana Well",
				"dmg_type": "arcane", "cost": 20, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 5, "anim": "attack03",
				"special": "mana_well",
				"perfect_id": "", "perfect_text": "",
				"description": "Open the well: for {=Battle.MANA_WELL_TURNS} turns the Mage's\nMana regeneration is DOUBLED."})
		# AXIS: utility nobody has. TWO HALVES, AND THE ENEMY HALF IS THIN —
		# `shielded` WAS the ONLY beneficial status an enemy could carry (since JK a warband's Rally and Entrench too) in the
		# whole game (two of nineteen kinds apply it), so that half removes at
		# most ONE thing and usually nothing. MEASURED AND REPORTED rather than
		# quietly dropped: authoring enemy buffs is a content decision and not
		# this batch's, and the ally half is a real answer on its own.
		"Dispel":
			return Ability.make({"display_name": "Dispel",
				"dmg_type": "arcane", "cost": 15, "damage": 0, "pressure": 0,
				"delay": 1.5, "cooldown": 3, "anim": "attack02",
				"special": "dispel",
				"perfect_id": "", "perfect_text": "",
				"description": "Unpick what is woven: strip THREE harmful\neffects from an ALLY, or THREE\nbeneficial ones from an ENEMY."})
		# AXIS: tempo, not damage. Worth most to whoever has the most on
		# cooldown, so it scales with KIT SIZE rather than with any spec —
		# which is the cleanest statement of "class-wide" in the pool.
		"Blink":
			return Ability.make({"display_name": "Blink",
				"dmg_type": "arcane", "cost": 10, "damage": 0, "pressure": 0,
				"delay": 1.0, "cooldown": 3, "anim": "attack03",
				"special": "blink",
				"perfect_id": "", "perfect_text": "",
				"description": "Step out of the moment and back into\nit: every one of the Mage's cooldowns\nloses two turns. Blink's own does not."})
		# ----- CLERIC: three support-shaped spines with enormous CONDITIONAL
		# power and no baseline. NONE OF THE THREE CAN SIMPLY HEAL SOMEONE ON
		# TURN ONE: Holy's healing is gated behind Mercy, the Devout's behind
		# shields absorbing hits, the Occultist's behind marks on enemies.
		#
		# THE NAMES ARE CHOSEN FOR REGISTER. The Occultist is a Cleric, and
		# "Sanctified Ground" on him reads as a joke. These are priestly and
		# old — rites, offices, practices — words about what a cleric DOES
		# rather than which side he is on, and every one has to sit on an
		# Occultist tongue as easily as on Holy's.
		#
		# AXIS: the plain heal none of them has. BATCH KB — HEAL, Ministration until KB (the designer's ruling: the name
		# is kept for a later card). It reads the CLERIC's maximum, as Greater Heal does, at a smaller share of it
		# (the Eleventh Hour doubles it on an ally below its threshold); the same Mercy term multiplies both.
		"Heal":
			return Ability.make({"display_name": "Heal",
				"dmg_type": "holy", "cost": 20, "damage": 0, "pressure": 0,
				"delay": 2.0, "cooldown": 2, "anim": "attack02",
				"special": "kit_heal", "target": Ability.Target.ALLY,
				"perfect_id": "", "perfect_text": "Heals {mhp:{=Battle.HEAL_PERFECT_PCT*100}}",
				"description": "Heal one ally for {=Battle.HEAL_PCT*100}% of the Cleric's\nmaximum health."})
		# AXIS: sustained rather than burst, the opposite read to Heal.
		# Per target it is small on purpose; what it buys is that it is small
		# for EVERYONE, every turn, while it holds.
		"Consecration":
			return Ability.make({"display_name": "Consecration",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 5, "anim": "attack03",
				"special": "consecration",
				"perfect_id": "", "perfect_text": "",
				"description": "Bless the ground underfoot: for {=Battle.CONSECRATION_TURNS} turns\nEVERY HERO regains {=Battle.CONSECRATION_PCT*100}% of that hero's\nmaximum health at the start of each of\nthat hero's turns."})
		# AXIS: something to do with a turn. All three Clerics have turns where
		# nobody needs healing and their engine is not ready, and the Break
		# means that turn still contributes.
		#
		# REPORTED, NOT RE-TUNED — THE ONE CARD OF THE TWELVE THAT FAILS §2 IN
		# THE OTHER DIRECTION, i.e. it is too weak to pick rather than too
		# strong. The brief names both numbers, and against them the FREE core
		# attack wins on damage for all three Cleric specs: Smite is 44% of
		# Attack with 16 BD at no cost and no cooldown, Shadowrend 25% with
		# 16 BD plus a Cripple. Chastise pays 15 Mana and a 2-turn cooldown for
		# 25% of Attack and 4 more Break, so it is DOMINATED. The lever is one
		# of its two numbers and it is the designer's, not a batch's.
		"Chastise":
			return Ability.make({"display_name": "Chastise",
				"dmg_type": "holy", "cost": 15, "damage": 25, "pressure": 20,
				"delay": 2.0, "cooldown": 2, "anim": "attack01",
				"perfect_id": "", "perfect_text": "Deals {=@pressure*Ability.GRADE_BD_MULT.perfect} Break damage",
				"description": "Rebuke one enemy: {=@damage}% of Attack as holy\ndamage and {=@pressure} Break damage."})
		# AXIS: cleanse with a tail. A PURE cleanse is dead against a warband
		# that applies nothing, and the mitigation half is what makes it never
		# a wasted card — the unconditional rule stated as a mechanic rather
		# than as an intention.
		"Unburden":
			return Ability.make({"display_name": "Unburden",
				"dmg_type": "holy", "cost": 20, "damage": 0, "pressure": 0,
				"delay": 1.5, "cooldown": 4, "anim": "attack02",
				"special": "unburden", "target": Ability.Target.ALLY,
				"perfect_id": "", "perfect_text": "",
				"description": "Lift the weight: remove EVERY harmful\neffect from one ally, and that ally takes\n{=Battle.UNBURDEN_CUT*100}% less damage for {=Battle.UNBURDEN_TURNS} turns. With nothing\nto remove it is still the mitigation."})
		# AXIS: the only offensive party buff a Cleric has. BANKED, NOT TIMED —
		# it waits for each hero's next swing rather than expiring on a turn
		# count, so a slow hero is not cheated of it.
		"Exhortation":
			return Ability.make({"display_name": "Exhortation",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 4, "anim": "attack03",
				"special": "exhortation",
				"perfect_id": "", "perfect_text": "",
				"description": "Call the heroes on: EVERY HERO's next\nattack deals {=Battle.EXHORTATION_PCT}% more damage. It is\nBANKED, not timed — it waits for each\nhero's next swing however late that\nattack comes."})
		# AXIS: making one heal into two. IT IS THE ONE CLASS ABILITY THAT GETS
		# BETTER THE MORE SPEC-SPECIFIC THE BUILD IS, a deliberate inversion of
		# the unconditional-floor role the other five play: Holy's big heals
		# fork, the Devout's shield-conversion trickles outward, the
		# Occultist's lifesteal spreads.
		#
		# NAME NOTE, RECORDED SO IT IS A KNOWN OVERLAP RATHER THAN A DISCOVERED
		# ONE: it sits near the Berserker's UNDYING RAGE (Fury capstone) and
		# near Holy's VIGIL lane. Different objects, no mechanical collision —
		# three uses of two words.
		#
		# NO DEATH-SAVE CLAUSE, deliberately: Holy already has three
		# (Resurrection, Intercession, Rite of Return) and a fourth in the
		# class pool would make her the only spec whose class card duplicates
		# her own identity.
		"Undying Vigil":
			return Ability.make({"display_name": "Undying Vigil",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 4, "anim": "attack02",
				"special": "undying_vigil", "target": Ability.Target.ALLY,
				"perfect_id": "", "perfect_text": "",
				"description": "Keep watch over one hero: for {=Battle.UNDYING_VIGIL_TURNS} turns,\nwhenever that hero is healed BY ANY\nSOURCE, a second hero on a lower share of\nhealth is healed for half as much."})
		# BATCH JQ §1 — AXIS: what a kill feeds the warband. Every body of it that falls fills its Malice by a kill's worth and
		# by what the blow spent past its last, and the Malice buys back what the burst took (heals, a Raise, a Rally); this
		# mark is the party's say in which kill feeds it nothing. Hunter's Mark's shape — a pure mark, no bar — at Unburden's price,
		# the Cleric's own kit card in the bucket a status-only special lands in (`check_gu` §2), so it sits below none.
		"Forsake":
			return Ability.make({"display_name": "Forsake",
				"dmg_type": "shadow", "cost": 20, "damage": 0, "pressure": 0,
				"delay": 1.5, "cooldown": 4, "anim": "attack01",
				"special": "forsake",
				"perfect_id": "", "perfect_text": "",
				"description": "Mark one enemy FORSAKEN for {=Battle.FORSAKE_TURNS} turns.\nIf it dies Forsaken, its death feeds the\nwarband no Malice, its overkill included."})
		# BATCH LV — AXIS: an enemy's own attacks lay the Cleric's Ruin on it. Class-wide, so it owes no engine: the Cleric who
		# brands answers for its Ruin (`battle._living_occultist`). Forsake's shape, a mark with no bar; the figures the designer's.
		"Brand of Judgment":
			return Ability.make({"display_name": "Brand of Judgment",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 0,
				"delay": 1.5, "cooldown": 3, "anim": "attack01",
				"special": "judgment_brand",
				"perfect_id": "", "perfect_text": "",
				"description": "Brand one enemy for {=Battle.JUDGMENT_BRAND_TURNS} turns: each time\nit attacks one of the heroes, it takes\n{=Battle.JUDGMENT_BRAND_RUIN} stacks of Ruin. A second cast\nrefreshes the brand."})
		# BATCH LV — AXIS: healing owed, all at once. The one card that ends a Renewal on purpose; with none standing it is a small
		# heal for every hero, so it is never dead. No bar: its design states no Perfect (`Ability.NO_BAR_BY_DESIGN`).
		"Bloom":
			return Ability.make({"display_name": "Bloom",
				"dmg_type": "holy", "cost": 20, "damage": 0, "pressure": 0,
				"delay": 2.0, "cooldown": 3, "anim": "attack03",
				"special": "bloom",
				"perfect_id": "", "perfect_text": "",
				"description": "Every hero's Renewal ends at once and\nheals that hero for all it had left, {=Battle.BLOOM_BONUS*100}%\nmore. A hero with no Renewal heals {=Battle.BLOOM_FLAT_PCT*100}%\nof the Cleric's maximum health."})
		# ============ BATCH BR: THE HUNTER AND WARRIOR CLASS-WIDE TWELVE ======
		#
		# THE SEAM CLOSES HERE. BQ filled Mage and Cleric; these twelve fill the
		# other two, so every hero's one-in-four class card draws a real entry
		# and no class rolls an empty pool.
		#
		# THE TWO STANDING RULES §1 SET, both recorded beside the content they
		# were set for and both applying game-wide from here on:
		#   1. CHARGES AND THE EFFECTS THAT RIDE THEM COUNT HITS, NOT CASTS.
		#      A three-shot ability spends three of Arcane Arrows' five and
		#      splashes three times. It is a real power increase for multi-hit
		#      kits and it is deliberate.
		#   2. A NAME IS SWEPT AGAINST THE WHOLE ROSTER BEFORE IT IS AUTHORED —
		#      every ability, talent node, status and rune. The Warrior recovery
		#      card was authored as SECOND WIND, which Holy already holds
		#      (tranche 1, BO), and is BATTLE TRANCE for that reason.
		#
		# BREAK DAMAGE ASSIGNED DELIBERATELY, as BO's own correction requires.
		# §4 names two figures (Aimed Volley 25, Cleave 15 each) and leaves the
		# rest to this batch. THREE of the twelve are attacks and carry BD;
		# the other nine never strike, and Break from an ability that never
		# strikes is Break from nowhere.
		#
		# ----- HUNTER: three spines that are all CONDITIONAL, and a class with
		# NO HEALING WHATSOEVER and the thinnest defensive kit in the game. The
		# Beastmaster needs a beast standing, the Sharpshooter needs to not have
		# switched, the Survivalist needs statuses already on the board — so all
		# three have opening turns where the engine is not running.
		#
		# AXIS: the only UNCONDITIONAL self-heal a Hunter can get, and BATCH DS
		# CORRECTED THAT SENTENCE RATHER THAN LEAVING IT TO ROT. It read "the
		# only self-heal a Hunter can get" from BR until DS, and it was ALREADY
		# FALSE when it was written: HARVEST heals him for the same amount it
		# deals, and Harvest sits in `SPEC_POOLS["mystic"]`, so a Survivalist
		# can be offered it by a zone boss. (It was in `CLASS_POOLS["hunter"]`
		# too until DY §3 deleted that dict; the spec-pool half is what made
		# the claim false and it is untouched.) DS's SALVE is a second heal in the class and would have made the
		# claim wrong a third way. **THE TREE HALF OF THE CLAIM IS TRUE AND IS
		# KEPT**: no Hunter talent node heals in any of the three trees — Field
		# Medic CLEANSES, which is a different thing — so what is unconditional
		# here really is the only unconditional one.
		"Field Dressing":
			return Ability.make({"display_name": "Field Dressing", "cost": 20,
				"damage": 0, "pressure": 0, "delay": 2.0, "cooldown": 3,
				"anim": "attack02", "special": "field_dressing",
				"perfect_id": "", "perfect_text": "Heals {mhp:{=Battle.FIELD_DRESSING_PERFECT_PCT*100}}",
				"description": "Bind the wound where the Hunter stands:\nheal {=Battle.FIELD_DRESSING_PCT*100}% of the Hunter's maximum health\nand shake off one harmful effect."})
		# AXIS: buying TIME rather than absorbing damage — the defensive shape
		# the class does not have, stated as evasion so it never overlaps the
		# Mage's Barrier or the Warden's Block.
		#
		# FLAGGED, NOT SILENTLY SHIPPED: it sits close to the Survivalist's
		# GHILLIE SUIT (Guerilla row 6, 65% and permanent). The two STACK — one
		# combined roll, computed as independent chances rather than either
		# overwriting the other — and for a Survivalist already holding the node
		# this is close to a dead draw. See `_evade_chance` in battle.gd.
		"Camouflage":
			return Ability.make({"display_name": "Camouflage", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "camouflage",
				"perfect_id": "", "perfect_text": "",
				"description": "Go to ground: for {=Battle.CAMOUFLAGE_TURNS} turns enemies are\n{=Battle.CAMOUFLAGE_PCT}% less likely to aim at the Hunter."})
		# AXIS: the reliable strike. Every Hunter kit is built on a conditional
		# and this works when nothing is set up yet — and being MULTI-HIT is
		# what makes it play with a charge bank (§1) rather than beside one.
		#
		# DELIBERATELY THE LESSER of the class's multi-hit shots: 3 x 12% = 36%
		# against Triple Shot's 3 x 18% = 54%, for 10 less Mana. Its 8 BD a shot
		# is §4's 25 read as a TOTAL and split three ways — 24 across the volley,
		# level with Triple Shot's 8-a-shot rather than above it.
		"Aimed Volley":
			return Ability.make({"display_name": "Aimed Volley", "cost": 20,
				"damage": 12, "pressure": 8, "delay": 2.5, "cooldown": 3,
				"anim": "attack02", "multi_hits": 3,
				"perfect_id": "", "perfect_text": "A fourth shot",
				"description": "Three shots into one enemy, {=@damage}% of\nAttack each with {=@pressure} Break damage a\nshot."})
		# AXIS: two statuses on one card, and nothing else at all. THE PRICE OF
		# THE BREADTH IS THAT IT IS ALL IT DOES — no damage, no Break, no third
		# status — which is what keeps it under the Survivalist's own appliers.
		"Bola":
			return Ability.make({"display_name": "Bola", "cost": 15,
				"damage": 0, "pressure": 0, "delay": 1.5, "cooldown": 3,
				"anim": "attack01", "special": "bola",
				"perfect_id": "", "perfect_text": "",
				"description": "Whip the cord round its legs: the\ntarget is SLOWED and CRIPPLED for {=Battle.BOLA_TURNS}\nturns."})
		# BATCH LV — AXIS: a trap that sets up fire. Snare Trap's price and cooldown, sprung by whichever enemy acts next; it lays
		# no Stun and no damage, only Tarred, which doubles every hero's Burn on that body and lights it under the Hunter's own
		# attacks. A pure buff by `Ability`'s criterion (a flag on the caster), so it takes the cap, as Deadfall does.
		"Tar Pit":
			return Ability.make({"display_name": "Tar Pit", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 3,
				"anim": "attack01", "special": "tar_pit",
				"perfect_id": "", "perfect_text": "",
				"description": "Lay a trap in the path. The next enemy\nto act springs it and is TARRED for {=Battle.TARRED_TURNS}\nturns: Burn laid on it lasts twice as\nlong, whoever lays it, and the Hunter's\nattacks on it lay {=Battle.TARRED_BURN_TURNS} turn of Burn. It\nholds a trap slot until it springs."})
		# AXIS: focus fire made explicit — the ONLY party-wide amplifier the
		# class has. It is the enemy that is marked, so every hero and every
		# beast on the field reads it, which is what separates it from the
		# Beastmaster's MARK OF THE HUNT (that one pays HIM and his beast 25%,
		# and restores his Mana; this one pays EVERY ALLY 15% and nothing else).
		"Hunter's Mark":
			return Ability.make({"display_name": "Hunter's Mark", "cost": 15,
				"damage": 0, "pressure": 0, "delay": 1.5, "cooldown": 4,
				"anim": "attack01", "special": "hunters_mark",
				"perfect_id": "", "perfect_text": "",
				"description": "Call the target out: for {=Battle.HUNTERS_MARK_TURNS} turns EVERY\nALLY deals {=Battle.PARTY_MARK_PCT}% more damage to it. One\nmark at a time."})
		# AXIS: a charge BANK, which the class has never had. BANKED, NOT TIMED
		# — the charges wait until spent, on the Interpose/`shield_charges`
		# precedent BQ used for Mirror Image, so a cast into a lull is not
		# wasted. PER §1 A THREE-SHOT ABILITY SPENDS THREE.
		"Arcane Arrows":
			return Ability.make({"display_name": "Arcane Arrows",
				"dmg_type": "arcane", "cost": 25, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 5, "anim": "attack03",
				"special": "arcane_arrows",
				"perfect_id": "", "perfect_text": "",
				"description": "Quench six arrows in raw magic: each\nof the Hunter's next six ATTACKS also\nstrikes an additional random enemy for\nhalf damage. The arrows wait until\nspent — and a three-shot volley spends\nthree. A second cast refills the count."})
		# ----- WARRIOR: three spines that are all melee, all Rage-driven and
		# all REACTIVE. The Berserker needs to be hurt, the Swordmaster needs a
		# stance and a Break window, the Warden needs to be attacked. NONE CAN
		# MAKE SOMETHING HAPPEN ON TURN ONE, and the class has no ranged option
		# and no way to reach a back line.
		#
		# ALL THREE WARRIOR SPECS USE RAGE — verified at the site rather than
		# assumed before these were priced: `resource_name` is decided ONCE in
		# `CONFIGS["warrior"]` and no spec override touches it.
		#
		# FIVE OF THE SIX CARRY NO `resource_gain`, and that was the cleanest
		# statement of §4's "weaker than spec work" a Rage class can be given:
		# every Warrior spec ability builds 10-15 Rage while it spends, and these
		# spend without building. **CHARGE IS THE EXCEPTION, by the designer's
		# reprice immediately after BR shipped — it builds 30, more than any
		# Warrior spec ability and more than the free basic's 20.** Read its own
		# comment below before touching either number.
		#
		# AXIS: recovery that scales with the beating. IT READS DAMAGE TAKEN,
		# NOT MISSING HEALTH, and that distinction IS the ability — a Warrior
		# who enters full and is hammered heals hard; one who enters low and is
		# then ignored heals the 3% floor. THE RECOVERY IS DELAYED AND THAT IS
		# WHAT KEEPS IT HONEST: he has to survive the damage before he gets any
		# of it back, so it is not mitigation and cannot save him from a
		# killing blow.
		#
		# NAME: authored as SECOND WIND, which Holy already holds (BO). Renamed
		# here rather than shipped as a duplicate — see §1's rule above.
		"Battle Trance":
			return Ability.make({"display_name": "Battle Trance", "cost": 15,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "battle_trance",
				"perfect_id": "", "perfect_text": "",
				"description": "Go somewhere the pain cannot follow:\nfor {=Battle.BATTLE_TRANCE_TURNS} turns, at the start of each of\nthe Warrior's turns, heal {=Battle.BATTLE_TRANCE_FLOOR*100}% of maximum\nhealth PLUS HALF of all damage taken\nsince the Warrior's last turn. A Stunned\nor Frozen turn heals nothing."})
		# AXIS: giving away tempo. THE ONLY ABILITY IN THE GAME THAT HANDS AN
		# ALLY A TURN, and the only tempo tool a class with none can have. It
		# reuses the EXISTING initiative machinery (the Cryomancer's Shockwave
		# pushes units along the timeline; this is that hook aimed the other
		# way) — there is no second turn-order manipulator.
		#
		# IT CANNOT TARGET HIM, which is what bounds it: handing away a turn
		# costs him one, so no hero can be given consecutive turns off a single
		# Warrior, and the 4-turn cooldown bounds it again.
		"Rally":
			return Ability.make({"display_name": "Rally", "cost": 15,
				"damage": 0, "pressure": 0, "delay": 1.5, "cooldown": 4,
				"anim": "attack01", "special": "rally_ally",
				"target": Ability.Target.ALLY,
				"perfect_id": "", "perfect_text": "",
				"description": "Shout one hero forward: that hero acts\nNEXT, jumping straight to the front of\nthe order, and regains {=Battle.RALLY_RESOURCE_PCT*100}% of resource."})
		# AXIS: reaching something NOW. The very fast initiative is the point —
		# it is a Warrior's only answer to a caster winding up.
		#
		# REPRICED BY THE DESIGNER IMMEDIATELY AFTER BATCH BR SHIPPED, AND THE
		# ARGUMENT IT REPLACES IS RECORDED HERE RATHER THAN DELETED. The batch
		# assigned 10 BD *deliberately below the free Strike's 18* and gave the
		# card no `resource_gain` at all, on the reasoning that what a class card
		# buys is the arrival and the Daze and it must not also win on Break —
		# BQ's rule (the floor for a class ability is the FREE BASIC) applied the
		# other way round. **THE DESIGNER'S CALL OVERRULES BOTH HALVES: 20 BD and
		# 30 Rage generated.**
		#
		# WHAT THAT MAKES IT, SAID PLAINLY BECAUSE IT IS THE ONE THING A LATER
		# READER WILL WANT: Charge now beats the free Strike on damage (25% vs
		# 23%), on Break (20 vs 18), on initiative (1.0 vs 2.0) and carries a
		# Daze, while still NET-GENERATING 10 Rage (30 gained against its own 20
		# spent). Strike wins only on net Rage (+20) and on having no cooldown.
		# **It is the first class-wide card in the game that generates its
		# resource**, and the only one of the twenty-four that is not weaker than
		# the free basic on every axis. Flagged, not silently absorbed.
		#
		# **BATCH HW §3 — THE DAZE IS 2 TURNS, 3 ON A PERFECT (ruled: the code goes to the
		# card).** A status ticks at the start of its bearer's turn, so the one turn this
		# laid covered NONE of his attacks, and the Perfect's *Dazed for 2 turns* was
		# implemented nowhere: the card lied twice over. Now the Daze covers his next
		# attack, two on a Perfect (`status_one_more`, the strike loop's one turn more).
		"Charge":
			return Ability.make({"display_name": "Charge", "cost": 20,
				"damage": 25, "pressure": 20, "delay": 1.0, "cooldown": 3,
				"anim": "attack02", "resource_gain": 30,
				"applies_status": {"id": "dazed", "turns": 2},
				"perfect_id": "status_one_more", "perfect_text": "Dazed for 3 turns",
				"description": "Close the distance before it finishes\nthe cast: {=@damage}% of Attack and {=@pressure} Break\ndamage, and the target is DAZED for {=@applies_status.turns}\nturns. Builds {=@resource_gain} Rage."})
		# AXIS: breadth from a narrow class. THREE CHOSEN enemies rather than
		# three random ones, which is the whole distinction from War Stomp (a
		# Warden spec-pool entry with the same 15% and the same 15 BD, for LESS
		# Rage and with an ally refuel on top). Cleave is unambiguously the
		# lesser of the two; what it buys is that the three are picked.
		"Cleave":
			return Ability.make({"display_name": "Cleave", "cost": 25,
				"damage": 15, "pressure": 15, "delay": 2.5, "cooldown": 3,
				"anim": "attack03", "choose_three": true,
				"perfect_extra_hit": false,
				"perfect_id": "", "perfect_text": "{atk:{=@damage*Ability.GRADE_DMG_MULT.perfect}}",
				"description": "One wide swing across three chosen\nenemies: {=@damage}% of Attack and {=@pressure} Break\ndamage each."})
		# AXIS: the party buff the class lacks. NOTHING A WARRIOR DOES CURRENTLY
		# IMPROVES ANYONE ELSE'S NUMBERS.
		#
		# CORRECTED TOWARD THE CODE AND REPORTED: §3 says "gains 20% Attack".
		# It is implemented as +20% DAMAGE DEALT, on Battle Shout's own read
		# site — `attack` is a raw stat read at dozens of sites (DoT snapshots,
		# companion strikes, poison ticks) and a temporary mutation of it needs
		# a revert path, which is the shape that produced this project's
		# ~127,000 max-HP runaway. The number is identical where it is felt.
		"Warcry":
			return Ability.make({"display_name": "Warcry", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 5,
				"anim": "attack03", "special": "warcry",
				"perfect_id": "", "perfect_text": "",
				"description": "Put the whole line on the front foot:\nevery hero deals {=Battle.WARCRY_PCT}% more damage for\n{=Battle.WARCRY_TURNS} turns."})
		# AXIS: refusing to be stopped. EVERY WARRIOR SPINE DIES TO LOSING A
		# TURN — a stunned Berserker is not bleeding anyone, a Broken Warden is
		# not blocking.
		#
		# THE BREAK HALF IS A CAP, NOT AN IMMUNITY, AND IT IS DECIDED RATHER
		# THAN LEFT OPEN: while it holds, his meter fills to 99 and no further.
		# Pressure still accumulates and simply cannot cross, so the moment the
		# trance ends he is sitting one hit from Broken. That makes it a DELAY
		# rather than a negation — the enemy's three turns of Break work are
		# deferred onto the turn he stops being immune, not erased. It is NOT
		# "the meter cannot fill" and NOT "Broken is refused": both read the
		# same in a short test and neither leaves him at 99 afterwards.
		#
		# THE NAME COLLISION IS RESOLVED AT BATCH CK §2 AND THIS ABILITY IS THE
		# HALF THAT MOVED. It was called IRON WILL, which is ALSO the Warden's
		# Threat row 3 node and the live status that node's chip rides — same
		# class, same spec reachable, worse than BP's Precision Strike. Nothing
		# broke (a node's name is not an ability name and nothing resolves it),
		# but master.html's single "Iron Will" status row described the TALENT,
		# so a reader checking THIS card got the other mechanic's answer.
		# **THE TALENT KEEPS THE NAME AND KEEPS `iron_will`.** This one took the
		# name its own status has always carried: `ironclad`. NO NEW WORD ENTERED
		# THE GAME — the rename made the card agree with the code rather than the
		# other way round, and the `special` moved with it so that no `iron_will`
		# string anywhere in the codebase belongs to this ability any more.
		#
		# NOT THE berserk/berserk_risk PATTERN, AND MUST NOT BE READ AS ONE. That
		# pair and formless/formless_recoil share a label DELIBERATELY — each is
		# the upside and the price of ONE ability, separated by chip tag and
		# colour. This was two unrelated mechanics that collided.
		"Ironclad":
			return Ability.make({"display_name": "Ironclad", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "ironclad",
				"perfect_id": "", "perfect_text": "",
				"description": "Set the teeth: for {=Battle.IRONCLAD_TURNS} turns the Warrior\ncannot be Stunned, Frozen, Dazed or\nBroken, and takes {=Battle.IRONCLAD_CUT_PCT}% less damage. The\nBreak meter still piles up to 99 — it\njust cannot cross until this ends."})
		# BATCH JQ §3 — AXIS: reading the warband's telegraph. A body's plate names the move it has declared, and since JQ its
		# hover the move's cooldown — the CD chip counts down only moves already used — and this blow is worth more the longer
		# that declared move cools. An ordinary attack (Hunt's shape), so its bar, its miss, its Block and its crit are every blow's.
		"Read the Tell":
			return Ability.make({"display_name": "Read the Tell", "cost": 20,
				"damage": 30, "pressure": 15, "delay": 2.0, "cooldown": 3,
				"anim": "attack02",
				"perfect_id": "", "perfect_text": "{atk:{=@damage*Ability.GRADE_DMG_MULT.perfect}}",
				"description": "Strike at what it means to do: {=@pressure}\nBreak damage and {=@damage}% of Attack,\n{=Battle.READ_THE_TELL_PCT}% more for each turn of cooldown on\nthe move the target has declared, none\nif that move does not cool."})
		# ========== BATCH BT: TRANCHE 2, THE MAGE NINE ==========
		#
		# THE SYNERGY RULE STARTS HERE AND IS STANDING FROM THIS TRANCHE ON.
		# Tranche 1 asked what GAP an ability filled, which was the right
		# question against an empty pool. With five per spec the question
		# becomes whether a BUILD can be assembled, so every entry below names
		# what it combos with — which talent node, which other card, which
		# capstone. A CARD THAT APPEARS IN NOBODY'S BUILD PLAN IS A CARD THAT
		# FILLS A SLOT, and the named combo is what a later batch checks a new
		# ability against.
		#
		# ----- PYROMANCER: hold the bank, multiply it, cash it for something
		# else. THE SPINE AFTER BATCH BS IS DEFERRED DAMAGE — he is weak until
		# he cashes in, and with the drain deleted holding fire no longer costs
		# Mana. What it costs is TURNS. These three are the three things a bank
		# can do: keep it, deepen it, or spend it on something other than
		# damage.
		#
		# AXIS: time, bought. Every payoff he owns reads a bank that is
		# shrinking under him and nothing in his kit could ever slow it.
		# SYNERGY: Powder Keg (Detonation row 8) banks 30% of each Detonation
		# into the next, Sea of Flame (Kindling row 8) pays +7% fire damage per
		# burning enemy, and Cataclysm eats the whole field — all three want the
		# field lit LONGER. Strongest immediately after Firestorm, which lays
		# 12-16 burn-turns in one cast.
		"Slow Burn":
			return Ability.make({"display_name": "Slow Burn", "dmg_type": "fire",
				"cost": 15, "damage": 0, "pressure": 0, "delay": 1.5,
				"cooldown": 4, "anim": "attack03", "special": "slow_burn",
				"perfect_id": "", "perfect_text": "",
				"description": "Bank the fire: for {=Battle.SLOW_BURN_TURNS} turns the Burn on\nEVERY enemy stops counting down. It\nstill burns for its full damage — it\njust never gets shorter.\nThe mark rides enemies not yet alight,\nso fire laid inside the window holds too."})
		# AXIS: the bank multiplies instead of growing. Backdraft ADDS turns and
		# Ember Debt LAYS them; this one doubles what is already there, so it is
		# worth as much as the stack he built — and since IE §3b an empty target
		# is lit (`battle.STOKE_LIGHT_TURNS`) rather than left cold.
		# SYNERGY: Detonation pays 250% of the bank's remaining damage (325%
		# with Focused Flame), so doubling a deep stack is the largest single
		# swing available to him. Pairs directly with SLOW BURN — stall, double,
		# detonate — and with Cinder Trail's 4-turn Fireball. Total Commitment
		# consumes from the target AND its two neighbours, so a doubled centre
		# pays three ways.
		"Stoke":
			return Ability.make({"display_name": "Stoke", "dmg_type": "fire",
				"cost": 20, "damage": 25, "pressure": 8, "delay": 2.0,
				"cooldown": 3, "anim": "attack02",
				"perfect_id": "", "perfect_text": "Burn turns TRIPLED",
				"description": "Feed the coals: {=@damage}% of Attack, and if\nthe target is Burning its remaining\nBurn turns are DOUBLED; an enemy not\nalight is set Burning for {=Battle.STOKE_LIGHT_TURNS} turns.\nOverburn reads the field BEFORE the\ndoubling."})
		# BATCH IF §2 — SMOULDER, THE DESIGNER'S CARD (IE's ruling 3, authored in IF's brief).
		# AXIS: Burn supply that buys the Burn, not the hit — the cheapest card that
		# lights a cold enemy and consumes nothing, so a Mage without Overburn keeps a
		# fire standing between the casts that spend it. Its Burn outlasts Fireball's by
		# a turn, so a recast every second turn never lets it lapse; its damage is half
		# Fireball's (the brief: well under it), the price below every costed card.
		# SYNERGY: RUPTURE — a Cryomancer's Frostbolt and Smoulder on one body make the
		# conjunction, which nothing cheap could light before; Stoke doubles what it
		# leaves, Detonation, Backdraft and Wildfire spend it, Slow Burn holds it, and it
		# lays through the status door, so Emberkeep doubles it and a Survivalist's
		# Downwind carries it to a second enemy.
		"Smoulder":
			return Ability.make({"display_name": "Smoulder", "dmg_type": "fire",
				"cost": 10, "damage": 10, "pressure": 8, "delay": 2.0,
				"cooldown": 2, "anim": "attack01",
				"applies_status": {"id": "burn", "turns": 4},
				"perfect_id": "", "perfect_text": "Deals {atk:{=@damage*Ability.GRADE_DMG_MULT.perfect}}",
				"description": "A low fire that keeps: deals fire\ndamage and leaves the target Burning\nfor {=@applies_status.turns} turns. It consumes nothing\nalready alight; reapplying extends\nthe Burn."})
		# AXIS: fire converted into survival rather than into damage — the only
		# card in his kit that does it, and the Inferno build's cash-in where
		# Detonation is the Detonation build's.
		# SYNERGY: BATCH BS turned the whole Inferno lane into mitigation (Ember
		# Shroud, Ashen Skin, Heat Haze, Immolate, Kiln-Forged, Ash Lung, Forge
		# Body), and every one of those is a PERCENTAGE — a shield is the flat
		# term that lane never gets. Overburn's refund pays 1 Mana per turn
		# consumed (2 with Crucible), so a deep stack cashed here is a shield
		# AND a pool.
		"Funeral Pyre":
			return Ability.make({"display_name": "Funeral Pyre", "dmg_type": "fire",
				"cost": 25, "damage": 0, "pressure": 0, "delay": 2.5,
				"cooldown": 4, "anim": "attack02", "special": "funeral_pyre",
				"perfect_id": "", "perfect_text": "",
				"description": "Put the fire out and wear it: consume\nALL Burn on one enemy and gain a\nshield worth {=Battle.PYRE_SHARE_PERFECT*100}% of the damage that\nBurn would still have dealt. It holds\n{=Battle.PYRE_SHIELD_TURNS} turns. Overburn refunds every turn\nconsumed."})
		# ----- CRYOMANCER: get a hold, pay before the hold, survive without
		# one. HIS POOL'S TWO EXISTING CARDS BOTH ASSUME HE ALREADY HOLDS
		# SOMETHING — Winter's Toll collects interest on a hold, Rimebinding
		# copies one — so against a boss, which resists Frozen until Broken,
		# both are dead cards for most of the fight.
		#
		# BATCH DR §2 — THE CARD THAT ANSWERED THAT IS GONE, AND ITS ANSWER IS
		# NOT. Batch BT authored an outright freeze here ("the hold WITHOUT the
		# build, on a card rather than a bought cell"); DO then moved GLACIAL
		# PRISON into this same pool, which does the identical three steps for
		# less Mana, less initiative and less cooldown, and which `RECAST_GATED`
		# protects from being spent on an enemy already held. The axis this
		# section opened is still covered — by the better of the two cards. The
		# def AND the comment that suspended the standing rule over it are both
		# deleted rather than updated: DR's own trap note says a documented
		# exception outliving its justifications is worse than an undocumented
		# one, and both of that comment's two reasons had already died (the
		# acquisition channel at DO, the Perfect at CR).
		#
		# AXIS: the accumulation pays on its own. His stacks currently do
		# nothing but count toward a freeze, so a fight where the freeze never
		# lands is a fight where his build did nothing.
		# SYNERGY: it feeds Hypothermia (+3% damage taken per stack), Frigid
		# Grip (10% harder slow per stack), Winter's Depth (-8% Constitution per
		# stack, so they Break sooner) and Bitter Cold. Best after Blizzard or
		# Eternal Winter, which spread thin stacks wide — this is what turns
		# that spread into damage and depth.
		#
		# NAME COLLISION, REPORTED NOT RESOLVED (the BR §1 rule): KILLING FROST
		# is also a Cryomancer talent node (`cr_freezing`, Thaw row 2, "+15
		# points on the held-enemy window"). SAME SPEC, so a Cryomancer holding
		# the node can draft the card — what used to be called the Iron Will
		# shape, and BATCH CK §2 RESOLVED THAT ONE (the ability is Ironclad now),
		# so this is the last card-vs-node collision left in the game. It is a
		# LABEL collision only: a node's name is not an ability name and nothing
		# resolves it, the node's counter is `killing_frost` and the card's
		# handler is a `special`, and the two touch no shared field. What made
		# Iron Will worth renaming and leaves this one alone is that Iron Will's
		# two mechanics did not resemble each other and master.html documented
		# only the talent; these two both make a held enemy colder.
		"Killing Frost":
			return Ability.make({"display_name": "Killing Frost", "dmg_type": "frost",
				"cost": 20, "damage": 20, "pressure": 6, "delay": 2.0,
				"cooldown": 3, "aoe": true, "anim": "attack03",
				"special": "killing_frost",
				"perfect_id": "", "perfect_text": "{=Battle.KILLING_FROST_STACKS_PERFECT} stacks of Chilled each",
				"description": "Drive the cold home: every CHILLED\nenemy takes {=@damage}% of Attack and gains {=Battle.KILLING_FROST_STACKS}\nmore stacks of Chilled. Enemies that\nare not Chilled are untouched — and\nfour stacks still Freeze one."})
		# AXIS: stacks built without spending a turn applying them, and the only
		# defence in his kit that a boss cannot shrug (his other one is a hold).
		# SYNERGY: Frigid Grip and Winter's Depth make every stack both a slow
		# and a step toward Broken, so the retaliation is an engine rather than
		# a deterrent; Splintering Shards makes Razor Ice always land its fourth
		# hit against the pile this builds.
		#
		# ADJACENCY, REPORTED: `hoarfrost` is also a severity-1 BATTLE MODIFIER
		# (Run.MODIFIERS — "everyone starts Chilled") and part of the Rune of
		# Hoarfrost Points, a class:hunter rune. Neither is an ability and
		# neither shares a name with this one; the status this card applies is
		# `rimeguard` precisely so the two chips can never read the same word.
		"Hoarfrost Armor":
			return Ability.make({"display_name": "Hoarfrost Armor", "dmg_type": "frost",
				"cost": 20, "damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP,
				"cooldown": 4, "anim": "attack01", "special": "hoarfrost_armor",
				"perfect_id": "", "perfect_text": "",
				"description": "Wear the winter: for {=Battle.HOARFROST_TURNS} turns the Mage\ntakes {=Battle.HOARFROST_CUT*100}% less damage, and anything that\nstrikes the Mage gains {=Battle.HOARFROST_STACKS} stacks of\nChilled."})
		# ----- ARCANIST: the first thing in the DRAFT that spends. Every node
		# and every drafted card he owns READS Resonance; the only spender he
		# has ever had is STABILIZE, which is a boss-pool pick and vents the
		# meter to a floor of 2 for Mana and a ward. So his decision has been
		# "cast whatever builds fastest", which is not a decision.
		#
		# AXIS: cash the curve, or keep climbing. At 6 stacks it is 90% of
		# Attack for a cost he barely notices; at 16 it is 240% and he falls
		# to 8. IT HALVES RATHER THAN VENTING TO A FLOOR, which is the whole
		# distinction from Stabilize: the curve keeps compounding from where it
		# lands instead of restarting, so spending is a decision about slope
		# rather than an abandonment of the ramp.
		# SYNERGY: Cascade (+1 build per cast at 10+ stacks), Harmonics and
		# Critical Mass all make the climb back cheaper, so a Resonance-lane
		# build can spend and re-ramp. The ENTROPY lane cares twice — halving
		# the stacks also halves the compounding DAMAGE-TAKEN penalty, so it is
		# an escape hatch that costs him his damage rather than a free one.
		"Arcane Bolt":
			return Ability.make({"display_name": "Arcane Bolt", "dmg_type": "arcane",
				"cost": 30, "damage": 15, "pressure": 8, "delay": 2.5,
				"cooldown": 4, "anim": "attack02",
				"perfect_id": "", "perfect_text": "{atk:20} per stack",
				"description": "Spend the storm: {=@damage}% of Attack for\nEVERY Resonance stack the Mage holds,\nthen the Mage's stacks are HALVED.\nThe curve keeps compounding from where\nit lands."})
		# AXIS: the ramp's opening move, and its panic button, in one card.
		# SYNERGY: the opening cast in a four-enemy fight, and the panic button
		# late — below half health it pays double exactly when the compounding
		# damage-TAKEN penalty is killing him. On the Edge (Entropy row 2:
		# surviving below 35% builds 4) and Backlash (Resonance builds when he
		# takes damage) mean an ENTROPY build gets paid three ways for being
		# nearly dead.
		"Inner Arcane":
			return Ability.make({"display_name": "Inner Arcane", "dmg_type": "arcane",
				"cost": 15, "damage": 0, "pressure": 0, "delay": 1.0,
				"cooldown": 3, "anim": "attack01", "special": "inner_arcane",
				"perfect_id": "", "perfect_text": "",
				"description": "Gather it in: bank Resonance equal to\nthe number of enemies still ALIVE —\nDOUBLED while the Mage is below half\nhealth — plus one."})
		# AXIS: the only reason he has to focus one target. Worthless early (30%
		# of a small number) and enormous once the passive is paying +117%,
		# BECAUSE THE ECHO CARRIES HIS FULL MULTIPLIER — it reads the damage the
		# hit actually dealt rather than re-deriving from a nominal number.
		# SYNERGY: sits beside Temporal Rift (a crit echoes 40% at a RANDOM
		# enemy), Barrage Master (+3 bolts) and Suppressing Fire (each Barrage
		# bolt harder than the last). Per BR §1 THE ECHO COUNTS HITS: a
		# three-bolt Barrage echoes three times, which is what makes the
		# multi-hit nodes the ones to build with it.
		"Arcane Echo":
			return Ability.make({"display_name": "Arcane Echo", "dmg_type": "arcane",
				"cost": 25, "damage": 20, "pressure": 6, "delay": 2.0,
				"cooldown": 4, "anim": "attack03",
				"perfect_id": "", "perfect_text": "The echo holds a 4th turn",
				"description": "Set an echo in one enemy: {=@damage}% of\nAttack, and for {=Battle.ARCANE_ECHO_TURNS} turns every damaging\nHIT the Mage lands anywhere repeats at\n{=Battle.ARCANE_ECHO_SHARE*100}% against this target. Cinderfall,\nKilling Frost, Pyre Wake, Wildfire and\nWinter's Toll do not echo.\nA six-bolt Barrage echoes SIX\ntimes. One mark at a time."})
		# ========== BATCH CB: TRANCHE 3, THE MAGE NINE ==========
		#
		# THE MAGE POOLS GO 5 -> 8 AND THE MAGE BECOMES THE FIRST CLASS COMPLETE.
		# The Cleric, Hunter and Warrior thirds of tranche 3 are owed after this.
		#
		# ----- PYROMANCER: consolidate it, scatter it, and make it ARRIVE
		# BIGGER. His whole pool moves fire that already exists — Cinderfall
		# skims it, Stoke doubles one stack, Funeral Pyre spends it, Ember Debt
		# places it — and NOTHING in it changes how much arrives. Two of these
		# three are still bank moves (a consolidation and a scattering, the two
		# directions nothing covered); the third is the multiplier on GETTING
		# fire, which the pool has never had.
		#
		# AXIS: the bank CONSOLIDATED. Detonation pays 250% of ONE enemy's
		# remaining Burn (325% with Focused Flame), so a field of shallow fires
		# is worth far less than one deep one — and until now the only way to
		# build a deep stack was to keep casting at the same body.
		# SYNERGY: TOTAL COMMITMENT (Detonation consumes from the target AND its
		# two neighbours), POWDER KEG (Detonation banks 30% into the next) and
		# CATACLYSM. It is the deliberate counterpart to CINDERFALL, which
		# spreads the spend where this concentrates it.
		#
		# RENAMED FROM BACKDRAFT, AND THE BRIEF'S PREMISE WAS STALE — §1 asked
		# for it to be confirmed and it does not hold. BACKDRAFT IS STILL LIVE:
		# it is the Pyromancer's OWN Kindling row-4 node `py_melt`, which both
		# carries that name AND grants an ability whose `display_name` is
		# "Backdraft" (20 Mana, 2.0, 3cd — +2 turns of Burn to every burning
		# enemy). BS renamed the INFERNO row-5 node to Backblast to dodge exactly
		# this collision and left the Kindling node standing.
		# `Classes.pool_ability` is keyed on `display_name`, so a second
		# Backdraft would make the resolver answer the wrong question — an
		# ABILITY-vs-ABILITY duplicate, which BR §1 calls a REAL BREAK to be
		# RENAMED rather than a label collision to be flagged. FIREDRAW is swept
		# clean against every ability, talent node, status and rune.
		"Firedraw":
			return Ability.make({"display_name": "Firedraw", "dmg_type": "fire",
				"cost": 25, "damage": 0, "pressure": 0, "delay": 2.5,
				"cooldown": 4, "anim": "attack03", "special": "firedraw",
				"perfect_id": "", "perfect_text": "",
				"description": "Pull the field's fire into one body:\npull {=Battle.FIREDRAW_TAKE_PERFECT} turns of Burn from every\nOTHER enemy and add all of it here.\nIt takes what is there or {=Battle.FIREDRAW_TAKE_PERFECT}, whichever\nis less, and never touches this\nenemy's own Burn.\nAn enemy already carrying a debuff\nother than Burn gives up 9, not {=Battle.FIREDRAW_TAKE_PERFECT}."})
		# AXIS: the bank SCATTERED rather than cashed. A twelve-turn stack
		# becomes twelve small fires and 96% of Attack spread across the board —
		# the only card in the game that converts DEPTH into WIDTH.
		# SYNERGY: SEA OF FLAME (+7% fire damage per burning enemy) wants the
		# field wide and nothing else he owns widens it; feeds SLOW BURN
		# (scatter, then stop the tick-down); and it is the natural answer when
		# the deep target is about to die anyway and the bank would die with it.
		# Overburn's refund pays 1 Mana per turn consumed (2 with Crucible)
		# through the SAME door Detonation and Funeral Pyre use — there is no
		# second one.
		"Pyre Wake":
			return Ability.make({"display_name": "Pyre Wake", "dmg_type": "fire",
				"cost": 25, "damage": 8, "pressure": 0, "delay": 2.5,
				"cooldown": 4, "anim": "attack02", "special": "pyre_wake",
				"perfect_id": "", "perfect_text": "Each fire {atk:{=Battle.PYRE_WAKE_PERFECT_PCT}}",
				"description": "Scatter the pyre: consume ALL of one\nenemy's Burn. For EVERY turn consumed,\na random enemy is set Burning {=Battle.PYRE_WAKE_TURNS} turn\nand takes {=@damage}% of Attack.\nOverburn refunds every turn consumed."})
		# AXIS: THE MULTIPLIER ON GETTING FIRE, not on moving it — and it is the
		# thing the pool most obviously lacks, because everything else in it is
		# downstream of already having a bank.
		# SYNERGY: FLAMEWAVE doubles on every enemy not yet burning (one already
		# burning is lengthened through `update_status`, which the window never
		# doubles — HT §3: this line said "on everyone"). FIRESTORM's
		# 6-8 bolts each land 4 instead of 2 — 24 to 32 burn-turns from ONE cast.
		# Then SLOW BURN freezes the tick-down and Detonation pays 250% of it. It
		# also doubles CINDER TRAIL (Fireball 4 -> 8) and CONFLAGRATION.
		#
		# IT DOUBLES AT APPLICATION AND IS NOT RETROACTIVE. Fire already standing
		# on the board is untouched — that is STOKE's job, and the two must not
		# collapse into each other (the Deadfall/Snare Trap duplication BD found,
		# avoided up front rather than discovered later). The implementation is
		# ONE clause at `_apply_status`'s `eff_turns` block, scoped to the SRC
		# exactly as Permafrost is, so an enemy Ashblade's burn and a rune's burn
		# are both correctly untouched.
		"Emberkeep":
			return Ability.make({"display_name": "Emberkeep", "dmg_type": "fire",
				"cost": 20, "damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP,
				"cooldown": 4, "anim": "attack01", "special": "emberkeep",
				"perfect_id": "", "perfect_text": "",
				"description": "Keep the embers: for {=Battle.EMBERKEEP_TURNS} turns every\nBurn ANY HERO applies lands at DOUBLE\nduration. It changes what ARRIVES, not\nwhat is already Burning — fire already\non the board is untouched."})
		# ----- CRYOMANCER: copy wide, hit the prisoner, chain two bodies. His
		# pool assumes a hold and acts on ONE enemy, and his control has always
		# been one enemy at a time.
		#
		# AXIS: the hold as a TEMPLATE, applied wide. Rimebinding copies it to
		# one; this copies it to all.
		# SYNERGY: BITTER COLD, WHITEOUT and ETERNAL WINTER all widen, and this
		# is the card that makes a deep prison pay for the whole field. Sets up
		# KILLING FROST, which pays every Chilled enemy.
		"Deep Winter":
			return Ability.make({"display_name": "Deep Winter", "dmg_type": "frost",
				"cost": 25, "damage": 0, "pressure": 0, "delay": 2.5,
				"cooldown": 4, "anim": "attack03", "special": "deep_winter",
				"perfect_id": "", "perfect_text": "",
				"description": "Spread the hold thin: every enemy\ngains Chilled equal to HALF the stacks\non the held enemy, rounded UP.\nHOLDING NOTHING, IT DOES NOTHING."})
		# AXIS: hitting the prisoner WITHOUT opening the cell. The hold is a
		# party-wide +15% damage window that only he can close, and until now
		# nothing of his own could safely strike into it — ICE LANCE IS THE
		# RELEASE, so his best blow against a held enemy ends the hold.
		# SYNERGY: BRITTLE ICE (held enemies are 6% likelier to be crit),
		# WINTER'S TOLL (collects on the hold without releasing it, the same rule
		# from the other side) and KILLING FROST.
		#
		# IT CARRIES NO `special`, THE BV FIVE-OF-NINE PATTERN, AND THAT IS
		# DELIBERATE: `_resolve` sends any ability holding a `special` down
		# `_resolve_special`, which means hand-rolling the blow and losing crits,
		# armor, resists, Break and the parry roll with it. This is an ORDINARY
		# strike with one conditional multiplier, so it keys on `display_name` at
		# the raw-damage block instead and keeps the whole pipeline.
		#
		# VERIFIED AGAINST ICE LANCE AND IT DOES NOT OUTCLASS IT — the arithmetic
		# is in the CB block in CLAUDE.md. Against a Frozen target the Lance
		# lands 55% of Attack and ALWAYS crits (110%+) for 15 BD; this lands 50%
		# at ordinary crit odds for 6 BD. It is cheaper (20 vs 25) and faster
		# (2.0 vs 3.0) on a LONGER cooldown (3 vs 2), and the distinction it is
		# sold on is that it does not open the cell.
		"Cold Iron":
			return Ability.make({"display_name": "Cold Iron", "dmg_type": "frost",
				"cost": 20, "damage": 25, "pressure": 6, "delay": 2.0,
				"cooldown": 3, "anim": "attack02",
				"perfect_id": "", "perfect_text": "Deals {atk:{=@damage*Ability.GRADE_DMG_MULT.perfect}}",
				"description": "{=@damage}% of Attack. Against a FROZEN\ntarget it deals DOUBLE — and it does\nNOT release the hold."})
		# AXIS: TWO PRISONERS ON ONE CHAIN. It does not grant another hold — it
		# gives him a second body that SUFFERS WITH THE FIRST, so everything he
		# does to one happens twice.
		# SYNERGY: KILLING FROST hits both, RIMEBINDING's copied stacks
		# immediately double, RAZOR ICE's three stacks become six across two
		# enemies, WINTER'S TOLL collects on one while the other bleeds. And if
		# both partners reach the freeze threshold THE PAIR FREEZES TOGETHER,
		# which is how a one-hold Cryomancer comes to hold two.
		#
		# THE SECOND TARGET IS A CLICK, AND THE BRIEF'S CONDITIONAL WAS FALSE:
		# §3 said to use a most-Chilled rule "if nothing selects two enemies
		# today". `Ability.choose_two` HAS EXISTED SINCE SHRAPNEL CHARGE and Hex
		# of Ruin uses `choose_three` beside it, so the UI answer already shipped
		# and the player picks both bodies. §3's rule is kept where it actually
		# bites — as the FALLBACK when no second target was chosen, which is the
		# BOT's path (autoplay skips the clicks) and the one-enemy-left path.
		# Without it `_resolve`'s generic fallback picks a RANDOM partner, and a
		# bond is not a card anyone wants aimed at random.
		"Frostbind":
			return Ability.make({"display_name": "Frostbind", "dmg_type": "frost",
				"cost": 25, "damage": 0, "pressure": 0, "delay": 2.5,
				"cooldown": 4, "anim": "attack03", "special": "frostbind",
				"choose_two": true,
				"perfect_id": "", "perfect_text": "",
				"description": "Chain two enemies together for {=Battle.FROSTBIND_TURNS} turns:\nChilled landing on either lands on\nboth, and damage dealt to one is dealt\nto the other at {=Battle.FROSTBIND_SHARE*100}%.\nThe mirrored blow does NOT mirror back.\nIf both reach the threshold, the pair\nFreezes together."})
		# ----- ARCANIST: share the curve, buy it early, make it unanswerable.
		# EVERYTHING HE HAS IS HIS OWN CURVE — nothing shares it, nothing changes
		# its shape, and nothing gets past what a boss's armor and healing do to
		# it.
		#
		# AXIS: the curve ARMS THE PARTY. This is the cross-spec card the pool
		# does not have — at 12 stacks he is at +117%, so allies get +58%:
		# enormous, brief, and it makes a deep Arcanist a party buff rather than
		# a solo act.
		# SYNERGY: SINGULARITY doubles the build rate, so a capstone build shares
		# a far bigger number; CASCADE and CRITICAL MASS get him deep faster; and
		# it pairs with the whole ENTROPY lane — the same stacks killing him now
		# pay three other people.
		#
		# IT READS HIS BONUS LIVE, NOT AT CAST — the status carries no number at
		# all, which is NULL FIELD's own rule and for the same reason: stamping
		# the value here would freeze it at cast time and delete the card's whole
		# axis. If he keeps building during the window the allies' share climbs
		# with him, which is the escalation being SHARED rather than a snapshot
		# being handed out.
		"Resonant Field":
			return Ability.make({"display_name": "Resonant Field", "dmg_type": "arcane",
				"cost": 25, "damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP,
				"cooldown": 4, "anim": "attack01", "special": "resonant_field",
				"perfect_id": "", "perfect_text": "",
				"description": "Tune the others to the storm: for {=Battle.RESONANT_FIELD_TURNS}\nturns every other HERO deals bonus\ndamage equal to HALF the Mage's\ncurrent Resonance bonus.\nIt reads the meter LIVE — keep\nbuilding and the other heroes' share\nclimbs too."})
		# AXIS: the late game bought early, at the cost of the ramp. Below 15 it
		# is a huge jump; above 15 it is a nerf he would never take — so it
		# RESCUES A SLOW START and becomes dead weight in a long fight, which is
		# the right shape for an escalation spec's emergency.
		# SYNERGY: DEATH RAY gates at 8 and TERMINAL VELOCITY clears its cooldown
		# at 15, so this reaches both instantly; NULL FIELD at 15 stacks is 75%
		# mitigation.
		#
		# THE DAMAGE-TAKEN PENALTY ARRIVES WITH THE STACKS — the curve is read
		# live at the strike-target block and knows nothing about how the meter
		# got there — so it is genuinely dangerous rather than free: 15 stacks is
		# +90% damage taken on the spot.
		#
		# FLAGGED: 15 IS THE NUMBER THE DESIGNER TRUSTS LEAST IN THIS BATCH. Too
		# low and it is never worth casting, too high and it skips the spine.
		# SHIPPED TO BE WATCHED IN PLAY; DO NOT PRE-TUNE IT.
		"Threshold":
			return Ability.make({"display_name": "Threshold", "dmg_type": "arcane",
				"cost": 20, "damage": 0, "pressure": 0, "delay": 1.5,
				"cooldown": 5, "anim": "attack01", "special": "threshold",
				"perfect_id": "", "perfect_text": "",
				"description": "Skip the climb: the Mage's Resonance is\nSET to {=Battle.THRESHOLD_STACKS} at once, and the Mage cannot\ngain any more for {=Battle.THRESHOLD_LOCK_TURNS_PERFECT} turns.\nThe damage-taken penalty arrives with\nthe stacks. Above {=Battle.THRESHOLD_STACKS} it takes stacks\nAWAY."})
		# AXIS: the curve made UNANSWERABLE. His scaling damage is still checked
		# by armor, resists and enemy healing, and a boss has all three. At 16
		# stacks this is 160% of Attack THROUGH EVERYTHING, and the heal lock
		# holds while the rest of the party finishes.
		# SYNERGY: ARCANE ECHO repeats it at 30% PER HIT; TERMINAL VELOCITY. It
		# answers the same warband problem BLIGHT THE WELL does from the
		# Occultist's side, so a party holding both locks a healer out entirely.
		#
		# IT CARRIES NO `special` (the BV pattern again): it needs crits, Break,
		# the parry roll and the compounding Resonance multiplier, so it rides
		# the ordinary strike and keys on `display_name` at FOUR rider sites —
		# the raw block (10% per stack), the resist block, the armor block and
		# the post-strike block that lays the lock.
		#
		# ITS BREAK IS FLAT RATHER THAN PER-STACK, DELIBERATELY, which is ARCANE
		# BOLT's own rule: a per-stack Break term is Arcane Cannon's and Magi's
		# Wrath's axis, and duplicating it here is the squaring trap AT exists
		# around, arriving through the Break door.
		#
		# REPORTED, NOT RE-TUNED — §4 ASKED FOR THIS COMPARISON AND THE ANSWER IS
		# NOT THE COMFORTABLE ONE. Death Ray is 150% of Attack flat, so the
		# crossover is EXACTLY 15 STACKS (10 x 15 = 150) and above it Unmaking
		# deals MORE raw damage for 25 less Mana and 2.0 less delay. THRESHOLD,
		# one card above, SETS HIM TO EXACTLY 15. See the CB block in CLAUDE.md.
		"Unmaking":
			return Ability.make({"display_name": "Unmaking", "dmg_type": "arcane",
				"cost": 30, "damage": 10, "pressure": 8, "delay": 3.0,
				"cooldown": 5, "anim": "attack02",
				"perfect_id": "", "perfect_text": "The heal lock holds a 4th turn",
				"description": "Undo it: {=@damage}% of Attack for EVERY\nResonance stack the Mage holds. Its\nresistances and its armor are IGNORED,\nand it cannot be healed for {=Battle.UNMAKING_LOCK_TURNS} turns.\nAt 16 stacks that is 160% of Attack\nthrough everything."})
		# ========== BATCH BU: TRANCHE 2, THE CLERIC NINE ==========
		#
		# ----- HOLY: what else can be reversed. Her pool was Second Wind (undo
		# recent damage) and Rite of Return (prevent a death) — BOTH REACTIVE
		# AND BOTH DEFENSIVE. She had no offence at all, and Mercy was a meter
		# she waited for rather than one she controlled. These three are a third
		# reversal, a way to MAKE Mercy, and her first weapon.
		#
		# AXIS: reversal of expenditure, the one form of undoing she does not
		# have. It is the tranche's cross-spec card — its whole value is
		# measured on somebody else's sheet, and it reads Rage, Mana and Focus
		# alike: a Pyromancer who just emptied himself into Detonation, an
		# Arcanist halved by Arcane Bolt, a Berserker out of Rage before Gut Rip.
		#
		# SECOND CORRECTION TOWARD THE CODE: the brief says it reads "Rage, Mana
		# and Focus alike". THERE ARE ONLY TWO PRIMARY RESOURCES IN THE GAME —
		# `resource_name` is Rage for the Warrior and Mana for the other three
		# classes, decided once in `Classes.hero_config()` with no spec override. FOCUS
		# IS A SECOND RESOURCE (Batch AZ), i.e. a spec meter, so it falls under
		# the rule below rather than beside Rage and Mana. The card's own text
		# says so.
		#
		# THE PRIMARY RESOURCE ONLY, AND THAT IS A RULE RATHER THAN AN
		# OVERSIGHT. Spec meters — Resonance, Mercy, Faith, Focus's converted
		# half — are not resources in this sense: they are earned curves, and
		# handing an Arcanist his curve back for 25 Mana would make one card
		# worth more than the passive it feeds.
		#
		# CORRECTION TOWARD THE CODE, RECORDED RATHER THAN GLOSSED: the brief
		# says nothing in the game restores another hero's resource. THREE
		# THINGS ALREADY DO — War Stomp refuels every ally 10% (20% perfect),
		# Cold Storage (Cryomancer, Deep Freeze row 8) drips the party a share
		# per held prison, and Rally's PERFECT hands its target 15%. What is
		# true is the smaller, more useful claim: nothing is a DEEP,
		# SINGLE-TARGET restore, and nothing exists whose entire payload is the
		# restore. At 30% of one ally's maximum this is three times War Stomp's
		# share aimed at the hero who actually needs it.
		# SYNERGY: it is the only card in the game that reads as a different
		# ability in every party. Beside the Pyromancer it is a second
		# Detonation; beside the Arcanist it buys back the Mana Arcane Bolt
		# spent; beside a Berserker it is 30 Rage toward Gut Rip. On her own
		# sheet it pairs with HEAVENLY AURA and SANCTIFIED, which make every
		# Mercy stack she is not spending on it worth more.
		"Recant":
			return Ability.make({"display_name": "Recant",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 0,
				"delay": 2.0, "cooldown": 4, "anim": "attack02",
				"special": "recant", "target": Ability.Target.ALLY,
				"perfect_id": "", "perfect_text": "",
				"description": "Unspend it: one hero regains {=Battle.RECANT_PCT*100}% of\nthat hero's MAXIMUM Rage or Mana.\nIt reaches the resource that hero casts\nwith — never a spec meter like\nResonance, Mercy, Faith or Focus."})
		# AXIS: martyrdom as an economy. Mercy arrives when somebody crosses
		# below half health, so until now the only way to fill her meter was to
		# let the party be hurt. This is her buying a stack with her own blood,
		# on turn one, at a moment she chooses.
		#
		# A FLAT 3 RATHER THAN A SCALING COUNT, DELIBERATELY. The first draft
		# paid per wounded ally, which in any real fight is her whole meter for
		# one cast — and a meter that fills itself is not a meter.
		#
		# IT MUST NEVER KILL HER: 25% of MAXIMUM, floored at 1 health.
		# SYNERGY: it is the switch that starts her engine on turn one.
		# HEAVENLY AURA pays +12% healing per stack held, ARDOR stops Empower
		# consuming a stack at 3+ (so this single cast turns Ardor ON), MARTYR'S
		# VIGOR raises the ceiling to 8, and SANCTIFIED gives every spend a 35%
		# chance to cost nothing. Without those it is expensive; with them it is
		# the first button she presses.
		"Shared Grief":
			return Ability.make({"display_name": "Shared Grief",
				"dmg_type": "holy", "cost": 20, "damage": 0, "pressure": 0,
				"delay": 2.0, "cooldown": 4, "anim": "hurt",
				"special": "shared_grief",
				"perfect_id": "", "perfect_text": "",
				"description": "Take the wound: lose {=Battle.SHARED_GRIEF_COST_PCT*100}% of the Cleric's\nMAXIMUM health and gain {=Battle.SHARED_GRIEF_MERCY} Mercy,\n+{=Battle.SHARED_GRIEF_PER_WOUNDED} for every OTHER hero already below\nhalf health.\nIt can never take the Cleric below 1."})
		# AXIS: her healing becomes a weapon. This is her ONLY offence and the
		# answer to the turn where nobody is hurt — the turn a healer has
		# nothing to do is the turn she has done her job.
		#
		# IT READS HEALING LANDED, NOT HEALING ATTEMPTED, and that is the clause
		# that would most easily be got wrong. Overheal does not count, or
		# SANCTUM's 60% spill would pay twice: once as the overheal it came from
		# and again as the heal it becomes.
		# SYNERGY: everything that raises her throughput raises this, which is
		# what makes it the Radiance lane's payoff card — TRIAGE (+30% on
		# instant heals), HEAVENLY AURA (+12% per Mercy stack), SANCTUM (the
		# overheal spill) and RADIANT CASCADE (a share of every heal to a second
		# ally) all feed the same two-turn window this reads.
		"Reprisal":
			return Ability.make({"display_name": "Reprisal",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 6,
				"delay": 2.5, "cooldown": 3, "anim": "attack01",
				"special": "reprisal",
				"perfect_id": "", "perfect_text": "{=Battle.REPRISAL_PERFECT_SHARE*100}% of the healing",
				"description": "Answer for the wounded: deal holy damage\nto one enemy equal to {=Battle.REPRISAL_SHARE*100}% of the healing\nthe Cleric has LANDED in the last two\nturns on the turn order.\nOverhealing is not healing — only what\nactually closed a wound counts."})
		# ----- DEVOUT: what else can he place. His pool was Vow of Suffering
		# and Aegis Reversal — BOTH ACT ON SHIELDS ALREADY OUT. He could not put
		# Faith on anyone directly, and nothing in the game read `faith_peak`
		# except the held-value multiplier BI wrote.
		#
		# AXIS: starting the engine without waiting to be hit. Every Faith
		# source he owns is reactive (an absorb) or slow (the ground's drip);
		# this is the one that simply grants it.
		#
		# THE LOWEST-FAITH TARGETING IS A DESIGN DECISION AND MUST NOT BECOME
		# PLAYER-CHOSEN. It points the card at the ally COMMUNION CANNOT REACH —
		# Communion rolls at (15 x their own stacks)%, so the ally on zero is
		# the one it never touches — and it wastes nothing: `faith_stacks` caps
		# at `FAITH_RELEASE`, so a grant to an ally already near it throws the rest away.
		# Aiming at the floor makes the grant worth its full three every time.
		#
		# CORRECTION TOWARD THE CODE, RECORDED RATHER THAN GLOSSED: the brief
		# justifies this with an Apostle release loop — grant 3 to an ally at 4,
		# they release, Apostle leaves them at 5, and every later gain releases
		# again. THAT LOOP CANNOT HAPPEN AND HAS NOT SINCE BATCH BG. Apostle was
		# taken off the release axis there (it is a HELD-value multiplier now)
		# and Binding Oath's remnant went at BH, so `_gain_faith` resets an
		# ally's count to ZERO on every release with no survivor at all. The
		# targeting rule is right; its stated reason was two batches stale.
		# SYNERGY: BLESSED ARE THE FAITHFUL makes the release it walks an ally
		# toward heal 35% of their maximum; COMMUNION spreads on that release,
		# and this feeds it the one ally it cannot roll for; RELIQUARY below
		# cashes the peak this raises. BINDING OATH pays HIM a stack every time
		# an ally releases, so a card that manufactures releases manufactures
		# his own held mitigation too.
		"Ordination":
			return Ability.make({"display_name": "Ordination",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 0,
				"delay": 2.0, "cooldown": 4, "anim": "attack02",
				"special": "ordination",
				"perfect_id": "", "perfect_text": "",
				"description": "Ordain the least of the heroes: grant {=Battle.ORDINATION_FAITH}\nFaith to the other hero holding the\nLEAST. It always finds the floor — never\nthe hero who is nearly there."})
		# AXIS: lending the number his whole kit is built on. Divine Shield
		# absorbs 30% of HIS maximum, Afterglow heals 20% of it, Healing Pulse
		# ticks 8% of it — every one of those spends the figure. THIS IS THE
		# FIRST THING THAT LENDS THE FIGURE ITSELF, and it stacks with a shield
		# rather than duplicating one: a shield is a bucket that empties, this
		# is a bigger bucket.
		#
		# THE DECAY IS THE INTERESTING HALF AND IT IS BUILT TO BE FELT. Current
		# health clamps under the shrinking maximum, so an ally kept topped up
		# loses real health each turn while an ally at half never notices it.
		# It rewards healing them INSIDE the window rather than after it.
		# SYNERGY: UNWAVERING FAITH (+20% his maximum) makes every point of it
		# larger, and so does CONVICTION's own growth as the fight runs.
		# Strongest laid on the ally a WARDEN is already covering, and
		# strongest of all with HEALING PULSE and CONSECRATED GROUND up, because
		# both tick a share into the window before it closes.
		"Fortified Spirit":
			return Ability.make({"display_name": "Fortified Spirit",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 0,
				"delay": 2.0, "cooldown": 4, "anim": "attack02",
				"special": "fortified_spirit", "target": Ability.Target.ALLY,
				"perfect_id": "", "perfect_text": "Opens at {mhp:40}",
				"description": "Lend one hero the Cleric's own bulk:\nthat hero's maximum health rises by 30%\nof the CLERIC'S and that hero is healed\nfor the same. The loan DECAYS by {=Battle.FORTIFIED_SPIRIT_STEP_PCT*100}%\nof the Cleric's maximum health a turn\nover {=Battle.FORTIFIED_SPIRIT_STEPS} turns — health clamps under it."})
		# AXIS: cashing an accumulation nothing else reads. `faith_peak` is the
		# high-water mark BI introduced so the held half of Faith would stop
		# fighting the release; it ratchets and never falls inside a battle, so
		# this grows all fight and pays most to whoever has CARRIED the most
		# faith rather than whoever happens to hold it now.
		#
		# 2.5% PER POINT, NOT 5%. At a peak of five that is 12.5% of the
		# tankiest hero in the party's maximum to EVERY ally — a real party heal
		# without being a second Hymn of Hope.
		# SYNERGY: UNWAVERING FAITH (+20% his maximum) and CONVICTION's growth
		# both enlarge every point of it, and ORDINATION above raises the very
		# peaks it reads. It reads PEAK, not current, so an ally who released
		# down to zero is still paid in full for what they carried — which is
		# the whole reason BI introduced the field.
		"Reliquary":
			return Ability.make({"display_name": "Reliquary",
				"dmg_type": "holy", "cost": 30, "damage": 0, "pressure": 0,
				"delay": 2.5, "cooldown": 5, "anim": "attack03",
				"special": "reliquary",
				"perfect_id": "", "perfect_text": "{=Battle.RELIQUARY_PERFECT_PCT*100}% per point",
				"description": "Open the reliquary: every hero is healed\nfor {=Battle.RELIQUARY_PCT*100}% of the CLERIC'S maximum health\nper point of that hero's PEAK Faith this\nbattle. No release lowers the peak — a\nhero who released down to zero is still\npaid for what that hero carried."})
		# ----- OCCULTIST: what else can be done to a mark. His pool was Blight
		# the Well and Covenant of Ash — BOTH ABOUT WHERE CORRUPTION LANDS. The
		# mark itself was a number and nothing but a number: everything read its
		# depth, nothing moved it, fed it or traded it.
		#
		# AXIS: corruption that works on the enemy's clock rather than on his.
		# One cast buys 8 stacks without another turn spent, which is the only
		# generation in his kit that does not need his attention. Best on a
		# boss, which is exactly where his tenth-stack threshold lives.
		#
		# THE 100% HEAL DOES NOT ROUTE THROUGH THE RUIN LIFESTEAL, which is
		# capped at 40% of the damage dealt whatever the stacks. Different
		# mechanism, different door — if they shared one this would silently pay
		# 40% and nothing would complain. The heal is ON CAST, off the cast's
		# own damage, never per tick.
		# SYNERGY: ENTROPY (Ruin bearers take 20 Break at their turn start) and
		# the per-stack lifesteal both scale with depth, and DEEPER HEX makes
		# each of those 8 stacks +5% damage taken rather than +2%. Cast early on
		# the body the party will still be hitting in four turns.
		"Suffering":
			return Ability.make({"display_name": "Suffering",
				"dmg_type": "shadow", "cost": 25, "damage": 20, "pressure": 8,
				"delay": 2.5, "cooldown": 4, "anim": "attack01",
				"special": "suffering",
				"perfect_id": "", "perfect_text": "{=Battle.SUFFERING_PERFECT_RUIN} Ruin a turn",
				"description": "Open a wound that thinks: {=@damage}% of Attack,\nand the Cleric is healed for ALL of the\ndamage it deals.\nFor {=Battle.SUFFERING_TURNS} turns the enemy gains {=Battle.SUFFERING_RUIN} Ruin at\nthe start of each of ITS turns.\nCast on a BROKEN enemy, the wound runs\ndeeper: 3 Ruin a turn."})
		# AXIS: corruption relocated rather than spent. His worst case is a deep
		# mark on something about to die — twelve stacks of work wasted when the
		# party finishes it. This carries the pile to the boss instead.
		#
		# IT FIRES NO DETONATION AND NO CONSUME PAYOFF IN TRANSIT, on
		# CRYOCLASM's precedent exactly: a move is not a gain, so it does not go
		# through `_gain_ruin` and the threshold cannot arm on stacks that were
		# already earned once.
		# SYNERGY: UNRAVELING (a detonation seeds 4 Ruin in every OTHER enemy)
		# spreads the mark wide and this pulls it back to a point, which is the
		# pairing the card exists for. Beside COVENANT OF ASH the same round
		# trip runs twice. And it is what makes AVATAR OF RUIN's threshold of 5
		# reachable on a boss in a fight that started on trash.
		"Transference":
			return Ability.make({"display_name": "Transference",
				"dmg_type": "shadow", "cost": 20, "damage": 0, "pressure": 0,
				"delay": 2.0, "cooldown": 3, "anim": "attack02",
				"special": "transference",
				"perfect_id": "", "perfect_text": "",
				"description": "Move the whole mark: EVERY Ruin stack on\nthe deepest-marked other enemy travels\nto this one, and {=Battle.TRANSFERENCE_BONUS} more stacks join.\nNothing detonates on the way."})
		# AXIS: the party marks for him. Ruin is his alone; three other heroes
		# swing every turn and contribute nothing to the meter that IS his
		# entire spec. This is the tranche's other cross-spec card and the
		# largest generation increase available to him.
		#
		# ALLY APPLICATIONS COUNT HITS (BR §1), so a three-hit ability applies
		# THREE. The description says so outright because a player will assume
		# per cast.
		#
		# FLAGGED AS POSSIBLY THE STRONGEST CARD IN THE TRANCHE AND SHIPPED TO
		# BE WATCHED RATHER THAN PRE-TUNED. AY §8 had to DOUBLE Ruin generation
		# because trash detonations measured 0.00; four heroes marking instead
		# of one for three turns could overshoot the other way. The designer has
		# taken that call knowingly.
		# SYNERGY: it feeds ENTROPY, the party-wide per-stack lifesteal and
		# NECROSIS (+35% damage from ALL sources on a Ruined target) — so it
		# makes every hero's damage larger, not only his. Cast it before the
		# party's own burst rather than after, and pair it with SUFFERING above
		# so the enemy's clock and the party's both feed one pile.
		"Anointing":
			return Ability.make({"display_name": "Anointing",
				"dmg_type": "shadow", "cost": 30, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 5, "anim": "attack03",
				"special": "anointing",
				"perfect_id": "", "perfect_text": "",
				"description": "Anoint the heroes' blades: for 4 turns\nEVERY hero's attacks apply 1 Ruin.\nIt counts HITS, not casts — a three-hit\nability applies three."})
		# ========== BATCH BV: TRANCHE 2, THE HUNTER NINE ==========
		#
		# FIVE OF THE NINE CARRY NO `special` AT ALL, AND THAT IS A DECISION
		# RATHER THAN AN OMISSION — the BT ARCANE BOLT pattern. `_resolve` sends
		# ANY ability holding a `special` down `_resolve_special`, which means
		# hand-rolling the blow and losing the whole attack pipeline with it:
		# crits, armor, resists, Break, the parry roll, the Focus engine and
		# every talent rider that reads a strike. Crossfire is defined by a CRIT,
		# Calibrating Shot and Trophy Shot are defined by the FOCUS ENGINE, Hunt
		# scales the raw damage, and Loaded Shot rides a landed hit — all five
		# NEED that pipeline, so they key on `display_name` at the ordinary rider
		# sites instead. The four that genuinely do nothing but their own effect
		# (Bloodbond, Savage Sweep, Ghostpack, Preparation) keep a `special`.
		#
		# ----- BEASTMASTER: the partnership protected, widened, and paid back.
		# His pool was Twin Hunt and Call the Wilds — BOTH ABOUT THE COMPANION
		# STRIKING. Nothing protected it, and Loyalty (uncapped, measured
		# reaching 50) DIES WITH IT. These three guard the investment, make it
		# wide, and pay out the rotation the Pack lane spends itself buying.
		#
		# WHAT "HIS COMPANION" RESOLVES TO UNDER THE PACK — DECIDED HERE RATHER
		# THAN BY WHICHEVER `beasts[0]` THE FILE REACHES FIRST, and the general
		# rule is worth more than either card: AN ORDERED ACTION GOES TO ONE
		# COMPANION; THE PASSIVE STRIKE-ALONGSIDE GOES TO ALL OF THEM. The
		# alongside-strike already loops `for cs_b in pack_now` and must, because
		# that is what The Pack's own text promises. An ordered action must not,
		# or the capstone silently doubles every card that names the beast.
		# · BLOODBOND is the exception that proves it: it names no companion at
		#   all. The guard is placed on the BOND, so under The Pack it covers
		#   BOTH and is spent by whichever one first takes a killing blow.
		# · SAVAGE SWEEP picks the HIGHEST-LOYALTY standing companion — The
		#   Pack's own rule ("the deeper bond always keeps its place") read the
		#   other way round, and it puts the 3 Loyalty where the boon curve
		#   compounds hardest. Three strikes whether one companion stands or two.
		# CLOSED IN BATCH BX §3 — TWIN HUNT PICKS THE HIGHEST-LOYALTY COMPANION
		# TOO. BV reported it picking `beasts[0]` by list order and BW left it
		# alone (its tranche changed no existing ability); BX pointed it at the
		# same rule. There is ONE implementation now, `battle._deepest_bond`,
		# shared by both cards — a rule written twice eventually disagrees with
		# itself, which is exactly what happened here across two batches.
		#
		# AXIS: protecting the single largest investment in the game. At 50
		# Loyalty a companion's death is the worst thing that happens to him, and
		# he has no answer at all today. IT IS A PLACED GUARD, NOT A WINDOW —
		# no duration, so it is never wasted on a turn nothing threatened the
		# beast, and it holds until it fires.
		#
		# THE REDIRECTED HALF STILL HITS HIM AND CAN KILL HIM, and the
		# description says so outright. A guard that cannot cost anything is not
		# a decision, it is a free stat.
		# SYNERGY: ANCIENT PACT makes the companion unhealable BY ANY SOURCE, so
		# nothing else in the game can save it — Bloodbond is the only answer a
		# Pact build has. WILD COMMUNION (+12% strike damage per Loyalty stack)
		# and ABSOLUTE DEVOTION (the +35% step) are what make a deep bond worth
		# bleeding for, and STEADFAST BOND softens the meter's loss if it ever
		# does die. It is the card that lets the devotion lane commit.
		"Bloodbond":
			return Ability.make({"display_name": "Bloodbond", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "bloodbond",
				"perfect_id": "", "perfect_text": "",
				"description": "Swear the bond: the next blow that\nwould fell the Hunter's companion is\nREFUSED, and the Hunter takes a QUARTER\nof it instead. It waits until needed,\nand that quarter can kill the Hunter."})
		# AXIS: the partnership made wide. Every companion in the game is
		# single-target and nothing in his kit changes that, so a Beastmaster
		# facing four bodies watches his best damage go into one of them.
		#
		# LOWEST-HEALTH TARGETING, NOT RANDOM, AND THAT IS THE CARD. It is a
		# finisher; a random spread would make it a worse Cinderfall and put it
		# straight into BD §4's "strictly better version of another" bin from the
		# wrong end. It reuses `_lowest_hp`, the same answer Overkill's carry and
		# the beast's own retarget already give.
		# SYNERGY: HERALD (an arriving beast's effects strike two additional
		# targets) and FERAL MOMENTUM (+25% companion damage per different
		# companion summoned) both pay per body hit, so this is the card that
		# gives them three at once. Beside TWIN HUNT from tranche 1 it is the
		# other half of a two-card burst — Twin Hunt for one target, this for the
		# field — and BESTIAL WRATH sharpens all three blows at 1.5x on the wolf.
		"Savage Sweep":
			return Ability.make({"display_name": "Savage Sweep", "cost": 25,
				"damage": 0, "pressure": 0, "delay": 2.5, "cooldown": 4,
				"anim": "attack02", "special": "savage_sweep",
				"perfect_id": "", "perfect_text": "{=Battle.SAVAGE_SWEEP_PERFECT_LOYALTY} Loyalty",
				"description": "Loose the pack down the line: the\nHunter's companion strikes the THREE\nlowest-health enemies, and gains {=Battle.SAVAGE_SWEEP_LOYALTY}\nLoyalty. The sweep lays {=Battle.SAVAGE_SWEEP_BLEED} Bleed\nbuildup on each, ANY companion."})
		# AXIS: what rotating actually buys. FERAL MOMENTUM and MENAGERIE both
		# already reward having cycled, but both are small passive trickles; this
		# is the Pack build's PAYOFF, and it is deliberately near-worthless to a
		# Lone Bond build, which fields one companion and never swaps.
		#
		# EVERY KIND HE HAS SUMMONED THIS BATTLE, STANDING OR NOT — decided
		# rather than inferred, because the two readings differ by a third of the
		# card. Excluding the ones currently standing would make the ability get
		# SMALLER the moment a beast arrived, which is the opposite of what a
		# Pack payoff should feel like; a rotator who has fielded all three gets
		# three ghosts every attack whatever is on the board, and Aper a fourth for
		# one wearing its rune (JZ §3). Lone Bond gets one.
		# IT REUSES `kinds_summoned` (the ledger AY already keeps for Feral
		# Momentum and Menagerie) rather than writing a second one, and it rides
		# `_ghost_hit`, WHICH CREDITS THE HUNTER — BB §4 fixed exactly that site
		# after AY found it booking nothing, and a second uncredited striker
		# would undo the repair.
		# SYNERGY: WILD ROTATION, NO BEAST LEFT, SHARED DEVOTION and INSTINCTIVE
		# ROTATION all exist to make cycling cheap; this is what cycling PAYS.
		# HERALD makes each arrival wider on the way in. It stacks with the
		# GHOST PACK node rather than replacing it — see the changelog.
		"Ghostpack":
			return Ability.make({"display_name": "Ghostpack", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 5,
				"anim": "attack03", "special": "ghostpack",
				"perfect_id": "", "perfect_text": "",
				"description": "Call the whole pack, living and lost:\nfor {=Battle.GHOSTPACK_TURNS} turns EVERY companion the Hunter\nhas summoned this battle strikes\nalongside the Hunter's attacks for {=Battle.GHOSTPACK_SHARE*100}%\nof the Hunter's Attack — including the\nones no longer standing."})
		# ----- SHARPSHOOTER: the multiplier half, the finish, and the field.
		# His pool was Called Volley and Quarry's Mark — BOTH ABOUT GENERATING
		# AND KEEPING FOCUS. Nothing read the half PAST 100, where Focus stops
		# buying crit chance and starts buying crit MULTIPLIER without a ceiling.
		#
		# AXIS: the crit build goes wide. Past 100 Focus his multiplier climbs
		# without limit, so at x3.5 a single crit is already a field event — the
		# deeper his patience, the wider it hits. It is the one card that turns
		# the uncapped half of his meter into board presence rather than a bigger
		# number on one body.
		#
		# ANTI-SYNERGY WITH CONSISTENT AIM, DELIBERATELY AND NAMED: that node
		# trades multiplier for chance, so a Consistent build wants a different
		# card. That is what makes this a BUILD DECISION rather than a strict
		# pick, which is the whole subject of BT's synergy rule.
		# SYNERGY: EXECUTIONER'S EYE (x2.5) and TUNNEL VISION (+100% crit chance
		# on the enemy he has been working) make the crits reliable;
		# FOLLOW-THROUGH (crits cut all cooldowns), RAPID FIRE and SECOND NATURE
		# all multiply how many crits land inside the window. TROPHY SHOT below
		# is its setup card — carry 200 Focus into a fresh enemy with the splash
		# still live.
		"Crossfire":
			return Ability.make({"display_name": "Crossfire", "cost": 25,
				"damage": 30, "pressure": 10, "delay": 2.5, "cooldown": 4,
				"anim": "attack02",
				"perfect_id": "", "perfect_text": "Holds a {=Battle.CROSSFIRE_PERFECT_TURNS}th turn",
				"description": "Set the crossfire: {=@damage}% of Attack, and\nfor {=Battle.CROSSFIRE_TURNS} turns every CRITICAL hit the\nHunter lands also strikes {=Battle.CROSSFIRE_SPLASH_TARGETS} other\nenemies for {=Battle.CROSSFIRE_SHARE*100}% of that crit's damage."})
		# AXIS: patience rewarded for finishing what he started. A fresh enemy
		# pays nothing; one at 20% health pays 8 Focus on top of the ordinary
		# gain — so it accelerates hardest exactly when the target is about to
		# die and clear his meter.
		#
		# IT READS MISSING HEALTH, WHICH IS THE CLAUSE THAT WOULD MOST EASILY BE
		# GOT WRONG: against a full-health target it pays literally nothing, and
		# that zero is the design rather than a failure to fire.
		# SYNERGY: COUP DE GRÂCE reads missing health too and caps its reading at
		# 200 Focus, so this feeds the card that spends it. OVERKILL, MUSCLE
		# MEMORY and UNWAVERING all stack on top of the ordinary gain this
		# arrives beside, and QUARRY'S MARK from tranche 1 doubles that half.
		"Calibrating Shot":
			return Ability.make({"display_name": "Calibrating Shot", "cost": 20,
				"damage": 20, "pressure": 8, "delay": 1.5, "cooldown": 3,
				"anim": "attack01",
				"perfect_id": "", "perfect_text": "{=Battle.CALIBRATING_SHOT_PERFECT_PCT*100}% of missing health",
				"description": "Range the target as the Hunter fires:\n{=@damage}% of Attack, and the Hunter gains\nFocus equal to {=Battle.CALIBRATING_SHOT_PCT*100}% of the target's\nMISSING health.\nA fresh enemy pays nothing."})
		# AXIS: the kill stops costing him. A target dying is the most common
		# event in a fight and it drops him to 50 retained — so the spec whose
		# entire engine is a meter is punished by the thing it is trying to do.
		# THIS IS THE ONLY CARD THAT MAKES FINISHING A KILL GOOD FOR THE METER
		# rather than the event that resets it.
		#
		# THE CLAUSE IS KILL-ONLY. If it does not kill it is an ordinary 35%
		# strike and the ordinary switch rules apply, and the description says
		# so — a conditional card that reads unconditional is a tooltip lying.
		# SYNERGY: OVERKILL already keeps Focus whole on a kill-CHAIN carry, so
		# this is its single-target cousin; holding both means the excess damage
		# carries AND the meter survives. BONECRACKER (+40% vs Broken) and
		# EXPOSED NERVE help it land the kill in the first place. It is the setup
		# card for CROSSFIRE above.
		"Trophy Shot":
			return Ability.make({"display_name": "Trophy Shot", "cost": 25,
				"damage": 35, "pressure": 12, "delay": 2.5, "cooldown": 4,
				"anim": "attack02",
				"perfect_id": "", "perfect_text": "Deals {atk:{=@damage*Ability.GRADE_DMG_MULT.perfect}}",
				"description": "Take the trophy: {=@damage}% of Attack. If\nthis KILLS the target the Hunter's Focus\nis not reduced at all and carries whole\nto the next enemy the Hunter attacks.\nIf it does not kill, it is just a shot."})
		# ----- SURVIVALIST: hold the breadth, cash the breadth, buy a turn.
		# His pool was Choking Smoke and Snare Line — BOTH WIDE, BOTH ONE-SHOT.
		# His engine is breadth and BREADTH DECAYS: Cripple runs out while he is
		# applying Slow, and the count Trapper pays him for quietly shrinks.
		#
		# AXIS: craft as maintenance, on a turn he would have been attacking
		# anyway. Every other answer to decay costs him a whole cast re-applying
		# one status; this refreshes the entire board and still deals damage.
		#
		# TO FULL ORIGINAL DURATION, INCLUDING THE UNCLEANSABLE ONES. It reads
		# the `full_turns` ledger `add_status` keeps rather than a table of
		# defaults, because a talent that lengthened a status lengthened its full
		# value too — and it can only ever LENGTHEN: a re-applied Burn whose
		# running timer already exceeds its original is left alone.
		# SYNERGY: SLOW ACTING (halved tick, doubled duration, uncleansable) and
		# PERFECTED TOXIN both extend; this refreshes all of it at once. CREEPING
		# DEATH already refreshes the poison whenever any status lands — this
		# generalises that node to every affliction on the body. It is what makes
		# CHOKING SMOKE and SNARE LINE, which apply wide and then run down, worth
		# building around, and it holds the count HUNT below is paid on.
		"Loaded Shot":
			return Ability.make({"display_name": "Loaded Shot",
				"dmg_type": "nature", "cost": 20, "damage": 20, "pressure": 8,
				"delay": 2.0, "cooldown": 4, "anim": "attack01",
				"perfect_id": "", "perfect_text": "Also lands {=Battle.LOADED_SHOT_PERFECT_POISON_TURNS} turns of Poison",
				"description": "Reload with the good powder: {=@damage}% of\nAttack, and EVERY affliction on the\ntarget has its duration reset to\nfull — the uncleansable ones too."})
		# AXIS: the count made into a weapon. It reads how many DIFFERENT
		# afflictions stand on the body and nothing else — at four statuses 60%
		# of Attack, at six 90%. The Survivalist's passive has always paid for
		# breadth; this is the first thing that lets him SPEND it.
		#
		# DISTINCT EFFECTS, NEVER STACKS. It shares `_status_count` with
		# Trapper's own +8%-per-status term, so the card and the passive can
		# never disagree about what breadth is — five stacks of Poison is one
		# affliction to both of them.
		# SYNERGY: VULTURE (+60% against 3+ afflictions) and FORCE OF NATURE
		# (Trapper's bonus rises to +20% AND applies to the whole party) read the
		# same quantity, so a breadth build is paid three times on one cast. Its
		# maintenance card is LOADED SHOT above, and PREPARATION below is what
		# buys the extra turn a wide board costs to arm.
		"Hunt":
			return Ability.make({"display_name": "Hunt",
				"dmg_type": "nature", "cost": 25, "damage": 15, "pressure": 10,
				"delay": 2.5, "cooldown": 4, "anim": "attack02",
				"perfect_id": "", "perfect_text": "{atk:{=Ability.GRADE_DMG_MULT.perfect*20}} per affliction",
				"description": "Run the quarry down: {=@damage}% of Attack for\nevery DIFFERENT affliction on the\ntarget. Stacks do not count twice —\nfive Poison stacks are one affliction."})
		# AXIS: AN EXTRA ACTION IS EXTRA BREADTH, for a spec where every status
		# costs a whole cast. It is the first extra-turn mechanic in the game.
		#
		# THREE RULES, DECIDED HERE RATHER THAN BY WHICHEVER BRANCH THE CODE
		# FALLS INTO — all three are in CLAUDE.md and asserted in test_batch_bv:
		# · THE EXTRA TURN IS A FULL TURN AND IT RE-TICKS HIS STATUSES. It is a
		#   normal trip through the initiative loop, so his DoTs bite, his buffs
		#   shorten and his cooldowns tick. Simpler, legible, and the cost is
		#   real without being punishing — ENEMY statuses tick on ENEMY turns, so
		#   the board he just armed is untouched.
		# · IT MUST NOT CHAIN. Casting Preparation ON the extra turn to earn
		#   another is the loop, so the cast is REFUSED while one is pending.
		#   That refusal is load-bearing, not a nicety.
		# · THE DELAY IS WHAT MAKES IT A SETUP CARD rather than "take two turns
		#   now" — cast it, spend the next turn arming something, then
		#   immediately capitalise.
		# SYNERGY: everything of his that costs a turn — COATED BLADES,
		# DISTILLATE, trap placement, DEADFALL NETWORK's three slots. HIT AND RUN
		# grants Elusive whenever he applies a status, so an extra turn is an
		# extra Elusive. And it is the direct setup for LOADED SHOT and HUNT
		# above: refresh the board, then swing at the count.
		"Preparation":
			return Ability.make({"display_name": "Preparation", "cost": 25,
				"damage": 0, "pressure": 0, "delay": 2.0, "cooldown": 5,
				"anim": "attack01", "special": "preparation",
				"perfect_id": "", "perfect_text": "",
				"description": "Ready everything: after the Hunter's NEXT\nturn the Hunter immediately takes ANOTHER\none. It is a full turn — the Hunter's own\nstatuses tick again. The cast refunds\n{=Battle.PREPARATION_MANA} Mana. Only one may be pending."})
		# ========== BATCH CE: TRANCHE 3, THE CLERIC NINE ==========
		#
		# A CONTIGUOUS BLOCK, like CB's and unlike BW's — but the AXIS/SYNERGY
		# check still anchors PER ABILITY, because a shared header must not be
		# able to satisfy all nine at once.
		#
		# ----- HOLY: three cards against the three things Mercy cannot do.
		# HER POOL COMPETES FOR THREE SLOTS, THE TIGHTEST IN THE GAME: her core
		# takes FOUR of the seven (Batch AV gave her Resurrection on purpose),
		# so eight cards fight over three. Every one of these has to earn its
		# place against a stiffer bar than any other spec's.
		#
		# THE GAP ALL THREE ARE AUTHORED AGAINST: MERCY IS ENTIRELY REACTIVE.
		# She gains a stack only when an ally crosses below half health, so her
		# engine is fuelled by the party taking damage — she can play perfectly
		# and be starved. Three consequences, one card each: she cannot MAKE a
		# stack, the CAP wastes what she over-earns, and every Empowered cast
		# TRADES the skill-check bonus for the surge.
		#
		# AXIS: Mercy on her own terms. It pays her on exactly the turns the
		# passive did not, which is what makes it impossible to be simply better
		# than waiting: THE TWO SOURCES ARE MUTUALLY EXCLUSIVE BY CONSTRUCTION.
		# A fall breaks the watch and the passive pays instead; no fall and the
		# watch pays. It can never double up and it can never be nothing on a
		# quiet fight, which is the fight the passive leaves her empty in.
		#
		# BATCH CG §1 — IT PAYS IN TWOS, EVERY SECOND TURN, AND THE SHAPE IS THE
		# POINT RATHER THAN THE RATE. Two Mercy arriving at once CAN OVERFLOW THE
		# CAP, which is the first time two of her own draft cards feed each other:
		# the spill lands in ALMS rather than being thrown away. A drip of one a
		# turn could only ever reach the ceiling one stack at a time and had
		# nothing to hand on.
		#
		# FLAGGED, NOT TUNED: 4 turns on a 4-turn cooldown is 100% UPTIME, where
		# the 3-turn version ran at 75%. Left as the designer chose it; it is a
		# playtest question rather than a batch's.
		#
		# FLAGGED — A LABEL COLLISION THIS BATCH CREATES, ON HER OWN SHEET.
		# `hl_presence` is a HOLY TALENT NODE already named "Divine Presence"
		# (Vigil row 2, the end-of-turn drip to the most wounded ally), so a
		# player building Holy meets both names. Per BR §1 that is a LABEL
		# collision and not a break — a node's name is not an ability name,
		# nothing resolves it, and the two carry different fields
		# (`divine_presence_pct` against this card's `divine_presence` special) —
		# so it SHIPS AS SPECIFIED AND IS RECORDED. It is closer than BP's
		# Precision Strike / Precision Strikes (same spec, and an exact match
		# rather than a plural), and renaming either is one string.
		# SYNERGY: HEAVENLY AURA (+12% healing per stack HELD) is what makes a
		# stack worth carrying rather than spending, so a quiet fight becomes a
		# throughput fight; ARDOR stops Empower consuming a stack at 3+, and
		# three quiet turns is exactly what turns Ardor on; MARTYR'S VIGOR
		# raises the ceiling this can climb to. Beside ALMS below it is the
		# whole answer to the cap: one card fills the meter on the quiet turns
		# and the other catches what will not fit.
		"Divine Presence":
			return Ability.make({"display_name": "Divine Presence",
				"dmg_type": "holy", "cost": 20, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 4, "anim": "attack03",
				"special": "divine_presence",
				"perfect_id": "", "perfect_text": "",
				"description": "Keep the watch: for {=Battle.DIVINE_PRESENCE_TURNS} turns, the Cleric\ngains {=Battle.DIVINE_PRESENCE_MERCY} Mercy at the start of every\nSECOND turn of the Cleric's on which NO\nhero fell below half health. A fall pays\nMercy as usual and breaks that watch."})
		# AXIS: the overflow. Mercy caps at 5 and a bad fight over-earns it; the
		# excess is simply gone. This is the sixth stack going somewhere.
		#
		# A WARD RATHER THAN A HEAL, AND THAT IS THE WHOLE DISTINCTION FROM
		# GRACE (Mercy row 5), which already turns a wasted stack into healing
		# for the ally who earned it. Two effects, one trigger, DIFFERENT
		# SHEETS: Grace pays health that a full bar throws away, this pays a
		# barrier that a full bar keeps. They STACK on the same spill rather
		# than replacing each other, which is what stops this being a strictly
		# better Grace wearing a draft card's clothes (BD §4).
		# SYNERGY: GRACE above all, for that reason. MARTYR'S VIGOR raises the
		# cap and so makes the spill RARER — a real anti-synergy, and the
		# correct one: the two answer the same problem from opposite ends.
		# BLESSED VESTMENTS wards on every heal she lands, so a party wearing
		# both is wearing two layers; and it is at its best in exactly the
		# fights HEAVENLY AURA wants, where she is holding rather than spending.
		"Alms":
			return Ability.make({"display_name": "Alms",
				"dmg_type": "holy", "cost": 20, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 4, "anim": "attack02",
				"special": "alms",
				"perfect_id": "", "perfect_text": "",
				"description": "Give away what will not fit: for {=Battle.ALMS_TURNS}\nturns, every stack of Mercy earned at\nthe CAP — by a hero falling below half\nhealth, or by Divine Presence — instead\nwards the hero who earned it, absorbing\n{=Battle.ALMS_WARD_PCT}% of the Cleric's maximum health."})
		# AXIS: the crossing itself. Her engine is fuelled by allies falling
		# below the window, and every other card of hers is about what to do
		# once one has. This is the one that REFUSES the fall — and it is the
		# only place in her pool where helping an ally starves her own engine.
		#
		# THE LAST CLAUSE IS THE WHOLE CARD AND IS NOT AN EDGE CASE: IF THE ALLY
		# DOES NOT CROSS, SHE EARNS NO MERCY FOR A CROSSING THAT NEVER HAPPENED.
		# It is not a rule written anywhere — it falls out of the absorb landing
		# ABOVE `_check_below_half`, so the generator simply never fires. The
		# guard reads `mercy_threshold` rather than a literal half FOR THAT
		# REASON: GUARDIAN ANGEL moves the Mercy line to 65%, and a ward reading
		# a different line from the generator would make the trade it is sold on
		# false in exactly the build that cares most.
		#
		# ONE-SHOT, NOT A BUCKET. It waits until the blow arrives ("or until it
		# fires"), so a fight in which nobody is threatened does not waste it —
		# and one that never comes costs her only the turn.
		# SYNERGY: GUARDIAN ANGEL widens the window it watches, so it catches
		# the blow earlier and on more of the party's health bar; INTERCESSION
		# and MARTYRDOM answer the LETHAL blow where this answers the one
		# before it, so a party holding all three has three separate nets;
		# UNWAVERING FAITH and any max-health node enlarge the absorb, which is
		# a share of HER bulk rather than the ally's. The deliberate
		# ANTI-SYNERGY is with her own engine — with ALMS and with DIVINE
		# PRESENCE's overflow above, both of which want the crossings this
		# refuses.
		#
		# BATCH CG §1 — IT REPLACES OBSERVANCE IN THIS SLOT, AND THE EMPOWER
		# CARD IS GONE RATHER THAN RETIRED: the "an Empowered cast keeps its
		# perfect bonus for a second Mercy" rule went with it, so an Empowered
		# cast forfeits its perfect exactly as it did before Batch CE.
		"Vespers":
			return Ability.make({"display_name": "Vespers",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 4, "anim": "attack03",
				"special": "vespers", "target": Ability.Target.ALLY,
				"perfect_id": "", "perfect_text": "",
				"description": "Say the evening office over one ally: for\n{=Battle.VESPERS_TURNS} turns, or until it fires, the next\nblow that would take that ally below half\nhealth is absorbed for {=Battle.VESPERS_PCT*100}% of the\nCLERIC'S maximum. No crossing, no Mercy."})
		# ----- DEVOUT: two cards against the asymmetry nobody had exploited,
		# and one shield. FAITH IS PAID ON THE HIGHEST COUNT HELD THIS BATTLE
		# (`faith_peak`, Batch BI), so an early spike is worth exactly as much
		# as a long grind and lasts the whole fight — and both his builders are
		# slow drips (2 a shielded hit, 1 an ally turn on the ground). NOTHING
		# LET HIM BUY ONE. Second gap: his own Faith HOLDS and never releases
		# (BH §2), so the release payout does not exist for him at all.
		#
		# AXIS: buying the meter outright. Both of his builders are slow drips —
		# 2 a shielded hit, 1 an ally turn on the ground — and nothing in the
		# game let him hand a stack over. This is a whole party's worth at once.
		#
		# BATCH CG §2 — IT GRANTS REAL FAITH NOW, NOT A HIGH-WATER MARK. The
		# peak-floor version wrote `faith_peak` and never `faith_stacks`, so the
		# party was paid for a count it never carried and nobody was ever walked
		# toward a release. Two stacks on the bar go through `_gain_faith`, THE
		# ONE DOOR, which is what makes the consequence below real rather than
		# guarded against.
		#
		# AN ALLY WHO REACHES THE CAP WITH THE GRANT RELEASES — healed, the count
		# reset, the Devout paid his share of Mana (HO §0: said against the cap
		# and the grant, never as the two numbers they evaluate to — the card's
		# words are ruled the same way, and they went stale when the threshold
		# moved). THAT IS CORRECT AND INTENDED rather than an edge case to gate
		# out: the peak is untouched by a release (BI §1), so a release costs
		# the ally nothing it was holding and the card is pure upside on a
		# party that has been building.
		# SYNERGY: APOSTLE and FERVOR are multipliers on the held half, so both
		# multiply everything this buys; RELIQUARY reads the peaks these stacks
		# ratchet on their way up and pays 2.5% of his maximum per point;
		# UNWAVERING FAITH enlarges the figure both of those are shares of; and
		# BINDING OATH swears him a stack of his own on every release this
		# triggers, so a party the grant carries to the cap turns one cast into
		# four payouts.
		"Elevation":
			return Ability.make({"display_name": "Elevation",
				"dmg_type": "holy", "cost": 35, "damage": 0, "pressure": 0,
				"delay": 2.5, "cooldown": 5, "anim": "attack03",
				"special": "elevation",
				"perfect_id": "", "perfect_text": "",
				"description": "Raise the heroes up: every hero gains {=Battle.ELEVATION_STACKS}\nstacks of Faith.\nA hero who reaches the cap with it\nRELEASES on the spot — and that hero's\npeak does not fall for it."})
		# AXIS: the payout that does not exist for him. An ally's fifth stack
		# heals them 15% and hands him Mana; HIS count holds at five and never
		# releases, so his Faith pools and buys him nothing beyond the peak it
		# already ratcheted. This is the card that finally spends it.
		#
		# IT IS NOT A RELEASE AND MUST NEVER BECOME ONE. BH §2 took the Devout
		# off the release branch because a releasing Devout puts the FREQUENCY
		# LOOP straight back — his release would heal, grow the principal and
		# roll Communion, which feeds further releases. So this pays its own
		# payout at its own site: no `_conviction_growth`, no Communion roll, no
		# Binding Oath, and it does NOT go through `_gain_faith`.
		#
		# GATED AT THREE, AND THE GATE IS WHAT STOPS IT BEING A SPAM HEAL.
		#
		# BATCH CG §2 — AND IT NOW COSTS THE PEAK. Spending his Faith DROPS HIS
		# HIGH-WATER MARK TO MATCH, which is the point of the change: as CE
		# shipped it he kept the peak, so the payout was free and the only thing
		# the card ever cost was a count that bought him nothing anyway. Now it
		# is burst sustain bought with permanent mitigation and damage for the
		# rest of the fight — 2% mitigation and +1.5% damage a point, multiplied
		# by Apostle and Fervor, surrendered on the spot.
		#
		# THIS IS A DELIBERATE EXCEPTION TO BI §1 AND MUST NOT BE READ AS A
		# REVERSAL OF IT. BI's repair was that HELD VALUE MUST NOT BE COUPLED TO
		# SPEND FREQUENCY — that the meter emptying must not silently cost the
		# mitigation. Here the surrender IS the price, it is named on the card,
		# and it is paid once by one cast rather than by every release in the
		# fight. The passive still never lowers a peak; this one ability does,
		# at its own site.
		# SYNERGY: BINDING OATH swears him a stack every time an ALLY releases,
		# so a party that is releasing is a party rebuilding both the count and
		# the peak this spends; CONSECRATED GROUND drips onto its own caster,
		# which is his other refill; and UNWAVERING FAITH (+20% his maximum)
		# makes every point of the heal larger, because all of it is a share of
		# his own bulk.
		"Blessing of the Faithful":
			return Ability.make({"display_name": "Blessing of the Faithful",
				"dmg_type": "holy", "cost": 20, "damage": 0, "pressure": 0,
				"delay": 2.0, "cooldown": 4, "anim": "attack02",
				"special": "jubilee",
				"perfect_id": "", "perfect_text": "{mhp:{=Battle.BLESSING_OF_THE_FAITHFUL_PERFECT_PCT*100}} per stack",
				"description": "Spend ALL the Cleric's own Faith: per\nstack, the Cleric heals {=Battle.BLESSING_OF_THE_FAITHFUL_PCT*100}% of the\nCleric's maximum health and regains\n{=Battle.BLESSING_OF_THE_FAITHFUL_MANA_PCT*100}% of maximum Mana. Needs {=Battle.JUBILEE_MIN_FAITH} held.\nThe Cleric's PEAK DROPS TO MATCH: the\nmitigation it bought is spent with it."})
		# AXIS: the absorb, which BI §2 measured as the DRY source of the whole
		# engine — 1.5 absorbed hits a battle, against the ground's 9.1 Faith.
		# Conviction builds ONLY on Divine Shield absorbs, so a shield that
		# becomes three shields is three times the trigger.
		#
		# IT IS THE POOL'S ONE SHIELD VARIANT, deliberately, and it is a shield
		# nothing else in the game is: DIVINE SHIELD is a bucket on one ally,
		# UNYIELDING AEGIS re-forms a broken one on THE SAME ally, and AEGIS
		# REVERSAL eats one that was never spent. This one LEAVES — it passes to
		# the ally with the lowest health fraction OTHER than the one it just
		# left, so it cannot bounce in place and it finds the fight.
		# SYNERGY: every Divine Shield rider rides each hop, because each hop is
		# a real Divine Shield — BLESSED BARRIER (absorbs become healing),
		# AFTERGLOW (the breaking shield mends), WARDED ROBES, SACRED COVENANT.
		# UNYIELDING AEGIS is the deliberate ANTI-synergy: a re-formed shield has
		# not broken, so it does not pass, and a player holding both trades hops
		# for depth. BLESSING OF ZEAL doubles the Faith every absorb pays.
		"Mantle":
			return Ability.make({"display_name": "Mantle",
				"dmg_type": "holy", "cost": 25, "damage": 0, "pressure": 0,
				"delay": Ability.BUFF_DELAY_CAP, "cooldown": 4, "anim": "attack03",
				"special": "mantle", "target": Ability.Target.ALLY,
				"perfect_id": "", "perfect_text": "",
				"description": "Lay the mantle: a Divine Shield worth\n{=Battle.MANTLE_PCT*100}% of the Cleric's maximum health —\nand when it BREAKS it passes to the hero\non the lowest health, three times. Every\nhero who holds it builds Faith from it."})
		# ----- OCCULTIST: he is the boss specialist by construction and the
		# boss refuses half his kit. Ruin detonates on every tenth stack and
		# never washes off, so trash dies before the mark matters; meanwhile the
		# whole Madness lane is refused by a boss UNTIL IT IS BROKEN, which
		# makes Break his gate — and his pool held nothing that ground it.
		#
		# AXIS: Break pressure, so the Madness gate is something he OPENS rather
		# than waits for. It is deliberately not a big number of his own: 20
		# Break damage is one Hex of Ruin's worth, and what the card sells is
		# that THE WHOLE PARTY'S Break lands harder for three turns.
		#
		# AN AMPLIFIER RATHER THAN A HIT, BECAUSE THE PARTY IS WHERE THE BREAK
		# IS. A Warden's Threat lane deals 320 Break a battle and the Occultist
		# deals a fraction of that; the lever with leverage is the multiplier,
		# not another cast of his own. CE's READING WAS THAT NOTHING IN THE GAME
		# AMPLIFIED BREAK DAMAGE (the Tyrant's Overheated came at KR) — Hunter's
		# Mark amplifies damage, Ironclad and Bulwark
		# REFUSE Break, Devoutness and Hold the Line CUT it, and the reducers all
		# read a number this one has already raised.
		# SYNERGY: the WARDEN's whole Threat lane, above all — Sundering,
		# Bruising Guard and Shield Slam's 40. On his own sheet, BROKEN WILL
		# (+% Break dealt) and ENTROPY (Ruin bearers take Break at their own turn
		# start) both feed the meter this multiplies, and BEWITCH, MIND FLAY and
		# MASS HYSTERIA are what the open gate is FOR.
		#
		# BATCH CG §3 — THE AMPLIFIER IS 25%, NOT 50%, and everything structural
		# holds: the cast's own Break still lands BEFORE the mark so the card
		# cannot amplify itself, and the amplifier still sits ABOVE the reducers
		# so every defence in the game still answers it.
		"Breaking Darkness":
			return Ability.make({"display_name": "Breaking Darkness",
				"dmg_type": "shadow", "cost": 25, "damage": 0, "pressure": 20,
				"delay": 2.0, "cooldown": 4, "anim": "attack02",
				"special": "breaking_darkness",
				"perfect_id": "", "perfect_text": "Holds {=Battle.BREAKING_DARKNESS_PERFECT_TURNS} turns",
				"description": "Break the dark over it: {=@pressure} Break\ndamage, and for {=Battle.BREAKING_DARKNESS_TURNS} turns EVERY source\nof Break damage lands on it {=Battle.BREAKING_DARKNESS_BD_PCT}%\nharder. EVERY source means allies too: a\nSharpshooter's Fault Line and a\nWarden's Turn the Blade both land\nharder while this holds."})
		# AXIS: the detonation cadence, and the lever nothing pulls. Ruin
		# detonates on every TENTH stack and the stacks SURVIVE the blast, so a
		# deep mark is an accumulation the game never lets him cash. This trades
		# the whole pile for one blow.
		#
		# IT IS A BAD TRADE MOST OF THE TIME AND THAT IS THE DESIGN. The mark he
		# spends is worth +2% damage taken a stack for the rest of the battle
		# (+5% under Deeper Hex) and it is what every later detonation is
		# counted toward; spending twenty stacks buys 160% of Attack now and
		# costs the party 40% more damage on that body for the whole fight. It
		# is the answer to "I need it dead this turn", not a rotation piece.
		#
		# IT SPENDS RATHER THAN DETONATES: it fires no detonation, so Unraveling
		# does not seed, Grim Focus does not deepen it and the party does not
		# feast — and it clears the PRIMER with the pile, or a mark primed at
		# ten would detonate for nothing at its next turn.
		#
		# THE DAMAGE IS PER STACK AND THE BREAK IS FLAT, which is ARCANE BOLT's
		# rule for exactly this reason: Ruin has no ceiling, and a per-stack
		# Break term on an uncapped count is the squaring trap.
		# SYNERGY: TRANSFERENCE gathers every mark on the field onto one body
		# and this cashes it; COVENANT OF ASH doubles what the gathering is worth;
		# ANOINTING makes the party build the pile in the first place; and
		# SUFFERING buys eight stacks with one turn of his. DEEPER HEX is the
		# deliberate ANTI-synergy — it makes holding the pile worth more.
		"Requiem":
			return Ability.make({"display_name": "Requiem",
				"dmg_type": "shadow", "cost": 30, "damage": 0, "pressure": 8,
				"delay": 3.0, "cooldown": 5, "anim": "attack03",
				"special": "requiem", "gated": true,
				"perfect_id": "", "perfect_text": "{atk:{=Battle.REQUIEM_PERFECT_PER_STACK*100}} per stack",
				"description": "Sing it out: CONSUMES every stack of\nRuin on one enemy for {=Battle.REQUIEM_PER_STACK*100}% of Attack\neach, and every hero is healed {=Battle.REQUIEM_HEAL_PCT*100}% of\nthe Cleric's maximum per stack.\nNothing detonates — the mark is spent."})
		# AXIS: the free one, and it is aimed at the half of the game his spec
		# cannot reach. IT IS THE ONLY CARD OF HIS THAT READS NO RUIN AT ALL —
		# no stacks to build, no threshold to reach, no mark to spend — so it is
		# the one that still works in the trash fight that ends on round seven,
		# which is precisely where AX measured 0.00 detonations a battle.
		#
		# BATCH CG §3 — IT IS A MIRROR NOW, NOT A TICK. For its duration the
		# enemy takes shadow damage equal to 50% OF THE DAMAGE IT DEALS, whoever
		# it hits — so its own violence is what bills it rather than a number
		# read off its sheet at the moment it was named.
		#
		# THREE CONSEQUENCES, ALL DELIBERATE:
		#   · IT NO LONGER READS THE TARGET'S `attack` STAT. That property, and
		#     the snapshot rule that came with it, go away — no ability anywhere
		#     reads an enemy's Attack now, and none did before Batch CE.
		#   · IT PAYS NOTHING AGAINST AN ENEMY THAT DOES NOT ATTACK — stunned,
		#     charmed, frozen, holding still. The guaranteed floor a snapshotted
		#     tick gave it is gone. ACCEPTED: what it buys instead is that a
		#     blow which lands on the whole party bills the body that threw it.
		#   · THE BOT'S MARK IS UNCHANGED and still right: the HIGHEST-ATTACK
		#     enemy reflects the most, because it is the one that deals the most.
		# SYNERGY: BLIGHT THE WELL is the other card of his that spends a turn
		# doing nothing visible and pays over the following ones, and both want
		# the same body; DECAY and ENTROPY grind the same enemy's clock; and it
		# is the card to hold when BREAKING DARKNESS has already named the
		# target the party is grinding.
		"Penance":
			return Ability.make({"display_name": "Penance",
				"dmg_type": "shadow", "cost": 25, "damage": 0, "pressure": 0,
				"delay": 2.5, "cooldown": 4, "anim": "attack03",
				"special": "penance",
				"perfect_id": "", "perfect_text": "",
				"description": "Set the penance: for {=Battle.PENANCE_TURNS} turns that enemy\ntakes shadow damage equal to {=Battle.PENANCE_MIRROR*100}% of\nthe damage it deals, whoever it hits."})
		# ========== BATCH CH: TRANCHE 3, THE HUNTER NINE ==========
		#
		# A CONTIGUOUS BLOCK (CB's and CE's shape), but the AXIS/SYNERGY check
		# still anchors PER ABILITY — a shared header must not satisfy all nine.
		#
		# THREE OF THE BRIEF'S NINE NAMES COLLIDED WITH LIVE CONTENT AND ALL
		# THREE MOVED. The brief predicted a crowded vocabulary and said to treat
		# a near-miss as a hit; the sweep came back with worse than near-misses.
		# `Kindred` is a live Beastmaster CAPSTONE (`bm_kindred`, devotion row 8)
		# reading the same Loyalty depth, so the card is SUCCESSION (BW's
		# Vendetta precedent: the node's id is save-bearing and the card was
		# unshipped, so the CARD moves). `Triple Tap` sits one word from TRIPLE
		# SHOT, the same spec's live boss-pool ability and also three strikes on
		# one target, so the card is DRUMFIRE. `Harvest` was not a near-miss at
		# all — see CULL below.
		#
		# ----- BEASTMASTER: keep it, move it, spend it.
		# THE GAP ALL THREE ARE AUTHORED AGAINST: LOYALTY IS THE ONLY RESOURCE IN
		# THE GAME THAT CAN DIE, and until now nothing let him do anything about
		# that except mourn it. BV's three protected the partnership; these three
		# treat the METER as a thing he can carry, move and spend.
		#
		# AXIS: the meter outliving the body it was earned on. Every other
		# Beastmaster card reads a LIVING bond; this one is the only thing in his
		# pool that pays BECAUSE the bond broke.
		# IT IS NOT VENGEANCE AND MUST NEVER BE WRITTEN AS "KEEP THE DEAD BEAST'S
		# BOON" — that is the `bm_vengeance` node, which inherits the BOON (the
		# `_bond_mult` curve plus its own +30%) for the rest of the battle. This
		# carries the METER to the HUNTER as a personal strike-damage buff, which
		# is a different quantity arriving in a different place. A hero holding
		# both gets both, and that stacking is INTENDED — Vengeance keeps the
		# companion's multiplier alive, Last Howl pays the man.
		# SYNERGY: STEADFAST BOND above all (it leaves a share of the meter
		# standing, so the same beast can pay twice), plus NONE LEFT BEHIND and
		# WILD ROTATION — every node that makes a beast's death routine. And it
		# is the deliberate counterpart to BLOODBOND, which spends a card
		# stopping the death this one is paid for.
		"Last Howl":
			return Ability.make({"display_name": "Last Howl", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "last_howl",
				"perfect_id": "", "perfect_text": "",
				"description": "Swear the last howl: for the rest of the\nbattle, every companion that falls\ngives the Hunter +{=Battle.LAST_HOWL_PCT_PER_STACK}% strike damage per\nstack of Loyalty it had earned. That\nLoyalty still breaks."})
		# AXIS: the rotation stops costing the bond. THE PACK's whole lane is
		# named for cycling companions, and BJ measured 0.05 swaps a trash
		# battle — a verb nobody uses. BM removed the TURN cost (Instinctive
		# Rotation); this removes the DEPTH cost, which is the half a hunter
		# actually feels once the meter is uncapped.
		# READ THE PREMISE CAREFULLY, BECAUSE THE BRIEF'S IS HALF STALE AND THE
		# CODE IS RIGHT: a swap has NEVER cost Loyalty (BO §5 corrected exactly
		# this), because the meter lives on the HUNTER's dict per kind and only a
		# DEATH breaks it. So a RETURNING beast already keeps its own depth, and
		# what "starting it at nothing" truly describes is a kind that has never
		# been fielded. This card is what makes the FIRST rotation into a fresh
		# beast cheap, and it is deliberately a no-op when the incoming beast
		# already holds more than half of what is leaving.
		# SYNERGY: WILD ROTATION and QUICK WHISTLE (the two nodes that make him
		# swap often), MENAGERIE (which pays for kinds fielded), and THE PACK
		# itself — under the capstone `_swap_victim` evicts the SHALLOWER bond,
		# so what this carries forward is the smaller of his two meters.
		"Succession":
			return Ability.make({"display_name": "Succession", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "succession",
				"perfect_id": "", "perfect_text": "",
				"description": "For {=Battle.SUCCESSION_TURNS} turns a swap hands on Loyalty:\nthe arriving companion starts with HALF\nthe Loyalty of the one it replaces,\ninstead of whatever it had earned\nbefore. It never lowers a companion's\nLoyalty."})
		# AXIS: the meter as AMMUNITION. Loyalty pays continuously and has no
		# ceiling, so a Beastmaster's only question about it is how deep it can
		# get — never when to cash it. This is the answer, and it is deliberately
		# a BAD trade most of the time: the METER he empties is what every other
		# card of his reads.
		# AND IT READS THAT METER RAW — `0.20 x stacks x Attack`, never
		# `_bond_mult` (Batch EQ §1, corrected here at ER §5). The Pack Bond
		# CURVE is a DIFFERENT reader of the same meter, so a change to the
		# curve does not reach this card at all and a change to the ACCRUAL
		# reaches it in full. DO NOT RESTORE "the curve he empties" — that
		# conflation is the premise EQ corrected, and it is also in
		# `master.html`'s Unleash row, corrected in the same batch.
		# IT IS NOT PRIMAL SURGE, AND THE DISTINCTION IS SHAPE RATHER THAN SIZE
		# (BT's Stabilize/Arcane Bolt rule, through the Hunter door). Primal
		# Surge is a boss-pool card that spends EVERY companion's meter for 15% a
		# stack apiece AND leaves him a lasting +10% damage; it is a pack-wide
		# conversion on a 2-turn cooldown. This is ONE companion, at 20% a stack,
		# carrying BREAK and leaving nothing behind, on a 4-turn cooldown. Deep
		# on one bond it out-bursts the Surge and cracks a meter the Hunter has
		# no other way to crack; across two bonds the Surge pays more and keeps
		# paying. NEITHER DOMINATES, which is the bar BD §4 sets.
		# ITS BREAK IS FLAT AND MUST STAY FLAT: the stack count has no ceiling,
		# and a per-stack Break term on an uncapped meter is the squaring trap
		# Arcane Bolt, Requiem and Pyre Wake each refused from their own side.
		# SYNERGY: ABSOLUTE DEVOTION and ANCIENT PACT (the two nodes that steepen
		# the per-stack curve), UNBROKEN WATCH and SHARED DEVOTION (which fill
		# the meter faster), and LAST HOWL above — spend the bond, then be paid
		# again when the body that carried it falls.
		"Unleash":
			return Ability.make({"display_name": "Unleash", "cost": 25,
				"damage": 0, "pressure": 12, "delay": 2.5, "cooldown": 4,
				"anim": "attack02", "special": "unleash", "gated": true,
				"perfect_id": "", "perfect_text": "{atk:{=Battle.UNLEASH_PERFECT_PCT_PER_STACK*100}} a stack",
				"description": "Cash in the deepest Loyalty: the\ncompanion with the most Loyalty strikes\nimmediately for {=Battle.UNLEASH_PCT_PER_STACK*100}% of the Hunter's\nAttack PER STACK of its Loyalty, with\nBreak damage behind it.\nThat Loyalty resets to zero.\nRequires a companion with Loyalty."})
		# ----- SHARPSHOOTER: the exception, the threshold, the depth.
		# THE GAP ALL THREE ARE AUTHORED AGAINST: his pool reads the meter's
		# FIRST hundred points and nothing else. Focus converts at 100 — every
		# point below buys crit CHANCE, every point above buys crit MULTIPLIER —
		# and before this batch not one card in the game read that threshold.
		#
		# AXIS: pricing the spec's central decision instead of removing it.
		# Switching targets clears Focus, which is the whole cost of his spine;
		# UNWAVERING (the node) pays him for never switching and SPRAY OF ARROWS
		# opts out of the meter entirely. This is the third answer — he may
		# juggle exactly TWO enemies deliberately, and pays a card slot for it.
		# Switching between any other pair still clears normally, so the spine is
		# intact and what he bought is one named exception.
		# SYNERGY: TROPHY SHOT and OVERKILL (the two things that already carry
		# Focus through a kill, so a marked enemy dying costs him nothing at
		# all), QUARRY'S MARK (a second name on a second body — the two marks are
		# separate and stack), and CROSSFIRE, which wants a deep meter aimed at
		# whichever of the two is worth the crit.
		"Reacquire":
			return Ability.make({"display_name": "Reacquire", "cost": 20,
				"damage": 0, "pressure": 0, "delay": 1.5, "cooldown": 4,
				"anim": "attack01", "special": "reacquire",
				"perfect_id": "", "perfect_text": "",
				"description": "Name one enemy for the rest of the\nbattle. Leaving it BANKS the Hunter's\nFocus instead of clearing it, and\nreturning to it gives the banked meter\nback, and 25 Focus on the mark at once.\nSwitching between any two OTHER\ntargets still clears as it always did."})
		# AXIS: the half of his own passive nothing has ever read, and the Break
		# lever his whole CLASS lacks. Two separate reasons, and the second is
		# the one that reaches past this spec: the Hunter has no Break tool
		# anywhere in twelve specs' worth of kit, so a Sharpshooter holding this
		# is the only Hunter who can open a boss's meter for the party.
		# IT READS `focus_convert()` AND NEVER A LITERAL 100. DEEP FOCUS MOVES
		# THE SPLIT POINT DOWN (floor 1), so a card watching a hardcoded hundred
		# would silently stop agreeing with the passive in exactly the build that
		# bought the node — the `mercy_threshold` lesson Vespers already learned.
		# SYNERGY: DEEP FOCUS above all (it lowers the line this watches),
		# UNWAVERING and MUSCLE MEMORY (which get him over it), and it reaches
		# across the roster to the OCCULTIST's BREAKING DARKNESS, which amplifies
		# every source of Break damage in the game — this one included.
		"Fault Line":
			return Ability.make({"display_name": "Fault Line", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "fault_line",
				"perfect_id": "", "perfect_text": "",
				"description": "For {=Battle.FAULT_LINE_TURNS} turns, while the Hunter's Focus\nstands ABOVE the conversion point, every\nattack the Hunter lands also deals\n{=Battle.FAULT_LINE_BD} Break damage."})
		# AXIS: driving an uncapped meter DEEP inside a single turn. Every other
		# way he builds Focus pays once per turn on one mark, so the meter's
		# depth is a function of how many turns he stays — this is the only thing
		# that makes it a function of what he CASTS.
		# IT IS NOT TRIPLE SHOT, AND THE TWO POINT OPPOSITE WAYS. Triple Shot
		# (boss pool) is 18% a shot with every arrow rolling its own critical —
		# it SPENDS a deep meter, and its own description calls itself a crit
		# lottery. This is 14% a shot and each arrow feeds the engine
		# SEPARATELY, so it BUILDS one. Cheaper, softer, and pointed at the other
		# end of the same resource; a Sharpshooter holding both opens with this
		# and closes with that.
		# THE PER-HIT FOCUS IS BR §1'S RULE ARRIVING AT THE FOCUS ENGINE. That
		# engine has been called once per CAST since AZ, so every existing
		# multi-hit ability builds one stack of Focus however many arrows it
		# throws; this is the first ability in the game to count hits there, and
		# it says so in its own text because a player will assume otherwise.
		# SYNERGY: UNWAVERING (its ramp is per-turn, so three hits multiply what
		# the streak already pays), MUSCLE MEMORY, QUARRY'S MARK (which doubles
		# every one of the three), and FAULT LINE above — three counted hits is
		# the fastest way over the line it watches.
		"Drumfire":
			return Ability.make({"display_name": "Drumfire", "cost": 25,
				"damage": 14, "multi_hits": 3, "pressure": 6, "delay": 3.0,
				"anim": "attack02", "cooldown": 3,
				# `perfect_extra_hit` IS LEFT AT ITS DEFAULT (true), UNLIKE TRIPLE
				# SHOT'S, and the two are the reason each other reads the way it
				# does: Triple Shot buys a guaranteed CRIT with its perfect because
				# it is the card that spends the meter, and this buys a fourth
				# ARROW because it is the card that fills one. A fourth arrow is a
				# fourth COUNTED hit, which is the only perfect on this card that
				# is about its own mechanic rather than about damage.
				"perfect_id": "",
				"perfect_text": "A fourth arrow, counted like the rest.",
				"description": "Three arrows at one mark, {=@damage}% of\nAttack each — and EACH ONE counts\nseparately for Focus, where every\nother volley in the game counts once."})
		# ----- SURVIVALIST (`mystic`): draw it, spread it, spend it.
		# THE GAP ALL THREE ARE AUTHORED AGAINST: TRAPPER PAYS FOR BREADTH — +8%
		# damage per DIFFERENT status on the target — and nothing in his kit has
		# ever helped him GET breadth except applying afflictions one at a time,
		# by hand, off his own turns.
		#
		# AXIS: the taunt that builds his own engine. He has no draw of any kind
		# today, and a plain taunt on a 100-Constitution spec would be a Warden
		# card in the wrong tree — the DIFFERENT-STATUS-PER-ATTACKER clause is
		# the whole ability, because it turns being attacked into the breadth his
		# passive promises and nothing has ever delivered.
		# EVERY STATUS IT LAYS IS IN `DEBUFF_IDS`, AND THAT IS LOAD-BEARING
		# RATHER THAN TIDY: Trapper's breadth term counts the curated list ONLY,
		# so a status outside it would apply, log, and read as working while
		# contributing nothing at all to his multiplier — the card would do
		# exactly half of what it says with nothing to announce it.
		# SYNERGY: FORCE OF NATURE and VULTURE (the two nodes paid per different
		# affliction), HUNT and CULL below (both priced on the count), and HIT
		# AND RUN, which grants Elusive every time he applies a status — a card
		# that applies one per incoming attack keeps it up permanently.
		"Stalking Horse":
			return Ability.make({"display_name": "Stalking Horse", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 4,
				"anim": "attack01", "special": "stalking_horse",
				"perfect_id": "", "perfect_text": "",
				"description": "Play the stalking horse for {=Battle.STALKING_HORSE_TURNS} turns:\nenemies are drawn to swing at the HUNTER,\nand every attacker takes a DIFFERENT\naffliction — Poison, then Cripple, then\nSlowed, Exposed, Dazed and Blind."})
		# AXIS: the party feeding his engine. Trapper's breadth term counts
		# statuses from ANY source — his `PROTECTED_CORES` entry says so in as
		# many words — and he is the ONLY spec in the game whose passive an ally
		# can pay into. Nothing has ever exploited that, and this is the card
		# that says it out loud.
		# IT COVERS EVERY HERO, HIMSELF INCLUDED, AND THAT IS ONE RULE RATHER
		# THAN A CARVE-OUT. Excluding him would make the card read as inert on
		# any turn he spent applying his own afflictions, and an invisible
		# special case at a shared door is exactly what this project keeps
		# warning about. What it is SOLD on is still the allies — a Pyromancer's
		# Burn, a Cryomancer's Chilled and an Occultist's whole board become his
		# breadth, on a second body, for free.
		# SYNERGY: any ally who applies statuses in volume — the OCCULTIST above
		# all, then the CRYOMANCER and the PYROMANCER — plus his own QUARTERMASTER
		# (which already puts his poison on his allies' blades) and CULL below,
		# which cashes what this spreads.
		"Downwind":
			return Ability.make({"display_name": "Downwind", "cost": 25,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP, "cooldown": 5,
				"anim": "attack01", "special": "downwind",
				"perfect_id": "", "perfect_text": "",
				"description": "For {=Battle.DOWNWIND_TURNS} turns the wind carries it: every\naffliction any hero lands on an enemy is\ncopied onto a SECOND enemy, preferring\none that does not have it.\nA snare, Vendetta's lock and a Frostbind\nare never copied."})
		# AXIS: spending the breadth. It DELIBERATELY FIGHTS HIS OWN PASSIVE —
		# what Trapper spent the fight building is what this eats — and that
		# tension is the point of the card rather than a cost to be smoothed
		# away.
		# THE BRIEF CALLED THIS ONE HARVEST AND HARVEST IS A LIVE ABILITY, IN THE
		# VERY POOL THIS SPEC DRAWS FROM AT A ZONE BOSS
		# (`SPEC_POOLS["mystic"]`). That is not a label collision to flag:
		# `pool_ability` is keyed on `display_name`, so a second Harvest makes
		# the resolver answer the wrong question — a REAL BREAK by BR §1 — and
		# the MECHANIC duplicated too, which is the Deadfall/Snare Trap failure
		# this batch's own §1 warns about. So the name moved AND the shape did.
		# HOW IT DIFFERS FROM HARVEST, AND NEITHER DOMINATES: Harvest empties ONE
		# enemy for 12% of Attack a status and heals him the same — burst plus
		# sustain, on one body. This empties one enemy and throws the reaping at
		# the WHOLE FIELD for 10% a status apiece, heals nothing, costs more and
		# returns more slowly. On a single target Harvest is strictly better; on
		# a full field this is worth several times as much. It reads
		# `_harvest_yield` — the ONE answer to "what would this reap" — so the
		# two can never disagree about what a sticky poison is worth.
		# ITS BREAK IS ZERO, AND THAT IS A DECISION ON A CARD THAT GENUINELY
		# DEALS DAMAGE: the multiplier is a count of afflictions with no ceiling
		# on it, so a Break term riding that count is the squaring trap from a
		# fourth direction. Pyre Wake is the precedent and the reason is the same.
		# SYNERGY: DOWNWIND above all (it spreads the board this cashes),
		# STALKING HORSE (which builds it off enemy turns), and SLOW ACTING and
		# PERFECTED TOXIN — both make a poison that CANNOT be cleansed, so it
		# stays on the body and is honestly not paid for.
		"Cull":
			return Ability.make({"display_name": "Cull", "dmg_type": "nature",
				"cost": 30, "damage": 0, "pressure": 0, "delay": 3.0,
				"cooldown": 5, "anim": "attack03", "special": "cull",
				"perfect_id": "", "perfect_text": "{atk:{=Battle.CULL_PERFECT_PCT*100}} an affliction",
				"description": "CONSUME every affliction on one enemy:\nEVERY enemy takes {=Battle.CULL_PCT*100}% of Attack in\nnature damage per affliction removed.\nA Poison that cannot be cleansed stays\n— and is not paid for. It strips the\nHunter's own Trapper bonus from that body."})
		# ================== BATCH DO — THE TWENTY-TWO THAT LEFT THE TREES ==================
		#
		# **A TALENT MAY NOT GRANT AN ABILITY.** Twenty-two talent nodes did,
		# and every one of their abilities is authored, working content — so
		# the charter's objection is to WHERE THEY COME FROM, not to what they
		# are, and they move here rather than being deleted.
		#
		# SIXTEEN DEFINITIONS MOVED AND SIX DID NOT. The six `grant_ability`
		# nodes (Divine Plea, Intercession, Sacred Resolve, Bulwark of
		# Fortitude, Mind Flay, Mass Hysteria) named a card defined in
		# `pending_talent_ability` already — outside the tree, which is why
		# they needed no move. The sixteen below carried their whole
		# definition INSIDE the node payload, so removing the payload would
		# have deleted the ability with it: `Talents.granted_ability` reads
		# `LANE_TREES`, and `pool_ability` falls through to it. EIGHT OF THEM
		# ARE NAMED IN `SPEC_POOLS` TODAY, so that fall-through was the only
		# thing making the zone-boss pick resolve at all.
		#
		# THEY WERE VERBATIM. Not one number, `special`, `perfect_id` or line of
		# `description` was re-typed — they were lifted out of the payloads
		# whole, so the draft card and the talent grant cannot have drifted in
		# the move.
		#
		# **BATCH DR §4 BROKE THAT FOR EXACTLY ONE OF THEM, DELIBERATELY, AND
		# THE HEADER SAYS SO RATHER THAN LEAVING THE CLAIM TO ROT.** LUNGE is
		# re-authored below and is no longer its talent grant's twin. The reason
		# is the one DQ measured: it arrived carrying **cooldown 0**, and of 142
		# draft cards only it and Pyroblast repeat every turn, where every
		# cooldown-zero ability in the protected cores is the free basic
		# attack. At the end of a lane the price was the node; in a pool there
		# is no price. The other twenty-one are untouched and still verbatim.
		# **BATCH DU CORRECTED THE COUNT THIS SENTENCE USED TO CARRY.** It said
		# "all twelve", and twelve is the number of INSTANCES across twelve
		# specs — there are only SEVEN distinct names behind them (Strike x3,
		# Quick Shot x3, Smite x2 and the four kit overrides), and Magic Bolt,
		# the one the corpus walk carried before DU §4 applied the overrides,
		# is nobody's live basic attack at all. The claim the sentence is making
		# is true either way; the number was the misleading half.
		# **ONE OTHER TEXT CHANGED AND IT IS A CORRECTION, NOT A DRIFT:**
		# Battle Shout's card promised "+12% ... Lasts 3 turns", which were
		# `battle_shout_node`'s magnitudes — index 1 of `[8, 12, 18]`. Nothing
		# writes that counter now, so the card says what the handler pays.
		# `docs/state.md` has carried that mismatch as an open defect since DM.
		#
		# WHAT A DRAFTED COPY LOSES: the `upgrade` arms. Nine of the
		# twenty-two carried one, and an `upgrade` fires only where a node's
		# grant COLLIDES with an earned copy. No node grants, so no collision
		# happens, so `battle_shout_node`, `lunge_upgraded`, `execute_upgraded`,
		# `hold_line_upgraded`, `rampage_upgraded`, `overcharge_extra`,
		# `intercession_long`, `resolve_extra_turns` and `bulwark_extra_turns`
		# are read-only-zero now. THE FIELDS AND THEIR READ SITES ARE LEFT
		# STANDING: every one of them reads a BASE beside it, deleting a
		# branch is deleting a mechanic, and two are already in `runes.gd`'s
		# coercion list against the day a rune writes them.
		"Battle Shout":
			return Ability.make({"display_name": "Battle Shout", "cost": 15,
				"special": "battle_shout", "delay": 1.5, "anim": "attack03", "cooldown": 2,
				"perfect_id": "", "perfect_text": "",
				"description": "A roar every hero answers: +8%\ndamage, plus 1% per 20 Bleed buildup\non the warband. Lasts 2 turns.\nRefunds 5 Rage."})
		"Rampage":
			return Ability.make({"display_name": "Rampage", "cost": 40,
				"damage": 20, "pressure": 10, "multi_hits": 3, "bleed_build": 10,
				"delay": 4.0, "anim": "attack01", "cooldown": 4,
				"perfect_extra_hit": false,
				"perfect_id": "", "perfect_text": "",
				"description": "Three brutal strikes, each building\n{=@bleed_build} Bleed. If the target dies, Rampage\nimmediately recasts on another enemy."})
		# BATCH DR §4 — RE-AUTHORED ONTO **BREAK**, AND IT IS THE SHARPEST GAP
		# IN THE POOL. He has an entire BREAKER lane built around a Break window
		# — Punishment, Off Balance, Guard Breaker, Overpressure and No Quarter
		# all live inside it, and SEVER's own cooldown clears against a Broken
		# target so the window can be swung through — and **not one card in his
		# draft pool opened it.** SHATTERPOINT does, and Shatterpoint is a
		# `SPEC_POOLS` boss pick rather than a draft card, so the lane depended
		# on an offer he may never see.
		#
		# TWO CHANGES AND NOTHING ELSE MOVED.
		# · **COOLDOWN 0 -> 3.** This is the whole reason DQ named this card:
		#   a repeatable draft card is a talent grant that never paid for its
		#   node. A Break-window opener with no cooldown is also the shape that
		#   never lets the window close.
		# · **THE STANCE BRANCH IS DEPTH OR BREADTH**, on top of the wound it
		#   already left. From the front foot he commits and all the Break goes
		#   into one guard; from the back foot he does not overreach, so the
		#   thrust takes less off the one in front and leaves the WHOLE LINE off
		#   balance. That is the spec's own signature — the same blade, two
		#   intentions — applied to the one lane no card served.
		#
		# ITS DAMAGE CAME DOWN 35 -> 30 because it is a Break card now and not a
		# damage card, and **SHATTERPOINT KEEPS ITS TITLE**: 40 Break in one
		# blow against this card's 35 in Aggressive, so the boss pick is still
		# "his heaviest Break blow" and its own text stays true.
		#
		# IT IS AN ORDINARY ATTACK AND MUST STAY ONE. A `special` would
		# hand-roll the blow and lose the crit, the armour read, the Break, the
		# parry roll, Overwhelm, Off Balance and Whetstone — BT's Arcane Bolt
		# rule. Both riders live where the wound rider already lives, in the
		# strike pipeline, and both read `_eff_stance` so a FEIGNED GUARD
		# changes which one fires exactly as it changes Precision Strike's.
		#
		# AXIS: the committed thrust, and the guard decides where the Break
		# lands — depth into one guard, or breadth across the whole line. It is
		# the card that OPENS the Breaker lane's window, which nothing in his
		# pool did.
		#
		# SYNERGY: SUNDER GUARD is the deliberate partner and not a duplicate —
		# that node re-points GUARD CHANGE into a field-wide Break blow, this is
		# a STRIKE whose recovery spreads a smaller one, and a Breaker build
		# holding both is the build working. OVERPRESSURE turns the overflow on
		# an already-deep meter into damage, and OFF BALANCE pays on the Exposed
		# and Crippled this leaves as well as on the Broken it makes.
		"Lunge":
			return Ability.make({"display_name": "Lunge", "cost": 25,
				"damage": 30, "pressure": 20, "delay": 3.5, "anim": "attack02",
				"cooldown": 3, "resource_gain": 10,
				"perfect_id": "", "perfect_text": "Initiative cost 3.0 instead",
				"description": "A committed thrust, and the stance\ndecides where the Break damage lands.\nAGGRESSIVE: +{=Battle.LUNGE_DEPTH_BD} more Break damage into\nthat one enemy, and it leaves the target\nExposed.\nDEFENSIVE: {=Battle.LUNGE_BREADTH_BD} Break damage to EVERY\nother enemy, and the target is Crippled.\n3 turns either way.\nBuilds {=@resource_gain} Rage."})
		"Execute":
			return Ability.make({"display_name": "Execute", "cost": 30,
				"damage": 55, "pressure": 50, "delay": 2.0, "anim": "attack03",
				"cooldown": 3,
				"perfect_id": "", "perfect_text": "Guaranteed critical strike",
				"description": "End the target. Only usable against targets\nbelow 20% health — or Broken ones."})
		"Hold the Line":
			return Ability.make({"display_name": "Hold the Line", "cost": 30,
				"special": "hold_the_line", "delay": 3.0, "anim": "attack03",
				"cooldown": 6,
				"perfect_id": "", "perfect_text": "",
				"description": "Embolden every ally: 50% less Break\ndamage for 2 turns, and no ally can die\nfor 2 turns. Refunds 5 Rage."})
		"Backdraft":
			return Ability.make({"display_name": "Backdraft", "cost": 20,
				"special": "backdraft", "delay": 2.0, "anim": "attack03", "cooldown": 3,
				"perfect_id": "", "perfect_text": "",
				"description": "Feed the fire air: every Burning enemy\ngains 2 more turns of Burn. It starts\nno fires — it only deepens the ones\nalready lit."})
		"Immolate":
			return Ability.make({"display_name": "Immolate", "cost": 15,
				"special": "immolate", "delay": Ability.BUFF_DELAY_CAP,
				"anim": "attack03", "cooldown": 2,
				"perfect_id": "", "perfect_text": "",
				"description": "Wrap the Mage in it: for 4 turns the\nMage takes {=Battle.IMMOLATE_CUT*100}% LESS damage, and\nwhatever strikes the Mage is set\nBurning for 3 turns."})
		"Pyroblast":
			return Ability.make({"display_name": "Pyroblast", "cost": 45,
				"dmg_type": "fire", "damage": 55, "pressure": 25, "delay": 6.0,
				"anim": "attack03", "cooldown": 0,
				"perfect_id": "", "perfect_text": "",
				"description": "The long cast: {=@damage}% of Attack in fire,\nand HALF AGAIN against a target that\nis already Burning. It consumes\nnothing."})
		"Firestorm":
			return Ability.make({"display_name": "Firestorm", "cost": 30,
				"dmg_type": "fire", "damage": 12, "pressure": 8, "random_hits": 6,
				"perfect_extra_hit": false, "delay": 3.5, "anim": "attack03", "cooldown": 4,
				"applies_status": {"id": "burn", "turns": 2},
				"perfect_id": "", "perfect_text": "Every enemy takes an even share.",
				"description": "The sky ignites: 6-8 bolts rake random\nenemies for {=@damage}% of Attack, each one\nsetting its victim Burning for {=@applies_status.turns} turns\nper bolt — repeats stack."})
		"Phoenix Rebirth":
			return Ability.make({"display_name": "Phoenix Rebirth", "cost": 0,
				"special": "phoenix", "delay": 2.0, "anim": "attack03", "cooldown": 4,
				"perfect_id": "", "perfect_text": "",
				"description": "Burn the Mage's own life for fuel: pay\n15% of the Mage's current health and\nthe Mage's Mana returns to FULL."})
		"Rime":
			return Ability.make({"display_name": "Rime", "cost": 25,
				"special": "rime", "delay": 3.0, "anim": "attack02", "cooldown": 3,
				"perfect_id": "", "perfect_text": "",
				"description": "Frost takes root: Frostbites the\ntarget — 50% less healing received,\nfor 2 turns. For 4 turns, every stack\nof Chilled this enemy gains also\nchills one other random enemy."})
		"Glacial Prison":
			return Ability.make({"display_name": "Glacial Prison", "cost": 25,
				"special": "glacial_prison", "delay": 2.5, "anim": "attack03", "cooldown": 4,
				"perfect_id": "", "perfect_text": "",
				"description": "The air closes like a fist: the target\nis Frozen OUTRIGHT, whatever its\nChilled stacks — and HELD while a\nCryomancer stands. Bosses still resist\nuntil Broken."})
		"Cryoclasm":
			return Ability.make({"display_name": "Cryoclasm", "cost": 20,
				"special": "cryoclasm", "delay": 2.0, "anim": "attack02", "cooldown": 3,
				"perfect_id": "", "perfect_text": "",
				"description": "The hold and the cold inside it are\ntorn loose and driven onto a DIFFERENT\nenemy, without being spent: it is not a\nrelease. A boss that is not Broken\nrefuses the ice, and the hold is lost."})
		"Shatter":
			return Ability.make({"display_name": "Shatter", "cost": 30,
				"dmg_type": "frost", "damage": 10, "pressure": 10, "aoe": true,
				"delay": 4.0, "anim": "attack03", "cooldown": 5,
				"perfect_id": "", "perfect_text": "Cooldown becomes 4 instead",
				"description": "Every hold breaks at once: each held\nenemy takes {=@damage}% of Attack PER TURN it\nspent held (max {=Battle.SHATTER_TURN_CAP}), and is\nreleased."})
		"Overcharge":
			return Ability.make({"display_name": "Overcharge", "cost": 20,
				"special": "overcharge", "delay": 1.5, "anim": "attack02", "cooldown": 5,
				"perfect_id": "", "perfect_text": "",
				"description": "Feed the storm on itself: gain\nResonance equal to the FULL stacks the\nMage already holds. Once per battle."})
		"Magi's Wrath":
			return Ability.make({"display_name": "Magi's Wrath", "cost": 30,
				"dmg_type": "arcane", "damage": 15, "pressure": 0, "aoe": true,
				"delay": 4.0, "anim": "attack03", "cooldown": 4, "recoil_base": 0.15,
				"perfect_id": "", "perfect_text": "Costs 3.5 initiative instead",
				"description": "The storm unchained: rakes the whole\nenemy team for {=@damage}% of Attack.\nAn Arcanist deals 2.5 Break damage per\nResonance stack. The Mage takes\n{=@recoil_base*100}% of the damage dealt, -3% per\nenemy hit."})
		# ========== BATCH DS: THE HUNTER SIX ==========
		#
		# TWO PER SPEC, EVERY ONE READING ITS OWN ENGINE. See the header on
		# `SPEC_DRAFT_POOLS["beastmaster"]` for the finding these answer.
		#
		# **FOUR OF THE SIX STATE NO PERFECT, AND THAT IS THE CRITERION RATHER
		# THAN AN OMISSION.** `Ability.runs_skill_check()` gives a bar to an
		# ability with damage, Break damage or healing, to a GATED one, and to
		# the named `DAMAGE_SPECIALS`/`HEAL_SPECIALS`; BEAR THE BRUNT, BRING IT
		# DOWN, DUG IN and THICK HIDE are none of those, so they run no bar and
		# `test_batch_bo` §5's biconditional requires an EMPTY `perfect_text`.
		# It is the rule every pure buff in these three pools already follows —
		# Bloodbond, Ghostpack, Last Howl, Succession, Stalking Horse, Downwind,
		# Fault Line, Reacquire and Quarry's Mark all state none. **SALVE keeps
		# its Perfect by being added to `HEAL_SPECIALS`**, which is honest and
		# is RENEWAL's precedent: its heal rides a status it applies, and that
		# list is the answer to "is this card a heal". **HEADS DOWN keeps its
		# Perfect for free**, because it deals damage.
		#
		# FOUR OF THE SIX CARRY A `special` AND TWO DO NOT, on the BV rule this
		# file already states: `_resolve` sends anything holding a `special`
		# down `_resolve_special`, which hand-rolls the blow and loses the whole
		# attack pipeline with it. HEADS DOWN is an ordinary attack with a
		# status rider, so it keys on `display_name` at the rider site and keeps
		# its crit, armour read, parry roll and Break — Crossfire's shape
		# exactly. The other five do nothing but their own effect.
		#
		# ----- BEASTMASTER: the bond, pointed back at the hunter and outward
		# at the party.
		#
		# AXIS: MIT-SELF — absent from all twenty-four Hunter spec cards.
		# SYNERGY: BLOODBOND, deliberately and exactly inverted. That card
		# refuses the blow that would fell the COMPANION and moves a quarter
		# onto the hunter, where it can kill him; this refuses the blow that
		# would fell the HUNTER and moves the whole of it onto the companion,
		# where it can kill the beast. Same placed-guard shape, same battle-long
		# duration, same "it waits until it is needed", opposite direction — and
		# the pair is meant to read as opposites on the draft screen. It also
		# pays off THE PACK (a second body to spend) and STEADFAST BOND.
		#
		# THE DEEPEST BOND TAKES IT, which is Unleash's own answer to "which
		# companion" rather than a new one — an ORDERED action goes to one
		# companion, and this file's BV header settles that for every card that
		# names the beast.
		"Bear the Brunt":
			return Ability.make({"display_name": "Bear the Brunt", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP,
				"cooldown": 4, "anim": "attack01", "special": "bear_brunt",
				"perfect_id": "", "perfect_text": "",
				"description": "Put the companion between the Hunter\nand it: the next blow that would fell\nthe HUNTER is REFUSED, and the companion\nwith the most Loyalty takes all of it\ninstead.\nIt waits until it is needed — and what\nit takes can kill the companion."})
		# AXIS: AMP-TEAM — absent from all twenty-four, and the answer to an
		# 8-of-8 engine binding: it makes the other three heroes care what the
		# Loyalty meter reads.
		# SYNERGY: every Loyalty builder in the tree — STEADFAST BOND, ABSOLUTE
		# DEVOTION and WILD ROTATION — because the number is snapshot from the
		# deepest bond AT CAST. It is the card that gives the Pack lane an
		# outward payout, beside UNLEASH, which is the inward one: Unleash
		# SPENDS the meter for one huge blow, this SPENDS NOTHING and rents the
		# meter to the party for four turns. Holding both is a real decision
		# about which way a deep bond cashes out.
		"Bring It Down":
			return Ability.make({"display_name": "Bring It Down", "cost": 25,
				"damage": 0, "pressure": 0, "delay": 2.0, "cooldown": 5,
				"anim": "attack01", "special": "bring_it_down",
				"perfect_id": "", "perfect_text": "",
				"description": "Call the kill: for {=Battle.BRING_IT_DOWN_TURNS} turns EVERY hero\ndeals {=Battle.BRING_IT_DOWN_PER}% more damage per stack of\nLoyalty on the companion with the most\nLoyalty, up to +{=Battle.BRING_IT_DOWN_CAP}%. Loyalty is read at\nthe cast, not spent."})
		# ----- SHARPSHOOTER: the meter as armour, and the marksman dictating
		# what an enemy is allowed to bring.
		#
		# AXIS: MIT-SELF. NOT EVASION, AND THAT IS DELIBERATE — Camouflage's own
		# header reserves evasion as the CLASS's defensive shape "so it never
		# overlaps the Mage's Barrier or the Warden's Block", and Ghillie Suit
		# already stacks with it. A third copy would have been the same card a
		# third time.
		# SYNERGY: THE FOCUS METER ITSELF, read LIVE at the blow rather than
		# snapshot. The deeper he has committed the harder he is to put down,
		# and a target switch that breaks the meter takes his defence with it —
		# so this card makes the spec's existing cost REAL instead of adding a
		# new one. It is the reason to hold REACQUIRE and TROPHY SHOT, the two
		# cards that keep the meter across a switch, and it is at its worst on
		# the turn he arrives at a fresh mark.
		"Dug In":
			return Ability.make({"display_name": "Dug In", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP,
				"cooldown": 4, "anim": "attack01", "special": "dug_in",
				"perfect_id": "", "perfect_text": "",
				"description": "Set the Hunter's feet: for {=Battle.DUG_IN_TURNS} turns the\nHunter takes less damage — a QUARTER of\nwhatever Focus stands when the blow\nlands, up to {=Battle.DUG_IN_CAP}% less.\nSwitching targets breaks the cover."})
		# AXIS: CTRL, which his pool did not have. It is a genuinely new control
		# in the project: NOTHING silences an ability today, and it is written
		# as a downgrade rather than a lost turn precisely so it is not a fourth
		# Stun beside Bola, Deadfall and Pommel Strike.
		# SYNERGY: DUG IN, by construction — blunt what it can bring, then set
		# your feet. It is also the answer to a wind-up: an enemy that cannot
		# reach its ability cannot open the charge that DUG IN would have to eat.
		# The status is in `DEBUFF_IDS`, so it counts toward a SURVIVALIST'S
		# TRAPPER breadth in the same party and a mender can cleanse it.
		"Heads Down":
			return Ability.make({"display_name": "Heads Down", "cost": 25,
				"damage": 20, "pressure": 8, "delay": 2.0, "cooldown": 4,
				"anim": "attack02",
				"perfect_id": "", "perfect_text": "Holds a {=Battle.HEADS_DOWN_PERFECT_TURNS}th turn",
				"description": "Keep the target pinned: {=@damage}% of Attack,\nand for {=Battle.HEADS_DOWN_TURNS} turns that enemy can bring\nNOTHING but its basic attack to bear.\nIt still acts — it simply cannot\nreach for anything better."})
		# ----- SURVIVALIST: the affliction board, read as defence and as
		# sustain. Both are the same measurement the Trapper already runs.
		#
		# AXIS: MIT-SELF. His passive pays him 25% Poison on any attacker and
		# STALKING HORSE pulls the field onto him, and until now NOTHING in his
		# kit or his pool supported being in the fray at all.
		# SYNERGY: STALKING HORSE above everything — that card puts a DIFFERENT
		# affliction on every attacker in turn, which is precisely the number
		# this one reads, so the two compound by construction. Also VULTURE (the
		# +60% at three-plus) and FORCE OF NATURE, which read the same breadth
		# on the way out; this is the first card that reads it on the way in.
		"Thick Hide":
			return Ability.make({"display_name": "Thick Hide", "cost": 20,
				"damage": 0, "pressure": 0, "delay": Ability.BUFF_DELAY_CAP,
				"cooldown": 4, "anim": "attack01", "special": "thick_hide",
				"perfect_id": "", "perfect_text": "",
				"description": "Toughened by the Hunter's own trade: for\n{=Battle.THICK_HIDE_TURNS} turns the Hunter takes {=Battle.THICK_HIDE_PER}% less\ndamage for every DIFFERENT affliction\nstanding on whoever is striking the\nHunter, up to {=Battle.THICK_HIDE_CAP}%."})
		# AXIS: HEAL — absent from all twenty-four, and the axis the whole class
		# was shortest of. `Field Dressing`'s claim to be "the only self-heal a
		# Hunter can get" was ALREADY FALSE before this card (Harvest heals, and
		# it sits in his own boss pool); this
		# batch corrects that sentence rather than adding a second wrong one.
		# SYNERGY: HARVEST, as its deliberate inverse — Harvest CONSUMES the
		# whole board for one burst and strips his own Trapper bonus doing it,
		# this one takes a smaller drink every turn and leaves every affliction
		# standing, so the board keeps paying VULTURE, HUNT and CULL. Holding
		# both is the decision "cash out now or drink from it". CHOKING SMOKE
		# and DOWNWIND are what make the board wide enough to be worth drinking.
		"Salve":
			return Ability.make({"display_name": "Salve", "cost": 25,
				"damage": 0, "pressure": 0, "delay": 2.0, "cooldown": 5,
				"anim": "attack01", "special": "salve",
				"perfect_id": "", "perfect_text": "Holds a 4th turn",
				"description": "Distil what the Hunter has been laying:\nfor {=Battle.SALVE_TURNS} turns the Hunter heals {=Battle.SALVE_PER}% of\nmaximum health at the start of the\nHunter's turn for every DIFFERENT\naffliction standing on the enemies, up\nto {=Battle.SALVE_CAP}%. Nothing is consumed."})
	return null


# ---------- the vault, unsealed ----------
#
# Abilities that left a kit but never left the code: every one of these still
# has its `special` handler in battle.gd. FIVE could NOT come back, because
# their machinery went with them: Pyroblast, Flame Surge, Frost Bolt, Death
# Ray and Mend Wounds were prose in a comment, not code, and reviving them
# would have meant AUTHORING them. BATCH AR AUTHORED PYROBLAST — it is a plain
# damage ability plus one conditional in the existing damage block, which is
# why it needed no subsystem; the other four are still prose. Three of the ten
# below (Mana Shield, Arcane Surge, Reality Fracture) kept their full dicts in
# the vault comments and came back verbatim; the other seven needed a
# cost/cooldown/initiative wrapper around effects the handler already defines
# exactly, and THOSE NUMBERS ARE AH's.
#
# **BATCH DY §1/§2 — "THEY RETURN AS EARNABLE PICKS WITHOUT A LINE OF NEW
# MECHANICS" WAS THIS HEADER'S PLAN FOR EIGHTEEN BATCHES AND IT IS HISTORY
# NOW: ALL TEN HAVE RETURNED.** Seven of them were listed only in
# `CLASS_POOLS`, whose one exit AN §4 closed, so "returnable" quietly meant
# "unreachable" — and DK, DL and DM each spent measured engineering on one of
# them anyway. DY re-homed those seven into live pools (five draft, two boss),
# `CLASS_POOLS` was deleted behind them, and the promise cost exactly what it
# said: not a line of new mechanics. Retaliation, Ashes of Al'ar and Umbral
# Sigil had already gone to `SPEC_POOLS` in earlier batches.
#
# **THE FUNCTION IS KEPT AND IT IS NOT A HOLDING PEN ANY MORE — IT IS A
# SINGLE-SOURCE DEFINITION TABLE.** `pool_ability()` resolves through it, so
# these ten defs are the ONE copy of ten live cards; a second copy in a pool
# would be the drift this whole resolver exists to prevent. **A NEW ENTRY HERE
# IS OWED A POOL IN THE SAME BATCH.** An ability defined here and named in no
# pool is reachable by nothing, which is the state that cost this project
# eighteen batches of silent audit.
static func vault_ability(display_name: String) -> Ability:
	match display_name:
		# BATCH DM §1 — THE DK COMMENT THAT STOOD HERE DESCRIBED A STATE DL
		# ENDED, AND IT IS REPLACED RATHER THAN APPENDED TO. It said the Pressure
		# half was "a separate question ... deliberately not answered here" and
		# pointed at `docs/state.md` for the owed item. DL §1 answered it: the
		# Pressure walk reads `_hero_side()` and a beast sheds the 30. **A REASON
		# RECORDED BESIDE A DECISION IS A GOOD PRACTICE THAT CREATES A NEW PLACE
		# TO BE WRONG** — DL wrote that sentence about DK's `max_resource` slip
		# and this is the same file's second instance of it.
		#
		# WHAT IS TRUE NOW: the card carries BOTH words in one sentence. Every
		# ALLY sheds 30 Pressure (a companion has a Break meter); every other
		# HERO regains 30% of their resource (a companion has no bar —
		# `resource_name` is "", and `max_resource` is `unit.gd`'s default 100,
		# never overridden at the summon, so the NAME guard is the only thing
		# refusing it). Both clauses are pinned by their own read lines in
		# `check_dl` §1 and measured live in §2 and §4.
		"Rallying Shout":
			return Ability.make({"display_name": "Rallying Shout", "cost": 25,
				"special": "rally", "delay": 2.5, "anim": "attack03", "cooldown": 3,
				"perfect_id": "", "perfect_text": "",
				"description": "Raise the line: every ally's Break meter\nfalls by 30, and every other hero\nregains 30% of resource."})
		"Retaliation":
			return Ability.make({"display_name": "Retaliation", "cost": 20,
				"special": "retaliate", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack01", "cooldown": 3,
				"perfect_id": "", "perfect_text": "",
				"description": "For 4 turns every attacker whose blow\nlands is answered with a basic attack."})
		"Mana Shield":
			return Ability.make({"display_name": "Mana Shield", "cooldown": 3,
				"cost": 15, "special": "mana_shield", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack03",
				"perfect_id": "", "perfect_text": "",
				"description": "For 3 turns, the Mage regains Mana\nequal to 50% of the health damage of\neach hit the Mage takes."})
		# BATCH BB §6 — ASHES OF AL'AR GETS A HOME, AND IT NEEDED A WRAPPER.
		# The batch brief calls this "one array entry"; IT IS NOT, and the
		# difference is worth stating rather than quietly absorbing. Ashes of
		# Al'ar has never been an Ability — it was a Pyromancer TALENT, a passive
		# guard in `unit.take_hit` / `unit.take_tick_damage`, and AR removed the
		# node with every other defensive option in that spec. A POOL entry has
		# to resolve through `pool_ability` to an Ability, so putting the
		# self-revive Mage-wide meant authoring the cast that arms it. (BB put
		# it in `CLASS_POOLS["mage"]` as well as in all three Mage boss pools;
		# DY §3 deleted that dict and the three boss entries are what carry it.)
		#
		# THAT IS EXACTLY THE VAULT'S OWN PRECEDENT (Batch AH): seven of the ten
		# entries below "needed a cost/cooldown/initiative wrapper around effects
		# the handler already defines exactly, and THOSE NUMBERS ARE NEW". The
		# guard is live and untouched in unit.gd; the cost, the initiative and
		# the return share are this batch's one balance judgement, flagged here
		# rather than buried.
		#
		# ARMING IT COSTS A TURN, and for the Pyromancer that is the point: the
		# spec whose spine is having no escape hatch can buy one back only by
		# spending a boss pick AND a turn he would rather spend burning.
		"Ashes of Al'ar":
			return Ability.make({"display_name": "Ashes of Al'ar", "cost": 30,
				"special": "ashes", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack03", "cooldown": 0,
				"perfect_id": "", "perfect_text": "",
				"description": "Wreathe the Mage in embers: the next\nblow that would kill the Mage this\nbattle returns the Mage at {=Battle.ASHES_RETURN_PERFECT}% of\nmaximum health instead.\nOnce per battle."})
		"Arcane Surge":
			return Ability.make({"display_name": "Arcane Surge", "cost": 15,
				"special": "surge", "delay": 3.0, "anim": "attack03", "cooldown": 3,
				"perfect_id": "", "perfect_text": "",
				"description": "+20% strike damage on the Mage's next\nturn. An Arcanist also banks 2 Resonance."})
		"Reality Fracture":
			return Ability.make({"display_name": "Reality Fracture",
				"dmg_type": "arcane", "cost": 20, "damage": 15, "pressure": 14,
				"delay": 2.0, "anim": "attack03", "delay_push": 6.0, "cooldown": 3,
				"perfect_id": "", "perfect_text": "An Arcanist banks +1 Resonance",
				"description": "Shove the target far down the\ninitiative order."})
		# PHOENIX REBIRTH IS NOT HERE ANY MORE. Batch AR made it the
		# Pyromancer's Inferno capstone, so the TREE owns the only copy and
		# pool_ability finds it through Talents.granted_ability — the same
		# single-source rule every other talent grant follows. It is in the
		# PYROMANCER'S DRAFT POOL now (DO moved it out of the tree) and still
		# resolves; only the def moved. It was in `CLASS_POOLS["mage"]` too
		# until DY §3 deleted that dict.
		"Dawnbreak":
			return Ability.make({"display_name": "Dawnbreak", "cost": 20,
				"special": "dawnbreak", "target": Ability.Target.ALLY,
				"delay": 3.0, "anim": "attack02", "cooldown": 2,
				"perfect_id": "", "perfect_text": "Heals 55",
				"description": "Call the dawn: heal an ally for 40\nhealth. Whatever overflows the ally's\nbar heals the Cleric instead."})
		"Sanctuary":
			return Ability.make({"display_name": "Sanctuary", "cost": 30,
				"special": "sanctuary", "delay": 3.5, "anim": "attack03", "cooldown": 4,
				"perfect_id": "", "perfect_text": "Heals 18%",
				"description": "Ground made safe: every ally heals\n12% of that ally's maximum health."})
		"Divine Wrath":
			return Ability.make({"display_name": "Divine Wrath", "cost": 25,
				"special": "divine_wrath", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack03", "cooldown": 4,
				"perfect_id": "", "perfect_text": "",
				"description": "The light answers: every hero deals\n+15% damage and acts 15% faster\nfor 4 turns."})
		"Umbral Sigil":
			return Ability.make({"display_name": "Umbral Sigil", "cooldown": 4,
				"cost": 20, "special": "umbral_sigil", "delay": 3.0, "anim": "attack03",
				"perfect_id": "", "perfect_text": "",
				"description": "Brand one enemy for 4 turns: half of\nevery strike it suffers echoes through\nits whole warband."})
	return null


# ---------- abilities trimmed out of a starting kit (Batch AH) ----------
#
# These left their spec's opening three and became earnable. The defs live
# here rather than in spec_abilities() so there is still exactly one copy.
static func trimmed_kit_ability(display_name: String) -> Ability:
	match display_name:
		"Blood Price":
			return Ability.make({"display_name": "Blood Price", "cost": 0,
				"special": "blood_price", "delay": 1.5, "anim": "attack02",
				"cooldown": 3,
				"perfect_id": "", "perfect_text": "",
				"description": "Open the Warrior's own veins: pays 7.5%\nof current health (never lethal) for\n30 Rage and +25% damage for 2 turns."})
		# BATCH DK §2 — HERO ON BOTH SURFACES, for Rallying Cry's reason: the
		# rider refuels a resource bar and a beast has none. Its loop's own
		# `resource_name == ""` guard already skipped one.
		"War Stomp":
			return Ability.make({"display_name": "War Stomp", "cost": 20, "damage": 15,
				"pressure": 15, "delay": 3.0, "anim": "attack03", "cooldown": 3,
				"random_hits": 3, "perfect_extra_hit": false,
				"perfect_id": "", "perfect_text": "Other heroes regain 20% of resource",
				"description": "Slam the earth: {=@random_hits} shockwaves rip\nrandom enemies for {=@damage}% of Attack and\n{=@pressure} Break damage each. Other heroes\nregain 10% of resource."})
		"Interpose":
			return Ability.make({"display_name": "Interpose", "cost": 25,
				"special": "interpose", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack01",
				"cooldown": 4,
				"perfect_id": "", "perfect_text": "",
				"description": "Throw the wall wide: EVERY hero, the\nWarden included, gains a shield charge\n— the next attack against each hero is\nBLOCKED."})
		# BATCH GU §2 — PRICED AT THE BASELINE (ruled: a genuine mispricing is
		# retuned). Earned since AH, it kept the cooldown of 0 it was given as an
		# opening card, and since GN put Crushing Blow in every Warrior's kit it
		# sat beside that card in the same role and at the same cost (20) and
		# initiative (3.0) with no cooldown against its 2 — and, against the
		# Berserker's Bloodlust, cheaper AND shorter at the same initiative, EB's
		# inversion, in a boss pool no instrument read. Nothing limits it
		# instead: DU §5 found the Daze kept permanently refreshed at a net 10
		# Rage a cast. It takes Crushing Blow's cooldown; nothing else moves.
		"Sweeping Strikes":
			return Ability.make({"display_name": "Sweeping Strikes", "cost": 20,
				"damage": 15, "pressure": 12, "delay": 3.0, "anim": "attack02",
				"cooldown": 2,
				"multi_hits": 2, "perfect_extra_hit": false, "resource_gain": 10,
				"applies_status": {"id": "dazed", "turns": 3},
				"perfect_id": "", "perfect_text": "+25% crit chance on the second swing",
				"description": "Two broad cuts that leave the target\nDazed for {=@applies_status.turns} turns. Builds {=@resource_gain} Rage."})
		# Batch AK: Guard Change went BACK into the opening three and
		# Shatterpoint took its place here. Guard Change is his only
		# UNCONDITIONAL stance swap, and four nodes of the Swordmaster's tree
		# read the stance — trimming it turned a quarter of his tree inert.
		# **BATCH EH §2 SWEPT THIS SENTENCE.** It read "the only stance swap in
		# the game" until now; BP corrected the identical claim in
		# `PROTECTED_CORES`'s `why` one screen up and did not carry the fix
		# here, so the false form outlived its own correction by nineteen
		# batches. Precision Strike and Feint both switch the stance.
		# Shatterpoint only accelerates a Break he reaches by other means,
		# so it is the safe piece to make earnable.
		# Batch AT: Stabilize came OUT of the Arcanist's opening three and into
		# SPEC_POOLS["arcanist"]. It is the escape hatch from the ramp — it
		# vents the very stacks Runaway Resonance exists to build — so it is a
		# choice a player EARNS rather than a default they start holding. Its
		# venting is the one thing that removes Resonance; the passive's "no
		# ceiling, nothing removes it" describes the passive's own rules, and
		# this is the exception the player buys deliberately.
		"Stabilize":
			return Ability.make({"display_name": "Stabilize", "cooldown": 3, "cost": 0,
				"damage": 0, "pressure": 0, "special": "stabilize", "delay": 1.5,
				"anim": "attack01",
				"perfect_id": "", "perfect_text": "",
				"description": "Vent the storm: consumes all\nResonance ABOVE 2. For each stack\nconsumed: +5 Mana, and 10% less damage\ntaken for 2 turns.\nHeals {mhp:5}.\nUnusable at 2 or fewer."})
		"Shatterpoint":
			return Ability.make({"display_name": "Shatterpoint", "cost": 30,
				"damage": 20, "pressure": 40, "delay": 3.0, "anim": "attack03",
				"cooldown": 4,
				"perfect_id": "", "perfect_text": "+15 bonus Break damage",
				"description": "Find the flaw and split it — one of the\nWarrior's heaviest Break blows. If this\nhit BREAKS the target, the Warrior\ninstantly casts Overpower on the target\nfor free."})
	return null


# The Survivalist's spec pool — 5 of the designed 8. Blight, Smoke Bomb and
# Field Dressing are still unwritten (Batch AH asked for them and its own
# opening line forbade authoring new abilities; the header won). Adding
# them later is a list edit and a def, no restructuring.
#
# **BATCH DS: TWO OF THOSE THREE NAMES ARE NO LONGER AVAILABLE AND THE LIST IS
# STALE RATHER THAN OWED.** FIELD DRESSING was written by BR — as a HUNTER
# CLASS-WIDE DRAFT card, not as this pool's — so the name is spent and the
# BOSS pool still has nothing by it. SMOKE BOMB's function shipped at BO as
# CHOKING SMOKE in his DRAFT pool (blind the field, plus Burn). **BLIGHT is
# the only one of the three still genuinely unwritten**, and even that name is
# now a live status id in `DEBUFF_IDS` and a word in the Occultist's Blight
# the Well. DS did NOT take any of them: its two Survivalist cards are draft
# cards on new names (Thick Hide, Salve), because paying a BOSS-pool debt with
# DRAFT cards would have closed neither.
static func survivalist_pool_ability(display_name: String) -> Ability:
	match display_name:
		"Explosive Shot":
			return Ability.make({"display_name": "Explosive Shot", "cooldown": 3,
				"dmg_type": "nature", "cost": 35, "damage": 10, "pressure": 20,
				"delay": 3.0, "anim": "attack03", "aoe": true,
				"applies_status": {"id": "poison", "turns": 5},
				"perfect_id": "", "perfect_text": "Deals {atk:12}",
				"description": "A bursting powder charge rakes ALL\nenemies with nature damage and heavy\nBreak damage, Poisoning each."})
		"Venom Coating":
			return Ability.make({"display_name": "Venom Coating", "cooldown": 5, "cost": 20,
				"special": "venom_coat", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack01",
				"perfect_id": "", "perfect_text": "",
				"description": "Coat the Hunter's arrows: for 4 turns\nevery attack applies Poison and\nrefreshes existing Poison timers."})
		"Hamstring":
			return Ability.make({"display_name": "Hamstring", "cooldown": 3, "cost": 25,
				"damage": 20, "pressure": 10, "delay": 2.5, "anim": "attack02",
				"applies_status": {"id": "cripple", "turns": 3},
				"perfect_id": "status_plus", "perfect_text": "Everything lasts 4 turns",
				"description": "A tearing shot through the leg:\nCripple, Slowed AND Exposed for\n{=@applies_status.turns} turns."})
		# BATCH BD — RE-SPECCED FROM A ONE-SHOT MINE INTO A PLACED HAZARD.
		# Read against the base kit, the old Deadfall WAS Snare Trap: same cost,
		# same initiative, same cooldown, same 1-turn stun at the victim's turn
		# start, both against the same trap cap — and the only distinction (you
		# don't pick) was handed straight back by its perfect. UNTARGETED IS THE
		# DESIGN NOW rather than the drawback, so the perfect can no longer name
		# the victim: that clause is exactly what collapsed the two abilities.
		# Per-spring damage is 35% -> 20% because there are THREE of them; the
		# payoff is three turns of denial rather than the numbers.
		"Deadfall":
			return Ability.make({"display_name": "Deadfall", "cooldown": 5, "cost": 25,
				"special": "deadfall", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack01",
				"perfect_id": "", "perfect_text": "",
				"description": "Arm a deadfall in the path. The next\nenemy to act takes {=Battle.DEADFALL_SPRING_PCT*100}% of Attack as\nnature damage and is Stunned {=Battle.TRAP_STUN_TURNS} turn; the\ntrap then lies dormant {=Battle.DEADFALL_DORMANCY} turns, re-arms\nand springs again — FOUR times in all.\nIt holds a trap slot until spent."})
		"Harvest":
			return Ability.make({"display_name": "Harvest", "cooldown": 4, "cost": 25,
				"special": "harvest", "delay": 3.0, "anim": "attack02",
				"perfect_id": "", "perfect_text": "Heals 150% of the damage",
				"description": "CONSUME every affliction on one enemy:\n12% of Attack per affliction REMOVED,\nand the Hunter heals the same amount.\nA Poison that cannot be cleansed\nstays — and is not paid for.\nCashing out strips the Hunter's own\nTrapper bonus from the target.\nEach affliction an ALLY laid pays 18%\nof Attack instead."})
	return null


# The Sharpshooter's spec pool — 5 of the designed 8, for the same reason
# as the Survivalist's above (Disengage, Suppressing Fire, Piercing Arrow).
#
# **BATCH DS DELIBERATELY DID NOT SPEND THESE THREE NAMES**, and the reason is
# worth having beside them: DS's brief asked for a Sharpshooter DISENGAGE and
# a Sharpshooter SUPPRESSION card, which is two thirds of this list by name.
# They are owed to the BOSS pool, so spending them on draft cards would have
# paid one debt by opening another and left this header lying. The draft got
# DUG IN and HEADS DOWN instead; all three names below are still free.
static func sharpshooter_pool_ability(display_name: String) -> Ability:
	match display_name:
		"Quick Draw":
			return Ability.make({"display_name": "Quick Draw", "cooldown": 5, "cost": 15,
				"special": "quickdraw", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack01",
				"perfect_id": "", "perfect_text": "",
				"description": "Adrenaline takes over: all the Hunter's\nabilities act 50% faster for 6 turns."})
		"Triple Shot":
			return Ability.make({"display_name": "Triple Shot", "cooldown": 3, "cost": 30,
				"damage": 18, "multi_hits": 3, "pressure": 8, "delay": 3.0, "anim": "attack02",
				"perfect_extra_hit": false,
				"perfect_id": "", "perfect_text": "One arrow is a guaranteed critical.",
				"description": "Three arrows at one target, {=@damage}% of\nAttack each — every arrow rolls its\ncritical separately."})
		"Coup de Grâce":
			return Ability.make({"display_name": "Coup de Grâce", "cooldown": 4, "cost": 25,
				"damage": 25, "pressure": 10, "delay": 3.5, "anim": "attack03",
				"perfect_id": "", "perfect_text": "",
				"description": "CONSUMES ALL FOCUS: deals {=@damage}% of\nAttack plus 1% of the target's\nMISSING health per point of Focus\nspent, reading at most {=Battle.COUP_FOCUS_CAP}.\nCash out the patience."})
		"Pinning Shot":
			return Ability.make({"display_name": "Pinning Shot", "cooldown": 3, "cost": 20,
				"damage": 20, "pressure": 10, "delay": 2.5, "anim": "attack02",
				"applies_status": {"id": "slow", "turns": 3},
				"perfect_id": "", "perfect_text": "",
				"description": "A shaft through the leg: the target\nis Slowed AND Dazed for {=@applies_status.turns} turns."})
		"Called Shot":
			return Ability.make({"display_name": "Called Shot", "cooldown": 3, "cost": 25,
				"damage": 25, "pressure": 10, "delay": 3.0, "anim": "attack02",
				"perfect_id": "", "perfect_text": "",
				"description": "Pick the spot before loosing:\nSUNDER the target's armor by {=Unit.SUNDER_STEP*100}% for\n2 turns, CRACK its Break bar for\n30 Break damage, or lay it EXPOSED for\n3 turns."})
	return null


static func beastmaster_pool_ability(display_name: String) -> Ability:
	match display_name:
		"Bestial Wrath":
			return Ability.make({"display_name": "Bestial Wrath", "cooldown": 3, "cost": 25,
				"special": "bestial", "delay": 3.5, "anim": "attack01",
				"perfect_id": "", "perfect_text": "",
				"description": "Unleash the companion for 3 turns —\nUrsus: maximum health DOUBLES, +50%\narmor, 3 random enemies are Mocked.\nCanis: +50% damage and +10 Bleed\nbuildup on its bleeding strikes.\nAguila: +25% damage and each strike it\nmakes beside the Hunter BLINDS.\nRequires a living companion."})
		"Spirit Bond":
			return Ability.make({"display_name": "Spirit Bond", "cooldown": 3, "cost": 20,
				"special": "spirit_bond", "delay": 1.5, "anim": "attack01",
				"perfect_id": "", "perfect_text": "Each gains +10% maximum health for 5 turns",
				"description": "The Hunter heals 25% of the Hunter's\nmaximum health now and 10% more next\nturn; every living companion heals the\nsame share of its own. The Hunter\nrestores 15% of maximum Mana now and\n5% on each of the Hunter's next 2 turns.\nRequires a living companion."})
		"Primal Surge":
			return Ability.make({"display_name": "Primal Surge", "cooldown": 2, "cost": 20,
				"special": "primal_surge", "delay": 3.0, "anim": "attack02",
				"perfect_id": "", "perfect_text": "The Loyalty is NOT reset.",
				"description": "Spend ALL Loyalty: each living companion\nstrikes for 15% of the Hunter's Attack\nper stack it spends, and the Hunter gains\n+10% damage for a turn per stack spent.\nLoyalty resets to 0. Requires a\ncompanion with Loyalty."})
		"Call of the Wild":
			return Ability.make({"display_name": "Call of the Wild", "cooldown": 4, "cost": 30,
				"special": "call_wild", "delay": 4.0, "anim": "attack01",
				"perfect_id": "", "perfect_text": "",
				"description": "The whole pack answers: each living\ncompanion makes its own strike, the\nabsent ones appear to strike for 15%\nof the Hunter's Attack, every arrival\neffect fires, and the absent depart.\nThe call stops when the target falls."})
		"Mark of the Hunt":
			return Ability.make({"display_name": "Mark of the Hunt", "cooldown": 3, "cost": 15,
				"special": "mark_hunt", "delay": 2.0, "anim": "attack02",
				"perfect_id": "", "perfect_text": "",
				"description": "Mark an enemy for 7 turns: the Hunter's\nand the companion's attacks on it deal\n+25% damage, and every strike on it\nrestores 3% of the Hunter's max Mana.\nThe companion's half needs only a\ncompanion; the Hunter's needs the Rune\nof the Beastmaster. The cooldown resets\nif the marked enemy dies."})
	return null


# DOD_SIM_ABILITIES test hook meanwhile. faith_cost = Mercy stacks.
#
# BATCH AV: "Resurrection" is no longer talent-gated — it is in the Holy
# OPENING KIT (`spec_abilities`) and the Rune of the Last Rites still grants
# it by name. Its def stays HERE and nowhere else, because those two callers
# and `pool_ability` must all read the same numbers; the kit list calls this
# function rather than holding a second copy (the AK resolver rule).
static func pending_talent_ability(display_name: String) -> Ability:
	match display_name:
		"Resurrection":
			return Ability.make({"display_name": "Resurrection", "cooldown": 3,
				"cost": 0, "faith_cost": 1, "special": "resurrection",
				"target": Ability.Target.ALLY, "delay": 4.0, "anim": "attack03",
				"perfect_id": "", "perfect_text": "",
				"description": "Spend {=@faith_cost} Mercy: return a fallen hero\nto life with 25% health and resource.\nEmpower (+1 Mercy): full health and\nresource, plus 5 turns of Renewal."})
		"Divine Plea":
			return Ability.make({"display_name": "Divine Plea", "cooldown": 2,
				"cost": 0, "faith_cost": 2, "special": "divine_plea",
				"target": Ability.Target.ALLY, "delay": 3.0, "anim": "attack02",
				"perfect_id": "", "perfect_text": "Restores 10 Mana to the Cleric",
				"description": "Spend {=@faith_cost} Mercy: FULLY heal an ally.\nEmpower for 1 more Mercy: also\ncleanse all harmful effects and Hallow\nthat ally against new ones for 3 turns."})
		# BATCH AV — THE REVERSAL BUTTON: death itself refused rather than
		# healed away. NO faith_cost: it costs Mercy ON TRIGGER, not on cast,
		# so a Cleric holding nothing arms nothing (battle._on_intercession_save
		# is the one place that decides, and it refuses when she is empty).
		"Intercession":
			return Ability.make({"display_name": "Intercession", "cooldown": 4,
				"cost": 25, "special": "intercession", "delay": Ability.BUFF_DELAY_CAP,
				"anim": "attack03",
				# BATCH CV §3 — CLEARED. `runs_skill_check()` is FALSE here (no
				# damage, no heal, no Break damage, `intercession` is in neither
				# DAMAGE_SPECIALS nor HEAL_SPECIALS), so the card draws no bar
				# and this promise was unreachable. The +1 turn still sits in
				# `battle.gd`'s handler behind `is_perfect`, which is dead code
				# in the same way and is left for the same reason CQ left the
				# others: deleting a mechanic is a design change, deleting a
				# claim the game cannot honour is a correction.
				"perfect_id": "", "perfect_text": "",
				"description": "For 2 turns the next lethal blow or\ntick against ANY hero is refused — that\nhero survives at 1 health and the Cleric\nloses 1 Mercy. The Cleric must be holding\none when it lands."})
		"Sacred Resolve":
			return Ability.make({"display_name": "Sacred Resolve", "cooldown": 5,
				"cost": 25, "special": "unity", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack03",
				"perfect_id": "", "perfect_text": "",
				"description": "Bind the heroes' souls — the damage of\nevery blow, recoil and bleedout is split\nevenly among the heroes for 4 turns\n(Break damage still lands on the struck\nhero)."})
		"Mind Flay":
			return Ability.make({"display_name": "Mind Flay", "cooldown": 2,
				"dmg_type": "shadow", "cost": 25, "damage": 30, "pressure": 15,
				"choose_two": true, "delay": 3.0, "anim": "attack03",
				"applies_status": {"id": "psychosis", "turns": 3},
				"perfect_id": "status_plus", "perfect_text": "Psychosis lasts 4 turns",
				"description": "Flay TWO chosen minds: {=@damage}% of Attack\nin shadow each and Psychosis for\n{=@applies_status.turns} turns — madness that turns each\ntarget on its own. A BOSS RESISTS UNTIL\nBROKEN."})
		"Mass Hysteria":
			return Ability.make({"display_name": "Mass Hysteria", "cooldown": 4,
				"cost": 30, "special": "hysteria", "delay": 4.0, "anim": "attack03",
				"perfect_id": "", "perfect_text": "",
				"description": "The warband turns on itself: next\nturn every enemy strikes another\nwith DOUBLE Break damage, Sundering the\none struck for 3 turns. A BOSS RESISTS\nUNTIL BROKEN."})
		"Bulwark of Fortitude":
			return Ability.make({"display_name": "Bulwark of Fortitude", "cooldown": 3,
				"cost": 30, "special": "bulwark", "delay": 3.0, "anim": "attack03",
				"perfect_id": "", "perfect_text": "",
				"description": "The unbreakable stand: for 3 turns\nevery hero takes NO Break damage, has\narmor increased by 50%, and heals 10%\nof that hero's maximum health each turn.\nThe cast heals each hero 5% of that\nhero's maximum health at once."})
	return null


# ══ BATCH GS §1 — THE FOUR CARDS THAT WERE A LINEAGE'S BASIC ATTACK ═════════
#
# Until GS a lineage replaced its class basic in slot 0 while its engine was
# held — the Occultist's Smite warped into Shadowrend, the Pyromancer's Magic
# Bolt burned as Fireball — through `apply_kit_overrides`, which stood here and
# is DELETED with its last reader. **THE ENGINE BRINGS ONLY WHAT IT CANNOT RUN
# WITHOUT** (the designer's ruling), and none of the four engines needs its
# lineage's basic: every such hero opens on his class basic now. **THE FOUR CARDS
# ARE NOT LOST** — each is on its lineage's shelf in `SPEC_DRAFT_POOLS`, drafted
# beside the class basic, and its ONE definition is here, by name, where
# `pool_ability` reads it. GS left all four byte-for-byte the ones the override
# laid in slot 0, which made each a FREE attack in the draft.
#
# **BATCH GT §2 — FIREBALL AND FROSTBOLT ARE PRICED AT THE BASELINE NOW (ruled).**
# EB §1: the protected core is the baseline and a drafted card pays for the slot
# it occupies. At 0 Mana and cooldown 0 both were cheaper AND shorter than the
# kit card they sit beside at the same initiative in the same role — Magic
# Missiles, 15 Mana, cooldown 2, initiative 2.0 — which is EB's inversion. Each
# takes that card's cost and cooldown and nothing else: damage, Break damage,
# initiative, the status and the Perfect are GS's. **The move is large because
# the card changed jobs at GS**: a basic in slot 0 is free by construction, and
# GS put it in the pool as it stood. Shadowrend and Arcane Explosion keep their
# GS price — the ruling named three cards, and `docs/reports/GT.md` §2 reports
# the shape they share.
static func basic_override_ability(display_name: String) -> Ability:
	match display_name:
		"Shadowrend":
			return Ability.make({"display_name": "Shadowrend",
				"dmg_type": "shadow", "cost": 0, "damage": 25, "pressure": 16,
				"delay": 2.0, "anim": "attack01",
				"applies_status": {"id": "cripple", "turns": 2},
				"perfect_id": "self_heal", "perfect_text": "Heals {mhp:5}",
				"description": "A rending strike of gnawing shadow:\nCripples the target for {=@applies_status.turns} turns."})
		"Fireball":
			return Ability.make({"display_name": "Fireball",
				"dmg_type": "fire", "cost": 15, "damage": 20, "pressure": 15,
				"delay": 2.0, "cooldown": 2, "anim": "attack01", "vfx": "fireball",
				"applies_status": {"id": "burn", "turns": 3},
				"perfect_id": "", "perfect_text": "Deals {atk:25}",
				"description": "A crackling bolt of flame: applies\n{=@applies_status.turns} turns of Burn. Reapplying extends\nthe Burn."})
		"Frostbolt":
			return Ability.make({"display_name": "Frostbolt",
				"dmg_type": "frost", "cost": 15, "damage": 20, "pressure": 15,
				"delay": 2.0, "cooldown": 2, "anim": "attack01",
				"applies_status": {"id": "chilled", "turns": 3},
				"perfect_id": "", "perfect_text": "Deals {atk:25}",
				"description": "A shard of biting cold: applies 1 stack\nof Chilled. Four stacks Freeze the\nenemy: under Glacial Hold it is off the\nturn order until the Cryomancer\nreleases it. A Broken boss shrugs it\nafter one turn."})
		"Arcane Explosion":
			return Ability.make({"display_name": "Arcane Explosion",
				"dmg_type": "arcane", "cost": 0, "damage": 10, "pressure": 10,
				"delay": 2.0, "anim": "attack01", "random_hits": 2,
				"perfect_extra_hit": false,
				"perfect_id": "", "perfect_text": "",
				"description": "Unstable magic detonates over TWO\nrandom enemies. An Arcanist builds {=Battle.RESONANCE_PER_CAST}\nResonance (2 on a critical strike)."})
	return null


# Archetype outline (design north star for every spec's kit):
#   Damage — Ramp: starts weak, snowballs as the battle progresses.
#            Rush: starts strong, resources dwindle as it progresses.
#            Nuker: banks resources for one devastating turn; exploits weakened foes.
#            Pressure: steady damage, debuffs/DoTs, Break pressure.
#            Bruiser: damage/tank hybrid, weakens enemies, moderate damage, debuffs.
#   Support — Healer: restores HP/mana, can revive.
#             Warder: damage mitigation and buffs.
#   Tank — Tank: absorbs and redirects damage, buffs.
const ARCHETYPE_ROLE := {
	"Ramp": "Damage", "Rush": "Damage", "Nuker": "Damage", "Pressure": "Damage",
	"Bruiser": "Damage", "Control": "Damage",
	"Healer": "Support", "Warder": "Support", "Tank": "Tank",
}

# Base ATTACK by role. Ability damage is a PERCENT of the user's current
# Attack; Attack (and max HP) scale +2% of base per completed combat node.
const ROLE_ATTACK := {"Damage": 100, "Tank": 75, "Support": 50}


# A lineage's Attack and resistances are its CLASS's since the lineage ruling (`CLASS_STATS`):
# these two answer for a spec id so a reader that holds one still reads the one block.
static func spec_attack(spec: String) -> int:
	return int(CLASS_STATS[class_of_spec(spec)]["attack"])


static func spec_resists(spec: String) -> Dictionary:
	return CLASS_STATS[class_of_spec(spec)]["resists"]


# `apply_spec_stats` (the lineage's stat block, laid over the class's) is DELETED by the
# lineage ruling: the class config carries the one block (`CLASS_STATS`), and block and parry
# ride their cores (`apply_core_stats`).


const ARCHETYPE_DESC := {
	"Ramp": "Starts weak, snowballs as the battle progresses.",
	"Rush": "Starts strong; resources dwindle as the fight drags on.",
	"Nuker": "Banks resources to unleash a single devastating turn.",
	"Pressure": "Steady damage, debuffs and DoTs, Break pressure.",
	"Healer": "Restores lost HP and mana; can revive.",
	"Warder": "Damage mitigation and protective buffs.",
	"Tank": "Absorbs and redirects damage; buffs the line.",
	"Bruiser": "Damage/tank hybrid — weakens foes with moderate damage and debuffs.",
	"Control": "Locks the battlefield down — slows, freezes, and shatters.",
}


# Specializations: ordered ids per class, plus display/passive/archetype data.
# Each spec = 1 passive (implemented via passive_id hooks in battle.gd)
# + 2 abilities appended to the core kit.
const SPEC_IDS := {
	"warrior": ["berserker", "warden", "swordmaster"],
	"mage": ["pyromancer", "cryomancer", "arcanist"],
	"cleric": ["holy", "inquisitor", "occultist"],
	"hunter": ["beastmaster", "sharpshooter", "mystic"],
}


# All twelve spec ids as a flat list, in class order — what the build screen
# and the sim's loadout installer walk. ONE derivation, so a thirteenth spec
# joins both by joining SPEC_IDS.
static func all_specs() -> Array:
	var out: Array = []
	for class_key in SPEC_IDS:
		for spec in SPEC_IDS[class_key]:
			out.append(String(spec))
	return out


# Batch W (DOD_SIM_ROTATE=1): the sim rotation schedule, shared by the
# sweep (n = battle index) and the run harness (n = run index). The base
# n term makes any 3 consecutive counters sample each class's three specs
# exactly once — evenness is guaranteed regardless of where a sweep stage
# starts. The drift terms (advancing every 3 and 9 counters) reshuffle
# which specs land TOGETHER, so a spec is measured across many party
# mixes instead of one fixed trio.
static func rotated_specs(n: int) -> Array:
	var order := ["warrior", "mage", "cleric", "hunter"]
	var third := int(n / 3.0)
	var ninth := int(n / 9.0)
	var out: Array = []
	for i in order.size():
		var drift: int = third * i + (ninth if i >= 2 else 0)
		out.append(SPEC_IDS[order[i]][(n + i + drift) % 3])
	return out


# `apply_passive` (the plain-stat half of a spec passive, empty since Batch G) is DELETED by the
# lineage ruling: Heavy Plating's base Block rides the core (`apply_core_stats`).

const SPEC_INFO := {
	"berserker": {"name": "Berserker", "archetype": "Ramp", "passive": "bloodrage",
		"passive_desc": "Blood Frenzy: the Warrior gains a step of\n+2% damage for every 5% of maximum health\nmissing and every {=Unit.FRENZY_RAGE_PER_STEP} Rage spent, up to +{=Unit.FRENZY_MAX_STEPS*2}%.\nHalf the highest bonus reached in a battle is\nkept as a floor for the rest of it.",
		"blurb": "Reckless savagery — grows stronger as their blood spills."},
	"warden": {"name": "Warden", "archetype": "Tank", "passive": "heavy_plating",
		"passive_desc": "Heavy Plating: a base {=Classes.CORE_STATS.heavy_plating.block_chance*100}% Block chance for the\nWarrior, and +15% Block chance more.\nEvery attack that hits the Warrior and is NOT\nBlocked raises Block chance by 8% for the rest\nof the battle (up to +40%), unless it is a\ncounter or the Warrior is Broken; Blocking\nresets the bonus.",
		"blurb": "Protector of the weak — shields allies with their own body."},
	"swordmaster": {"name": "Swordmaster", "archetype": "Bruiser", "passive": "seasoned",
		"passive_desc": "Seasoned Fighter: the Warrior parries {=Classes.CORE_STATS.seasoned.parry_chance*100}% of melee\nblows, and fights in one of two\nstances, starting each battle Aggressive;\nGuard Change swaps.\nAGGRESSIVE — {=Unit.SEASONED_AGG_DEALT*100}% more damage dealt, 10% more taken.\nDEFENSIVE — 15% less damage taken, 10% less dealt.",
		"blurb": "Precision and technique — presses hard, then weathers the storm."},
	"pyromancer": {"name": "Pyromancer", "archetype": "Nuker", "passive": "overburn",
		"passive_desc": "Overburn: the Mage deals +{=Battle.OVERBURN_STEP}% damage for every turn\nof Burn standing on the enemy team, up to +{=Battle.OVERBURN_CAP}%.\nEvery turn of Burn CONSUMED refunds 1 Mana.",
		"blurb": "Aggressive flame — spend everything, or the fire spends you."},
	# The passive ID stays "permafrost" (Batch AS renamed the PASSIVE to
	# GLACIAL HOLD; the id is a key battle.gd matches on, like the
	# Survivalist's spec id "mystic", and renaming it buys nothing).
	"cryomancer": {"name": "Cryomancer", "archetype": "Control", "passive": "permafrost",
		"passive_desc": "Glacial Hold: Chilled stacks the Cryomancer applies\nnever expire, and a Frozen enemy stays Frozen\nINDEFINITELY — it leaves the turn order until Ice Lance\nor Shatter releases it, Cryoclasm moves the hold, a new\nFreeze passes the limit of ONE held enemy (which frees\nthe oldest), or the Cryomancer falls. Nothing else\nthaws it: not ally damage, not Blizzard, not time. A held\nenemy takes +{=Battle.HOLD_WINDOW}% damage from every hero's strike and\ncomes back on {=Battle.HOLD_RELEASE_STACKS} stack of Chilled. Bosses resist the\nFreeze until Broken and shrug a hold after one turn.",
		"blurb": "Battlefield control — you decide when the enemy acts."},
	"arcanist": {"name": "Arcanist", "archetype": "Ramp", "passive": "resonance",
		"passive_desc": "Runaway Resonance: damaging casts build {=Battle.RESONANCE_PER_CAST} Resonance,\n2 on a critical hit, with NO MAXIMUM, and nothing\nremoves it but Arcane Bolt, Stabilize and Threshold.\nEach stack deepens the one before it — damage dealt\nand damage taken both climb faster the more are held —\nand each stack adds +1% critical chance.",
		"blurb": "Unstable raw magic — nothing early, everything late."},
	"holy": {"name": "Holy", "archetype": "Healer", "passive": "mercy",
		"passive_desc": "Mercy: a hero falling below 50% health gives\nthe Cleric a stack (max 5): +5% healing done\nand {=Battle.MERCY_TAKEN_PER_STACK*100}% less damage taken each. Stacks pay\nfor Hymn of Hope, Resurrection and Divine Plea,\nor one Empowers any of those, Greater Heal or\nRenewal, losing its Perfect bonus.",
		"blurb": "Pure vessel of light — mercy hardens into miracles."},
	"inquisitor": {"name": "Devout", "archetype": "Warder", "passive": "conviction",
		"passive_desc": "Conviction: a hero builds Faith whenever Divine Shield or\nMantle absorbs damage for that hero — {=Battle.FAITH_PER_ABSORB} a hit, max {=Battle.FAITH_RELEASE}\nstacks, doubled under Blessing of Zeal. Each stack: {=Battle.FAITH_MITIGATION_PCT}%\ndamage mitigation and +{=Battle.FAITH_DAMAGE_PCT}% damage dealt, PAID ON THE\nHIGHEST COUNT HELD THIS BATTLE. At {=Battle.FAITH_RELEASE} the hero is healed for\n{mhp:{=Battle.FAITH_RELEASE_HEAL*100}|ally}, and the COUNT resets while the peak does not.\nThe Devout recovers {res:{=Battle.FAITH_RELEASE_MANA*100}}, carries Faith as well, and that\ncount never releases. While the Devout is down, Faith does\nnothing.",
		"blurb": "A living shrine — faith made armor for every hero."},
	"occultist": {"name": "Occultist", "archetype": "Pressure", "passive": "old_gods",
		"passive_desc": "Wrath of the Old Gods: every debuff the Occultist\napplies marks the target with {=Battle.OLD_GODS_MARK} Ruin. The marks have NO\nMAXIMUM and do not wear off; an enemy's cleanse washes\nthe marks away. Each stack: +2% damage taken, and heroes\nstriking a Ruined target heal 2% of the damage dealt per\nstack (up to {=Battle.RUIN_LEECH_CAP*100}%). One turn after every tenth stack, Ruin\ndetonates — 90% of Attack as shadow damage, the heroes\neach heal 25% of the Occultist's maximum health, and\nTHE STACKS SURVIVE IT. While the Occultist is down, the\nstacks do nothing.",
		"blurb": "Forbidden rites — leech life and trade blood for power."},
	"beastmaster": {"name": "Beastmaster", "archetype": "Ramp", "passive": "pack",
		"passive_desc": "Pack Bond — the active companion grants its boon. Ursus,\nSavage Presence: enemies are drawn to the bear and the\nBeastmaster takes {=Battle.SAVAGE_MITIGATION_STEP*100}% less damage. Canis: the\nBeastmaster deals +15% damage per enemy under 35%\nhealth. Aguila: every hero gains +10% critical chance.\nLOYALTY (per companion, NO MAXIMUM): +1 each turn the\ncompanion stands, and on summon or swap; the companion\ndeals +5% strike damage per stack plus a\ncompanion-specific gift, and the boon itself grows\n{=Battle.BOND_STEP*100}% a stack — x2 at five. PAST {=Battle.BOND_CONVERT}, LOYALTY\nCONVERTS: further stacks stop adding to the strike\nand count twice in the boon instead; for Ursus, a\nstack its boon can no longer use returns to the\nstrike. A companion's Loyalty is lost when it falls.",
		"blurb": "The wilds hunt beside them — every kill is shared."},
	"sharpshooter": {"name": "Sharpshooter", "archetype": "Nuker", "passive": "lethal_aim",
		"passive_desc": "Lethal Aim: critical hits deal x2.5 damage instead of\nx1.5. Each consecutive attack against the same enemy\ngrants +20 FOCUS (NO CEILING; cleared on switching\ntargets, 50 retained on a kill; an attack on every\nenemy neither builds nor clears it). The basic attack\nbecomes a press sequence, longer as Focus grows: each\npress that lands grants Focus. The first {=Unit.FOCUS_CONVERT} points\neach grant +{=Unit.FOCUS_STEP*100}% critical chance; every point past {=Unit.FOCUS_CONVERT}\ngrants +{=Unit.FOCUS_STEP*100}% CRITICAL MULTIPLIER instead. Every attack\nthat lands without a critical adds +{=Unit.PITY_CRIT_STEP*100}% critical\nchance, kept through a target switch; a critical\nhit resets it. The Sharpshooter fields no companion:\nSummon Companion leaves the kit, and its slot is free.",
		"blurb": "Every arrow an execution — patient, precise, final."},
	"mystic": {"name": "Survivalist", "archetype": "Pressure", "passive": "trapper",
		"passive_desc": "Trapper: each enemy strike on the Hunter has a 25%\nchance to fire the barb, which Poisons the striker for\n5 turns. The Hunter's abilities deal +8% damage per\nDIFFERENT affliction on the target.",
		"blurb": "Endures the wilds and bleeds them dry — traps, powder, and steel."},
}


static func spec_abilities(spec: String) -> Array:
	match spec:
		"berserker":
			return [
				Ability.make({"display_name": "Bloodlust", "cost": 25, "damage": 26,
					"pressure": 18, "delay": 3.0, "anim": "attack02", "heal_missing": 0.3,
					"resource_gain": 10, "cooldown": 2,
					"perfect_id": "", "perfect_text": "Heals 45% of missing health",
					"description": "Strike and drink deep: heals the Warrior\nfor {=@heal_missing*100}% of the Warrior's missing health.\nBuilds {=@resource_gain} Rage."}),
				Ability.make({"display_name": "Wildstrikes", "cost": 35, "damage": 16,
					"pressure": 14, "delay": 4.5, "anim": "attack03", "aoe": true,
					"bleed_build": 35, "bleed_chance": 0.5, "resource_gain": 10, "cooldown": 3,
					"perfect_id": "", "perfect_text": "Bleed lands on every target",
					"description": "Savage sweep: hits ALL enemies; each\nhas a {=@bleed_chance*100}% chance to build {=@bleed_build} Bleed.\nBuilds {=@resource_gain} Rage."}),
				Ability.make({"display_name": "Hack and Slash", "cost": 20, "damage": 10,
					"pressure": 10, "delay": 3.0, "anim": "attack01", "multi_hits": 3,
					"perfect_extra_hit": false,
					"bleed_build": 25, "bleed_chance": 0.5, "resource_gain": 10, "cooldown": 2,
					"perfect_id": "", "perfect_text": "Bleed lands on every strike.",
					"description": "Three savage cuts at one target; each\nhit has a {=@bleed_chance*100}% chance to build {=@bleed_build} Bleed —\na full flurry can bleed the target out.\nBuilds {=@resource_gain} Rage."}),
			]
		"warden":
			# VAULTED — Retaliation (counter stance): kept for future return.
			# Shieldwall v1 (party -25% damage, 2 turns) was DELETED in Batch
			# AB: Batch G had already replaced it and its leftover machinery
			# was applying nothing. The live Shieldwall is the Block stance.
			# Damage %s are tuned against the Warden's 75 Attack (Tank role):
			# Mocking 27% ≈ 20, Crushing 43% ≈ 32 — the pre-scaling numbers.
			return [
				Ability.make({"display_name": "Mocking Blow", "cost": 0, "damage": 27, "pressure": 15,
					"resource_gain": 10, "delay": 2.0, "anim": "attack01", "cooldown": 1,
					"perfect_id": "", "perfect_text": "Mocked lasts {=Battle.MOCKING_BLOW_PERFECT_TURNS} turns",
					"description": "Strike and humiliate: the target AND\none other enemy are Mocked and must attack\nthe Warrior for {=Battle.MOCKING_BLOW_TURNS} turns. Builds {=@resource_gain} Rage."}),
				Ability.make({"display_name": "Crushing Blow", "cost": 20, "damage": 43,
					"pressure": 20, "delay": 3.0, "anim": "attack03", "resource_gain": 10,
					"cooldown": 2,
					"applies_status": {"id": "sunder", "turns": BattleUnit.SUNDER_TURNS},
					"perfect_id": "", "perfect_text": "+{=Battle.CRUSHING_BLOW_PERFECT_BD} bonus Break damage",
					"description": "Moderate damage. Sunders armor by\n{=Unit.SUNDER_STEP*100}% for {=@applies_status.turns} turns. Builds {=@resource_gain} Rage."}),
				# Shieldwall graduated from the talent tree (Batch G): his one
				# moment of control over the Block identity belongs in the base
				# kit. Batch AB made it a STANCE — it and Interpose were the
				# same verb pointed two ways, and the self-directed half was
				# the stronger. He now guarantees the line and gambles for
				# himself; the wd_shieldwall node buys duration.
				Ability.make({"display_name": "Shieldwall", "cost": 25,
					"special": "shield_block", "delay": Ability.BUFF_DELAY_CAP, "anim": "attack01",
					"cooldown": 2,
					"perfect_id": "", "perfect_text": "",
					"description": "Set the wall: +{=Battle.SHIELDWALL_BLOCK}% Block chance for\n3 turns."}),
			]
		"swordmaster":
			return [
				Ability.make({"display_name": "Overpower", "cost": 25, "damage": 15,
					"pressure": 20, "delay": 2.5, "anim": "attack02", "resource_gain": 10,
					"cooldown": 1,
					"perfect_id": "rage5", "perfect_text": "+5 bonus Rage",
					"description": "Exploits instability: +0.5 damage per\npoint of the target's Break meter;\na Broken target is held Broken one\nturn longer. Builds {=@resource_gain} Rage."}),
				Ability.make({"display_name": "Pommel Strike", "cost": 20, "damage": 25,
					"pressure": 30, "delay": 2.0, "anim": "attack01", "resource_gain": 10,
					"cooldown": 3,
					"applies_status": {"id": "stunned", "turns": 1},
					"perfect_id": "", "perfect_text": "The Stun lands even on a boss.",
					"description": "A skull-ringing bash: ALWAYS Stuns for\n{=@applies_status.turns} turn, with a keen {=Battle.POMMEL_STRIKE_CRIT*100}% crit chance.\nBuilds {=@resource_gain} Rage.\nBosses resist Stun until Broken."}),
				# Batch AK put Guard Change back in the opening three (see
				# trimmed_kit_ability for why) — not a free action on
				# purpose: turn-less actions need engine support, so the
				# swap does double duty (stance, pressure, refuel) at a
				# bargain 1.5 initiative. The 1cd stops spam.
				Ability.make({"display_name": "Guard Change", "cost": 0,
					"special": "guard_change", "delay": 1.5, "anim": "attack01",
					"cooldown": 1, "resource_gain": 15,
					"perfect_id": "", "perfect_text": "+10% Parry chance for 2 turns",
					"description": "Shift to the other stance mid-flow.\nThe pivot presses the opening: 15 Break\ndamage to the enemy nearest to Breaking.\nBuilds {=@resource_gain} Rage."}),
			]
		"pyromancer":
			# Burn-centric kit (07-16 rework; the core Magic Bolt became
			# Fireball until GS §1 drafted it by name). Batch AR made Detonation the
			# win condition and re-specced Flame Shield into Immolate, so the
			# spec has no defensive option anywhere in kit or tree — that is
			# deliberate, and it is the whole point of the commitment spec.
			# Pyroblast and Phoenix Rebirth came OUT of the vault as tree
			# nodes. STILL VAULTED: Flame Surge (20 Mana, 15% AoE cone).
			return [
				Ability.make({"display_name": "Detonation", "cooldown": 2, "dmg_type": "fire", "cost": 25,
					"damage": 25, "pressure": 20, "delay": 3.0, "anim": "attack02",
					"perfect_id": "", "perfect_text": "Also applies 2 turns of Burn",
					"description": "Consumes ONE target's Burn, adding 250%\nof its remaining damage (tick × turns\nleft × 2.5) to this hit. Overburn\nrefunds 1 Mana for every turn consumed."}),
				Ability.make({"display_name": "Wildfire", "cooldown": 3, "dmg_type": "fire", "cost": 20,
					"damage": 0, "pressure": 10, "delay": 2.5, "anim": "attack02",
					"special": "wildfire",
					"perfect_id": "", "perfect_text": "Consumes 2 turns from each",
					"description": "Every Burning enemy loses a turn of Burn\nand takes 18% of Attack in fire per turn\ntaken. Overburn refunds every turn it\ntakes."}),
				Ability.make({"display_name": "Flamewave", "cooldown": 2, "dmg_type": "fire", "cost": 25,
					"damage": 15, "pressure": 5, "delay": 3.0, "anim": "attack03", "aoe": true,
					"perfect_id": "", "perfect_text": "3 turns of Burn",
					"description": "A rolling wall of fire rakes ALL\nenemies: applies 2 turns of Burn;\nthose already Burning burn 2 turns\nlonger instead."}),
			]
		"cryomancer":
			# Control kit (Batch O: Razor Ice concentrates on ONE target — the
			# spec's win condition is 4 stacks on a chosen enemy, so its main
			# applier stopped scattering them). VAULTED — kept for future
			# return: Frost Bolt (25 Mana spear, 50% double vs unchilled).
			return [
				Ability.make({"display_name": "Razor Ice", "cooldown": 3, "dmg_type": "frost", "cost": 25,
					"damage": 15, "pressure": 10, "delay": 2.5, "anim": "attack02",
					"multi_hits": 3, "perfect_extra_hit": false,
					"applies_status": {"id": "chilled", "turns": 3},
					"perfect_id": "", "perfect_text": "Deals {atk:25}",
					"description": "Three razor shards driven into ONE\ntarget; every shard applies a stack\nof Chilled."}),
				Ability.make({"display_name": "Blizzard", "cooldown": 4, "dmg_type": "frost", "cost": 30,
					"damage": 15, "pressure": 10, "delay": 3.5, "anim": "attack03", "aoe": true,
					"perfect_id": "", "perfect_text": "Two stacks of Chilled on every enemy.",
					"description": "Storm of ice rakes ALL enemies,\nlayering 1-2 stacks of Chilled\non each. It does NOT thaw a hold."}),
				Ability.make({"display_name": "Ice Lance", "cooldown": 2, "dmg_type": "frost", "cost": 25,
					"damage": 35, "pressure": 15, "delay": 3.0, "anim": "attack02",
					"perfect_id": "", "perfect_text": "Deals 20 Break damage",
					"description": "A frozen spear driven deep: +5% of\nAttack per Chilled stack on the target,\nand it is ALWAYS a critical strike\nagainst Frozen targets. Cast on a HELD\nenemy it is the RELEASE — the hold ends\nand the enemy returns on {=Battle.HOLD_RELEASE_STACKS} stack of\nChilled."}),
			]
		"arcanist":
			# Resonance-engine kit (07-20 rework; core Magic Bolt became Arcane
			# Explosion until GS §1 drafted it by name). BATCH AT: **DEATH RAY IS OUT
			# OF THE VAULT AND STABILIZE IS IN THE SPEC POOL.** Stabilize was
			# the escape hatch from the ramp — it vents the stacks the whole
			# spec exists to build — so it becomes something a player EARNS if
			# they want the safety valve back, and its def moved to
			# `trimmed_kit_ability` (exactly ONE def, the AK resolver rule).
			# Death Ray is what a ramp is FOR: a button greyed out for the
			# first four turns and then the only thing he wants to press.
			# Cannon KEEPS BD = 5 x stacks and its 15% recoil; its own
			# +7.5%-per-stack damage term is GONE — the passive compounds now,
			# and an ability-side per-stack term would square it.
			return [
				Ability.make({"display_name": "Arcane Cannon", "cooldown": 2, "dmg_type": "arcane", "cost": 25, "damage": 40,
					"pressure": 0, "delay": 3.5, "anim": "attack02", "recoil_base": 0.15,
					"perfect_id": "", "perfect_text": "Costs 3.0 initiative",
					"description": "Channel raw Resonance into a blast:\n{=@damage}% of Attack, and an Arcanist deals\n5 Break damage per Resonance stack.\nRecoil: the Mage takes {=@recoil_base*100}%\nof the damage dealt."}),
				Ability.make({"display_name": "Arcane Barrage", "cooldown": 2, "dmg_type": "arcane", "cost": 20, "damage": 8,
					"pressure": 3, "delay": 2.5, "anim": "attack03", "random_hits": 6,
					"perfect_extra_hit": false,
					"perfect_id": "", "perfect_text": "Each target takes an even share.",
					"description": "Six bolts hound the weakest: each\nstrikes one of the 3 enemies with\nthe lowest health."}),
				# BATCH AU: gate 5 -> 8 Resonance, cost 40 -> 55 Mana. At twelve
				# stacks it lands 325% of Attack in one hit, so it is a genuinely
				# LATE button now rather than a turn-five one — and at a Mage's 22
				# regen, 55 Mana is most of three turns' saving with Cannon and
				# Barrage competing for the same pool. Damage, initiative, cooldown
				# and target count are UNCHANGED and it still consumes nothing.
				# STILL NO BREAK DAMAGE — reported, not acted on (see CLAUDE.md).
				Ability.make({"display_name": "Death Ray", "cooldown": 3, "dmg_type": "arcane", "cost": 55,
					"damage": 150, "pressure": 0, "delay": 5.0, "anim": "attack03",
					"gated": true,
					"perfect_id": "", "perfect_text": "",
					"description": "The payoff: {=@damage}% of Attack as arcane\nto one enemy. Unusable below {=Battle.DEATH_RAY_STACKS}\nResonance — and it CONSUMES NO\nSTACKS."}),
			]
		"holy":
			# Mercy kit (07-22 rework): heals scale off the CASTER's max
			# health; Mercy stacks fuel Hymn and Empowered casts. VAULTED —
			# kept for future return: Dawnbreak (20 Mana flat 40, overflow).
			#
			# BATCH AV — FOUR ABILITIES, WHERE EVERY OTHER SPEC HAS THREE, AND
			# THAT IS DELIBERATE. Resurrection is the thing that most means
			# "nothing is final", and as a row-5 node it was a pick most builds
			# skipped. She attacks at 50, so her abilities are not PART of her
			# contribution — they are all of it, and the parity break buys the
			# identity. Its def is NOT copied here: `pending_talent_ability`
			# stays the single source (the AK resolver rule), because the Rune
			# of the Last Rites still grants it by name and both must read the
			# same numbers. It LEFT `SPEC_POOLS["holy"]` for the same reason.
			return [
				Ability.make({"display_name": "Greater Heal", "cooldown": 1, "cost": 20, "special": "holy_heal",
					"target": Ability.Target.ALLY, "delay": 3.0, "anim": "attack02",
					"perfect_id": "", "perfect_text": "Heals the Cleric {mhp:5}",
					"description": "Mend an ally for 40% of the Cleric's\nmaximum health. Empower for 1 Mercy:\nalso cleanses all harmful effects."}),
				Ability.make({"display_name": "Renewal", "cooldown": 3, "cost": 20, "special": "renewal",
					"target": Ability.Target.ALLY, "delay": 3.0, "anim": "attack02",
					"perfect_id": "", "perfect_text": "Heals 5% of the Cleric's maximum at once",
					"description": "A hero heals 15% of the Cleric's maximum\nhealth at the start of each of that\nhero's turns, for 5 turns. Empower for\n1 Mercy: Renewal also blankets the\nCleric."}),
				Ability.make({"display_name": "Hymn of Hope", "cooldown": 2, "cost": 0, "faith_cost": 1,
					"special": "hymn", "delay": 3.5, "anim": "attack03",
					"perfect_id": "", "perfect_text": "Heals 25%",
					"description": "Spend {=@faith_cost} Mercy: heal ALL heroes for\n20% of each hero's maximum health.\nEmpower (+1 Mercy): 35% instead."}),
				pending_talent_ability("Resurrection"),
			]
		"inquisitor":
			# Conviction kit (07-23 rework). VAULTED — kept for future return:
			# Divine Wrath (25 Mana party +15% damage/speed) and the old flat
			# Divine Shield. Sacred Resolve (ex-Unity) and Bulwark of Fortitude
			# are talent-granted (pending_talent_ability).
			return [
				Ability.make({"display_name": "Divine Shield", "cooldown": 2, "cost": 15, "special": "divine_shield",
					"target": Ability.Target.ALLY, "delay": Ability.BUFF_DELAY_CAP,
					"anim": "attack03",
					"perfect_id": "", "perfect_text": "",
					"description": "Grant an ally a holy shield that\nabsorbs 35% of the Cleric's maximum\nhealth, then breaks."}),
				Ability.make({"display_name": "Consecrated Ground", "cooldown": 3, "cost": 25, "special": "cons_ground",
					"delay": Ability.BUFF_DELAY_CAP, "anim": "attack03",
					"perfect_id": "", "perfect_text": "",
					"description": "Holy ground blooms underfoot: every\nhero takes 15% less damage and\nreflects 10% of damage taken, for 3\nturns — and each is kindled {=Battle.FAITH_PER_GROUND_TURN} Faith\nat the start of that hero's turn while it\nholds."}),
				Ability.make({"display_name": "Blessing of Zeal", "cooldown": 2, "cost": 20, "special": "zeal",
					"target": Ability.Target.ALLY, "delay": 2.0, "anim": "attack02",
					"perfect_id": "", "perfect_text": "",
					"description": "Kindle a hero: +15% damage for\n4 turns, that hero's cooldowns tick down\n1 turn NOW, and that hero's Faith gain is\ndoubled while Blessing of Zeal holds."}),
			]
		"occultist":
			# Old Gods kit (07-24 rework). VAULTED — kept for future return:
			# Umbral Sigil (20 Mana warband brand) and the old Mind Flay
			# (maddened abilities at +100% BD). Mass Hysteria and the new
			# Mind Flay are talent-granted (pending_talent_ability).
			return [
				Ability.make({"display_name": "Hex of Ruin", "cooldown": 2, "dmg_type": "shadow", "cost": 20, "damage": 20,
					"pressure": 15, "delay": 2.5, "anim": "attack02", "choose_three": true,
					"applies_status": {"id": "exposed", "turns": 3},
					"perfect_id": "", "perfect_text": "No cooldown",
					"description": "Curse THREE chosen enemies: {=@damage}% of\nAttack in shadow each, leaving each target\nExposed for {=@applies_status.turns} turns."}),
				Ability.make({"display_name": "Bewitch", "cooldown": 4, "cost": 25,
					"special": "bewitch", "delay": 3.5, "anim": "attack03",
					"perfect_id": "", "perfect_text": "",
					"description": "Charm a mind — for 3 turns the target\nbasic-attacks its OWN allies, Dazing\neach one it strikes.\nA BOSS RESISTS UNTIL BROKEN."}),
				Ability.make({"display_name": "Dark Pact", "cooldown": 3, "cost": 20,
					"special": "dark_pact", "delay": 3.0, "anim": "attack02",
					"perfect_id": "", "perfect_text": "Restores 5 Mana to the Cleric",
					"description": "Bleed for the heroes: lose 20% maximum\nhealth; every OTHER hero heals 15% of\nthat hero's maximum health, and the\nCleric regains 30% of maximum health\nover 3 turns."}),
			]
		"beastmaster":
			return [
				Ability.make({"display_name": "Summon Ursus", "cooldown": 3, "cost": 20, "special": "summon",
					"delay": 3.0, "anim": "attack01",
					"perfect_id": "", "perfect_text": "",
					"description": "Call the bear ({=Battle.COMPANION_STATS.ursus.0} maximum health):\nattacks with the Hunter, striking the\nHunter's target AND adjacent enemies\nfor 10% of the Hunter's Attack.\nPack Bond: enemies are drawn to Ursus;\nthe Hunter takes {=Battle.SAVAGE_MITIGATION_STEP*100}% less damage.\nOn arrival: GUARDIAN'S ROAR — the\nweakest enemy is Mocked, bear takes\n25% less damage for 2 turns.\nLoyalty gift: +3% maximum health per stack."}),
				Ability.make({"display_name": "Summon Canis", "cooldown": 3, "cost": 20, "special": "summon",
					"delay": 3.0, "anim": "attack01",
					"perfect_id": "", "perfect_text": "",
					"description": "Call the wolf ({=Battle.COMPANION_STATS.canis.0} maximum health):\nattacks with the Hunter for 20% of the\nHunter's Attack, building 20 Bleed\nbuildup. Always ELUSIVE: enemies miss\nit 25% more. Pack Bond: the Hunter deals\n+15% damage per enemy under 35% health.\nOn arrival: BLOODHOWL — 15 Bleed\nbuildup to every enemy.\nLoyalty gift: +2 Bleed buildup per stack."}),
				Ability.make({"display_name": "Summon Aguila", "cooldown": 3, "cost": 20, "special": "summon",
					"delay": 3.0, "anim": "attack01",
					"perfect_id": "", "perfect_text": "",
					"description": "Call the eagle ({=Battle.COMPANION_STATS.aguila.0} maximum health):\nattacks with the Hunter for 20% of the\nHunter's Attack, applying Exposed.\nAlways ELUSIVE: enemies miss it 25%\nmore. Pack Bond: every hero gains +10%\ncrit chance.\nOn arrival: dives a chosen enemy for\n15% of the Hunter's Attack, Dazing it.\nLoyalty gift: ignores 20% armor\nper stack."}),
				# BATCH HF — APER, THE BOAR: TUSK AND BRISTLE'S FOURTH CHOICE. The call
				# is defined HERE, beside the other three, because `companion_call`
				# reads every companion's call out of this table and a second home for
				# one of them is the drift the resolver exists to prevent; it is in no
				# kit and no pool, and `battle._summon_choice` builds it only for a
				# Hunter wearing the rune (`RUNE_COMPANION_KINDS`). WHAT IS RULED: it
				# charges, EVERY THIRD STRIKE STUNS for one turn and the rhythm never
				# shortens, a boss resists until Broken, and Loyalty raises its charge.
				# WHAT IS PROPOSED (HF §4): its body and its blow are the wolf's and
				# the eagle's (80 health, 20% of Attack), and its Pack Bond boon is the
				# wolf's 15%, paid into its own charge. No arrival and no gift: none was
				# authored. The words avoid a digit in parentheses (CL §1).
				Ability.make({"display_name": "Summon Aper", "cooldown": 3, "cost": 20, "special": "summon",
					"delay": 3.0, "anim": "attack01",
					"perfect_id": "", "perfect_text": "",
					"description": "Call the boar, {=Battle.COMPANION_STATS.aper.0} health: charges beside\nthe Hunter for {=Battle.APER_CHARGE_PCT*100}% of Attack, and EVERY\nTHIRD STRIKE STUNS the target for {=Battle.APER_STUN_TURNS} turn.\nA BOSS RESISTS UNTIL BROKEN. Pack Bond:\neach charge lands {=Battle.APER_BOON_PCT*100}% harder, and deeper\nwith Loyalty."}),
				Ability.make({"display_name": "Hunter's Instinct", "cooldown": 3, "cost": 20, "special": "instinct",
					"delay": Ability.BUFF_DELAY_CAP, "anim": "attack01",
					"perfect_id": "", "perfect_text": "",
					"description": "Sharpen the Hunter's next 3 Quick Shots:\neach deals +10% of the Hunter's Attack\nand heals each companion for 15% of\nits maximum health."}),
				Ability.make({"display_name": "Kill Command", "cooldown": 3, "cost": 30, "special": "kill_command",
					"delay": 4.0, "anim": "attack01",
					"perfect_id": "", "perfect_text": "The companion gains 1 Loyalty",
					"description": "The order depends on the companion —\nUrsus: mauls for 45% of the Hunter's\nAttack plus 40 Break damage.\nCanis: 3 bites of 18% of Attack, 10 Bleed\nbuildup each; the wolf feasts, healing\n30% of its maximum health.\nAguila: strikes TWO chosen enemies for\n25% of Attack, BLINDING each for 3 turns.\nAper: one ordinary charge, counted toward\nits every-third STUN.\nRequires a living companion.\nThe Pack: BOTH companions obey."}),
			]
		"sharpshooter":
			# BATCH GT §2 — AIMED SHOT IS PRICED AT THE BASELINE (ruled). Drafted
			# since GS, it sat beside the Hunter kit's Powershot at the same
			# initiative 3.0 in the same role, cheaper (20 Mana against 25) AND
			# shorter (cooldown 1 against 2) — EB §1's inversion. It takes
			# Powershot's cost and cooldown and nothing else moves.
			return [
				Ability.make({"display_name": "Aimed Shot", "cooldown": 2, "cost": 25, "damage": 45,
					"pressure": 15, "delay": 3.0, "anim": "attack02",
					"perfect_id": "focus20", "perfect_text": "+20 Focus",
					"description": "Patient, precise, final."}),
				Ability.make({"display_name": "Powershot", "cooldown": 2, "cost": 25, "damage": 20,
					"pressure": 20, "delay": 3.0, "anim": "attack03",
					"perfect_id": "", "perfect_text": "",
					"description": "+{=Battle.POWERSHOT_PCT_PER_POINT}% damage for every percent of the\ntarget's Break bar filled."}),
				Ability.make({"display_name": "Hold Breath", "cooldown": 3, "cost": 15, "special": "hold_breath",
					"delay": 1.5, "anim": "attack01",
					"perfect_id": "", "perfect_text": "",
					"description": "Patience made literal: gain +40 Focus,\nand the Hunter's next attack is a\nGUARANTEED critical that ignores all\narmor."}),
			]
		"mystic":
			return [
				Ability.make({"display_name": "Tripwire", "cooldown": 4, "cost": 20, "special": "tripwire",
					"delay": Ability.BUFF_DELAY_CAP, "anim": "attack01",
					"perfect_id": "", "perfect_text": "",
					"description": "Rig the ground: for 6 turns, retaliate\nagainst EVERY attacking melee enemy —\neven those striking another ally."}),
				Ability.make({"display_name": "Shrapnel Charge", "cooldown": 2, "dmg_type": "nature",
					"cost": 25, "damage": 20,
					"pressure": 25, "delay": 3.0, "anim": "attack03", "choose_two": true,
					"applies_status": {"id": "cripple", "turns": 3},
					"perfect_id": "status_plus", "perfect_text": "Adds Slowed; everything lasts 4 turns",
					"description": "A scattering charge rips TWO chosen\nenemies for {=@damage}% of Attack as nature\ndamage each, leaving each Poisoned\nAND Crippled for {=@applies_status.turns} turns."}),
				Ability.make({"display_name": "Snare Trap", "cooldown": 3, "cost": 20, "special": "snare_trap",
					"delay": 2.0, "anim": "attack01",
					"perfect_id": "", "perfect_text": "",
					"description": "Rig a snare on one enemy: the next\ntime it acts, it is STUNNED for {=Battle.TRAP_STUN_TURNS} turn\nand Poisoned for {=Battle.SNARE_TRAP_POISON_TURNS}. A BOSS RESISTS\nUNTIL BROKEN.\nIt holds a trap slot until sprung."}),
			]
	return []

const CLASS_BLURBS := {
	"hunter": "Ranged damage. Mana fuels precision payoffs\nand primal magic.",
	"warrior": "Flexible frontliner. Rage builds through attack and pain.",
	"mage": "Glass cannon. Fire that spreads, frost that controls, and\nraw Resonance banked for devastating payoffs.",
	"cleric": "Divine vessel of the light — smite, mend, and shepherd every ally.",
}
