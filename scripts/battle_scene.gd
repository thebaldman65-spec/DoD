# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# THE FIGHT's FLOW, AND THE SCRIPT `scenes/battle.tscn` ATTACHES: the fight's start and the spawn, the turn loop,
# the hero's and the enemy's turns, the debug menu and the keyboard.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle_menus.gd"

func _ready() -> void:
	sim_target = int(OS.get_environment("DOD_SIM"))
	run_sim = int(OS.get_environment("DOD_SIM_RUN")) > 0
	sim = sim_target > 0 or run_sim
	sweep = sim_target > 0 and OS.get_environment("DOD_SIM_SWEEP") == "1"
	if run_sim and not RunSim.active:
		RunSim.begin(Run, int(OS.get_environment("DOD_SIM_RUN")))
	# DOD_SIM_RELICS="dragonbone,whetstone" arms a relic loadout for
	# standalone sims (the loadout-spread harness; relic hooks read
	# Run.active_relics regardless of Run.active). Run-sim mode arms its
	# relics at the draft instead — overriding here every battle would
	# clobber relics granted mid-run by events.
	# **BATCH IV §2 — AND ONLY A STANDALONE SIM ARMS IT.** It read `not run_sim` alone, so in a
	# PLAYER's fight, which is not a run sim either, an export left in his shell replaced the relics
	# he had drafted at every battle's open, and nothing said so (the sweep of every environment
	# read found it beside DV32's two; `check_iv` §2).
	if sim and not run_sim and OS.get_environment("DOD_SIM_RELICS") != "":
		Run.active_relics = OS.get_environment("DOD_SIM_RELICS").split(",")
		# BATCH KD — and handed as the bot hands a run's (`RunSim.hand_owed_relics`), so a held one pays its holder.
		Run.relic_holders = {}
		RunSim.hand_owed_relics(Run)
	# DOD_SIM_GRANT_ALL=1: full-kit sims (every talent/trophy ability
	# pre-granted) — the default measures real gated progression.
	# **BATCH IV §2 — A SIM'S ARM, AND ONLY A SIM'S (DV32).** It armed the player's own debug
	# toggle (All Class Abilities Unlocked) with no gate, so a player with the export set played
	# every card of his class pool and his lineage's boss pool pre-granted, and nothing on screen
	# told him. Gated on `sim` — a standalone sim's and a run sim's alike, both of which the
	# arm is documented for (`sim.sh`).
	if sim and OS.get_environment("DOD_SIM_GRANT_ALL") == "1":
		Run.debug_grant_all = true
	autoplay = sim or OS.get_environment("DOD_AUTOPLAY") == "1"
	# DOD_ENEMIES_OFF=1 arms the "Enemy attacks OFF" debug toggle from the
	# environment so headless tests can exercise the skip path.
	if OS.get_environment("DOD_ENEMIES_OFF") == "1":
		debug_enemies_off = true
	# DOD_SIM_DEBUG=1 echoes every combat-log line even in sim mode — the
	# tail of a hung run names the exact action that never resolved.
	# BATCH IV §2 — the sim-family flag is a sim's: a player's fight never reads it.
	debug_prints = (autoplay and not sim) \
		or (sim and OS.get_environment("DOD_SIM_DEBUG") == "1")
	if sim:
		Engine.max_fps = 0
		if sim_started_ms == 0:
			sim_started_ms = Time.get_ticks_msec()
	# BATCH FT — SANCTITY'S EVENT LEDGER IS STATIC, SO A BATTLE HAS TO OPEN IT.
	# "From any source, on anyone" means one count rather than one per holder,
	# and one count means one place that clears it. Without this line the second
	# battle in a process — every sim, and every gate that spawns twice — would
	# start on the first one's tally. It sits above `_spawn_units`, which is the
	# first thing that can apply a status.
	BattleUnit.reset_sanctity()
	_init_items()
	_build_arena()
	_build_ui()
	_build_sfx_pool()
	_spawn_units()
	# BATCH KE §1 — the warband as spawned: a Rootbound body with its grove standing wears the chip from the first turn.
	_sync_rootbound()
	if Run.readout_wanted():
		_readout = load("res://scripts/readout.gd").new()
		_readout.begin(Run, self, heroes, Run.readout_is_player())
	if run_sim:
		# Measure both sides as spawned — talents, scaling and slot
		# multiplier live (the run report's power table).
		RunSim.note_battle_start(Run, heroes, enemies, sim_stats)
	if _debug_allowed():
		_build_debug_panel()
	if not sim:
		# Boss fights open with the entry tune, capped so the battle track
		# doesn't keep the fight waiting.
		if Run.active and Run.encounter.get("type", "") == "boss":
			Music.play_intro_then("boss_intro", "battle", 4.0)
		else:
			Music.play("battle")
	_run_battle()


# ---------- setup ----------

# BATCH CT §1: the pouch is a SLOT LIST now, so the battle copy is keyed off
# `Run.items` — the types the party actually HOLDS — rather than off every id
# that exists. A held slot whose stack has run to zero is still a slot and
# still appears (greyed): it is only freed by a discard or a sale, which is
# the half of the cap that makes it bind.
#
# The `defaults` branch is the no-run case (a scene opened directly, the
# battle tests). It had an entry per id and would now be a missing-key crash
# for the three new ones, so it names its four types and is read the same way
# a live pouch is.
func _init_items() -> void:
	var defaults := {"health": 2, "mana": 1, "bomb": 1, "revive": 1}
	var pouch: Dictionary = Run.items if Run.active else defaults
	for id in pouch:
		if not Run.ITEM_INFO.has(id):
			continue  # a save from a build that knew an id this one does not
		items[id] = [Run.ITEM_INFO[id][0], int(pouch[id]), Run.ITEM_INFO[id][1]]


func _build_arena() -> void:
	var bg := ColorRect.new()
	bg.position = Vector2(-200, -100)
	bg.size = Vector2(1936, 1064)
	bg.color = Color(0.09, 0.07, 0.11)
	add_child(bg)
	# Battle background art per zone, scaled uniformly to cover the view.
	var bg_by_zone := {
		"Forest of Old": "res://assets/backgrounds/battle_background_1.png",
		# ART PREVIEW — the Scarlands fight on the new 640x360 painting, shown at exactly 2x (below), where a window
		# draws it; headless (every gate) keeps the zone's own art.
		"The Scarlands": "res://assets/backgrounds/test/scarlands_battle_v2.png" if Look.skin_on() \
			else "res://assets/backgrounds/battle_background_scarlands.png",
		# BATCH KM — THEIR OWN ART (the designer's images, 28 November), where JS §1 and JW §1 named the Forest's a placeholder.
		"The Frozen Plains": "res://assets/backgrounds/battle_background_frozen_plains.png",
		"The Drowned Barrow": "res://assets/backgrounds/battle_background_drowned_barrow.png",
	}
	var zone: String = Run.zone_name if Run.active else "Forest of Old"
	var tex: Texture2D = load(bg_by_zone.get(zone, bg_by_zone["Forest of Old"]))
	var art := Sprite2D.new()
	art.texture = tex
	# BATCH KL tinted the two zones that wore the Forest's art here; since KM each fights on its own (`Run.PLACEHOLDER_TINT`
	# tints the map's and the event screen's art alone).
	# Zoomed out as far as the screen allows: the smallest scale that still
	# fills the 1536x864 view (plus the ±8px screen-shake margin). Any
	# smaller would show void at the edges. The real fix for oversized
	# scenery is background art authored to the Berserker resolution template.
	var cover := maxf(1552.0 / tex.get_width(), 880.0 / tex.get_height())
	# feat/1080p — pixel art authored at half the window (960x540) is drawn at exactly 2 px a pixel (1.6 UI units, times the
	# stretch scale's 1.25), never at the cover's 1.62, so every source pixel is a 2x2 block; the screen shake may then show
	# the dark ground at the edges. The 640x360 test painting is drawn at 3 px a pixel the same way.
	if tex.get_size() * 1.6 == Look.SCREEN:
		cover = 1.6
	elif tex.get_size() * 2.4 == Look.SCREEN:
		cover = 2.4
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.scale = Vector2(cover, cover)
	art.position = Look.SCREEN / 2.0
	add_child(art)
	# Camera at 1:1 so the whole battle scene is visible (sprites are scaled
	# up to compensate; UI is on a CanvasLayer and unaffected).
	cam = Camera2D.new()
	cam.position = Look.SCREEN / 2.0
	cam.zoom = Vector2(1.0, 1.0)
	add_child(cam)
	cam.make_current()


