# REFACTOR battle-resolve — ONE OF THE FIVE FILES THE ARMS OF `_resolve_special` WERE MOVED INTO, BY CLASS POOL.
# THE HUNTER's SPECIALS: each arm of `_resolve_special`'s old `match ab.special:` is its own function here, `_special_<name>`,
# reached through `SPECIAL_ARMS` (battle.gd) from `_resolve_special` (battle_cast.gd). Each arm's lines moved unchanged,
# two tabs shallower; a comment that stood between two arms heads the arm it stood above.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; the arms sit above `battle_cast.gd` because five of them
# call what only that file holds (`_corpse_explosion`, `_rally_forward`, `_blood_debt_payer`, `_live_block_chance`,
# `_other_spec_debuff`), and so the five files are one shelf.
extends "res://scripts/battle_specials_cleric.gd"


func _special_quickdraw(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("click", -6.0, 1.3)
	_apply_status(attacker, "quickdraw", 6)
	_message("%s's hands blur!" % attacker.unit_name)
	_log("%s: Quick Draw — +50%% ability speed" % attacker.unit_name, "#70d878")


func _special_tripwire(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("click", -8.0, 0.8)
	# The Whole Forest: the wire never comes up again.
	if attacker.whole_forest > 0:
		_apply_status(attacker, "tripwire", -1)
		_log("%s: Tripwire set — the whole forest is rigged" % \
			attacker.unit_name, "#70d878")
	else:
		_apply_status(attacker, "tripwire", 6)
		_log("%s: Tripwire set" % attacker.unit_name, "#70d878")
	_message("%s rigs the ground" % attacker.unit_name)


func _special_summon(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH HB — THE CARD ITSELF NAMES NO COMPANION: the picker and the bot
	# cast one of its three calls, and `_ability_usable` refuses the card.
	# Resolved directly past that door (a gate's sweep), it summons nothing
	# and says so, rather than reading a companion called "companion".
	var sm_kind := ab.display_name.get_slice(" ", 1).to_lower()
	if not Classes.is_companion_kind(sm_kind):
		push_warning("%s resolved with no companion chosen — nothing is summoned" % ab.display_name)
	else:
		await _do_summon(attacker, sm_kind, target)


func _special_kill_command(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# The order is the beast's own: maul, feast, blinding dive, or the boar's charge (JZ §3).
	# The Pack: BOTH beasts obey; if the prey falls mid-order the
	# rest of the pack turns on the next weakest.
	var kc_beasts: Array = _beasts(attacker)
	if not kc_beasts.is_empty() and target != null and not target.dead:
		_message("%s: KILL COMMAND!" % attacker.unit_name)
		var kc_target: BattleUnit = target
		for comp in kc_beasts:
			if comp.dead:
				continue
			if kc_target == null or not _pickable(kc_target):
				var kc_next := enemies.filter(func(e): return _pickable(e))
				if kc_next.is_empty():
					break
				kc_target = _lowest_hp(kc_next)
			var kc_l: int = int(attacker.loyalty.get(comp.companion_kind, 0))
			var kc_mult := _comp_dmg_mult(comp)
			_log("%s orders %s to savage %s!" % [attacker.unit_name,
				comp.unit_name, kc_target.unit_name], "#e0a050")
			match comp.companion_kind:
				"ursus":
					await _companion_hit(comp, kc_target,
						0.45 * comp.attack * kc_mult, 40)
				"canis":
					var kc_bleed := 10 + 2 * kc_l \
						+ (10 if comp.has_status("bestial") else 0)
					for _bite in 3:
						if kc_target.dead or comp.dead:
							break
						await _companion_hit(comp, kc_target,
							0.18 * comp.attack * kc_mult, 0)
						if not kc_target.dead:
							_add_bleed_with_burst(kc_target, kc_bleed)
					if not comp.dead:
						var kc_heal: int = comp.heal_amount(
							int(comp.max_hp * 0.30))
						comp.float_text("+%d" % kc_heal, Color(0.4, 0.9, 0.45))
						comp.refresh_bars()
						_log("   → %s feasts — heals %d" % [comp.unit_name,
							kc_heal], "#70d878")
				"aguila":
					var kc_second: BattleUnit = second_target
					if kc_second == null or kc_second.dead or kc_second == kc_target:
						var kc_pool := enemies.filter(
							func(e): return _pickable(e) and e != kc_target)
						kc_second = (null if kc_pool.is_empty() \
							else _lowest_hp(kc_pool))
					for kc_t in [kc_target, kc_second]:
						if kc_t == null or kc_t.dead:
							continue
						await _companion_hit(comp, kc_t,
							0.25 * comp.attack * kc_mult, 0, 0.20 * kc_l)
						if not kc_t.dead:
							# BATCH DJ §1 — the EAGLE blinded it, not the
							# hunter who gave the order.
							_apply_status(kc_t, "blind", 3, 0, 0, comp)
				"aper":
					# BATCH JZ §3 — THE BOAR OBEYS WITH AN ORDINARY CHARGE (JY's ruling 5,
					# the designer's): the charge it makes beside the Hunter, through
					# `_companion_strike`, so it counts toward the every-third stun.
					await _companion_strike(comp, kc_target, 1.0, false)
			# A perfect order deepens the bond.
			if is_perfect:
				_gain_loyalty(attacker, comp.companion_kind)


func _special_snare_trap(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	if target != null and not target.dead:
		var sn_i := heroes.find(attacker)
		# BATCH HV §2 — THE SNARE IS A TRAP SLOT, SO DOWNWIND LEAVES IT ALONE (ruled): a copy
		# carried his seat, counted against `trap_count`, and could refuse his next trap.
		_carry_withheld = true
		_apply_status(target, "snared", -1, sn_i, 0, attacker)
		_carry_withheld = false
		# BATCH CR §1 — THE `perfect` STAMP IS GONE. It was the PERFECT's
		# clause (the spring's Stun holding an unbroken boss); CN took the
		# bar off this card, so the stamp became unconditional and boss
		# immunity to hard control silently ceased to exist. The gate is
		# the Broken check in `_apply_status` now, reached by the spring
		# simply not forcing — see `_spring_trap`.
		_sfx("click", -8.0, 0.8)
		_message("%s rigs a snare under %s" % [attacker.unit_name,
			target.unit_name])
		_log("%s: Snare Trap set beneath %s" % [attacker.unit_name,
			target.unit_name], "#c8a860")
		_hit_and_run(attacker)


func _special_deadfall(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH BD — ONE CAST PLACES ONE HAZARD WITH FOUR CHARGES (three until
	# BATCH CN §3 folded the perfect rig's extra spring into the base; the
	# card no longer runs a check). It SETS rather than adds: two
	# deadfalls are not a thing, and the trap cap refuses a second cast
	# while one holds charges — which is this ability's answer to CL §5's
	# "what does a second cast do". THE PERFECT NEVER NAMED A VICTIM —
	# that clause is what made this a copy of Snare Trap, and it went with
	# the `deadfall_aims` array it used to write to.
	attacker.deadfall_armed = DEADFALL_CHARGES + 1
	attacker.deadfall_dormant = 0
	_stamp_deadfall_chip(attacker)
	_stat("deadfall_casts")
	_sfx("click", -8.0, 0.7)
	_message("%s arms a deadfall in the path..." % attacker.unit_name)
	_log("%s: Deadfall armed — %d springs, and it holds a trap slot until spent" % [
		attacker.unit_name, attacker.deadfall_armed], "#c8a860")


# BATCH LV — TAR PIT: a trap in the path, sprung by the next enemy to act (`_tar_pit_tick`). It holds a trap slot as a snare or a
# deadfall does, so a second cast waits until it has sprung.
func _special_tar_pit(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	attacker.tar_pit_armed = true
	_stamp_tar_pit_chip(attacker)
	_sfx("click", -8.0, 0.6)
	_message("%s lays a tar pit in the path..." % attacker.unit_name)
	_log("%s: %s laid — the next enemy to act springs it" % [attacker.unit_name, ab.display_name], "#c8a860")


func _special_twin_hunt(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the two bodies acting deliberately, where the rest of his
	# kit has the beast on its own clock.
	if target != null and not target.dead:
		# BATCH BX §3 — THE DEEPEST BOND, not `beasts[0]`. Under The Pack
		# this is an ORDERED action and BV's rule says an ordered action
		# goes to ONE companion; list order picked the earlier summon
		# rather than the better bond, which is Savage Sweep's rule
		# pointed the wrong way. `_deepest_bond` is now the one answer to
		# "which companion", shared by both cards.
		var th_b: BattleUnit = _deepest_bond(attacker)
		_message("%s and the pack strike as one!" % attacker.unit_name)
		_log("%s: Twin Hunt — hunter and companion strike together" % \
			attacker.unit_name, "#e0a050")
		var th_raw := 0.01 * ab.damage * attacker.attack * mult \
			* randf_range(0.9, 1.1)
		th_raw = _special_raw(attacker, ab, target, th_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
		var th_final := maxi(int(round(th_raw
			* (1.0 - _blow_armor(attacker, ab, target)))), 1)
		th_final = _rootbound_precut(target, th_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var th_pr := _special_bd(attacker, ab, target, ab.pressure)
		var th_hit: Dictionary = target.take_hit(th_final, th_pr)
		_stat("dmg_hero_" + attacker.unit_name, th_final)
		_stat_bd(attacker, th_pr)
		await _special_landed(attacker, ab, target, th_hit, th_pr)
		target.float_text("%d" % th_final, Color(0.95, 0.85, 0.5))
		if th_hit.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % target.unit_name)
			_log("† %s dies" % target.unit_name, "#e05050")
			_on_enemy_death(target)
		elif th_b != null:
			# The COMPANION's blow is the one that can pay: the free cast
			# is owed only when IT lands the kill, which is what makes the
			# ability about the partnership rather than about a bigger
			# number. It goes through `_companion_hit`, so Loyalty, the
			# boon curve and every companion rider apply as usual.
			var th_pct := TWIN_HUNT_COMPANION_PERFECT_PCT if is_perfect else TWIN_HUNT_COMPANION_PCT
			await _companion_hit(th_b, target,
				th_pct * attacker.attack * _bestial_dmg_mult(th_b), 0)
			# The kill hook is NOT called here: `_companion_hit` books the
			# death and runs `_on_enemy_death` when its blow lands the kill,
			# so a second call would pay every kill hook twice
			# (test_batch_bx §3 counts it).
			if target.dead:
				attacker.free_ability += 1
				_log("   → Twin Hunt: %s made the kill — the hunter's next ability is free" % \
					th_b.unit_name, "#e0a050")


func _special_call_wilds(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: rotation without the tax.
	#
	# THE BRIEF'S PREMISE WAS STALE AND THIS IS THE CORRECTED ABILITY,
	# reported rather than quietly reinterpreted. §5 says a swap loses
	# Loyalty and that the loss is why BJ measured swaps at 0.05 per
	# trash battle. IT DOES NOT: Loyalty lives on the HUNTER's own dict
	# (`hunter.loyalty[kind]`) and is written in exactly four places,
	# none of which is a swap — only a beast's DEATH breaks the meter
	# (`_on_beast_death`) and only Primal Surge spends it. What a swap
	# actually costs is a TURN and the shared 3-turn Swap cooldown, so
	# that is what this ability refuses. The Loyalty half is kept as an
	# explicit guarantee rather than dropped, because it is what the
	# card promises and a later batch could make it false.
	var cw_here := {}
	for cw_b in _beasts(attacker):
		cw_here[cw_b.companion_kind] = true
	var cw_pick := ""
	var cw_best := -1
	for cw_kind in ["ursus", "canis", "aguila"]:
		if cw_here.has(cw_kind):
			continue
		var cw_l: int = int(attacker.loyalty.get(cw_kind, 0))
		if cw_l > cw_best:
			cw_best = cw_l
			cw_pick = cw_kind
	if cw_pick == "":
		_log("%s: Call the Wilds — the whole pack already stands" % \
			attacker.unit_name, "#909090")
	else:
		var cw_before: int = int(attacker.loyalty.get(cw_pick, 0))
		_message("%s whistles the pack round" % attacker.unit_name)
		await _do_summon(attacker, cw_pick)
		# NO SWAP TAX: the shared cooldown `_do_summon` just started is
		# erased, and the arriving beast's Loyalty is asserted whole.
		attacker.cooldowns.erase("Swap Companion")
		attacker.loyalty[cw_pick] = maxi(
			int(attacker.loyalty.get(cw_pick, 0)), cw_before)
		_log("%s: Call the Wilds — %s answers at %d Loyalty, and the swap costs no cooldown" % [
			attacker.unit_name, cw_pick.capitalize(),
			int(attacker.loyalty.get(cw_pick, 0))], "#e0a050")
		var cw_new: Array = _beasts(attacker).filter(
			func(b): return b.companion_kind == cw_pick)
		var cw_foes := enemies.filter(func(e): return _pickable(e))
		if not cw_new.is_empty() and not cw_foes.is_empty():
			var cw_mark: BattleUnit = _lowest_hp(cw_foes)
			await _companion_strike(cw_new[0], cw_mark, 1.0, false)
			if is_perfect and not cw_mark.dead:
				_log("   → Perfect: it strikes again on arrival", "#70d878")
				await _companion_strike(cw_new[0], cw_mark, 1.0, false)


func _special_quarrys_mark(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: patience that accelerates. ONE MARK AT A TIME, cleared off
	# the field first. It deliberately does NOT protect Focus on the
	# marked enemy's death — Overkill already does that, and an ability
	# duplicating a row-7 talent is the Deadfall fault (Batch BD).
	if target != null and not target.dead:
		for foe3 in enemies:
			foe3.remove_status("quarry")
		_apply_status(target, "quarry", -1, 0, 0, attacker)
		_gain_focus(attacker, 20)
		_sfx("click", -8.0, 1.2)
		_message("%s names %s the quarry" % [attacker.unit_name,
			target.unit_name])
		_log("%s: Quarry's Mark — Focus gained from %s is DOUBLED, and the mark pays 20 Focus now" % [
			attacker.unit_name, target.unit_name], "#a0d060")


func _special_choking_smoke(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: an affliction his kit does not otherwise have. BLIND IS AN
	# EXISTING STATUS at +50% miss — §5 says to use it, not to author a
	# new one, and `_miss_chance` adds that 50 as flat percentage POINTS
	# on top of the base 5 (and Dazed's 20), never as a multiplier.
	# Priced honestly: AoE attacks roll no miss at all, so this blanks
	# single-target blows only.
	#
	# BATCH DH §1 — THE SMOKE ALSO BURNS, and this is the batch's first
	# CROSS-SPEC clause: one line, two couplings, both NAMED on the card
	# (§0's rule — a synergy the draft screen cannot see is a
	# coincidence). It widens HIS OWN Trapper breadth, because `burn` is
	# in `DEBUFF_IDS` and `_status_count` reads that curated list; and it
	# ARMS THE PYROMANCER'S Ember Debt and Funeral Pyre, which consume
	# Burn and have never had a second applier in the party.
	#
	# IT GOES THROUGH `_apply_status` WITH `attacker` AS SRC, which is
	# load-bearing twice over: the burn branch in `add_status` EXTENDS a
	# running fire rather than replacing it, and passing src is what lets
	# a Pyromancer's Emberkeep see this fire at all (§2's clause reads
	# the same door). The tick comes from `_dot_tick` so the smoke burns
	# at the SURVIVALIST'S Attack, not at a literal.
	var cs_turns := CHOKING_SMOKE_TURNS
	var cs_burn := 2
	var cs_hit := 0
	var cs_lit := 0
	for foe4 in enemies:
		if not _pickable(foe4):
			continue
		_apply_status(foe4, "blind", cs_turns, 0, 0, attacker)
		if foe4.has_status("blind"):
			cs_hit += 1
		_apply_status(foe4, "burn", cs_burn, 0,
			_dot_tick("burn", attacker), attacker)
		if foe4.has_status("burn"):
			cs_lit += 1
	_sfx("bomb", -9.0, 0.7)
	_message("%s fouls the air" % attacker.unit_name)
	_log("%s: Choking Smoke — %d %s Blinded for %s, and %d set Burning for %s" % [
		attacker.unit_name, cs_hit,
		"enemy" if cs_hit == 1 else "enemies", _laid_words(attacker, cs_turns),
		cs_lit, _laid_words(attacker, cs_burn)], "#8fa070")


func _special_snare_line(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the traps stop waiting. It fills NO trap slot and spends no
	# placed trap — it is its own line, and that is stated on the card
	# so a player never wonders where their deadfall went. The spring
	# itself goes through `_spring_trap`, so Bone Breaker, Cruel
	# Devices, Quick Rigging and Caught Fast all pay per spring exactly
	# as they do on a snare.
	var sl_turns := SNARE_LINE_TURNS
	var sl_idx := heroes.find(attacker)
	var sl_hit := 0
	for foe5 in enemies:
		if not _pickable(foe5):
			continue
		_apply_status(foe5, "snare_line", sl_turns, sl_idx, 0, attacker)
		sl_hit += 1
	_sfx("click", -8.0, 0.6)
	_message("%s runs a line across the field" % attacker.unit_name)
	_log("%s: Snare Line — %d %s will spring a trap on acting, and the line holds %s" % [
		attacker.unit_name, sl_hit, "enemy" if sl_hit == 1 else "enemies", _laid_words(attacker, sl_turns)], "#c8a860")


# ====== BATCH BR: THE HUNTER AND WARRIOR CLASS-WIDE TWELVE ======
# EIGHT OF THE TWELVE RESOLVE HERE. Aimed Volley, Charge and Cleave are
# ordinary attacks and need no case at all — which is again the shape of
# a class pool: half of it is tools, and the tools are what needs code.
func _special_field_dressing(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the ONLY self-heal a Hunter can get. The cleanse rides
	# `dispel_one_debuff` — the existing On the Mend door — rather than a
	# second walk of the status list, so "one harmful effect" means
	# exactly what it already means everywhere else in the game (Broken
	# excluded; it is a meter state, not a dispellable status).
	var fd_pct := FIELD_DRESSING_PERFECT_PCT if is_perfect else FIELD_DRESSING_PCT
	var fd_healed := attacker.heal_amount(
		maxi(int(round(attacker.max_hp * fd_pct)), 1))
	var fd_shed := attacker.dispel_one_debuff()
	attacker.refresh_bars()
	_stat_heal(attacker, fd_healed, attacker)
	_sfx("heal", -9.0, 1.0)
	attacker.float_text("+%d" % fd_healed, Color(0.4, 0.9, 0.45))
	_message("%s binds the wound" % attacker.unit_name)
	_log("%s: Field Dressing — heals %d (%d%% of maximum)%s%s" % [
		attacker.unit_name, fd_healed, int(round(fd_pct * 100)),
		(" and shakes off %s" % fd_shed) if fd_shed != "" \
			else " (nothing to shake off)",
		" [PERFECT]" if is_perfect else ""], "#70d878")


func _special_camouflage(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: buying TIME rather than soaking damage. The percentage lives
	# in the status's POWER so the chip and `_evade_chance` read ONE
	# number, and the clock is the point — this is the temporary half of
	# a permanent talent, not a copy of it.
	var cm_turns := CAMOUFLAGE_TURNS
	_apply_status(attacker, "camouflage", cm_turns, CAMOUFLAGE_PCT)
	attacker.update_status("camouflage", "-%d%%" % CAMOUFLAGE_PCT,
		String(STATUS_INFO["camouflage"][3]), CAMOUFLAGE_PCT)
	_sfx("parry", -9.0, 0.8)
	attacker.float_text("CAMOUFLAGE", Color(0.55, 0.72, 0.50))
	_message("%s goes to ground" % attacker.unit_name)
	_log("%s: Camouflage — enemies are %d%% less likely to aim at him for %s" % [
		attacker.unit_name, CAMOUFLAGE_PCT, _laid_words(attacker, cm_turns)], "#70d878")


func _special_bola(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: two afflictions on one card and NOTHING ELSE — no damage, no
	# Break, no third status. Both ride the EXISTING appliers, so
	# Trapper's breadth term, every cleanse and every chip already
	# understand them.
	if target != null and not target.dead:
		var bl_turns := BOLA_TURNS
		_apply_status(target, "slow", bl_turns, 0, 0, attacker)
		_apply_status(target, "cripple", bl_turns, 0, 0, attacker)
		_sfx("hit", -6.0, 0.8)
		target.float_text("BOLA", Color(0.75, 0.65, 0.30))
		_message("%s tangles %s!" % [attacker.unit_name, target.unit_name])
		_log("%s: Bola — %s is Slowed AND Crippled (%s)" % [
			attacker.unit_name, target.unit_name, _laid_words(target, bl_turns)], "#d8b880")


func _special_hunters_mark(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: focus fire made explicit — the only party-wide amplifier the
	# class has. ONE MARK AT A TIME, cleared off the field first, so the
	# card never becomes "mark everything".
	#
	# THE MARK IS ON THE ENEMY AND CARRIES NO OWNER, and that is the
	# whole distinction from the Beastmaster's `hunt_mark` — that one
	# stamps the hunter's index and pays HIM and his beast 25% plus
	# Mana; this one pays EVERYONE 15% and nothing else. Anything on the
	# hero side that strikes this enemy reads it.
	if target != null and not target.dead:
		for hm_e in enemies:
			if hm_e != target and hm_e.has_status("party_mark"):
				hm_e.remove_status("party_mark")
		var hm_turns := HUNTERS_MARK_TURNS
		_apply_status(target, "party_mark", hm_turns, PARTY_MARK_PCT,
			0, attacker)
		_sfx("crit", -8.0, 1.15)
		target.float_text("MARKED", Color(0.85, 0.60, 0.30))
		_message("%s calls %s out!" % [attacker.unit_name, target.unit_name])
		_log("%s: Hunter's Mark — every ally deals %d%% more damage to %s (%s)" % [
			attacker.unit_name, PARTY_MARK_PCT, target.unit_name,
			_laid_words(target, hm_turns)], "#e0a050")


func _special_arcane_arrows(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: a charge BANK, which the class has never had. BATTLE-LONG
	# (-1 turns) is what makes "banked, not timed" TRUE — the Mirror
	# Image precedent, and the reason the count lives in the status's
	# power rather than in a field of its own.
	#
	# RE-CASTING TAKES THE HIGHER COUNT rather than adding, exactly as
	# Mirror Image does: the card promises `ARCANE_ARROW_CHARGES`, and
	# stacking two casts to double it would make the answer to "how do I
	# hit harder" a second copy of the same button.
	var aa_n: int = maxi(ARCANE_ARROW_CHARGES,
		attacker.status_power("arrows"))
	_apply_status(attacker, "arrows", -1, aa_n)
	_stamp_arrows_chip(attacker, aa_n)
	_sfx("crit", -9.0, 1.25)
	attacker.float_text("ARCANE ARROWS", Color(0.72, 0.62, 0.95))
	_message("%s quenches his arrows in raw magic" % attacker.unit_name)
	_log("%s: Arcane Arrows — %d charges banked; each HIT also strikes a second enemy for half damage" % [
		attacker.unit_name, aa_n], "#70d878")


# ========== BATCH CH: THE HUNTER NINE ==========
#
# LAST HOWL — ARMED, NOT TIMED. It stands for the rest of the battle, so
# the status carries -1 turns and the RATE lives on the unit rather than
# on the status power: `_on_beast_death` is the one site that reads it,
# and that site is reached long after the cast is over.
func _special_last_howl(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	attacker.last_howl = LAST_HOWL_PCT_PER_STACK
	_apply_status(attacker, "last_howl", -1, attacker.last_howl)
	_sfx("heal", -9.0, 0.7)
	_message("%s swears the last howl" % attacker.unit_name)
	_log("%s: Last Howl — for the rest of the battle a fallen companion pays him +%d%% strike damage per stack of Loyalty it held" % [
		attacker.unit_name, attacker.last_howl], "#e0a050")


# SUCCESSION — the share rides the STATUS POWER (the Alms / Breaking
# Darkness pattern), so `_do_summon` reads one number from one place and
# a hunter who dies does not take the window with him.
func _special_succession(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	var sc_turns := SUCCESSION_TURNS
	_apply_status(attacker, "succession", sc_turns, SUCCESSION_SHARE)
	_sfx("heal", -9.0, 0.7)
	_message("%s prepares the handover" % attacker.unit_name)
	_log("%s: Succession — for %s a swapped-in companion arrives holding %d%% of the outgoing bond" % [
		attacker.unit_name, _laid_words(attacker, sc_turns), SUCCESSION_SHARE], "#e0a050")


# UNLEASH — ONE companion, and `_deepest_bond` is the ONE implementation
# of which one (BX §3: an ORDERED action goes to a single companion; the
# passive strike-alongside goes to all of them). Under The Pack that is
# the deeper bond, which is also the bigger meter — the right read for a
# card whose whole subject is the meter.
func _special_unleash(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	var ul_beast: BattleUnit = _deepest_bond(attacker)
	if ul_beast == null:
		_log("%s: Unleash finds no companion to loose" % attacker.unit_name,
			"#909090")
	else:
		var ul_kind: String = ul_beast.companion_kind
		var ul_stacks: int = int(attacker.loyalty.get(ul_kind, 0))
		if ul_stacks <= 0:
			_log("%s: Unleash — %s has no bond to spend" % [
				attacker.unit_name, ul_beast.unit_name], "#909090")
		else:
			var ul_tgt: BattleUnit = target
			if ul_tgt == null or ul_tgt.dead or ul_tgt.is_hero:
				ul_tgt = _lowest_hp(enemies.filter(
					func(e): return _pickable(e)))
			if ul_tgt == null:
				_log("%s: Unleash finds nothing to loose it at" % \
					attacker.unit_name, "#909090")
			else:
				# THE STACK COUNT IS CAPTURED BEFORE THE METER IS EMPTIED
				# AND THE ORDER OF THE TWO IS THEREFORE FREE — checked at
				# the site rather than assumed. `_companion_hit` reads
				# `companion_power`, the crit roll, both marks, Necrosis,
				# resists and armor, and NOT Loyalty: `_comp_dmg_mult` is
				# applied by its CALLERS. So this cannot pay itself twice
				# the way Detonation's Overburn read once could, and
				# Primal Surge spending after its own blow is correct for
				# the same reason. Emptying first is simply the honest
				# order to log it in.
				var ul_pct := UNLEASH_PERFECT_PCT_PER_STACK if is_perfect else UNLEASH_PCT_PER_STACK
				attacker.loyalty[ul_kind] = 0
				_stamp_loyalty_chip(attacker, ul_beast)
				_log("%s: Unleash — %s spends its whole bond (%d)%s" % [
					attacker.unit_name, ul_beast.unit_name, ul_stacks,
					" [PERFECT]" if is_perfect else ""], "#e0a050")
				await _companion_hit(ul_beast, ul_tgt,
					ul_pct * ul_stacks * attacker.attack
					* _bestial_dmg_mult(ul_beast), UNLEASH_BREAK)
				attacker.refresh_bars()


# REACQUIRE — ONE mark at a time (Hunter's Mark's rule and Quarry's
# Mark's). The bank is cleared with the old mark: it is the Focus set
# aside FOR THAT ENEMY, and carrying it onto a new name would hand him a
# second meter he never earned.
func _special_reacquire(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	if target == null or target.dead:
		_log("%s: Reacquire finds nobody to name" % attacker.unit_name,
			"#909090")
	else:
		for rq_old in enemies:
			if rq_old.has_status("reacquire"):
				rq_old.remove_status("reacquire")
		attacker.reacquire_bank = 0
		_apply_status(target, "reacquire", -1, 0, 0, attacker)
		_sfx("break", -9.0, 0.6)
		_message("%s names %s" % [attacker.unit_name, target.unit_name])
		_log("%s: Reacquire — %s is the named quarry for the rest of the battle; leaving it BANKS his Focus instead of clearing it" % [
			attacker.unit_name, target.unit_name], "#e0a050")
		# THE PERFECT PAYS THE MARK ITSELF. `_gain_focus` refuses a unit
		# without the meter, so the smoke artefact (every card handed to
		# every hero) correctly pays a Devout nothing rather than writing
		# a second resource onto a body that has none.
		_gain_focus(attacker, 25)
		_log("   → Reacquire: naming the mark is worth 25 Focus at once",
			"#e0a050")


# FAULT LINE — the BD rides the status power so the read site needs no
# field, and the THRESHOLD is never stored: `focus_convert()` is read
# live at the strike, because Deep Focus moves it.
func _special_fault_line(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	var fl_turns := FAULT_LINE_TURNS
	_apply_status(attacker, "fault_line", fl_turns, FAULT_LINE_BD)
	_sfx("break", -9.0, 0.6)
	_message("%s reads the fault" % attacker.unit_name)
	_log("%s: Fault Line — for %s every attack he lands above %d Focus also deals %d Break damage" % [
		attacker.unit_name, _laid_words(attacker, fl_turns), attacker.focus_convert(),
		FAULT_LINE_BD], "#e0a050")


# STALKING HORSE — the CYCLE INDEX IS NOT RESET HERE. A re-cast inside a
# standing window would otherwise restart at Poison and hand the same
# attacker the same affliction twice, which is precisely the breadth the
# card exists to build. It resets at battle start with every other field.
func _special_stalking_horse(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	var sh_turns := STALKING_HORSE_TURNS
	_apply_status(attacker, "stalking_horse", sh_turns, STALKING_PULL)
	_sfx("heal", -9.0, 0.7)
	_message("%s plays the stalking horse" % attacker.unit_name)
	_log("%s: Stalking Horse — for %s enemies are drawn to him, and each attacker takes a DIFFERENT affliction" % [
		attacker.unit_name, _laid_words(attacker, sh_turns)], "#70d878")


func _special_downwind(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	var dw_turns := DOWNWIND_TURNS
	_apply_status(attacker, "downwind", dw_turns)
	_sfx("heal", -9.0, 0.7)
	_message("%s puts the field downwind" % attacker.unit_name)
	_log("%s: Downwind — for %s every harmful effect any hero lands is copied onto a second enemy (never a snare, nor Vendetta's lock, nor a Frostbind)" % [
		attacker.unit_name, _laid_words(attacker, dw_turns)], "#70d878")


# CULL — HARVEST'S YIELD, THE FIELD'S DAMAGE. It shares `_harvest_yield`
# with Harvest so the two can never disagree about what a sticky poison
# is worth, and it MEASURES the purge rather than predicting it (BA §7's
# repair, inherited rather than re-derived).
func _special_cull(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	if target == null or target.dead:
		_log("%s: Cull finds nobody to reap" % attacker.unit_name, "#909090")
	elif _harvest_yield(target) <= 0:
		_log("%s: Cull — nothing on %s to reap" % [attacker.unit_name,
			target.unit_name], "#909090")
	else:
		var cu_before := _status_count(target)
		# BATCH FK — THE RUNE OF THE FULL BOARD. The bill is drawn and
		# the purge is refused: he is paid for the whole board and the
		# board is still standing, which is what makes the rune worth a
		# slot to a Trapper — every affliction Cull would have taken
		# keeps paying his +8% breadth term on the very next strike.
		#
		# **THE BILL MUST BE COUNTED, NOT MEASURED, AND THIS IS THE HALF
		# THAT WOULD HAVE SHIPPED INERT.** The unruned cast reads
		# before-minus-after, which is zero when nothing was removed —
		# so refusing the purge and leaving that arithmetic alone gives
		# `cu_n = 0` and a rune that logs, reads as working and deals
		# nothing. `_harvest_yield` is the count a purge WOULD take
		# (non-sticky, non-broken `DEBUFF_IDS`) and it is already the
		# gate three lines up, so the runed branch bills exactly what the
		# unruned one bills and not one status more: sticky poison and
		# the marks survive a purge and are excluded from both readings.
		var cu_n: int = 0
		if attacker.rune_full_board > 0:
			cu_n = _harvest_yield(target)
			_log("   → Rune: the Full Board — the bill is drawn and the board is left standing",
				"#70d878")
		else:
			target.purge_debuffs()
			cu_n = maxi(cu_before - _status_count(target), 0)
		var cu_pct := CULL_PERFECT_PCT if is_perfect else CULL_PCT
		_message("%s culls the field!" % attacker.unit_name)
		_log("%s: Cull — %d afflictions consumed from %s, and every enemy pays for them%s" % [
			attacker.unit_name, cu_n, target.unit_name,
			" [PERFECT]" if is_perfect else ""], "#70d878")
		_sfx("crit", -6.0, 0.7)
		for cu_e in enemies.duplicate():
			if not _pickable(cu_e):
				continue
			var cu_raw := cu_pct * attacker.attack * cu_n \
				* randf_range(0.9, 1.1)
			cu_raw = _special_raw(attacker, ab, cu_e, cu_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
			cu_raw *= 1.0 - _blow_resist(attacker, cu_e, "nature")
			var cu_final: int = maxi(int(round(cu_raw \
				* (1.0 - _blow_armor(attacker, ab, cu_e)))), 1)
			cu_final = _rootbound_precut(cu_e, cu_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
			var cu_res: Dictionary = cu_e.take_hit(cu_final, 0)
			cu_e.float_text("%d Cull" % cu_final, Color(0.45, 0.8, 0.3))
			_stat("dmg_hero_" + attacker.unit_name, cu_final)
			await _special_landed(attacker, ab, cu_e, cu_res, 0)
			if cu_res.died:
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % cu_e.unit_name)
				_log("† %s dies" % cu_e.unit_name, "#e05050")
				_on_enemy_death(cu_e)


# ========== BATCH DS: THE HUNTER SIX, THE FIVE THAT ARE PURE EFFECT ==========
# HEADS DOWN carries no `special` and is not here — it is an ordinary
# attack with a status rider, so it keys on `display_name` beside
# Crossfire's and keeps the whole pipeline. See `Classes.draft_ability`.
#
# FOUR OF THE FIVE WRITE TO THE CASTER AND NOBODY ELSE, which is why
# those four are in `RECAST_SELF_ONLY`. `bring_it_down` is the one that
# is NOT: it stamps every living hero, which is WARCRY'S shape and the
# project's one implementation of "this unit deals N% more damage" —
# read off each wearer's own status power at the strike site, so the
# class card and this one compose additively instead of one winning.
func _special_bear_brunt(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# A PLACED GUARD, BATTLE-LONG (-1), SPENT BY `_on_brunt_guard`.
	# Bloodbond's shape pointed the other way, and the two are meant to
	# read as a pair on the draft screen.
	#
	# IT IS APPLIED WHETHER OR NOT A COMPANION STANDS, exactly as
	# Bloodbond is — the guard is placed on the BOND, and a beast
	# summoned after the cast can still answer it. The log says so when
	# nothing is standing, because a guard that quietly does nothing
	# reads as an ability that does not work.
	var bb2_pct: int = BRUNT_SHARE
	var bb2_info: Array = STATUS_INFO["bear_brunt"]
	attacker.add_status("bear_brunt", bb2_info[0], bb2_info[1],
		bb2_info[2], -1,
		"The companion stands in front: the\nnext blow that would fell the hunter is\nrefused, and his deepest bond takes\n%d%% of it instead. It waits until it\nis needed — and it can kill the bond." % bb2_pct,
		bb2_pct)
	_sfx("heal", -8.0, 0.7)
	_message("%s puts the companion in front" % attacker.unit_name)
	_log("%s: Bear the Brunt — the next killing blow against him is refused; his deepest bond takes %d%% of it, and it waits until it is needed" % [
		attacker.unit_name, bb2_pct], "#e0a050")
	if _deepest_bond(attacker) == null:
		_log("   → no companion stands yet — the guard is placed on the BOND and waits for one",
			"#909090")


func _special_bring_it_down(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# THE NUMBER IS SNAPSHOT AT CAST AND THE CARD SAYS SO. Reading
	# Loyalty live at every strike would make a party-wide multiplier
	# wobble on the beast's own bookkeeping mid-window, and it would let
	# a swap silently rewrite a buff four heroes are already fighting
	# under. Snapshotting also makes the recast meaningful, which is why
	# this is the one DS card NOT in `RECAST_GATED`: cast again on a
	# deeper bond and it really does buy a bigger number.
	var bid_cap: int = BRING_IT_DOWN_CAP
	var bid_beast: BattleUnit = _deepest_bond(attacker)
	var bid_stacks := 0
	if bid_beast != null:
		bid_stacks = int(attacker.loyalty.get(bid_beast.companion_kind, 0))
	var bid_pct: int = mini(bid_stacks * BRING_IT_DOWN_PER, bid_cap)
	if bid_pct <= 0:
		_log("%s: Bring It Down — no bond deep enough to call on, so the horn buys nothing" % \
			attacker.unit_name, "#909090")
	else:
		# STAMPED ON EVERY LIVING HERO, WARCRY'S SHAPE EXACTLY — the
		# `heroes` walk rather than `_hero_side()`, so the beast that
		# earned the Loyalty does not also collect on it. It is one of
		# five party-wide effects that would otherwise reach a fifth
		# body in a Beastmaster party, and this one deliberately does
		# not: the card says EVERY HERO.
		var bid_turns := BRING_IT_DOWN_TURNS
		var bid_n := 0
		for bid_h in heroes:
			if bid_h.dead:
				continue
			bid_n += 1
			_apply_status(bid_h, "bring_it_down", bid_turns, bid_pct)
			bid_h.update_status("bring_it_down", "+%d%%" % bid_pct,
				String(STATUS_INFO["bring_it_down"][3]), bid_pct)
		_sfx("crit", -7.0, 0.8)
		attacker.float_text("BRING IT DOWN", Color(0.85, 0.72, 0.35), true)
		_message("%s calls the kill!" % attacker.unit_name)
		_log("%s: Bring It Down — %d Loyalty on %s, so %d %s deal +%d%% for %s" % [
			attacker.unit_name, bid_stacks, bid_beast.unit_name, bid_n,
			"hero" if bid_n == 1 else "heroes", bid_pct, _laid_words(attacker, bid_turns)],
			"#e0c060")


func _special_dug_in(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# THE CAP RIDES THE STATUS, THE DIVISOR IS THE CONSTANT. The cut
	# itself is computed at the blow off the Focus standing THEN — see
	# the raw-damage block — so there is exactly one number stored and
	# it is the one the chip prints.
	var di_cap: int = DUG_IN_CAP
	var di_turns := DUG_IN_TURNS
	_apply_status(attacker, "dug_in", di_turns, di_cap)
	_sfx("heal", -9.0, 0.7)
	_message("%s sets his feet" % attacker.unit_name)
	_log("%s: Dug In — for %s he takes a quarter of his standing Focus less damage, up to %d%%" % [
		attacker.unit_name, _laid_words(attacker, di_turns), di_cap], "#8ab0d8")


func _special_thick_hide(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# THE PER-AFFLICTION RATE RIDES THE STATUS AND THE CAP IS THE
	# CONSTANT — the mirror of Dug In above, and deliberately so: there
	# the perfect buys a higher ceiling, here it buys REACHING the same
	# ceiling on a narrower board (four afflictions instead of five).
	var th2_per: int = THICK_HIDE_PER
	var th2_turns := THICK_HIDE_TURNS
	_apply_status(attacker, "thick_hide", th2_turns, th2_per)
	_sfx("heal", -9.0, 0.7)
	_message("%s toughens against the work" % attacker.unit_name)
	_log("%s: Thick Hide — for %s he takes %d%% less damage per DIFFERENT affliction on his attacker, up to %d%%" % [
		attacker.unit_name, _laid_words(attacker, th2_turns), th2_per, THICK_HIDE_CAP],
		"#90b878")


func _special_salve(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# THE HEAL IS A TURN-START TICK, NOT A DoT HOOK, and that is the
	# whole reason this card is one read site rather than a hook in
	# every affliction's tick: it asks the board ONE question, at the
	# same place the rest of his turn-start bookkeeping is asked.
	# NOTHING IS CONSUMED — it is Harvest's deliberate inverse.
	var sv_turns := SALVE_PERFECT_TURNS if is_perfect else SALVE_TURNS
	_apply_status(attacker, "salve", sv_turns, SALVE_PER)
	_sfx("heal", -8.0, 0.8)
	_message("%s distils a salve" % attacker.unit_name)
	_log("%s: Salve — for %s he heals %d%% of maximum health at the start of his turn per DIFFERENT affliction on the enemies, up to %d%%%s" % [
		attacker.unit_name, _laid_words(attacker, sv_turns), SALVE_PER, SALVE_CAP,
		" [PERFECT]" if is_perfect else ""], "#60d890")


func _special_venom_coat(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_apply_status(attacker, "venom_coat", 4)
	_sfx("heal", -9.0, 0.7)
	_message("%s coats their arrows" % attacker.unit_name)
	_log("%s: Venom Coating — for %s every attack Poisons" % [
		attacker.unit_name, _laid_words(attacker, 4)], "#70d878")


func _special_harvest(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	if target != null and not target.dead:
		# BATCH BA §7 — HARVEST PAYS FOR WHAT IT ACTUALLY REMOVED. It used
		# to count BEFORE the purge, so a sticky poison (Slow Acting,
		# Perfected Toxin) survived the cleanse and was billed for anyway.
		# Recorded as a known quirk since Batch 33 and minor while his
		# breadth was narrow — §2 and §3 widen it substantially, so the
		# over-count would have grown with the batch that caused it.
		# `_harvest_yield` is THE one answer to "what would this reap",
		# shared with the bot so the two can never disagree.
		var hv_n := _harvest_yield(target)
		if hv_n <= 0:
			_log("%s: Harvest — nothing on %s to reap" % [attacker.unit_name,
				target.unit_name], "#909090")
		else:
			var hv_before := _status_count(target)
			# BATCH DH §1 — THE HUB CLAUSE, STATED OUTRIGHT: he is paid
			# MORE for a wound an ALLY opened than for one he opened
			# himself. Trapper already counts statuses from any source;
			# this is the first card that pays for WHOSE they are.
			#
			# THE SOURCE WAS ALREADY THERE AND THE BRIEF EXPECTED IT NOT
			# TO BE. `_apply_status` has stamped `src_name` onto the
			# status since BATCH W ("the src name also rides the status
			# so mitigation it later performs can credit its caster") —
			# so this clause costs a READ, not a signature change across
			# every call site. Nothing new is threaded anywhere.
			#
			# THE CAVEAT, AND IT IS REAL: only sites that PASS src stamp
			# it, and not all of them do. An unstamped status therefore
			# reads as "not an ally's" and pays the BASE rate. That is
			# the safe direction (a missed bonus, never a false one),
			# but it IS an under-payment and it is recorded rather than
			# hidden.
			#
			# BATCH DJ §3 — AND THE COVERAGE FIGURE IS NOT WRITTEN HERE.
			# This comment carried "53 of 204" from DH to DI to DJ; the
			# 53 was a single-line grep and the real number was 63, and
			# DI moved it again without this copy following. A number
			# quoted from one document into another stops being a
			# measurement. `check_di` §1 walks `battle.gd` and PRINTS the
			# live count on every battery run — read it there.
			#
			# The snapshot is taken BEFORE the purge because the purge is
			# what destroys the evidence, and it counts only what
			# `_harvest_yield` would actually take — the same filter, so
			# a sticky poison that survives is not credited to an ally
			# any more than it is billed for.
			#
			# THE NAME IS RESOLVED AGAINST THE PARTY, NOT MERELY
			# COMPARED TO HIS OWN. `_apply_status` stamps `src_name`
			# for ANY source, an enemy's included, so a bare
			# `src != attacker.unit_name` would read a debuff one enemy
			# laid on another as the party's work and pay him for it.
			# Resolving by name through the array is `_frostbind_partner`'s
			# idiom exactly.
			#
			# BATCH DJ §1 — AND THE ARRAY IS `heroes + companions`,
			# BECAUSE `heroes` DOES NOT CARRY THE COMPANIONS. DH's
			# comment here said it did; `heroes.append` is reached at
			# exactly one site (the party spawn) and a summoned beast
			# goes to `companions`. The clause says ALLY, and CV §4's
			# standing convention is that ally means heroes AND
			# companions — so a wound Aguila opened is the Beastmaster's
			# pack's work and pays the bonus. Until DJ it paid the base
			# rate however it was stamped, measured live at exactly
			# 1.0000 of a self-opened board.
			#
			# IT IS NOT `_hero_side()`, AND THAT IS THE WHOLE CARE HERE.
			# That helper filters `dead`, and this loop deliberately does
			# not: a hero who has since FALLEN still opened the wound.
			# Swapping the helper in would have closed the companion gap
			# and silently opened a second one.
			#
			# THE UNION IS BUILT ONCE, ABOVE THE STATUS LOOP — it is the
			# same array for every status on the body, and `+` allocates.
			var hv_party: Array = heroes + companions
			var hv_ally := 0
			# BATCH HS §2c — a composition's ingredients each carry who laid
			# them, so the ally share is read per ingredient.
			for hv_s in BattleUnit.flatten_statuses(target.statuses.filter(
					func(hv_t): return not BattleUnit._is_sticky(hv_t))):
				if hv_s.id == "broken" or bool(hv_s.get("sticky", false)):
					continue
				if not BattleUnit.DEBUFF_IDS.has(hv_s.id):
					continue
				var hv_src := String(hv_s.get("src_name", ""))
				if hv_src == "" or hv_src == attacker.unit_name:
					continue
				for hv_h in hv_party:
					if hv_h != attacker and hv_h.unit_name == hv_src:
						hv_ally += 1
						break
			target.purge_debuffs()
			# The real count, measured rather than predicted: what the
			# purge TOOK. It cannot exceed the prediction, and it charges
			# for nothing that is still standing on the body.
			hv_n = maxi(hv_before - _status_count(target), 0)
			# The ally share can never exceed what the purge actually
			# took — BA's rule for the base count, applied to the bonus
			# so the two can never disagree about how many wounds there
			# were.
			hv_ally = mini(hv_ally, hv_n)
			var hv_pct := 0.12 + HARVEST_ALLY_BONUS * (
				float(hv_ally) / float(hv_n) if hv_n > 0 else 0.0)
			var hv_raw := hv_pct * attacker.attack * hv_n * randf_range(0.9, 1.1)
			hv_raw = _special_raw(attacker, ab, target, hv_raw, -1, "nature")  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
			hv_raw *= 1.0 - _blow_resist(attacker, target, "nature")
			var hv_final := maxi(int(round(hv_raw \
				* (1.0 - _blow_armor(attacker, ab, target)))), 1)
			hv_final = _rootbound_precut(target, hv_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
			var hv_res: Dictionary = target.take_hit(hv_final, 0)
			target.float_text("%d Harvest" % hv_final, Color(0.45, 0.8, 0.3))
			await _special_landed(attacker, ab, target, hv_res, 0)
			var hv_heal: int = attacker.heal_amount(
				int(hv_final * (1.5 if is_perfect else 1.0)))
			attacker.float_text("+%d" % hv_heal, Color(0.4, 0.9, 0.45))
			_sfx("crit", -6.0, 0.7)
			_message("%s reaps the rot!" % attacker.unit_name)
			_log("%s: Harvest — %d statuses consumed (%d an ally opened), %d damage, %d healed" % [
				attacker.unit_name, hv_n, hv_ally, hv_final,
				hv_heal], "#70d878")
			attacker.refresh_bars()
			if hv_res.died:
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % target.unit_name)
				_log("† %s dies" % target.unit_name, "#e05050")
				_on_enemy_death(target)


func _special_hold_breath(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_gain_focus(attacker, 40)
	# Second Nature holds the TOTAL number of covered shots, not the
	# increase (the `instinctive` precedent one branch below).
	var hb_shots := attacker.second_nature if attacker.second_nature > 0 else 1
	var hbi: Array = STATUS_INFO["held_breath"]
	if not attacker.update_status("held_breath", "HB%d" % hb_shots,
			hbi[3], hb_shots):
		attacker.add_status("held_breath", hbi[0], "HB%d" % hb_shots,
			hbi[2], -1, hbi[3], hb_shots)
	_sfx("heal", -8.0, 0.6)
	_message("%s holds their breath..." % attacker.unit_name)
	_log("%s: Hold Breath — +40 Focus; the next %s guaranteed critical, armor ignored" % [
		attacker.unit_name,
		"2 attacks are" if hb_shots == 2 else "attack is a"], "#70d878")


func _special_instinct(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Instinctive (talent) deepens the trance to 5 shots.
	var hi_shots := attacker.instinctive if attacker.instinctive > 0 else 3
	var hi_info: Array = STATUS_INFO["instinct"]
	if not attacker.update_status("instinct", "HI%d" % hi_shots,
			hi_info[3], hi_shots):
		attacker.add_status("instinct", hi_info[0], "HI%d" % hi_shots,
			hi_info[2], -1, hi_info[3], hi_shots)
	_sfx("heal", -7.0, 0.8)
	_message("%s trusts the instinct!" % attacker.unit_name)
	_log("%s: Hunter's Instinct — the next %d Quick Shots are empowered" % [
		attacker.unit_name, hi_shots], "#70d878")


func _special_bestial(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# The Pack: the wrath takes every beast at once.
	for bw_comp in _beasts(attacker):
		# Devoted Fury: deep Loyalty stretches the Wrath.
		var bw_turns := 3
		if attacker.devoted_fury > 0:
			bw_turns += int(attacker.loyalty.get(
				bw_comp.companion_kind, 0)) * attacker.devoted_fury
		_apply_status(bw_comp, "bestial", bw_turns)
		_sfx("crit", -5.0, 0.5)
		_message("%s: BESTIAL WRATH!" % bw_comp.unit_name)
		match bw_comp.companion_kind:
			"ursus":
				# The bear swells: doubled health, half again the armor,
				# and it drags three enemies onto itself.
				bw_comp.bestial_hp_bonus = bw_comp.max_hp
				bw_comp.max_hp += bw_comp.bestial_hp_bonus
				bw_comp.hp += bw_comp.bestial_hp_bonus
				bw_comp.bestial_armor_bonus = bw_comp.armor * 0.5
				bw_comp.armor += bw_comp.bestial_armor_bonus
				bw_comp.refresh_bars()
				var bw_idx := heroes.find(attacker)
				var bw_pool := enemies.filter(func(e): return _pickable(e))
				bw_pool.shuffle()
				var bw_taunted := 0
				for bw_e in bw_pool:
					if bw_taunted >= 3:
						break
					if bw_idx >= 0:
						# BATCH DJ §1 — the BEAR drags them onto itself;
						# the power still encodes the hunter's index,
						# which is who the taunt PULLS TO, not who
						# applied it.
						_apply_status(bw_e, "mocked", 2, 100 + bw_idx,
							0, bw_comp)
						bw_taunted += 1
				_log("%s: Bestial Wrath — doubled health, +50%% armor, %d enemies taunted" % [
					bw_comp.unit_name, bw_taunted], "#e0a050")
			"canis":
				_log("%s: Bestial Wrath — +50%% damage and +10 Bleed for %s" % [
					bw_comp.unit_name, _laid_words(bw_comp, bw_turns)], "#e0a050")
			"aguila":
				_log("%s: Bestial Wrath — +25%% damage and Blinding strikes for %s" % [
					bw_comp.unit_name, _laid_words(bw_comp, bw_turns)], "#e0a050")


func _special_spirit_bond(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# The Pack: the bond flows through every beast (the hunter's own
	# share — heal, Mana, regen — lands once).
	var sb_beasts: Array = _beasts(attacker)
	if not sb_beasts.is_empty():
		_sfx("heal", -5.0, 0.7)
		_message("%s shares the spirit bond!" % attacker.unit_name)
		var sb_self: int = attacker.heal_amount(int(attacker.max_hp * 0.25))
		attacker.float_text("+%d" % sb_self, Color(0.4, 0.9, 0.45))
		# Deep Reserves (talent) widens the flow.
		var sb_mana := int(attacker.max_resource \
			* (0.15 + 0.01 * attacker.deep_reserves_ranks))
		attacker.resource = mini(attacker.resource + sb_mana,
			attacker.max_resource)
		_log("%s: Spirit Bond — heals %d, +%d Mana" % [
			attacker.unit_name, sb_self, sb_mana], "#70d878")
		_apply_status(attacker, "spirit_heal", 1,
			int(attacker.max_hp * 0.10))
		_apply_status(attacker, "spirit_mana", 2,
			int(attacker.max_resource * 0.05))
		for sb_comp in sb_beasts:
			var sb_beast: int = sb_comp.heal_amount(int(sb_comp.max_hp * 0.25))
			sb_comp.float_text("+%d" % sb_beast, Color(0.4, 0.9, 0.45))
			_log("   → the bond mends %s for %d" % [sb_comp.unit_name,
				sb_beast], "#70d878")
			_apply_status(sb_comp, "spirit_heal", 1,
				int(sb_comp.max_hp * 0.10))
			sb_comp.refresh_bars()
		if is_perfect:
			for sb_u in [attacker] + sb_beasts:
				if sb_u.vigor_hp_bonus > 0:
					continue  # never stack the borrowed health
				sb_u.vigor_hp_bonus = int(sb_u.max_hp * 0.10)
				sb_u.max_hp += sb_u.vigor_hp_bonus
				sb_u.hp += sb_u.vigor_hp_bonus
				_apply_status(sb_u, "vigor", 5)
				sb_u.refresh_bars()
			_log("   → Perfect: all gain +10%% max health for %s" % _laid_words(attacker, 5),
				"#70d878")
		attacker.refresh_bars()


func _special_primal_surge(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Spend ALL Loyalty: every beast erupts, the hunter burns on
	# for the TOTAL stacks spent across the pack.
	if target != null and not target.dead:
		var ps_total := 0
		for ps_comp in _beasts(attacker):
			var ps_l: int = int(attacker.loyalty.get(ps_comp.companion_kind, 0))
			if ps_l <= 0 or target.dead:
				continue
			if ps_total == 0:
				_message("%s: PRIMAL SURGE!" % attacker.unit_name)
			ps_total += ps_l
			_log("%s: Primal Surge — %s spends %d Loyalty" % [
				attacker.unit_name, ps_comp.unit_name, ps_l], "#e0a050")
			await _companion_hit(ps_comp, target,
				0.15 * ps_l * attacker.attack * _bestial_dmg_mult(ps_comp), 0)
			# Perfect: the fire takes nothing with it.
			if not is_perfect:
				attacker.loyalty[ps_comp.companion_kind] = 0
				ps_comp.remove_display_chip("loyalty")
			else:
				_stamp_loyalty_chip(attacker, ps_comp)
		if ps_total > 0:
			_apply_status(attacker, "primal_surge", ps_total)
			if is_perfect:
				_log("   → Perfect: the Loyalty is spent but not lost",
					"#70d878")


func _special_call_wild(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# The whole pack answers: every beast strikes and announces
	# itself; the absent ones return to the wild after. Aper answers
	# too, for one wearing its rune (`_pack_kinds`, JZ §3).
	if target != null and not target.dead:
		_message("%s: CALL OF THE WILD!" % attacker.unit_name)
		_log("%s sounds the Call of the Wild!" % attacker.unit_name,
			"#e0a050")
		var cw_beasts: Array = _beasts(attacker)
		for cw_kind in _pack_kinds(attacker):
			attacker.kinds_summoned[cw_kind] = true
			if target.dead:
				break
			var cw_b: BattleUnit = null
			for cwb in cw_beasts:
				if cwb.companion_kind == cw_kind and not cwb.dead:
					cw_b = cwb
			if cw_b != null:
				await _companion_strike(cw_b, target, 1.0, false)
				await _arrival_for_kind(attacker, cw_kind, cw_b, target)
			else:
				await _ghost_hit(attacker, cw_kind, target,
					0.15 * attacker.attack)
				if not target.dead or cw_kind == "canis":
					await _arrival_for_kind(attacker, cw_kind, null, target)


func _special_mark_hunt(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	if target != null and not target.dead:
		var mk_turns := 7
		_apply_status(target, "hunt_mark", mk_turns, heroes.find(attacker))
		_sfx("crit", -8.0, 1.1)
		_message("%s marks %s for the hunt!" % [attacker.unit_name,
			target.unit_name])
		_log("%s: Mark of the Hunt — %s is marked (%s)" % [
			attacker.unit_name, target.unit_name, _laid_words(target, mk_turns)], "#e0a050")


# ========== BATCH BV: THE HUNTER FOUR THAT ARE PURE EFFECT ==========
# The other five carry no `special` at all and ride the ordinary attack
# pipeline — see the header in `Classes.draft_ability` for why.
func _special_bloodbond(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# A PLACED GUARD, NOT A WINDOW: battle-long (-1 turns), so it is
	# never wasted on a turn nothing threatened the beast and it holds
	# until it FIRES. `_on_bloodbond_guard` is what spends it.
	#
	# THE PERFECT'S NUMBER RIDES THE STATUS rather than a second field,
	# so the chip a player reads and the bill the callback sends are one
	# value — Batch BP's Eye of the Storm is what two copies of one
	# number costs.
	var bb_pct := BLOODBOND_PCT
	var bb_info: Array = STATUS_INFO["bloodbond"]
	attacker.add_status("bloodbond", bb_info[0], bb_info[1], bb_info[2],
		-1,
		"Sworn to the bond: the next blow that\nwould fell a companion is refused, and\nthe hunter takes %d%% of it instead.\nIt waits until it is needed — and the\nshare he takes can kill him." % bb_pct,
		bb_pct)
	_sfx("heal", -8.0, 0.7)
	_message("%s swears the bloodbond" % attacker.unit_name)
	_log("%s: Bloodbond — the next killing blow against a companion is refused; he takes %d%% of it instead, and it waits until it is needed" % [
		attacker.unit_name, bb_pct], "#e05070")


func _special_savage_sweep(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# THE THREE LOWEST-HEALTH ENEMIES, NOT THREE AT RANDOM. It is a
	# finisher, and `_lowest_hp` is the same answer Overkill's carry and
	# the beast's own retarget already give — one implementation of "the
	# weakest thing standing", so the three cannot drift.
	#
	# ONE COMPANION UNDER THE PACK, AND IT IS THE HIGHEST-LOYALTY ONE. An
	# ORDERED action goes to one companion; the passive strike-alongside
	# goes to all of them (the rule is recorded in
	# `Classes.draft_ability`). Picking by Loyalty is The Pack's own text
	# read the other way round — "the deeper bond always keeps its place"
	# — and it lands the 3 Loyalty where the boon curve compounds
	# hardest. BATCH BX §3 MOVED THE LOOP INTO `_deepest_bond`, which
	# TWIN HUNT now shares: two copies of one rule is what BQ's four
	# cooldown walks cost, and this one had already drifted.
	var ss_b: BattleUnit = _deepest_bond(attacker)
	if ss_b == null:
		_log("%s: Savage Sweep — no companion stands to run the line" % \
			attacker.unit_name, "#909090")
	else:
		var ss_marks: Array = []
		var ss_pool: Array = enemies.filter(func(e): return _pickable(e))
		while ss_marks.size() < SAVAGE_SWEEP_TARGETS and not ss_pool.is_empty():
			var ss_pick: BattleUnit = _lowest_hp(ss_pool)
			ss_marks.append(ss_pick)
			ss_pool.erase(ss_pick)
		_message("%s looses %s down the line!" % [attacker.unit_name,
			ss_b.unit_name])
		_log("%s: Savage Sweep — %s runs at the %d lowest-health enem%s, opening %d Bleed on each" % [
			attacker.unit_name, ss_b.unit_name, ss_marks.size(),
			"y" if ss_marks.size() == 1 else "ies",
			SAVAGE_SWEEP_BLEED], "#e0a050")
		# BATCH DH §4 — THE RUN OPENS A WOUND WHATEVER RUNS IT, and the
		# consuming end is a BERSERKER card that already exists: Battle
		# Shout pays +1% party damage per 20 of the enemy party's
		# `bleed_buildup`, summed across every living enemy. Three
		# bleeding bodies is the widest single contribution to that sum
		# in the game. It feeds the SURVIVALIST too — the bleed chip
		# `log_bleed_chip` synthesizes carries id `bleed`, which IS in
		# `DEBUFF_IDS`, so Trapper counts it.
		#
		# WHY THE CARD AND NOT THE WOLF, WHICH IS WHAT THE BRIEF ASKED
		# FOR: CANIS ALREADY BLEEDS. `Summon Canis` reads "attacks with
		# you for 20% of your Attack, building 20 Bleed", its arrival
		# lays Bloodhowl's 15 on every enemy, and its Loyalty gift is
		# +2 Bleed a stack — shipped, and `_companion_strike`'s `canis`
		# branch has carried it for many batches. A clause making the
		# wolf bleed would have been §0's fourth rule broken exactly as
		# BD broke it on Deadfall: fourteen batches of a duplicate
		# nobody read. THE GAP IS THE OTHER TWO — Ursus builds no Bleed
		# and Aguila lays Exposed — so this is what the coupling was
		# actually missing, and it is additive for two companions of
		# three rather than a second copy of the wolf's own line.
		#
		# IT GOES THROUGH `_add_bleed_with_burst`, NEVER `_apply_status`:
		# Bleed is a METER (`bleed_buildup`, bleeding out at 100) and
		# its `STATUS_INFO` row was DELETED at BJ §1 as unreachable, so
		# an `_apply_status(_, "bleed", …)` here would index a table that
		# has no such key. That wrapper is also what carries the rune
		# and Slaughterhouse clauses hanging off a bleedout.
		for ss_t in ss_marks:
			if ss_b.dead:
				break
			if ss_t.dead:
				continue
			await _companion_strike(ss_b, ss_t, 1.0, false)
			if not ss_t.dead:
				_add_bleed_with_burst(ss_t, SAVAGE_SWEEP_BLEED)
		var ss_gain := SAVAGE_SWEEP_PERFECT_LOYALTY if is_perfect else SAVAGE_SWEEP_LOYALTY
		_gain_loyalty(attacker, ss_b.companion_kind, ss_gain)
		_log("   → Savage Sweep: the run deepens the bond (+%d Loyalty on %s)%s" % [
			ss_gain, ss_b.companion_kind.capitalize(),
			" [PERFECT]" if is_perfect else ""], "#c08850")


func _special_ghostpack(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# THE LEDGER IS `kinds_summoned`, WHICH ALREADY EXISTED — AY keeps it
	# for Feral Momentum and Menagerie, so this reuses the answer rather
	# than writing a second one that could disagree about what "summoned
	# this battle" means. The strikes themselves ride `_ghost_hit`, WHICH
	# CREDITS THE HUNTER: BB §4 fixed that exact site after AY found it
	# booking damage to nobody, and a second uncredited striker would
	# undo the repair.
	var gp_turns := GHOSTPACK_TURNS
	var gp_info: Array = STATUS_INFO["ghostpack"]
	attacker.add_status("ghostpack", gp_info[0], gp_info[1], gp_info[2],
		gp_turns, gp_info[3])
	var gp_n: int = attacker.kinds_summoned.size()
	_sfx("crit", -9.0, 0.7)
	_message("%s calls the whole pack — living and lost" % \
		attacker.unit_name)
	_log("%s: Ghostpack — %d companion%s summoned this battle %s alongside him at %d%% for %s" % [
		attacker.unit_name, gp_n, "" if gp_n == 1 else "s",
		"now strikes" if gp_n == 1 else "now strike",
		int(round(GHOSTPACK_SHARE * 100.0)), _laid_words(attacker, gp_turns)], "#8898c8")
	if gp_n == 0:
		_log("   → Ghostpack: he has summoned nothing yet, so nothing answers",
			"#909090")


func _special_preparation(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# TWO, NOT ONE, AND THAT IS THE DELAY MADE EXACT: the end of THIS
	# turn burns 2 -> 1 and fires nothing, and the end of his NEXT turn
	# burns 1 -> 0 and grants the extra one. `_preparation_tick` is the
	# only place it ever decrements.
	#
	# IT CANNOT CHAIN. `_ability_usable` refuses this cast while the
	# counter is above zero, so Preparation can never be cast on the turn
	# it bought. The refusal is load-bearing — without it the ability is
	# an unbounded loop, i.e. a hang rather than a balance question — and
	# test_batch_bv drives it as a negative control.
	attacker.prep_pending = PREPARATION_DELAY
	var pr_mana := PREPARATION_MANA
	attacker.resource = mini(attacker.resource + pr_mana,
		attacker.max_resource)
	attacker.refresh_bars()
	attacker.float_text("+%d %s" % [pr_mana, attacker.resource_name],
		Color(0.5, 0.7, 1.0))
	_sfx("heal", -9.0, 1.1)
	_message("%s makes ready" % attacker.unit_name)
	_log("%s: Preparation — after his next turn he immediately takes another" % [
		attacker.unit_name], "#a0d060")
