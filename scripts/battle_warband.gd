# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# THE ENEMY's MIND: each enemy's declared intent and how it is chosen, the warband's Malice and its spends, the
# enemy combos and passives, and the boss questions (Rootbound, Overheated, the Edict, Entomb).
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle.gd"

# The Mana an ability actually costs this unit right now: Lone Hunter
# hunts cheap without a beast; No Beast Left arms one free summon.
func _eff_cost(u: BattleUnit, ab: Ability, target: BattleUnit = null) -> int:
	if ab.special == "summon" and u.free_summons > 0:
		return 0
	# Snap Shot: the first abilities of the fight cost nothing. `snap_shot` is
	# HOW MANY (Batch AZ, 2) and `snap_used` counts them off.
	if u.snap_shot > u.snap_used and ab.cost > 0:
		return 0
	# BATCH BO §5 — TWIN HUNT's payoff: the BEAST landed the kill, so his next
	# ability costs nothing. A COUNT, not a flag (the `free_summons` shape), so
	# two kills in a row owe two free casts instead of silently owing one.
	#
	# IT SITS BELOW SNAP SHOT AND THAT ORDER IS MIRRORED EXACTLY IN `_resolve`
	# (`was_free_ability` requires `not was_snap`). No unit can hold both today
	# — one is the Sharpshooter's, the other the Beastmaster's — but two waivers
	# that disagree about which one paid would spend a charge the price never
	# came off, and nothing would crash to say so.
	if u.free_ability > 0 and ab.cost > 0:
		return 0
	# Execute, upgraded by its own capstone landing on an earned Execute:
	# free against a Broken target. With no target in hand — the button's
	# own affordability question — a living Broken enemy is enough to light
	# it, and _player_turn narrows the pick to exactly those (Batch AK).
	if ab.display_name == "Execute" and u.execute_upgraded > 0:
		if target != null:
			if target.broken:
				return 0
		elif enemies.any(func(e): return _pickable(e) and e.broken):
			return 0
	var c := ab.cost
	if u.lone_hunter > 0 and _beasts(u).is_empty():
		c = int(round(c * (1.0 - 0.01 * u.lone_hunter)))
	# Warded (Batch AN): abilities cost more, basic attacks stay free. The
	# multiplier lands on the FINAL cost, after every discount, so a Lone
	# Hunter's 60% and the ward compose instead of racing. Nothing is added
	# to a zero: Strike and its kin are cost 0 already, which is the whole of
	# "basic attacks are free" — the clause describes the kit rather than
	# changing it, and this is the line that keeps it true.
	# BATCH HF — PROFLIGATE: his spells cost twice the Mana. On the price after
	# every discount and before the ward's multiplier, which composes with it
	# either way; a waived cast returned 0 above and stays free.
	if c > 0 and u.rune_profligate > 0.0 and u.resource_name == "Mana":
		c *= PROFLIGATE_COST_MULT
	if c > 0 and not is_equal_approx(u.mod_cost_mult, 1.0):
		c = maxi(int(round(c * u.mod_cost_mult)), 1)
	return c


# THE LIVE DAMAGE LINE — the ability's % of this unit's current Attack, the 0.9/1.1 band
# the strike rolls inside, with the unit's live damage buffs. **BATCH HZ §1a LIFTED IT OUT
# OF `_ability_tooltip` UNCHANGED** so the enemy's telegraph (`_intent_hover_text`) quotes
# the same line off the same arithmetic: one copy, two readers. It is the attack's own
# roll — before armor, resistance, Block, crit and every door the blow passes — and the
# telegraph prints it as the band it is, never as what the blow will deal.
func _damage_line(u: BattleUnit, ab: Ability) -> String:
	var buff_mult := 1.0
	# BATCH LG — THE HOVER PAYS WHAT THE BLOW PAYS, and since LI every card's blow reads these three: they are the
	# shared door's (`_blow_lead`, `_blow_spends`), which the strike loop and a `special`'s blow (`_special_raw`) both
	# call, so the guard LG kept for the special path went with LI. A companion's own strike reads Surge and Empower
	# too, under the Shared Hide rune (`_shared_hide_mult`); a companion has no hover card. An enemy's wind-up and
	# Corpse Explosion resolve as copies through the loop; no enemy holds Resonance, Surge or Empower today.
	if u.second_resource_name == "Resonance":
		buff_mult *= _resonance_dmg_mult(u)
	if u.has_status("surge"):
		buff_mult *= 1.2
	if u.has_status("empower"):
		buff_mult *= 1.25
	# Live numbers: the ability's % of this unit's current Attack — and BOIL OVER's is the
	# bar it would pour out now, flat (JN §0.2), off the same door its strike reads.
	var base_hit := Classes.rage_dump_damage(u.resource) if Classes.is_rage_dump(ab) else float(ab.damage) * 0.01 * u.attack
	var line := "Damage: %d–%d (%s)    BD: %d" % [
		int(base_hit * 0.9 * buff_mult), int(round(base_hit * 1.1 * buff_mult)),
		ab.dmg_type.capitalize(), ab.pressure]
	if ab.random_hits > 0 or ab.multi_hits > 0:
		line += "   × %d hits" % maxi(ab.random_hits, ab.multi_hits)
	return line


# BATCH HZ §1a — THE ENEMY'S DECLARED ACTION ON HOVER: THE EFFECT, NEVER THE TARGET.
#
# **THE ATTACK IS DECLARED BEFORE IT RESOLVES, SO THIS DETAILS THE TELEGRAPH.** Every
# enemy declares its next action at the battle's start and at the end of each of its
# turns (`_declare_intent`), and the plate's intent line and the turn bar's glyph show it
# through every hero turn — so there is a NEXT attack to detail, and the hover hangs on
# it rather than on a move list. Its name, its damage band, what it applies, its Break
# damage and how many it hits, each read off the declared ability's own data; a line with
# nothing to say is not printed, so an attack that applies nothing shows no effect line.
#
# **IT NEVER SAYS WHO IT IS AIMED AT, AND THAT IS THE DESIGNER'S RULING (HZ §1a), NOT AN
# OMISSION — DO NOT "FIX" IT.** Knowing WHAT an attack does is what a player needs to
# decide whether to pre-empt it at all; knowing WHICH hero it will hit turns every
# defensive decision into arithmetic and retires the guessing the turn order is built on.
# The declaration stores its target (`intent.target`) for the re-validation branches and
# for nothing on screen.
#
# It sits OUTSIDE the intent block `test_batch_bl` reads (`_intent_category` to
# `_enemy_turn`), and the band is `_damage_line`'s — the hero tooltip's own line, so the
# telegraph does no damage arithmetic of its own.
func _intent_hover_text(u: BattleUnit) -> String:
	if u == null or not is_instance_valid(u) or u.intent.is_empty() \
			or not (u.intent.get("ability") is Ability):
		return ""
	var ab: Ability = u.intent["ability"]
	var lines := PackedStringArray([ab.display_name])
	# BATCH JL §1 — A SPEND BOUGHT FIRST, FREE, said before the action it rides with.
	var sp_v: Variant = (u.intent.get("spend", {}) as Dictionary).get("ability")
	if sp_v is Ability:
		lines = PackedStringArray(["First, free: %s" % (sp_v as Ability).display_name])
		if (sp_v as Ability).description != "":
			lines.append((sp_v as Ability).description)
		lines.append("Then: %s" % ab.display_name)
	if String(u.intent.get("category", "")) == "windup":
		var wt := maxi(int(u.intent.get("turns", 1)), 1)
		lines.append("Winds up: it lands in %d turn%s" % [wt, "" if wt == 1 else "s"])
	if ab.damage > 0:
		lines.append(_damage_line(u, ab))
	elif ab.pressure > 0:
		lines.append("BD: %d" % ab.pressure)
	if ab.heal > 0:
		lines.append("Heals: %d" % ab.heal)
	# BATCH JQ §3 — THE DECLARED MOVE's COOLDOWN, SAID BEFORE IT LANDS: what Read the Tell reads, shown where the player
	# reads the declaration. A basic cools nothing and says nothing.
	var cd_n := _declared_cooldown(u)
	if cd_n > 0:
		lines.append("Cooldown: %d turn%s" % [cd_n, "" if cd_n == 1 else "s"])
	var sid := String(ab.applies_status.get("id", ""))
	# BATCH KO — A FLEETING FIGHT's CUT, COUNTED FOR EVERY STATUS THE HOVER NAMES (KN counted it for a Brand and a Silence
	# alone): the turns the bargain takes off every status laid (`BattleUnit.add_status`, never under one; a battle-long one
	# untouched), read off the fight's bargain as KN read it — never off the target, which the hover never names (HZ §1a).
	var ko_cut: int = Run.FLEETING_TURNS if _active_modifier() == "fleeting" else 0
	var ko_moved := false
	var ko_bound := -1
	if sid != "":
		var st_line := "Applies %s" % (String(STATUS_INFO[sid][0]) if STATUS_INFO.has(sid)
			else sid.capitalize())
		var st_turns := int(ab.applies_status.get("turns", 0))
		var ko_laid := maxi(st_turns - ko_cut, 1) if st_turns > 0 else st_turns
		ko_moved = ko_laid != st_turns
		# BATCH KJ, KK — a Silence and a Brand bind their bearer's own turns, one fewer than they are laid for (a clock ticks
		# before its bearer acts), and the line says the turns bound, as the card does — never the laid count beside it.
		# BATCH KN — counted as a hero's clock lays it: Fleeting's cut (`BattleUnit.add_status`, never under one), read off the
		# fight's bargain (`_active_modifier`), which stamps every body alike — never off the target, which the hover never names
		# (HZ §1a) — so a Brand a Fleeting fight lays for one says it binds no turn.
		if BEARER_TURN_STATUSES.has(sid) and st_turns > 1:
			var bound := ko_laid - 1
			if ko_moved:
				ko_bound = bound
			if bound <= 0:
				st_line += ", which fades before that hero's next turn"
			else:
				st_line += " on that hero's next turn" if bound == 1 else " on that hero's next %d turns" % bound
		elif ko_laid > 0:
			st_line += " for %d turn%s" % [ko_laid, "" if ko_laid == 1 else "s"]
		if ab.status_chance < 1.0:
			st_line += " (%d%% chance)" % int(round(ab.status_chance * 100.0))
		lines.append(st_line)
	if ab.description != "":
		lines.append(ab.description)
	# BATCH KO — AND THE BARGAIN's OWN WORDS FOLLOW THE CARD's, where the line above moved or a card's words (the move's, or
	# a spend's riding it) state turns the bargain cuts: the card says what it lays, the bargain says what this fight takes off —
	# wrapped at 44 as the Malice row's lines are, since a tooltip does not wrap (FOUND AT JH's chip line). A Brand's and a
	# Silence's words count the turns they bind, one fewer than the clock the bargain cuts, so beside one the words say what it
	# binds here, as its line does.
	if ko_cut > 0 and (ko_moved or _ko_names_turns(ab.description)
			or (sp_v is Ability and _ko_names_turns((sp_v as Ability).description))):
		var ko_cfg: Dictionary = Run.MODIFIERS["fleeting"]
		var ko_note := "%s: %s" % [String(ko_cfg["name"]), String(ko_cfg["desc"])]
		if ko_bound == 0:
			ko_note = ko_note.trim_suffix(".") + ", so here it binds no turn."
		elif ko_bound > 0:
			ko_note = ko_note.trim_suffix(".") + (", so here it binds that hero's next turn." if ko_bound == 1
				else ", so here it binds that hero's next %d turns." % ko_bound)
		lines.append_array(_wrap_words(ko_note))
	# HOW MANY, never which: the reach of an attack on the heroes. A support aimed at its own
	# side says its reach in its own description, which is printed above.
	if ab.target != Ability.Target.ALLY and (ab.damage > 0 or ab.pressure > 0 or sid != ""):
		# BATCH JO §2 — A HEX RIDES A BLOW, so a hex on an area blow reaches what the blow reaches, the companions too, and says so
		# on the blow's own line; the line JM §0 gave a hex that reached the heroes alone went with the hex special.
		if ab.aoe:
			lines.append("Hits every ally")
		elif ab.random_hits > 0:
			lines.append("Hits %d times, each at random" % ab.random_hits)
		elif ab.multi_hits > 0:
			lines.append("Hits one ally %d times" % ab.multi_hits)
		elif ab.choose_two:
			# BATCH JW §3 — the Fen Lurker's Swipe, the first warband blow to strike two.
			lines.append("Hits two allies")
		else:
			lines.append("Hits one ally")
		# BATCH KM — RANGED OR MELEE, SAID ON THE ATTACK (the designer's, 28 November): the body's own `is_ranged`, the flag a
		# hero's parry and Tripwire read — a melee blow at one hero can be parried, a ranged one only with Deflection.
		lines.append("Ranged attack" if u.is_ranged else "Melee attack")
	return "\n".join(lines)