func _spawn_units() -> void:
	var hero_keys := ["warrior", "mage", "cleric", "hunter"]
	if Run.active:
		hero_keys = []
		for member in Run.party:
			hero_keys.append(member["key"])
	# DOD_SIM_SPECS="berserker,cryomancer,inquisitor,beastmaster" overrides the
	# specs used by autoplay/sim battles (order: warrior, mage, cleric, hunter).
	var default_specs := ["swordmaster", "pyromancer", "holy", "sharpshooter"]
	var sim_specs := default_specs
	# BATCH IV §2 — read only where it is used: a bot battle outside a run (a run's heroes are its party's).
	var env_specs := "" if Run.active else OS.get_environment("DOD_SIM_SPECS")
	if env_specs != "":
		sim_specs = Array(env_specs.split(","))
		# A short list used to index past the end at spawn — _spawn_units
		# aborted mid-loop and the enemy-less battle counted as a hollow
		# 0.2s "victory". Pad with the defaults and say so instead.
		while sim_specs.size() < hero_keys.size():
			var pad: String = default_specs[mini(sim_specs.size(), 3)]
			push_warning("DOD_SIM_SPECS: %d entries for %d heroes — slot %d padded with %s"
				% [sim_specs.size(), hero_keys.size(), sim_specs.size() + 1, pad])
			sim_specs.append(pad)
	# Batch W (DOD_SIM_ROTATE=1): cycle the spec in each class slot across
	# successive battles so all twelve specs get measured. Standalone/sweep
	# battles only — run sims rotate per RUN in RunSim.start_run (a mid-run
	# spec change would be a different game). Overrides DOD_SIM_SPECS.
	if not Run.active and OS.get_environment("DOD_SIM_ROTATE") == "1":
		sim_specs = Classes.rotated_specs(sim_done)
	var name_counts := {}
	for i in hero_keys.size():
		var cfg := Classes.hero_config(hero_keys[i])
		var base_hp: int = cfg["max_hp"]  # node scaling works off the base
		cfg["hero_key"] = hero_keys[i]
		var spec := ""
		if Run.active and i < Run.party.size():
			spec = Run.party[i].get("spec", "")
		elif autoplay:
			spec = sim_specs[i]
		# (The TESTING AID Batch 31 asked for — pre-grant what a hero would have
		# to earn — is `Run.debug_grant_all`, read below where the earned cards
		# go on. It was a const flipped by hand until the map burger took it;
		# BATCH HJ §3 made its scope the hero's class pool.)
		#
		# BATCH GK — THE ENGINES THIS HERO HOLDS, which is what `passive_id` was
		# stamped from the spec to say. A run hero holds what his core rune
		# slots hold, and that can be none; a bot battle outside a run
		# (DOD_SIM_SPECS) holds its spec's own engine, the pick the sim makes at
		# class selection. **THE OPENING KIT IS `Classes.opening_kit`'s** — the
		# class kit, the lineage's abilities, and every held engine's enablers,
		# which travel with it and leave with it.
		var engines: Array = []
		if Run.active and i < Run.party.size():
			engines = Runes.held_engines(Run.party[i])
		elif autoplay and spec != "":
			engines = [Classes.engine_of_spec(spec)]
		cfg["engines"] = engines
		cfg["abilities"] = Classes.opening_kit(hero_keys[i], spec, engines)
		# Arcane Resonance is the Arcanist's ENGINE and rides it (GK).
		if engines.has("resonance"):
			cfg["second_resource_name"] = "Resonance"
			cfg["second_resource"] = 0
			cfg["second_max"] = 5
		# Mercy is the Holy Cleric's ENGINE and rides it (GK).
		if engines.has("mercy"):
			cfg["second_resource_name"] = "Mercy"
			cfg["second_resource"] = 0
			cfg["second_max"] = 5
		# LINEAGE RULING — the hero goes by "Class · Core" (`Classes.hero_title`); his stat block
		# is his class's, already in the config, and a held core adds its Block or parry.
		cfg["unit_name"] = Classes.member_title(Run.party[i]) if Run.active and i < Run.party.size() \
			else Classes.hero_title(hero_keys[i], engines)
		Classes.apply_core_stats(cfg, engines)
		if spec != "":
			# Specs with their own battle art override the shared Soldier sheet.
			if SPEC_ART.has(spec):
				for art_key in SPEC_ART[spec]:
					cfg[art_key] = SPEC_ART[spec][art_key]
		# BATCH GK — EARNED CARDS AND THE CLASS TREE NO LONGER WAIT ON A SPEC. A
		# hero who took a spine at class selection has no lineage and still
		# carries what he drafted and wears what his class bought.
		if Run.active and i < Run.party.size():
			# Earned abilities (mini-boss and boss picks) go on BEFORE the
			# tree: several talents MODIFY an ability rather than grant
			# it, and every `upgrade` path (Batch AK's Lunge and Execute,
			# Batch AJ's Battle Shout and Rampage) asks whether the copy
			# was ALREADY in the kit — a question only this ordering can
			# answer. apply_from_tree refuses to double-grant either way.
			#
			# **BATCH EG §2 — THE LOADOUT, NOT THE POOL.** This is the one
			# question in the project that wants `bm_equipped`: what the
			# hero CARRIES into this fight. Every other reader of the two
			# sets is asking what he OWNS, and owns is `bm_abilities`.
			# `equipped_ability_names` reads the pool when nothing has ever
			# been benched, so a member dict written before EG spawns
			# exactly as it always did.
			#
			# **BATCH GT §3 — LESS WHAT SITS OUT.** A carried card that cannot
			# be cast without an engine this hero no longer holds is left out
			# of the fight and kept (`Classes.SITS_OUT`, ruled); the hero sheet
			# asks the same door, so the two cannot disagree.
			for bm_name in Run.seated_ability_names(Run.party[i]):
				var bm_ab := Classes.spec_pool_ability(spec, bm_name)
				if bm_ab != null and not cfg["abilities"].any(
						func(a): return a.display_name == bm_ab.display_name):
					cfg["abilities"] = cfg["abilities"] + [bm_ab]
			Talents.apply_from_tree(cfg, Run.party[i].get("tree", []),
				Run.party[i].get("talents", {}), Run.party[i])
		elif autoplay and spec != "":
			# DOD_SIM_TALENTS="bz_bloodcraze:3,wd_toughness:2" force-learns
			# talents on bot heroes whose spec tree holds the id (test hook).
			var env_talents := OS.get_environment("DOD_SIM_TALENTS")
			if env_talents != "":
				var t_tree := Talents.generate_tree(spec, hero_keys[i])
				var t_learned := {}
				for pair in env_talents.split(","):
					var bits: PackedStringArray = pair.split(":")
					if not Talents.node_in_tree(t_tree, bits[0]).is_empty():
						t_learned[bits[0]] = int(bits[1]) if bits.size() > 1 else 1
				if not t_learned.is_empty():
					Talents.apply_from_tree(cfg, t_tree, t_learned)
			# DOD_SIM_ABILITIES="Resurrection,Divine Plea" appends pending
			# talent abilities (defs in Classes) to the bot hero whose spec
			# will own them — a test hook for talent-gated kit pieces whose
			# tree isn't designed yet (Holy only, for now).
			var env_abs := OS.get_environment("DOD_SIM_ABILITIES")
			if env_abs != "" and spec == "holy":
				for ab_name in env_abs.split(","):
					var pending := Classes.pending_talent_ability(ab_name.strip_edges())
					if pending != null:
						cfg["abilities"] = cfg["abilities"] + [pending]
			# The same hook feeds either earnable pool, by name.
			if env_abs != "":
				for ab_name in env_abs.split(","):
					var bm_pending := Classes.spec_pool_ability(spec, ab_name.strip_edges())
					if bm_pending != null and not cfg["abilities"].any(
							func(a): return a.display_name == bm_pending.display_name):
						cfg["abilities"] = cfg["abilities"] + [bm_pending]
		# Review aid: pre-grant every card this hero could earn when the
		# map-burger DEBUG toggle ("All Class Abilities Unlocked") is armed.
		# Dedupe keys on display_name, so an earned copy never doubles up.
		#
		# **BATCH HJ §3 — THE CLASS POOL, RULED BY THE DESIGNER.** From AU §5
		# to HJ this granted ONE LINEAGE — its boss pool and its draft shelf —
		# because a hero then WAS a lineage, and handing an Arcanist the
		# Pyromancer's cards was a sibling's kit in his hands. **GP made a
		# class's shelves one pool**: every Mage drafts the Pyromancer's shelf,
		# so the lineage scope granted less than a hero can hold, and every
		# class-wide shelf holds cards besides. The grant is his CLASS's one
		# draft pool now (`Classes.draft_pool`), whatever lineage he took — a
		# hero who took a spine draws that pool too, so he is granted it — plus
		# his lineage's BOSS pool, which the merge did not merge (GP): a
		# spine-taker has none. **What stays out is a card only a sibling can
		# reach**: a sibling's boss card his class pool does not hold. The
		# engine and pet gates are the OFFER's (`Classes.offerable`) and are not
		# asked here — a card the usability door refuses without its engine is
		# granted and refused on its button, which is what the game does with
		# it. The node summoner and a real reward still reach every card.
		# DO NOT BUILD A SECOND TOGGLE.
		if Run.debug_grant_all:
			# The one tree grants nothing since FX (a talent may not grant an
			# ability); the walk is kept for the day a node does, on a lineage's
			# tree as it always was.
			if spec != "":
				for tn in Talents.generate_tree(spec, hero_keys[i]):
					var tn_pay: Dictionary = tn.get("payload", {})
					var tn_grant: Ability = null
					if tn_pay.has("new_ability"):
						tn_grant = Ability.make(tn_pay["new_ability"])
					elif tn_pay.has("grant_ability"):
						tn_grant = Classes.pending_talent_ability(tn_pay["grant_ability"])
					if tn_grant != null \
							and not cfg["abilities"].any(func(a): return a.display_name == tn_grant.display_name):
						cfg["abilities"] = cfg["abilities"] + [tn_grant]
			# BATCH BO put the DRAFT pool in the toggle, for the reason the
			# toggle exists at all — an "all unlocked" that skipped cards would
			# be a testing aid that lies — and HJ widened it to the pool the
			# draft reads.
			var granted_pool: Array = Classes.boss_pool(String(hero_keys[i])) \
				+ Classes.draft_pool(String(hero_keys[i]))
			for pool_name in granted_pool:
				var pool_ab := Classes.spec_pool_ability(spec, pool_name)
				if pool_ab != null \
						and not cfg["abilities"].any(func(a): return a.display_name == pool_ab.display_name):
					cfg["abilities"] = cfg["abilities"] + [pool_ab]
		# Class passives (every spec of the class, and before awakening).
		match hero_keys[i]:
			"cleric":
				# BATCH HO §0 — HOLY CONDUIT ADDS ITS SHARE TO THE DEFAULT THE CONFIG
				# CARRIES. It SET the total until HO, which is what made the Cleric the
				# only hero a healing payload added to rather than replaced.
				cfg["healing_received_mult"] = float(cfg.get("healing_received_mult", 1.0)) \
					+ 0.15  # Holy Conduit
			"mage":
				cfg["mana_regen_bonus"] = 10          # Evocation
		# (Warrior: Threatening Presence lives in enemy targeting;
		#  Hunter: Tracker sets his opening initiative below.)
		name_counts[cfg["unit_name"]] = name_counts.get(cfg["unit_name"], 0) + 1
		if hero_keys.count(hero_keys[i]) > 1:
			cfg["unit_name"] = "%s %d" % [cfg["unit_name"], name_counts[cfg["unit_name"]]]
		if Run.active and i < Run.party.size():
			# BATCH HL §6 — THE FOUR RIDE THE CTX, so a payload's condition can read the
			# party (`Talents.party_condition_met`); it is evaluated here, once.
			# BATCH HP §1 — AND A LIVE PAYLOAD IS LEFT FOR THE BATTLE'S DOOR (`LIVE_DOOR`):
			# its condition is read as the fight runs, so it is written onto the built
			# heroes once the field is laid (`_open_live_payloads`), never stamped here.
			var pay_ctx := {"learned": Run.party[i].get("talents", {}), "member": Run.party[i],
				"party": Run.party, Talents.LIVE_DOOR: true}
			for rune in Run.party[i].get("runes", []):
				if rune.get("equipped", false):
					Talents.apply_payload(cfg, rune["payload"], 1, pay_ctx)
					var rc_live := _live_kind(rune["payload"], pay_ctx)
					# Batch AA roll call: most spec runes ride an EXISTING
					# talent counter, so their effect surfaces on that
					# talent's proc line rather than one of their own. One
					# grep-stable "Rune:" line at spawn means every equipped
					# rune is still visible in a log a tester pastes back.
					# BATCH GX — AND WHETHER IT IS PAYING. **THE ASYMMETRY THE
					# CARD LAYER NEVER HAD**: a card that sits out is simply
					# absent from the fight, so GT had nothing to mark here,
					# but a rune that sits out is still equipped and its
					# payload is still applied — so it was named in the log of
					# a fight it paid nothing in. **THE CLAUSE IS TAKEN
					# FROM `Run.rune_sits_out_note` RATHER THAN WRITTEN**:
					# its first sentence (`Run.note_first_sentence`, HL §2 — its
					# first two lines until a core rune's name took a line of its
					# own) — the sentence
					# that says it sits out and which rune brings it back. The
					# screens show every line; a log line does not need the
					# two about the slot, and building this from the note is
					# what stops the log becoming a second phrasing to keep in
					# step (`check_gx` §3c asserts it against the note itself).
					var rc_id := String(rune.get("id", ""))
					var rc_tail := ""
					var rc_worn: Array = Run.worn_rune_ids(Run.party[i])
					# BATCH HL §2 — THE NOTE'S FIRST SENTENCE, NOT ITS FIRST TWO LINES: a
					# core rune's name sits on a line of its own since "(core)" joined it.
					if Runes.sits_out(rc_id, Runes.held_engines(Run.party[i]), rc_worn, Run.party_builds()):
						rc_tail = " — %s" % Run.note_first_sentence(Run.rune_sits_out_note(rc_id,
								Runes.held_engines(Run.party[i]), rc_worn))
					# BATCH HL §6 — AND A RUNE WHOSE CONDITION DOES NOT HOLD PAYS NOTHING, SO
					# THE LOG SAYS SO rather than naming it in a fight it is inert in (GX's
					# rule). No worn hero rune carries a condition today.
					# BATCH HP §1 — A LIVE ONE'S TAIL WAITS FOR THE OPENING READ: whether it
					# pays is decided once the field is laid, by the door that pays it.
					var rc_cond: Dictionary = (rune["payload"] as Dictionary).get("condition", {})
					if rc_live == "spawn":
						rc_cond = Talents.spawn_half(rc_cond)
					if rc_tail == "" and rc_live == "refused":
						rc_tail = " — %s" % LIVE_REFUSED_TAIL
					elif rc_tail == "" and rc_live != "live" and not Talents.condition_met(rc_cond, pay_ctx):
						rc_tail = " — %s" % CONDITION_UNMET_TAIL
					_rune_roll_call.append("%s: %s%s" % [cfg["unit_name"], rune["name"], rc_tail])
					if rc_live == "live":
						_live_pending.append({"name": String(rune["name"]), "who": String(cfg["unit_name"]),
							"seat": i, "payload": rune["payload"], "roll": _rune_roll_call.size() - 1,
							"tailed": rc_tail != ""})
			# BATCH HK §4 — THE PARTY SLOT'S RUNE, ON EVERY HERO. A party rune is worn by
			# the party, so its payload is applied to each of the four through the same
			# door every rune uses, at the same moment: the one party-level mechanism this
			# game has is "every hero" — and since HL §6 its condition can read the four
			# (`ctx.party`), once, here. **A HERO,
			# NOT AN ALLY** — this is the spawn of the four, and a companion does not
			# exist yet (CV §4's first structural reason). Named once in the roll call,
			# not once a hero.
			for pr in Run.party_runes:
				var pr_d: Dictionary = pr
				if not bool(pr_d.get("equipped", false)):
					continue
				Talents.apply_payload(cfg, pr_d.get("payload", {}), 1, pay_ctx)
				if i == 0:
					# BATCH HP §1 — A LIVE CREST PAYLOAD IS REGISTERED ONCE, for all four, and
					# its tail waits for the opening read (the hero runes' rule above).
					var cr_live := _live_kind(pr_d.get("payload", {}), pay_ctx)
					var cr_cond: Dictionary = (pr_d.get("payload", {}) as Dictionary).get("condition", {})
					if cr_live == "spawn":
						cr_cond = Talents.spawn_half(cr_cond)
					var cr_tail := ""
					if cr_live == "refused":
						cr_tail = " — %s" % LIVE_REFUSED_TAIL
					elif cr_live != "live" and not Talents.condition_met(cr_cond, pay_ctx):
						cr_tail = " — %s" % CONDITION_UNMET_TAIL
					_rune_roll_call.append("the crest: %s%s" % [String(pr_d.get("name", "")), cr_tail])
					if cr_live == "live":
						_live_pending.append({"name": String(pr_d.get("name", "")), "who": "the crest",
							"seat": -1, "payload": pr_d.get("payload", {}),
							"roll": _rune_roll_call.size() - 1, "tailed": false})
			# BATCH HC §5 — AND A SLOTTED ENGINE RUNE THAT SITS OUT IS NAMED IN THE SAME
			# ROLL CALL, WITH THE SAME CLAUSE (ruled: GX's tell, the same surfaces). An
			# engine is not otherwise in this list — its chip names it — so a Rune of
			# the Beastmaster slotted beside the Rune of the Sharpshooter would open a
			# fight it pays nothing in with nothing in the log to say so.
			for eng_rune in Run.party[i].get("engines", []):
				var eg_d: Dictionary = eng_rune
				var eg_id := String(eg_d.get("id", ""))
				var eg_held: Array = Runes.held_engines(Run.party[i])
				if bool(eg_d.get("equipped", false)) and Runes.sits_out(eg_id, eg_held, [], Run.party_builds()):
					_rune_roll_call.append("%s: %s — %s" % [cfg["unit_name"],
						eg_d.get("name", ""),
						Run.note_first_sentence(Run.rune_sits_out_note(eg_id, eg_held))])
			# Mini-boss ability upgrades (Batch AP) — the FIRST thing that reads
			# `upgrades`, which Batch AN recorded and nothing acted on. It runs
			# LAST of everything that touches an ability, and that is the point:
			# several talents (and a rune or two) SET a field rather than add to
			# it — the Resonant Hymn node sets Hymn of Hope's cost to 25 — so an
			# Effortless applied earlier would be silently overwritten. The
			# return names what actually landed; the ability tooltip reads it.
			# Batch AU §1: the third argument is every ability whose TREE NODE
			# collided with an already-owned copy. The node owes an upgrade,
			# and this is the position that owes it — last, after everything
			# that could overwrite it.
			cfg["ability_upgrades"] = Run.apply_upgrades(Run.party[i], cfg["abilities"],
				cfg.get(Talents.FALLBACK_KEY, []))
		# SECOND-RESOURCE CEILINGS — derived LAST, from whatever cfg holds by
		# now. Batch AA moved this block down from above the class passives:
		# it used to run before runes applied, so a rune writing
		# resonant_core_ranks / mercy_cap_bonus / zealous_mercy (or the
		# Sharpshooter's Focus flags) was read too early and did NOTHING —
		# exactly the silent dud the rune schema exists to prevent. Talent
		# behaviour is unchanged: talents already applied further up.
		# RUNAWAY RESONANCE HAS NO CEILING AT ALL (Batch AT) — not a talent-
		# raised one, not a capstone-removed one. 99 is "never reached in
		# practice"; the nameplate bar reads against BattleUnit's
		# RESONANCE_BAR_REF instead, because a bar with no maximum has nothing
		# to fill. resonant_core_ranks no longer touches this: the node buys
		# an extra stack on the first cast of each turn now.
		if engines.has("resonance"):
			cfg["second_max"] = 99
		# Mercy: Martyr's Vigor moves the ceiling, Zealous Light the start.
		if engines.has("mercy"):
			cfg["second_max"] = 5 + int(cfg.get("mercy_cap_bonus", 0))
			cfg["second_resource"] = mini(int(cfg.get("zealous_mercy", 0))
				+ int(cfg.get("rune_zealous_mercy", 0)),
				int(cfg["second_max"]))
		# Focus is the Sharpshooter's second resource, and BATCH AZ TOOK ITS
		# CEILING AWAY. `second_max` carries the FOCUS_UNCAPPED sentinel for him
		# now — Spray of Arrows is the ONE node that still hands the meter a
		# number, and that cap IS its cost. Opening Volley says what he walks in
		# holding, and it is ADDITIVE (the node 150, the Rune of the Long Draw
		# another 60), so each pays its advertised number alone and both stacked.
		if engines.has("lethal_aim"):
			cfg["second_resource_name"] = "Focus"
			cfg["second_max"] = 50 if cfg.get("spray", 0) > 0 else FOCUS_UNCAPPED
			var ss_open := int(cfg.get("opening_volley", 0)) \
				+ int(cfg.get("rune_opening_volley", 0))
			if int(cfg["second_max"]) >= 0:
				ss_open = mini(ss_open, int(cfg["second_max"]))
			cfg["second_resource"] = ss_open
		# Relic hooks (see the audit atop relics.gd): numeric boons
		# aggregate across the relics THIS HERO HOLDS (BATCH KD — a relic belongs
		# to one hero: `Run.hero_relic_add`, hero i's own sum; a held relic nobody
		# holds yet pays nobody). Outside the Run.active gate so DOD_SIM_RELICS
		# loadouts drive the same code in standalone sims.
		# feat/fight-modifiers — hero_damage lands here, in the field the strike loop reads, as the relics' does below.
		cfg["dmg_bonus"] = cfg.get("dmg_bonus", 0.0) + _fm_spawn_damage(i, hero_keys)
		# feat/event-ossuary — the Silt Crown: every hero's damage, by the wounds the whole line-up carries as the fight opens.
		cfg["dmg_bonus"] = cfg.get("dmg_bonus", 0.0) + Run.relic_add("wound_silt_dmg") * Run.party_wound_count()
		if not Run.hero_relics(i).is_empty():
			cfg["dmg_bonus"] = cfg.get("dmg_bonus", 0.0) \
				+ Run.hero_relic_add(i, "hero_attack_mult")
			var relic_types := Run.hero_relic_dict(i, "dmg_type_mult")
			if not relic_types.is_empty():
				var bonuses: Dictionary = cfg.get("type_dmg_bonus", {})
				for dtype in relic_types:
					bonuses[dtype] = float(bonuses.get(dtype, 0.0)) + relic_types[dtype]
				cfg["type_dmg_bonus"] = bonuses
			cfg["max_hp_pct"] = cfg.get("max_hp_pct", 0.0) \
				+ Run.hero_relic_add(i, "hero_max_hp_mult")
			cfg["armor"] = float(cfg.get("armor", 0.0)) + Run.hero_relic_add(i, "hero_armor_add")
			cfg["speed"] = float(cfg.get("speed", 100.0)) + Run.hero_relic_add(i, "hero_speed_add")
			cfg["crit_bonus"] = cfg.get("crit_bonus", 0.0) + Run.hero_relic_add(i, "hero_crit_add")
			cfg["constitution"] = int(cfg.get("constitution", 100)
				+ Run.hero_relic_add(i, "hero_con_add"))
			var relic_resists := Run.hero_relic_dict(i, "hero_resist_add")
			if not relic_resists.is_empty():
				var res: Dictionary = cfg.get("resists", {})
				for dtype in relic_resists:
					res[dtype] = float(res.get(dtype, 0.0)) + relic_resists[dtype]
				cfg["resists"] = res
		# ASHEN SKIN (Pyromancer, Inferno row 2 — BATCH BS §3). The fire
		# resistance clause moved down the lane from Kiln-Forged, which now
		# refuses death instead; the SITE is unchanged and for the unchanged
		# reason — resists are a dict entry and payloads only write scalars, so
		# it lands here beside the relic resist block, OUTSIDE the Run.active
		# gate so a standalone sim sees it too. Its other half (a Burn tick he
		# applied heals him) lives in the DoT tick loop.
		if int(cfg.get("ashen_skin", 0)) > 0:
			var ash_res: Dictionary = cfg.get("resists", {})
			ash_res["fire"] = float(ash_res.get("fire", 0.0)) \
				+ 0.01 * int(cfg["ashen_skin"])
			cfg["resists"] = ash_res
		# Percentage HP talents (Inner Faith, Unwavering Faith) apply after
		# every flat bonus.
		cfg["max_hp"] = int(round(cfg["max_hp"] * (1.0 + cfg.get("max_hp_pct", 0.0))))
		# Toughness (Warden talent): Constitution grows with bulk.
		if cfg.get("toughness_ranks", 0) > 0:
			cfg["constitution"] = int(cfg.get("constitution", 100)
				+ 0.25 * cfg["toughness_ranks"] * cfg["max_hp"])
		# Node scaling: +2% of BASE Attack and HP per combat node won this
		# run (linear). Armor/resists/speed/constitution/crit/block/parry
		# never scale (Toughness above reads the unscaled HP for the same
		# reason).
		if Run.active and Run.combat_wins > 0:
			cfg["attack"] = int(round(int(cfg.get("attack", 100))
				* (1.0 + 0.02 * Run.combat_wins)))
			cfg["max_hp"] = int(cfg["max_hp"]) \
				+ int(round(base_hp * 0.02 * Run.combat_wins))
		# Event boons/curses: attack_pct effects bank a permanent-for-run
		# multiplier on the party member (Events "attack_pct" verb).
		if Run.active and i < Run.party.size():
			# THE FORGE-BELL — and the shift that lasts only until the zone ends (`Events.zone_attack_pct`).
			var ev_atk: float = float(Run.party[i].get("event_attack_pct", 0.0)) + Events.zone_attack_pct(Run, Run.party[i])
			if ev_atk != 0.0:
				cfg["attack"] = int(round(int(cfg["attack"]) * (1.0 + ev_atk)))
			# BATCH LD — LASTING WOUNDS: each wound the hero carries takes its share off the figure it weakens, after
			# the growth and the events' shift, before the unit is made (`Run.apply_wounds`, the one reader).
			Run.apply_wounds(cfg, Run.party[i])
		# Heroes with their own art keep original colors — no slot tint.
		var hero_tint: Color = Classes.HERO_TINTS[i]
		if SPEC_ART.has(spec):
			hero_tint = Color.WHITE
		# ART PREVIEW — a class with its own test art (`CLASS_ART`) wears it, untinted; a lineage with art of its own
		# (`SPEC_ART`, the Berserker's) keeps it.
		if CLASS_ART.has(hero_keys[i]) and not SPEC_ART.has(spec):
			for art_key in CLASS_ART[hero_keys[i]]:
				cfg[art_key] = CLASS_ART[hero_keys[i]][art_key]
			hero_tint = Color.WHITE
		var u := _make_unit(cfg, HERO_SLOTS[i], hero_tint, _hero_plate_pos(i))
		u.crit_bonus = cfg.get("crit_bonus", 0.0)
		u.parry_bonus = cfg.get("parry_bonus", 0.0)
		# BATCH HO §0 — A HERO'S CONFIG CARRIES THE BASELINE, SO THIS IS A NUMBER AND
		# NEVER THE SENTINEL. Floored: a price that took it below nothing would read
		# as the sentinel at the roll and hand the baseline back.
		u.parry_chance = maxf(float(cfg.get("parry_chance", PARRY_CHANCE)), 0.0)
		u.below_half_cb = _on_hero_below_half
		# feat/event-duel — the Essences the hero won at the Duel at the Cairn ride the member for the run.
		if Run.active and i < Run.party.size():
			u.essences = (Run.party[i].get("essences", []) as Array).duplicate(true)
		# BATCH FK — the two FK crossings, wired beside the Mercy one because
		# they are the same split: the unit owns WHEN a line is crossed, the
		# battle owns what happens.
		u.last_word_cb = _on_last_word
		u.heal_above_half_cb = _on_hero_healed_above_half
		# BATCH GK — ONE CHIP PER HELD ENGINE, in slot order; the first keeps the
		# id the one spec passive always used (`engine_chip_id`).
		# BATCH IE §2a — A CHIP IS NOT A STATUS (ID's ruling 2): laid through the status door it
		# was a Sanctity event and a float (a die) for every engine a hero held, at every spawn.
		# It is drawn now as the rune chips are — nothing ticks, dispels or counts it
		# (`BattleUnit.set_engine_chip`).
		for pid in u.engines:
			# BATCH CL §1 — resolved against the unit that was just spawned. Four
			# specs overwrite this chip live in `refresh_bars` (bloodrage, heavy
			# plating, seasoned and now resonance); the other eight read THIS
			# string for the whole fight, so its tokens have to resolve here or
			# they never resolve at all.
			u.set_engine_chip(String(pid), Classes.engine_title(String(pid)), "★",
				Color(0.9, 0.78, 0.4), Classes.resolve_values(
					Classes.engine_desc(String(pid)),
					Classes.value_ctx_from_unit(u)))
		# BATCH JZ §4 — Momentum, Channel and Sanctity open at their count, `0/cap`, not ★.
		u.refresh_meter_chips()
		# BATCH ID §3 — THE CLASS PASSIVE'S CHIP IS DELETED (ID §0.1, the designer's). It was a
		# status laid on every hero at the spawn, tagged ◆, for a payout that never turns off; a
		# chip is for a payout that turns on and off (HZ §1d), and the passive is read where it
		# always was — the hero sheet's *Class:* line and the class-selection card. **Laid as a
		# status it was also a Sanctity event and a float on every hero at every spawn** (four
		# events and four `randf_range` a battle), so its going moves the Hierophant's count and
		# every seeded die by those four — measured and reported at ID, not compensated.
		# Always-on talent buffs carry permanent chips with live counters
		# (Iron Will refreshes in unit.gd).
		# BATCH IG §1 — a display chip: drawn, never laid through the status door.
		if u.iron_will_ranks > 0:
			u.set_display_chip("iron_will", "Iron Will", "-0%",
				Color(0.82, 0.58, 0.36), "")
		# BATCH LD — a chip for each kind of wound the hero carries: drawn, never laid through the status door (IE §2a).
		if Run.active and i < Run.party.size():
			_lay_wound_chips(u, Run.party[i])
		if Run.active and i < Run.party.size():
			# BATCH GH — A HERO WHO FELL IN THIS FIGHT AND WAS QUIT AWAY FROM COMES
			# BACK DOWN. The floor of 1 stays for the spawn itself, so every stamp
			# below reads him exactly as the fight's opening did; he falls once the
			# field is built (`_lay_down_the_fallen`), and no death of his fires.
			if int(Run.party[i]["hp"]) <= 0:
				_fallen_at_spawn.append(u)
			u.hp = clampi(Run.party[i]["hp"], 1, u.max_hp)
			if u.resource_name == "Mana":
				u.resource = clampi(Run.party[i].get("mana", u.resource), 0, u.max_resource)
			# BATCH FK — the two SECOND-resource carries, read back at the one
			# site the member's banked state reaches the unit. Both are cleared
			# as they are read, so a bank never pays twice: the write is at
			# `sync_victory_state` and happens only on a VICTORY, so a wipe or a
			# retreat carries nothing and a stale key cannot survive into a
			# fight that did not earn it.
			#
			# THE NAME IS TESTED, NEVER THE FIELD — `second_resource` is Mercy,
			# Resonance and Focus, and two separate keys is what keeps the three
			# meters from reading each other's bank.
			#
			# BATCH GH — AND THE SAVE THIS FIGHT WRITES WHILE IT RUNS PUTS THE BANK
			# BACK ON THE COPY IT WRITES (`_bank_party_losses`), because a quit
			# restarts THIS fight and this was its opening. In memory the member
			# keeps the consumed shape, so a won fight still banks afresh.
			if u.second_resource_name == "Resonance" \
					and Run.party[i].has("fk_resonance_carry"):
				u.second_resource = mini(u.second_resource
					+ int(Run.party[i]["fk_resonance_carry"]), u.second_max)
				_spawn_banks[i] = {"fk_resonance_carry": Run.party[i]["fk_resonance_carry"]}
				Run.party[i].erase("fk_resonance_carry")
			if u.second_resource_name == "Mercy" \
					and Run.party[i].has("fk_mercy_carry"):
				u.second_resource = mini(u.second_resource
					+ int(Run.party[i]["fk_mercy_carry"]), u.second_max)
				_spawn_banks[i] = {"fk_mercy_carry": Run.party[i]["fk_mercy_carry"]}
				Run.party[i].erase("fk_mercy_carry")
			u.refresh_bars()
		# Bottled Storm: battles open with a floor under the resource tank
		# (Rage included — the warrior walks in already angry). After the
		# member-mana sync so the floor never gets overwritten.
		var res_floor := Run.relic_add("resource_floor_pct")
		if res_floor > 0.0 and u.max_resource > 0:
			u.resource = maxi(u.resource, int(res_floor * u.max_resource))
			u.refresh_bars()
		# First Blood (Batch AJ): THE ONE read site for `opening_rage`. It
		# sits beside Bottled Storm because that is where the battle's
		# opening resource is settled — after the member-mana sync, so a
		# resumed run cannot overwrite it. A FLOOR, not an addition: the
		# node promises he opens at 40, and stacking it on top of a relic
		# floor would make two "you start with" effects multiply.
		if u.opening_rage > 0 and u.max_resource > 0:
			u.resource = maxi(u.resource, mini(u.opening_rage, u.max_resource))
			u.refresh_bars()
		# BATCH JN §0.1 — THE CLERIC GAINS HALF FROM HERE ON. Armed after the carried bar, the relic's floor and the opening
		# Rage are settled, so what he walks in with is not cut; every rise after this passes the bar's setter and is.
		if u.hero_key == "cleric":
			u.mana_gain_cut = BattleUnit.CLERIC_MANA_CUT
		heroes.append(u)

	# Devoutness (Devout talent, ex-Devotion Aura): the whole party takes
	# less Break damage — a battle-long status whose power carries the %.
	var dvn_pct := 0
	var dvn_src := ""
	for h in heroes:
		if h.devoutness_ranks + h.rune_devoutness_ranks > dvn_pct:
			dvn_pct = h.devoutness_ranks + h.rune_devoutness_ranks
			dvn_src = h.unit_name
	if dvn_pct > 0:
		for h in heroes:
			_apply_status(h, "devotion", -1, dvn_pct)
			h.update_status("devotion", "DA",
				"%s: takes %d%% less\nBreak damage." % [String(Talents.node_in_tree(
					Talents.TREE, "tn_unbreaking").get("name", "")), dvn_pct],
				dvn_pct)
			# BATCH BF §1: the aura's Break cut is now a per-hero column, so it
			# needs a name to sit under. Stamped straight onto the status rather
			# than passed as `_apply_status`'s `src`, which would also bump the
			# `st/b` column (statuses landed on others) and move a column this batch is holding still.
			var dvn_st: Dictionary = h.get_status("devotion")
			if not dvn_st.is_empty():
				dvn_st["src_name"] = dvn_src
	# Conviction (Devout passive): Divine Shield absorbs build Faith, and
	# lethal saves reward — both hook back into the battle scene.
	if heroes.any(func(h): return h.has_engine("conviction")):
		for h in heroes:
			h.lethal_saved_cb = _on_lethal_saved
			h.shield_absorbed_cb = _on_shield_absorbed
	# Batch W: barrier absorbs feed the contribution ledger (the handler
	# banks only in sim mode, so real play pays nothing for the wire).
	for h in heroes:
		h.prevented_cb = _on_barrier_prevented
		# BATCH BC §1: the three effects unit.gd computes that battle.gd cannot
		# see — Blessed Barrier's conversion, Afterglow's mend and Devoutness's
		# Break reduction. None had ever been credited to anyone, so every
		# Devout row ever measured under-read two of his three lanes.
		h.credit_cb = _on_unit_credit
		# BATCH BQ — UNDYING VIGIL's fork. Wired on EVERY hero unconditionally,
		# beside the other three, rather than behind "is a Cleric standing":
		# the ward is a DRAFTED card that any Cleric spec may hand to any ally,
		# and the gate that decides whether it fires is the `vigil` STATUS on
		# the healed unit — one gate, on the unit the effect is about.
		h.vigil_cb = _on_vigil_heal

	# Guardian Angel raises the Mercy-earning threshold and Last Hope deepens
	# healing on the nearly-dead — both are the Holy's talents, but the checks
	# run on WHOEVER is hit/healed, so the magnitudes are stamped party-wide.
	# ADDITIVE units (Batch AV): both counters are percentage POINTS, and
	# Guardian Angel's is the INCREASE on the passive's own 50% window.
	var ga_step := 0
	var lh_pct := 0
	for h in heroes:
		ga_step = maxi(ga_step, h.guardian_step)
		lh_pct = maxi(lh_pct, h.last_hope_pct + h.rune_last_hope_pct)
	if ga_step > 0 or lh_pct > 0:
		for h in heroes:
			h.mercy_threshold = BattleUnit.MERCY_WINDOW_AT + 0.01 * ga_step
			h.last_hope_bonus = lh_pct

	# Intercession and Martyrdom (Batch AV): the party carries the Cleric's
	# reversals, because the check runs on WHOEVER takes the lethal blow.
	# Intercession's window is a STATUS the cast applies, so only the hook
	# is stamped here; Martyrdom's latch is armed for the whole battle.
	if heroes.any(func(h): return h.second_resource_name == "Mercy"):
		for h in heroes:
			h.intercession_cb = _on_intercession_save
	if heroes.any(func(h): return h.martyrdom > 0):
		for h in heroes:
			h.martyrdom_guard = true
			h.martyrdom_cb = _on_martyrdom_return

	# BATCH BO §5 — the drafted abilities' two hero-side hooks. Stamped on the
	# WHOLE party rather than on the caster, for the reason every hook above is:
	# the check runs on whoever is hit, not on whoever cast. Both are gated on
	# the ability actually being held, so a party with neither pays nothing —
	# and `_find_ability` reads the assembled kit, so a DRAFTED copy arms them
	# exactly as a starting one would.
	if heroes.any(func(h): return _find_ability(h, "Vow of Suffering") != null):
		for h in heroes:
			h.vow_cb = _on_vow_share
	if heroes.any(func(h): return _find_ability(h, "Rite of Return") != null):
		for h in heroes:
			h.rite_cb = _on_rite_return
	# BATCH DS — BEAR THE BRUNT's hook, and it is the FIRST of these that is
	# stamped on the CASTER alone rather than on the whole party. Every hook
	# above is party-wide because the check runs on whoever is hit and any hero
	# could be that; this one is different in kind — the guard moves the blow
	# onto THE CASTER'S OWN COMPANION, so a hook on a hero who has no bond could
	# never fire and a hook on a SECOND Beastmaster would let one hunter's card
	# spend the other hunter's beast. `pack_master` is the relationship the
	# callback walks back down, so the arming has to agree with it.
	for h in heroes:
		# BATCH EZ §4 — THE ANSWERING PACK ARMS THE SAME HOOK, on the same
		# caster-alone rule and for the same reason: the guard moves the blow
		# onto THIS hunter's own companion. **The spend is reset here rather
		# than at the guard**, so "once a fight" means once per spawn — a
		# battle, not a run — and a rune that fired last fight is armed again.
		if _find_ability(h, "Bear the Brunt") != null \
				or h.rune_answering_pack > 0:
			h.brunt_cb = _on_brunt_guard
			h.answering_pack_spent = false
	# BATCH GO — COVENANT'S TWO HOOKS, stamped on EVERY hero while any hero holds
	# the engine, for the reason every hook above is party-wide: the split runs on
	# whoever is hit or healed. The bond itself is laid when the fight opens
	# (`_open_rule_engines`), once every fallen hero is already down.
	if heroes.any(func(h): return h.has_engine("covenant_oath")):
		for h in heroes:
			h.covenant_cb = _on_covenant_share
			h.covenant_heal_cb = _on_covenant_heal

	var composition: Array = ["raider", "chief", "archer", "archer"]
	# DOD_SIM_ENEMIES="boss,shieldmaster,shaman" forces the enemy lineup in
	# autoplay/sim/standalone battles (testing hook, like DOD_SIM_SPECS).
	# **BATCH IV §2 — A FORCED LINEUP IS A SIM'S OR A BOT BATTLE's, NEVER A REAL RUN's.** The two
	# stood above the encounter's own warband, so an export left in a player's shell replaced every
	# fight of his run with it (the sweep of every environment read, beside DV32; `check_iv` §2).
	var sim_hooks := sim or not Run.active
	var env_comp := OS.get_environment("DOD_SIM_ENEMIES") if sim_hooks else ""
	var env_theme := OS.get_environment("DOD_SIM_THEME") if sim_hooks else ""
	if env_comp != "":
		composition = env_comp.split(",")
	elif sweep:
		# DOD_SIM_SWEEP=1: this battle belongs to stage sim_done/sim_target —
		# roll a fresh warband at that stage's budget every battle.
		# DOD_SIM_THEME narrows the roll to one theme; otherwise any
		# fight-node theme, mirroring the real map draw. DOD_SIM_ZONE picks
		# the roster (default 1). Enemy stats stay UNSCALED here (tier 0),
		# so the sweep isolates the composition axis alone.
		var sw_stage := int(sim_done / float(sim_target))
		var sw_budget: int = SWEEP_BUDGETS[mini(sw_stage, SWEEP_BUDGETS.size() - 1)]
		var sw_zone := 1
		if OS.get_environment("DOD_SIM_ZONE") != "":
			sw_zone = maxi(int(OS.get_environment("DOD_SIM_ZONE")), 1)
		var sw_band: Array = []
		if env_theme != "":
			sw_band = Run.compose_test(env_theme, sw_budget, sw_zone)
		else:
			sw_band = Run.compose_budget(sw_budget, sw_zone)
		if sw_band.is_empty():
			push_error("DOD_SIM_SWEEP: no warband fits budget %d in zone %d" % [
				sw_budget, sw_zone])
		else:
			composition = sw_band
			_kj_combo = env_theme if KJ_COMBOS.has(env_theme) else ""
	elif env_theme != "":
		# DOD_SIM_THEME="Cursed Company" rolls a fresh warband of that theme
		# for EVERY sim battle (DOD_SIM_BUDGET, default 6, sets the exact
		# power spend; DOD_SIM_ZONE, default 1, picks the ROSTER id) — the
		# resist-matrix harness samples a theme's whole combo space.
		var t_budget := 6
		if OS.get_environment("DOD_SIM_BUDGET") != "":
			t_budget = maxi(int(OS.get_environment("DOD_SIM_BUDGET")), 1)
		var t_zone := 1
		if OS.get_environment("DOD_SIM_ZONE") != "":
			t_zone = maxi(int(OS.get_environment("DOD_SIM_ZONE")), 1)
		var themed: Array = Run.compose_test(env_theme, t_budget, t_zone)
		if themed.is_empty():
			push_error("DOD_SIM_THEME: no %s warband fits budget %d in zone %d" % [
				env_theme, t_budget, t_zone])
		else:
			composition = themed
			_kj_combo = env_theme if KJ_COMBOS.has(env_theme) else ""
	elif Run.active and Run.encounter.has("enemies"):
		composition = Run.encounter["enemies"]
		# BATCH KJ — THE FIGHT's RECIPE CARRIES ITS COMBO: the theme the map drew beside the warband it drew.
		var kj_theme := String(Run.encounter.get("theme", ""))
		_kj_combo = kj_theme if KJ_COMBOS.has(kj_theme) else ""
	# feat/fight-modifiers — an escort an event kept away is never fielded.
	composition = _fm_drop_escorts(composition)
	var layout: Array = ENEMY_LAYOUTS[clampi(composition.size(), 1, 6)]
	# BATCH LA — EACH BODY IS FIELDED BY `_field_enemy`, the one door an Overrun's body passes too (the designer's *as strong as
	# any body in that fight*): the zone's and the slot's scaling, the mini-boss's health, the warpaint and the Glass Prison's hook.
	for i in composition.size():
		enemies.append(_field_enemy(composition[i], layout[i], i))
	_stack_enemy_plates()
	# BATCH HW §1d — the warband stands where the layout put it: fit each one's click zone.
	_fit_enemy_target_zones(enemies)
	# BATCH JJ §2 — and its pool stands above it, empty, for the whole fight.
	_draw_malice_strip()
	# BATCH LB — and the heroes' Resolve above theirs, empty too.
	_draw_resolve_strip()
	# BATCH KJ — and the recipe's combo beside it, when the fight carries one.
	_draw_combo_row()
	# BATCH KL — and every passive's chip on the bodies it works through.
	_kl_refresh_passives()

	_apply_battle_modifier()
	# feat/fight-modifiers — what the events laid on this fight, stamped beside the bargain's.
	_apply_fight_mods()
	# BATCH LP §4 — WHO BUILDS A SHARED MECHANIC IN THIS FIGHT, off the heroes as they stand fielded (`_fight_builds`) —
	# read before the stamp below since LT, because Long Fuse's stamp asks it.
	_mech_builds = _fight_builds()
	_stamp_fk_enemy_runes()
	# Batch AS §0: the opening roll seeds off EFFECTIVE speed, not the raw
	# stat. Every reschedule site in this file has always divided by
	# effective_speed() — so Chilled, Slowed and Quick Draw have always bent
	# the timeline — but this one line read `u.speed`, which meant the two
	# modifiers stamped immediately above it (Leaden's mod_speed_add and
	# Hoarfrost's three stacks of Chilled) did nothing to the FIRST turn
	# order, exactly what the comment on _apply_battle_modifier promised they
	# would. The divisor is floored because a modifier is allowed to stack
	# with a deep chill and 100.0 / 0.0 is not a turn order.
	for u in heroes + enemies:
		u.next_time = (100.0 / maxf(u.effective_speed(), 0.1)) * randf_range(0.0, 1.0)
	# Tracker (Hunter class passive): always attacks first in every fight.
	for u in heroes:
		if u.hero_key == "hunter":
			u.next_time = -0.01
	# feat/event-ridge-watch — the opening order Ridge Watch showed, laid out before any modifier moves a unit.
	_rw_pin_order()
	# feat/fight-modifiers — a unit an event put at the front or the back of the opening order.
	_fm_turn_order()
	# BATCH GH — THE PARTY'S LOSSES, LAID ON THE OPENING. Everything above is the
	# fight's opening as it always ran, the warband's reset included; what the
	# party lost before the quit goes on it here, last, so no stamp above reads it.
	_return_standing_beasts()
	_lay_down_the_fallen()
	# BATCH HP §1 — AND THE LIVE PAYLOADS ARE READ ONCE THE FALLEN ARE DOWN, so a fight
	# resumed with a hero down opens paying what the spawn's reading paid (HO §3c's
	# state), and the lay-down itself is the opening rather than a switch.
	_open_live_payloads()


