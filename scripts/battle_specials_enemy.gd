# REFACTOR battle-resolve — ONE OF THE FIVE FILES THE ARMS OF `_resolve_special` WERE MOVED INTO, BY CLASS POOL.
# THE WARBAND's (every enemy's) SPECIALS: each arm of `_resolve_special`'s old `match ab.special:` is its own function here, `_special_<name>`,
# reached through `SPECIAL_ARMS` (battle.gd) from `_resolve_special` (battle_cast.gd). Each arm's lines moved unchanged,
# two tabs shallower; a comment that stood between two arms heads the arm it stood above.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; the arms sit above `battle_cast.gd` because five of them
# call what only that file holds (`_corpse_explosion`, `_rally_forward`, `_blood_debt_payer`, `_live_block_chance`,
# `_other_spec_debuff`), and so the five files are one shelf.
extends "res://scripts/battle_specials_hunter.gd"


func _special_bodyguard(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH KJ — THE GUARD (Shield Guard, Rootguard, Bog Guard): for `BODYGUARD_TURNS` it takes the first blow each
	# turn aimed at another body of its warband (`_kj_guard_for`, at the top of `_resolve`).
	_apply_status(attacker, "guarding", BODYGUARD_TURNS, 0, 0, attacker)
	_sfx("parry", -7.0, 0.6)
	_message("%s stands guard!" % attacker.unit_name)
	_log("%s: %s — it guards its warband" % [attacker.unit_name, ab.display_name], "#9cb8e0")


func _special_brace(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH KJ — THE BRACE (Frozen Stance, Moss Shell): Hunkered until its next turn (`_kj_in_mult`, `_kj_strike_back`).
	_apply_status(attacker, "hunkered", 1, 0, 0, attacker)
	_sfx("parry", -7.0, 0.6)
	_message("%s braces!" % attacker.unit_name)
	_log("%s: %s — it hunkers down" % [attacker.unit_name, ab.display_name], "#8cc8e0")


func _special_enrage(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH KJ — FROST FURY IS A SLOT, NOT A TURN: it fires at the damage door (`_on_damage_taken`) and is never cast.
	pass


func _special_enemy_shield(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# The Shieldmaster's ward: one ally holds it at a time.
	#
	# BATCH CX §3 — AND THE HOLLOW CROWN'S REGALIA, WHICH WARDS ITSELF.
	# The log line named "Shielding" as a LITERAL, so the moment a second
	# ability shared this payload it printed the wrong ability's name;
	# and the message said the caster's name twice on a self-ward. Both
	# are the same fault as a description naming a mechanic its payload
	# does not implement, which is the other half of this section.
	for a in (enemies if not attacker.is_hero else heroes):
		if a != target and a.has_status("shielded"):
			a.remove_status("shielded")
	_sfx("parry", -7.0, 0.6)
	_apply_status(target, "shielded", 3)
	if target == attacker:
		_message("%s wards itself!" % attacker.unit_name)
	else:
		_message("%s shields %s!" % [attacker.unit_name, target.unit_name])
	_log("%s: %s — %s takes 25%% less damage (%s)" % [
		attacker.unit_name, ab.display_name,
		"it" if target == attacker else target.unit_name, _laid_words(target, 3)], "#e0a0a0")


func _special_royal_edict(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH KT §1 — THE HOLLOW CROWN's EDICT: it stands on its issuer until that body's next turn (`_edict_lapse`).
	attacker.edict_standing = true
	_sync_edict(attacker)
	_sfx("parry", -7.0, 0.5)
	_message("%s issues a Royal Edict!" % attacker.unit_name)
	_log("%s: %s — until its next turn, each ability a hero uses but the basic attack costs that hero %d%% of its maximum health" % [
		attacker.unit_name, ab.display_name, int(round(EDICT_PCT * 100))], "#b8a4f0")


func _special_wild_growth(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("heal", -6.0, 0.8)
	# BATCH JJ §3 — a warband heal: its figure, no more than the pool can pay, paid point for point.
	var growth_spent := int(malice_ledger["spent"])
	var growth_got := _warband_heal(attacker, target, "wild_growth")
	growth_spent = int(malice_ledger["spent"]) - growth_spent
	target.float_text("+%d" % growth_got, Color(0.4, 0.9, 0.45))
	_message("%s mends %s" % [attacker.unit_name, target.unit_name])
	_log("%s: Wild Growth heals %s for %d (20%% max HP%s)%s" % [attacker.unit_name,
		target.unit_name, growth_got,
		", halved by Frostbite" if target.has_status("frostbite") else "",
		" — %d Malice" % growth_spent if growth_spent > 0 else ""],
		"#70d878")


func _special_cleanse_allies(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Ritual Chanter (Batch V): strips the LONGEST-remaining debuff
	# from each living ally. Chilled loses a single stack, never the
	# pile — one cast must not erase four turns of Cryomancer work.
	# The side follows the TARGET so a psychotic chanter aids heroes.
	#
	# BATCH HT §1.4 — THE RITE READS `chilled`, SO IT READS THE CHILL INSIDE A
	# CONJUNCTION (ruled by the designer — not a carve-out: HS §2d applied). Its
	# candidates are a cleanse's, the top level, a composition one candidate; one
	# that CARRIES a chill is ranked and thawed BY ITS CHILL (`_rite_chill`), through
	# the chill door (`set_chilled_stacks`, which finds an ingredient), exactly as a
	# bare chill is: one stack off and the Rupture stands; at the chill's last stack
	# the chill goes as a bare one's does, and the Rupture ends by it with its Burn
	# standing alone. **A Rupture is never lifted by the rite.** WHY, RECORDED WITH
	# THE RULING: letting it take a Rupture whole would overturn Batch V for
	# precisely the targets a player spent two turns assembling — one enemy ability
	# deleting the best play in the game. A GENERIC cleanse (Dispel One, a purge,
	# the Cleansing Draught) still takes a composition whole (HS §2f).
	_sfx("heal", -8.0, 1.2)
	var rite_side: Array = heroes if target.is_hero else enemies
	var rite_hits := 0
	_message("%s intones a Cleansing Rite!" % attacker.unit_name)
	for cl_a in rite_side:
		if not _pickable(cl_a):
			continue
		var cl_opts := _cleansable_debuffs(cl_a)
		if cl_opts.is_empty():
			continue
		var cl_pick: Dictionary = cl_opts[0]
		for cl_s in cl_opts:
			if _rite_turns_left(cl_s) > _rite_turns_left(cl_pick):
				cl_pick = cl_s
		rite_hits += 1
		cl_a.float_text("Cleansed", Color(0.95, 0.9, 0.55))
		var cl_chill := _rite_chill(cl_pick)
		var cl_inside := String(cl_pick.get("label", "")) if cl_pick.has("parts") else ""
		if not cl_chill.is_empty() and int(cl_chill.get("stacks", 1)) > 1:
			cl_a.set_chilled_stacks(int(cl_chill.get("stacks", 1)) - 1)
			if cl_inside == "":
				_log("   → Cleansing Rite thaws one stack of Chilled on %s (x%d remains)" % [
					cl_a.unit_name, cl_a.status_stacks("chilled")], "#e8d090")
			else:
				_log("   → Cleansing Rite thaws one stack of the %s inside %s's %s (x%d remains)" % [
					String(cl_chill.get("label", "")), cl_a.unit_name, cl_inside,
					cl_a.status_stacks("chilled")], "#e8d090")
		elif not cl_chill.is_empty() and cl_inside != "":
			# The chill's LAST stack, inside a composition: it goes as a bare
			# chill's last stack goes, and the composition ends by it — the end
			# line (`_dissolve`) says a cleanse took it and what stands alone.
			_log("   → Cleansing Rite thaws the last stack of the %s inside %s's %s" % [
				String(cl_chill.get("label", "")), cl_a.unit_name, cl_inside], "#e8d090")
			cl_a.remove_status("chilled", "a cleanse")
		else:
			cl_a.remove_status(cl_pick.id)
			# Ruin and its primer travel together — the rite averts
			# the detonation, not just the mark.
			# BATCH KZ — AND A RECKONING TAKEN WHOLE TAKES ITS RUIN, SO ITS PRIMER GOES TOO (FOUND AT HT: this asked
			# the top level only, so a Ruin inside a composition would have left its primer standing).
			if cl_pick.id == "ruin" or BattleUnit.bases_of(cl_pick).any(
					func(p): return String(p.id) == "ruin"):
				cl_a.remove_status("ruin_primed")
			_log("   → Cleansing Rite strips %s from %s" % [cl_pick.label,
				cl_a.unit_name], "#e8d090")
	if rite_hits == 0:
		_log("%s: Cleansing Rite finds nothing to strip" % attacker.unit_name,
			"#909090")


func _special_windup(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Ash Hurler (Batch V): the blow is TELEGRAPHED — nothing lands
	# now. The stored ability resolves at this unit's next turn;
	# Break, Freeze, or Stun the charger and it never lands at all
	# (the turn loop owns both the landing and the cancel).
	_sfx("break", -10.0, 0.5)
	attacker.add_status("charging", "Charging", "!!", Color(1.0, 0.62, 0.3), -1,
		"%s lands at this unit's next turn:\n%s.\nBreak, Freeze, or Stun the charger\nto cancel the blow." % [ab.display_name,
		"heavy damage to every ally" if ab.aoe else "a heavy blow on one hero"])
	# BATCH BL §1 — THE WIND-UP IS A DECLARATION, stored in the same one
	# place every other declaration is stored. The status used to carry
	# an "ability" name of its own; it does not any more, because two
	# stores for one concept is the parallel mechanism §1 forbids. This
	# is also the line that makes a charging enemy declare ONCE: the
	# end-of-turn declaration sees the chip and leaves this alone.
	attacker.intent = {
		"ability": ab, "target": null, "turns": 1, "support": false,
		"message": "", "logs": [], "category": "windup",
	}
	# BATCH KJ — a single-target wind-up keeps the hero it was raised at (an area one keeps none).
	if not ab.aoe:
		attacker.intent["target"] = target
	_istat("intent_declared")
	_refresh_intent_plate(attacker)
	_message("%s hoists a massive blow!" % attacker.unit_name)
	_log("%s is charging %s — it lands next turn! (Break, Freeze, or Stun cancels it)" % [
		attacker.unit_name, ab.display_name], "#e08850")


func _special_corpse_explosion(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	await _corpse_explosion(attacker, ab, target, grade)


func _special_submerge(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_submerge(attacker, ab)


func _special_totem_pulse(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Grave Totem (Batch V): every living ally knits back 6% of its
	# OWN maximum — weak per body, real across a full field. The
	# side follows the TARGET (psychosis turns it on the heroes).
	_sfx("heal", -7.0, 0.65)
	var tp_side: Array = heroes if target.is_hero else enemies
	var tp_total := 0
	var tp_spent := int(malice_ledger["spent"])
	for tp_a in tp_side:
		if not _pickable(tp_a):
			continue
		# BATCH JJ §3 — a warband heal on each body: no more than the pool can pay, paid point for point.
		var tp_got: int = _warband_heal(attacker, tp_a, "totem_pulse")
		tp_total += tp_got
		if tp_got > 0:
			tp_a.float_text("+%d" % tp_got, Color(0.55, 0.5, 0.75))
	_message("%s pulses with dark vigil..." % attacker.unit_name)
	tp_spent = int(malice_ledger["spent"]) - tp_spent
	_log("%s: Dark Vigil — its whole warband regains 6%% of its own health (%d in all)%s" % [
		attacker.unit_name, tp_total, " — %d Malice" % tp_spent if tp_spent > 0 else ""], "#70d878")


func _special_malice_raise(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH JK §1 — RAISE: a fallen body of the warband stands back up at `MALICE_RAISE_PCT` of its health, once a body a fight,
	# and the pool pays the health it stood up with. `_die()` laid its Break down with it (JD §3) and `take_hit` lays none
	# on a body that is down, so it rises un-Broken; the declaration it died with goes (it carried a reserve), its
	# plate shows what is still cooling, and its first turn comes a basic swing after it rises, at its own speed, as a Resurrection's body's does.
	if not _raise_holds(target, attacker):
		_log("%s: %s finds no fallen body to stand up" % [attacker.unit_name, ab.display_name], "#909090")
	else:
		target.revive(MALICE_RAISE_PCT)
		_malice_raised.append(target)
		target.intent = {}
		target.sync_cooldown_chip()
		_malice_pay(target.hp)
		target.next_time = attacker.next_time + BASIC_DELAY * 100.0 / target.effective_speed()
		_sfx("heal", -6.0, 0.6)
		target.float_text("RAISED", MALICE_COLOR)
		_message("%s raises %s!" % [attacker.unit_name, target.unit_name])
		_log("%s: %s — %s stands back up with %d health — %d Malice" % [attacker.unit_name,
			ab.display_name, target.unit_name, target.hp, target.hp], "#c04868")
		_declare_intent(target)
		_rebuild_turn_bar()
		_kl_refresh_passives()


func _special_malice_rally(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH JK §1 — RALLY: every standing body of the warband strikes `MALICE_RALLY_PCT` harder for `MALICE_RALLY_TURNS` turns, read
	# in the strike loop, which no heal passes; the pool pays `MALICE_RALLY_PRICE`.
	for ra in enemies:
		if _pickable(ra):
			_apply_status(ra, "warband_rally", MALICE_RALLY_TURNS, 0, 0, attacker)
	_malice_pay(MALICE_RALLY_PRICE)
	_sfx("break", -9.0, 0.8)
	_message("%s: %s!" % [attacker.unit_name, ab.display_name])
	_log("%s: %s — its warband deals %d%% more damage with its blows (%s) — %d Malice" % [
		attacker.unit_name, ab.display_name, int(round(MALICE_RALLY_PCT * 100)), _laid_words(attacker, MALICE_RALLY_TURNS), MALICE_RALLY_PRICE], "#c04868")


func _special_malice_entrench(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH JK §1 — ENTRENCH: every standing body of the warband wears its armor `BattleUnit.MALICE_ENTRENCH_MULT` times over for
	# `MALICE_ENTRENCH_TURNS` turns, read at `effective_armor()`, the one door; the pool pays `MALICE_ENTRENCH_PRICE`.
	for en in enemies:
		if _pickable(en):
			_apply_status(en, "warband_entrench", MALICE_ENTRENCH_TURNS, 0, 0, attacker)
	_malice_pay(MALICE_ENTRENCH_PRICE)
	_sfx("parry", -8.0, 0.7)
	_message("%s: %s!" % [attacker.unit_name, ab.display_name])
	_log("%s: %s — its warband's armor is multiplied by %d (%s) — %d Malice" % [
		attacker.unit_name, ab.display_name, BattleUnit.MALICE_ENTRENCH_MULT, _laid_words(attacker, MALICE_ENTRENCH_TURNS), MALICE_ENTRENCH_PRICE], "#c04868")


func _special_malice_overrun(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH LA — OVERRUN: the caller's zone's small body takes a fallen body's place at the back of the order, once a caller
	# a fight, for `MALICE_OVERRUN_PRICE`, paid here as every spend is paid in its own arm — `_overrun_join` is the one door.
	if _overrun_called.has(attacker) or not _overrun_holds(target, attacker) or _overrun_kind(attacker) == "":
		_log("%s: %s finds no fallen body to fill" % [attacker.unit_name, ab.display_name], "#909090")
	elif _overrun_join(attacker, target, ab) != null:
		_malice_pay(MALICE_OVERRUN_PRICE)


func _special_healing_wave(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("heal", -6.0, 0.75)
	# BATCH JJ §3 — a warband heal: its figure, no more than the pool can pay, paid point for point.
	var wave_spent := int(malice_ledger["spent"])
	var wave_got := _warband_heal(attacker, target, "healing_wave")
	wave_spent = int(malice_ledger["spent"]) - wave_spent
	target.float_text("+%d" % wave_got, Color(0.4, 0.9, 0.45))
	_message("%s mends %s" % [attacker.unit_name, target.unit_name])
	_log("%s: Healing Wave — %s recovers %d (25%% max HP%s)%s" % [attacker.unit_name,
		target.unit_name, wave_got,
		", halved by Frostbite" if target.has_status("frostbite") else "",
		" — %d Malice" % wave_spent if wave_spent > 0 else ""],
		"#70d878")