# BATCH KO — DO A CARD's WORDS STATE TURNS A FLEETING FIGHT CUTS: a count of two or more before *turn* or *turns* (one is
# the bargain's floor, so it cuts nothing). *Next turn* and *each turn* carry no count, and the cooldown is a line of its own,
# never the card's words; a count spelled out (*two turns*) is not read, and no move's words carry one.
func _ko_names_turns(t: String) -> bool:
	var re := RegEx.new()
	re.compile("(\\d+)\\s+turns?\\b")
	for m in re.search_all(t):
		if int(m.get_string(1)) >= 2:
			return true
	return false


# BATCH JQ §3 — THE COOLDOWN OF THE MOVE A BODY HAS DECLARED: what its plate's hover states and what Read the Tell reads,
# one door for both. 0 for a declared basic, and for a body that has declared nothing.
func _declared_cooldown(u: BattleUnit) -> int:
	if u == null or not is_instance_valid(u) or u.dead:
		return 0
	var ab_v: Variant = u.intent.get("ability")
	if not (ab_v is Ability):
		return 0
	return maxi((ab_v as Ability).cooldown, 0)


# What kind of thing the declared ability is. Pure classification off the
# ability's own data — no table of names, so an enemy added to enemies.json
# classifies itself.
func _intent_category(u: BattleUnit, ab: Ability) -> String:
	if ab.special == "windup" or u.has_status("charging"):
		return "windup"
	if ab.heal > 0 or ab.special in ["healing_wave", "wild_growth", "totem_pulse"]:
		return "mend"
	if ab.target == Ability.Target.ALLY or ab.special == "cleanse_allies":
		return "bolster"
	if ab.aoe or ab.random_hits > 0:
		return "sweep"
	if ab.pressure > ab.damage:
		return "crush"
	if not ab.applies_status.is_empty():
		# Only when the status is the point. An ability that both afflicts and
		# hits harder than anything else this unit owns is read as the hit —
		# calling the boss's biggest blow "Afflict" would teach the player to
		# under-prepare for it. BATCH KJ — read against the body's OTHER moves: a hex move
		# that hits as hard as its basic adds only the status, so the status is its point.
		var hardest := 0
		for a in u.abilities:
			if a != ab:
				hardest = maxi(hardest, a.damage)
		if ab.damage <= hardest:
			return "afflict"
	return "strike"


# The text beside the icon. §1 asks for a predicted number on three of the
# seven rows and THIS BATCH DOES NOT SHIP ONE — see the batch report.
# **THAT SENTENCE IS A NEEDLE AND MUST STAY WORD FOR WORD**: `test_batch_bl`
# control 1 asserts it against this file, so it is BL's wording kept on purpose
# rather than a header that outlived its batch. **BATCH EB §2 REWORDED IT AND
# TOOK `bl` RED**, which is how the tree learned that a comment in a `.gd` file
# is an asserted surface — see EB's report. What EB §2 did delete is the
# pointer that stood beside it, at `_intent_detail_note`: a function BL never
# wrote and nothing has ever resolved.
# The ability's own name goes there instead: it is read off
# the declaration rather than computed, so it cannot drift from the code.
func _intent_detail(u: BattleUnit, ab: Ability, category: String) -> String:
	match category:
		"windup":
			return "%d turn%s" % [maxi(int(u.intent.get("turns", 1)), 1),
				"" if int(u.intent.get("turns", 1)) == 1 else "s"]
		"afflict":
			var sid := String(ab.applies_status.get("id", ""))
			if STATUS_INFO.has(sid):
				return String(STATUS_INFO[sid][0])
			return ab.display_name
		"mend", "bolster":
			return ab.display_name
		_:
			return ab.display_name


# One declaration. Called at battle start for every enemy and at the END of
# every enemy turn — including turns that were lost, so a stunned enemy still
# tells the player what it means to do next.
# BATCH JI §1 — `ticks_ahead` is how many of the unit's own cooldown ticks fall
# between this choice and the turn the move resolves on: one from the end of a
# turn, TWO from a stunned or frozen branch, which declares before its own tick.
func _declare_intent(u: BattleUnit, ticks_ahead := 1) -> void:
	if u == null or not is_instance_valid(u) or u.dead or u.is_hero:
		return
	# A CHARGING ENEMY HAS ALREADY DECLARED. This is the line that makes a
	# wind-up produce ONE declaration rather than two: the cast turn ends with
	# the stone already hoisted, and re-declaring here would overwrite the very
	# thing the chip is advertising.
	if u.has_status("charging"):
		_refresh_intent_plate(u)
		return
	if _is_held(u) or battle_over:
		u.intent = {}
		_refresh_intent_plate(u)
		return
	var chosen := _choose_enemy_action(u, ticks_ahead)
	if chosen.is_empty():
		u.intent = {}
		_refresh_intent_plate(u)
		return
	# BATCH IO §1 — THE LONG SILENCE TELLS THE TRUTH A TURN AHEAD. The selection is BL §1's,
	# its policy untouched; a choice the Silence would refuse at re-validation is declared as the basic
	# attack it will fall back to, at the hero it chose — or, for a support cast, the most
	# wounded hero (no die spent) — so the telegraph never shows a move the enemy can no longer make.
	if u.silenced(chosen["ability"] as Ability):
		var ls_basic := _cheapest_attack(u)
		var ls_pool := _fm_aimable(_hero_side())
		if ls_basic == null or ls_pool.is_empty():
			u.intent = {}
			_refresh_intent_plate(u)
			return
		var ls_t: Variant = chosen.get("target")
		chosen = {"ability": ls_basic,
			"target": ls_t if (ls_t != null and is_instance_valid(ls_t) and ls_pool.has(ls_t)) \
				else _lowest_hp(ls_pool),
			"support": false, "message": "", "logs": []}
	var ab: Ability = chosen["ability"]
	# BATCH JJ §3 — A DECLARED HEAL SETS ITS PRICE ASIDE, so a second healer of the warband cannot spend the pool the first
	# was chosen on, and the heal declared is a heal the pool can pay when it lands (`_malice_free` reads every declaration's
	# `malice`). A declaration that is discarded, hijacked or chosen again takes its reserve with it.
	var reserve := _malice_price(u, ab, chosen["target"]) if bool(chosen.get("support", false)) else 0
	u.intent = {
		"ability": ab, "target": chosen["target"], "turns": 1,
		"support": bool(chosen.get("support", false)),
		"malice": reserve,
		"message": String(chosen.get("message", "")),
		"logs": chosen.get("logs", []),
		"category": _intent_category(u, ab),
	}
	# BATCH JL §1 — A SPEND RIDES THE DECLARATION, FREE. Chosen after the action — so after every heal and ward, JK's order —
	# by JK's policy (`_warband_spend`), and only where the pool can pay it beside the action's own reserve; it sets its own
	# price aside (`_malice_free` reads it), and it is bought first on the body's turn and costs the body nothing: the body
	# then acts as declared (`_enemy_turn`). ONE A DECLARATION, so one a turn. A taunt still keeps a body from buying, as it
	# kept it from the support half; a move the Long Silence has spent is not bought.
	# BATCH KL — and under Blood in the Water no taunt keeps a body from buying ("regardless of taunts", `_choose_enemy_action`).
	if not u.has_status("mocked") or (_kj_combo == "Rage Company" and not u.is_hero):
		var sp := _warband_spend(u, ticks_ahead, reserve)
		if not sp.is_empty() and not u.silenced(sp[0] as Ability):
			u.intent["spend"] = {"ability": sp[0], "target": sp[1], "malice": _malice_price(u, sp[0], sp[1])}
	_istat("intent_declared")
	_refresh_intent_plate(u)


func _declare_all_intents() -> void:
	for e in enemies:
		_declare_intent(e)


# BATCH BL §1 — A HIJACKED TURN. Hysteria, Bewitch and Psychosis make the unit
# act against its own side, so the declared action does not happen — but the
# unit DID act, which is not §1's third case ("cannot act at all"). It gets its
# own counter so the discard rate keeps meaning what §1 says it means, and it is
# called at the moment each branch COMMITS rather than at the top of the turn:
# Psychosis is a coin-flip, and clearing on the status alone would throw away
# declarations on the half of the turns where the madness does not take.
func _intent_hijacked(u: BattleUnit) -> void:
	if u.intent.is_empty():
		return
	u.intent = {}
	_refresh_intent_plate(u)
	_istat("intent_hijacked")


# A declaration that never got to resolve. DISCARDED, NOT BANKED — the turn
# loop already drops a wind-up in exactly these cases, and an intent that
# survived a stun would be the system quietly promising a hit the player had
# already paid to prevent. Counted; a call with nothing declared is free.
func _discard_intent(u: BattleUnit, cause: String) -> void:
	if u == null or not is_instance_valid(u) or u.intent.is_empty():
		return
	# BATCH KR — A BREAK SPENDS A MOVE THAT OVERHEATS ITS BODY (KR's reading of the designer's pick, *Break the Verdict*,
	# whose words say a Break means the Verdict never lands): thrown away by the Broken turn, it is spent as if cast — its
	# cooldown starts, here after the turn's own tick as a cast's does, and its cost is not paid — so the body cannot
	# declare it again on the turn it lost.
	var dc_ab: Variant = u.intent.get("ability")
	if cause == "broken" and dc_ab is Ability and (dc_ab as Ability).overheat > 0.0 and not debug_cooldowns_off:
		u.start_cooldown(dc_ab)
		_log("%s is thrown away (Broken) — it waits until it is ready again" % (dc_ab as Ability).display_name, "#f08040")
	u.intent = {}
	_istat("intent_discarded")
	# feat/fight-modifiers — every enemy move thrown away is counted for the run's tracking.
	if Run.active and not u.is_hero:
		Run.track_add("intents_cancelled")
	_istat("intent_discard_" + cause)
	_refresh_intent_plate(u)


# The three re-validation branches, in the order §1 fixes:
#   1. target gone     -> re-target within the SAME ability (the intent the
#                         player planned against holds; only the victim moves)
#   2. ability unusable -> fall back to the basic attack, AND SAY SO. A silent
#                         substitution is the intent system lying.
#   3. cannot act       -> handled by the turn loop via _discard_intent.
# Returns the declaration to resolve, or {} when there is nothing left to do.
func _revalidate_intent(u: BattleUnit) -> Dictionary:
	var decl: Dictionary = u.intent.duplicate()
	u.intent = {}
	_refresh_intent_plate(u)
	if decl.is_empty():
		# Nothing was declared (battle-start edge, or the selection found no
		# affordable attack a turn ago). Choose now rather than skip the turn.
		decl = _choose_enemy_action(u, 0)
		if decl.is_empty():
			return {}
	var ab: Ability = decl.get("ability")
	if ab == null:
		return {}
	# --- 2: is the ability still usable? ---
	if not _intent_ability_usable(u, ab):
		var basic := _cheapest_attack(u)
		if basic == null:
			return {}
		_istat("intent_fallback")
		_log("%s cannot bring %s to bear — it falls back to %s" % [
			u.unit_name, ab.display_name, basic.display_name], "#c8b880")
		ab = basic
		decl["ability"] = basic
		decl["support"] = false
		decl["message"] = ""
		# BATCH JW §3 — AND IT RE-AIMS AT THE HEROES' SIDE (FOUND AT JI's first item, closed): a support cast was aimed at its own
		# side — a Fen Lurker's refused Submerge at the Lurker itself — and the basic it falls back to strikes the heroes. The Long
		# Silence's shape (`_declare_intent`): the most wounded of them, no die spent.
		var fb_raw = decl.get("target")
		var fb_side := _fm_aimable(_hero_side())
		if fb_raw == null or not is_instance_valid(fb_raw) or not fb_side.has(fb_raw):
			decl["target"] = _lowest_hp(fb_side) if not fb_side.is_empty() else null
	# --- 1: is the target still there? ---
	# READ UNTYPED FIRST. A declared target can be FREED between declaration and
	# resolution — a Beastmaster's beast is queue_free'd when it is swapped, and
	# an enemy that declared against it holds the last reference — and assigning
	# a freed instance to a `BattleUnit` variable is a runtime error in its own
	# right, before any `is_instance_valid` check gets to run. This is the whole
	# reason case 1 exists, so it must not crash on the case it is for.
	var target_raw = decl.get("target")
	var target: BattleUnit = null
	if target_raw != null and is_instance_valid(target_raw):
		target = target_raw
	var want_ally: bool = bool(decl.get("support", false)) \
		or ab.target == Ability.Target.ALLY
	# BATCH JL §1 — JK's RAISE CASE STOOD HERE (a Raise's target is down by design) and is deleted: a spend is never the
	# declared action now, so no Raise reaches this branch; a spend's own re-validation is `_warband_free_spend`'s.
	if target == null or not _pickable(target) \
			or (not want_ally and (_is_held(target) or (_fm_hidden_now(target) and not _fm_aimable(_hero_side()).has(target)))):
		var pool: Array = enemies.filter(func(e): return _pickable(e)) if want_ally \
			else _fm_aimable(_hero_side())
		if pool.is_empty():
			return {}
		_istat("intent_retarget")
		target = _lowest_hp(pool) if want_ally else pool.pick_random()
		decl["target"] = target
	return decl