# Testing menu (dev builds): a compact DEBUG dropdown bottom-right so it
# stays clear of the nameplate stacks. Turn lock: pick a hero and every HERO
# turn is theirs until unlocked — enemies keep fighting on their own turns
# (silence them with "Enemy attacks OFF").
func _build_debug_panel() -> void:
	var menu := MenuButton.new()
	menu.text = "DEBUG ▾"
	menu.flat = false
	menu.custom_minimum_size = Vector2(88, 32)
	menu.position = Vector2(1436, 814)
	menu.self_modulate = Color(1.0, 0.85, 0.65)
	ui.add_child(menu)
	# fix/1080p-polish — the skin's words stand clear of the art's ends, which widens the button: it keeps its right edge.
	menu.position.x -= maxf(menu.get_combined_minimum_size().x - 88.0, 0.0)
	_debug_popup = menu.get_popup()
	_debug_popup.add_item("Full Restore", 0)
	_debug_popup.add_item("Kill All Enemies", 3)
	_debug_popup.add_check_item("Cooldowns OFF", 2)
	_debug_popup.add_check_item("Enemy attacks OFF", 1)
	_debug_popup.add_separator("Turn lock — all hero turns")
	for i in heroes.size():
		_debug_popup.add_radio_check_item("Lock → %s" % heroes[i].unit_name, 10 + i)
	_debug_popup.id_pressed.connect(_on_debug_menu)


# A dev build, real play, and nothing the harness drives (Batch AC —
# mirrors _forfeit_allowed). Checked when the DEBUG menu is BUILT and
# again when an item fires, so an id sent straight into the dispatch
# fails the same way the missing menu does.
func _debug_allowed() -> bool:
	return Run.debug_enabled() and not Run.sim_run and not sim and not autoplay


func _on_debug_menu(id: int) -> void:
	if not _debug_allowed():
		return
	# The second and last honesty write site (the other is the map burger
	# dispatch): every battle debug item trips the flag from here, so the
	# run summary can never claim a debug-touched run is clean data.
	Run.debug_used = true
	# BATCH IH §0.2 — AND THE READOUT IS TOLD, NAMING THE ACTION, before the action runs: a Kill
	# All ends the fight inside its own call, and the fight's line must already know.
	Run.note_debug(_debug_action_name(id), "in the fight")
	if id == 0:
		_debug_full_restore()
		return
	if id == 3:
		_debug_kill_enemies()
		return
	if id == 2:
		var cd_idx := _debug_popup.get_item_index(2)
		_debug_popup.set_item_checked(cd_idx, not _debug_popup.is_item_checked(cd_idx))
		debug_cooldowns_off = _debug_popup.is_item_checked(cd_idx)
		if debug_cooldowns_off:
			for u2 in heroes + companions + enemies:
				u2.cooldowns.clear()
				u2.unrelenting_cd = 0
				u2.sync_cooldown_chip()
		_log("DEBUG: cooldowns %s" % ("OFF" if debug_cooldowns_off else "back on"),
			"#e0a050")
		if current_hero != null and not current_hero.dead and action_panel.visible:
			_show_actions(current_hero)
		return
	if id == 1:
		var check_idx := _debug_popup.get_item_index(1)
		_debug_popup.set_item_checked(check_idx, not _debug_popup.is_item_checked(check_idx))
		_debug_toggle_enemies(_debug_popup.is_item_checked(check_idx))
		return
	# Turn lock radio: clicking the active hero again unlocks.
	var hero: BattleUnit = heroes[id - 10]
	debug_locked_hero = null if debug_locked_hero == hero else hero
	for i in heroes.size():
		_debug_popup.set_item_checked(_debug_popup.get_item_index(10 + i),
			heroes[i] == debug_locked_hero)
	if debug_locked_hero != null:
		_log("DEBUG: every hero turn goes to %s — enemies still act (re-select to unlock)"
			% hero.unit_name, "#e0a050")
	else:
		_log("DEBUG: turn lock released", "#e0a050")


# BATCH IH §0.2 — THE BATTLE MENU's ITEMS BY NAME, as the menu prints them, and the state a
# check item or a turn lock moves to (read before the dispatch below flips it).
func _debug_action_name(id: int) -> String:
	match id:
		0:
			return "Full Restore"
		3:
			return "Kill All Enemies"
		2:
			return "Cooldowns OFF" if not debug_cooldowns_off else "Cooldowns back on"
		1:
			return "Enemy attacks OFF" if not debug_enemies_off else "Enemy attacks back on"
	var i := id - 10
	if i >= 0 and i < heroes.size():
		return "Turn lock released" if debug_locked_hero == heroes[i] \
			else "Turn lock → %s" % heroes[i].unit_name
	return "debug item %d" % id


func _debug_full_restore() -> void:
	for u in heroes + companions:
		if u.dead:
			continue
		u.hp = u.max_hp
		u.resource = u.max_resource
		if u.second_resource_name != "":
			# "Full" on an uncapped meter (Focus since AZ) means the depth that
			# means something — One Shot's threshold and Coup's reading cap.
			u.second_resource = int(BattleUnit.FOCUS_BAR_REF) \
				if u.second_max < 0 else u.second_max
		u.refresh_bars()
	_log("DEBUG: allies fully restored", "#e0a050")


# Batch AO §3: reach the victory screen on demand. It is a SWITCH, not a hit
# — the enemies are set dead directly rather than routed through take_hit, so
# there is no damage event, no on-hit or overkill proc, and no floating
# number. The deliberate consequence: on-death talent procs that read a
# killing blow (Seeding Embers and friends) do not fire on a nuked kill.
# Everything AFTER the kills is the real victory path — _check_end books the
# gold, the talent points, the 15% heal, claim_reward, elite spoils and the
# summary, which is exactly what a tester needs to see.
func _debug_kill_enemies() -> void:
	if battle_over:
		return
	for e in enemies:
		if e.dead:
			continue
		e.hp = 0
		e._die()
		e.refresh_bars()
	_log("DEBUG: every enemy struck down", "#e0a050")
	# A turn parked on `await _ability_picked` would otherwise leave live
	# buttons sitting under the victory panel.
	action_panel.visible = false
	_check_end()


func _debug_toggle_enemies(off: bool) -> void:
	debug_enemies_off = off
	_log("DEBUG: enemy attacks %s" % ("OFF" if off else "back on"), "#e0a050")





# ---------- battle loop ----------

# BATCH HS §2 — the damage-over-time pass at the top of a unit's turn, extracted
# from `_run_battle` unchanged. A composition's Burn ticks here once, as the
# composition's; its own half rides its maker's turn since JZ §1 (`_conj_maker_tick`),
# and this pass only when no standing hero made it — a Foxglove's Poison the same since KY.
func _dot_pass(u: BattleUnit) -> void:
	for dot_id in DOT_STATUSES:
		if u.has_status(dot_id) and not u.dead:
			# Poison never ticks on the turn it was applied.
			if dot_id == "poison":
				var pstatus: Dictionary = u.get_status("poison")
				if pstatus.get("fresh", false):
					pstatus["fresh"] = false
					continue
				# Perfected Toxin: a poison that never leaves gets worse.
				_perfected_toxin_tick(u)
				# BATCH BM §2 — COCKTAIL (Survivalist, Venom row 8).
				# BREADTH BECOMES SELF-PROPAGATING WITHIN ONE ENEMY, and
				# the BA contagion reservation holds absolutely: nothing
				# here spreads between enemies or from a corpse.
				_cocktail_tick(u)
			# Tick strength was snapshotted from the applier's Attack.
			var dot_dmg: int = int(u.get_status(dot_id).get("tick", 0))
			# BATCH HW §3 — A ZERO THAT IS MEANT READS AS ZERO: only a tick never given
			# falls back to the legacy figure. Thin Blood's price is the meant zero
			# (`zero_tick`, stamped at the status door), and it read as *no tick set* here.
			if dot_dmg <= 0 and not bool(u.get_status(dot_id).get("zero_tick", false)):
				dot_dmg = DOT_STATUSES[dot_id]
			var stack_tag := ""
			if dot_id == "fester":
				var fs_stacks := maxi(u.status_stacks("fester"), 1)
				dot_dmg *= fs_stacks
				stack_tag = " (x%d stacks)" % fs_stacks if fs_stacks > 1 else ""
			if dot_id == "poison":
				var stacks := maxi(u.status_stacks("poison"), 1)
				dot_dmg *= stacks
				stack_tag = " (x%d stacks)" % stacks if stacks > 1 else ""
				# Poison counts as nature damage: nature resists apply.
				var nat_resist := float(u.resists.get("nature", 0.0))
				if nat_resist != 0.0:
					dot_dmg = maxi(int(round(dot_dmg * (1.0 - nat_resist))), 0)
					stack_tag += " (resisted)" if nat_resist > 0.0 else " (WEAK!)"
			if dot_id == "burn":
				# Burn is fire damage: fire resists shrug the tick the same
				# way nature resists shrug poison (weaknesses still count).
				var fire_resist := float(u.resists.get("fire", 0.0))
				if fire_resist != 0.0:
					dot_dmg = maxi(int(round(dot_dmg * (1.0 - fire_resist))), 0)
					stack_tag += " (resisted)" if fire_resist > 0.0 else " (WEAK!)"
				# BATCH LP §6 — SEARED VEINS (Mage): his Burn bites deeper in a body with Bleed on its meter.
				dot_dmg = _seared_veins(u, String(u.get_status("burn").get("src_name", "")), dot_dmg)
			var info: Array = STATUS_INFO[dot_id]
			# BATCH BL §2 — a status tick is attributed to WHOEVER APPLIED
			# IT, which `_apply_status` already stamps on the status as
			# `src_name`. The applier may be dead by now (a Burn outlives
			# its Ashblade), so the name is carried rather than the unit.
			var dot_src := String(u.get_status(dot_id).get("src_name", ""))
			_dmg_frame(null, String(info[0]), dot_src)
			# BATCH II §1 — WHAT THE TICK LANDS, asked under its layer's frame before its door (IC §2's
			# `_landed`): the line and the credit print and book this, so neither can disagree with the door.
			var dot_land := _landed(u, dot_dmg)
			# BATCH II §3 — THE TICK IS CREDITED TO ITS LAYER, read off the frame above, never by a
			# lineage's name. BL §2's line stood here: it booked a Burn to the hero NAMED *Pyromancer* and
			# a Poison to the one named *Survivalist* — sim bookkeeping from when only those two laid
			# either, given to real play when BL §2 dropped its `sim and` guard so the run summary's
			# damage share counted the ticks — whoever laid the status. The name was used for credit and
			# nothing else (the frame it set was replaced before the door), so a Cleric's re-laid Burn
			# booked to the Mage, and a Mage on his class's spine (named *Mage*) booked his to nobody.
			# The label is the status's, as it was, so the recap's rows read as before.
			if not u.is_hero and dot_dmg > 0:
				var dot_by := _layer_credit_name(dot_src)
				if dot_by != "":
					_stat("dmg_hero_" + dot_by, dot_land)
			_sfx("hit", -14.0, 0.8)
			# READ BEFORE THE TICK LANDS, and Ashen Skin below is why: a tick
			# that KILLS its victim takes the status with the body, so a read
			# after the fact would silently skip the killing tick — the one a
			# player most expects to be paid for.
			# BATCH HS §3 — A BURN INSIDE A COMPOSITION TICKS ONCE, AS THE
			# COMPOSITION'S: read before the tick, because a killing tick takes
			# the composition with the body.
			var dot_comp: Dictionary = u.composition_of(dot_id)
			# BATCH KE §1 — the label floats what lands (`dot_land`): a Rootbound body's cut parts it from the figure computed.
			var dot_died: bool = u.take_tick_damage(dot_dmg, "-%d %s" % [dot_land, info[0]], info[2])
			# A tick its layer's vow refuses names the vow and no figure (IC §1c's wording): nothing was
			# rolled down to zero, so *0 damage* would be a second lie.
			var dot_silenced := dot_dmg > 0 and dot_land == 0
			if dot_comp.is_empty():
				if dot_silenced:
					_log("%s's %s tick — silenced by %s" % [u.unit_name, info[0], _vow_name()], "#e08850")
				else:
					_log("%s takes %d %s damage%s" % [u.unit_name, dot_land, info[0],
						stack_tag], "#e08850")
			elif dot_silenced:
				_log("%s's %s ticks — the %s: silenced by %s" % [u.unit_name,
					String(dot_comp.label), info[0], _vow_name()], "#e08850")
			else:
				_log("%s's %s ticks — the %s: %d damage%s" % [u.unit_name,
					String(dot_comp.label), info[0], dot_land, stack_tag], "#e08850")
			if dot_id == "burn" and not dot_comp.is_empty() and not dot_died \
					and _conj_maker(dot_comp) == null:
				_dot_tick_rider(u)
			# BATCH KY — A FOXGLOVE's POISON GROWS ON ITS BEARER's PASS, after the tick, when no hero who made it stands.
			if dot_id == "poison" and not dot_comp.is_empty() and not dot_died \
					and TICK_GROW.has(String(dot_comp.id)) and _conj_maker(dot_comp) == null:
				_dot_tick_rider(u, null, "poison")
			# BATCH JL §2 — AND FESTER GROWS, after its tick: a stack and its full clock back, until it is cleansed.
			if dot_id == "fester" and not dot_died:
				u.fester_grow()
			# Pyromancer burn-tick talents: mana sipped from the flames,
			# armor melting off the victim (shown as a chip).
			if dot_id == "burn" and not u.is_hero:
				# ASHEN SKIN (Pyromancer, Inferno row 2 — BATCH BS §3). It pays
				# for the ticks HE APPLIED and nobody else's, so it reads the
				# `src_name` `_apply_status` already stamps on the status rather
				# than paying every Pyromancer-shaped hero in range. A rune's
				# burn, an enemy Ashblade's burn and a second applier's burn all
				# correctly pay him nothing. The applier may be DEAD by now,
				# which is exactly why the status carries a name and not a unit —
				# and `dot_src` is captured ABOVE the tick for the same class of
				# reason (a killing tick takes the status with the body).
				for h in heroes:
					if h.dead:
						continue
					if h.ashen_skin_heal > 0 and h.unit_name == dot_src:
						var ash_back := maxi(int(round(
							dot_dmg * 0.01 * h.ashen_skin_heal)), 1)
						var ash_got: int = h.heal_amount(ash_back)
						if ash_got > 0:
							_stat_heal(h, ash_got, h)
							h.float_text("+%d" % ash_got, Color(1.0, 0.7, 0.4))
							_log("   → Talent: Ashen Skin — %s drinks %d from his own fire" % [
								h.unit_name, ash_got], "#b0a8e0")
					if h.melt_ranks > 0 and not u.dead:
						u.melted += 0.01 * h.melt_ranks
						var melt_pct := int(round(u.melted * 100))
						var melt_desc := "Melt Armor: %d%% armor burned away\nfor the rest of the battle." % melt_pct
						u.set_display_chip("melted", "Melt Armor", "-%d%%" % melt_pct,
							Color(1.0, 0.5, 0.2), melt_desc)
			await _wait(0.5)
			if dot_died:
				_message("%s succumbs to %s!" % [u.unit_name, info[0]])
				_log("† %s dies" % u.unit_name, "#e05050")
	# BATCH JW §3 — BLACK ROT TICKS HERE, AFTER THE DoTs THE TABLE NAMES: a share of its bearer's own maximum health a stack,
	# never a snapshot of the applier's Attack, so it is not a row of `DOT_STATUSES` (whose figures are points of Attack).
	await _black_rot_tick(u)


# BATCH JW §3 — BLACK ROT: `BattleUnit.BLACK_ROT_PCT` of the bearer's maximum health a stack, rounded, at least one, through the tick door,
# credited to whoever laid it (`src_name`, the status door's stamp). It never expires: a cleanse lifts it, or the fight ends.
func _black_rot_tick(u: BattleUnit) -> void:
	if u.dead or not u.has_status("black_rot"):
		return
	var br_stacks := maxi(u.status_stacks("black_rot"), 1)
	var br_dmg := maxi(int(round(u.max_hp * BattleUnit.BLACK_ROT_PCT * br_stacks)), 1)
	var br_src := String(u.get_status("black_rot").get("src_name", ""))
	_dmg_frame(null, "Black Rot", br_src)
	var br_land := _landed(u, br_dmg)
	_sfx("hit", -14.0, 0.8)
	var br_died: bool = u.take_tick_damage(br_dmg, "-%d Black Rot" % br_land, Color(0.45, 0.52, 0.30))
	if br_dmg > 0 and br_land == 0:
		_log("%s's Black Rot tick — silenced by %s" % [u.unit_name, _vow_name()], "#e08850")
	else:
		_log("%s takes %d Black Rot damage%s" % [u.unit_name, br_land,
			" (x%d stacks)" % br_stacks if br_stacks > 1 else ""], "#e08850")
	await _wait(0.5)
	if br_died:
		_message("%s succumbs to Black Rot!" % u.unit_name)
		_log("† %s dies" % u.unit_name, "#e05050")