# An enemy's ability is unusable when it can no longer be paid for, when a
# cooldown is running, or when the kit it belongs to no longer holds it.
# BATCH JI §1 — ENEMIES START COOLDOWNS NOW (eleven abilities carry one; thirty-six since JK's spends, thirty-eight since JL's hexes, thirty-nine since JM's Gall), and the
# selection asks the same counter a turn ahead (`_enemy_ready`), so a declared move
# is never one that will still be cooling: this branch is the backstop.
func _intent_ability_usable(u: BattleUnit, ab: Ability) -> bool:
	if not u.abilities.has(ab):
		return false
	if _eff_cost(u, ab) > u.resource:
		return false
	if int(u.cooldowns.get(ab.display_name, 0)) > 0:
		return false
	# BATCH DS — HEADS DOWN (Sharpshooter draft). THE ONE CONDITION THE WHOLE
	# CARD IS, and its position is the entire design. `_choose_enemy_action`'s
	# POLICY was untouched until KL's ready move first and KT's Edict (BL §1's promise; it asks only the door's price, IN §3,
	# and its cooldown, JI §1), so the enemy still SELECTS freely a turn ahead
	# and the suppression lands here, at re-validation,
	# where the caller already logs "cannot bring X to bear — it falls back to
	# Y" and already counts `intent_fallback`. A new refusal reuses a shipped
	# announcement rather than inventing a second one.
	#
	# **IT REFUSES EVERYTHING BUT THE UNIT'S OWN BASIC ATTACK, AND THE TEST IS
	# IDENTITY AGAINST `_cheapest_attack` RATHER THAN `cost > 0`.** The first
	# version of this clause tested cost, on the assumption that an enemy's
	# better options are the ones it pays for. **THEY ARE NOT: 46 OF THE 50 (70 OF 74 WITH JK's SPENDS, 74 OF 78 WITH JL's HEXES, 72 OF 76 SINCE JO §2 FOLDED TWO,
	# 97 OF 107 SINCE KJ CUT EVERY KIT TO ITS TIER, 95 OF 105 SINCE KL TOOK BLOOD TRIBUTE AND STONE SLING, 96 OF 106 SINCE KT's
	# ROYAL EDICT, 104 OF 114 SINCE LA's OVERRUN) ENEMY ABILITIES IN
	# `data/enemies.json` COST ZERO** — Chain Lightning and
	# Healing Wave among them, and Sundering Strike and Poison Arrow until KJ cut them — so a cost
	# test would have left the card refusing FOUR abilities in the whole game
	# and reading as working the entire time. Measured, not assumed: a live
	# fixture put a suppressed enemy at "0 refused, 2 kept".
	#
	# THE IDENTITY TEST CANNOT STARVE THE FALLBACK, which is the property that
	# keeps this a downgrade rather than a Stun with extra steps: the one
	# ability it never refuses IS the one `_revalidate_intent` falls back to,
	# so the enemy always has exactly one legal action. A kit with no 0-cost
	# attack at all keeps everything, because there would be nothing to fall
	# back to.
	if u.has_status("heads_down"):
		var hd_basic := _cheapest_attack(u)
		if hd_basic != null and ab != hd_basic:
			return false
	# BATCH IO §1 — THE LONG SILENCE, at re-validation, Heads Down's door: an ability this
	# enemy has used falls back to its basic attack, which the Silence never refuses, with the
	# shipped announcement.
	if u.silenced(ab):
		return false
	# BATCH JW §3 — A SUBMERGE THAT NO LONGER HOLDS (the last pickable fellow fell since it was declared) and a blow its own
	# condition withholds fall back to the basic attack, with the shipped announcement.
	if ab.special == "submerge" and not _submerge_holds(u):
		return false
	if _blow_withheld(u, ab):
		return false
	return true


func _refresh_intent_plate(u: BattleUnit) -> void:
	# BATCH KR — every write of a declaration passes here, so Overheated is read here first: above the sim's return and the
	# empty declaration's, so a sim and a cleared declaration reach it.
	_sync_overheat(u)
	if sim or u == null or not is_instance_valid(u):
		return
	if u.intent.is_empty():
		u.set_intent_plate("", Color(1, 1, 1))
		return
	var cat := String(u.intent.get("category", "strike"))
	var info: Array = INTENT_ICONS.get(cat, INTENT_ICONS["strike"])
	var detail := _intent_detail(u, u.intent["ability"], cat)
	var line := "%s %s" % [info[0], detail]
	# BATCH JL §1 — THE SPEND ON THE SAME LINE, FIRST, as it is bought first: `▲ Rally · → Slash`. The line trims rather than
	# overrun (since KN only where neither it nor its short form fits one size down), and the hover names both.
	var sp_ab: Variant = (u.intent.get("spend", {}) as Dictionary).get("ability")
	# BATCH KN — and the plate takes the line one size down to fit rather than trim it (`set_intent_plate`); where it would
	# trim even there, it takes the short form, the spend's mark alone before the move, and the hover names both.
	var kn_short := ""
	if sp_ab is Ability:
		kn_short = "%s · %s" % [INTENT_ICONS["bolster"][0], line]
		line = "%s %s · %s" % [INTENT_ICONS["bolster"][0], (sp_ab as Ability).display_name, line]
	u.set_intent_plate(line, info[1], _intent_hover_text(u), kn_short)


# BATCH BL §1 — THE SELECTION HALF, lifted out of `_enemy_turn` unchanged. This
# is the whole of the refactor: the policy below is byte-for-byte the policy
# that shipped in BK, and only WHEN it runs has moved. §1 forbids an AI rewrite
# and this function is where that promise is kept — a diff that touches the
# rules inside it is a diff that broke the promise. **KL MOVED THE POLICY, BY THE
# DESIGNER's ANSWERS**: a ready move before the basic, and Blood in the Water's
# untaunted aim. **KS MOVED THE AIM, BY THE DESIGNER's PICK**: a body carrying `cold_aim`
# strikes among the most Chilled heroes (`_cold_aim_pool`); **KT's Edict comes before the support half** (`_edict_issue`).
# BATCH JI §1 — AND IT ASKS THE COOLDOWN, AS IT ASKS THE PRICE SINCE IN §3. A cooldown
# is a rule of the door (`_intent_ability_usable` refuses a cooling move), not a
# policy: the choice reads which moves will be ready when it resolves
# (`_enemy_ready`, `ticks_ahead` of the unit's own turns away), and picks among them
# as it did until KL. Since KL a ready move other than the basic comes first (`kl_moves`, the designer's answer 4).
#
# Returns {} when there is nothing to declare (no living heroes, no affordable
# attack); resolution treats that as "fall back to the basic attack".
func _choose_enemy_action(u: BattleUnit, ticks_ahead := 1) -> Dictionary:
	var living := _fm_aimable(_hero_side())  # feat/fight-modifiers — a hidden hero is no aim
	if living.is_empty():
		return {}
	var is_mocked := false
	# BATCH KL — BLOOD IN THE WATER: "regardless of taunts" — a Rage Company body is pulled by no taunt (here, Savage Presence and
	# the Stalking Horse below); a Singled Out hero still draws it (`_kj_aim`, answer 3).
	var kl_untaunted := _kj_combo == "Rage Company" and not u.is_hero
	if u.has_status("mocked") and not kl_untaunted:
		var mocker_idx := u.status_power("mocked")
		# 100+ encodes a COMPANION taunt: the beast of heroes[idx - 100].
		# The pull prefers the bear (it does the roaring); any living
		# beast answers otherwise.
		if mocker_idx >= 100:
			var taunt_master_idx := mocker_idx - 100
			if taunt_master_idx < heroes.size():
				var tm_beasts: Array = _beasts(heroes[taunt_master_idx])
				var puller: BattleUnit = null
				for tb in tm_beasts:
					if tb.companion_kind == "ursus":
						puller = tb
				if puller == null and not tm_beasts.is_empty():
					puller = tm_beasts[0]
				if puller != null:
					living = [puller]
					is_mocked = true
		elif mocker_idx >= 0 and mocker_idx < heroes.size() and not heroes[mocker_idx].dead:
			living = [heroes[mocker_idx]]
			is_mocked = true
	# BATCH KJ — WHO THE WARBAND AIMS AT, BELOW A HERO's TAUNT: War Cry's Singled Out, then the recipe's draws (`_kj_aim`).
	if not is_mocked:
		var kj_aim := _kj_aim(u, living)
		if not kj_aim.is_empty():
			living = kj_aim
	# BATCH KS §1 — THE COLD's AIM (the designer's *Thaw the Entombed*): a body whose data carries `cold_aim` aims its blows at the
	# most Chilled hero of the bodies it may aim at — below a taunt and Singled Out, above the Broken branch, so a Broken hero
	# among them is still exploited and one outside them is passed over. Stalking Horse and evasion read the whole pool
	# (`ks_aim_all`), as they read it before.
	var ks_aim_all: Array = living
	if not is_mocked and u.cold_aim:
		living = _cold_aim_pool(living)
	# BATCH KT §1 — THE HOLLOW CROWN's ROYAL EDICT (the designer's *Heed the Edict*) IS ISSUED UNDER A TAUNT TOO, ahead of every
	# support, whenever it is ready and none stands: KL's shape for Blood in the Water, so a taunt answers the Crown's blows and
	# not its question (KT's reading).
	var kt_edict := _edict_issue(u, ticks_ahead)
	if not kt_edict.is_empty():
		return {"ability": kt_edict[0], "target": kt_edict[1], "support": true,
			"message": "", "logs": []}
	# Support behaviors (Wild Growth, the heals, the guards) — a taunt forces attacking instead.
	if not is_mocked:
		var support := _enemy_support_action(u, ticks_ahead)
		if not support.is_empty():
			return {"ability": support[0], "target": support[1], "support": true,
				"message": "", "logs": []}
	var target: BattleUnit
	var ab: Ability
	var logs: Array = []
	var message := ""
	# Only damaging, off-cooldown abilities count as attacks; support casts
	# are chosen above.
	# BATCH JW §3 — AND A BLOW ITS OWN CONDITION WITHHOLDS IS NONE (`_blow_withheld`: the Rotfiend's Corpse Explosion until it
	# stands at half its health). Which ready blow it prefers was untouched until KL's ready move first (below).
	var affordable: Array = u.abilities.filter(
		func(a): return (_eff_cost(u, a) <= u.resource and a.damage > 0
			and _enemy_ready(u, a, ticks_ahead) and not _blow_withheld(u, a)))
	# BATCH BL §1: the ONE genuinely new line in this function. Selection used
	# to run at the instant of acting, where every enemy in the roster has at
	# least one free attack and the list could not be empty; a declaration made
	# a turn early can outlive the resource that paid for it, so an empty list
	# is now reachable and says "nothing to declare" rather than indexing [0].
	if affordable.is_empty():
		return {}
	# BATCH JO §2 — THE HEXES RIDE BLOWS: no warband move lays a status on a hero unless it deals damage (the designer's), so a
	# move that lays a hex is an attack the line above reaches, chosen as the attacks are and aimed through the draws and the
	# evasions below, and a single blow rolls its miss in the strike loop (an area blow rolls none, as every area blow). JL §2's branch — a hex standing beside the attacks, aimed at a hero
	# who did not carry it, past the draws and with no miss — went with the hex special.
	var broken_heroes := living.filter(func(h): return h.broken)
	if not broken_heroes.is_empty():
		# Exploit a Broken hero with the hardest-hitting attack they can afford.
		target = _lowest_hp(broken_heroes)
		ab = affordable[0]
		for a in affordable:
			if a.damage > ab.damage:
				ab = a
		message = "%s exploits the Break!" % u.unit_name
	else:
		# Prefer finishing off wounded heroes; sometimes spread damage.
		# Threatening Presence: Warriors draw 20% more of the random picks.
		target = _lowest_hp(living) if randf() < 0.40 else _threat_pick(living)
		# BATCH KL — A READY MOVE BEFORE THE BASIC (the designer's answer 4, *"Ready move first"*): a body uses a move that cools,
		# other than its basic (its kit's first), whenever one is ready and affordable, at random among them; otherwise it picks at
		# random among the rest, its basic and any move with no cooldown (answer 6, *"Mix it with the basic"*).
		var kl_moves: Array = affordable.filter(func(a): return a.cooldown > 0 and (u.abilities.is_empty() or a != u.abilities[0]))
		ab = kl_moves.pick_random() if not kl_moves.is_empty() else affordable.pick_random()
		# Savage Presence (Ursus): the LIVE bear draws 15% of attacks its
		# way, scaled by the bond curve — a certainty at a deep enough bond,
		# which is what an uncapped meter is supposed to buy.
		for sp_c in ([] if kl_untaunted else companions):
			if not sp_c.dead and sp_c.companion_kind == "ursus" \
					and sp_c.pack_master != null and not sp_c.pack_master.dead \
					and target != sp_c:
				var sp_pull := minf(SAVAGE_TAUNT_STEP \
					* _bond_mult(sp_c.pack_master, "ursus"), 1.0)
				if randf() < sp_pull:
					target = sp_c
					logs.append(["   → Savage Presence: %s draws %s's attack" % [
						sp_c.unit_name, u.unit_name], "#d8b880"])
				break
		# BATCH CH — STALKING HORSE DRAWS HERE, BESIDE SAVAGE PRESENCE, and it
		# REUSES that machinery rather than inventing a second taunt. This is
		# the one site in the game where a chosen mark is re-pointed, and
		# Threatening Presence, Savage Presence and Ghillie Suit already live on
		# it; a `mocked` taunt would have been a Warden card in a 100-stability
		# Pressure spec's pool.
		#
		# IT SITS ABOVE THE EVASION RE-PICK ON PURPOSE. Ghillie Suit and
		# Camouflage answer with `_evade_chance` immediately below, so a
		# Survivalist holding a draw AND an evasion can still be lost track of
		# — the two are allowed to disagree, and the later roll winning is the
		# honest order of events (he baited them, then slipped anyway).
		for sh_h in ([] if kl_untaunted else ks_aim_all):
			if sh_h.has_status("stalking_horse") and target != sh_h:
				if randf() < 0.01 * maxi(sh_h.status_power("stalking_horse"), 0):
					logs.append(["   → Stalking Horse: %s draws %s away from %s" % [
						sh_h.unit_name, u.unit_name, target.unit_name], "#70d878"])
					target = sh_h
				break
		# Ghillie Suit: the Survivalist fades into the brush while any
		# other ally still stands. ADDITIVE — the counter is the percentage
		# chance itself (Batch BA: 65).
		#
		# BATCH BR — CAMOUFLAGE JOINS IT AT THIS ONE SITE rather than adding a
		# second re-pick of its own. `_evade_chance` combines the two as
		# INDEPENDENT chances, so a Survivalist holding both is harder to find
		# than either alone and neither silently overwrites the other. ONE
		# combined roll rather than one each: two sequential re-picks would let
		# the second undo the first's choice.
		var ev_chance := _evade_chance(target)
		if target != null and ev_chance > 0.0 and randf() < ev_chance:
			var gh_others: Array = ks_aim_all.filter(func(t): return t != target)
			if not gh_others.is_empty():
				var gh_was: BattleUnit = target
				target = gh_others.pick_random()
				logs.append(["   → %s is not where the blow was aimed (%s)" % [
					gh_was.unit_name, _evade_source(gh_was)], "#8ab070"])
	return {"ability": ab, "target": target, "support": false,
		"message": message, "logs": logs}


# Weighted random target: Warriors weigh 1.2, everyone else 1.0.
func _threat_pick(pool: Array) -> BattleUnit:
	var total := 0.0
	for t in pool:
		total += 1.2 if t.hero_key == "warrior" else 1.0
	var roll := randf() * total
	for t in pool:
		roll -= 1.2 if t.hero_key == "warrior" else 1.0
		if roll <= 0.0:
			return t
	return pool.back()


# BATCH JI §1 — AN ENEMY's MOVE IS READY WHEN ITS COOLDOWN WILL HAVE RUN OUT BY THE
# TURN IT RESOLVES ON. The counter ticks at the start of each of the unit's own
# turns (`BattleUnit.tick_cooldowns`, from the turn loop), and `start_cooldown` sets
# it one past the cooldown, so a move used on a turn is refused for exactly its
# cooldown of the unit's turns after it — the heroes' arithmetic. A choice made
# `ticks_ahead` ticks before its turn reads the counter that many ticks early.
#
# BATCH JJ §3 — AND A HEAL THE WARBAND CASTS ON ITSELF IS READY ONLY WHILE ITS POOL CAN PAY IT. A heal costs a point of
# Malice for every point of health it restores, so the choice asks, of the body it would heal, what the heal would restore
# there now (`_malice_price`) against what the pool holds that no other declared heal has set aside (`_malice_free`). A
# third refusal of the same door, asked where the cooldown is asked (JI's ruling 1, accepted at JJ §0): the selection's business, and
# no second gate. A choice that names no body asks the cooldown alone; every heal the selection makes names one.
# BATCH JL §1 — `held` is what the asker's own declaration already sets aside — a heal it chose this same declaration, before
# the spend that rides beside it — which `_malice_free` does not count, since it excludes the asker.
func _enemy_ready(u: BattleUnit, ab: Ability, ticks_ahead := 1, body: BattleUnit = null, held := 0) -> bool:
	if int(u.cooldowns.get(ab.display_name, 0)) > ticks_ahead:
		return false
	return body == null or _malice_price(u, ab, body) + held <= _malice_free(u)


# The support half's lookup: the ability by name, or null while it is cooling.
func _find_ready(u: BattleUnit, ability_name: String, ticks_ahead := 1) -> Ability:
	var ab := _find_ability(u, ability_name)
	return ab if ab != null and _enemy_ready(u, ab, ticks_ahead) else null


# Non-attack decisions for enemies with support abilities. Returns
# [ability, ally_target], or [] to fall through to a normal attack.
func _enemy_support_action(u: BattleUnit, ticks_ahead := 1) -> Array:
	var allies: Array = enemies.filter(func(e): return _pickable(e))
	# BATCH JI §1 — a support cast is gated by the conditions below, by resources,
	# and by its cooldown where the data gives it one (Healing Wave on the Totemist,
	# Regenerate, Dark Vigil): a cooling cast is passed by, as a condition that does
	# not hold is, and the turn falls through to an attack.
	# BATCH JJ §3 — AND A HEAL BY THE POOL. THE HEALERS HEAL WHENEVER THE POOL ALLOWS AND A BODY IS HURT — missing at
	# least `MALICE_HEAL_WORTH` of what the heal would restore it (`_malice_hurt`) — bounded by their cooldowns and by the
	# pool, which `_enemy_ready` asks of each body. Until JJ a heal waited for a body under 40% (the Wave), its own health
	# under half (Regenerate), a coin and 70% (Wild Growth): a heal that cost nothing was cast rarely, and a budget is worth
	# nothing while demand is a fraction of supply.
	# Totemist and Shaman: Healing Wave the most wounded hurt body the pool can pay for — tanks and supports first.
	var wave := _find_ready(u, "Healing Wave", ticks_ahead)
	if wave != null:
		var hurt: Array = allies.filter(func(a): return _malice_hurt(wave, a) and _enemy_ready(u, wave, ticks_ahead, a))
		if not hurt.is_empty():
			# BATCH KJ — FIELD MEDIC (Elite Patrol): a hurt elite is healed first.
			if _kj_combo == "Elite Patrol":
				var fm_elites: Array = hurt.filter(func(a): return Enemies.roles(a.enemy_kind).has("elite"))
				if not fm_elites.is_empty():
					return [wave, _lowest_hp(fm_elites)]
			var prio: Array = hurt.filter(
				func(a): return a.enemy_role in ["tank", "support"])
			return [wave, _lowest_hp(prio if not prio.is_empty() else hurt)]
	# Bog Troll: knits its own flesh back together while it is hurt (same
	# healing-wave machinery, self-targeted).
	var regen := _find_ready(u, "Regenerate", ticks_ahead)
	if regen != null and _malice_hurt(regen, u) and _enemy_ready(u, regen, ticks_ahead, u):
		return [regen, u]
	# Ritual Chanter: sweeps the warband's afflictions whenever any ally
	# carries one worth stripping (sticky poisons and meters don't count).
	var rite := _find_ready(u, "Cleansing Rite", ticks_ahead)
	if rite != null and allies.any(func(a): return not _cleansable_debuffs(a).is_empty()):
		return [rite, u]
	# Shielding: keeps exactly one ally Shielded (lowest HP first). BATCH KJ — no kind carries it since KJ (the Shieldmaster
	# and the Sentinel guard instead); the arm stands for a kind that carries it again.
	var shield_ab := _find_ready(u, "Shielding", ticks_ahead)
	if shield_ab != null \
			and not allies.any(func(a): return a.has_status("shielded")):
		return [shield_ab, _lowest_hp(allies)]
	# THE HOLLOW CROWN: REGALIA, AND IT WARDS ITSELF (BATCH CX §3). It has been
	# uncastable since the day it was authored, and re-pointing its TARGET alone
	# would have changed nothing — THIS list is the actual fix. This function
	# names its candidates LITERALLY, Regalia was not among them, and the attack
	# list below filters on `damage > 0`, which Regalia has none of. So nothing
	# in the game could select it. (One path could: `_psychotic_support` matches
	# on `special`, not on the name, so a maddened Crown could always turn it on
	# the party. The normal fight could not.)
	#
	# SELF, NOT AN ALLY, and the JSON must stay `"target": "ally"` — DO NOT
	# "correct" it to "self". `Ability.Target` is {ENEMY, ALLY} only; "ally"
	# means OWN SIDE, and a caster is on its own side. Regenerate, Cleansing
	# Rite and Dark Vigil are all self-casts tagged `"ally"` for exactly this
	# reason, and an unmapped "self" would fall through to Target.ENEMY — the
	# boss would ward a hero. The end boss is also met ALONE, so there was never
	# an ally to ward in the fight the ability actually appears in.
	#
	# IT COSTS THE TURN, so this is not a free 25%: a support cast returns
	# instead of attacking, and the ward runs 3 turns, so the Crown is trading
	# roughly one turn in four for 25% less damage taken. A taunt still forces
	# it to attack, and a Dispel still strips the ward.
	var regalia := _find_ready(u, "Regalia", ticks_ahead)
	if regalia != null and not u.has_status("shielded"):
		return [regalia, u]
	# Withered Warden: tends the most wounded of its warband (itself included).
	var growth := _find_ready(u, "Wild Growth", ticks_ahead)
	if growth != null:
		var wounded: Array = allies.filter(func(a): return _malice_hurt(growth, a) and _enemy_ready(u, growth, ticks_ahead, a))
		if not wounded.is_empty():
			return [growth, _lowest_hp(wounded)]
	# Grave Totem: pulses while two or more bodies are hurt — the vigil heals every one,
	# and the pool pays for all it would restore.
	var vigil := _find_ready(u, "Dark Vigil", ticks_ahead)
	if vigil != null:
		var nicked: Array = allies.filter(func(a): return _malice_hurt(vigil, a))
		if nicked.size() >= 2 and _enemy_ready(u, vigil, ticks_ahead, u):
			return [vigil, u]
	# BATCH KJ — THE GUARD AND THE BRACE, found by their payload (the spends' way): a guard stands over its warband while
	# another body of it can be picked and it guards none already; a body braces while it is hurt and not already braced.
	for kj_ab in u.abilities:
		if not _enemy_ready(u, kj_ab, ticks_ahead):
			continue
		if kj_ab.special == "bodyguard" and not u.has_status("guarding") \
				and allies.any(func(a): return a != u):
			return [kj_ab, u]
		if kj_ab.special == "brace" and not u.has_status("hunkered") and u.hp < u.max_hp:
			return [kj_ab, u]
	# BATCH JW §3 — THE FEN LURKER SUBMERGES, once a fight, on a turn it stands under `SUBMERGE_AT` of its health while another
	# body of its warband can be picked (`_submerge_holds`): a self-cast, after every heal and ward (a taunt passes the half by).
	var dive := _find_ready(u, "Submerge", ticks_ahead)
	if dive != null and _submerge_holds(u):
		return [dive, u]
	# BATCH JL §1 — THE SPENDS ARE NO LONGER THE SUPPORT HALF's LAST CHOICE: a spend costs its body no turn, so it rides the
	# body's declaration beside whatever this half or the attack half chose (`_declare_intent`), still after every heal and ward.
	return []


# The one way Malice comes in. What the cap refuses is wasted, and counted.
func _malice_fill(points: int) -> void:
	if points <= 0:
		return
	var got := mini(points, maxi(MALICE_CAP - malice, 0))
	malice += got
	malice_ledger["generated"] += points
	malice_ledger["banked"] += got
	malice_ledger["wasted"] += points - got
	_refresh_malice_strip()


# The damage door's term: health the hero side removed from the warband — a hero's or a companion's blow, a tick or a
# mirror the frame credits to one — a point a `MALICE_DAMAGE_STEP`, the remainder carried; and what it spent past a body's
# last, point for point. The warband's damage to itself, and to the heroes, fills nothing.
func _malice_on_damage(victim: BattleUnit, lost: int, past_last: int) -> void:
	if victim == null or victim.is_hero or lost <= 0:
		return
	var dealer := _frame_dealer()
	if dealer == null or not dealer.is_hero:
		return
	_malice_dealt += lost
	var pts := _malice_dealt / MALICE_DAMAGE_STEP
	_malice_dealt -= pts * MALICE_DAMAGE_STEP
	# BATCH JQ §1 — A FORSAKEN BODY's OVERKILL FEEDS NOTHING: the damage term above stands — a point a step of what was dealt
	# still fills — and what the blow spent past the body's last does not. The door fires before `_die()`, so the body still
	# wears its mark here, whatever dealt the blow: a strike, a handler, a tick or a mirror.
	if victim.has_status("forsaken"):
		past_last = 0
	_malice_fill(pts + maxi(past_last, 0))