func _run_battle() -> void:
	# BATCH GH — A FIGHT RESUMED WITH EVERY HERO DOWN WAS LOST BEFORE THE QUIT.
	# The last death reaches the save the moment it lands (`_bank_party_losses`,
	# from BL's one damage door), so a quit between that blow and `_check_end`
	# comes back here with no hero standing. The defeat is decided now, down the
	# one path a wipe takes: the quit does not rescue a lost fight, and a board
	# with nobody on it to act would be a softlock rather than a fight.
	if not heroes.is_empty() and heroes.all(func(h): return h.dead):
		_check_end()
		return
	_stat("enemy_count", enemies.size())
	await _wait(0.6)
	_message("The Decay stirs...")
	# The warband's theme opens the log — the composition isn't random.
	if Run.active and String(Run.encounter.get("theme", "")) != "":
		_log("Enemy warband: %s" % Run.encounter["theme"], "#c8b880")
	for carried in _rune_roll_call:
		_log("Rune: %s" % carried, "#b0a8e0")
	# Zealous Light / Martyr's Vigor (Holy talents): the Cleric opens the
	# battle with Mercy already in hand, and a deeper well to keep it in.
	for zl_h in heroes:
		if zl_h.dead or zl_h.second_resource_name != "Mercy":
			continue
		if zl_h.mercy_cap_bonus > 0:
			_log("Talent: Martyr's Vigor — %s's Mercy ceiling rises to %d" % [
				zl_h.unit_name, zl_h.second_max], "#b0a8e0")
		if zl_h.zealous_mercy + zl_h.rune_zealous_mercy > 0 and zl_h.second_resource > 0:
			_log("Talent: Zealous Light — %s opens with %d Mercy" % [
				zl_h.unit_name, zl_h.second_resource], "#b0a8e0")
	# BATCH BI §1 — the Faith meters open at zero, COUNT AND PEAK TOGETHER. It
	# runs before the opening oath below, which grants Faith. Its own function
	# for the same standing reason.
	_reset_faith_meters()
	# BATCH GO — THE RULE ENGINES THAT NEED THE WHOLE FIELD BEFORE THEY CAN START:
	# the Oathkeeper's bond. Its own function for the AR trap's reason
	# (`_run_battle` cannot be driven headlessly), so a gate can open it.
	_open_rule_engines()
	# BATCH BH §2 — the Rune of the Binding Oath's re-pointed clause: the Devout
	# opens the battle with the oath already sworn. Its own function for the
	# standing reason (`_run_battle` cannot be driven headlessly — the AR trap),
	# so its negative control can be a real check rather than a grep.
	_swear_opening_oath()
	# BATCH BL §1 — EVERY ENEMY DECLARES BEFORE THE FIRST TURN, so the opening
	# board is already legible: the player's first decision is made against
	# named actions rather than against an unknown one. It runs after the
	# opening-oath and Faith hooks above because those move hero state the
	# selection policy reads.
	_declare_all_intents()
	# feat/event-ridge-watch — and each body the watch saw declares the first move it was seen to ready.
	_rw_pin_intents()
	# feat/fight-modifiers — a move an event cancelled is thrown away now, and a free strike lands before the first turn.
	_fm_open_intents()
	await _fm_free_strikes()
	if battle_over:
		return
	# BATCH BA: EPIDEMIC'S BATTLE-START HOOK IS GONE WITH THE DESIGN. It
	# poisoned every enemy on the field the moment the fight opened — a
	# pandemic, i.e. the reserved contagion spec's whole idea spent early. The
	# STICKY half of what it did survives in Perfected Toxin, which is a
	# property of HIS poison rather than an infection of the board and so needs
	# no battle-start hook at all. Do not re-add one.
	await _wait(0.8)
	while not battle_over:
		# BATCH GH — EVERY TURN BOUNDARY WRITES THE PARTY AS IT STANDS. A loss is
		# written where it lands; this takes whatever else moved — a heal, a drip
		# of Mana — so a quit between turns comes back exactly as it left.
		_bank_party_losses()
		# STALEMATE GUARD (Batch W, SIMS ONLY — real play is untouched).
		# Some kits carry unbounded battle-long accumulators (the Warden's
		# Endurance stacks armor 1%/rank per unhealed turn with NO cap, and
		# Tenacity grows max HP per block), so a fight he cannot lose and
		# cannot win runs forever: one run sat at 97,521% armor for 90
		# minutes. A sim must never hang on that. NOT a balance fix — the
		# underlying kit bug is the designer's call; this only stops the
		# harness from wedging, and every trip is COUNTED and REPORTED so
		# the cap can never pass silently.
		if sim and _turns_taken >= STALEMATE_TURNS:
			_stat("stalemates")
			_log("STALEMATE: battle exceeded %d unit turns — force-ended" % \
				STALEMATE_TURNS, "#e05050")
			# Scored as a NON-win without touching anyone's HP: marking a side
			# dead would either inflate hero_deaths or hand out a free victory.
			# The party failed to resolve the fight, so the run ends here — the
			# conservative read, and the stalemate count says how many outcomes
			# were manufactured this way.
			stalemate = true
			_check_end()
			return
		# Batch AA: real play gets a NUDGE at the same depth, never a
		# force-end. The balance question stays open; the tester stops
		# being trapped by it.
		_maybe_nudge_forfeit(_turns_taken)
		_turns_taken += 1
		# BATCH BO §5 — SECOND WIND's window. One stamp a turn, on the one loop
		# that already counts turns, so "the last two turns" means the same
		# thing to every unit on the field. It rides `_turns_taken` rather than
		# a second counter for the reason BB promoted that variable in the first
		# place: two counters for one clock is two answers to one question.
		for tu in heroes + enemies:
			tu.battle_turn = _turns_taken
		# The hold ledger is read by the turn bar rebuilt on the very next
		# line, so it is trued up FIRST.
		_hold_sync()
		# BATCH BL §1: the dead declare nothing. Swept here rather than hooked
		# into every one of the file's death sites, for the same reason
		# `_hold_sync` sweeps — one pass a turn, immediately above the rebuild
		# that reads it.
		for e in enemies:
			if e.dead and not e.intent.is_empty():
				e.intent = {}
				_refresh_intent_plate(e)
		_update_talent_chips()
		# BATCH BM §2 — WATCHTOWER (Holy, Vigil row 8). THE REVERSAL BECOMES
		# SOMETHING THE PARTY CAN RELY ON RATHER THAN HOPE FOR: the lane is
		# full of answers that arrive on HER turn, and her turn is the one
		# thing she cannot schedule. Placed HERE — one line above the actor is
		# chosen, after every damage source has resolved — so it catches a
		# hero dropped by a DoT, a recoil or a strike alike, which no single
		# damage site could. Once per turn, so it pulls her forward rather
		# than handing her the whole fight.
		_watchtower_check()
		_rebuild_turn_bar()
		var u := _next_unit()
		if u == null:
			break
		_clock = u.next_time  # where "now" is, for anything rejoining the timeline
		_fm_note_turn(u)  # feat/fight-modifiers — the body's own turn count, and the end of a hiding
		_ambush_spend(u)
		# BATCH KJ — A NEW TURN: the guards may each take one blow in it, and a healer's turn moves The Rite.
		_kj_guard_used.clear()
		# feat/shared-mechanics — AN ENEMY WHOSE TURN THE DEBUG SWITCH SKIPS (`debug_enemies_off`, "Enemy attacks OFF") MOVES NO
		# RITE: the switch means the enemies do nothing, and a Rite completing every few skipped turns made a Ritual unwinnable
		# for the gates' bot, which strikes the lowest share and not the healer (`check_gj`'s road, re-rolled, never left one).
		if not (debug_enemies_off and not u.is_hero):
			_kj_rite_turn(u)
		# Field-size proxy: count the enemies still standing as round 3 opens
		# (every unit at speed 100 acts once per 100 timeline ticks).
		if sim and not _r3_recorded and u.next_time >= 200.0:
			_r3_recorded = true
			_stat("enemies_alive_r3",
				enemies.filter(func(e): return not e.dead).size())
		# Debug turn lock: every HERO turn goes to the locked hero — enemies
		# still act on their own turns. The displaced hero's clock advances
		# as if they had taken a basic action, so the timeline keeps flowing.
		if debug_locked_hero != null and not debug_locked_hero.dead \
				and u.is_hero and u != debug_locked_hero:
			u.next_time += BASIC_DELAY * 100.0 / u.effective_speed()
			u = debug_locked_hero
		# Turn indicator: the acting unit's nameplate glows gold.
		if active_unit != null and is_instance_valid(active_unit):
			active_unit.set_plate_active(false)
		active_unit = u
		u.set_plate_active(true)
		# BATCH FT — MOMENTUM'S STEP IS DECIDED HERE, ONCE, AND THIS IS THE ONE
		# PLACE THAT CAN DECIDE IT. The span it closes is "since this unit's
		# last turn", so the moment the span ends is the moment the unit is
		# chosen to act — above the DoT loop, above the intent, above anything
		# that could add to either accumulator inside the turn that is starting.
		# The engine reads the EXCHANGE: an exchange is booked only if he both
		# dealt and was reached inside that span — health lost, or a blow met
		# (FV §1) — which is what makes a Berserker and a Warden build it
		# identically.
		u.note_momentum_turn()
		u.refresh_meter_chips()  # JZ §4: the step just booked shows before he chooses
		# BATCH KJ — FLANK's SPAN IS MOMENTUM's: "since that hero's last turn" ends when the hero is chosen to act — and a
		# companion's, which takes no turn of its own, with its master's (`_kj_close_span`).
		_kj_close_span(u)
		# BATCH GO — THE SAME MOMENT CLOSES POUNCE'S QUIET SPAN (the Skirmisher's until KB) AND TRUES
		# UP THE OATHKEEPER'S BOND, for Momentum's reason: the span is "since this
		# unit's last turn", so it ends when the unit is chosen to act.
		_rule_engine_turn(u)
		if _readout != null:
			_readout.unit_turn(u)
		if sim:
			if u.is_hero and not u.is_companion:
				_cy_turns += 1
			_cy_sample()
		# BATCH HS §2 — THE DoT PASS IS ITS OWN FUNCTION, MOVED HERE BYTE FOR BYTE: a
		# Rupture's Burn ticks ONCE, as the composition's, and that negative can only be
		# DRIVEN where the pass can be called on a body (`_run_battle` cannot be stepped
		# headlessly — BB's `_turns_taken` and BD's extractions are the precedent).
		await _dot_pass(u)
		if u.dead:
			_check_end()
			continue
		# BATCH HZ §1d — the rune chips read as the turn's decision is taken.
		_refresh_rune_chips()
		# BATCH CG §3 — PENANCE NO LONGER BILLS AT A TURN START. It was a
		# snapshotted tick here, beside the DoT pass above and Decay and Entropy
		# below; it is a MIRROR now and fires from `_on_damage_taken` — BL's one
		# damage door — whenever the marked enemy deals damage to anybody. There
		# is deliberately nothing left in this loop for it: an enemy that does
		# not attack pays nothing at all, which is the floor the reshape traded
		# away knowingly.
		# Decay: rot gnaws at the Break meter every turn.
		if u.has_status("decay") and not u.broken:
			var decay_result: Dictionary = u.take_hit(0, 10)
			_stat_bd(String(u.get_status("decay").get("src_name", "")), 10)
			u.float_text("+%d BD" % decay_result.get("bd", 0), Color(0.62, 0.52, 0.35))
			_log("%s decays — +%d Break damage" % [u.unit_name,
				decay_result.get("bd", 0)], "#a09060")
			if decay_result.broke:
				_sfx("break", -4.0)
				_message("%s BREAKS!" % u.unit_name)
				_log("!! %s BREAKS (Decay)" % u.unit_name, "#c070e0")
		# Entropy (talent): any Ruin at all grinds the Break meter on its
		# own — 5 Break damage per rank at the bearer's every turn.
		if not u.is_hero and not u.broken and u.has_status("ruin"):
			var ent_occ := _living_occultist()
			# BATCH EN — SUMMED INTO A LOCAL, DP's IDIOM. The guard is the half
			# that goes silently dead: an Occultist holding the Rune of the
			# Deepening Ruin and NOT the Entropy node reads 0 on the node's own
			# counter, nothing throws, and the rune pays nothing forever.
			var ent_rank := 0 if ent_occ == null \
				else ent_occ.entropy_ranks + ent_occ.rune_entropy_ranks
			if ent_occ != null and ent_rank > 0:
				var ent_result: Dictionary = u.take_hit(0, ent_rank)
				_stat_bd(ent_occ, ent_rank)
				u.float_text("+%d BD" % ent_result.get("bd", 0), Color(0.62, 0.52, 0.35))
				_log("   → Talent: Entropy — Ruin grinds %s (+%d Break damage)" % [
					u.unit_name, ent_result.get("bd", 0)], "#b0a8e0")
				if ent_result.broke:
					_sfx("break", -4.0)
					_message("%s BREAKS!" % u.unit_name)
					_log("!! %s BREAKS (Entropy)" % u.unit_name, "#c070e0")
		# BATCH EZ §1 — OPEN WOUND'S COST, AND IT IS THE HALF THAT MAKES THE
		# RUNE A TRADE. Ruin has never decayed and never cleared (AX §1); while
		# this rune is held it loses ONE STACK a turn on every bearer.
		#
		# **IT IS WORTH ALMOST NOTHING AGAINST A DEEP PILE AND MOST OF A
		# SHALLOW ONE**, which is the designer's own reading and is what makes
		# it fight Deepening Hex: detonation is a MULTIPLE, so a decay of 1
		# against 30 stacks delays the next threshold by half a turn and against
		# 3 it takes a third of the mark. That tension is intended.
		#
		# **IT RUNS ABOVE THE DETONATION CHECK, BESIDE SUFFERING'S DRIP AND FOR
		# THE OPPOSITE REASON.** A decay below the check would let a mark
		# detonate on stacks the rune had already taken; above it, the bearer's
		# turn resolves against the meter the rune leaves behind. **The primer
		# is a STATUS and is not disarmed by this** — a mark that reached a
		# threshold has already been noticed, and un-arming it here would make
		# the rune silently delete detonations rather than delay them.
		if not u.is_hero and u.has_status("ruin"):
			var ow_occ := _living_occultist()
			if ow_occ != null and ow_occ.rune_open_wound > 0:
				var ow_was := u.status_stacks("ruin")
				if ow_was > 0:
					# `set_ruin_stacks` removes the status outright at zero, so
					# the last stack leaving takes the chip with it and the
					# stamp below correctly finds nothing to re-draw.
					u.set_ruin_stacks(ow_was - 1)
					_stamp_ruin_chip(u)
					_log("   → Open Wound: %s's Ruin bleeds away (%d left)" % [
						u.unit_name, maxi(ow_was - 1, 0)], "#a070b0")
		# BATCH BU — SUFFERING's drip, and it pays ON THE ENEMY'S CLOCK, which
		# is the axis of the card: one turn of his buys four of theirs.
		#
		# IT RUNS ABOVE THE DETONATION CHECK DELIBERATELY. The stacks it grants
		# go through `_gain_ruin`, so they can be the ones that cross a
		# threshold and arm the primer — and arming it one line before the
		# bearer's own detonation check means the mark it just deepened
		# detonates on the very turn it earned it, rather than sitting primed
		# for a whole round. A drip below the check would silently cost a turn.
		if not u.is_hero and u.has_status("suffering"):
			_suffering_tick(u)
		# Wrath of the Old Gods: a primed Ruin detonates as its bearer stirs.
		if not u.is_hero and u.has_status("ruin_primed"):
			_detonate_ruin(u)
			if u.dead:
				_check_end()
				continue
		# Turn-start regeneration effects.
		if u.has_status("renewal"):
			# The tick was snapshotted at cast: 15% of the caster's max HP.
			var ren_stat := u.get_status("renewal")
			var ren_amt := maxi(int(ren_stat.get("tick", 15)), 1)
			var ren_got := u.heal_amount(ren_amt, true)
			u.float_text("+%d" % ren_got, Color(0.45, 0.9, 0.5))
			_log("%s regenerates %d HP (Renewal)" % [u.unit_name, ren_got], "#70d878")
			# Batch W: ticks are the caster's healing too (src stamped at
			# cast; pre-W the "healing" line never counted ticks at all).
			_stat_heal(String(ren_stat.get("src_name", "")), ren_got, u)
			# On the Mend (talent, snapshotted on the status): the tick can
			# wash one harmful effect away.
			var mend_pct := int(ren_stat.get("mend", 0))
			if mend_pct > 0 and randf() < 0.01 * mend_pct:
				var mended := u.dispel_one_debuff()
				if mended != "":
					u.float_text("Mended: %s" % mended, Color(0.5, 0.95, 0.6))
					_log("   → Talent: On the Mend — Renewal washes the %s off %s" % [
						mended, u.unit_name], "#b0a8e0")
			# Blessed Vestments (snapshotted on the status, Batch AV): the
			# tick leaves cloth-of-light behind, exactly as her casts do.
			var ward_pct := int(ren_stat.get("ward", 0))
			if ward_pct > 0 and ren_got > 0:
				var wd_c := _living_hero_with("vestments_pct")
				if wd_c != null:
					_vestments_ward(wd_c, u, ren_got)
		# Bulwark of Fortitude: the stand knits flesh every turn.
		if u.has_status("bulwark"):
			var bw_amt := maxi(int(round(u.max_hp * 0.10)), 1)
			var bw_tick := u.heal_amount(bw_amt, true)
			u.float_text("+%d" % bw_tick, Color(0.55, 0.75, 0.95))
			# BATCH BC §1: same gap as Healing Pulse — the Devout capstone's
			# tick was healing the party and crediting nobody.
			_devout_heal(_living_devout(), bw_tick, "bulwark", u)
			_log("%s stands fortified — regains %d HP (Bulwark)" % [
				u.unit_name, bw_tick], "#8c9cc8")
		# Zeal-lane riders (Batch K): Healing Pulse drips and Cleansing
		# Waters wash while CONSECRATED GROUND holds. Ranks read live off the
		# living Devout, so his fall silences them (the Conviction rule).
		# BATCH DO: the `unity` half is CUT WITH THE CLAUSE THAT PROMISED IT.
		# Sacred Resolve is a draft card now, so a node reading its banner
		# would be a bet; Consecrated Ground is PROTECTED CORE.
		if u.has_status("cons_ground"):
			var zl_dv := _living_devout()
			if zl_dv != null:
				if zl_dv.pulse_ranks + zl_dv.rune_pulse_ranks > 0 and not u.is_companion:
					var pulse_amt := maxi(int(round(zl_dv.max_hp
						* 0.01 * (zl_dv.pulse_ranks + zl_dv.rune_pulse_ranks))), 1)
					var pulse_got := u.heal_amount(pulse_amt, u != zl_dv)
					u.float_text("+%d" % pulse_got, Color(0.4, 0.9, 0.45))
					# BATCH BC §1: never credited to anybody until now, so the
					# ZEAL control row under-read its own biggest heal.
					_devout_heal(zl_dv, pulse_got, "pulse", u)
					_log("   → Talent: Healing Pulse — %s mends %d" % [
						u.unit_name, pulse_got], "#b0a8e0")
				if zl_dv.waters_ranks > 0 and randf() < 0.01 * zl_dv.waters_ranks:
					var washed := u.dispel_one_debuff()
					if washed != "":
						u.float_text("Cleansed: %s" % washed, Color(0.5, 0.95, 0.6))
						_log("   → Talent: Cleansing Waters — the %s washes off %s" % [
							washed, u.unit_name], "#b0a8e0")
		# BATCH FK — THE TWO PER-TURN COUNTERS, cleared and advanced at the one
		# turn-start block rather than at their own read sites, so neither can
		# be missed by a turn that ends early (a stun, a freeze, a death).
		#   · `free_action_taken` is the Slaughterhouse's bound: one granted turn
		#     per turn of his, however many enemies bleed out inside it.
		#   · `whetstone_turns` is the Rune of the Whetstone's growth. It counts
		#     turns HELD in Aggressive and the reset lives at the SWITCH
		#     (`_swordmaster_switch`), not here — a stance he never leaves must
		#     keep counting, and a stance he changes must start over even if the
		#     change happens mid-turn.
		u.free_action_taken = false
		if u.rune_growing_edge > 0 and u.stance == "aggressive":
			u.whetstone_turns += 1
		# BATCH KT §1 — A ROYAL EDICT STANDS UNTIL ITS ISSUER's NEXT TURN, and ends here, at the one turn-start block, so a
		# turn that ends early (a stun, a freeze) still ends it (`_edict_lapse`).
		if u.edict_standing:
			_edict_lapse(u)
		# Batch AW §2: the holy ground is a Faith engine in the BASE KIT now.
		_ground_faith_tick(u)
		# BATCH CE — DIVINE PRESENCE (Matins, renamed at CG §1) pays here, ABOVE
		# `tick_statuses`, so a 4-turn watch is read on four of her turns rather
		# than three. Beside the ground's drip because it is the same kind of
		# thing: a resource that arrives at a turn start rather than off a hit.
		_divine_presence_tick(u)
		# BATCH BQ — Consecration's drip, in its own function for the standing
		# reason: a rule left inside this loop can only ever be checked by a
		# grep, because `_run_battle` cannot be driven headlessly.
		_consecration_tick(u)
		# BATCH HF — and Burning Ground's burn beside it, on the caster's own turn,
		# in its own function for the same reason.
		_burning_ground_tick(u)
		# BATCH JZ §1 — AND A RUPTURE HE MADE TICKS ITS BREAK HERE, at the start of its maker's
		# turn (JY's ruling 2, the designer's): a Cryomancer's hold cannot starve it.
		_conj_maker_tick(u)
		if u.has_status("focus") and u.resource_name == "Mana":
			u.resource = mini(u.resource + 10, u.max_resource)
			u.float_text("+10 Mana", Color(0.5, 0.7, 1.0))
			u.refresh_bars()
		# Invigoration (Dark Pact talent): the pact drips Mana back.
		if u.has_status("invig") and u.resource_name == "Mana":
			var iv_amt := maxi(u.status_power("invig"), 1)
			u.resource = mini(u.resource + iv_amt, u.max_resource)
			u.float_text("+%d Mana" % iv_amt, Color(0.45, 0.6, 0.95))
			u.refresh_bars()
		# Spirit Bond: the delayed mending and the mana drip.
		if u.has_status("spirit_heal"):
			var sph_got: int = u.heal_amount(maxi(u.status_power("spirit_heal"), 1))
			u.float_text("+%d" % sph_got, Color(0.4, 0.9, 0.45))
			u.refresh_bars()
			_log("   → Spirit Bond mends %s for %d" % [u.unit_name, sph_got],
				"#70d878")
		if u.has_status("spirit_mana") and u.resource_name == "Mana":
			var spm := maxi(u.status_power("spirit_mana"), 1)
			u.resource = mini(u.resource + spm, u.max_resource)
			u.float_text("+%d Mana" % spm, Color(0.45, 0.6, 0.95))
			u.refresh_bars()
		# Living Flame: a field of 3+ fires feeds the Pyromancer's reserves.
		if u.is_hero and not u.dead and u.living_flame_ranks > 0 \
				and u.resource_name == "Mana":
			var lf_n := 0
			for lf_e in enemies:
				if not lf_e.dead and lf_e.has_status("burn"):
					lf_n += 1
			if lf_n >= 3:
				var lf_mana := maxi(int(u.max_resource * 0.03 * u.living_flame_ranks), 1)
				u.resource = mini(u.resource + lf_mana, u.max_resource)
				u.float_text("+%d Mana" % lf_mana, Color(0.5, 0.7, 1.0))
				u.refresh_bars()
				_log("   → Talent: Living Flame — the blaze feeds %s (+%d Mana)" % [
					u.unit_name, lf_mana], "#b0a8e0")
		# Cryomancer upkeep (Batch O): the winter advances on its own.
		# Eternal Winter chills EVERYONE first; Winter's Grasp then deepens
		# the cold on those already caught.
		if u.is_hero and not u.dead and u.eternal_winter > 0:
			var ew_pool: Array = enemies.filter(func(e): return _pickable(e))
			if not ew_pool.is_empty():
				_log("   → Capstone: Eternal Winter — the cold claims the field",
					"#7cc8f0")
				for ew_e in ew_pool:
					if not ew_e.dead:
						_apply_status(ew_e, "chilled", 3, 0, 0, u)
		if u.is_hero and not u.dead and u.grasp_ranks > 0:
			var wg_pool: Array = enemies.filter(
				func(e): return _pickable(e) and e.has_status("chilled") \
					and not _is_held(e))
			wg_pool.shuffle()
			var wg_n := mini(u.grasp_ranks, wg_pool.size())
			for wg_i in wg_n:
				var wg_e: BattleUnit = wg_pool[wg_i]
				if not wg_e.dead:
					_log("   → Talent: Winter's Grasp — the cold sinks deeper into %s" % \
						wg_e.unit_name, "#b0a8e0")
					_apply_status(wg_e, "chilled", 3, 0, 0, u)
		# Cold Snap: the hold is not idle time. Pressure accumulates on a
		# helpless target, so denial converts into the PARTY's Break — the
		# reason the node was re-specced rather than repriced (it used to
		# extend Frozen's duration, which an indefinite hold makes meaningless).
		if u.is_hero and not u.dead and u.cold_snap_ranks > 0:
			for cs_e in _holds.duplicate():
				if not cs_e.dead:
					_log("   → Talent: Cold Snap — the ice presses on %s (+%d BD)" % [
						cs_e.unit_name, u.cold_snap_ranks], "#b0a8e0")
					cs_e.take_hit(0, u.cold_snap_ranks)
					_stat_bd(u, u.cold_snap_ranks)
					cs_e.refresh_bars()
		# Survivalist upkeep: the Field Medic tends the party. PLAGUE BEARER'S
		# BLOCK STOOD HERE AND IS DELETED WITH ITS CONCEPT (Batch BA) — rot that
		# leaps from enemy to enemy is transmission, and transmission belongs to
		# the reserved contagion spec. `sv_plague`'s id carries QUARTERMASTER
		# now, which is craft (he oils his allies' blades) and lives on the
		# strike path, not here. Quartermaster is NOT Plague Bearer with
		# different numbers; nothing may be re-pointed from one to the other.
		# ADDITIVE: the counter holds HOW MANY debuffs he washes off (2), and
		# each roll picks its own ally — "two debuffs from random allies", not
		# two off one unlucky hero.
		#
		# BATCH HO §3b — AND THE CREST'S SHARE, SUMMED AT THIS ONE SITE. Fellowship
		# writes `rune_field_medic` (EM's charter: a rune never writes the node's
		# own counter), and the guard sums the pair — a guard on the node's field
		# alone pays a rune-only hero nothing, in silence. **ONE LOOP, NO SECOND
		# TICK**: a hero with the node and the crest washes the two figures added,
		# never each on its own upkeep. The crest's washes are counted first, so
		# the log names the source that paid each one.
		if u.is_hero and not u.dead and u.rune_field_medic + u.field_medic > 0:
			for fm_i in u.rune_field_medic + u.field_medic:
				# BATCH DK §1 — `_hero_side()`, SO A BEAST'S AFFLICTIONS COUNT.
				# The card says "random allies" and this walked bare `heroes`. A
				# companion carries debuffs like anything else — it is targetable,
				# so enemies land them on it — and `dispel_one_debuff` is on
				# `BattleUnit` and asks nothing about what the body is. Measured:
				# a poisoned beast went 1 debuff to 0.
				#
				# `dead` IS EXCLUDED, and here the reason is sharper than "a corpse
				# receives nothing": the pick is RANDOM out of the pool, so a dead
				# body in it would spend one of his two washes on nobody.
				var fm_pool: Array = _hero_side().filter(
					func(h): return _status_count(h) > 0)
				if fm_pool.is_empty():
					break
				var fm_ally: BattleUnit = fm_pool.pick_random()
				var fm_washed: String = fm_ally.dispel_one_debuff()
				if fm_washed != "":
					fm_ally.float_text("Cleansed: %s" % fm_washed,
						Color(0.5, 0.95, 0.6))
					_log("   → %s: %s washes %s off %s" % [
						_crest_name_for("rune_field_medic") if fm_i < u.rune_field_medic \
							else "Cleanse Debuffs Each Turn",
						u.unit_name, fm_washed, fm_ally.unit_name], "#70d878")
		# BATCH DS — SALVE (Survivalist draft), and it is the first HEAL in any
		# of the twenty-four Hunter spec cards. It sits here, in his turn-start
		# upkeep beside the Field Medic, rather than hooking every affliction's
		# own tick: the card asks the board ONE question once a turn, so there
		# is one read site to reason about instead of a rider on every DoT.
		#
		# **THE UNION, NOT THE SUM.** It counts each affliction ID once across
		# the whole enemy side, so Downwind copying a poison onto a second body
		# does NOT pay him twice for the same poison — a sum would have made
		# the widest board and the deepest board the same number, and breadth
		# is the thing this spec is built on. It is `_status_count`'s question
		# asked of the field instead of a unit, and it excludes `broken` for
		# `_status_count`'s own reason.
		#
		# NOTHING IS CONSUMED, which is what makes it HARVEST'S INVERSE: Harvest
		# burns the whole board for one burst and strips his own Trapper bonus
		# doing it, this drinks and leaves every affliction standing so Vulture,
		# Hunt and Cull all keep paying.
		if u.is_hero and not u.dead and u.has_status("salve"):
			var sv2_ids := {}
			for sv2_e in enemies:
				if sv2_e.dead:
					continue
				# BATCH HS §2c — ingredients, as `_status_count` counts them.
				for sv2_s in sv2_e.base_statuses():
					var sv2_id := String(sv2_s.id)
					if sv2_id != "broken" and BattleUnit.DEBUFF_IDS.has(sv2_id):
						sv2_ids[sv2_id] = true
			var sv2_n: int = sv2_ids.size()
			var sv2_pct: int = mini(sv2_n * u.status_power("salve"), SALVE_CAP)
			if sv2_pct <= 0:
				_log("   → Salve: nothing standing on the enemies, so there is nothing to draw from",
					"#909090")
			else:
				var sv2_heal: int = u.heal_amount(
					maxi(int(round(u.max_hp * sv2_pct / 100.0)), 1))
				if sv2_heal > 0:
					u.float_text("+%d" % sv2_heal, Color(0.4, 0.9, 0.45))
					_stat_heal(u, sv2_heal, u)
					_log("   → Salve: %d different afflictions on the field heal %s for %d (%d%%)" % [
						sv2_n, u.unit_name, sv2_heal, sv2_pct], "#60d890")
					u.refresh_bars()
		# Beacon: as the Cleric's turn begins, her light reaches everyone at
		# death's door — no cast spent. RUNE-ONLY SINCE BATCH AV (the node
		# became Hour of Need): the Rune of the Sleepless Vigil is the last
		# writer, so the read site is KEPT and gated, never silently deleted.
		if u.is_hero and not u.dead and u.beacon_ranks > 0:
			for bc_h in heroes.filter(
					func(h): return not h.dead and not h.is_companion and h.hp < h.max_hp * 0.25):
				var bc_amt := maxi(int(round(bc_h.max_hp * 0.05 * u.beacon_ranks
					* _healing_done_mult(u))), 1)
				var bc_got: int = bc_h.heal_amount(bc_amt, bc_h != u)
				bc_h.float_text("+%d" % bc_got, Color(0.95, 0.9, 0.6))
				_stat_heal(u, bc_got, bc_h)
				_log("   → Talent: Beacon — the light finds %s (+%d)" % [
					bc_h.unit_name, bc_got], "#b0a8e0")
		# Survivalist traps spring the moment their victim moves: the snare
		# on this enemy first, then any armed deadfall (whoever acts first).
		# BATCH KY — the snare's spring is its own function (`_snare_spring`), for the reason beside `_snare_line_tick`.
		_snare_spring(u)
		# BATCH BO §5 — SNARE LINE, beside the snare it mirrors. Its body is its own
		# function since HY §1b (`_deadfall_tick`'s reason: `_run_battle` cannot be
		# driven headlessly, and the spring now owes a frame a gate must read).
		_snare_line_tick(u)
		# BATCH BD — the placed deadfall rests and springs at one site, and that
		# site is ITS OWN FUNCTION rather than a clause buried in this loop:
		# `_run_battle` cannot be driven headlessly (the AR trap), so a rule with a
		# real gate has to be reachable by a test or its negative control can only
		# ever be a grep (the AW `_ground_faith_tick` / BA `_perfected_toxin_tick`
		# precedent). Its position is load-bearing and asserted: it sits ABOVE the
		# stunned branch, so the stun a spring lands costs the victim the very turn
		# it walked into the trap.
		_deadfall_tick(u)
		if u.dead:
			continue
		# BATCH KZ — AND A PRIMER LAID IN THIS TURN START's OWN PASS BLASTS IN IT (`_spring_primer_blast`): a spring above makes
		# a Reckoning on a lone Ruin, and the Stun's branch below would tick its one-turn primer away.
		if _spring_primer_blast(u):
			continue
		# Wind-up cancel (Batch V): a charger who loses this turn loses the
		# blow with it — Broken, Frozen, and Stunned all drop the stone.
		if u.has_status("charging"):
			if u.has_status("stunned"):
				_cancel_charge(u, "STUNNED")
			elif u.has_status("frozen"):
				_cancel_charge(u, "FROZEN")
			elif u.broken_pending:
				_cancel_charge(u, "BROKEN")
		# feat/fight-modifiers — a body whose first move an event cancelled loses its first turn, as a stun takes one.
		if _fm_lose_first_turn(u):
			await _wait(0.8)
			if _wasting_tick(u):
				_check_end()
			continue
		if u.has_status("stunned"):
			u.remove_status("stunned")
			u.float_text("STUNNED", Color(0.95, 0.9, 0.4))
			_log("%s is stunned and loses their turn" % u.unit_name, "#e0d060")
			# BATCH BL §1, case 3: the declared action is DISCARDED, not banked.
			# The unit re-declares for its next turn straight afterwards, so the
			# player is never left reading a blank plate.
			_discard_intent(u, "stunned")
			_declare_intent(u, 2)
			# A lost turn still counts: other status timers and cooldowns tick.
			u.tick_statuses()
			u.tick_cooldowns()
			await _wait(0.8)
			u.next_time += BASIC_DELAY * 100.0 / u.effective_speed()
			# BATCH IN §1, both sides since IO §1 — and Wasting's clock: a lost turn is still a turn.
			if _wasting_tick(u):
				_check_end()
			continue
		if u.has_status("frozen"):
			u.float_text("FROZEN", Color(0.65, 0.88, 1.0))
			_log("%s is frozen solid and loses their turn" % u.unit_name, "#7cc8f0")
			# A lost turn still counts: status timers and cooldowns tick, and
			# the freeze thaws one step here.
			#
			# A CRYOMANCER'S HOLD NEVER REACHES THIS BRANCH — a held enemy is
			# off the timeline entirely (next_time = INF), which is exactly
			# what §4's missing slot in the turn bar is showing. What DOES
			# reach here is the boss carve-out (one turn of ice, then it acts
			# again — _hold_sync closes the hold on the next pass) and any
			# freeze reached with no Cryomancer standing. BATCH KS — and an Entombed hero
			# (`_freeze_turns` reads -1): it loses each turn here and never thaws here; a
			# cleanse lifts it, or the fall of the body that Entombed it.
			_discard_intent(u, "frozen")
			_declare_intent(u, 2)
			u.tick_statuses()
			u.tick_cooldowns()
			await _wait(0.8)
			u.next_time += BASIC_DELAY * 100.0 / u.effective_speed()
			if _wasting_tick(u):
				_check_end()
			continue
		_kl_refresh_passives()
		u.tick_statuses()
		u.tick_cooldowns()
		# BATCH CI — FORMLESS'S OWED DOWNSIDE, PAID THE MOMENT THE WINDOW
		# LAPSES. Read HERE, immediately after `tick_statuses`, beside Vigor's
		# and Vengeance's own just-expired checks directly below — the one
		# position where the status has genuinely gone, so the two windows can
		# neither overlap nor leave a turn's gap between them. Checked in the
		# turn-start block instead it would fire a turn late; decided at the
		# cast it could not know when the window ended at all.
		#
		# **THE FLAG IS CLEARED AS IT IS READ**, so one window pays exactly one
		# recoil however many times he crosses this line — the same shape CG's
		# Divine Presence uses for its broken-watch flag.
		if u.formless_pending > 0 and not u.has_status("formless"):
			u.formless_pending = 0
			_apply_status(u, "formless_recoil", FORMLESS_RECOIL_TURNS)
			u.float_text("FORMLESS FADES", Color(0.55, 0.65, 0.80))
			_log("%s's Formless fades — he suffers BOTH guards' downsides for %s (+%d%% damage taken, -%d%% dealt)" % [
				u.unit_name, _laid_words(u, FORMLESS_RECOIL_TURNS),
				int(round((FORMLESS_RECOIL_TAKEN - 1.0) * 100.0)),
				int(round((1.0 - FORMLESS_RECOIL_DEALT) * 100.0))], "#8fa0c0")
		# Vigor (Spirit Bond perfect) fading: the borrowed health leaves.
		if not u.has_status("vigor") and u.vigor_hp_bonus > 0:
			u.max_hp -= u.vigor_hp_bonus
			u.hp = clampi(u.hp, 1, u.max_hp)
			u.vigor_hp_bonus = 0
			u.refresh_bars()
			_log("%s's Vigor fades" % u.unit_name, "#909090")
		# Vengeance's inherited bond leaves with the status.
		if u.vengeance_kind != "" and not u.has_status("vengeance"):
			u.vengeance_kind = ""
		# Mindfulness (Arcanist talent): a settled mind recovers sooner —
		# every Nth turn, all active cooldowns tick down 1 extra.
		if u.mindfulness_ranks > 0:
			u.mindfulness_counter += 1
			if u.mindfulness_counter >= 7 - u.mindfulness_ranks:
				u.mindfulness_counter = 0
				var mind_hit := false
				for ab_name in u.cooldowns.keys():
					if int(u.cooldowns[ab_name]) > 0:
						u.cooldowns[ab_name] = int(u.cooldowns[ab_name]) - 1
						mind_hit = true
				if mind_hit:
					u.float_text("Mindfulness", Color(0.7, 0.8, 1.0))
					_log("   → Talent: Mindfulness — %s's cooldowns tick an extra turn" % \
						u.unit_name, "#b0a8e0")
		# Vengeful Guardian (Warden capstone): the answer re-arms each of
		# his turns — one free Crushing Blow per turn, never per block.
		if u.vengeful_guardian > 0:
			u.vengeful_ready = true
		# Rallying Cry (Batch AL): THE one read site for `rallying_cry`. The
		# banner refuels the line on its own now, every one of his turns —
		# it used to be a rider on War Stomp, which Batch AH made earnable,
		# so on a Warden who never drew the stomp the node did nothing at
		# all. War Stomp still deepens it, at its own cast site.
		if u.rallying_cry > 0 and u.is_hero and not u.is_companion:
			var rc_fed := 0
			for rc_h in heroes:
				if rc_h.dead or rc_h == u or rc_h.resource_name == "" \
						or rc_h.max_resource <= 0:
					continue
				var rc_gain := maxi(int(rc_h.max_resource * 0.01 * u.rallying_cry), 1)
				rc_h.resource = mini(rc_h.resource + rc_gain, rc_h.max_resource)
				rc_h.float_text("+%d %s" % [rc_gain, rc_h.resource_name],
					Color(0.5, 0.8, 1.0))
				rc_h.refresh_bars()
				rc_fed += 1
			if rc_fed > 0:
				_log("   → Talent: Rallying Cry — the banner refuels the line (+%d%%)" % \
					u.rallying_cry, "#b0a8e0")
		# BATCH BR — BATTLE TRANCE's tick. Its own function for the standing
		# reason (`_run_battle` cannot be driven headlessly, so a rule buried in
		# this loop could only ever be checked by a grep and its negative
		# control could never fail) and called from HERE, at the start of his
		# turn, because the whole ability is that the recovery is DELAYED — he
		# has to survive the damage before he gets any of it back.
		_battle_trance_tick(u)
		# BATCH CI — DISCIPLINE'S STREAK. Counted at the START of his turn, so
		# "each consecutive turn held in the same stance" means turns he
		# actually TOOK holding it: a Swordmaster who spent the round stunned
		# or frozen never reaches this line (both branches `continue` above)
		# and banks nothing, which is the honest reading of holding a guard.
		#
		# THE RESET IS NOT HERE. It lives in `_swordmaster_switch`, the ONE
		# pivot with three callers, so Guard Change, Precision Strike AND Feint
		# all throw the accumulation away by doing nothing at all — which is
		# the tension the card is sold on rather than a list this site would
		# have to keep up to date.
		if u.has_status("discipline"):
			u.discipline_turns += 1
			_stamp_discipline_chip(u)
		# BATCH BU — FORTIFIED SPIRIT sheds a step. Its own function for the
		# standing reason (`_run_battle` cannot be driven headlessly, so a rule
		# buried in this loop could only ever be checked by a grep and its
		# negative control could never fail), and called from HERE, at the start
		# of the HOLDER's turn, because the decay is what the ability is about:
		# the ally has to be healed INSIDE the window or the loan takes real
		# health back out on the way down.
		_fortified_tick(u)
		# Endurance (Warden talent): armor stacks while unhealed by others,
		# shown as a buff chip that tracks the current bonus.
		if u.endurance_ranks > 0:
			if u.healed_externally:
				u.endurance_stacks = 0
				u.remove_display_chip("endurance")
				_log("   → Talent: Endurance resets (%s was healed)" % u.unit_name,
					"#b0a8e0")
			else:
				u.endurance_stacks += 1
				# Capped at +75% to match effective_armor() — the chip must
				# never advertise a bonus the damage path cannot grant.
				var e_pct := mini(3 * u.endurance_ranks * u.endurance_stacks, 75)
				var e_desc := "Endurance: +%d%% armor for every turn\nwithout an external heal (cap +75%%).\nCurrently +%d%% armor (%d-turn streak)." % [
					3 * u.endurance_ranks, e_pct, u.endurance_stacks]
				u.set_display_chip("endurance", "Endurance", "+%d%%" % e_pct,
					Color(0.76, 0.68, 0.48), e_desc)
				_log("   → Talent: Endurance — %s hardens (+%d%% armor)" % [
					u.unit_name, e_pct], "#b0a8e0")
			u.healed_externally = false
		if u.broken_pending:
			u.broken_pending = false
			_message("%s is Broken and loses their turn!" % u.unit_name)
			_log("%s loses their turn (Broken)" % u.unit_name, "#c070e0")
			_discard_intent(u, "broken")
			_declare_intent(u)
			await _wait(1.0)
			if u.broken_extra_turns > 0:
				# Overpower held the wound open — the window runs on.
				u.broken_extra_turns -= 1
				u.broken_pending = true
				_log("%s stays Broken (held by Overpower)" % u.unit_name, "#c070e0")
			else:
				u.recover_from_break()
				# Guard Breaker (capstone): the guard never truly returns —
				# a recovering enemy's meter refills to 50 instead of 0.
				if not u.is_hero and _living_hero_with("guard_breaker") != null:
					u.pressure = 50
					u.refresh_bars()
					u.float_text("BREAK 50", Color(0.8, 0.4, 1.0))
					_log("   → Capstone: Guard Breaker — %s's meter refills to 50" % \
						u.unit_name, "#c070e0")
			u.next_time += BASIC_DELAY * 100.0 / u.effective_speed()
			if _wasting_tick(u):
				_check_end()
			continue
		if u.is_hero:
			await _player_turn(u)
			if _readout != null:
				_readout.turn_close(u)
			_wasting_tick(u)
		else:
			await _enemy_turn(u)
			# BATCH BL §1 — DECLARE ON SCHEDULE. The turn is over, so the next
			# action is chosen NOW and shown. It sits here rather than at the
			# bottom of `_enemy_turn` because that function has eight returns
			# (debug skip, wind-up landing, three madness branches, two empty-
			# board guards) and a declaration owed on every one of them is a
			# declaration owed by the CALLER.
			_declare_intent(u)
			# BATCH IO §1 — WASTING REACHES BOTH SIDES: an enemy's turn ends as a hero's does. Below the
			# declaration, which BL §1 puts right after the turn; a body the clock fells never acts on it.
			_wasting_tick(u)
		# BATCH FK — THE RUNE OF THE GRACE PAYS HERE, at the end of the acting
		# unit's turn, which is the position the rune's own sentence names.
		# `_run_battle` cannot be driven headlessly, so the body is its own
		# function (the AR / `_ground_faith_tick` / `_perfected_toxin_tick`
		# precedent) and this is one call.
		await _grace_echo(u)
		_check_end()
	if active_unit != null and is_instance_valid(active_unit):
		active_unit.set_plate_active(false)