# The one way Malice goes out: a warband heal, the health it restored.
func _malice_pay(points: int) -> void:
	if points <= 0:
		return
	malice = maxi(malice - points, 0)
	malice_ledger["spent"] += points
	_refresh_malice_strip()


# What the pool holds that no declared heal of the warband but `exclude`'s has set aside.
func _malice_free(exclude: BattleUnit = null) -> int:
	var held := 0
	for e in enemies:
		if e != exclude and not e.dead:
			held += int(e.intent.get("malice", 0))
			# BATCH JL §1 — and the spend riding it, which sets its own price aside until it is bought.
			held += int((e.intent.get("spend", {}) as Dictionary).get("malice", 0))
	return maxi(malice - held, 0)


# WHAT A WARBAND HEAL RESTORES TO ONE BODY BY ITS FIGURE — the share of that body's maximum each of the three arms of
# `_resolve_special` heals by, lifted out of them unchanged (JJ §3) so the price the selection asks and the heal that lands
# read one figure. `check_ij` §3 and `check_ji` §1a pin each line here.
func _warband_heal_figure(special: String, target: BattleUnit) -> int:
	# BATCH KJ — FIELD MEDIC (Elite Patrol): a heal on the elite is larger, here at the one figure the price, the hurt test and
	# the cast all read.
	var fm := FIELD_MEDIC_PCT if (_kj_combo == "Elite Patrol" and _kj_has_role(target, "elite")) else 0.0
	match special:
		"healing_wave":
			var wave_heal := maxi(int(round(target.max_hp * 0.25)), 1)
			return maxi(int(round(wave_heal * (1.0 + fm))), 1)
		"wild_growth":
			var growth := maxi(int(round(target.max_hp * 0.20)), 1)
			return maxi(int(round(growth * (1.0 + fm))), 1)
		"totem_pulse":
			var tp_a := target
			var tp_amt := maxi(int(round(tp_a.max_hp * 0.06)), 1)
			return maxi(int(round(tp_amt * (1.0 + fm))), 1)
	return 0


# THE PRICE OF A WARBAND HEAL ON A BODY: what it would restore there now — its figure, no more than the body is missing, on
# every body it reaches (Dark Vigil's whole warband). A heal on the heroes' side (a psychotic one) is not the warband's
# and is priced at nothing; a move that is no heal costs nothing. **A BLIGHTED BODY's HEAL RESTORES NOTHING (Blight the
# Well turns it to damage), SO IT IS PRICED AT NOTHING**: the pool never keeps a healer off it and a declaration sets
# nothing aside for it, so the card's payout never waits on the pool (the fresh reader's finding). The selection reads
# no Blight, as it never did, so a short pool can leave a blighted body the one a healer can afford.
func _malice_price(caster: BattleUnit, ab: Ability, body: BattleUnit) -> int:
	# BATCH JK §2 — A SPEND IS PRICED BY ITS OWN RULE, on the body it names (`_spend_price`).
	if ab != null and ab.special in MALICE_SPENDS:
		return _spend_price(ab, body)
	if ab == null or body == null or body.is_hero or _warband_heal_figure(ab.special, body) <= 0:
		return 0
	if ab.special == "totem_pulse":
		var all := 0
		for e in enemies:
			if _pickable(e) and not e.has_status("blight"):
				all += mini(_warband_heal_figure(ab.special, e), maxi(e.max_hp - e.hp, 0))
		return all
	if body.has_status("blight"):
		return 0
	return mini(_warband_heal_figure(ab.special, body), maxi(body.max_hp - body.hp, 0))


# HURT, TO A HEAL: missing at least `MALICE_HEAL_WORTH` of what the heal would restore the body.
func _malice_hurt(ab: Ability, body: BattleUnit) -> bool:
	if ab == null or body == null or body.dead:
		return false
	var fig := _warband_heal_figure(ab.special, body)
	return fig > 0 and body.max_hp - body.hp >= MALICE_HEAL_WORTH * fig


# A WARBAND HEAL ON ONE BODY: its figure, no more than the pool can pay — what it holds that no other declared heal has
# set aside — and it pays a point for every point of health the body gained, measured on the body, so an overheal and a
# heal the body refuses pay nothing. A heal on the heroes' side is no warband heal and pays nothing. Returns what the heal
# pipeline returned, as the arms always printed it.
func _warband_heal(caster: BattleUnit, body: BattleUnit, special: String, figure := -1) -> int:
	var fig := _warband_heal_figure(special, body)
	# BATCH JW §2–§3 — A HEAL WHOSE FIGURE IS NO SHARE OF THE BODY's MAXIMUM BY ITS SPECIAL — the Bone Shepherd's Soul Leech (half of
	# what it landed) and the Rotfiend's Corpse Explosion (its neighbour's 15%) — hands its figure here, at resolution, and pays out of
	# what the pool holds unreserved: neither is declared on the pool or sets a price aside.
	if figure >= 0:
		fig = figure
	if body.is_hero:
		return body.heal_amount(fig, body != caster)
	var hp0 := body.hp
	# A BLIGHTED BODY's HEAL TURNS TO DAMAGE (Blight the Well): it restores nothing, so it pays nothing, and it is asked for
	# whole, as before JJ, and priced at nothing where it is chosen (`_malice_price`) — the Occultist's card does not deal
	# less, or fire less, because the warband's pool is low.
	var ask := fig if body.has_status("blight") else mini(fig, _malice_free(caster))
	var got: int = body.heal_amount(ask, body != caster)
	_malice_pay(maxi(body.hp - hp0, 0))
	# BATCH KL — FIELD MEDIC (Elite Patrol), said on the heal it raises.
	if got > 0 and _kj_combo == "Elite Patrol" and _kj_has_role(body, "elite") \
			and special in ["healing_wave", "wild_growth", "totem_pulse"]:
		_kl_fired(caster, "Field Medic", "%s's heal on %s is %d%% larger" % [caster.unit_name, body.unit_name,
			int(round(FIELD_MEDIC_PCT * 100))])
	return got


# The unit's move carrying `special`, or null.
func _find_spend(u: BattleUnit, special: String) -> Ability:
	for a in u.abilities:
		if (a as Ability).special == special:
			return a
	return null


# THE STALL RULE (the record's open question 8): a Submerge is refused unless another body of the warband stands pickable, and
# when the last pickable body falls every submerged one surfaces — so while any enemy lives, one can be picked, and the
# heroes' side is never left with a living warband and nothing to aim at.
func _submerge_holds(u: BattleUnit) -> bool:
	if u == null or u.dead or u.has_status("submerged") or _submerged_once.has(u):
		return false
	if float(u.hp) >= u.max_hp * SUBMERGE_AT:
		return false
	return enemies.any(func(e): return e != u and _pickable(e))


func _surface_if_alone() -> void:
	if enemies.any(func(e): return _pickable(e)):
		return
	for e in enemies:
		if not e.dead and e.has_status("submerged"):
			e.remove_status("submerged")
			e.float_text("SURFACES", Color(0.55, 0.80, 0.85))
			_log("   → %s surfaces — none of its warband is left to hide behind" % e.unit_name, "#7cc8c8")


# A BLOW ITS OWN CONDITION WITHHOLDS: the Rotfiend's Corpse Explosion, until it stands at `CORPSE_EXPLOSION_AT` of its health or
# less — a death throe, so a Rotfiend felled from above it never bursts.
func _blow_withheld(u: BattleUnit, ab: Ability) -> bool:
	return ab.special == "corpse_explosion" and float(u.hp) > u.max_hp * CORPSE_EXPLOSION_AT


# THE BONE SHEPHERD's SOUL LEECH: what a warband body's lifesteal asks, through `_warband_heal` — no more than the pool holds unspent,
# paid point for point on what the body gained — so an overheal and a heal the pool cannot fund pay nothing.
func _warband_leech(u: BattleUnit, ab: Ability, ask: int) -> void:
	if ask <= 0:
		return
	var hp0 := u.hp
	_warband_heal(u, u, ab.special, ask)
	var gained := maxi(u.hp - hp0, 0)
	if gained > 0:
		u.float_text("+%d" % gained, Color(0.4, 0.9, 0.45))
	_log("   → %s: %s leeches %d of the %d it asked — %d Malice" % [ab.display_name, u.unit_name, gained, ask, gained],
		"#70d878")


# THE HEALTH A RAISE STANDS A BODY UP WITH — `revive`'s own figure, so the price asked and the health it buys are one.
func _raise_figure(body: BattleUnit) -> int:
	return maxi(int(body.max_hp * MALICE_RAISE_PCT), 1)


# A body a Raise can stand up: down, of the warband — still in it, so never one an Overrun replaced (LA: *gone for good and
# can't be Raised*) — not raised this fight, and named by no other declared Raise or Overrun.
func _raise_holds(body: BattleUnit, asker: BattleUnit = null) -> bool:
	if body == null or not is_instance_valid(body) or body.is_hero or not body.dead or _malice_raised.has(body) \
			or not enemies.has(body):
		return false
	return not _fallen_spoken_for(body, asker)


# BATCH LA — A FALLEN BODY ANOTHER BODY's DECLARED RAISE OR OVERRUN ALREADY NAMES, so the two spends never reach for one body.
func _fallen_spoken_for(body: BattleUnit, asker: BattleUnit = null) -> bool:
	for e in enemies:
		if e == asker or e.dead:
			continue
		var rd: Dictionary = e.intent.get("spend", {})
		var ia: Variant = rd.get("ability")
		if ia is Ability and String((ia as Ability).special) in ["malice_raise", "malice_overrun"] and rd.get("target") == body:
			return true
	return false


# BATCH LA — A FALLEN BODY AN OVERRUN CAN FILL: down, still of the warband, and named by no other declared Raise or Overrun.
func _overrun_holds(body: BattleUnit, asker: BattleUnit = null) -> bool:
	if body == null or not is_instance_valid(body) or body.is_hero or not body.dead or not enemies.has(body):
		return false
	return not _fallen_spoken_for(body, asker)


# Whether a standing body of the warband has declared a spend carrying `special` (JL §1: it rides the declaration).
func _spend_declared(special: String) -> bool:
	for e in enemies:
		var ia: Variant = (e.intent.get("spend", {}) as Dictionary).get("ability")
		if not e.dead and ia is Ability and (ia as Ability).special == special:
			return true
	return false


# A SPEND's PRICE ON THE BODY IT NAMES: a Raise the health it stands that body up with, a point of Malice a point (JJ's
# rule); a Rally and an Entrench flat. Written as a chain with the special first, as `_pick_dud` is, so no handler's spelling
# stands here ahead of its arm.
func _spend_price(ab: Ability, body: BattleUnit) -> int:
	var sp := String(ab.special)
	if "malice_raise" == sp:
		return _raise_figure(body) if body != null else 0
	if "malice_rally" == sp:
		return MALICE_RALLY_PRICE
	if "malice_entrench" == sp:
		return MALICE_ENTRENCH_PRICE
	if "malice_overrun" == sp:
		return MALICE_OVERRUN_PRICE
	return 0


# THE SPENDS' POLICY (JK §1), each whenever the pool allows: a Raise on the largest fallen body it can pay for; a Rally while
# `MALICE_RALLY_BODIES` or more bodies stand and none is rallied or about to be; an Entrench while none is entrenched or about to be.
# Each asks `_enemy_ready` its cooldown and its price on the body it names — the selection's one door, no second gate.
func _warband_spend(u: BattleUnit, ticks_ahead := 1, held := 0) -> Array:
	# feat/fight-modifiers — a body an event holds back spends no Malice on its first turns.
	if _fm_spend_locked(u, ticks_ahead):
		return []
	var standing: Array = enemies.filter(func(e): return not e.dead)
	var raise := _find_spend(u, "malice_raise")
	if raise != null and _enemy_ready(u, raise, ticks_ahead):
		var fallen: Array = enemies.filter(func(e): return _raise_holds(e, u) and _enemy_ready(u, raise, ticks_ahead, e, held))
		if not fallen.is_empty():
			var big: BattleUnit = fallen[0]
			for f in fallen:
				if f.max_hp > big.max_hp:
					big = f
			return [raise, big]
	# BATCH LA — AN OVERRUN, after the Raise and before the Rally: a caller that has not called this fight, while a fallen body of
	# its warband stays down and no Overrun is declared, calls its zone's small body into the place of the fallen body of least
	# maximum health — so a Raise, asked first, keeps the largest it can pay for.
	var overrun := _find_spend(u, "malice_overrun")
	if overrun != null and not _overrun_called.has(u) and not _spend_declared("malice_overrun") and _overrun_kind(u) != "" \
			and _enemy_ready(u, overrun, ticks_ahead):
		var down: Array = enemies.filter(func(e): return _overrun_holds(e, u) and _enemy_ready(u, overrun, ticks_ahead, e, held))
		if not down.is_empty():
			var least: BattleUnit = down[0]
			for d in down:
				if d.max_hp < least.max_hp:
					least = d
			return [overrun, least]
	var rally := _find_spend(u, "malice_rally")
	if rally != null and standing.size() >= MALICE_RALLY_BODIES and not _spend_declared("malice_rally") \
			and not standing.any(func(e): return e.has_status("warband_rally")) \
			and _enemy_ready(u, rally, ticks_ahead, u, held):
		return [rally, u]
	var entrench := _find_spend(u, "malice_entrench")
	if entrench != null and not _spend_declared("malice_entrench") \
			and not standing.any(func(e): return e.has_status("warband_entrench")) \
			and _enemy_ready(u, entrench, ticks_ahead, u, held):
		return [entrench, u]
	return []