# **BATCH FK — THE RUNE OF THE GRACE'S SECOND SINGING.** Its own function for
# the standing reason (`_run_battle` cannot be driven headlessly, so a clause
# inside its loop has no reachable negative control), and it is deliberately
# NOT a status: the echo is owed for exactly one turn-end and a status would
# have to be applied, ticked and removed to say that.
#
# **IT PAYS EVERY HERO, NOT THE CASTER'S TARGET**, because the Hymn does — and
# it goes through `heal_amount` like the first pass, so Bloodless, Unmade,
# Caught Fast and the Rune of the Martyr all refuse it exactly as they refuse
# the original. The crit is rolled fresh: the echo is a second singing, not a
# copy of the first one's dice.
func _grace_echo(u: BattleUnit) -> void:
	if u == null or u.grace_echo_pct <= 0.0:
		return
	var ge_pct := u.grace_echo_pct
	u.grace_echo_pct = 0.0
	if u.dead or battle_over:
		return
	_sfx("heal", -6.0, 1.2)
	for h in heroes.filter(func(he): return not he.dead and not he.is_companion):
		var ge_crit := _heal_crit_mult(u)
		var ge_amt := int(h.max_hp * ge_pct * ge_crit)
		var ge_got: int = h.heal_amount(ge_amt, h != u)
		if ge_got <= 0:
			continue
		h.float_text("+%d%s" % [ge_got, "!" if ge_crit > 1.0 else ""],
			Color(0.4, 0.9, 0.45), ge_crit > 1.0)
		_stat_heal(u, ge_got, h)
		_bank_overheal(u, h)
		_overflow_spill(u, h)
		_vestments_ward(u, h, ge_got)
	_log("   → Rune: the Grace — the hymn is sung again as the turn closes (%d%%)" % \
		int(round(ge_pct * 100.0)), "#70d878")


# ══ BATCH IN §1 — WASTING: A CLOCK ON THE FIGHT — BOTH SIDES SINCE IO §1 ══════════════
#
# **At the end of every turn, whoever took it loses `Run.WASTING_PCT` of its maximum
# health** — hero and enemy alike (IO §1) —
# the turn it took, and a turn a stun, a freeze or a Break cost it, which still counts
# here as every timer's turn does. Its own function for the AR trap's reason
# (`_run_battle` cannot be driven headlessly), and called at each of the five places a
# turn ends: the hero's, the enemy's, and the three lost-turn branches either side meets.
# **A companion never wastes**: it takes no turn (a summon carries `next_time = INF`), the
# per-turn reason a companion receives no per-turn effect.
#
# **IT IS NOT A STRIKE, SO IT GOES THROUGH THE TICK DOOR** (`take_tick_damage`), which
# no barrier, no armor and no *Less Damage Taken* reaches — the last says *strike damage*
# since IM. What reads every damage a body takes does read it, as it reads a Burn tick:
# on a hero, the recap, the party's save, Second Wind's and Battle Trance's ledgers,
# Momentum's taken half, and the two rule engines that split or pay for damage taken (the
# Oathkeeper's covenant, the Leech's siphon); on an enemy, Frostbind's mirror (the bond
# pays out on any damage its body suffers) and nothing that reads a dealer. **It names
# nobody**: the frame carries the modifier's name and no source, so it is no hero's and no
# enemy's to be credited, fed or paid by — **A UNIT IT FELLS WAS KILLED BY NOBODY** (the
# bomb's rule): no Reaver's kill, no damage-dealt credit, and, as at every non-strike
# damage site, no on-death hook. It can fell either side, as a tick can. A turn that
# decided the fight ends nothing — the clock stops with the last body of the other side.
# Returns whether the unit fell.
func _wasting_tick(u: BattleUnit) -> bool:
	if u == null or u.dead or u.is_companion or battle_over:
		return false
	var ws_foes: Array = enemies if u.is_hero else heroes
	if ws_foes.all(func(f): return f.dead):
		return false
	if not _modifier_is("wasting"):
		return false
	var ws_name := String(Run.MODIFIERS["wasting"]["name"])
	var ws_amt := maxi(int(round(u.max_hp * Run.WASTING_PCT)), 1)
	var ws_was_src := _dmg_src
	var ws_was_label := _dmg_label
	var ws_was_name := _dmg_src_name
	_dmg_frame(null, ws_name, ws_name)
	var ws_before := u.hp
	ws_amt = _rootbound_precut(u, ws_amt)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
	var ws_died: bool = u.take_tick_damage(ws_amt, "-%d %s" % [ws_amt, ws_name.to_upper()],
		Color(0.62, 0.66, 0.42))
	_dmg_frame(ws_was_src, ws_was_label, ws_was_name)
	_log("%s wastes — %d health lost as the turn ends (%s)" % [u.unit_name,
		ws_before - u.hp, ws_name], "#a8a868")
	if ws_died:
		_stat("hero_deaths" if u.is_hero else "enemy_deaths")
		_message("%s succumbs to %s!" % [u.unit_name, ws_name])
		_log("† %s dies" % u.unit_name, "#e05050")
	return ws_died


# WATCHTOWER's own function (the `_run_battle`-cannot-be-driven-headlessly
# rule): it pulls the Cleric to the front of the timeline when a hero crosses
# the line. `watchtower_used` is cleared at the top of each of HER turns, so
# it fires at most once between her turns however many heroes fall.
func _watchtower_check() -> void:
	var cleric := _living_hero_with("watchtower")
	if cleric == null or cleric.watchtower_used:
		return
	var in_need := false
	for h in heroes:
		if not h.dead and not h.is_companion \
				and h.hp <= h.max_hp * 0.01 * cleric.watchtower:
			in_need = true
			break
	if not in_need:
		return
	var soonest := INF
	for u in heroes + enemies:
		if not u.dead and not u.is_companion and u.next_time < soonest:
			soonest = u.next_time
	if cleric.next_time <= soonest:
		return  # she is already next; nothing to pull
	cleric.watchtower_used = true
	cleric.next_time = maxf(soonest - 0.01, _clock)
	_log("   → Talent: Watchtower — %s answers at once" % cleric.unit_name,
		"#b0a8e0")


func _ambush_spend(u: BattleUnit) -> void:
	if _ambush_left <= 0 or u.is_hero:
		return
	_ambush_left -= 1
	if _ambush_left == 0:
		for h in heroes:
			h.next_time = _ambush_moved_on(h, h.next_time, _clock)


func _next_unit() -> BattleUnit:
	var alive := (heroes + enemies).filter(func(u): return not u.dead)
	if alive.is_empty():
		return null
	var free := alive.filter(func(u): return not _ambush_waits(u, u.next_time, _ambush_left))
	if not free.is_empty():
		alive = free
	var outpaced := _modifier_is("outpaced")
	var best: BattleUnit = alive[0]
	for u in alive:
		if _turn_precedes(u, u.next_time, best, best.next_time, outpaced):
			best = u
	return best


# BATCH BM §2 — THE FIVE ROW-8 NODES THAT FIRE AT A HERO'S TURN START, in
# one function rather than five clauses inside `_player_turn`. Its own
# function for the standing reason: `_player_turn` awaits an ability pick
# that never comes headlessly, so anything buried in it can only ever be
# checked by a grep and its negative controls could never fail.
func _row8_turn_start(u: BattleUnit) -> void:
	# WAITING GUARD (Swordmaster, Poise row 8): a turn he was not struck
	# banks a parry. `damaged_since_turn` is the existing bookkeeping — it is
	# cleared for beasts in the companion tick, and set by take_hit for
	# everyone — so this needs no second flag.
	if u.waiting_guard > 0:
		if not u.damaged_since_turn and u.banked_guards < u.waiting_guard:
			u.banked_guards += 1
			var wg_desc := "Banked Guards: %d — each parries one attack outright." % u.banked_guards
			u.set_display_chip("waiting_guard", "Waiting Guard", "%d" % u.banked_guards,
				Color(0.5, 0.8, 0.95), wg_desc)
			_log("   → Talent: Waiting Guard — %s banks a parry (%d held)" % [
				u.unit_name, u.banked_guards], "#b0a8e0")
		u.damaged_since_turn = false
	# STANDARD BEARER (Warden, Banner row 8): every ally wears a share of his
	# armor. Re-stamped every turn rather than once, because his armor MOVES
	# (Endurance climbs, Dominant Presence reads debuffs applied) and a share
	# stamped at spawn would be a share of a number that no longer exists.
	if u.standard_bearer > 0:
		var share := u.effective_armor() * 0.01 * u.standard_bearer
		for ally in heroes:
			if ally.dead or ally == u or ally.is_companion:
				continue
			var sd_desc := "Standard Bearer: +%d%% armor, lent by %s." % [
				int(round(share * 100.0)), u.unit_name]
			if not ally.update_status("standard", "+%d%%" % int(round(share * 100.0)),
					sd_desc):
				ally.add_status("standard", "Standard Bearer",
					"+%d%%" % int(round(share * 100.0)),
					Color(0.75, 0.7, 0.5), -1, sd_desc)
			ally.get_status("standard")["armor"] = share
	# COLD STORAGE (Cryomancer, Deep Freeze row 8): the hold pays the PARTY a
	# second currency for as long as it lasts, and it reads DEPTH — how many
	# he is holding, which Second Prison and Absolute Zero exist to raise.
	if u.cold_storage > 0 and not _holds.is_empty():
		var held := _holds.size()
		for ally in heroes:
			if ally.dead or ally.is_companion or ally.max_resource <= 0:
				continue
			var back := maxi(int(round(ally.max_resource * 0.01
				* u.cold_storage * held)), 1)
			ally.resource = mini(ally.resource + back, ally.max_resource)
			ally.refresh_bars()
		_log("   → Talent: Cold Storage — the prison feeds the heroes (%d held)" % \
			held, "#b0a8e0")
	# KINDRED (Beastmaster, devotion row 8): Loyalty buys a KIND rather than a
	# quantity — past a depth the arrival effect stops being something the
	# beast DID and becomes something it DOES.
	if u.kindred > 0:
		for beast in _beasts(u):
			if int(u.loyalty.get(beast.companion_kind, 0)) >= u.kindred:
				_log("   → Talent: Kindred — %s's bond calls the arrival again" % \
					beast.unit_name, "#b0a8e0")
				_arrival_for_kind(u, beast.companion_kind, beast, null)
	# TRAP RE-ARM (Survivalist, Snares row 8 — Set and Forget). The spring
	# marks the trap owed; his next turn puts it back out.
	if u.set_and_forget > 0 and u.trap_rearm > 0:
		u.trap_rearm = 0
		u.deadfall_armed = maxi(u.deadfall_armed, 1)
		u.deadfall_dormant = 0
		_stamp_deadfall_chip(u)
		_log("   → Talent: Set and Forget — the trap re-arms itself", "#b0a8e0")