# BATCH LA — THE SMALL BODY A CALLER's OVERRUN BRINGS: its own roster's, off `OVERRUN_KINDS`; "" for a kind of no such roster.
func _overrun_kind(caller: BattleUnit) -> String:
	if caller == null or caller.is_hero:
		return ""
	for r in Enemies.rosters_of(caller.enemy_kind):
		if OVERRUN_KINDS.has(r):
			return String(OVERRUN_KINDS[r])
	return ""


func _draw_malice_strip() -> void:
	if sim:
		return
	if _malice_strip != null and is_instance_valid(_malice_strip):
		_malice_strip.queue_free()
	_malice_strip = Node2D.new()
	add_child(_malice_strip)
	_malice_drawn = -1
	var top := _enemy_stack_span.x
	var h := maxf(_enemy_stack_span.y - _enemy_stack_span.x, MALICE_BAR_MIN_H)
	var right := MALICE_BAR_X + MALICE_BAR_W
	# THE ROW ABOVE: MALICE and its count, right-aligned to the column's edge. Parented, then sized (IH §6's three Godot facts).
	var head := Label.new()
	head.text = "MALICE"
	head.add_theme_font_size_override("font_size", 12)
	head.add_theme_color_override("font_color", MALICE_COLOR)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_theme_stylebox_override("normal", _malice_head_box())
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_malice_strip, head, Vector2(right - 124, MALICE_HEAD_Y), Vector2(64, MALICE_HEAD_H))
	_malice_count = Label.new()
	_malice_count.add_theme_font_size_override("font_size", 12)
	_malice_count.add_theme_color_override("font_color", Color(0.96, 0.90, 0.88))
	_malice_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_malice_count.add_theme_stylebox_override("normal", _malice_head_box())
	_malice_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_malice_strip, _malice_count, Vector2(right - 58, MALICE_HEAD_Y), Vector2(58, MALICE_HEAD_H))
	# THE COLUMN: a frame, its track, and the fill rising from the foot.
	var frame := ColorRect.new()
	frame.color = MALICE_FRAME_COLOR
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_malice_strip, frame, Vector2(MALICE_BAR_X, top), Vector2(MALICE_BAR_W, h))
	_malice_track = ColorRect.new()
	_malice_track.color = Color(0.13, 0.07, 0.09, 0.97)
	_malice_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_malice_strip, _malice_track, Vector2(MALICE_BAR_X + MALICE_BAR_INSET, top + MALICE_BAR_INSET),
		Vector2(MALICE_BAR_W - 2 * MALICE_BAR_INSET, h - 2 * MALICE_BAR_INSET))
	_malice_fill_rect = ColorRect.new()
	_malice_fill_rect.color = MALICE_COLOR
	_malice_fill_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_malice_strip, _malice_fill_rect, _malice_track.position + Vector2(0, _malice_track.size.y),
		Vector2(_malice_track.size.x, 0))
	# The hover: two bare Controls, over the row and over the column, so a pointer anywhere on either reads the rule.
	_malice_head_hover = Control.new()
	_malice_head_hover.mouse_filter = Control.MOUSE_FILTER_STOP
	BattleUnit._put(_malice_strip, _malice_head_hover, Vector2(right - 124, MALICE_HEAD_Y), Vector2(124, MALICE_HEAD_H))
	_malice_hover = Control.new()
	_malice_hover.mouse_filter = Control.MOUSE_FILTER_STOP
	BattleUnit._put(_malice_strip, _malice_hover, Vector2(MALICE_BAR_X, top), Vector2(MALICE_BAR_W, h))
	_refresh_malice_strip()


# The row's words stand on a dark ground of their own, so the zone's sky never swallows them (the Scarlands' is red).
func _malice_head_box() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.04, 0.06, 0.88)
	sb.set_corner_radius_all(4)   # BATCH LM §3 — the look's corner at a row's size (3 until LM)
	sb.content_margin_left = 3
	sb.content_margin_right = 3
	return sb


func _refresh_malice_strip() -> void:
	if sim or _malice_strip == null or not is_instance_valid(_malice_strip):
		return
	var inner := _malice_track.size.y
	var fill_h := inner * clampf(float(malice) / MALICE_CAP, 0.0, 1.0)
	_malice_fill_rect.position = _malice_track.position + Vector2(0, inner - fill_h)
	_malice_fill_rect.size = Vector2(_malice_track.size.x, fill_h)
	_malice_count.text = "%d/%d" % [malice, MALICE_CAP]
	var words := _malice_words()
	_malice_hover.tooltip_text = words
	_malice_head_hover.tooltip_text = words
	# A CHANGE IN THE POOL FLASHES THE FILL, so a gain or a spend is seen as it happens.
	if _malice_drawn >= 0 and malice != _malice_drawn and is_inside_tree():
		_malice_fill_rect.modulate = Color(1.9, 1.9, 1.9)
		create_tween().tween_property(_malice_fill_rect, "modulate", Color.WHITE, 0.4)
	_malice_drawn = malice


# THE RULE IN WORDS, every figure off its constant, hand-broken for a tooltip that does not wrap.
func _malice_words() -> String:
	var lines := PackedStringArray(["Malice — the warband's pool: %d of %d" % [malice, MALICE_CAP]])
	lines.append_array(_wrap_words("It fills by a point for every %d damage the heroes deal the warband, by %d when one of its bodies falls, and by a point for every point of damage spent past a body's last." % [
		MALICE_DAMAGE_STEP, MALICE_PER_KILL]))
	lines.append_array(_wrap_words("A body that dies Forsaken: its death feeds it nothing — not its kill, nor what the blow spent past its last; the damage dealt it still fills."))
	lines.append_array(_wrap_words("A heal the warband casts costs a point of Malice for every point of health it restores."))
	lines.append_array(_wrap_words("A Raise costs the health it stands a fallen body up with, %d%% of its maximum; a Rally %d; an Entrench %d; an Overrun %d." % [
		int(round(MALICE_RAISE_PCT * 100)), MALICE_RALLY_PRICE, MALICE_ENTRENCH_PRICE, MALICE_OVERRUN_PRICE]))
	var spenders := PackedStringArray()
	for e in enemies:
		if e.dead:
			continue
		for a in e.abilities:
			if _warband_heal_figure((a as Ability).special, e) > 0 or (a as Ability).special in MALICE_SPENDS:
				var who := "%s's %s" % [e.unit_name, (a as Ability).display_name]
				if not spenders.has(who):
					spenders.append(who)
	if spenders.is_empty():
		lines.append_array(_wrap_words("Nothing in this warband spends it."))
	else:
		lines.append_array(_wrap_words("Spent by %s." % ", ".join(spenders)))
	return "\n".join(lines)


# The wind-up dies with the lost turn: the stored blow never lands. Loud
# on purpose — cancelling the charge is the counterplay the Ash Hurler
# exists to teach (Batch V).
func _cancel_charge(u: BattleUnit, cause: String) -> void:
	# BATCH BL §1: the pending blow's name comes from `intent` now. Discarded
	# through the same door every other denied declaration uses, so a cancelled
	# wind-up counts once, as a discard, and not twice — the stun/freeze/broken
	# branch that follows finds nothing left to drop.
	var pend_ab: Ability = u.intent.get("ability")
	var pending := pend_ab.display_name if pend_ab != null else "the blow"
	_discard_intent(u, cause.to_lower())
	u.remove_status("charging")
	u.float_text("CHARGE LOST", Color(1.0, 0.62, 0.3))
	_message("%s's %s is cancelled!" % [u.unit_name, pending])
	_log("!! %s is %s mid-charge — the %s slips from its grasp (CANCELLED)" % [
		u.unit_name, cause, pending], "#e08850")


# Everything a Cleansing Rite may strip: harmful, not a meter state
# (Broken and the Bleed buildup stay), never sticky (Slow Acting /
# Perfected Toxin poison refuse every cleanse, this one included).
# ══ BATCH KJ — THE ENEMY REWORK's HELPERS ══════════════════════════════════════════════════════════════════════════════
# The warband standing: every body of it that lives (a submerged one stands; it only cannot be picked).
func _kj_standing() -> Array:
	return enemies.filter(func(e): return not e.dead)


func _kj_has_role(u: BattleUnit, role: String) -> bool:
	return u != null and not u.is_hero and Enemies.roles(u.enemy_kind).has(role)


# BATCH KM — FOCUS FIRE's BODIES ARE THE RANGED ONES (the designer's, 28 November: *"instead us using archer, change it to
# ranged unit"*): a body of the warband that strikes from range — the flag a hero's parry and Tripwire read of it.
func _km_ranged(u: BattleUnit) -> bool:
	return u != null and not u.is_hero and u.is_ranged


# BATCH KM — ALPHA's BODY IS A TIER 3 ENEMY (the designer's: *"Make Alpha read tier 3 enemy instead of brute"*): its kind's
# power, KJ's tier rule, at `ALPHA_TIER`, which its words read too. Every tier-3 kind is a brute and every brute is tier 3, so
# no fight moved; the words stay true.
func _km_tier3(u: BattleUnit) -> bool:
	return u != null and not u.is_hero and u.enemy_kind != "" and Enemies.power(u.enemy_kind) == ALPHA_TIER


# A Silenced hero's card other than its basic attack (the hex moves Choking Hex and Stillness).
func _kj_silenced_from(u: BattleUnit, ab: Ability) -> bool:
	return u != null and u.is_hero and u.has_status("silenced") and not u.abilities.is_empty() and ab != u.abilities[0]


# Who the warband aims at, below a hero's taunt: a Singled Out hero (War Cry), then the recipe's draws — Focus Fire's ranged
# units (the archers until KM) at the most-poisoned hero, and since KL Blood in the Water's whole warband at the weakest hero (the lowest share of its health),
# which no taunt pulls from it (`_choose_enemy_action`; the designer's words and answer 3). Empty: the ordinary pick.
func _kj_aim(u: BattleUnit, living: Array) -> Array:
	var singled: Array = living.filter(func(h): return h.has_status("singled_out"))
	if not singled.is_empty():
		return singled
	if _kj_combo == "Poison Volley" and _km_ranged(u):
		var ff := _kj_focus_fire(living)
		if ff != null:
			return [ff]
	if _kj_combo == "Rage Company" and not u.is_hero:
		var bw_heroes: Array = living.filter(func(h): return h.is_hero)
		if not bw_heroes.is_empty():
			return [_lowest_hp(bw_heroes)]
	return []


# Focus Fire's mark: the living hero carrying the most Poison, or null while none carries any.
func _kj_focus_fire(pool: Array) -> BattleUnit:
	var best: BattleUnit = null
	var most := 0
	for h in pool:
		if not h.is_hero or h.dead:
			continue
		var st: int = h.status_stacks("poison")
		if st > most:
			most = st
			best = h
	return best


# The debuffs a hero carries from this warband (the page's *"two or more debuffs from this warband"*): each whose source is a
# body of the warband, standing or fallen.
func _kj_debuff_count(h: BattleUnit) -> int:
	var warband := {}
	for e in enemies:
		warband[(e as BattleUnit).unit_name] = true
	return h.statuses.filter(func(s): return BattleUnit.DEBUFF_IDS.has(s.id) and s.id != "broken" \
			and warband.has(String(s.get("src_name", "")))).size()


# A unit chosen to act closes its Flank span, and its companions' with it: a companion has no turn, and its statuses tick
# with its master (`_player_turn`), so its span "since that hero's last turn" is its master's — never the whole fight.
func _kj_close_span(u: BattleUnit) -> void:
	_kj_struck.erase(u)
	for b in _beasts(u):
		_kj_struck.erase(b)


func _kj_note_struck(hero: BattleUnit, body: BattleUnit) -> void:
	var by: Array = _kj_struck.get(hero, [])
	if not by.has(body):
		by.append(body)
	_kj_struck[hero] = by