func _player_turn(u: BattleUnit) -> void:
	if enemies.all(func(e): return e.dead):
		return  # a companion or DoT already ended it; the loop will notice
	current_hero = u
	item_used = false
	resolve_used = false  # BATCH LB — one Resolve call a turn, as one item
	_resolve_press_owed = 0.0
	empower_armed = false  # Mercy Empowerment never carries between turns
	overdraw_armed = 0     # nor does an Ambusher's overdraw (BATCH KB)
	u.rampage_chains = 0   # the capstone's kill-recast budget is per turn
	u.res_cast_this_turn = false  # Resonant Core pays the FIRST cast of a turn
	u.watchtower_used = false     # Watchtower pulls her turn forward once a turn
	u.poise_pivot_used = false    # BATCH DR §3: Battle Poise buys ONE free pivot a turn
	_row8_turn_start(u)           # BATCH BM §2's five turn-start row-8 nodes
	# Thin Air (Batch AQ): THE one read site for mod_no_regen. It stops the
	# DRIP and nothing else — attacks that BUILD resource are untouched, which
	# is why a Rage hero survives it better than a Mage. That asymmetry is the
	# modifier, not a hole in it.
	if _readout != null:
		_readout.turn_open(u)
	if not u.mod_no_regen:
		if u.resource_name == "Mana":
			# Evocation (Mage class passive) adds mana_regen_bonus.
			u.resource = mini(u.resource + _mana_regen(u), u.max_resource)
			u.refresh_bars()
		elif u.resource_name == "Focus":
			u.resource = mini(u.resource + 15, u.max_resource)
			u.refresh_bars()
		elif u.resource_name == "Rage":
			u.resource = mini(u.resource + 5, u.max_resource)
			u.refresh_bars()
	# BATCH BS §2 — THE OVERBURN BILL USED TO BE CHARGED HERE, immediately after
	# the regen drip, and the ORDER was called the design. Both the call and the
	# function are DELETED: no Mana leaves the Pyromancer at turn start under any
	# burn load, and there is no constant to flip to bring it back. See
	# `_overburn_mult` for the whole argument.
	# BATCH AY §0's SECOND NEW NUMBER: under The Pack, how often TWO beasts
	# are actually standing. A capstone that fields two and then loses one
	# immediately is not the capstone it claims, and only a per-turn sample
	# can tell those apart. Sampled here because this is the one line that
	# runs once per hunter turn whatever else he does.
	if u.the_pack > 0 and not u.is_companion:
		sim_stats["pack_turns"] = sim_stats.get("pack_turns", 0.0) + 1.0
		if _beasts(u).size() >= 2:
			sim_stats["pack_turns_two"] = sim_stats.get("pack_turns_two", 0.0) + 1.0
	# Companions have no turns of their own: their statuses tick (and Breaks
	# recover) with their master. Standing at the hunter's side earns Loyalty.
	for tick_b in _beasts(u):
		_gain_loyalty(u, tick_b.companion_kind)
		# Unbroken Watch: an unbloodied beast grows more devoted.
		if u.unbroken_watch > 0 and not tick_b.damaged_since_turn:
			_gain_loyalty(u, tick_b.companion_kind)
		tick_b.damaged_since_turn = false
		# Spirit Bond's delayed mending lands before the timers tick away.
		if tick_b.has_status("spirit_heal"):
			var csb: int = tick_b.heal_amount(
				maxi(tick_b.status_power("spirit_heal"), 1))
			tick_b.float_text("+%d" % csb, Color(0.4, 0.9, 0.45))
			_log("   → Spirit Bond mends %s for %d" % [tick_b.unit_name,
				csb], "#70d878")
		tick_b.tick_statuses()
		# Bestial Wrath / Vigor fading: the borrowed bulk leaves the beast.
		if not tick_b.has_status("bestial") \
				and (tick_b.bestial_hp_bonus > 0 \
				or tick_b.bestial_armor_bonus > 0.0):
			tick_b.max_hp -= tick_b.bestial_hp_bonus
			tick_b.hp = clampi(tick_b.hp, 1, tick_b.max_hp)
			tick_b.armor -= tick_b.bestial_armor_bonus
			tick_b.bestial_hp_bonus = 0
			tick_b.bestial_armor_bonus = 0.0
			tick_b.refresh_bars()
			_log("%s's Bestial Wrath subsides" % tick_b.unit_name, "#909090")
		if not tick_b.has_status("vigor") and tick_b.vigor_hp_bonus > 0:
			tick_b.max_hp -= tick_b.vigor_hp_bonus
			tick_b.hp = clampi(tick_b.hp, 1, tick_b.max_hp)
			tick_b.vigor_hp_bonus = 0
			tick_b.refresh_bars()
		if tick_b.broken:
			tick_b.broken_pending = false
			tick_b.recover_from_break()
	# Batch U drink policy: a hero opening a turn below 35% HP drinks a
	# carried Health Potion before any other action — nothing cleverer, so
	# the effect stays attributable. Run sims only (RunSim.items_on):
	# standalone and sweep battles stay dry to keep the R/S baselines.
	# BATCH IP §2 — AND THE POTION IT DRINKS IS THE PLAYER's: `Run.health_potion_heal` of its own maximum
	# (CT §6), read where the player's use path reads it. The bot drank a flat 40 from CT to IP — another
	# potion than the one the game has, so every measurement that turns on healing measured that one.
	# The POLICY (below 35%, before acting) is the bot's and unchanged; the potion is the game's.
	if autoplay and RunSim.active and RunSim.items_on and not u.is_companion \
			and u.hp < u.max_hp * 0.35 and int(items["health"][1]) > 0:
		items["health"][1] -= 1
		item_used = true
		var drank: int = u.heal_amount(Run.health_potion_heal(u.max_hp), true)
		u.float_text("+%d" % drank, Color(0.4, 0.9, 0.45))
		_log("Item: Health Potion — %s +%d HP (bot)" % [u.unit_name, drank],
			"#e0c060")
		RunSim.items_used += 1
	# BATCH LB — THE BOT CALLS RESOLVE BEFORE IT ACTS, through the player's door (`_resolve_call`) at the player's prices,
	# one a turn. Its choice is a POLICY (`_bot_resolve_pick`), and like the potion above it is a run sim's only.
	if autoplay and RunSim.active and not battle_over:
		await _bot_resolve(u)
	if _readout != null:
		_readout.turn_choose(u)
	_show_actions(u)
	var ab: Ability
	var auto_target: BattleUnit = null
	if autoplay:
		var pick := _autoplay_pick(u)
		ab = pick[0]
		auto_target = pick[1]
	else:
		ab = await _ability_picked
		_target_what = ab.display_name   # BATCH LL §3 — the target line's name
		_preview_locked = true
		_rebuild_turn_bar(u, ab)
	action_panel.visible = false

	var target: BattleUnit = null
	var grade := "good"
	while true:
		var used_targeting := false
		# BATCH GM §3 — WITH THE SPLIT SHIELD HELD, SHIELDWALL NAMES A HERO. The
		# rune's half goes to "the hero he sets it in front of" (its word since IS §4), a choice,
		# so the self-cast below does not apply: the picker offers the other living
		# heroes (`_split_shield_allies`), the bot takes whatever its rotation
		# named when that is one of them, and a Warden standing alone sets it in
		# front of nobody — the target is himself and he keeps his half.
		if ab.special == "shield_block" and u.rune_split_shield > 0:
			var ss_pool := _split_shield_allies(u)
			if ss_pool.is_empty():
				target = u
			elif autoplay:
				target = auto_target if ss_pool.has(auto_target) \
					else _lowest_hp(ss_pool)
			elif ss_pool.size() == 1:
				target = ss_pool[0]
			else:
				used_targeting = true
				target = await _pick_target(ss_pool)
		elif ab.special in ["rally", "focus", "surge", "quickdraw",
				"phoenix", "hymn", "retaliate", "unity", "tripwire",
				"mana_shield", "divine_wrath", "shield_block", "hold_the_line",
				"battle_shout", "blood_price", "immolate", "stabilize",
				"overcharge", "cons_ground", "bulwark", "dark_pact", "hysteria",
				"instinct", "bestial", "spirit_bond", "hold_breath", "ashes",
				"venom_coat", "deadfall", "guard_change", "interpose",
				"wildfire", "backdraft", "intercession",
				# BATCH BO §5. `cinderfall` and `choking_smoke` are deliberately
				# NOT here: both carry `aoe`, so they fall through to the aoe
				# branch below and auto-target exactly as Flamewave and Blizzard
				# already do. `winters_toll` reads the ledger of held enemies
				# rather than a click, which is why it is a self-cast.
				"winters_toll", "null_field", "call_wilds", "snare_line",
				# BATCH BP. `blood_offering` costs him his own health and
				# `eye_of_storm` takes the WHOLE field, so neither has a target
				# to click; `covering_guard` is ally-facing and falls through to
				# the ALLY branch below, where its pool excludes him.
				"blood_offering", "eye_of_storm",
				# BATCH CB. FOUR of the nine name no target. `deep_winter` reads the
				# ledger of HELD enemies rather than a click (Winter's Toll's reason,
				# one card later); `emberkeep`, `resonant_field` and `threshold` are
				# ordinary self-casts. `firedraw`, `pyre_wake` and `frostbind` are NOT
				# here — all three name an enemy, and Frostbind names TWO (it carries
				# `choose_two`, so the second click is the existing picker Shrapnel
				# Charge and Hex of Ruin already use). Cold Iron and Unmaking carry no
				# `special` at all and never reach this list.
				"deep_winter", "emberkeep", "resonant_field", "threshold",
				# BATCH BQ. Four of the twelve are self-casts and two are
				# party-wide, which is the same thing to this list. `dispel`,
				# `kit_heal`, `unburden` and `undying_vigil` are NOT here:
				# the first picks either side (see below) and the other three
				# are ally-facing and fall through to the ALLY branch.
				"magic_barrier", "mirror_image", "mana_well", "blink",
				"consecration", "exhortation",
				# BATCH BR. Five of the twelve have nothing to click:
				# `field_dressing`, `camouflage`, `arcane_arrows`,
				# `battle_trance` and `ironclad` are self, `warcry` is
				# party-wide, which is the same thing to this list. `rally_ally`
				# is NOT here — it is ally-facing and falls through to the ALLY
				# branch below, where its pool excludes him for the reason
				# Covering Guard's does.
				# BATCH CK §2 renamed `iron_will` -> `ironclad` here; this and
				# the `_resolve` match are the ability's only two read sites.
				"field_dressing", "camouflage", "arcane_arrows",
				"battle_trance", "ironclad", "warcry",
				# BATCH BT. `slow_burn` takes the WHOLE enemy team and the other
				# two are self, so none of the three has anything to click.
				# `killing_frost` is NOT here: it carries `aoe`, so it falls
				# through to the aoe branch below and auto-targets exactly as
				# Cinderfall and Blizzard already do. BATCH DR's `wheeling_cut`
				# is the same shape and is likewise absent. `funeral_pyre`,
				# Stoke, Arcane Bolt and Arcane Echo all name ONE enemy and fall
				# through to the ordinary target picker, and so does
				# `counter_time`.
				"slow_burn", "hoarfrost_armor", "inner_arcane",
				# BATCH BU. `shared_grief` is self; `ordination` picks the
				# LOWEST-Faith ally by rule rather than by click, which is the
				# whole design and is why it is a self-cast rather than an
				# ally-facing one; `reliquary` pays the WHOLE party and
				# `anointing` anoints it, which is the same thing to this list.
				# `recant` and `fortified_spirit` are NOT here — both are
				# ally-facing and fall through to the ALLY branch below.
				# `reprisal`, `suffering` and `transference` each name ONE enemy
				# and fall through to the ordinary target picker.
				"shared_grief", "ordination", "reliquary", "anointing",
				# BATCH BW. FOUR of the nine have nothing to click:
				# `reckless_abandon` and `berserk` spend his own bar,
				# `battle_poise` and `feigned_guard` are the Swordmaster's own
				# guard, and `aegis_wall` pays the WHOLE party, which is the
				# same thing to this list. `shield_slam` and `vendetta` each
				# name ONE enemy and `blood_debt` and `sever` are ordinary
				# attacks — all four fall through to the ordinary target picker.
				"reckless_abandon", "berserk", "battle_poise", "feigned_guard",
				"aegis_wall",
				# BATCH CE, REVISED AT CG. FOUR of the nine have nothing to click:
				# `divine_presence` and `alms` open a window on HOLY herself,
				# `jubilee` (Blessing of the Faithful) spends the Devout's own
				# meter, and `elevation` hands Faith to the WHOLE party, which is
				# the same thing to this list. `mantle` is NOT here — it is
				# ally-facing and falls through to the ALLY branch below, and CG's
				# `vespers` joins it there; `breaking_darkness`, `requiem` and
				# `penance` each name ONE enemy and fall through to the ordinary
				# target picker.
				# BATCH CH. FIVE of the nine have nothing to click: `last_howl`,
				# `succession` and `fault_line` are windows on the hunter himself,
				# `stalking_horse` makes him the mark rather than choosing one, and
				# `downwind` covers the whole field, which is the same thing to this
				# list. `unleash` and `cull` each name ONE enemy and `drumfire` is an
				# ordinary attack — all three fall through to the target picker.
				"divine_presence", "alms", "jubilee", "elevation",
				"last_howl", "succession", "fault_line", "stalking_horse",
				"downwind",
				# BATCH CI. EIGHT of the nine have nothing to click, which is what a
				# class third made of self-buffs and passive-readers looks like:
				# `unslaked` and `spite` open windows on the Berserker himself,
				# `anvil`, `recompense` and `turn_the_blade` change what one of his
				# OWN blocks does, and `discipline`, `answering_steel` and `formless`
				# are the Swordmaster's own guard. BOIL OVER is the only one of the
				# nine that is not here — it names ONE enemy, and it carries no
				# `special` at all, so it never reaches this list in the first place.
				"unslaked", "spite", "anvil", "recompense", "turn_the_blade",
				"discipline", "answering_steel", "formless",
				# BATCH HL §1 — TEN THAT ASKED FOR AN ENEMY AND NEVER READ ONE. The
				# designer met Preparation: it carries no `target`, so it defaulted to
				# ENEMY, its special was missing here, and the ordinary picker asked
				# for an enemy its handler never reads — it writes the caster alone.
				# Every arm of `_resolve_special` was swept for the same shape (no
				# damage, no Break damage, no area, and no read of `target`): nine
				# more. Sanctuary heals every ally; Salve, Dug In and Thick Hide lay
				# a status on the caster; Bloodbond, Bear the Brunt and Ghostpack
				# stamp the hunter; Bring It Down stamps every hero; and Savage Sweep
				# picks its own three. `check_hl` §1 re-derives the population.
				"preparation", "sanctuary", "salve", "dug_in", "thick_hide",
				"bloodbond", "bear_brunt", "ghostpack", "bring_it_down",
				"savage_sweep"]:
			target = u  # self/party effects need no target choice
		elif ab.special == "summon" and not ab.display_name.ends_with("Aguila"):
			# Summons are self-casts — except the eagle, whose arrival dive
			# wants a chosen enemy (falls through to normal targeting).
			target = u
		elif ab.special == "resurrection":
			# Resurrection targets the FALLEN (the usable gate guarantees one).
			var fallen := heroes.filter(func(h): return h.dead)
			if autoplay and not fallen.is_empty():
				# The bot cannot click the picker — with 2+ fallen it would
				# await a target forever and hang the whole sim run.
				target = fallen[0]
			elif fallen.size() == 1:
				target = fallen[0]
			elif fallen.size() > 1:
				used_targeting = true
				target = await _pick_target(fallen)
		elif ab.aoe or ab.random_hits > 0:
			var foes := enemies.filter(func(e): return _pickable(e))
			target = foes[0]  # resolve picks the real targets
		elif autoplay:
			target = auto_target
		else:
			var pool: Array
			# BATCH BQ — DISPEL IS THE ONLY ABILITY IN THE GAME WHOSE TARGET MAY
			# BE EITHER SIDE, and this is where that is bought: ONE widened pool
			# rather than a third `Ability.Target` value. An enum entry would
			# have to be understood by the enemy AI's re-validation, the intent
			# classifier, the bot's own targeting and `_ability_usable` — four
			# places that would each need a rule for a case only one card uses.
			# `_resolve_special` reads `target.is_hero` and knows which half it
			# is, which is the whole cost of the feature.
			if ab.special == "dispel":
				pool = _hero_side()
				pool.append_array(enemies.filter(func(e): return _pickable(e)))
			elif ab.target == Ability.Target.ALLY:
				# BATCH IR §1b — the pool is `_ally_pick_pool`'s, the one answer the picker,
				# the recast refusal and the button ask (below it, and why).
				pool = _ally_pick_pool(u, ab)
			else:
				pool = enemies.filter(func(e): return _pickable(e))
				# BATCH IK §2 — EXECUTE OFFERS ONLY WHAT QUALIFIES, and since IL §3 the narrowing is
				# `_enemy_pick_pool`'s, the one answer the bot's drafted hook asks too.
				pool = _enemy_pick_pool(u, ab, pool)
			if pool.size() == 1:
				target = pool[0]
			else:
				used_targeting = true
				target = await _pick_target(pool, _target_refusals(u, ab, pool))
		# Dual/triple-choice abilities pick extra, different enemies (the bot
		# skips the clicks and lets _resolve pick its extras randomly).
		# Aguila's Kill Command strikes two chosen targets.
		var kc_two := ab.special == "kill_command" \
			and _beasts(u).any(func(b): return b.companion_kind == "aguila")
		second_target = null
		third_target = null
		if target != null and (ab.choose_two or ab.choose_three or kc_two) \
				and not autoplay:
			var pool2: Array = enemies.filter(func(e): return _pickable(e) and e != target)
			if pool2.size() == 1:
				second_target = pool2[0]
			elif pool2.size() > 1:
				used_targeting = true
				second_target = await _pick_target(pool2)
				if second_target == null:
					target = null  # cancelled: back to the action bar
		if target != null and ab.choose_three and second_target != null:
			var pool3: Array = enemies.filter(
				func(e): return _pickable(e) and e != target and e != second_target)
			if pool3.size() == 1:
				third_target = pool3[0]
			elif pool3.size() > 1:
				used_targeting = true
				third_target = await _pick_target(pool3)
				if third_target == null:
					target = null  # cancelled: back to the action bar
		if target != null:
			# BATCH CN §2 — WHERE THE CHECK COMES OFF, AND IT IS ONE BRANCH
			# BECAUSE THE TWO RULES PRODUCE THE SAME THING: a fixed Good, which
			# is the neutral grade — ×1.0 on damage, ×1.0 on Break damage — so
			# an ability that stops being graded resolves at exactly the value
			# it resolved at on an ordinary press.
			#
			# **IT IS TESTED ABOVE THE AUTOPLAY ROLL, AND THAT ORDER IS LOAD-
			# BEARING.** The bot rolls a 20% Perfect; leave that roll on top and
			# a bot casting Anvil still rolls Perfects nobody can press for,
			# every §3 fold gets paid TWICE in a sim, and the balance numbers
			# stop describing the game the player is playing. CM §3's rule that
			# bot and player face the same consequences is what pins this — it
			# just now cuts the other way, because the consequence is that
			# neither of them is graded at all.
			#
			# THE CRITERION lives on `Ability` (`runs_skill_check`), not here,
			# because the draft card has to ask the same question this line
			# asks: CK taught the card to render Perfect, so a card and a battle
			# that disagreed about whether a bar exists would advertise a bonus
			# that can never fire.
			#
			# BASIC ATTACKS ARE THE SECOND RULE AND THEY ARE NOT THE CRITERION.
			# Every basic has damage AND Break damage, so all of them pass
			# `runs_skill_check` — they lose their bar because a bar on the
			# filler turn is the attention tax §2 exists to stop charging, and
			# there are more of those turns than of any other kind. Read off
			# SLOT 0 rather than off a name, so whichever basic stands there is
			# covered without being listed — the class basic, since GS §1 took the
			# four lineage basics out of slot 0 and into the draft.
			#
			# THE SHARPSHOOTER IS THE ONE EXCEPTION AND IT IS READ OFF THE HERO,
			# NOT THE ABILITY. His basic IS Quick Shot — the same object the
			# Beastmaster and the Mystic carry (`PROTECTED_CORES`) — so there is
			# no card to flag and the question has to be asked of the caster.
			# CO replaces this bar with a multi-press check; removing it here
			# and restoring it there would be churn on the one basic attack that
			# matters most.
			# BATCH CS — AND THE SEQUENCE IS DECIDED HERE, ABOVE ALL THREE
			# BRANCHES, so the bot and the player read the same press count off
			# the same Focus at the same instant. `sc_sequence` is cleared for
			# every attempt: the no-bar branch below leaves it empty, which is
			# the honest answer to "what did the sequence earn" when none ran.
			sc_sequence = {}
			var ss_seq: bool = _is_sharpshooter_basic(u, ab)
			if not ab.runs_skill_check() \
					or (ab == u.abilities[0] and not u.has_engine("lethal_aim")):
				grade = "good"
				break
			if autoplay:
				# BATCH CM §3 — UNCHANGED, AND THAT IS THE POINT. The bot's 20%
				# perfect / 15% sloppy is the same roll it has always made; the
				# gate reads the grade it produces, at the call site below, so a
				# bot Sloppy on one of §1's five loses the same cast a player's
				# does. Without that the bot would play a strictly easier game
				# than the player on exactly the five most decisive abilities.
				#
				# BATCH CS §5 — THE BOT GETS A SEQUENCE ROLL, AND IT IS THE ONLY
				# WAY THIS BATCH REACHES THE SIM AT ALL. The bot never runs the
				# bar; it rolls a grade off these fixed probabilities and is
				# blind to every window this batch widens. Left at one roll, a
				# simulated Sharpshooter never earns the sequence Focus, his ramp
				# reads far weaker than it is, and the sim is the only thing that
				# plays him at volume. Roll per press, STOP AT THE FIRST FAILURE,
				# and apply partial credit exactly as the bar does.
				#
				# AT ONE PRESS THIS IS THE OLD LINE EXACTLY — one `randf()`, the
				# same two thresholds — so every other hero's roll and the RNG
				# stream behind it are untouched.
				var seq_presses: int = _sequence_presses(u) if ss_seq else 1
				var seq_landed := 0
				grade = "fail"
				for i in seq_presses:
					var roll := randf()
					var one := "perfect" if roll < 0.20 else ("fail" if roll > 0.85 else "good")
					if i == 0:
						grade = one
					if one == "fail":
						break
					seq_landed += 1
				# BATCH GE §1 — AND WHETHER A MISS ENDED IT, written here where the
				# roll failed: the Long Draw charges for a miss at the payout, and a bot
				# that recorded none would play the rune with no cost at all.
				sc_sequence = {"presses": seq_presses, "landed": seq_landed,
					"full": seq_landed >= seq_presses,
					"missed": seq_landed < seq_presses}
				break
			# Auto-cast abilities (no target click) can cancel during the skill check.
			# BATCH CM §1 — the bar is told WHICH KIND of cast it is grading, so the
			# stakes are on screen at the moment of the press. It is not told which
			# ABILITY: the grader stays argument-free and the gate is tested here.
			#
			# BATCH CS §1 — AND THE PROFILE IS BUILT NOW, from Focus held AT THE
			# MOMENT THE BAR OPENS. Reading it any earlier would price the
			# sequence off a meter the targeting step could still have moved.
			grade = await _run_skill_check(true, "gated" if ab.gated else "",
				_sharpshooter_basic_profile(u) if ss_seq else {})
			if grade != "cancel":
				break
		# Cancelled: back to the action bar to pick something else.
		if autoplay:
			# The bot has no action bar to return to — a null target here is
			# a targeting bug; fall back to the basic attack on the first
			# living enemy so a sim NEVER hangs awaiting a click.
			push_warning("autoplay: null target for %s — basic-attack fallback"
				% ab.display_name)
			ab = u.abilities[0]
			auto_target = enemies.filter(func(e): return _pickable(e)).front()
			continue
		_preview_locked = false
		_rebuild_turn_bar()
		_show_actions(u)
		ab = await _ability_picked
		_target_what = ab.display_name   # BATCH LL §3 — the target line's name
		_preview_locked = true
		_rebuild_turn_bar(u, ab)
		action_panel.visible = false
	# BATCH CM §1 — THE GATE, AND IT IS AT THE CALL SITE FOR THE REASON §0 GIVES.
	# `_resolve` is where EVERYTHING is consumed — the resource, the cooldown, the
	# enemy's Ruin, the companion's Loyalty, Boil Over's whole bar — so refusing
	# to enter it is the whole feature. There is no refund path because nothing is
	# ever taken, which is what makes the two abilities that consume somebody
	# ELSE'S meter (Requiem, Unleash) expressible at all — and Boil Over, which pours
	# out the whole bar since HZ §2, keeps every point of it on a Sloppy.
	#
	# THE GRADER IS NOT INVOLVED. `_grade_skill_check()` takes no arguments and
	# still does; the ability's own flag is tested HERE, against a grade that was
	# produced identically for a gated cast and an ordinary one. (CM's note here
	# said the window constants were untouched because variable widths were a
	# different feature. BATCH CN IS THAT FEATURE — the windows are a profile
	# now — and the sentence above survives it unchanged, which was the point of
	# keeping the grader argument-free in the first place.)
	#
	# IT COVERS AUTOPLAY AND SIMS FOR FREE (§3): the bot's rolled grade arrives in
	# the same local, so a bot Sloppy loses the same cast a player's does.
	# BATCH LB — A PERFECT PRESS FILLS THE HEROES' RESOLVE: the cast's grade, the bar's or the bot's roll, read where the
	# gate reads it. A cast with no bar resolves at Good and fills nothing; a Sharpshooter's sequence is one press here.
	if grade == "perfect":
		_resolve_fill(RESOLVE_PER_PERFECT)
	if autoplay:
		overdraw_armed = _bot_overdraw(u, ab, target)  # BATCH KB — the Ambusher's policy; 0 for anyone else
	if ab.gated and grade == "fail":
		await _gated_failure(u, ab)
	else:
		_play_cast_vfx(u, ab, target)
		await _resolve(u, ab, target, grade)
	# BATCH CS §3 — THE SEQUENCE PAYS, AND IT PAYS AFTER `_resolve` FOR A REASON
	# THE FOCUS ENGINE MAKES CONCRETE. `_sharpshooter_focus` runs inside
	# `_resolve`, and on a TARGET SWITCH it dumps the meter to zero. Pay the
	# sequence before that and a player who lands four presses on a new mark
	# watches every point he just earned deleted by the same shot that earned
	# it. After the engine, the switch has already been paid for and what the
	# sequence bought survives it.
	_pay_sequence_focus(u, ab)
	_resolve_press_settle(u)  # BATCH LB — a Press On this hero called: its own next turn, now that its action set it
	# ---- BATCH BM §2: the two row-8 nodes that fire when a hero's turn ENDS ----
	# PRACTISED HANDS (Survivalist, Guerilla row 8): the COUNT of actions
	# becomes the weapon. Improvised pays for his first two; this pays for
	# every one after them, and it deliberately skips the ability just cast
	# (a self-refunding cooldown is not a cooldown).
	if u.practised_hands > 0 and not u.dead and not battle_over:
		var ph_cast := String(ab.display_name) if ab != null else ""
		# BATCH BQ re-pointed this at `_tick_cooldowns` — same walk, same skip,
		# same count, one implementation. The skip is still the ability just
		# cast: a self-refunding cooldown is not a cooldown.
		var ph_cut := _tick_cooldowns(u, u.practised_hands, ph_cast)
		if ph_cut > 0:
			_log("   → Talent: Practised Hands — %d cooldown%s tick early" % [
				ph_cut, "" if ph_cut == 1 else "s"], "#b0a8e0")
	# ENTROPY'S TOLL (Arcanist, Entropy row 8): the lane's frame from the
	# other side of Perfect Conversion's ground — self-harm SPENT on purpose
	# rather than refused. It pays health for Resonance, and under Perfect
	# Conversion that health is itself paid in Mana, which is the build.
	if u.entropy_toll > 0 and not u.dead and not battle_over \
			and u.second_resource_name == "Resonance":
		var toll := maxi(int(round(u.hp * 0.05)), 1)
		if u.hp > toll:
			u.take_tick_damage(toll, "TOLL", Color(0.8, 0.55, 1.0))
			_gain_resonance(u, u.entropy_toll)
			_log("   → Talent: Entropy's Toll — %s spends %d health for %d Resonance" % [
				u.unit_name, toll, u.entropy_toll], "#b0a8e0")
	# Pleasure from Pain (Occultist talent): every unique affliction on the
	# enemy team feeds the party as the Occultist's turn ends.
	# BATCH EN — the pair summed into a local before the guard reads it, so a
	# rune-only Occultist is not refused at the door (DP's Whispering Dark case).
	var pp_pct := u.pleasure_pct + u.rune_pleasure_pct
	if pp_pct > 0.0 and not u.dead and not battle_over:
		var pp_uniques := _unique_enemy_debuffs()
		if pp_uniques > 0:
			var pp_amt := maxi(int(round(u.max_hp * 0.01 * pp_pct
				* pp_uniques)), 1)
			for pp_h in heroes.filter(func(h): return not h.dead and not h.is_companion):
				var pp_got: int = pp_h.heal_amount(pp_amt, pp_h != u)
				pp_h.float_text("+%d" % pp_got, Color(0.7, 0.4, 0.9))
				_stat_heal(u, pp_got, pp_h)
			_log("   → Talent: Pleasure from Pain — %d unique debuff%s feed the heroes (%d each)" % [
				pp_uniques, "" if pp_uniques == 1 else "s", pp_amt], "#b0a8e0")
	# Divine Presence (Holy talent): the light settles on the most wounded
	# as the Cleric's turn ends.
	# BATCH EN — the pair summed into a local, on the two above's pattern: the
	# Rune of the Sleepless Vigil is a HOLY rune and its holder need not own the
	# node, so the guard reading `divine_presence_pct` alone would refuse her.
	var dp_pct := u.divine_presence_pct + u.rune_divine_presence_pct
	if dp_pct > 0 and not u.dead and not battle_over:
		var dp_pool := heroes.filter(func(h): return not h.dead and not h.is_companion)
		if not dp_pool.is_empty():
			var dp_t := _lowest_hp(dp_pool)
			if dp_t.hp < dp_t.max_hp:
				var dp_amt := maxi(int(round(dp_t.max_hp * 0.01
					* dp_pct * _healing_done_mult(u))), 1)
				var dp_got: int = dp_t.heal_amount(dp_amt, dp_t != u)
				dp_t.float_text("+%d" % dp_got, Color(0.4, 0.9, 0.45))
				_stat_heal(u, dp_got, dp_t)
				_vestments_ward(u, dp_t, dp_got)
				_log("   → Talent: Divine Presence — %s mends %d" % [
					dp_t.unit_name, dp_got], "#b0a8e0")
	# BATCH BV — PREPARATION (Survivalist draft). LAST IN THE TURN, below every
	# end-of-turn node above, because the extra turn is the turn ENDING and
	# beginning again — anything that fires "as his turn ends" must have fired
	# before the next one starts. It decrements the counter the cast set to 2, so
	# the turn he cast on burns one and fires nothing and his NEXT turn fires.
	_preparation_tick(u)
	_preview_locked = false
	current_hero = null


func _enemy_turn(u: BattleUnit) -> void:
	if debug_enemies_off:
		u.next_time += BASIC_DELAY * 100.0 / u.effective_speed()
		_log("DEBUG: %s skips its turn (enemy attacks off)" % u.unit_name, "#e0a050")
		await _wait(0.25)
		return
	await _wait(0.7)
	# Wind-up landing (Batch V): the hoisted blow comes down — resolved as a
	# plain attack copy (the Hysteria pattern), and the landing IS this
	# turn's whole action. Cancels never reach here: the turn loop drops the
	# charge before a Broken, Frozen, or Stunned charger gets a turn.
	if u.has_status("charging"):
		# BATCH BL §1: the stored blow comes out of `intent`, the ONE declared-
		# action store — the status no longer carries an ability name of its own.
		var ch_stored: Ability = u.intent.get("ability")
		var ch_aim: Variant = u.intent.get("target")
		u.remove_status("charging")
		u.intent = {}
		_refresh_intent_plate(u)
		var ch_pool := _fm_aimable(_hero_side())
		if ch_stored != null and not ch_pool.is_empty():
			var ch_copy: Ability = Ability.make({"display_name": ch_stored.display_name,
				"damage": ch_stored.damage, "pressure": ch_stored.pressure,
				"dmg_type": ch_stored.dmg_type, "anim": ch_stored.anim,
				"delay": ch_stored.delay, "aoe": ch_stored.aoe})
			_message("%s's %s comes down!" % [u.unit_name, ch_stored.display_name])
			_log("%s unleashes the charged %s!" % [u.unit_name,
				ch_stored.display_name], "#e08850")
			await _wait(0.4)
			var ch_t: BattleUnit = ch_pool.pick_random()
			# BATCH KJ — A SINGLE-TARGET WIND-UP (Skullsplitter) LANDS ON THE HERO IT WAS RAISED AT while that hero can still be
			# struck; the draw above is kept, so an area wind-up's dice are the Hurler's as they were.
			if not ch_stored.aoe and ch_aim is BattleUnit and ch_pool.has(ch_aim):
				ch_t = ch_aim
			await _resolve(u, ch_copy, ch_t, "good")
		return
	# Mass Hysteria: the maddened strike a fellow with doubled Break damage,
	# Sundering them (the status holds until they act).
	if u.has_status("hysteria"):
		u.remove_status("hysteria")
		# Acting IS the hysteria's expiry — Lingering Torment listens here
		# too (natural tick-outs go through unit.tick_statuses instead).
		_on_status_expired(u, "hysteria")
		var hys_fellows := enemies.filter(func(e): return _pickable(e) and e != u)
		var hys_basic := _cheapest_attack(u)
		if not hys_fellows.is_empty() and hys_basic != null:
			var hys_target: BattleUnit = hys_fellows.pick_random()
			var hys_copy: Ability = Ability.make({"display_name": hys_basic.display_name,
				"damage": hys_basic.damage, "pressure": hys_basic.pressure * 2,
				"dmg_type": hys_basic.dmg_type, "anim": hys_basic.anim,
				"applies_status": {"id": "sunder", "turns": 3}, "status_chance": 1.0})
			_message("%s lashes out in hysteria!" % u.unit_name)
			_log("%s is hysterical — turns on %s!" % [u.unit_name,
				hys_target.unit_name], "#c070e0")
			_intent_hijacked(u)
			await _wait(0.4)
			await _resolve(u, hys_copy, hys_target, "good")
			return
	# Bewitch: the charmed basic-attack their own, Dazing them. BATCH IM §0.5 — THE STRIKER IS THE CHARMED
	# ENEMY AND THE DAZE's SOURCE IS DELIBERATELY NOBODY (DI §2: an enemy applying to an enemy under the
	# party's influence is an ambiguous source). The attribution frame names whoever dealt the blow, the
	# charmed body, and a Cleric's source would lengthen an enemy's action for a Hierophant (`_bewitched_strike`).
	if u.has_status("bewitch"):
		if await _bewitched_strike(u):
			_intent_hijacked(u)
			return
	# Psychosis: 50% each turn the madness takes the wheel — supports aid
	# the heroes; the rest maul their own.
	# BATCH DP — THE TWO TALENT READS THAT LIVED HERE ARE GONE. Spread of
	# Madness dialled the leap and Whispers dialled this very chance, and both
	# nodes were re-pointed onto Ruin because PSYCHOSIS HAS NO GUARANTEED
	# APPLIER: Mind Flay is the only card that applies it and DO moved that card
	# into the draft. The seize chance is the flat 50% the status has always
	# carried, with no talent behind it — `spread_ranks`, `spread_ruin` and
	# `whispers_step` all read at their new sites now, and NOWHERE ELSE. A field
	# read in two places under two meanings is a silent order-dependence.
	if u.has_status("psychosis"):
		if randf() < 0.5:
			var psy_support := _psychotic_support(u)
			if not psy_support.is_empty():
				_message("%s aids the enemy in its madness!" % u.unit_name)
				_log("%s is psychotic — its magic serves the heroes!" % u.unit_name,
					"#c070e0")
				_intent_hijacked(u)
				await _wait(0.4)
				await _resolve(u, psy_support[0], psy_support[1], "good")
				return
			var psy_fellows := enemies.filter(func(e): return _pickable(e) and e != u)
			var psy_basic := _cheapest_attack(u)
			if not psy_fellows.is_empty() and psy_basic != null:
				var psy_target: BattleUnit = psy_fellows.pick_random()
				_message("%s turns on its allies!" % u.unit_name)
				_log("%s is psychotic — attacks %s!" % [u.unit_name,
					psy_target.unit_name], "#c070e0")
				_intent_hijacked(u)
				await _wait(0.4)
				await _resolve(u, psy_basic, psy_target, "good")
				return
	# BATCH BL §1 — RESOLUTION. The choice was made at the end of this unit's
	# last turn (or at battle start); everything below re-validates it and
	# resolves it. The three re-validation branches are `_revalidate_intent`.
	# BATCH JL §1 — THE SPEND RIDING THE DECLARATION IS BOUGHT FIRST, FREE (`_warband_free_spend`), and the body then acts as it
	# declared. A stun, a freeze or a hijack above discarded both, and a wind-up's turn declares none. **It is bought BEFORE
	# re-validation clears the declaration**, the rider alone taken off it: the action's own reserve — a heal's price — stays held
	# while the spend is bought, so a body a Raise stands up, which declares at once, cannot set that heal's Malice aside (the
	# fresh reader's finding).
	var sp_decl: Dictionary = (u.intent.get("spend", {}) as Dictionary).duplicate()
	u.intent.erase("spend")
	if not sp_decl.is_empty():
		await _warband_free_spend(u, sp_decl)
	var decl := _revalidate_intent(u)
	if decl.is_empty() or u.dead or battle_over:
		return
	var d_ab: Ability = decl["ability"]
	var d_target: BattleUnit = decl["target"]
	# Flavour captured at SELECTION and emitted HERE, so the log reads in the
	# order the player watches it: the Break exploit and the bear's pull are
	# about the blow landing now, not about the choice made a turn ago.
	for line in decl.get("logs", []):
		_log(String(line[0]), String(line[1]))
	if String(decl.get("message", "")) != "":
		_message(String(decl["message"]))
		await _wait(0.4)
	# BATCH BP — FEINT'S REDIRECT, and its POSITION is the decision. It sits
	# BELOW `_revalidate_intent`, so the enemy has already re-targeted, fallen
	# back or been discarded and what is redirected is the blow that is actually
	# about to land — not the one it was thinking about a turn ago.
	#
	# IT IS ADJACENT TO THE OCCULTIST'S MADNESS LANE AND IS DISTINGUISHED
	# STRUCTURALLY RATHER THAN BY ASSERTION: this takes ONE named attack and
	# nothing else. No status on the victim, no Daze, no Ruin, no persistence,
	# the enemy still chose its own action and still spends its own turn — where
	# Bewitch, Psychosis and Hysteria take the TURN and are counted as
	# `_intent_hijacked` for that reason. The declaration is honoured here, so
	# this is deliberately NOT a hijack and is not counted as one.
	#
	# IT REDIRECTS ATTACKS ONLY. A mender's Healing Wave aimed at a fellow is
	# not a swing to misdirect, and consuming the charge on one would be the
	# ability failing silently — so the mark waits.
	if u.has_status("feinted") and d_ab.damage > 0 and d_target != null \
			and d_target.is_hero:
		var ft_fellows := enemies.filter(func(e): return _pickable(e) and e != u)
		if ft_fellows.is_empty():
			# Nothing to trick it into — the mark HOLDS rather than being spent on
			# a redirect that cannot happen. Said out loud: a charge that silently
			# evaporated would read exactly like the ability not working.
			_log("   → Feint: %s stands alone — the opening keeps" % u.unit_name,
				"#909090")
		else:
			u.remove_status("feinted")
			d_target = ft_fellows.pick_random()
			_message("%s takes the feint!" % u.unit_name)
			_log("%s swings at the opening and finds %s instead (Feint)" % [
				u.unit_name, d_target.unit_name], "#7cc8f0")
			await _wait(0.4)
	# BATCH KJ — STATIC CHARGE (Lightning Storm): at full charge the warband's next single blow strikes every hero, and the
	# charges clear.
	if _kj_combo == "Lightning Storm" and _kj_charges >= STATIC_CHARGES and d_ab != null and d_ab.damage > 0 \
			and not d_ab.aoe and d_ab.special == "" and not bool(decl.get("support", false)):
		d_ab = _kj_area_copy(d_ab)
		_kj_charges = 0
		_kj_refresh_combo_row()
		_log("   → Static Charge: %s's %s strikes every hero" % [u.unit_name, d_ab.display_name], "#9cc8f0")
		_kl_float(u, "Static Charge")
	# BATCH KL — BLOOD IN THE WATER, AIMED AS THE BLOW GOES (`_kl_blood_water_aim`): the weakest hero now, a Singled Out one first.
	d_target = _kl_blood_water_aim(u, d_ab, d_target, bool(decl.get("support", false)))
	await _resolve(u, d_ab, d_target, "good")
	if bool(decl.get("support", false)):
		_forest_bite(u)


# BATCH JL §1 — A SPEND IS A FREE ACTION. The spend a body declared beside its action is bought first on its turn: asked again
# at the door re-validation asks (`_intent_ability_usable` — the list, the cooldown, Heads Down, the Long Silence) and, for a
# Raise, whether its body is still down and unraised; its cooldown starts and its arm in `_resolve_special` pays, as when it
# was the action — and no delay is charged, so the body then acts as it declared, at its own action's delay. ONE A TURN: one
# rides a declaration. A spend that no longer holds is not bought, and the body loses nothing by it.
func _warband_free_spend(u: BattleUnit, sp: Dictionary) -> void:
	var sp_ab: Variant = sp.get("ability")
	if not (sp_ab is Ability) or u.dead or battle_over:
		return
	var ab: Ability = sp_ab
	var t_raw = sp.get("target")
	var t: BattleUnit = t_raw if (t_raw != null and is_instance_valid(t_raw)) else null
	if not _intent_ability_usable(u, ab):
		_log("%s cannot bring %s to bear — the spend is not bought" % [u.unit_name, ab.display_name], "#c8b880")
		return
	if ab.special == "malice_raise" and not _raise_holds(t, u):
		_log("%s: %s finds no fallen body to stand up" % [u.unit_name, ab.display_name], "#909090")
		return
	if ab.special == "malice_overrun" and (_overrun_called.has(u) or not _overrun_holds(t, u)):
		_log("%s: %s finds no fallen body to fill" % [u.unit_name, ab.display_name], "#909090")
		return
	_dmg_frame(u, ab.display_name)
	if not debug_cooldowns_off:
		u.start_cooldown(ab)
	if u.mod_silence:
		u.silence_spent[ab.display_name] = true
	_istat("spend_free")
	await _resolve_special(u, ab, t if t != null else u, "good", 1.0)


# BATCH HO §3 — THE WORN CREST RUNE THAT WRITES `field`, BY THE NAME IT WEARS, for
# a log line that says what paid. Read off the run in hand, so the word is the
# data's and never a literal copy of it here (HL §9: thirteen log lines hold such a
# copy, and each goes stale the day a name moves). Outside a run — a fixture that
# stamps the field by hand — nothing is worn, and the line says "the crest".
func _crest_name_for(field: String) -> String:
	for pr in Run.party_runes:
		var pr_d: Dictionary = pr
		var pr_stat: Dictionary = (pr_d.get("payload", {}) as Dictionary).get("stat", {})
		if bool(pr_d.get("equipped", false)) and pr_stat.has(field):
			return String(pr_d.get("name", "the crest"))
	return "the crest"


# THE FIGHT OPENS: every Oathkeeper binds. Called from `_run_battle` once the
# field is built and every fallen hero is already down.
func _open_rule_engines() -> void:
	for h in heroes:
		if h.dead or h.is_companion:
			continue
		if h.has_engine("covenant_oath") and h.covenant_partner() == null:
			_covenant_bind(h)
		h.refresh_bars()


# A UNIT IS CHOSEN TO ACT, beside Momentum's span. Pounce's quiet span
# closes: a span no blow reached counts toward the opening, a struck one resets
# the count, and the opening re-arms at `OPENING_QUIET_TURNS` — a count that
# starts only once the opening has been spent. An Oathkeeper with no living bond
# (a revived Cleric, or one who found nobody when the fight opened) binds again.
func _rule_engine_turn(u: BattleUnit) -> void:
	if u == null or u.dead or not u.is_hero or u.is_companion:
		return
	# BATCH KB — POUNCE's clock (the Skirmisher's rule, an ordinary rune now), kept at this turn door.
	if u.rune_pounce > 0.0:
		if u.opening_armed or u.opening_struck:
			u.opening_quiet = 0
		else:
			u.opening_quiet += 1
			if u.opening_quiet >= Classes.OPENING_QUIET_TURNS:
				u.opening_armed = true
				u.opening_quiet = 0
				u.float_text("POUNCE READY", Color(0.75, 0.95, 0.55))
				_log("   → Rune: Pounce — %d turns unstruck: %s's bonus returns" % [
					Classes.OPENING_QUIET_TURNS, u.unit_name], "#b8e070")
		u.opening_struck = false
		u.refresh_bars()
	if u.has_engine("covenant_oath") and u.covenant_partner() == null:
		_covenant_bind(u)


# Bewitch: the charmed strike a fellow with their basic attack, Dazing
# them and laying a stack of Ruin. Returns true if it acted.
#
# BATCH IM §0.5 — THE DAZE IS NOBODY's, AND THAT IS DI §2's RULING, NOT A GAP. The charmed enemy swung the
# blow, so the attribution frame names it, and it has no Sanctity and no ledger; the Occultist charmed the
# body and dealt nothing. DI §2 ruled an enemy laying a status on an enemy under the party's influence an
# AMBIGUOUS source and left it unstamped, so `_apply_status` passes no source here on purpose: a Cleric's
# would feed a Hierophant off an enemy's action, let Downwind copy it and book it to him (IL §1a's kept-
# apart four). The Ruin stack is laid on its own line below, through `_gain_ruin`; the Daze feeds nothing.
func _bewitched_strike(u: BattleUnit) -> bool:
	var fellows := enemies.filter(func(e): return _pickable(e) and e != u)
	var basic := _cheapest_attack(u)
	if fellows.is_empty() or basic == null:
		return false
	var bw_target: BattleUnit = fellows.pick_random()
	_message("%s turns on its allies!" % u.unit_name)
	_log("%s is bewitched — attacks %s!" % [u.unit_name, bw_target.unit_name],
		"#c070e0")
	await _wait(0.4)
	await _resolve(u, basic, bw_target, "good")
	if not bw_target.dead:
		_apply_status(bw_target, "dazed", 2)
		_gain_ruin(bw_target, 1)
	elif bw_target.dead:
		# Murderous Intent: a bewitched kill feeds the party's darkest hunger.
		var mi_ranks := _max_hero_rank("murderous_ranks")
		var occ := _living_occultist()
		if mi_ranks > 0 and occ != null:
			var mi_pool := heroes.filter(func(h): return not h.dead and not h.is_companion)
			if not mi_pool.is_empty():
				var mi_t := _lowest_hp(mi_pool)
				var mi_heal := maxi(int(round(occ.max_hp * 0.01 * mi_ranks)), 1)
				var mi_got: int = mi_t.heal_amount(mi_heal, mi_t != occ)
				mi_t.float_text("+%d" % mi_got, Color(0.7, 0.4, 0.9))
				_stat_heal(occ, mi_got, mi_t)
				_log("   → Talent: Murderous Intent — %s feeds on the kill (+%d)" % [
					mi_t.unit_name, mi_got], "#b0a8e0")
	return true


# Psychosis: a maddened support turns its helpful magic on the HERO side.
# Returns [ability, hero_target] or [] when the unit has no such spell.
func _psychotic_support(u: BattleUnit) -> Array:
	var living := _hero_side()
	if living.is_empty():
		return []
	for a in u.abilities:
		if _eff_cost(u, a) > u.resource:
			continue
		# BATCH IO §1 — a Psychosis turn's support pick asks the Long Silence too: a spent ability is not re-used.
		if u.silenced(a):
			continue
		# BATCH JI §1 — and its cooldown: the pick resolves this turn, after the tick.
		if not _enemy_ready(u, a, 0):
			continue
		match a.special:
			"healing_wave", "wild_growth", "totem_pulse", "cleanse_allies":
				return [a, _lowest_hp(living)]
			"enemy_shield":
				return [a, living.pick_random()]
	return []


# Unique debuff ids across the living enemy team (Pleasure from Pain,
# Dark Infusion).
func _unique_enemy_debuffs() -> int:
	var seen := {}
	for e in enemies:
		if e.dead:
			continue
		# BATCH HS §2c — ingredients: a Rupture is a Burn and a Chilled here.
		for s in e.base_statuses():
			if BattleUnit.DEBUFF_IDS.has(s.id):
				seen[s.id] = true
	return seen.size()


# BATCH KZ — A PRIMER LAID IN ITS BEARER's OWN TURN START BLASTS IN IT (Suffering's reason, BU: a drip below the check would
# silently cost a turn). A spring lays its Stun on a lone Ruin at its body's turn start, below the turn start's first check, and
# a Reckoning forms and primes it; the Stun's branch then ticks the one-turn primer away before the next turn start could read
# it, so a Reckoning a spring makes would never blast. The first check consumed any older primer, so one standing here was laid
# since: it blasts now, on the turn its Stun costs. Its own function so a gate can drive it (`_deadfall_tick`'s reason, BD);
# true where its bearer fell.
func _spring_primer_blast(u: BattleUnit) -> bool:
	if u.is_hero or u.dead or not u.has_status("ruin_primed"):
		return false
	_detonate_ruin(u)
	if u.dead:
		_check_end()
		return true
	return false


# BATCH BI §1 — THE PEAK'S ONE RESET, at battle start and ALONGSIDE THE STACKS.
# `faith_peak` never falls inside a battle, so the only thing that can lower it
# is a battle boundary; a peak that survived one would follow a hero out of the
# fight that raised it and pay for the rest of the run, which is the `rot` /
# `conviction_hp_gained` leak in a new field. Fresh units make both fields zero
# by construction today, so this loop is BELT AND BRACES — and it is written as
# its own function called from the battle-start block for the standing reason
# (`_run_battle` cannot be driven headlessly, the AR trap), so the negative
# control "the peak does not survive a battle boundary" can be a real check
# rather than a grep. It runs BEFORE `_swear_opening_oath`, which grants Faith.
func _reset_faith_meters() -> void:
	for h in heroes:
		h.faith_stacks = 0
		h.faith_peak = 0
		h.remove_display_chip("faith")


# BATCH BH §2 — RUNE-ONLY, AND IT IS A RE-POINT RATHER THAN A NEW DESIGN. The
# Rune of the Binding Oath used to buy a release remnant ("a Faith release
# leaves 1 stack standing instead of nothing"); §2 deleted that remnant as one
# of the lane's three frequency multipliers, so the clause had no equivalent
# value left. IT KEEPS THE RELATIONSHIP IT HAS ALWAYS HAD — Faith that persists
# — through the only door the re-spec leaves open: the Devout's own meter,
# which holds rather than releasing. He opens the fight already carrying it.
# (The AZ Deep Sight / AY Deep Bond / AX Hollow Chalice precedent: re-pointed,
# not deleted, and REPORTED rather than hidden. Its second clause,
# `faithful_step`, is untouched and still pays exactly what it advertises.)
func _swear_opening_oath() -> void:
	var devout := _living_devout()
	if devout == null or devout.oath_opening <= 0:
		return
	_log("Rune: the Binding Oath is already sworn — %s opens with %d Faith" % [
		devout.unit_name, devout.oath_opening], "#b0a8e0")
	_gain_faith(devout, devout.oath_opening, "opening")


# The first living hero carrying a talent field (Necrosis, Force of
# Nature — effects that outlive the attacker's identity).
# BATCH LP §4 — THE SHARED MECHANICS THIS FIGHT's HEROES HAVE A CARD TO BUILD, off the fielded heroes' own cards (the
# companions' are their Hunter's) and their engines (Volley's Bleed) — `Run.party_builds`' question asked of the fight, held
# equal to it by `check_lp` §4 on a bare group and on one carrying a builder card.
func _fight_builds() -> Array:
	var names: Array = []
	var engines: Array = []
	for h in heroes:
		if h.is_companion:
			continue
		for ab in h.abilities:
			if ab != null:
				names.append(ab.display_name)
		for e in Classes.MECHANIC_ENGINES:
			if h.has_engine(String(e)):
				engines.append(String(e))
	return Classes.builds_of(names, engines)


# BATCH LP §6 — SEARED VEINS: a Burn its wearer laid (`src_name`, the Burn outliving him as it does) ticks the rune's share
# harder on a body with Bleed on its meter — while someone here builds Bleed. THE ONE ANSWER for the tick.
func _seared_veins(u: BattleUnit, src_name: String, dmg: int) -> int:
	if dmg <= 0 or u.is_hero or u.bleed_buildup <= 0 or src_name == "" or not _mech_builds.has("bleed"):
		return dmg
	for h in heroes:
		if not h.is_companion and h.unit_name == src_name and h.rune_seared_veins > 0:
			return int(round(dmg * (1.0 + 0.01 * h.rune_seared_veins)))
	return dmg


# §1 — ONE PRESS, PLUS ONE FOR EVERY 50 FOCUS HELD, CAPPED AT FOUR.
#
#   0–49 → 1     50–99 → 2     100–149 → 3     150+ → 4
#
# THE CAP IS THE POINT (see `SS_SEQ_MAX_PRESSES`). Read at the moment the bar
# opens, from Focus held at that instant.
func _sequence_presses(u: BattleUnit) -> int:
	if u == null or u.second_resource_name != "Focus":
		return 1
	# BATCH EZ §3 — THE LONG DRAW ADDS ONE PRESS AT EVERY STAGE, AND THE
	# STAGES DO NOT MOVE. `SS_SEQ_STEP` is untouched, so the ladder is still one
	# press below 50 Focus and then 50 / 100 / 150 — the rune raises the CAP by
	# the same one it adds, or the addition would be swallowed at the top of the
	# ladder and the card would pay nothing to the deep-Focus build it is for.
	return clampi(1 + u.rune_long_draw_presses
		+ int(u.second_resource / SS_SEQ_STEP), 1,
		SS_SEQ_MAX_PRESSES + u.rune_long_draw_presses)


# §1/§4 — THE PROFILE HIS BASIC HANDS THE BAR.
#
# **THE OFFSET IS TAKEN AGAINST `SC_PROFILE_DEFAULT` RATHER THAN WRITTEN AS A
# LITERAL**, so it stays an offset FROM everyone else's bar if a later batch
# moves the default — which is what "a fixed offset, not a slope" has to mean
# structurally rather than as a note. `scale` converts the default's tolerance
# in SECONDS into a half-width on his faster sweep, then takes his 15%:
#
#     half = default_half * default_sweep * OFFSET / his_sweep
#
# so `half * his_sweep` is exactly 0.85 of `default_half * default_sweep` — the
# same time in the window, at every press count.
#
# ONLY THE GOOD WINDOW WIDENS WITH THE PRESS COUNT. §4's constant difficulty is
# about LANDING the sequence, and §2 defines "landed" as Good or better, so the
# Good window is the one the rule is about. **The Perfect window is deliberately
# held fixed**, because the first press's Perfect is what sets the damage and §3
# is explicit that a deep-Focus Sharpshooter should ramp faster and NOT hit
# harder per swing. Widen it with the count and depth would buy damage directly,
# beside the meter instead of through it.
func _sharpshooter_basic_profile(u: BattleUnit) -> Dictionary:
	var presses := _sequence_presses(u)
	var scale: float = float(SC_PROFILE_DEFAULT["sweep_time"]) \
		* SS_SEQ_OFFSET / SS_SEQ_SWEEP
	# BATCH EZ §3, RE-READ AT GE — THIS CLAMP IS NOT THE LONG DRAW'S COST.
	# `SS_SEQ_OPEN` is a four-entry table SOLVED so that a one-, two-, three- or
	# four-press sequence lands with the same probability — CS §4's demand that
	# a deeper sequence must not be likelier to break. The rune's press is
	# counted IN `presses`, so below 150 Focus it opens at the longer chain's
	# row and the chain holds as well as the bare one (GC §2b); only at the top
	# stage does a fifth press open at the four-press row and take one more
	# `SS_SEQ_TAPER` step. **THE TABLE STAYS AT FOUR ROWS, BY RULING (GE §3)**,
	# and what EZ read into this clamp was never a price in Focus: on
	# `check_cs`'s model the rune still paid about seven Focus a basic more than
	# the bare chain at the top stage. **THE COST IS THE MISS**, priced in
	# `_pay_sequence_focus` off `SS_SEQ_MISS_DRAIN`.
	#
	# **THE 15% PER-PRESS TAPER THE BRIEF NAMES IS ALREADY SHIPPED** —
	# `SS_SEQ_TAPER` is 0.85 and has been since CS — so the rune does not move
	# it and could not narrow anything by doing so. See `docs/reports/EZ.md`
	# §3c, where that premise is checked.
	var open_widen: float = float(SS_SEQ_OPEN[mini(presses, SS_SEQ_OPEN.size()) - 1])
	return {
		"perfect_half": float(SC_PROFILE_DEFAULT["perfect_half"]) * scale,
		"good_half": float(SC_PROFILE_DEFAULT["good_half"]) * scale * open_widen,
		"centre": float(SC_PROFILE_DEFAULT["centre"]),
		"sweep_time": SS_SEQ_SWEEP,
		"presses": presses,
		"press_taper": SS_SEQ_TAPER,
	}


func _process(delta: float) -> void:
	if sc_active:
		# BATCH CN §1 — the sweep is the profile's, not a literal. `sweep_time`
		# is seconds for ONE end-to-end pass, which is what CN's 0.72 literal
		# meant; the marker still turns round at both ends rather than wrapping.
		sc_pos += sc_dir * delta / float(sc_profile["sweep_time"])
		if sc_pos >= 1.0:
			sc_pos = 1.0
			sc_dir = -1.0
		elif sc_pos <= 0.0:
			sc_pos = 0.0
			sc_dir = 1.0
		sc_cursor.position.x = 8.0 + sc_pos * SC_TRACK_W - 1.5