# How much harder a blow of the warband lands on a hero: a Flank move, a Doomed hero, a body in its Fury, the recipe's combo.
func _kj_out_mult(body: BattleUnit, hero: BattleUnit, ab: Ability) -> float:
	var m := 1.0
	if FLANK_MOVES.has(ab.display_name) \
			and (_kj_struck.get(hero, []) as Array).any(func(e): return e != body):
		m *= 1.0 + FLANK_PCT
		_log("   → Flank: %s strikes where another already struck (+%d%%)" % [body.unit_name,
			int(round(FLANK_PCT * 100))], "#e0a060")
	if hero.has_status("doomed"):
		m *= 1.0 + MARK_PCT
	if body.has_status("fury"):
		m *= 1.0 + ENRAGE_PCT
	var standing := _kj_standing()
	match _kj_combo:
		"Warband":
			var kinds := {}
			for e in standing:
				kinds[e.enemy_kind] = true
			if kinds.size() >= COMBINED_ARMS_KINDS:
				m *= 1.0 + COMBINED_ARMS_PCT
				_kl_fired(body, "Combined Arms", "%s strikes %d%% harder, %d kinds of its warband standing" % [body.unit_name,
					int(round(COMBINED_ARMS_PCT * 100)), kinds.size()])
		"Swarm":
			if _kj_has_role(body, "skirmisher") or _kj_has_role(body, "sniper"):
				m *= 1.0 + PACK_TACTICS_PCT * maxi(standing.size() - 1, 0)
				if standing.size() > 1:
					_kl_fired(body, "Pack Tactics", "%s strikes %d%% harder, %d of its warband beside it" % [body.unit_name,
						int(round(PACK_TACTICS_PCT * 100 * (standing.size() - 1))), standing.size() - 1])
		"Monster Den":
			if not _km_tier3(body) and standing.any(func(e): return _km_tier3(e)):
				m *= 1.0 + ALPHA_PCT
				_kl_fired(body, "Alpha", "%s strikes %d%% harder while a tier %d enemy stands" % [body.unit_name, int(round(ALPHA_PCT * 100)), ALPHA_TIER])
		"Cursed Company":
			if _kj_debuff_count(hero) >= CURSE_DEBUFFS:
				m *= 1.0 + CURSE_PCT
				_kl_fired(body, "Compounding Curse", "%s takes %d%% more, carrying %d of the warband's debuffs" % [hero.unit_name,
					int(round(CURSE_PCT * 100)), _kj_debuff_count(hero)])
		"Poison Volley":
			if _km_ranged(body) and _kj_focus_fire(heroes) == hero:
				m *= 1.0 + FOCUS_FIRE_PCT
				_kl_fired(body, "Focus Fire", "%s takes %d%% more from the ranged units, the most poisoned" % [hero.unit_name,
					int(round(FOCUS_FIRE_PCT * 100))])
	return m


# How much of a hero's blow a body of the warband takes: Hunkered, and the recipe's guards.
func _kj_in_mult(body: BattleUnit) -> float:
	var m := 1.0
	if body.has_status("hunkered"):
		m *= BRACE_TAKEN
	var standing := _kj_standing()
	match _kj_combo:
		"Honor Guard":
			if _kj_has_role(body, "elite") and standing.any(func(e): return e != body and not e.broken and _kj_has_role(e, "bulwark")):
				m *= 1.0 - HONOR_GUARD_CUT
				_kl_fired(body, "Bodyguards", "%s takes %d%% less while a tank of it stands unbroken" % [body.unit_name,
					int(round(HONOR_GUARD_CUT * 100))])
		"Guardian Circle":
			var tanks: int = standing.filter(func(e): return _kj_has_role(e, "bulwark")).size()
			m *= maxf(1.0 - INTERLOCK_CUT * tanks, 0.0)
			if tanks > 0:
				_kl_fired(body, "Interlocked Shields", "%s takes %d%% less, %d tank%s of its warband standing" % [body.unit_name,
					mini(int(round(INTERLOCK_CUT * 100 * tanks)), 100), tanks, "" if tanks == 1 else "s"])
		"Boss Escort":
			if body.is_boss and standing.filter(func(e): return e != body).size() >= RETINUE_ESCORTS:
				m *= 1.0 - RETINUE_CUT
				_kl_fired(body, "Loyal Retinue", "%s takes %d%% less, its escort standing" % [body.unit_name,
					int(round(RETINUE_CUT * 100))])
	return m


# The guard that takes a blow aimed at `target`: a living, pickable body of its warband that is Guarding, not Broken, and has not
# yet taken one this turn, or null (a Break ends the guard as well: `unit.gd`, where the Break is laid).
func _kj_guard_for(target: BattleUnit) -> BattleUnit:
	for e in enemies:
		if e != target and not e.dead and not e.broken and e.has_status("guarding") and _pickable(e) \
				and not _kj_guard_used.has(e):
			return e
	return null


# Static Charge's area copy of a blow: the same blow, striking every hero — and laying the stacks it lays (KS §1).
func _kj_area_copy(ab: Ability) -> Ability:
	return Ability.make({"display_name": ab.display_name, "damage": ab.damage, "pressure": ab.pressure,
		"dmg_type": ab.dmg_type, "anim": ab.anim, "delay": ab.delay, "aoe": true,
		"applies_status": ab.applies_status.duplicate(), "status_chance": ab.status_chance,
		"status_stacks": ab.status_stacks})


func _kj_add_charge(body: BattleUnit, ab: Ability) -> void:
	if _kj_combo != "Lightning Storm" or _kj_charges >= STATIC_CHARGES:
		return
	_kj_charges += 1
	_log("   → Static Charge: %s's %s adds a charge (%d/%d)" % [body.unit_name, ab.display_name, _kj_charges,
		STATIC_CHARGES], "#9cc8f0")
	_kl_float(body, "Static Charge")
	_kj_refresh_combo_row()


# The Rite: a healer's turn moves its count down — or up, when the healer loses the turn (stunned, frozen or Broken); at zero
# every body of the warband heals to full and the count restarts.
func _kj_rite_turn(u: BattleUnit) -> void:
	if _kj_combo != "Ritual" or u == null or u.is_hero or not _kj_has_role(u, "mender"):
		return
	if u.has_status("stunned") or u.has_status("frozen") or u.broken_pending:
		_kj_rite_left += 1
		_log("   → The Rite falters: %s loses its turn (%d to go)" % [u.unit_name, _kj_rite_left], "#c0a0e0")
	else:
		_kj_rite_left -= 1
		if _kj_rite_left <= 0:
			for e in _kj_standing():
				var rt_missing: int = e.max_hp - e.hp
				if rt_missing > 0:
					e.heal_amount(rt_missing)
					e.refresh_bars()
			_kj_rite_left = RITE_TURNS
			_log("The Rite is complete — the warband rises whole", "#c070e0")
			_kl_float(u, "The Rite")
	_kj_refresh_combo_row()


# The combo's row, left of the MALICE row: its name, and The Rite's count or Static Charge's charges; hover for its words.
func _draw_combo_row() -> void:
	if _kj_combo == "" or not KJ_COMBOS.has(_kj_combo):
		return
	if _kj_combo == "Ritual":
		_kj_rite_left = RITE_TURNS
	var right := MALICE_BAR_X + MALICE_BAR_W
	var box := Rect2(right - 124.0 - 4.0 - KJ_COMBO_W, MALICE_HEAD_Y, KJ_COMBO_W, MALICE_HEAD_H)
	if sim:
		return
	var row := Node2D.new()
	add_child(row)
	_kj_combo_label = Label.new()
	_kj_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_kj_combo_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_kj_combo_label.add_theme_font_size_override("font_size", 12)
	_kj_combo_label.add_theme_color_override("font_color", MALICE_COLOR)
	_kj_combo_label.add_theme_stylebox_override("normal", _malice_head_box())
	_kj_combo_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(row, _kj_combo_label, box.position, box.size)
	_kj_combo_hover = Control.new()
	_kj_combo_hover.mouse_filter = Control.MOUSE_FILTER_STOP
	_kj_combo_hover.tooltip_text = String(KJ_COMBOS[_kj_combo][1])
	BattleUnit._put(row, _kj_combo_hover, box.position, box.size)
	_kj_refresh_combo_row()


func _kj_refresh_combo_row() -> void:
	_kl_refresh_passives()
	if _kj_combo_label == null or not is_instance_valid(_kj_combo_label):
		return
	var t := String(KJ_COMBOS[_kj_combo][0])
	if _kj_combo == "Ritual":
		t += " %d" % _kj_rite_left
	elif _kj_combo == "Lightning Storm":
		t += " %d/%d" % [_kj_charges, STATIC_CHARGES]
	_kj_combo_label.text = t


func _kl_has_passive(u: BattleUnit, pid: String) -> bool:
	return u != null and not u.is_hero and u.passives.any(func(p): return String((p as Dictionary).get("id", "")) == pid)


func _kl_fallen(u: BattleUnit) -> int:
	return int(_kl_tribute.get(u, 0))


func _kl_float(u: BattleUnit, pname: String) -> void:
	if u == null or not is_instance_valid(u):
		return
	var key := "%d|%s" % [u.get_instance_id(), pname]
	var f := Engine.get_process_frames()
	if int(_kl_floated.get(key, -1)) == f:
		return
	_kl_floated[key] = f
	u.float_text(pname.to_upper(), KL_PASSIVE_COLOR, false, true)


# Blood in the Water's aim as the blow goes (the designer's *"all enemies attack the target with the weakest health"*): a body's
# blow declared a turn ahead goes at the hero who is weakest NOW — a Singled Out hero first (answer 3) — said as it goes; a blow
# a Feint sent to a fellow of the warband, a support cast and any other recipe's aim pass by unchanged; a hero who fell since the
# declaration is no aim, and the blow goes at the weakest standing.
func _kl_blood_water_aim(u: BattleUnit, ab: Ability, target: BattleUnit, support: bool) -> BattleUnit:
	if _kj_combo != "Rage Company" or u == null or u.is_hero or ab == null or ab.damage <= 0 or support \
			or (target != null and enemies.has(target)):
		return target
	var aim := _kj_aim(u, _hero_side())
	if aim.is_empty():
		return target
	var t: BattleUnit = aim[0]
	if not t.has_status("singled_out"):
		_kl_fired(u, "Blood in the Water", "%s goes for the weakest, %s" % [u.unit_name, t.unit_name])
	return t


func _kl_fired(u: BattleUnit, pname: String, detail: String) -> void:
	_log("   → %s: %s" % [pname, detail], "#e8a0b0")
	_kl_float(u, pname)


# What the recipe's combo shows on one body it works through: [the chip's short words, its hover], or [] for a body it does not.
func _kl_combo_chip(b: BattleUnit, standing: Array) -> Array:
	if _kj_combo == "" or not KJ_COMBOS.has(_kj_combo):
		return []
	var words := String(KJ_COMBOS[_kj_combo][1])
	var now := ""
	match _kj_combo:
		"Warband":
			var kinds := {}
			for e in standing:
				kinds[e.enemy_kind] = true
			now = "+%d%%" % int(round(COMBINED_ARMS_PCT * 100)) if kinds.size() >= COMBINED_ARMS_KINDS else "off"
		"Swarm":
			if not (_kj_has_role(b, "skirmisher") or _kj_has_role(b, "sniper")):
				return []
			now = "+%d%%" % int(round(PACK_TACTICS_PCT * 100 * maxi(standing.size() - 1, 0)))
		"Monster Den":
			if _km_tier3(b):
				return []
			now = "+%d%%" % int(round(ALPHA_PCT * 100)) if standing.any(func(e): return _km_tier3(e)) else "off"
		"Cursed Company":
			now = "+%d%%" % int(round(CURSE_PCT * 100))
		"Honor Guard":
			if not _kj_has_role(b, "elite"):
				return []
			now = "-%d%%" % int(round(HONOR_GUARD_CUT * 100)) if standing.any(func(e): return e != b and not e.broken \
				and _kj_has_role(e, "bulwark")) else "off"
		"Ritual":
			if not _kj_has_role(b, "mender"):
				return []
			now = "%d" % _kj_rite_left
		"Poison Volley":
			if not _km_ranged(b):
				return []
			now = "+%d%%" % int(round(FOCUS_FIRE_PCT * 100))
		"Lightning Storm":
			now = "%d/%d" % [_kj_charges, STATIC_CHARGES]
		"Rage Company":
			now = "aim"
		"Guardian Circle":
			var tanks: int = standing.filter(func(e): return _kj_has_role(e, "bulwark")).size()
			now = "-%d%%" % mini(int(round(INTERLOCK_CUT * 100 * tanks)), 100)
		"Elite Patrol":
			if not _kj_has_role(b, "mender"):
				return []
			now = "+%d%%" % int(round(FIELD_MEDIC_PCT * 100))
		"Boss Escort":
			if not b.is_boss:
				return []
			now = "-%d%%" % int(round(RETINUE_CUT * 100)) if standing.filter(func(e): return e != b).size() >= RETINUE_ESCORTS else "off"
	return [now, "The fight's combo.\n%s\nNow: %s" % [words, now]]