# Left clicks are handled in _input because UI panels (the check bar itself,
# the log, portraits) would otherwise swallow them before _unhandled_input.
# Ability hotkeys live here too, so no control the fight lays can swallow them (the abilities popup could until LL).
func _input(event: InputEvent) -> void:
	# A modal is up (glossary panel or the one-time skill-check card): it
	# owns all input — its own buttons work through normal GUI — and
	# nothing here may fire, or a click could grade a check or pick a
	# target through the overlay.
	# BATCH LL §4 — THE ONE KEY THAT FIRES UNDER A WINDOW: ESC, THE GAME's CANCEL KEY, CLOSES THE ☰ MENU's WINDOWS FIRST — the
	# restart question, the forfeit, Settings and the glossary, each by its own way back — so under a window Esc is that
	# window's Back and reaches nothing behind it.
	if event is InputEventKey and event.pressed and not event.echo and event.is_action_pressed("ui_cancel") \
			and _close_menu_window():
		get_viewport().set_input_as_handled()
		return
	if _modal_open():
		return
	# Victory screens: Space/Enter presses the primary continue button.
	if battle_over and _end_action.is_valid() and event is InputEventKey \
			and event.pressed and not event.echo \
			and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		var act := _end_action
		_end_action = Callable()
		act.call()
		return
	if event is InputEventKey and event.pressed and not event.echo \
			and not autoplay and not battle_over:
		# Esc cancels whatever cancel is on screen: a picker, a skill check,
		# or targeting. BATCH LL §4 — Esc as on every other screen, and every label says so; X, the fight's key until LL,
		# still works, so the hand that learned it is not broken.
		if event.keycode == KEY_X or event.is_action_pressed("ui_cancel"):
			# BATCH LM §1 — the cards' list shuts by the same key as every picker.
			if _ability_list != null and is_instance_valid(_ability_list) and _ability_list.visible:
				_close_ability_list()
				get_viewport().set_input_as_handled()
				return
			if _called_picker != null:
				_close_called_picker()
				_card_detail_hide()
				get_viewport().set_input_as_handled()
				return
			if _resolve_picker != null:
				_close_resolve_picker()
				get_viewport().set_input_as_handled()
				return
			if _item_picker != null:
				_close_item_picker()
				get_viewport().set_input_as_handled()
				return
			if _summon_picker != null:
				_close_summon_picker()
				_clear_delay_preview()
				get_viewport().set_input_as_handled()
				return
			if sc_active and sc_cancel != null:
				_cancel_skill_check()
				get_viewport().set_input_as_handled()
				return
			if not sc_active and not _kb_pool.is_empty():
				_target_picked.emit(null)
				get_viewport().set_input_as_handled()
				return
	if event is InputEventKey and event.pressed and not event.echo \
			and not sc_active and not autoplay and not battle_over:
		# Alt toggles the shared item inventory.
		if event.keycode == KEY_ALT:
			get_viewport().set_input_as_handled()
			if _item_picker != null:
				_close_item_picker()
			else:
				_open_item_picker()
			return
		if event.keycode == KEY_TAB:
			_on_tab_pressed()
			return
		# BATCH KB — V asks the Ambusher for one more copy while the action bar is open.
		if event.keycode == KEY_V and action_panel.visible \
				and current_hero != null and current_hero.has_engine("ambusher"):
			overdraw_armed = (overdraw_armed + 1) % (Classes.OVERDRAW_MAX_ARROWS + 1)
			_show_actions(current_hero)
			get_viewport().set_input_as_handled()
			return
		# C toggles Mercy Empowerment while the action bar is open.
		if event.keycode == KEY_C and action_panel.visible \
				and current_hero != null \
				and current_hero.second_resource_name == "Mercy" \
				and (current_hero.second_resource >= 1 \
					or current_hero.avatar_of_mercy > 0):
			empower_armed = not empower_armed
			_show_actions(current_hero)
			get_viewport().set_input_as_handled()
			return
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			if _item_picker != null:
				_confirm_item(_item_idx)
				get_viewport().set_input_as_handled()
				return
			if _summon_picker != null:
				_confirm_summon(_summon_idx)
				get_viewport().set_input_as_handled()
				return
			# BATCH LL §2 — Space picks in every picker.
			if _resolve_picker != null:
				_confirm_resolve_idx()
				get_viewport().set_input_as_handled()
				return
			if _called_picker != null:
				_confirm_called_idx()
				get_viewport().set_input_as_handled()
				return
			if _kb_confirm_target():
				get_viewport().set_input_as_handled()
				return
		_try_ability_hotkey(event.keycode, event.shift_pressed)
	if not sc_active:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT \
			and event.pressed:
		# Clicking the Cancel button must cancel, not grade the check.
		if sc_cancel != null and sc_cancel.get_global_rect().has_point(event.position):
			return
		_grade_skill_check()


func _unhandled_input(event: InputEvent) -> void:
	if _modal_open():
		return
	if sc_active and event.is_action_pressed("ui_accept"):
		_grade_skill_check()


# BATCH CM §1 — A GATED FAILURE COSTS THE TURN AND NOTHING ELSE.
#
# THIS IS THE EXISTING CANCEL PATH WITH THE TURN SPENT INSTEAD OF RETURNED, and
# that is the whole implementation. Cancel already returns to the action bar
# "with nothing spent" AFTER a target was chosen, so consumption has always
# happened downstream of the grade; a gate is that same unspent state with the
# initiative cost paid. Nothing is taken, so nothing needs giving back — which
# is why no refund path exists anywhere in this batch and why the three
# abilities that consume somebody ELSE'S meter can be gated at all.
#
# THE DELAY IS THE PUNISHMENT AND IT IS PAID HERE, because `_resolve`'s own
# scheduling line is inside the function we just refused to enter. Read off the
# ability exactly as that line reads it, so a lost 6.0-delay cast costs the same
# tempo a landed one does — on a timeline where everything else keeps moving.
# The PERFECT-grade delay discounts (Mana Shield, Lunge, Arcane Cannon, Magi's
# Wrath) are deliberately not consulted: this path is only ever reached on a
# Sloppy.
#
# THE TURN GOES ON ENDING NORMALLY. The caller runs its end-of-turn nodes below
# this call — Practised Hands, Entropy's Toll, Preparation's tick — because the
# turn DID end, and skipping them would strand a pending extra turn and make the
# gate cost more than the turn it is supposed to cost.
func _gated_failure(u: BattleUnit, ab: Ability) -> void:
	_stat("gated_lost")
	_stat("gated_lost_" + ab.display_name)
	_sfx("click", -10.0, 0.6)
	u.float_text("LOST", Color(0.85, 0.35, 0.35))
	_message("%s's %s slips away!" % [u.unit_name, ab.display_name])
	_log("%s: %s is LOST — a Sloppy check loses this cast. Nothing was spent: no %s, no cooldown, only the turn." % [
		u.unit_name, ab.display_name, u.resource_name], "#e05050")
	# BATCH FT — MOMENTUM'S PAYOUT, READ SITE 2 OF 3. This line exists so a lost
	# 6.0-delay cast costs the same tempo a landed one does; leaving the term
	# off here would have made a Sloppy check the one place his own engine
	# stopped applying, which is the asymmetry that sentence forbids.
	u.next_time += u.momentum_delay_mult() * ab.delay * 100.0 / u.effective_speed()
	await _wait(0.6)


# A beast still standing at the quit returns as it was; one that fell stays
# down (ruled by the designer). "As it was" is its body at the health it stood
# at: its Loyalty is the hunter's, and Loyalty is a meter, so it opens as any
# fight's does. A fallen beast is simply not brought back — within one fight a
# Beastmaster may already call a fallen kind again, for a turn and its cost, and
# after the quit he pays that again; what the quit no longer does is refund it.
func _return_standing_beasts() -> void:
	if not Run.active:
		return
	for i in mini(heroes.size(), Run.party.size()):
		var rec: Variant = Run.party[i].get(COMPANIONS_STANDING, [])
		if not (rec is Array):
			continue
		for b in rec:
			if not (b is Dictionary):
				continue
			var kind := String((b as Dictionary).get("kind", ""))
			if not COMPANION_STATS.has(kind) or int((b as Dictionary).get("hp", 0)) <= 0:
				continue
			_do_summon(heroes[i], kind, null, true)
			var comp: BattleUnit = heroes[i].beasts.back()
			comp.hp = clampi(int((b as Dictionary).get("hp", comp.max_hp)), 1, comp.max_hp)
			comp.refresh_bars()


# The heroes the save carries at zero fall once the field is built. Nothing of
# a death fires — no refusal, no Last Word, no recap line — because the death
# happened in the fight the party walked away from; this only puts it back.
func _lay_down_the_fallen() -> void:
	for u in _fallen_at_spawn:
		u.hp = 0
		u._die()
		u.refresh_bars()
	_fallen_at_spawn.clear()


# ══ BATCH HP §1 — THE CONDITION AS A FIGHT RUNS ═══════════════════════════════
#
# **A PAYLOAD WHOSE CONDITION ASKS WHO STANDS IS PAID HERE, NOT AT THE SPAWN.** The
# spawn registers it (`_live_pending`) and stamps nothing; once the field is laid it
# becomes a stamp on the heroes it pays — the four for the crest, its wearer for a
# hero rune — and it is read again at every door a hero's standing changes through:
# a death (`_on_unit_died`, which the lay-down of a resumed fight's fallen passes
# too) and a revive (`_on_unit_revived`). Those are the only two: `dead` is written
# in `_die()` and `revive()` and nowhere else.
#
# **THE REVERSAL IS A RECOMPUTATION, NEVER A SUBTRACTION.** Each touched field keeps
# its value from before any live payload wrote it (`_live_base`), and is set to that
# base plus every live payload on it that holds now, in the order they were
# registered. Taking a figure back by subtraction is not exact in floating point —
# 0.1 + 0.25 − 0.25 is not 0.1 — so a hero at the end of a cycle would carry a
# number that is not the one he started with. Recomputed, the same set of payloads
# always yields the same bits. **A field another writer moves between two reads
# keeps that move**: the door notices its own last write is gone and folds the
# difference into the base (no field this door may write has such a writer today;
# `Talents.LIVE_FIELDS` is derived so).

# "" — not a live payload; "refused" — `Talents.live_refusal` refuses it; "spawn" —
# live, but the half the spawn weighs does not hold, so it pays nothing this fight;
# "live" — the battle is to pay it.
func _live_kind(payload: Dictionary, pay_ctx: Dictionary) -> String:
	if Talents.live_refusal(payload) != "":
		return "refused"
	if not Talents.is_live(payload):
		return ""
	if not Talents.condition_met(Talents.spawn_half(payload.get("condition", {})), pay_ctx):
		return "spawn"
	return "live"


# ART PREVIEW — A CARD THAT CARRIES A `vfx` IS DRAWN ON THE FIELD AS IT IS CAST: the flash, the flight and the impact
# (`battle_display.gd`'s `_vfx_play`). Display only, and only where somebody watches: a sim draws nothing, and neither does a run with no
# screen. It starts the effect and returns; the cast resolves on its own clock.
func _play_cast_vfx(u: BattleUnit, ab: Ability, target: BattleUnit) -> void:
	var vfx := String(ab.get_meta("vfx", ""))
	if sim or vfx == "" or u == null or target == null or not VFX_EFFECTS.has(vfx):
		return
	if DisplayServer.get_name() == "headless":
		return
	_vfx_play(vfx, u.position, target.position)


# ══ feat/fight-modifiers — THE MODIFIERS EVENTS LAID, READ BY THE FIGHT ═══════════════════════════════════════════════
# `_fm_drop_escorts` thins the warband before it is fielded; `_apply_fight_mods` stamps everything the opening needs (after
# the bargain's stamp, before the clocks are seeded); `_fm_turn_order` places units once the clocks are; `_fm_open_intents`
# and `_fm_free_strikes` run once every intent is declared (`_run_battle`); `_fm_lose_first_turn` and `_fm_note_turn` ride the
# turn loop. `_run_battle` cannot be driven headlessly, so each is its own function a gate can call. The doors asked from
# lower in the chain (`_fm_load`, `_fm_aimable`, `_fm_hidden_now`, `_fm_spend_locked`, `_fm_close`) stand in battle.gd.
func _fm_of(kind: String) -> Array:
	return _fight_mods.filter(func(m): return String(m.get("mod", "")) == kind)


# A body is a CHIEF when its kind carries the elite or boss role; every other body is an escort.
func _fm_is_chief_kind(kind: String) -> bool:
	var cfg: Dictionary = Enemies._load().get(String(Enemies.RETIRED.get(kind, kind)), {})
	var roles: Array = cfg.get("roles", [])
	return roles.has("elite") or roles.has("boss")


# remove_escort: with a chief in the warband, its last-listed escorts stay away (one each, or `count`). A warband with no
# chief has no escort, and keeps every body.
func _fm_drop_escorts(composition: Array) -> Array:
	_fm_load()
	var out: Array = composition.duplicate()
	for m in _fm_of("remove_escort"):
		if not out.any(func(k): return _fm_is_chief_kind(String(k))):
			_log("No escort stands beside a chief here, so none stays away", FM_COLOR)
			continue
		# feat/event-ridge-watch — a target naming a kind keeps that kind away (the player's pick); none, the last-listed.
		var want_kind := String(m.get("target", "")).trim_prefix("enemy:kind:") \
			if String(m.get("target", "")).begins_with("enemy:kind:") else ""
		for _i in maxi(int(m.get("count", 1)), 1):
			var at := -1
			for i in range(out.size() - 1, -1, -1):
				if not _fm_is_chief_kind(String(out[i])) and (want_kind == "" or String(out[i]) == want_kind):
					at = i
					break
			if at < 0:
				break
			out.remove_at(at)
	return out


# hero_damage, at the spawn: what the hero in party slot `i` gains. A class target names its slot; "random" and
# "lowest_hp" pick one slot per modifier (lowest by the party's carried health), the same slot for every hero asked.
func _fm_spawn_damage(i: int, hero_keys: Array) -> float:
	_fm_load()
	var total := 0.0
	for m in _fm_of("hero_damage"):
		# THE STRANGER'S THREAD — a bonus against elites pays per blow (`_fm_against_mult`), never at the spawn.
		if String(m.get("against", "")) != "":
			continue
		var target := String(m.get("target", ""))
		var hit := true
		if target.begins_with("class:"):
			hit = String(hero_keys[i]) == target.trim_prefix("class:")
		elif target == "random" or target == "lowest_hp":
			var uid := int(m.get("uid", 0))
			if not _fm_dmg_pick.has(uid):
				var pick := randi() % maxi(hero_keys.size(), 1)
				if target == "lowest_hp" and Run.active:
					var low := 2.0
					for j in Run.party.size():
						var pm: Dictionary = Run.party[j]
						var frac := float(pm.get("hp", 0)) / maxf(float(pm.get("max_hp", 1)), 1.0)
						if frac < low:
							low = frac
							pick = j
				_fm_dmg_pick[uid] = pick
			hit = int(_fm_dmg_pick[uid]) == i
		if hit:
			total += float(m.get("amount", 0.0))
	return total


# The heroes a modifier's target names, standing and fielded (companions are no target). "random" names one.
func _fm_heroes(target: String) -> Array:
	var pool: Array = heroes.filter(func(h): return not h.dead)  # `heroes` holds no companion (check_dj §5)
	if pool.is_empty():
		return []
	if target.begins_with("class:"):
		return pool.filter(func(h): return h.hero_key == target.trim_prefix("class:"))
	if target == "random":
		return [pool.pick_random()]
	if target == "lowest_hp":
		var low: BattleUnit = pool[0]
		for h in pool:
			if float(h.hp) / maxf(float(h.max_hp), 1.0) < float(low.hp) / maxf(float(low.max_hp), 1.0):
				low = h
		return [low]
	return pool


# The bodies an enemy target names. The chief is the first body of the elite or boss role, else the first body.
func _fm_enemies(target: String) -> Array:
	var pool: Array = enemies.filter(func(e): return not e.dead)
	if pool.is_empty():
		return []
	if target.begins_with("enemy:kind:"):
		return pool.filter(func(e): return e.enemy_kind == target.trim_prefix("enemy:kind:"))
	match target:
		"enemy:all":
			return pool
		"enemy:random":
			return [pool.pick_random()]
		"enemy:first":
			return [pool[0]]
	for e in pool:
		if _fm_is_chief_kind(e.enemy_kind):
			return [e]
	return [pool[0]]


func _fm_units(target: String) -> Array:
	return _fm_enemies(target) if target.begins_with("enemy:") else _fm_heroes(target)


func _fm_say(m: Dictionary) -> void:
	_log("[b]%s[/b] — %s" % [FightMods.title(m).to_upper(), FightMods.describe(m)], FM_COLOR)


func _apply_fight_mods() -> void:
	_fm_load()
	for m in _fight_mods:
		var kind := String(m.get("mod", ""))
		var target := String(m.get("target", ""))
		match kind:
			"malice_start":
				malice = clampi(int(round(MALICE_CAP * float(m.get("amount", 0.0)))), 0, MALICE_CAP)
				if not sim:
					_refresh_malice_strip()
			"resolve_start":
				resolve = clampi(int(m.get("amount", 0)), 0, RESOLVE_CAP)
				if m.has("fraction"):
					resolve = clampi(int(round(RESOLVE_CAP * float(m["fraction"]))), 0, RESOLVE_CAP)
				if not sim:
					_refresh_resolve_strip()
			"turn_order":
				for u in _fm_units(target):
					_fm_order.append([u, String(m.get("place", "front"))])
			"cancel_intent":
				for e in _fm_enemies(target):
					_fm_cancel[e] = true
			"hidden_hero":
				for h in _fm_heroes(target).slice(0, 1):
					_fm_hidden[h] = true
					h.set_display_chip(FM_CHIP_HIDDEN, "Hidden", "Hd", Color(0.55, 0.6, 0.75),
						"Hidden: no enemy can aim at this hero\nuntil the first round ends.")
			"spend_lock":
				for e in _fm_enemies(target):
					_fm_spend_lock[e] = maxi(int(_fm_spend_lock.get(e, 0)), maxi(int(m.get("turns", 1)), 1))
			"hero_damage":
				# laid at the spawn, in the hero's `dmg_bonus` beside the relics' (`_fm_spawn_damage`) — unless it is against
				# elites (the Stranger's Thread), which is laid here on its heroes and paid blow by blow (`_fm_against_mult`)
				if String(m.get("against", "")) == "elite":
					for h in _fm_heroes(target):
						_fm_elite_dmg[h] = float(_fm_elite_dmg.get(h, 0.0)) + float(m.get("amount", 0.0))
			"hero_max_hp":
				for h in _fm_heroes(target):
					var gain := maxi(int(round(h.max_hp * float(m.get("amount", 0.0)))), 0)
					h.max_hp += gain
					h.hp += gain
					h.mod_hp_gained += gain
					h.refresh_bars()
			"free_strike":
				for h in _fm_heroes(target).slice(0, 1):
					_fm_strikers.append(h)
			"death_ward":
				_fm_wards += maxi(int(m.get("count", 1)), 1)
			"remove_escort", "heal_after_win", "fight_gold", "no_reward":
				pass  # read at the warband's fielding, at the victory, and in the gold the fight pays (`Run.award_gold`)
		_fm_say(m)
	# A ward spent before a quit stays spent: the encounter carries the count, saved as each ward lands (`_fm_ward`).
	if _fm_wards > 0 and Run.active:
		var spent := int(Run.encounter.get(FM_WARDS_SPENT, 0))
		if spent > 0:
			_fm_wards = maxi(_fm_wards - spent, 0)
			_log("The ward was spent before the fight was left (%d of the fight's)" % spent, FM_COLOR)
	if _fm_wards > 0:
		for h in heroes:
			if not h.is_companion:
				h.fight_ward_cb = _fm_ward
	# The first round: every unit standing at the opening, each crossed off as its turn comes (`_fm_note_turn`).
	if not _fm_hidden.is_empty():
		for u in _hero_side() + enemies:
			if not u.dead:
				_fm_round_left[u] = true


# ══ feat/event-ridge-watch — THE OPENING THE WATCH SAW (scripts/ridge_watch.gd) ═══════════════════════════════════════
# A fight on a node Ridge Watch scouted opens as the party saw it. Each body's token: a hero by party slot, an enemy by its
# kind and its count among that kind in the warband as fielded (an escort kept away is passed over).
func _rw_tokens() -> Dictionary:
	var out := {}
	for i in heroes.size():
		if not heroes[i].is_companion:
			out["h:%d" % i] = heroes[i]
	var toks: Array = RidgeWatch.tokens(enemies.map(func(e): return e.enemy_kind))
	for j in enemies.size():
		out[toks[j]] = enemies[j]
	return out


# The opening clocks the battle rolled, dealt back out in the pinned order: the order is the watch's, the spacing the roll's.
func _rw_pin_order() -> void:
	var pin := RidgeWatch.pin_for_fight(Run)
	if pin.is_empty():
		return
	var by_tok := _rw_tokens()
	var units: Array = []
	for tok in pin.get("order", []):
		var u: Variant = by_tok.get(String(tok))
		if u != null and not (u as BattleUnit).dead and (u as BattleUnit).next_time < INF:
			units.append(u)
	var clocks: Array = units.map(func(u): return float(u.next_time))
	clocks.sort()
	for i in units.size():
		units[i].next_time = float(clocks[i])


# The first move the watch saw each body ready, declared in place of the one chosen when the body can make it (a blow it
# can pay for and is ready to throw); the target stays the one the warband's rule chose.
func _rw_pin_intents() -> void:
	var pin := RidgeWatch.pin_for_fight(Run)
	if pin.is_empty():
		return
	var intents: Dictionary = pin.get("intents", {})
	var by_tok := _rw_tokens()
	for tok in intents:
		var u: Variant = by_tok.get(String(tok))
		if u == null or (u as BattleUnit).dead or (u as BattleUnit).intent.is_empty():
			continue
		var e: BattleUnit = u
		var ab := _find_ability(e, String(intents[tok]))
		if ab == null or ab.damage <= 0 or _eff_cost(e, ab) > e.resource or not _enemy_ready(e, ab) or e.silenced(ab):
			continue
		var held: Variant = e.intent.get("ability")
		if held is Ability and (held as Ability) == ab:
			continue
		var tgt: Variant = e.intent.get("target")
		if tgt == null or not is_instance_valid(tgt) or (tgt as BattleUnit).is_hero == false:
			var pool := _fm_aimable(_hero_side())
			if pool.is_empty():
				continue
			tgt = _lowest_hp(pool)
		e.intent["ability"] = ab
		e.intent["target"] = tgt
		e.intent["support"] = false
		e.intent["malice"] = 0
		e.intent["category"] = _intent_category(e, ab)
		_refresh_intent_plate(e)


# turn_order, once the opening clocks are seeded: FRONT is ahead of every opening roll and behind only the Tracker's
# -0.01 (a class passive outranks a modifier, IO §0.5); BACK is behind the slowest opening on the field.
func _fm_turn_order() -> void:
	for pair in _fm_order:
		var u: BattleUnit = pair[0]
		if u == null or u.dead:
			continue
		if String(pair[1]) == "back":
			var last := 0.0
			for o in heroes + enemies:
				if o != u and not o.dead and o.next_time < INF:
					last = maxf(last, o.next_time)
			u.next_time = last + 0.01
		else:
			u.next_time = -0.005


# cancel_intent, once every intent is declared: the move is thrown away now and the body loses its first turn
# (`_fm_lose_first_turn`); the chip says so until then.
func _fm_open_intents() -> void:
	for e in _fm_cancel.keys():
		if e == null or not is_instance_valid(e) or e.dead:
			continue
		_discard_intent(e, "cancelled")
		e.set_display_chip(FM_CHIP_CANCEL, "Cancelled", "Cx", Color(0.85, 0.75, 0.4),
			"Its first move is cancelled:\nit loses its first turn.")
		e.float_text("CANCELLED", Color(0.85, 0.75, 0.4))


# The body's first turn, lost to a cancelled move: true when it was (the loop moves on), as a stun's is.
func _fm_lose_first_turn(u: BattleUnit) -> bool:
	if u.is_hero or not _fm_cancel.has(u):
		return false
	_fm_cancel.erase(u)
	u.remove_display_chip(FM_CHIP_CANCEL)
	_log("%s's first move was cancelled — it loses the turn" % u.unit_name, FM_COLOR)
	_discard_intent(u, "cancelled")
	_declare_intent(u, 2)
	u.tick_statuses()
	u.tick_cooldowns()
	u.next_time += BASIC_DELAY * 100.0 / u.effective_speed()
	return true


# A turn begins: the body's own count moves, and a hidden hero steps out once the first round is over — at the start of
# the first turn after every unit present at the opening has had one (a lost turn is a turn had). A unit that fell or is
# off the timeline (held) before its turn is crossed off, so the round cannot wait on it forever.
func _fm_note_turn(u: BattleUnit) -> void:
	_fm_body_turns[u] = int(_fm_body_turns.get(u, 0)) + 1
	if _fm_hidden.is_empty():
		return
	for w in _fm_round_left.keys():
		if not is_instance_valid(w) or w.dead or is_inf(w.next_time):
			_fm_round_left.erase(w)
	if _fm_round_left.is_empty():
		for h in _fm_hidden.keys():
			if is_instance_valid(h):
				h.remove_display_chip(FM_CHIP_HIDDEN)
				if not h.dead:
					_log("%s steps out of hiding" % h.unit_name, FM_COLOR)
		_fm_hidden.clear()
		return
	_fm_round_left.erase(u)


# death_ward: the unit's last net (`fight_ward_cb`, below every death refusal of its own). True when it caught the blow.
func _fm_ward(u: BattleUnit) -> bool:
	if _fm_wards <= 0 or u == null or not u.is_hero or u.is_companion:
		return false
	_fm_wards -= 1
	# Saved as it lands (GH's rule for a loss): a quit and a resume do not give the ward back.
	if Run.active and not Run.encounter.is_empty():
		Run.encounter[FM_WARDS_SPENT] = int(Run.encounter.get(FM_WARDS_SPENT, 0)) + 1
		_bank_party_losses()
	u.float_text("WARDED", Color(0.95, 0.85, 0.5), true)
	_log("A ward catches the killing blow — %s stands at 1 health" % u.unit_name, FM_COLOR)
	if _fm_wards <= 0:
		for h in heroes:
			h.fight_ward_cb = Callable()
	return true


# free_strike: each striker's basic, at a random pickable enemy, before the first turn — a free blow that moves no clock.
func _fm_free_strikes() -> void:
	for h in _fm_strikers:
		if battle_over or h == null or h.dead or h.abilities.is_empty():
			continue
		var basic: Ability = h.abilities[0]
		if basic.damage <= 0:
			continue
		var pool: Array = enemies.filter(func(e): return _pickable(e))
		if pool.is_empty():
			break
		var t: BattleUnit = pool.pick_random()
		h.float_text("FIRST STRIKE", Color(0.95, 0.85, 0.5))
		_log("%s strikes first — a free blow as the fight opens" % h.unit_name, FM_COLOR)
		await _resolve(h, _free_copy(basic), t, "good", true)
		_check_end()
	_fm_strikers.clear()