# Every passive's chip, read again off the field: a kind's own, and the recipe's combo.
func _kl_refresh_passives() -> void:
	var standing := _kj_standing()
	for e in enemies:
		var b := e as BattleUnit
		if b.dead:
			continue
		if _kl_has_passive(b, "blood_tribute"):
			var n := _kl_fallen(b)
			var pct := int(round(BLOOD_TRIBUTE_PCT * 100 * n))
			b.set_display_chip("kl_blood_tribute", "Blood Tribute", "+%d%%" % pct, KL_PASSIVE_COLOR,
				"A passive. Each of its warband that falls gives\nits attacks %d%% more damage and Break.\nNow: +%d%% (%d fallen)." % [
				int(round(BLOOD_TRIBUTE_PCT * 100)), pct, n], n)
		var c := _kl_combo_chip(b, standing)
		if c.is_empty():
			b.remove_display_chip("kl_combo")
		else:
			b.set_display_chip("kl_combo", String(KL_COMBO_NAMES.get(_kj_combo, _kj_combo)), String(c[0]), MALICE_COLOR, String(c[1]))


func _cleansable_debuffs(u: BattleUnit) -> Array:
	var out: Array = []
	for s in u.statuses:
		# A GLACIAL HOLD IS NOT CLEANSABLE (Batch AS). §1 says nothing else
		# thaws it, and a Cleansing Rite is very much something else — worse,
		# a battle-long freeze reads as 999 turns remaining, so the rite's
		# longest-first pick would take the hold EVERY time and the indefinite
		# prison would be worth strictly less than the old one-turn freeze
		# against any mender warband. Reported, not hidden: this removes the
		# enemy's only answer to a hold, which is what the hold limit and the
		# boss carve-out are the price for.
		if s.id == "frozen" and _is_held(u):
			continue
		if BattleUnit.DEBUFF_IDS.has(s.id) and not (s.id in ["broken", "bleed"]) \
				and not s.get("sticky", false):
			out.append(s)
	return out


func _dispellable_buffs(u: BattleUnit) -> Array:
	var out: Array = []
	for s in u.statuses:
		if BattleUnit.DEBUFF_IDS.has(s.id) or DISPEL_NEVER.has(s.id):
			continue
		out.append(s)
	return out


# Remaining turns for "longest-remaining" comparisons: battle-long
# statuses (turns < 0 — Permafrost chill, Ruin) outlast everything.
func _turns_left(s: Dictionary) -> int:
	return BattleUnit.status_turns_left(s)


# BATCH HT §1.4 — THE CHILL AN ENEMY MENDER'S RITE READS IN ONE OF ITS CANDIDATES: the
# entry itself when it is Chilled, the Chilled inside it when it is a conjunction that
# carries one (HS §2d: the rite asks for `chilled`, so it finds the ingredient), and {}
# otherwise. The candidates stay a cleanse's (`_cleansable_debuffs`, the top level);
# this is the one read of the rite's that looks inside a composition.
func _rite_chill(s: Dictionary) -> Dictionary:
	if String(s.get("id", "")) == "chilled":
		return s
	if s.has("parts"):
		return BattleUnit._find_in_parts(s, "chilled")
	return {}


# The rite's longest-first rank (Batch V): a candidate carrying a chill ranks BY ITS
# CHILL, exactly as the chill would rank standing bare — so a Glacial Hold's permanent
# pile is the rite's first pick inside a Rupture as it is alone — and anything else by
# its own clock. A composition's own clock is its shorter ingredient's (HS §2e), which
# would rank that permanent chill by the Burn beside it.
func _rite_turns_left(s: Dictionary) -> int:
	var ch := _rite_chill(s)
	return _turns_left(ch if not ch.is_empty() else s)


# BATCH KS §1 — WHETHER THIS FREEZE ENTOMBS: one of the four heroes (a companion takes no turn to lose), frozen by the chill of
# a living enemy whose data carries `entombs`.
func _entombs(target: BattleUnit, src: BattleUnit) -> bool:
	return target != null and target.is_hero and not target.is_companion and src != null and not src.dead \
		and not src.is_hero and src.entombs


# BATCH KS §1 — WHETHER A HERO IS ENTOMBED: its freeze carries the mark `_hold_freeze` laid.
func _is_entombed(b: BattleUnit) -> bool:
	return b != null and not b.dead and b.get_status("frozen").has("entombed_by")


# BATCH KS §1 — THE FALL THAWS THEM: every hero `by` Entombed loses its freeze.
func _thaw_entombed(by: BattleUnit) -> void:
	for b in heroes:
		if _is_entombed(b) and int(b.get_status("frozen")["entombed_by"]) == by.get_instance_id():
			b.remove_status("frozen")
			b.float_text("THAWED", Color(0.65, 0.88, 1.0))
			_log("   → %s falls, and the ice on %s breaks" % [by.unit_name, b.unit_name], "#7cc8f0")


# BATCH KS §1 — THE COLD's AIM: the heroes of `pool` with the most Chilled stacks, or `pool` whole when no hero in it carries one.
func _cold_aim_pool(pool: Array) -> Array:
	var most := 0
	for b in pool:
		if not b.is_companion:
			most = maxi(most, b.status_stacks("chilled"))
	if most <= 0:
		return pool
	return pool.filter(func(b): return not b.is_companion and b.status_stacks("chilled") == most)


# BATCH BR — HOW LIKELY AN ENEMY IS TO LOOK SOMEWHERE ELSE, AND IT IS ONE
# ANSWER RATHER THAN TWO ROLLS. Camouflage (a 2-turn button, 70%) and Ghillie
# Suit (a permanent Survivalist node, 65%) are the same kind of effect from two
# sources, and §2 asked which way they would resolve: they STACK, combined as
# INDEPENDENT chances — 1 - (1-0.65)(1-0.70) = 89.5% for a Survivalist holding
# both — so neither silently overwrites the other and neither sums past 100%.
#
# ONE COMBINED ROLL, not one roll each, so the re-pick site keeps its shape: two
# sequential re-picks would let the second undo the first's choice.
func _evade_chance(u: BattleUnit) -> float:
	if u == null or not u.is_hero or u.is_companion:
		return 0.0
	var miss_me := 1.0
	if u.ghillie > 0:
		miss_me *= 1.0 - 0.01 * u.ghillie
	var camo := u.status_power("camouflage")
	if camo > 0:
		miss_me *= 1.0 - 0.01 * camo
	return 1.0 - miss_me


# Which of the two paid for that re-pick — for the log alone, so a player can
# tell a drafted card from a talent they already owned.
func _evade_source(u: BattleUnit) -> String:
	var has_camo := u.status_power("camouflage") > 0
	if has_camo and u.ghillie > 0:
		return "Camouflage + Enemies Look Past You"
	return "Camouflage" if has_camo else "Enemies Look Past You"


# BATCH KE §1 — ROOTBOUND KNOWN BEFORE A DOOR CALL OUTSIDE THE STRIKE PRINTS OR BOOKS (IA §0.6, IC §1b): the figure cut now,
# by the door's own arithmetic (`BattleUnit.rootbound_landed`), and the door told (`rootbound_precut`), so what the site
# floats, logs and books below is what lands, and the door does not cut it twice. Called on the line above the door call, so
# no other door can spend the mark first. A body that is not Rootbound now gets its figure back untouched.
func _rootbound_precut(victim: BattleUnit, amount: int) -> int:
	if victim == null or amount <= 0:
		return amount
	var landed := victim.rootbound_landed(amount)
	if landed != amount:
		victim.rootbound_precut = true
	return landed


# ══ BATCH KE §1 — ROOTBOUND: THE WITHERED WARDEN's QUESTION (the designer's ruling, *Kill the grove first*) ═════════════
# While any other body of its warband stands, a body whose data carries `rootbound` takes that share less of the damage that
# reaches it; alone, it takes it whole. The cut is the unit's, in its two damage doors; the battle answers whether it holds,
# and draws it.
#
# Does any other body of `u`'s warband stand? Every enemy that is not `u` and not dead — a submerged body stands, and a Raised
# one stands again. Asked at every blow and every tick, so it is never stale. A hero is never Rootbound.
func _rootbound_holds(u: BattleUnit) -> bool:
	if u == null or u.is_hero:
		return false
	return enemies.any(func(o): return o != u and is_instance_valid(o) and not o.dead)


# The chip, re-read off the board: a DISPLAY chip (IG §1), never a status, so nothing dispels, cleanses, purges, ticks or
# counts it. Laid while the grove stands, taken off when the body stands alone, laid again when a body is Raised; its words
# read the figure off the body (HO §0). Called at the spawn's end, at the one way down (`_on_unit_died`) and the one way back
# up (`_on_unit_revived`), and at an Overrun's join (`_overrun_join`, LA) — every door the warband's standing changes through. A change is logged once.
func _sync_rootbound() -> void:
	for e in enemies:
		if not is_instance_valid(e) or e.dead or e.rootbound <= 0.0:
			continue
		var holds: bool = _rootbound_holds(e)
		var shown: bool = e.has_display_chip("rootbound")
		var pct: int = int(round(e.rootbound * 100.0))
		if holds and not shown:
			e.set_display_chip("rootbound", "Rootbound", "-%d%%" % pct, Color(0.55, 0.8, 0.45),
				"While any other of its warband stands,\nit takes %d%% less damage.\nAlone, it takes full damage." % pct)
			_log("%s is Rootbound: while any other of its warband stands, it takes %d%% less damage" % [e.unit_name, pct],
				"#8cc870")
		elif shown and not holds:
			e.remove_display_chip("rootbound")
			_log("%s stands alone — Rootbound falls, and it takes full damage" % e.unit_name, "#8cc870")


# ══ BATCH KR §1 — OVERHEATED: THE ASH-WROUGHT TYRANT's QUESTION (the designer's ruling, *Break the Verdict*) ═════════════
# The chip, read off the declaration at the one funnel every write of one passes (`_refresh_intent_plate`, at its top): a
# DISPLAY chip (IG §1), never a status, so nothing dispels, cleanses, purges, ticks or counts it. Laid the moment a move
# carrying `overheat` is declared, lifted the moment the declaration is re-read on its body's turn, thrown away or replaced;
# its words read the move and the figure off the declaration (HO §0). A change is logged once.
func _sync_overheat(u: BattleUnit) -> void:
	if u == null or not is_instance_valid(u) or u.is_hero:
		return
	var share := 0.0 if u.dead else u.overheat_share()
	var shown: bool = u.has_display_chip("overheated")
	if share > 0.0:
		var pct := int(round(share * 100.0))
		var oh_ab: Ability = u.intent.get("ability")
		u.set_display_chip("overheated", "Overheated", "+%d%%" % pct, Color(1.0, 0.45, 0.2),
			"While %s is declared,\nit takes %d%% more Break damage.\nBreak it to throw the blow away." % [oh_ab.display_name, pct])
		if not shown:
			_log("%s is Overheated: while %s is declared, it takes %d%% more Break damage" % [
				u.unit_name, oh_ab.display_name, pct], "#f08040")
	elif shown:
		u.remove_display_chip("overheated")
		_log("%s is no longer Overheated" % u.unit_name, "#f08040")


# ══ BATCH KT §1 — THE ROYAL EDICT: THE HOLLOW CROWN's QUESTION (the designer's ruling, *Heed the Edict*) ════════════════════
# Whether an Edict stands: any living body whose `edict_standing` is set. The one answer the toll (`_resolve`) and the bot ask.
func _edict_stands() -> bool:
	for e in enemies:
		if is_instance_valid(e) and not e.dead and e.edict_standing:
			return true
	return false


# The Edict to issue now: Royal Edict when it is ready (by the move's turn, `ticks_ahead`) and none of this body's stands;
# nothing otherwise. Asked by `_choose_enemy_action` above the taunt's skip.
func _edict_issue(u: BattleUnit, ticks_ahead := 1) -> Array:
	if u == null or u.is_hero or u.edict_standing:
		return []
	var edict := _find_ready(u, "Royal Edict", ticks_ahead)
	# Under the Long Silence a spent Edict is passed by here (the close-read's L2), so the Crown chooses among its other moves.
	return [edict, u] if edict != null and not u.silenced(edict) else []


# The chip: a DISPLAY chip (IG §1), never a status, so nothing dispels, cleanses, purges, ticks or counts it — its clock is the
# issuer's field. Its words read the figure off `EDICT_PCT`.
func _sync_edict(u: BattleUnit) -> void:
	if u == null or not is_instance_valid(u) or u.is_hero:
		return
	if u.edict_standing and not u.dead:
		var pct := int(round(EDICT_PCT * 100))
		u.set_display_chip("royal_edict", "Royal Edict", "Ed", Color(0.72, 0.62, 0.98),
			"Until its next turn, each ability a hero\nuses, but the basic attack, costs that\nhero %d%% of its maximum health." % [pct])
	elif u.has_display_chip("royal_edict"):
		u.remove_display_chip("royal_edict")


# The Edict ends: at the start of its issuer's next turn (the turn-start block), or with its fall (`_on_unit_died`).
func _edict_lapse(u: BattleUnit, why := "") -> void:
	if u == null or not is_instance_valid(u) or not u.edict_standing:
		return
	u.edict_standing = false
	_sync_edict(u)
	_log("%s's Royal Edict %s" % [u.unit_name, why if why != "" else "lapses"], "#b8a4f0")
